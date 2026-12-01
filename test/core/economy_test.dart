// Ajan 1 — ekonomi motoru: hız, gider, tahmin, kâr göstergesi, araç seçimi, seviye, sıra.
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';

import 'helpers.dart';

void main() {
  final b = loadBalance();
  final eco = DefaultEconomy(b);
  final speeds = b.staff.dList('speedByStars');
  final wages = b.staff.dList('wagePerSecByStars');
  final truck = b.vehicles[VehicleType.truck]!;
  final exc20 = b.vehicles[VehicleType.excavator20]!;

  GameState withVehicles(GameState s, List<Vehicle> vs, List<Staff> st) =>
      s.copyWith(vehicles: vs, staff: st);

  group('yeni oyun', () {
    test('başlangıç: kasa, araçlar elemanlı, 4 yönetici, 19 bot, ilçe yok', () {
      final s = freshState(b);
      expect(s.company.cash, b.start.i('cash'));
      expect(s.vehicles.length, b.start.subList('vehicles').length);
      expect(s.vehicles.every((v) => v.hasCrew), isTrue);
      expect(s.staff.every((st) => st.vehicleId != null), isTrue);
      expect(s.managers.length, ManagerType.values.length);
      expect(s.managers.every((m) => m.level == 0), isTrue);
      expect(s.rivals.length, b.rivals.i('count'));
      expect(s.rivals.first.nameIndex, 1);
      expect(s.rivals.last.nameIndex, b.rivals.i('count'));
      // Aşama 6: ilçeler boş başlar (oyuncu ilçe seçim ekranında seçer).
      expect(s.company.unlockedRegionIds, isEmpty);
      expect(s.tenderBoard, isEmpty);
      expect(eco.playerRank(s), b.rivals.i('count') + 1);
    });
  });

  group('autoDigRate', () {
    test('başlangıç filosu: min(kazı, taşıma)', () {
      final s = freshState(b);
      final job = jobWithAllVehicles(s);
      final expected =
          (truck.haulM3PerSec < exc20.digM3PerSec
              ? truck.haulM3PerSec
              : exc20.digM3PerSec) *
          speeds[0];
      expect(eco.autoDigRate(job, s), closeTo(expected, 1e-9));
    });

    test('yıldız ve yükseltme çarpanı', () {
      final bonus = b.upgrades.d('statBonusPerLevel');
      final s = withVehicles(
        freshState(b),
        [
          const Vehicle(
            id: 'a',
            type: VehicleType.truck,
            staffId: 'd',
            level: 3,
          ),
          const Vehicle(id: 'b', type: VehicleType.excavator50, staffId: 'o'),
        ],
        [
          const Staff(
            id: 'd',
            role: StaffRole.driver,
            stars: 2,
            vehicleId: 'a',
          ),
          const Staff(
            id: 'o',
            role: StaffRole.operator,
            stars: 3,
            vehicleId: 'b',
          ),
        ],
      );
      final haul = truck.haulM3PerSec * speeds[1] * (1 + bonus * 2);
      final dig = b.vehicles[VehicleType.excavator50]!.digM3PerSec * speeds[2];
      expect(
        eco.autoDigRate(jobWithAllVehicles(s), s),
        closeTo(haul < dig ? haul : dig, 1e-9),
      );
    });

    test('loder taşımaya, dozer toplama ekler; elemansız araç sayılmaz', () {
      final loader = b.vehicles[VehicleType.loader]!;
      final dozer = b.vehicles[VehicleType.dozer]!;
      final exc50 = b.vehicles[VehicleType.excavator50]!;
      final s = withVehicles(
        freshState(b),
        [
          const Vehicle(id: 'a', type: VehicleType.truck, staffId: 'd'),
          const Vehicle(id: 'b', type: VehicleType.excavator50, staffId: 'o1'),
          const Vehicle(id: 'c', type: VehicleType.loader, staffId: 'o2'),
          const Vehicle(id: 'e', type: VehicleType.dozer, staffId: 'o3'),
          const Vehicle(id: 'f', type: VehicleType.tir), // elemansız
        ],
        [
          const Staff(
            id: 'd',
            role: StaffRole.driver,
            stars: 1,
            vehicleId: 'a',
          ),
          const Staff(
            id: 'o1',
            role: StaffRole.operator,
            stars: 1,
            vehicleId: 'b',
          ),
          const Staff(
            id: 'o2',
            role: StaffRole.operator,
            stars: 1,
            vehicleId: 'c',
          ),
          const Staff(
            id: 'o3',
            role: StaffRole.operator,
            stars: 1,
            vehicleId: 'e',
          ),
        ],
      );
      final haul = truck.haulM3PerSec * speeds[0] * (1 + loader.haulBoost);
      final dig = exc50.digM3PerSec * speeds[0];
      final expected = (haul < dig ? haul : dig) * (1 + dozer.siteBoost);
      expect(
        eco.autoDigRate(jobWithAllVehicles(s), s),
        closeTo(expected, 1e-9),
      );
    });

    test('elemansız filo 0', () {
      final s = freshState(b);
      final bare = s.copyWith(
        vehicles: [for (final v in s.vehicles) v.copyWith(staffId: () => null)],
      );
      expect(eco.autoDigRate(jobWithAllVehicles(bare), bare), 0);
    });

    test('yağmur süresince slowMult uygulanır', () {
      final s = freshState(b);
      final base = eco.autoDigRate(jobWithAllVehicles(s), s);
      final rainy = jobWithAllVehicles(
        s,
        elapsedSec: 5,
      ).copyWith(slowUntilSec: () => 10, slowMult: 0.8);
      expect(eco.autoDigRate(rainy, s), closeTo(base * 0.8, 1e-9));
      final after = rainy.copyWith(elapsedSec: 10);
      expect(eco.autoDigRate(after, s), closeTo(base, 1e-9));
    });
  });

  group('gider ve tahmin', () {
    test('expensePerSec = yakıt + kira (kiralık) + maaş', () {
      final s = freshState(b);
      final expected =
          truck.fuelPerSec + exc20.fuelPerSec + exc20.rentPerSec + 2 * wages[0];
      expect(
        eco.expensePerSec(jobWithAllVehicles(s), s),
        closeTo(expected, 1e-9),
      );
    });

    test('estimateCost = saniyelik gider × hacim/hız + döküm', () {
      final s = freshState(b);
      final t = tenderForTier(b, 1);
      final rate = eco.autoDigRate(jobWithAllVehicles(s), s);
      final perSec = eco.expensePerSec(jobWithAllVehicles(s), s);
      final expected =
          perSec * t.volumeM3 / rate +
          b.payment.d('dumpCostPerM3') * t.volumeM3;
      expect(eco.estimateCost(t, s), closeTo(expected, 3));
    });

    test('muhasebeci giderleri düşürür', () {
      final s = freshState(b);
      final t = tenderForTier(b, 1);
      final cut = b.managers.sub('accountant').dList('expenseCutByLevel')[0];
      final withAcc = s.copyWith(
        managers: [const ManagerCard(type: ManagerType.accountant, level: 1)],
      );
      expect(
        eco.estimateCost(t, withAcc),
        closeTo(eco.estimateCost(t, s) * (1 - cut), 3),
      );
    });
  });

  group('kâr göstergesi', () {
    test('profitMargin ve eşikler', () {
      final green = b.tender.d('profitGreenMinMargin');
      final yellow = b.tender.d('profitYellowMinMargin');
      expect(eco.profitMargin(0, 10), -1);
      expect(eco.profitMargin(1000, 800), closeTo(0.2, 1e-9));
      final cost = 100000;
      int bidFor(double m) => (cost / (1 - m)).ceil();
      expect(eco.profitLevel(bidFor(green + 0.01), cost), ProfitLevel.profit);
      expect(
        eco.profitLevel(bidFor((green + yellow) / 2), cost),
        ProfitLevel.breakEven,
      );
      expect(eco.profitLevel(cost ~/ 2, cost), ProfitLevel.loss);
    });

    test('kademe 1 tahmini bedelle başlangıç filosu yeşil', () {
      final s = freshState(b);
      final t = tenderForTier(b, 1);
      expect(
        eco.profitLevel(t.estimatedValue, eco.estimateCost(t, s)),
        ProfitLevel.profit,
      );
    });
  });

  group('araç seçimi ve sınırlar', () {
    test('başlangıç filosu kademe 1 alır, kademe 2 alamaz', () {
      final s = freshState(b);
      expect(eco.pickVehiclesFor(tenderForTier(b, 1), s).length, 2);
      expect(eco.canTake(tenderForTier(b, 1), s), isTrue);
      expect(eco.pickVehiclesFor(tenderForTier(b, 2), s), isEmpty);
      expect(eco.canTake(tenderForTier(b, 2), s), isFalse);
    });

    test('en hızlı kazıcı seçilir; meşgul ve elemansız araç seçilmez', () {
      final s = withVehicles(
        freshState(b),
        [
          const Vehicle(id: 'a', type: VehicleType.truck, staffId: 'd'),
          const Vehicle(id: 'b', type: VehicleType.excavator20, staffId: 'o1'),
          const Vehicle(id: 'c', type: VehicleType.excavator50, staffId: 'o2'),
          const Vehicle(
            id: 'e',
            type: VehicleType.excavator30,
            staffId: 'o3',
            jobId: 'j',
          ),
          const Vehicle(id: 'f', type: VehicleType.tir),
        ],
        [
          const Staff(
            id: 'd',
            role: StaffRole.driver,
            stars: 1,
            vehicleId: 'a',
          ),
          const Staff(
            id: 'o1',
            role: StaffRole.operator,
            stars: 1,
            vehicleId: 'b',
          ),
          const Staff(
            id: 'o2',
            role: StaffRole.operator,
            stars: 1,
            vehicleId: 'c',
          ),
          const Staff(
            id: 'o3',
            role: StaffRole.operator,
            stars: 1,
            vehicleId: 'e',
          ),
        ],
      );
      final picked = eco.pickVehiclesFor(tenderForTier(b, 1), s);
      expect(picked.map((v) => v.id), ['a', 'c']);
    });

    test('şantiye sınırı dolunca canTake false', () {
      final s = freshState(b);
      final busy = s.copyWith(jobs: [jobWithAllVehicles(s)]);
      final withIdle = busy.copyWith(
        vehicles: [
          for (final v in busy.vehicles) v.copyWith(jobId: () => null),
        ],
      );
      expect(eco.maxConcurrentSites(withIdle.company.level), 1);
      expect(eco.canTake(tenderForTier(b, 1), withIdle), isFalse);
    });

    test('seviye eşikleri ve şantiye sayısı', () {
      final th = b.company.dList('levelThresholdsM3');
      final sites = b.company.iList('maxSitesByLevel');
      expect(eco.companyLevelFor(0), 1);
      expect(eco.companyLevelFor(th[1] - 1), 1);
      expect(eco.companyLevelFor(th[1]), 2);
      expect(eco.companyLevelFor(th.last * 10), th.length);
      expect(eco.maxConcurrentSites(1), sites[0]);
      expect(eco.maxConcurrentSites(th.length), sites.last);
    });

    test('sıralama toplam hacimle', () {
      final s = freshState(b);
      final initial = b.rivals.dList('initialM3');
      final mid = s.copyWith(
        company: s.company.copyWith(totalDugM3: initial[4] + 1),
      );
      expect(eco.playerRank(mid), 5);
      final top = s.copyWith(
        company: s.company.copyWith(totalDugM3: initial[0] + 1),
      );
      expect(eco.playerRank(top), 1);
    });
  });
}
