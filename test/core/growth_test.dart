// Ajan 1 — Aşama 2 büyüme: alımlar, leasing, yükseltme, eleman ataması, yan işler.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';
import 'package:hafriyat_patronu/core/engine/game_controller.dart';

import 'helpers.dart';

void main() {
  final b = loadBalance();
  final eco = DefaultEconomy(b);

  ProviderContainer container([GameState? initial]) {
    final c = makeContainer(
      balance: b,
      repo: InMemorySaveRepository(),
      initial: initial,
    );
    addTearDown(c.dispose);
    return c;
  }

  GameState withCash(GameState s, int cash) =>
      s.copyWith(company: s.company.copyWith(cash: cash));

  group('Economy fiyatları', () {
    test('araç fiyatı ve leasing peşinatı', () {
      final price = b.vehicles[VehicleType.truck]!.price;
      expect(eco.vehiclePrice(VehicleType.truck), price);
      expect(
        eco.leaseDownPayment(VehicleType.truck),
        (price * b.lease.d('downPaymentFraction')).round(),
      );
    });

    test('yükseltme bedeli seviyeye göre, azamide null', () {
      final fr = b.upgrades.dList('costFractionOfPrice');
      final price = b.vehicles[VehicleType.excavator20]!.price;
      const v = Vehicle(id: 'v', type: VehicleType.excavator20);
      expect(eco.upgradeCost(v), (price * fr[0]).round());
      expect(eco.upgradeCost(v.copyWith(level: 2)), (price * fr[1]).round());
      expect(
        eco.upgradeCost(v.copyWith(level: b.upgrades.i('maxLevel'))),
        null,
      );
    });

    test('eleman, yönetici, döküm sahası, taş ocağı bedeli', () {
      final hire = b.staff.iList('hireCostByStars');
      expect(eco.hireCost(1), hire[0]);
      expect(eco.hireCost(3), hire[2]);

      final s = freshState(b);
      final costs = b.managers.sub('accountant').iList('costByLevel');
      expect(eco.managerUpgradeCost(ManagerType.accountant, s), costs[0]);
      final maxed = s.copyWith(
        managers: [
          for (final t in ManagerType.values)
            ManagerCard(type: t, level: b.managers.i('maxLevel')),
        ],
      );
      expect(eco.managerUpgradeCost(ManagerType.accountant, maxed), null);

      expect(eco.dumpSitePrice(), b.sideBusinesses.sub('dumpSite').i('price'));
      final q = b.sideBusinesses.sub('quarry').iList('costByLevel');
      expect(eco.quarryUpgradeCost(0), q[0]);
      expect(eco.quarryUpgradeCost(q.length), null);
    });

    test('pasif gelir: döküm sahası + taş ocağı seviyesi', () {
      final s = freshState(b);
      expect(eco.passiveIncomePerSec(s), 0);
      final dump = b.sideBusinesses.sub('dumpSite').d('passiveIncomePerSec');
      final q = b.sideBusinesses.sub('quarry').dList('incomePerSecByLevel');
      expect(
        eco.passiveIncomePerSec(
          s.copyWith(dumpSiteOwned: true, quarryLevel: 2),
        ),
        dump + q[1],
      );
    });

    test('döküm sahası sahibinde döküm gideri 0, tahmin de aynı', () {
      final s = freshState(b);
      final owned = s.copyWith(dumpSiteOwned: true);
      final job = jobWithAllVehicles(s, elapsedSec: 60, dugM3: 500);
      expect(eco.computePayment(job, s).dumpCost, greaterThan(0));
      expect(eco.computePayment(job, owned).dumpCost, 0);
      final tender = tenderForTier(b, 1);
      final diff =
          eco.estimateCost(tender, s) - eco.estimateCost(tender, owned);
      expect(diff, (tender.volumeM3 * b.payment.d('dumpCostPerM3')).round());
    });

    test('Lojistik Şefi taşıma hızını artırır', () {
      // Taşıyıcının darboğaz olduğu durum: kazıcı yükseltilmiş.
      final s = freshState(b);
      final dig = s.vehicles.firstWhere(
        (v) => b.vehicles[v.type]!.role == 'dig',
      );
      final fast = s.copyWith(
        vehicles: [
          for (final v in s.vehicles)
            v.id == dig.id ? v.copyWith(level: b.upgrades.i('maxLevel')) : v,
        ],
      );
      final job = jobWithAllVehicles(fast);
      final base = eco.autoDigRate(job, fast);
      final boosted = fast.copyWith(
        managers: [
          const ManagerCard(type: ManagerType.logisticsChief, level: 1),
        ],
      );
      expect(eco.autoDigRate(job, boosted), greaterThan(base));
    });

    test('müteahhitlik belgesi sıralamaya bağlı', () {
      final s = freshState(b);
      expect(eco.contractorLicensed(s), isFalse);
      final top = s.copyWith(company: s.company.copyWith(totalDugM3: 1e12));
      expect(eco.contractorLicensed(top), isTrue);
    });
  });

  group('alımlar', () {
    test(
      'araç peşin: kasa düşer, purchases++, boştaki uygun eleman atanır',
      () {
        final s0 = freshState(b);
        // Boşta bir şoför ekle.
        final idle = s0.copyWith(
          staff: [
            ...s0.staff,
            const Staff(id: 'staff_x', role: StaffRole.driver, stars: 2),
          ],
        );
        final c = container(idle);
        final a = c.read(gameActionsProvider);
        expect(a.buyVehicle(VehicleType.truck), isTrue);
        final s = c.read(gameStateProvider);
        expect(
          s.company.cash,
          s0.company.cash - eco.vehiclePrice(VehicleType.truck),
        );
        expect(s.company.stats.purchases, 1);
        final bought = s.vehicles.last;
        expect(bought.type, VehicleType.truck);
        expect(bought.rented, isFalse);
        expect(bought.leaseRemaining, 0);
        expect(bought.staffId, 'staff_x');
        expect(s.staffById('staff_x')!.vehicleId, bought.id);
      },
    );

    test('araç leasing: yalnızca peşinat, kalan borç olur', () {
      final s0 = freshState(b);
      final c = container(s0);
      expect(
        c
            .read(gameActionsProvider)
            .buyVehicle(VehicleType.excavator30, lease: true),
        isTrue,
      );
      final s = c.read(gameStateProvider);
      final price = eco.vehiclePrice(VehicleType.excavator30);
      final down = eco.leaseDownPayment(VehicleType.excavator30);
      expect(s.company.cash, s0.company.cash - down);
      expect(s.vehicles.last.leaseRemaining, price - down);
      // Elemanı yok: boşta eleman yoktu.
      expect(s.vehicles.last.staffId, isNull);
    });

    test('kasa yetmezse false ve durum değişmez', () {
      final s0 = withCash(freshState(b), 1000);
      final c = container(s0);
      final a = c.read(gameActionsProvider);
      final vid = s0.vehicles.first.id;
      final rentedId = s0.vehicles.firstWhere((v) => v.rented).id;
      expect(a.buyVehicle(VehicleType.truck), isFalse);
      expect(a.buyVehicle(VehicleType.truck, lease: true), isFalse);
      expect(a.upgradeVehicle(vid), isFalse);
      expect(a.buyOutRental(rentedId), isFalse);
      expect(a.upgradeManager(ManagerType.siteChief), isFalse);
      expect(a.buyDumpSite(), isFalse);
      expect(a.upgradeQuarry(), isFalse);
      a.setCandidates([
        const Staff(id: 'cand_1', role: StaffRole.driver, stars: 1),
      ], 3);
      final before = c.read(gameStateProvider);
      expect(a.hireStaff('cand_1'), isFalse);
      expect(identical(c.read(gameStateProvider), before), isTrue);
      final s = c.read(gameStateProvider);
      expect(s.company.cash, 1000);
      expect(s.company.stats.purchases, 0);
      expect(s.vehicles.length, s0.vehicles.length);
      expect(s.candidates.length, 1);
    });

    test('şartı sağlanmayan alımlar false', () {
      final s0 = freshState(b);
      final c = container(s0);
      final a = c.read(gameActionsProvider);
      final owned = s0.vehicles.firstWhere((v) => !v.rented).id;
      expect(a.buyOutRental(owned), isFalse); // kiralık değil
      expect(a.upgradeVehicle('yok'), isFalse);
      expect(a.hireStaff('yok'), isFalse);
      expect(c.read(gameStateProvider).company.cash, s0.company.cash);
    });

    test('yükseltme: seviye artar, bedel düşer, azamide false', () {
      final s0 = withCash(freshState(b), 1 << 40);
      final c = container(s0);
      final a = c.read(gameActionsProvider);
      final v = s0.vehicles.first;
      final cost = eco.upgradeCost(v)!;
      expect(a.upgradeVehicle(v.id), isTrue);
      var s = c.read(gameStateProvider);
      expect(s.vehicleById(v.id)!.level, 2);
      expect(s.company.cash, s0.company.cash - cost);
      for (var l = 2; l < b.upgrades.i('maxLevel'); l++) {
        expect(a.upgradeVehicle(v.id), isTrue);
      }
      s = c.read(gameStateProvider);
      expect(s.vehicleById(v.id)!.level, b.upgrades.i('maxLevel'));
      expect(a.upgradeVehicle(v.id), isFalse);
      expect(c.read(gameStateProvider).company.cash, s.company.cash);
    });

    test('kiralık aracı satın al: tam fiyat, kira biter', () {
      final s0 = freshState(b);
      final c = container(s0);
      final rented = s0.vehicles.firstWhere((v) => v.rented);
      expect(c.read(gameActionsProvider).buyOutRental(rented.id), isTrue);
      final s = c.read(gameStateProvider);
      expect(s.vehicleById(rented.id)!.rented, isFalse);
      expect(s.company.cash, s0.company.cash - eco.vehiclePrice(rented.type));
      final job = jobWithAllVehicles(s, elapsedSec: 60, dugM3: 500);
      expect(eco.computePayment(job, s).rentCost, 0);
    });

    test(
      'eleman al: ücret, adaylardan çıkar, elemansız uygun araca atanır',
      () {
        final s0 = freshState(b);
        final c = container(s0);
        final a = c.read(gameActionsProvider);
        // Elemansız araç: leasing ile kamyon (boşta şoför yok).
        expect(a.buyVehicle(VehicleType.truck, lease: true), isTrue);
        final truckId = c.read(gameStateProvider).vehicles.last.id;
        a.setCandidates([
          const Staff(id: 'cand_op', role: StaffRole.operator, stars: 3),
          const Staff(id: 'cand_dr', role: StaffRole.driver, stars: 2),
        ], 7);
        var s = c.read(gameStateProvider);
        expect(s.candidatesDay, 7);
        final cash = s.company.cash;

        // Operatör: uygun elemansız araç yok, boşta kalır.
        expect(a.hireStaff('cand_op'), isTrue);
        s = c.read(gameStateProvider);
        expect(s.company.cash, cash - eco.hireCost(3));
        expect(s.staffById('cand_op')!.vehicleId, isNull);

        // Şoför: elemansız kamyona atanır.
        expect(a.hireStaff('cand_dr'), isTrue);
        s = c.read(gameStateProvider);
        expect(s.candidates, isEmpty);
        expect(s.staffById('cand_dr')!.vehicleId, truckId);
        expect(s.vehicleById(truckId)!.staffId, 'cand_dr');
        expect(s.company.stats.purchases, 3);

        // Ardından ekskavatör alınınca boştaki operatör ona geçer.
        expect(a.buyVehicle(VehicleType.excavator20, lease: true), isTrue);
        s = c.read(gameStateProvider);
        expect(s.vehicles.last.staffId, 'cand_op');
      },
    );

    test('yönetici kartı, döküm sahası, taş ocağı', () {
      final s0 = withCash(freshState(b), 1 << 40);
      final c = container(s0);
      final a = c.read(gameActionsProvider);
      final maxLevel = b.managers.i('maxLevel');
      for (var i = 0; i < maxLevel; i++) {
        expect(a.upgradeManager(ManagerType.siteChief), isTrue);
      }
      expect(a.upgradeManager(ManagerType.siteChief), isFalse);
      expect(
        c.read(gameStateProvider).manager(ManagerType.siteChief).level,
        maxLevel,
      );
      expect(a.buyDumpSite(), isTrue);
      expect(a.buyDumpSite(), isFalse); // zaten var
      expect(a.upgradeQuarry(), isTrue);
      expect(a.upgradeQuarry(), isTrue);
      final s = c.read(gameStateProvider);
      expect(s.dumpSiteOwned, isTrue);
      expect(s.quarryLevel, 2);
      final costs = b.managers.sub('siteChief').iList('costByLevel');
      final q = b.sideBusinesses.sub('quarry').iList('costByLevel');
      expect(
        s.company.cash,
        s0.company.cash -
            costs.take(maxLevel).fold<int>(0, (a, x) => a + x) -
            eco.dumpSitePrice() -
            q[0] -
            q[1],
      );
      expect(s.company.stats.purchases, maxLevel + 3);
    });

    test('otomatik teklif ayarı', () {
      final c = container(freshState(b));
      c.read(gameActionsProvider).setAutoBid(enabled: true, minMargin: 0.2);
      final s = c.read(gameStateProvider);
      expect(s.autoBidEnabled, isTrue);
      expect(s.autoBidMinMargin, 0.2);
      expect(s.company.stats.purchases, 0);
    });
  });

  group('leasing kesintisi', () {
    test('alınan aracın borcu hakedişten kesilir', () {
      final c = container(freshState(b));
      final ctl = c.read(gameControllerProvider.notifier);
      final a = c.read(gameActionsProvider);
      expect(a.buyVehicle(VehicleType.truck, lease: true), isTrue);
      final leased = c.read(gameStateProvider).vehicles.last.id;
      final debt0 = c
          .read(gameStateProvider)
          .vehicleById(leased)!
          .leaseRemaining;

      final tender = tenderForTier(b, 1);
      final jobId = a.startJob(tender, tender.estimatedValue)!;
      while (c.read(gameStateProvider).jobById(jobId)!.status ==
          JobStatus.active) {
        ctl.advance(1);
      }
      final cash = c.read(gameStateProvider).company.cash;
      final p = a.collectPayment(jobId);
      expect(
        p.leaseDeduction,
        (p.gross * b.lease.d('deductionFraction')).round(),
      );
      final s = c.read(gameStateProvider);
      expect(s.vehicleById(leased)!.leaseRemaining, debt0 - p.leaseDeduction);
      expect(s.company.cash, cash + p.net);
    });
  });

  group('pasif gelir (tick)', () {
    test('döküm sahası + taş ocağı geliri kasaya akar', () {
      final s0 = freshState(b).copyWith(dumpSiteOwned: true, quarryLevel: 1);
      final c = container(s0);
      final ctl = c.read(gameControllerProvider.notifier);
      const secs = 10;
      final dt = b.clock.d('tickMs') / 1000;
      for (var i = 0; i < (secs / dt).round(); i++) {
        ctl.advance(dt);
      }
      final expected = eco.passiveIncomePerSec(s0) * secs;
      expect(
        c.read(gameStateProvider).company.cash - s0.company.cash,
        closeTo(expected, eco.passiveIncomePerSec(s0) + 1),
      );
    });

    test('yan iş yoksa kasa değişmez', () {
      final s0 = freshState(b);
      final c = container(s0);
      c.read(gameControllerProvider.notifier).advance(30);
      expect(c.read(gameStateProvider).company.cash, s0.company.cash);
    });
  });

  group('Muhasebeci', () {
    test('biten iş otomatik tahsil edilir', () {
      final s0 = freshState(b).copyWith(
        managers: [
          for (final t in ManagerType.values)
            ManagerCard(type: t, level: t == ManagerType.accountant ? 1 : 0),
        ],
      );
      final c = container(s0);
      final ctl = c.read(gameControllerProvider.notifier);
      final a = c.read(gameActionsProvider);
      final tender = tenderForTier(b, 1);
      final jobId = a.startJob(tender, tender.estimatedValue)!;
      var guard = 0;
      while (c.read(gameStateProvider).jobById(jobId)?.status !=
          JobStatus.paid) {
        ctl.advance(1);
        expect(++guard, lessThan(10000));
      }
      final s = c.read(gameStateProvider);
      expect(s.finishedJobs, isEmpty);
      expect(s.company.cash, greaterThan(s0.company.cash));
      expect(s.vehicles.every((v) => v.isIdle), isTrue);
      // Arayüz sonradan çağırırsa aynı döküm döner, çift ödeme yok.
      final cash = s.company.cash;
      a.collectPayment(jobId);
      expect(c.read(gameStateProvider).company.cash, cash);
    });
  });
}
