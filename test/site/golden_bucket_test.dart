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
}
