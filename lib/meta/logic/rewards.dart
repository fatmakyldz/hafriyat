// Ajan 6 — çark ve görev ödüllerinin saf hesapları (birim testli).
import 'dart:math' as math;

import '../../core/core.dart';

/// "Tipik iş değeri": oyuncunun elemanlı filosuyla alabileceği, açılmış en yüksek
/// kademenin en iyi açık bölgedeki tahmini bedelinin `wheel.typicalJobFraction` oranı.
/// Kademe seçimi ihale panosuyla aynı kuraldır (unlockLevel ≤ seviye ve asgari filo).
int typicalJobValue(BalanceConfig balance, GameState state) {
  int crewed(String role) => state.vehicles
      .where((v) => v.hasCrew && balance.vehicles[v.type]!.role == role)
      .length;
  final haul = crewed('haul'), dig = crewed('dig');
  TierSpec tier = balance.tiers.first;
  for (final t in balance.tiers) {
    if (t.unlockLevel <= state.company.level &&
        t.minHaul <= haul &&
        t.minDig <= dig &&
        t.tier >= tier.tier) {
      tier = t;
    }
  }
  var mult = balance.region(balance.start.s('regionId')).priceMult;
  for (final r in balance.regions) {
    if (state.company.unlockedRegionIds.contains(r.id)) {
      mult = math.max(mult, r.priceMult);
    }
  }
  final value = tier.volumeM3 * tier.unitPrice * mult;
  return (value * balance.wheel.d('typicalJobFraction')).round();
}

/// Çark dilimlerinin ₺ ödülleri (rewardsAsJobsWorth × tipik iş değeri).
List<int> wheelRewards(BalanceConfig balance, int typicalValue) => [
  for (final f in balance.wheel.dList('rewardsAsJobsWorth'))
    (f * typicalValue).round(),
];

/// Ağırlıklı seçim. [roll] 0 ≤ roll < 1 (Random.nextDouble()).
int pickWeighted(List<double> weights, double roll) {
  final total = weights.fold<double>(0, (a, w) => a + w);
  var acc = 0.0;
  final target = roll * total;
  for (var i = 0; i < weights.length; i++) {
    acc += weights[i];
    if (target < acc) return i;
  }
  return weights.length - 1;
}

/// Bugün kalan bedava çevirme.
int freeSpinsLeft(BalanceConfig balance, DailyState daily) =>
    math.max(0, balance.wheel.i('freeSpinsPerDay') - daily.freeSpinsUsed);

/// Bugün kalan reklamlı çevirme.
int adSpinsLeft(BalanceConfig balance, DailyState daily) =>
    math.max(0, balance.wheel.i('adSpinsPerDay') - daily.adSpinsUsed);

/// "Sen yokken" kasaya girecek tutar ([multiplier] ödüllü reklam 2 katı).
/// GameActions.takeOfflineReport ile aynı kural: çarpan en az 1.
int offlinePayout(OfflineReport report, int multiplier) =>
    report.cash * math.max(1, multiplier);
