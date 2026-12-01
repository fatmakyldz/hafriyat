// Ajan 5 — sonraki hedef (Bölüm 14.4): oyuncu her an bir sonraki somut hedefi görür.
// Saf hesap; arayüz yalnızca metne çevirir.
import '../../core/core.dart';

enum NextGoalKind {
  /// Bir sonraki şirket seviyesine kalan hacim.
  level,

  /// Sıralamada bir üstteki firmayı geçmek için kalan hacim.
  rank,

  /// En ucuz sıradaki holding yatırımına kalan İtibar.
  perk,

  /// Yeterli İtibar var: yatırım yapılabilir.
  perkReady,

  /// Sıralamada birinci ve tüm yatırımlar tamam.
  leader,
}

class NextGoal {
  const NextGoal(this.kind, {this.target = 0, this.remainingM3 = 0});

  final NextGoalKind kind;

  /// Hedef seviye, hedef sıra ya da yatırıma kalan İtibar.
  final int target;

  /// Hedefe kalan hacim (m³, > 0).
  final double remainingM3;

  /// Dokununca gidilecek sekme.
  ShellTab get tab => ShellTab.company;

  /// Dokununca Holding ekranı açılsın mı.
  bool get opensHolding =>
      kind == NextGoalKind.perk || kind == NextGoalKind.perkReady;

  @override
  bool operator ==(Object other) =>
      other is NextGoal &&
      other.kind == kind &&
      other.target == target &&
      other.remainingM3 == remainingM3;

  @override
  int get hashCode => Object.hash(kind, target, remainingM3);
}

/// Sıradaki hedef: önce şirket seviyesi, sonra sıralamada birinciliğe tırmanış;
/// bir yatırım alınabiliyorsa o öne çıkar, en sonda sıradaki yatırıma kalan İtibar.
/// [rank] Economy.playerRank'ten gelir (tek doğruluk kaynağı). Holding devri (sıfırlama)
/// v1.1'de kaldırıldı; hedef şeridi devir göstermez.
NextGoal nextGoalFor(GameState state, BalanceConfig balance, int rank) {
  final thresholds = balance.company.dList('levelThresholdsM3');
  final level = state.company.level;
  final total = state.company.totalDugM3;
  final cheapest = _cheapestPerkCost(state.holding, balance);
  final reputation = state.holding.reputation;

  if (cheapest != null && reputation >= cheapest) {
    return const NextGoal(NextGoalKind.perkReady);
  }
  if (level < thresholds.length) {
    return NextGoal(
      NextGoalKind.level,
      target: level + 1,
      remainingM3: _atLeastOne(thresholds[level] - total),
    );
  }
  if (rank > 1) {
    final above = state.rivals.map((r) => r.totalDugM3).toList()
      ..sort((a, b) => b.compareTo(a));
    // Oyuncunun üstünde rank-1 firma var; hemen üstteki above[rank-2].
    final index = (rank - 2).clamp(0, above.isEmpty ? 0 : above.length - 1);
    final gap = above.isEmpty ? 1.0 : above[index] - total;
    return NextGoal(
      NextGoalKind.rank,
      target: rank - 1,
      remainingM3: _atLeastOne(gap),
    );
  }
  if (cheapest != null) {
    return NextGoal(NextGoalKind.perk, target: cheapest - reputation);
  }
  return const NextGoal(NextGoalKind.leader);
}

/// Azamide olmayan yatırımların bir sonraki seviye bedellerinin en küçüğü (perks bölümü).
int? _cheapestPerkCost(HoldingState holding, BalanceConfig balance) {
  final perks = balance.perks;
  final maxLevel = perks.i('maxLevel');
  int? best;
  for (final p in HoldingPerk.values) {
    if (!perks.has(p.name)) continue;
    final level = holding.perk(p);
    final costs = perks.sub(p.name).iList('costByLevel');
    if (level >= maxLevel || level >= costs.length) continue;
    final cost = costs[level];
    if (best == null || cost < best) best = cost;
  }
  return best;
}

double _atLeastOne(double v) => v < 1 ? 1 : v.ceilToDouble();
