// Ajan 5 — sonraki hedef (Bölüm 14.4): oyuncu her an bir sonraki somut hedefi görür.
// Saf hesap; arayüz yalnızca metne çevirir.
import '../../core/core.dart';

enum NextGoalKind {
  /// Bir sonraki şirket seviyesine kalan hacim.
  level,

  /// Sıralamada bir üstteki firmayı geçmek için kalan hacim.
  rank,

  /// Holding devri şartları sağlandı.
  prestigeReady,
}

class NextGoal {
  const NextGoal(this.kind, {this.target = 0, this.remainingM3 = 0});

  final NextGoalKind kind;

  /// Hedef seviye ya da hedef sıra.
  final int target;

  /// Hedefe kalan hacim (m³, > 0).
  final double remainingM3;

  /// Dokununca gidilecek sekme.
  ShellTab get tab => ShellTab.company;

  @override
  bool operator ==(Object other) =>
      other is NextGoal &&
      other.kind == kind &&
      other.target == target &&
      other.remainingM3 == remainingM3;

  @override
  int get hashCode => Object.hash(kind, target, remainingM3);
}

/// Sıradaki hedef: önce seviye (devir şartı prestige.minLevel'e kadar), sonra
/// sıralamada ilk prestige.maxRank'e tırmanış, en sonda holding devri.
/// [rank] Economy.playerRank'ten gelir (tek doğruluk kaynağı).
NextGoal nextGoalFor(GameState state, BalanceConfig balance, int rank) {
  final thresholds = balance.company.dList('levelThresholdsM3');
  final minLevel = balance.prestige.i('minLevel');
  final maxRank = balance.prestige.i('maxRank');
  final level = state.company.level;
  final total = state.company.totalDugM3;

  if (level < minLevel && level < thresholds.length) {
    return NextGoal(
      NextGoalKind.level,
      target: level + 1,
      remainingM3: _atLeastOne(thresholds[level] - total),
    );
  }
  if (rank > maxRank) {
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
  return const NextGoal(NextGoalKind.prestigeReady);
}

double _atLeastOne(double v) => v < 1 ? 1 : v.ceilToDouble();
