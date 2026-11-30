// Ajan 3 — altın kova kuralları (Bölüm 3.2). Saf; test/site/golden_bucket_test.dart.
import 'dart:math' as math;

import '../../core/core.dart';

class GoldenBucketRules {
  const GoldenBucketRules({
    required this.chance,
    required this.visibleSec,
    required this.cashMin,
    required this.cashMax,
  });

  factory GoldenBucketRules.fromBalance(BalanceConfig balance) {
    final s = balance.site;
    return GoldenBucketRules(
      chance: s.d('goldenBucketChance'),
      visibleSec: s.d('goldenBucketVisibleSec'),
      cashMin: s.i('goldenBucketCashMin'),
      cashMax: s.i('goldenBucketCashMax'),
    );
  }

  /// Her kovada altın kova çıkma ihtimali.
  final double chance;

  /// Ekranda kalma süresi (sn).
  final double visibleSec;
  final int cashMin;
  final int cashMax;

  /// Bu kova altın mı?
  bool roll(math.Random rng) => rng.nextDouble() < chance;

  /// Dokunulunca verilecek nakit: [cashMin]..[cashMax] (ikisi dahil).
  int cash(math.Random rng) {
    final lo = math.min(cashMin, cashMax), hi = math.max(cashMin, cashMax);
    return lo + rng.nextInt(hi - lo + 1);
  }
}
