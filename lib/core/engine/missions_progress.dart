// Ajan 1 — günlük görev ilerlemesi (saf). Arayüz (Ajan 6) ve claimMission aynı hesabı kullanır.
import '../models/models.dart';

/// Görevin şu anki ilerlemesi (0'ın altına inmez, hedefle sınırlanmaz).
/// reachCombo: daily.bestComboToday; diğerleri: ilgili sayaç − [Mission.baseline].
double missionProgress(Mission mission, GameState state) {
  final stats = state.company.stats;
  final double value = switch (mission.type) {
    MissionType.winTenders => stats.tendersWon - mission.baseline,
    MissionType.digM3 => state.company.totalDugM3 - mission.baseline,
    MissionType.completeJobs => stats.jobsCompleted - mission.baseline,
    MissionType.goldenBuckets => stats.goldenBuckets - mission.baseline,
    MissionType.reachCombo => state.daily.bestComboToday.toDouble(),
  };
  return value < 0 ? 0 : value;
}

/// Hedefe ulaşıldı mı (ödül alınmış olsa da).
bool missionComplete(Mission mission, GameState state) =>
    missionProgress(mission, state) >= mission.target;

/// Görevin bugünkü sayaç değeri — yeni görev verilirken baseline olarak yazılır.
/// reachCombo için 0 (günlük en iyi kombo doğrudan kullanılır).
double missionCounter(MissionType type, GameState state) {
  final stats = state.company.stats;
  return switch (type) {
    MissionType.winTenders => stats.tendersWon.toDouble(),
    MissionType.digM3 => state.company.totalDugM3,
    MissionType.completeJobs => stats.jobsCompleted.toDouble(),
    MissionType.goldenBuckets => stats.goldenBuckets.toDouble(),
    MissionType.reachCombo => 0,
  };
}
