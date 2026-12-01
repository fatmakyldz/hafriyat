// Ajan 2 — ihale içeriği: seçili ilçeler, adres, zemin, bedel formülü, kademe ve mega kilidi.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/tender/logic/tender_board.dart';

import 'fakes.dart';

void main() {
  final balance = loadBalance();
  final city = loadCity();
  final t = balance.tender;
  final megaTier = t.i('megaTier');
  final megaRank = t.i('megaUnlockRank');

  TenderBoardGenerator gen(int seed, {Economy? economy, int? rank}) =>
      TenderBoardGenerator(
        balance,
        random: Random(seed),
        city: city,
        economy: economy,
        rankOf: rank == null ? null : (_) => rank,
      );

  GameState bigFleet(GameState s) {
    final mega = balance.tier(megaTier);
    return s.copyWith(
      vehicles: [
        for (var i = 0; i < mega.minHaul; i++)
          Vehicle(id: 'h$i', type: VehicleType.truck, staffId: 'sh$i'),
        for (var i = 0; i < mega.minDig; i++)
          Vehicle(id: 'd$i', type: VehicleType.excavator20, staffId: 'sd$i'),
      ],
    );
  }

  group('bedel formülü', () {
    test('hacim × birim fiyat × economy.districtPriceMult × soilPriceMult', () {
      final economy = FakeEconomy(balance)
        ..districtMults = {'kadikoy': 1.4}
        ..soilMults = {SoilType.rock: 1.9, SoilType.soft: 0.9};
      final g = gen(1, economy: economy);
      final tier = balance.tier(2);
      final place = TenderPlace.district(city.byId('kadikoy')!);
      for (final soil in SoilType.values) {
        final x = g.build(
          tier: tier,
          place: place,
          volumeM3: 3100,
          soil: soil,
          id: 'a',
        );
        expect(
          x.estimatedValue,
          (3100 * tier.unitPrice * 1.4 * (economy.soilMults[soil] ?? 1))
              .round(),
        );
        expect(x.soil, soil);
        expect(x.invited, isFalse);
        expect(
          x.durationSec,
          (tier.durationSec * 3100 / tier.volumeM3).round(),
        );
      }
    });

    test('kayalı zemin killiden pahalı; ilçe çarpanı veriden', () {
      final g = gen(2);
      final tier = balance.tier(1);
      final d = city.byId('kadikoy')!;
      final place = TenderPlace.district(d);
      final clay = g.estimatedValue(tier, place, 500, SoilType.clay);
      final rock = g.estimatedValue(tier, place, 500, SoilType.rock);
      expect(
        clay,
        (500 *
                tier.unitPrice *
                d.priceMult *
                balance.soil.sub('clay').d('priceMult'))
            .round(),
      );
      expect(rock, greaterThan(clay));
    });

    test('teklif bedeli: tahmini × priceMult × (1 + müdavimlik bonusu)', () {
      final g = gen(3);
      final o = balance.offers;
      expect(g.offerPrice(100000, 0.9), 90000);
      expect(
        g.offerPrice(100000, 0.9, loyalty: 2),
        (100000 * 0.9 * (1 + 2 * o.d('loyaltyPriceBonusPerJob'))).round(),
      );
      // Bonus tavanı.
      expect(g.loyaltyBonus(1000), o.d('loyaltyPriceBonusMax'));
      expect(g.loyaltyBonus(0), 0);
    });
  });

  group('yer ve adres', () {
    test('yalnızca seçili ilçeler; mahalle, ada, parsel, zemin veriden', () {
      final g = gen(4);
      final ids = IdCounter();
      final state = stateWith(regions: ['kadikoy', 'besiktas', 'pendik']);
      final seenDistricts = <String>{};
      final seenSoils = <SoilType>{};
      for (var i = 0; i < 300; i++) {
        final x = g.generate(state, ids('tender'), nowMs: 1000)!;
        final d = city.byId(x.regionId)!;
        seenDistricts.add(d.id);
        seenSoils.add(x.soil);
        expect(['kadikoy', 'besiktas', 'pendik'], contains(x.regionId));
        expect(d.neighborhoods, contains(x.neighborhood));
        expect(x.ada, inInclusiveRange(100, 3000));
        expect(x.parsel, inInclusiveRange(1, 60));
        expect(d.soilWeights[x.soil]!, greaterThan(0));
        expect(x.announcedAtMs, 1000);
      }
      expect(seenDistricts.length, 3);
      expect(seenSoils.length, greaterThan(1));
    });

    test('ilçe seçilmemişse ihale üretilmez', () {
      final g = gen(5);
      expect(g.places(stateWith(regions: const []).company), isEmpty);
      expect(g.generate(stateWith(regions: const []), 'x'), isNull);
    });

    test('zemin ağırlıklarına göre: kayası yoksa kayalı gelmez', () {
      final g = gen(6);
      const place = TenderPlace(
        id: 'x',
        priceMult: 1,
        soilWeights: {SoilType.soft: 1, SoilType.clay: 0, SoilType.rock: 0},
      );
      for (var i = 0; i < 100; i++) {
        expect(g.pickSoil(place), SoilType.soft);
      }
    });
  });

  group('kademe', () {
    test('yalnızca açılmış kademe; küçük işler daha sık', () {
      final g = gen(7);
      final counts = <int, int>{};
      final state = stateWith(level: 3);
      for (var i = 0; i < 3000; i++) {
        final x = g.generate(state, 'x$i')!;
        expect(balance.tier(x.tier).unlockLevel, lessThanOrEqualTo(3));
        counts[x.tier] = (counts[x.tier] ?? 0) + 1;
      }
      expect(counts[1]!, greaterThan(counts[2]!));
      expect(counts[2]!, greaterThan(counts[3]!));
    });

    test('hacim volumeJitter içinde', () {
      final g = gen(8);
      final jitter = t.d('volumeJitter');
      for (var i = 0; i < 200; i++) {
        final x = g.generate(stateWith(level: 2), 'x$i')!;
        final tier = balance.tier(x.tier);
        expect(
          x.volumeM3,
          inInclusiveRange(
            (tier.volumeM3 * (1 - jitter)).floorToDouble(),
            (tier.volumeM3 * (1 + jitter)).ceilToDouble(),
          ),
        );
      }
    });

    test('mega: sıralamada üst sırada değilse gelmez', () {
      final g = gen(9, rank: megaRank + 1);
      final state = bigFleet(stateWith(level: 5));
      expect(g.megaUnlocked(state), isFalse);
      for (var i = 0; i < 200; i++) {
        expect(g.generate(state, 'x$i')!.tier, lessThan(megaTier));
      }
      expect(gen(9).megaUnlocked(state), isFalse);
    });

    test('mega: ilk megaUnlockRank içindeyse gelebilir', () {
      final g = gen(10, rank: megaRank);
      // Mega kademe A sınıfında (balance.tiers'taki unlockLevel) açılır (Bölüm 16.3).
      final aClass = balance.tiers
          .firstWhere((t) => t.tier == megaTier)
          .unlockLevel;
      final state = bigFleet(stateWith(level: aClass));
      expect(g.feasibleTier(state).tier, megaTier);
      final tiers = {
        for (var i = 0; i < 2000; i++) g.generate(state, 'x$i')!.tier,
      };
      expect(tiers, contains(megaTier));
    });
  });

  test('şehir verisi yoksa eski bölgeler (simülasyon yardımcısı)', () {
    final g = TenderBoardGenerator(balance, random: Random(11));
    final x = g.generate(stateWith(regions: const []), 'x')!;
    expect(x.regionId, balance.start.s('regionId'));
    final board = g.fill(stateWith(), IdCounter().call);
    expect(g.needsFill(board), isFalse);
  });

  group('kilitli kademe bilgisi (Bölüm 16.3)', () {
    test(
      'nextUnlockLevel: açılmamış ilk kademenin sınıfı; hepsi açıksa null',
      () {
        final g = gen(1);
        for (var level = 1; level <= balance.tiers.last.unlockLevel; level++) {
          final company = stateWith(level: level).company;
          final locked = [
            for (final tier in balance.tiers)
              if (tier.unlockLevel > level) tier.unlockLevel,
          ];
          expect(
            g.nextUnlockLevel(company),
            locked.isEmpty ? isNull : locked.reduce(min),
          );
          // Pano yalnızca açık kademelerden üretir.
          for (final tier in g.unlockedTiers(company)) {
            expect(tier.unlockLevel, lessThanOrEqualTo(level));
          }
        }
      },
    );
  });
}
