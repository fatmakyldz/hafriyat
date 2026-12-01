// Ajan 1 — Aşama 6: ilçeler, zemin, döküm uzaklığı, dar sokak, İtibar, şubeler.
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';
import 'package:hafriyat_patronu/core/engine/game_controller.dart';

import 'helpers.dart';

void main() {
  final b = loadBalance();
  final city = loadCity();
  final eco = DefaultEconomy(b, city: city);
  final plain = DefaultEconomy(b);
  final dt = b.clock.d('tickMs') / 1000;
  final pay = b.payment;

  District narrow() => city.districts.firstWhere((d) => d.narrowStreets);
  District wide() =>
      city.districts.firstWhere((d) => !d.narrowStreets && d.dumpKm > 0);

  Tender tenderIn(
    District d, {
    SoilType soil = SoilType.clay,
    String id = 't1',
    bool invited = false,
    String? clientId,
  }) {
    final t = b.tier(1);
    return Tender(
      id: id,
      tier: 1,
      regionId: d.id,
      volumeM3: t.volumeM3,
      durationSec: t.durationSec,
      estimatedValue: (t.volumeM3 * t.unitPrice).round(),
      minHaul: t.minHaul,
      minDig: t.minDig,
      soil: soil,
      neighborhood: d.neighborhoods.first,
      invited: invited,
      invitedPrice: invited ? (t.volumeM3 * t.unitPrice).round() : null,
      clientId: clientId,
    );
  }

  Job jobIn(GameState s, District d, {SoilType soil = SoilType.clay}) => Job(
    id: 'job_x',
    tier: 1,
    regionId: d.id,
    volumeM3: 500,
    contractPrice: 180000,
    durationSec: 90,
    vehicleIds: [for (final v in s.vehicles) v.id],
    elapsedSec: 60,
    dugM3: 500,
    status: JobStatus.finished,
    soil: soil,
  );

  /// Başlangıç kamyonunu (elemanıyla) tıra çevirir.
  GameState truckToTir(GameState s) => s.copyWith(
    vehicles: [
      for (final v in s.vehicles)
        v.type == VehicleType.truck
            ? Vehicle(
                id: v.id,
                type: VehicleType.tir,
                staffId: v.staffId,
                rented: v.rented,
              )
            : v,
    ],
  );

  group('ilçe çarpanı ve döküm uzaklığı', () {
    test('districtPriceMult veriden; bilinmeyen ilçe ve şehirsiz 1', () {
      final d = city.districts.firstWhere((d) => d.priceMult != 1);
      expect(eco.districtPriceMult(d.id), d.priceMult);
      expect(eco.districtPriceMult('yok_boyle_ilce'), 1.0);
      expect(plain.districtPriceMult(d.id), 1.0);
    });

    test('döküm gideri = (m³ bedeli + km × km bedeli) × hacim', () {
      final s = freshState(b);
      final d = wide();
      final job = jobIn(s, d);
      final withKm = eco.computePayment(job, s).dumpCost;
      final base = plain.computePayment(job, s).dumpCost;
      expect(base, (pay.d('dumpCostPerM3') * 500).round());
      expect(
        withKm,
        ((pay.d('dumpCostPerM3') + pay.d('dumpCostPerKmPerM3') * d.dumpKm) *
                500)
            .round(),
      );
      expect(withKm, greaterThan(base));
      // Döküm sahası sahibi döküm ödemez (uzaklık dahil).
      final owner = s.copyWith(dumpSiteOwned: true);
      expect(eco.computePayment(job, owner).dumpCost, 0);
    });
  });

  group('zemin', () {
    test('autoDigRate zemin hız çarpanını uygular', () {
      final s = freshState(b);
      final d = wide();
      final clay = eco.autoDigRate(jobIn(s, d), s);
      for (final soil in SoilType.values) {
        final mult = b.soil.sub(soil.name).d('speedMult');
        expect(eco.soilSpeedMult(soil), mult);
        expect(
          eco.autoDigRate(jobIn(s, d, soil: soil), s),
          closeTo(clay * mult / b.soil.sub('clay').d('speedMult'), 1e-9),
        );
      }
      expect(
        eco.autoDigRate(jobIn(s, d, soil: SoilType.rock), s),
        lessThan(clay),
      );
    });

    test('soilPriceMult veriden; kaya en pahalı', () {
      for (final soil in SoilType.values) {
        expect(eco.soilPriceMult(soil), b.soil.sub(soil.name).d('priceMult'));
      }
      expect(
        eco.soilPriceMult(SoilType.rock),
        greaterThan(eco.soilPriceMult(SoilType.clay)),
      );
    });
  });

  group('dar sokak', () {
    test('dar sokaklı ilçede tır seçilmez, kamyon seçilir', () {
      final s = freshState(b);
      final withTir = s.copyWith(
        staff: [
          ...s.staff,
          const Staff(id: 'st_t', role: StaffRole.driver, stars: 1),
        ],
        vehicles: [
          ...s.vehicles,
          const Vehicle(id: 'v_tir', type: VehicleType.tir, staffId: 'st_t'),
        ],
      );
      final narrowPick = eco.pickVehiclesFor(tenderIn(narrow()), withTir);
      expect(narrowPick.map((v) => v.type), isNot(contains(VehicleType.tir)));
      expect(narrowPick.map((v) => v.type), contains(VehicleType.truck));
      // Geniş sokakta en hızlı taşıyıcı (tır) seçilir.
      final widePick = eco.pickVehiclesFor(tenderIn(wide()), withTir);
      expect(widePick.map((v) => v.type), contains(VehicleType.tir));
    });

    test('yalnızca tır varsa dar sokakta canTake false', () {
      final s = truckToTir(freshState(b));
      expect(eco.canTake(tenderIn(narrow()), s), isFalse);
      expect(eco.pickVehiclesFor(tenderIn(narrow()), s), isEmpty);
      expect(eco.canTake(tenderIn(wide()), s), isTrue);
      // Şehir verisi yoksa dar sokak yok.
      expect(plain.canTake(tenderIn(narrow()), s), isTrue);
    });
  });

  test('estimateCost = dokunmadan biten işin gideri (kaya + döküm km)', () {
    final c = makeContainer(
      balance: b,
      repo: InMemorySaveRepository(),
      city: city,
    );
    addTearDown(c.dispose);
    final ctl = c.read(gameControllerProvider.notifier);
    final d = wide();
    final tender = tenderIn(d, soil: SoilType.rock);
    final estimate = eco.estimateCost(tender, c.read(gameStateProvider));
    final clayEstimate = eco.estimateCost(
      tenderIn(d),
      c.read(gameStateProvider),
    );
    expect(estimate, greaterThan(clayEstimate));
    final jobId = ctl.startJob(tender, tender.estimatedValue)!;
    final started = c.read(gameStateProvider).jobById(jobId)!;
    expect(started.soil, SoilType.rock);
    expect(started.neighborhood, d.neighborhoods.first);
    var guard = 0;
    while (c.read(gameStateProvider).jobById(jobId)!.status ==
        JobStatus.active) {
      ctl.advance(dt);
      expect(++guard, lessThan(100000));
    }
    final s = c.read(gameStateProvider);
    final p = eco.computePayment(s.jobById(jobId)!, s);
    expect(p.expenses, closeTo(estimate, 2));
    expect(
      p.dumpCost,
      ((pay.d('dumpCostPerM3') + pay.d('dumpCostPerKmPerM3') * d.dumpKm) *
              tender.volumeM3)
          .round(),
    );
  });

  group('reputationForJob', () {
    final r = b.reputation;
    final tiers = r.dList('perJobByTier');

    test('erken bitiş primli, geç bitiş kesintili; ilçe çarpanı üslü', () {
      final s = freshState(b);
      final d = city.districts.reduce(
        (a, x) => x.priceMult > a.priceMult ? x : a,
      );
      final early = jobIn(s, d); // elapsed 60 ≤ 90
      final factor =
          tiers[0] * math.pow(d.priceMult, r.d('districtPriceExponent'));
      expect(
        eco.reputationForJob(early, s),
        math.max(1, (factor * (1 + r.d('earlyFinishBonus'))).round()),
      );
      final late = early.copyWith(elapsedSec: 200);
      expect(
        eco.reputationForJob(late, s),
        math.max(1, (factor * r.d('lateFinishMult')).round()),
      );
      expect(
        eco.reputationForJob(early, s),
        greaterThanOrEqualTo(eco.reputationForJob(late, s)),
      );
    });

    test('büyük kademe daha çok İtibar; en az 1', () {
      final s = freshState(b);
      final d = wide();
      final small = jobIn(s, d).copyWith(elapsedSec: 1000);
      expect(eco.reputationForJob(small, s), greaterThanOrEqualTo(1));
      final big = Job(
        id: 'big',
        tier: tiers.length,
        regionId: d.id,
        volumeM3: 1,
        contractPrice: 1,
        durationSec: 90,
        vehicleIds: const [],
        elapsedSec: 10,
      );
      expect(
        eco.reputationForJob(big, s),
        greaterThan(eco.reputationForJob(jobIn(s, d), s)),
      );
    });
  });

  group('collectPayment İtibar ve müdavimlik', () {
    test(
      'İtibar eklenir, işverenin müdavimliği artar, doğrudan iş sayılır',
      () {
        final c = makeContainer(
          balance: b,
          repo: InMemorySaveRepository(),
          city: city,
        );
        addTearDown(c.dispose);
        final ctl = c.read(gameControllerProvider.notifier);
        const client = Client(
          id: 'cl_1',
          nameIndex: 0,
          type: ClientType.contractor,
          districtId: 'kartal',
        );
        ctl.addClient(client);
        ctl.addClient(
          const Client(
            id: 'cl_1',
            nameIndex: 5,
            type: ClientType.individual,
            districtId: 'pendik',
          ),
        );
        expect(c.read(gameStateProvider).clients.length, 1);
        expect(c.read(gameStateProvider).clients.single.nameIndex, 0);

        final tender = tenderIn(wide(), invited: true, clientId: client.id);
        final jobId = ctl.startJob(tender, tender.invitedPrice!)!;
        var s = c.read(gameStateProvider);
        expect(s.company.stats.directJobsTaken, 1);
        expect(s.company.stats.tendersWon, 0);
        expect(s.jobById(jobId)!.clientId, client.id);

        ctl.finishJobInstantly(jobId);
        s = c.read(gameStateProvider);
        final expected = eco.reputationForJob(s.jobById(jobId)!, s);
        expect(expected, greaterThan(0));
        ctl.collectPayment(jobId);
        s = c.read(gameStateProvider);
        expect(s.holding.reputation, expected);
        expect(s.holding.reputationEarned, expected);
        expect(s.clientById(client.id)!.loyalty, 1);

        // Önbellekten tekrar çağrı İtibarı ikiye katlamaz.
        ctl.collectPayment(jobId);
        expect(c.read(gameStateProvider).holding.reputation, expected);
      },
    );
  });

  group('ilçe seçimi ve şubeler', () {
    ProviderContainer setup([GameState? initial]) {
      final c = makeContainer(
        balance: b,
        repo: InMemorySaveRepository(),
        initial: initial,
        city: city,
      );
      addTearDown(c.dispose);
      return c;
    }

    test('chooseHomeDistricts: yalnızca bir kez, 1–3 geçerli ilçe', () {
      final c = setup();
      final ctl = c.read(gameControllerProvider.notifier);
      expect(c.read(gameStateProvider).company.unlockedRegionIds, isEmpty);
      expect(ctl.chooseHomeDistricts(const []), isFalse);
      expect(ctl.chooseHomeDistricts(const ['yok_boyle']), isFalse);
      expect(
        ctl.chooseHomeDistricts(const ['kartal', 'pendik', 'maltepe', 'sisli']),
        isFalse,
      );
      expect(ctl.chooseHomeDistricts(const ['kartal', 'kartal']), isFalse);
      expect(c.read(gameStateProvider).company.unlockedRegionIds, isEmpty);
      expect(
        ctl.chooseHomeDistricts(const ['kartal', 'pendik', 'kadikoy']),
        isTrue,
      );
      expect(c.read(gameStateProvider).company.unlockedRegionIds, [
        'kartal',
        'pendik',
        'kadikoy',
      ]);
      expect(ctl.chooseHomeDistricts(const ['sisli']), isFalse);
      expect(c.read(gameStateProvider).company.unlockedRegionIds.length, 3);
    });

    test('openBranch bedeli kasa + İtibar; üstel artar', () {
      final br = b.branches;
      final base = freshState(b);
      final rich = base.copyWith(
        company: base.company.copyWith(
          cash: 1 << 40,
          unlockedRegionIds: const ['kartal', 'pendik', 'kadikoy'],
        ),
        holding: base.holding.copyWith(reputation: 100000),
      );
      expect(eco.branchCashCost(rich), br.i('cashCostBase'));
      expect(eco.branchReputationCost(rich), br.i('reputationCostBase'));

      final c = setup(rich);
      final ctl = c.read(gameControllerProvider.notifier);
      expect(ctl.openBranch('kartal'), isFalse); // zaten açık
      expect(ctl.openBranch('yok_boyle'), isFalse);
      expect(ctl.openBranch('sisli'), isTrue);
      var s = c.read(gameStateProvider);
      expect(s.company.unlockedRegionIds, contains('sisli'));
      expect(s.company.cash, rich.company.cash - br.i('cashCostBase'));
      expect(
        s.holding.reputation,
        rich.holding.reputation - br.i('reputationCostBase'),
      );
      // 5. ilçe: büyüme çarpanıyla.
      expect(
        eco.branchCashCost(s),
        (br.d('cashCostBase') * br.d('cashCostGrowth')).round(),
      );
      expect(
        eco.branchReputationCost(s),
        (br.d('reputationCostBase') * br.d('reputationCostGrowth')).round(),
      );

      // İtibar yetmezse açılmaz, durum değişmez.
      final poor = s.copyWith(holding: s.holding.copyWith(reputation: 0));
      final c2 = setup(poor);
      final ctl2 = c2.read(gameControllerProvider.notifier);
      expect(ctl2.openBranch('besiktas'), isFalse);
      s = c2.read(gameStateProvider);
      expect(s.company.unlockedRegionIds, isNot(contains('besiktas')));
      expect(s.company.cash, poor.company.cash);
    });

    test('ilçe seçilmeden şube açılmaz', () {
      final c = setup();
      final ctl = c.read(gameControllerProvider.notifier);
      expect(ctl.openBranch('kartal'), isFalse);
    });
  });

  test(
    'eski kayıt: bölge kimlikleri ilçe olarak kalır, sıralama ilçe açmaz',
    () {
      // Aşama 5 kaydı: eski bölge listesi, zemin/işveren alanı olmayan iş.
      final old = freshState(b);
      final json = old
          .copyWith(
            company: old.company.copyWith(
              unlockedRegionIds: const ['kartal', 'pendik'],
              totalDugM3: 1e9, // sıralamada birinci
            ),
          )
          .toJson();
      final loaded = GameState.fromJson(json);
      final c = makeContainer(
        balance: b,
        repo: InMemorySaveRepository(),
        initial: loaded,
        city: city,
      );
      addTearDown(c.dispose);
      final ctl = c.read(gameControllerProvider.notifier);
      ctl.advance(b.clock.d('rivalUpdateSec'));
      final s = c.read(gameStateProvider);
      expect(s.company.unlockedRegionIds, ['kartal', 'pendik']);
      for (final id in s.company.unlockedRegionIds) {
        expect(city.byId(id), isNotNull);
      }
      // İlçeler zaten seçilmiş: seçim ekranı tekrar kuramaz.
      expect(ctl.chooseHomeDistricts(const ['sisli']), isFalse);

      // Zemin alanı olmayan eski iş kaydı kil olarak okunur.
      final jobJson = jobWithAllVehicles(s).toJson()
        ..remove('soil')
        ..remove('neighborhood')
        ..remove('clientId');
      final job = Job.fromJson(jobJson);
      expect(job.soil, SoilType.clay);
      expect(job.clientId, isNull);
    },
  );
}
