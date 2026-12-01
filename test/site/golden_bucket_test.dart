import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/site/bonus/golden_bucket.dart';

void main() {
  final balance = BalanceConfig.fromJsonString(
    File(BalanceConfig.assetPath).readAsStringSync(),
  );
  final rules = GoldenBucketRules.fromBalance(balance);

  test('nakit her zaman cashMin..cashMax aralığında', () {
    final rng = math.Random(7);
    for (var i = 0; i < 2000; i++) {
      final c = rules.cash(rng);
      expect(c, inInclusiveRange(rules.cashMin, rules.cashMax));
    }
  });

  test('çıkma sıklığı goldenBucketChance\'a yakın', () {
    final rng = math.Random(11);
    const n = 20000;
    var hits = 0;
    for (var i = 0; i < n; i++) {
      if (rules.roll(rng)) hits++;
    }
    expect(hits / n, closeTo(rules.chance, 0.01));
  });

  test('holding yatırımı altın kova olasılığını (1 + etki) ile çarpar', () {
    const state = GameState(
      company: Company(cash: 0, level: 1, unlockedRegionIds: ['kartal']),
      vehicles: [],
      staff: [],
      managers: [],
      tenderBoard: [],
      jobs: [],
      rivals: [],
    );
    expect(goldenChanceMult(_PerkEconomy(0), state), 1);
    final mult = goldenChanceMult(_PerkEconomy(0.5), state);
    expect(mult, closeTo(1.5, 1e-9));

    final rng = math.Random(13);
    const n = 20000;
    var hits = 0;
    for (var i = 0; i < n; i++) {
      if (rules.roll(rng, chanceMult: mult)) hits++;
    }
    expect(hits / n, closeTo(rules.chance * 1.5, 0.01));
  });
}

/// Yalnızca perkEffect'i bilen sahte Economy.
class _PerkEconomy implements Economy {
  _PerkEconomy(this.golden);

  final double golden;

  @override
  double perkEffect(HoldingPerk perk, GameState state) =>
      perk == HoldingPerk.goldenChance ? golden : 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
