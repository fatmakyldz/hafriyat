// Ajan 1 — Aşama 7 (Bölüm 16): takvim ve ledger, iş geçmişi, firma sınıfı,
// ofis/garaj kapasiteleri, konut projeleri, eski kayıt uyumu.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';
import 'package:hafriyat_patronu/core/engine/game_controller.dart';
import 'package:hafriyat_patronu/core/engine/settle.dart';

import 'helpers.dart';

void main() {
  final b = loadBalance();
  final city = loadCity();
  final eco = DefaultEconomy(b, city: city);
  final daySec = b.clock.d('daySec');

  ({ProviderContainer c, GameController ctl, GameActions a}) boot(
    GameState initial, {
    FakeClock? clock,
  }) {
    final c = makeContainer(
      balance: b,
      repo: InMemorySaveRepository(),
      initial: initial,
      city: city,
      clock: clock,
    );
    addTearDown(c.dispose);
    return (
      c: c,
      ctl: c.read(gameControllerProvider.notifier),
      a: c.read(gameActionsProvider),
    );
  }

  GameState withCash(int cash, {int level = 1}) {
    final s = freshState(b);
    return s.copyWith(
      company: s.company.copyWith(
        cash: cash,
        level: level,
        unlockedRegionIds: const ['kartal', 'kadikoy', 'besiktas'],
      ),
    );
  }

  /// Hacmi 1 m³'e indirip dokunarak bitirir ve hakedişi alır.
  PaymentBreakdown quickJob(GameController ctl, String tenderId) {
    final id = ctl.startJob(tenderForTier(b, 1, id: tenderId), 180000)!;
    ctl.modifyJob(id, (j) => j.copyWith(volumeM3: 1));
    ctl.tapDig(id, 1);
    return ctl.collectPayment(id);
  }

  group('takvim ve ledger', () {
    test('clock.daySec dolunca gün kapanır, yeni gün kaydı açılır', () {
      final r = boot(withCash(1000));
      r.ctl.advance(daySec / 2);
      var s = r.c.read(gameStateProvider);
      expect(s.gameDay, 0);
      r.ctl.advance(daySec / 2 + 1);
      s = r.c.read(gameStateProvider);
      expect(s.gameDay, 1);
      expect(s.dayElapsedSec, closeTo(1, 1e-6));
      expect(s.ledger.last.day, 1);
    });

    test('ledger son keepDays günü tutar, en yeni sonda', () {
      final keep = b.dashboard.i('keepDays');
      final r = boot(withCash(1000));
      r.ctl.advance(daySec * (keep + 7));
      final s = r.c.read(gameStateProvider);
      expect(s.gameDay, keep + 7);
      expect(s.ledger.length, keep);
      expect(s.ledger.last.day, s.gameDay);
      for (var i = 1; i < s.ledger.length; i++) {
        expect(s.ledger[i].day, s.ledger[i - 1].day + 1);
      }
    });

    test('çevrimdışı süre (şef olmasa da) gün sayısını ilerletir', () {
      final initial = withCash(1000);
      final r = boot(
        initial,
        clock: FakeClock(
          initial.lastActiveAtMs + (daySec * 5 * 1000).round() + 10,
        ),
      );
      expect(r.c.read(gameStateProvider).gameDay, 5);
    });
  });

  group('gelir / gider kaydı', () {
    test('harcamalar gider, bonus ve ödüller gelir', () {
      final r = boot(withCash(100000000));
      final price = eco.vehiclePrice(VehicleType.truck);
      expect(r.a.buyVehicle(VehicleType.truck), isTrue);
      var today = r.c.read(gameStateProvider).ledger.last;
      expect(today.expenses, price);
      expect(today.income, 0);

      r.a.addCash(5000);
      r.a.addJobBonusCash('none', 700);
      today = r.c.read(gameStateProvider).ledger.last;
      expect(today.income, 5700);

      final cost = eco.officeUpgradeCost(r.c.read(gameStateProvider))!;
      expect(r.a.upgradeOffice(), isTrue);
      expect(r.c.read(gameStateProvider).ledger.last.expenses, price + cost);
    });

    test('hakediş: gelir − gider = kasaya giren; iş ve m³ sayılır', () {
      final r = boot(withCash(1000));
      final before = r.c.read(gameStateProvider);
      final p = quickJob(r.ctl, 't1');
      final s = r.c.read(gameStateProvider);
      final today = s.ledger.last;
      expect(today.expenses, p.expenses + p.leaseDeduction);
      expect(
        today.income - today.expenses,
        s.company.cash - before.company.cash,
      );
      expect(today.jobsCompleted, 1);
      expect(today.dugM3, closeTo(1, 1e-9));
      expect(today.reputation, greaterThan(0));
    });
  });

  group('iş geçmişi', () {
    test('collectPayment JobRecord yazar; son keepJobs tutulur', () {
      final r = boot(withCash(1000));
      final first = quickJob(r.ctl, 't0');
      var s = r.c.read(gameStateProvider);
      final rec = s.jobHistory.single;
      expect(rec.jobId, first.jobId);
      expect(rec.net, first.net);
      expect(rec.contractPrice, 180000);
      expect(rec.onTime, isTrue);
      expect(rec.finishedDay, s.gameDay);
      expect(rec.dugM3, closeTo(1, 1e-9));

      final keep = b.dashboard.i('keepJobs');
      for (var i = 1; i < keep + 3; i++) {
        quickJob(r.ctl, 't$i');
      }
      s = r.c.read(gameStateProvider);
      expect(s.jobHistory.length, keep);
      expect(s.jobHistory.first.jobId, isNot(first.jobId));
    });
  });

  group('firma sınıfı H → A', () {
    final th = b.company.dList('levelThresholdsM3');
    final to = b.company.iList('levelTurnover');
    final rp = b.company.iList('levelReputation');

    GameState at({double m3 = 0, int turnover = 0, int rep = 0}) {
      final s = withCash(0);
      return s.copyWith(
        company: s.company.copyWith(
          totalDugM3: m3,
          stats: s.company.stats.copyWith(totalEarned: turnover),
        ),
        holding: s.holding.copyWith(reputationEarned: rep),
      );
    }

    test('nextClassRequirements: sonraki indeks, azamide null', () {
      final r = eco.nextClassRequirements(at())!;
      expect(r.dugM3, th[1]);
      expect(r.turnover, to[1]);
      expect(r.reputation, rp[1]);
      final top = at();
      expect(
        eco.nextClassRequirements(
          top.copyWith(company: top.company.copyWith(level: th.length)),
        ),
        isNull,
      );
    });

    test('üç şart birlikte gerekir', () {
      expect(updateClass(eco, at(m3: th[1], turnover: to[1])).company.level, 1);
      expect(updateClass(eco, at(m3: th[1], rep: rp[1])).company.level, 1);
      expect(
        updateClass(eco, at(turnover: to[1], rep: rp[1])).company.level,
        1,
      );
      expect(
        updateClass(
          eco,
          at(m3: th[1], turnover: to[1], rep: rp[1]),
        ).company.level,
        2,
      );
      // Birden çok sınıf birden.
      expect(
        updateClass(
          eco,
          at(m3: th[3], turnover: to[3], rep: rp[3]),
        ).company.level,
        4,
      );
      expect(
        updateClass(
          eco,
          at(m3: th.last * 2, turnover: to.last * 2, rep: rp.last * 2),
        ).company.level,
        th.length,
      );
    });

    test('motor kazıyla şart tamamlanınca sınıf atlar; sınıf düşmez', () {
      final r = boot(at(m3: th[1] - 0.5, turnover: to[1], rep: rp[1]));
      quickJob(r.ctl, 't1');
      expect(r.c.read(gameStateProvider).company.level, 2);

      final old = at();
      final legacy = boot(
        old.copyWith(company: old.company.copyWith(level: 5)),
      );
      legacy.ctl.advance(1);
      expect(legacy.c.read(gameStateProvider).company.level, 5);
    });
  });

  group('ofis ve garaj', () {
    test('kapasiteler seviyeden gelir', () {
      final s = withCash(0);
      final sites = b.office.iList('maxSitesByLevel');
      final staff = b.office.iList('maxStaffByLevel');
      final veh = b.garage.iList('maxVehiclesByLevel');
      expect(eco.siteCapacity(s), sites[0]);
      expect(eco.staffCapacity(s), staff[0]);
      expect(eco.vehicleCapacity(s), veh[0]);
      final up = s.copyWith(officeLevel: 4, garageLevel: 3);
      expect(eco.siteCapacity(up), sites[3]);
      expect(eco.staffCapacity(up), staff[3]);
      expect(eco.vehicleCapacity(up), veh[2]);
    });

    test('canTake ofisin şantiye kapasitesini kullanır', () {
      final s = withCash(0);
      final t = tenderForTier(b, 1);
      expect(eco.canTake(t, s), isTrue);
      final busy = s.copyWith(jobs: [jobWithAllVehicles(s)]);
      // Yeni araç olmadan zaten alınamaz; kapasite tek başına sınırlar mı:
      final full = s.copyWith(
        jobs: [
          for (var i = 0; i < eco.siteCapacity(s); i++)
            Job(
              id: 'j$i',
              tier: 1,
              regionId: 'kartal',
              volumeM3: 1,
              contractPrice: 0,
              durationSec: 1,
              vehicleIds: const [],
            ),
        ],
      );
      expect(eco.canTake(t, busy), isFalse);
      expect(eco.canTake(t, full), isFalse);
      expect(eco.canTake(t, full.copyWith(officeLevel: 2)), isTrue);
    });

    test('garaj doluysa araç alınamaz (kiralık dahil)', () {
      final s = withCash(1 << 40);
      final cap = eco.vehicleCapacity(s);
      final r = boot(s);
      for (var i = s.vehicles.length; i < cap; i++) {
        expect(r.a.buyVehicle(VehicleType.truck, lease: i.isEven), isTrue);
      }
      final full = r.c.read(gameStateProvider);
      expect(full.vehicles.length, cap);
      expect(full.vehicles.any((v) => v.rented), isTrue);
      expect(r.a.buyVehicle(VehicleType.truck), isFalse);
      expect(r.a.buyVehicle(VehicleType.truck, lease: true), isFalse);
      expect(r.c.read(gameStateProvider).company.cash, full.company.cash);
      expect(r.a.upgradeGarage(), isTrue);
      expect(r.a.buyVehicle(VehicleType.truck), isTrue);
    });

    test('ofis doluysa eleman alınamaz', () {
      final s = withCash(1 << 40);
      final cap = eco.staffCapacity(s);
      final crew = [
        for (var i = 0; i < cap; i++)
          Staff(id: 'st$i', role: StaffRole.driver, stars: 1),
      ];
      const cand = Staff(id: 'cand', role: StaffRole.driver, stars: 1);
      final r = boot(
        s.copyWith(
          staff: crew,
          candidates: const [cand],
          candidatesRefreshAtMs: 1 << 50,
        ),
      );
      expect(r.a.hireStaff('cand'), isFalse);
      expect(r.c.read(gameStateProvider).staff.length, cap);
      expect(r.a.upgradeOffice(), isTrue);
      expect(r.a.hireStaff('cand'), isTrue);
    });

    test('yükseltme bedeli, azami seviye ve yetersiz kasa', () {
      final costs = b.office.iList('costByLevel');
      final max = b.office.i('maxLevel');
      final r = boot(withCash(costs.first - 1));
      expect(r.a.upgradeOffice(), isFalse);
      r.a.addCash(1);
      expect(r.a.upgradeOffice(), isTrue);
      var s = r.c.read(gameStateProvider);
      expect(s.officeLevel, 2);
      expect(s.company.cash, 0);
      expect(eco.officeUpgradeCost(s), costs[1]);

      final top = withCash(1 << 40)
          .copyWith(officeLevel: max, garageLevel: max);
      expect(eco.officeUpgradeCost(top), isNull);
      expect(eco.garageUpgradeCost(top), isNull);
      final r2 = boot(top);
      expect(r2.a.upgradeOffice(), isFalse);
      expect(r2.a.upgradeGarage(), isFalse);
      s = r2.c.read(gameStateProvider);
      expect(s.officeLevel, max);
      expect(s.company.cash, 1 << 40);
      final gCosts = b.garage.iList('costByLevel');
      final r3 = boot(withCash(gCosts.first));
      expect(r3.a.upgradeGarage(), isTrue);
      expect(r3.c.read(gameStateProvider).garageLevel, 2);
    });
  });

  group('konut projeleri', () {
    final types = b.projects.subList('types');
    final villa = types.firstWhere((t) => t.s('id') == 'villa');
    final apt = types.firstWhere((t) => t.s('id') == 'apartman');
    final mult = eco.districtPriceMult('kartal');

    test('hesaplar', () {
      expect(
        eco.projectLandCost('villa', 'kartal'),
        (villa.d('landPerUnit') * villa.i('units') * mult).round(),
      );
      final p = ConstructionProject(
        id: 'p',
        plotIndex: 0,
        jobId: 'j',
        phase: ConstructionPhase.foundation,
        buildingType: 'apartman',
        districtId: 'kartal',
        unitsTotal: apt.i('units'),
      );
      final f = apt.sub('phases').dList('foundation');
      expect(
        eco.projectPhaseCost(p, ConstructionPhase.foundation),
        (apt.d('unitPrice') * apt.i('units') * f.first * mult).round(),
      );
      expect(eco.projectPhaseCost(p, ConstructionPhase.sales), 0);
      expect(eco.projectUnitPrice(p), (apt.d('unitPrice') * mult).round());
      expect(eco.projectTypeUnlocked('villa', withCash(0)), isFalse);
      expect(
        eco.projectTypeUnlocked(
          'villa',
          withCash(0, level: villa.i('unlockLevel')),
        ),
        isTrue,
      );
      expect(eco.projectTypeUnlocked('yok', withCash(0, level: 8)), isFalse);
    });

    test('kilit, ilçe, kasa, filo yetmezse null ve durum değişmez', () {
      final land = eco.projectLandCost('villa', 'kartal');
      final locked = boot(withCash(land * 10));
      expect(locked.a.startProject('villa', 'kartal'), isNull);

      final ok = withCash(land * 10, level: 2);
      final r = boot(ok);
      expect(r.a.startProject('villa', 'sisli'), isNull); // ilçe açık değil
      expect(r.a.startProject('apartman', 'kartal'), isNull); // sınıf yetmez
      final poor = boot(withCash(land - 1, level: 2));
      expect(poor.a.startProject('villa', 'kartal'), isNull);
      final busy = boot(ok.copyWith(jobs: [jobWithAllVehicles(ok)]));
      expect(busy.a.startProject('villa', 'kartal'), isNull);
      final s = busy.c.read(gameStateProvider);
      expect(s.constructions, isEmpty);
      expect(s.company.cash, ok.company.cash);
      expect(s.ledger, isEmpty);
    });

    test('uçtan uca: arsa → hafriyat → temel → kaba → ince → satış → done', () {
      final s0 = withCash(1 << 40, level: 2);
      final r = boot(s0);
      final land = eco.projectLandCost('villa', 'kartal');
      final id = r.a.startProject('villa', 'kartal')!;
      var s = r.c.read(gameStateProvider);
      var p = s.constructions.single;
      expect(p.id, id);
      expect(p.phase, ConstructionPhase.excavation);
      expect(p.buildingType, 'villa');
      expect(p.districtId, 'kartal');
      expect(p.unitsTotal, villa.i('units'));
      expect(p.spent, land);
      expect(city.byId('kartal')!.neighborhoods, contains(p.neighborhood));
      final job = s.jobById(p.jobId)!;
      expect(job.constructionId, id);
      expect(job.contractPrice, 0);
      expect(job.volumeM3, villa.d('volumeM3'));
      expect(job.regionId, 'kartal');
      expect(s.company.cash, s0.company.cash - land);
      expect(s.ledger.last.expenses, land);
      expect(r.a.startProjectPhase(id), isFalse); // hafriyat sürüyor

      // Hafriyat (kendi filonla): bitince iş kapanır, gider kasadan düşer.
      final cashBefore = s.company.cash;
      var guard = 0;
      while (r.c.read(gameStateProvider).constructions.single.phase ==
          ConstructionPhase.excavation) {
        r.ctl.advance(1);
        expect(++guard, lessThan(100000));
      }
      s = r.c.read(gameStateProvider);
      p = s.constructions.single;
      expect(s.jobById(job.id)!.status, JobStatus.paid);
      expect(s.jobHistory, isEmpty);
      expect(p.phase, ConstructionPhase.foundation);
      expect(p.phaseStarted, isFalse);
      final excavationCost = cashBefore - s.company.cash;
      expect(excavationCost, greaterThan(0));
      expect(p.spent, land + excavationCost);

      // Bedel ödenmeden süre işlemez.
      r.ctl.advance(10000);
      expect(
        r.c.read(gameStateProvider).constructions.single.phase,
        ConstructionPhase.foundation,
      );

      var spent = p.spent;
      for (final (phase, next) in [
        (ConstructionPhase.foundation, ConstructionPhase.structure),
        (ConstructionPhase.structure, ConstructionPhase.finishing),
        (ConstructionPhase.finishing, ConstructionPhase.sales),
      ]) {
        s = r.c.read(gameStateProvider);
        p = s.constructions.single;
        expect(p.phase, phase);
        final cost = eco.projectPhaseCost(p, phase);
        expect(cost, greaterThan(0));
        expect(r.a.startProjectPhase(id), isTrue);
        expect(r.a.startProjectPhase(id), isFalse); // zaten başladı
        var after = r.c.read(gameStateProvider);
        expect(after.company.cash, s.company.cash - cost);
        spent += cost;
        expect(after.constructions.single.spent, spent);
        expect(after.constructions.single.phaseStarted, isTrue);
        final duration = villa.sub('phases').dList(phase.name).last;
        r.ctl.advance(duration - 1);
        expect(r.c.read(gameStateProvider).constructions.single.phase, phase);
        r.ctl.advance(1.5);
        after = r.c.read(gameStateProvider);
        expect(after.constructions.single.phase, next);
        expect(after.constructions.single.phaseStarted, isFalse);
      }

      // Satış: daireler günde salesPerDay × ilçe çarpanı hızıyla satılır.
      s = r.c.read(gameStateProvider);
      final unitPrice = eco.projectUnitPrice(s.constructions.single);
      final perDay = villa.d('salesPerDay') * mult;
      final days = (villa.i('units') / perDay).ceil() + 1;
      guard = 0;
      while (r.c.read(gameStateProvider).constructions.single.phase ==
          ConstructionPhase.sales) {
        r.ctl.advance(1);
        expect(++guard, lessThan(days * daySec + 10));
      }
      final end = r.c.read(gameStateProvider);
      p = end.constructions.single;
      final revenue = villa.i('units') * unitPrice;
      expect(p.phase, ConstructionPhase.done);
      expect(p.unitsSold, p.unitsTotal);
      expect(p.revenue, revenue);
      expect(end.company.cash, s.company.cash + revenue);
      expect(
        end.company.stats.totalEarned,
        s.company.stats.totalEarned + revenue,
      );
      expect(end.company.stats.constructionsSold, 1);
      final rep = b.reputation.sub('projectDoneByType').i('villa');
      expect(end.holding.reputationEarned, s.holding.reputationEarned + rep);
      final income = end.ledger.fold<int>(0, (a, d) => a + d.income);
      expect(income, greaterThanOrEqualTo(revenue));
      // done projede hiçbir şey değişmez.
      r.ctl.advance(daySec * 3);
      expect(r.c.read(gameStateProvider).constructions.single.revenue, revenue);
    });

    test('satış kesirli birikir (apartman)', () {
      final project = ConstructionProject(
        id: 'con_1',
        plotIndex: 0,
        jobId: 'job_0',
        phase: ConstructionPhase.sales,
        buildingType: 'apartman',
        districtId: 'kartal',
        unitsTotal: apt.i('units'),
      );
      final r = boot(withCash(0).copyWith(constructions: [project]));
      final perDay = apt.d('salesPerDay') * mult;
      r.ctl.advance(daySec);
      var s = r.c.read(gameStateProvider);
      expect(s.constructions.single.unitsSold, perDay.floor());
      expect(s.company.cash, perDay.floor() * eco.projectUnitPrice(project));
      r.ctl.advance(daySec * 2);
      s = r.c.read(gameStateProvider);
      expect(s.constructions.single.unitsSold, (perDay * 3).floor());
    });
  });

  group('eski kayıt uyumu', () {
    test('building → structure (süre işler), ready → sales; satış çalışır', () {
      final plot = b.construction.subList('plots').first;
      final base = withCash(1000);
      final json = base
          .copyWith(
            company: base.company.copyWith(level: 5),
            constructions: const [
              ConstructionProject(
                id: 'con_a',
                plotIndex: 0,
                jobId: 'job_a',
                phase: ConstructionPhase.building,
                buildElapsedSec: 10,
              ),
              ConstructionProject(
                id: 'con_b',
                plotIndex: 0,
                jobId: 'job_b',
                phase: ConstructionPhase.ready,
              ),
            ],
          )
          .toJson();
      // Aşama 7 öncesi kayıt: yeni alanlar yok.
      for (final k in [
        'gameDay',
        'dayElapsedSec',
        'ledger',
        'jobHistory',
        'officeLevel',
        'garageLevel',
      ]) {
        json.remove(k);
      }
      for (final c in json['constructions'] as List) {
        for (final k in [
          'buildingType',
          'districtId',
          'neighborhood',
          'phaseStarted',
          'unitsTotal',
          'unitsSold',
          'revenue',
          'spent',
        ]) {
          (c as Map).remove(k);
        }
      }
      final old = GameState.fromJson(json);
      final r = boot(old);
      var s = r.c.read(gameStateProvider);
      expect(s.gameDay, 0);
      expect(s.officeLevel, 1);
      expect(s.company.level, 5);
      final a = s.constructions.firstWhere((c) => c.id == 'con_a');
      final bb = s.constructions.firstWhere((c) => c.id == 'con_b');
      expect(a.phase, ConstructionPhase.structure);
      expect(a.phaseStarted, isTrue);
      expect(bb.phase, ConstructionPhase.sales);
      expect(r.a.startProjectPhase('con_a'), isFalse);

      r.ctl.advance(plot.d('buildSec'));
      s = r.c.read(gameStateProvider);
      expect(
        s.constructions.firstWhere((c) => c.id == 'con_a').phase,
        ConstructionPhase.sales,
      );
      final cash = s.company.cash;
      expect(r.a.sellConstruction('con_b'), isTrue);
      expect(r.a.sellConstruction('con_a'), isTrue);
      s = r.c.read(gameStateProvider);
      expect(s.constructions, isEmpty);
      expect(s.company.cash, cash + plot.i('salePrice') * 2);
      expect(s.company.level, 5);
    });
  });
}
