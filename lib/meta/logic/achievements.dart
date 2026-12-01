// Ajan 6 — başarım tanımları ve saf değerlendirici (Aşama 5, birim testli).
// Tanımlar balance.json → achievements.list: { id, type, target, reward }.
import 'dart:math' as math;

import '../../core/core.dart';

/// Başarım sayaç türü; adlar balance.json'daki "type" değerleridir.
enum AchievementType {
  tendersWon,
  totalDugM3,
  jobsCompleted,
  bestCombo,
  goldenBuckets,
  purchases,

  /// Filo boyutu (sahip + kiralık araç sayısı).
  vehicles,
  companyLevel,

  /// Ters sayaç: sıralamada [AchievementDef.target]. sıra ve üstüne çıkınca açılır.
  rank,
  prestigeResets,
  reputationEarned,
  cash,
  managersOwned,
  constructionsSold,
}

class AchievementDef {
  const AchievementDef({
    required this.id,
    required this.type,
    required this.target,
    required this.reward,
  });

  final String id;
  final AchievementType type;
  final int target;
  final int reward;

  /// Sıra gibi "küçük olan iyi" sayaçlar.
  bool get inverse => type == AchievementType.rank;
}

/// balance.json → achievements.list okunur (sıra korunur).
List<AchievementDef> achievementDefs(BalanceConfig balance) => [
  for (final s in balance.achievements.subList('list'))
    AchievementDef(
      id: s.s('id'),
      type: AchievementType.values.byName(s.s('type')),
      target: s.i('target'),
      reward: s.i('reward'),
    ),
];

/// Değerlendirmenin girdileri. Sıra Economy'den gelir (saf kalsın diye dışarıdan verilir);
/// [constructionsSold] durumda sayaç olmadığı için oturumda görülen satışlardır.
class AchievementInputs {
  const AchievementInputs({
    required this.state,
    required this.rank,
    this.constructionsSold = 0,
  });

  final GameState state;
  final int rank;
  final int constructionsSold;
}

/// Sayacın şu anki değeri.
double achievementValue(AchievementType type, AchievementInputs input) {
  final s = input.state;
  final stats = s.company.stats;
  return switch (type) {
    AchievementType.tendersWon => stats.tendersWon.toDouble(),
    AchievementType.totalDugM3 => s.company.totalDugM3,
    AchievementType.jobsCompleted => stats.jobsCompleted.toDouble(),
    AchievementType.bestCombo => stats.bestCombo.toDouble(),
    AchievementType.goldenBuckets => stats.goldenBuckets.toDouble(),
    AchievementType.purchases => stats.purchases.toDouble(),
    AchievementType.vehicles => s.vehicles.length.toDouble(),
    AchievementType.companyLevel => s.company.level.toDouble(),
    AchievementType.rank => input.rank.toDouble(),
    AchievementType.prestigeResets => s.holding.resets.toDouble(),
    AchievementType.reputationEarned => s.holding.reputationEarned.toDouble(),
    AchievementType.cash => s.company.cash.toDouble(),
    AchievementType.managersOwned =>
      s.managers.where((m) => m.owned).length.toDouble(),
    AchievementType.constructionsSold => input.constructionsSold.toDouble(),
  };
}

/// Hedef sağlandı mı (rank: 1 ≤ sıra ≤ hedef).
bool achievementReached(AchievementDef def, AchievementInputs input) {
  final v = achievementValue(def.type, input);
  if (def.inverse) return v >= 1 && v <= def.target;
  return v >= def.target;
}

/// 0..1 ilerleme. rank: hedef / sıra (20. sıradan hedef 5 → 0,25).
double achievementProgress(AchievementDef def, AchievementInputs input) {
  if (achievementReached(def, input)) return 1;
  final v = achievementValue(def.type, input);
  if (def.inverse) return v <= 0 ? 0 : (def.target / v).clamp(0.0, 1.0);
  if (def.target <= 0) return 1;
  return (v / def.target).clamp(0.0, 1.0);
}

/// Açık olmayıp hedefi sağlanmış başarımlar (tanım sırasıyla).
List<AchievementDef> newlyReached(
  List<AchievementDef> defs,
  AchievementInputs input,
  Iterable<String> unlocked,
) {
  final open = unlocked.toSet();
  return [
    for (final d in defs)
      if (!open.contains(d.id) && achievementReached(d, input)) d,
  ];
}

/// Bina satışı: önceki durumda hazır olan bir proje yeni durumda yok
/// (holding devrinde projeler silinir; o geçiş satış sayılmaz).
int soldBetween(GameState before, GameState after) {
  if (after.holding.resets != before.holding.resets) return 0;
  final now = {for (final c in after.constructions) c.id};
  return before.constructions
      .where((c) => c.phase == ConstructionPhase.ready && !now.contains(c.id))
      .length;
}

/// Game Center başarım kimliği: gameCenter.achievementPrefix + id.
String gameCenterAchievementId(BalanceConfig balance, String id) =>
    balance.gameCenter.s('achievementPrefix') + id;

/// "Toplam kazılan m³" liderlik skoru: bu dönemin hacmi + önceki dönemlerin alt sınır
/// tahmini. Önceki dönemlerde kazanılan İtibar R = k·Σ√xᵢ (k =
/// prestige.reputationPerSqrtM3) olduğundan, r devirde Σxᵢ ≥ (R/k)² / r; eşit dönemlerde
/// tam değerdir. Game Center en iyi skoru tuttuğu için skor devirde geri düşmez.
int totalDugScore(BalanceConfig balance, GameState state) {
  final h = state.holding;
  var prior = 0.0;
  if (h.resets > 0 && h.reputationEarned > 0) {
    final k = balance.prestige.d('reputationPerSqrtM3');
    if (k > 0) {
      final sumSqrt = h.reputationEarned / k;
      prior = sumSqrt * sumSqrt / h.resets;
    }
  }
  return math.max(0, (state.company.totalDugM3 + prior).round());
}
