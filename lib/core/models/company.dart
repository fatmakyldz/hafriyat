// Ajan 0 — dondurulmuş sözleşme.

/// Oyuncunun şirketi.
class Company {
  const Company({
    required this.cash,
    this.totalDugM3 = 0,
    this.level = 1,
    this.unlockedRegionIds = const [],
    this.stats = const CompanyStats(),
    this.removeAds = false,
  });

  final int cash;

  /// Sıralamayı belirleyen toplam kazılan hacim.
  final double totalDugM3;

  /// 1..5; aynı anda yürütülebilen şantiye sayısını belirler.
  final int level;
  final List<String> unlockedRegionIds;
  final CompanyStats stats;

  /// "Reklamları Kaldır" satın alındı mı.
  final bool removeAds;

  Company copyWith({
    int? cash,
    double? totalDugM3,
    int? level,
    List<String>? unlockedRegionIds,
    CompanyStats? stats,
    bool? removeAds,
  }) => Company(
    cash: cash ?? this.cash,
    totalDugM3: totalDugM3 ?? this.totalDugM3,
    level: level ?? this.level,
    unlockedRegionIds: unlockedRegionIds ?? this.unlockedRegionIds,
    stats: stats ?? this.stats,
    removeAds: removeAds ?? this.removeAds,
  );

  Map<String, dynamic> toJson() => {
    'cash': cash,
    'totalDugM3': totalDugM3,
    'level': level,
    'unlockedRegionIds': unlockedRegionIds,
    'stats': stats.toJson(),
    'removeAds': removeAds,
  };

  factory Company.fromJson(Map<String, dynamic> j) => Company(
    cash: j['cash'] as int,
    totalDugM3: (j['totalDugM3'] as num).toDouble(),
    level: j['level'] as int,
    unlockedRegionIds: (j['unlockedRegionIds'] as List).cast<String>(),
    stats: CompanyStats.fromJson((j['stats'] as Map).cast<String, dynamic>()),
    removeAds: j['removeAds'] as bool,
  );
}

/// İlk kullanım, görevler ve reklam kuralları için sayaçlar.
class CompanyStats {
  const CompanyStats({
    this.tendersWon = 0,
    this.tendersLost = 0,
    this.jobsCompleted = 0,
    this.tapDigs = 0,
    this.bestCombo = 0,
    this.goldenBuckets = 0,
    this.purchases = 0,
    this.totalEarned = 0,
    this.constructionsSold = 0,
    this.directJobsTaken = 0,
  });

  final int tendersWon;
  final int tendersLost;
  final int jobsCompleted;
  final int tapDigs;
  final int bestCombo;
  final int goldenBuckets;

  /// Araç / yükseltme / eleman / yönetici alımı sayısı.
  final int purchases;
  final int totalEarned;

  /// Aşama 6 eki: satılan müteahhitlik projesi ve kabul edilen doğrudan (ihalesiz) iş sayısı.
  final int constructionsSold;
  final int directJobsTaken;

  CompanyStats copyWith({
    int? tendersWon,
    int? tendersLost,
    int? jobsCompleted,
    int? tapDigs,
    int? bestCombo,
    int? goldenBuckets,
    int? purchases,
    int? totalEarned,
    int? constructionsSold,
    int? directJobsTaken,
  }) => CompanyStats(
    tendersWon: tendersWon ?? this.tendersWon,
    tendersLost: tendersLost ?? this.tendersLost,
    jobsCompleted: jobsCompleted ?? this.jobsCompleted,
    tapDigs: tapDigs ?? this.tapDigs,
    bestCombo: bestCombo ?? this.bestCombo,
    goldenBuckets: goldenBuckets ?? this.goldenBuckets,
    purchases: purchases ?? this.purchases,
    totalEarned: totalEarned ?? this.totalEarned,
    constructionsSold: constructionsSold ?? this.constructionsSold,
    directJobsTaken: directJobsTaken ?? this.directJobsTaken,
  );

  Map<String, dynamic> toJson() => {
    'tendersWon': tendersWon,
    'tendersLost': tendersLost,
    'jobsCompleted': jobsCompleted,
    'tapDigs': tapDigs,
    'bestCombo': bestCombo,
    'goldenBuckets': goldenBuckets,
    'purchases': purchases,
    'totalEarned': totalEarned,
    'constructionsSold': constructionsSold,
    'directJobsTaken': directJobsTaken,
  };

  factory CompanyStats.fromJson(Map<String, dynamic> j) => CompanyStats(
    tendersWon: j['tendersWon'] as int,
    tendersLost: j['tendersLost'] as int,
    jobsCompleted: j['jobsCompleted'] as int,
    tapDigs: j['tapDigs'] as int,
    bestCombo: j['bestCombo'] as int,
    goldenBuckets: j['goldenBuckets'] as int,
    purchases: j['purchases'] as int,
    totalEarned: j['totalEarned'] as int,
    constructionsSold: (j['constructionsSold'] as int?) ?? 0,
    directJobsTaken: (j['directJobsTaken'] as int?) ?? 0,
  );
}

/// Sıralamadaki bot firma. Adı ARB'den gelir: coreRivalName{nameIndex}.
class Rival {
  const Rival({
    required this.id,
    required this.nameIndex,
    required this.totalDugM3,
    required this.growthPerSec,
  });

  final String id;

  /// 1..19
  final int nameIndex;
  final double totalDugM3;
  final double growthPerSec;

  Rival copyWith({double? totalDugM3}) => Rival(
    id: id,
    nameIndex: nameIndex,
    totalDugM3: totalDugM3 ?? this.totalDugM3,
    growthPerSec: growthPerSec,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nameIndex': nameIndex,
    'totalDugM3': totalDugM3,
    'growthPerSec': growthPerSec,
  };

  factory Rival.fromJson(Map<String, dynamic> j) => Rival(
    id: j['id'] as String,
    nameIndex: j['nameIndex'] as int,
    totalDugM3: (j['totalDugM3'] as num).toDouble(),
    growthPerSec: (j['growthPerSec'] as num).toDouble(),
  );
}
