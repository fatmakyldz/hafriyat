// Ajan 0 — dondurulmuş sözleşme (Aşama 2 eki). Günlük çark, görevler, çevrimdışı özet.

/// Günlük görev türü. İlerleme = ilgili sayaç − [Mission.baseline]
/// (reachCombo için DailyState.bestComboToday doğrudan kullanılır).
enum MissionType { winTenders, digM3, reachCombo, completeJobs, goldenBuckets }

class Mission {
  const Mission({
    required this.id,
    required this.type,
    required this.target,
    required this.baseline,
    required this.reward,
    this.claimed = false,
  });

  final String id;
  final MissionType type;
  final int target;

  /// Görev verildiği andaki sayaç değeri.
  final double baseline;
  final int reward;
  final bool claimed;

  Mission copyWith({bool? claimed}) => Mission(
    id: id,
    type: type,
    target: target,
    baseline: baseline,
    reward: reward,
    claimed: claimed ?? this.claimed,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'target': target,
    'baseline': baseline,
    'reward': reward,
    'claimed': claimed,
  };

  factory Mission.fromJson(Map<String, dynamic> j) => Mission(
    id: j['id'] as String,
    type: MissionType.values.byName(j['type'] as String),
    target: j['target'] as int,
    baseline: (j['baseline'] as num).toDouble(),
    reward: j['reward'] as int,
    claimed: j['claimed'] as bool,
  );
}

/// Güne bağlı durum. Gün değişince Ajan 6 yeni DailyState kurar (GameActions.setDaily).
class DailyState {
  const DailyState({
    this.dayIndex = -1,
    this.freeSpinsUsed = 0,
    this.adSpinsUsed = 0,
    this.missions = const [],
    this.bestComboToday = 0,
    this.notificationsToday = 0,
  });

  /// Yerel takvim günü (epoch'tan gün sayısı). -1 = hiç kurulmadı.
  final int dayIndex;
  final int freeSpinsUsed;
  final int adSpinsUsed;
  final List<Mission> missions;
  final int bestComboToday;
  final int notificationsToday;

  DailyState copyWith({
    int? dayIndex,
    int? freeSpinsUsed,
    int? adSpinsUsed,
    List<Mission>? missions,
    int? bestComboToday,
    int? notificationsToday,
  }) => DailyState(
    dayIndex: dayIndex ?? this.dayIndex,
    freeSpinsUsed: freeSpinsUsed ?? this.freeSpinsUsed,
    adSpinsUsed: adSpinsUsed ?? this.adSpinsUsed,
    missions: missions ?? this.missions,
    bestComboToday: bestComboToday ?? this.bestComboToday,
    notificationsToday: notificationsToday ?? this.notificationsToday,
  );

  Map<String, dynamic> toJson() => {
    'dayIndex': dayIndex,
    'freeSpinsUsed': freeSpinsUsed,
    'adSpinsUsed': adSpinsUsed,
    'missions': [for (final m in missions) m.toJson()],
    'bestComboToday': bestComboToday,
    'notificationsToday': notificationsToday,
  };

  factory DailyState.fromJson(Map<String, dynamic> j) => DailyState(
    dayIndex: j['dayIndex'] as int,
    freeSpinsUsed: j['freeSpinsUsed'] as int,
    adSpinsUsed: j['adSpinsUsed'] as int,
    missions: [
      for (final m in j['missions'] as List)
        Mission.fromJson((m as Map).cast<String, dynamic>()),
    ],
    bestComboToday: j['bestComboToday'] as int,
    notificationsToday: j['notificationsToday'] as int,
  );
}

/// "Sen yokken" özeti. Motor oluşturur (yalnızca Şantiye Şefi varsa), Ajan 6 gösterir,
/// GameActions.takeOfflineReport ile kasaya geçer.
class OfflineReport {
  const OfflineReport({
    required this.seconds,
    required this.cash,
    required this.dugM3,
  });

  /// Sayılan süre (tavanlı).
  final int seconds;

  /// Kasaya girecek tutar (pasif gelir + çevrimdışı biten işlerin net hakedişi).
  final int cash;
  final double dugM3;

  Map<String, dynamic> toJson() => {
    'seconds': seconds,
    'cash': cash,
    'dugM3': dugM3,
  };

  factory OfflineReport.fromJson(Map<String, dynamic> j) => OfflineReport(
    seconds: j['seconds'] as int,
    cash: j['cash'] as int,
    dugM3: (j['dugM3'] as num).toDouble(),
  );
}
