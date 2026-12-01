// Ajan 0 — dondurulmuş sözleşme (Aşama 4 eki, kesilebilir özellik — Bölüm 4.6).

/// Müteahhitlik (Aşama 7, Bölüm 16.5): arsa → hafriyat (kendi filonla) → temel → kaba inşaat →
/// ince işler → satış → bitti. building/ready eski kayıt adlarıdır (okunurken çevrilir).
enum ConstructionPhase {
  excavation,
  foundation,
  structure,
  finishing,
  sales,
  done,
  building,
  ready,
}

class ConstructionProject {
  const ConstructionProject({
    required this.id,
    required this.plotIndex,
    required this.jobId,
    required this.phase,
    this.buildElapsedSec = 0,
    this.buildingType,
    this.districtId,
    this.neighborhood,
    this.phaseStarted = false,
    this.unitsTotal = 0,
    this.unitsSold = 0,
    this.revenue = 0,
    this.spent = 0,
  });

  final String id;

  /// balance.json → construction.plots içindeki arsa.
  final int plotIndex;

  /// Temel kazısı için açılan iş (ihalesiz, contractPrice 0).
  final String jobId;
  final ConstructionPhase phase;

  /// Aşamada geçen süre (sn). Aşama 7'de her aşama için baştan sayılır.
  final double buildElapsedSec;

  // ── Aşama 7 eki ──────────────────────────────────────────────────

  /// balance.json → projects.types[].id (villa, apartman, site, rezidans). null: eski kayıt.
  final String? buildingType;
  final String? districtId;
  final String? neighborhood;

  /// Bu aşamanın bedeli ödendi ve süre işliyor mu (temel/kaba/ince için).
  final bool phaseStarted;
  final int unitsTotal;
  final int unitsSold;

  /// Satıştan kasaya giren toplam ve projeye harcanan toplam (arsa + aşamalar + hafriyat gideri).
  final int revenue;
  final int spent;

  ConstructionProject copyWith({
    ConstructionPhase? phase,
    double? buildElapsedSec,
    bool? phaseStarted,
    int? unitsSold,
    int? revenue,
    int? spent,
  }) => ConstructionProject(
    id: id,
    plotIndex: plotIndex,
    jobId: jobId,
    phase: phase ?? this.phase,
    buildElapsedSec: buildElapsedSec ?? this.buildElapsedSec,
    buildingType: buildingType,
    districtId: districtId,
    neighborhood: neighborhood,
    phaseStarted: phaseStarted ?? this.phaseStarted,
    unitsTotal: unitsTotal,
    unitsSold: unitsSold ?? this.unitsSold,
    revenue: revenue ?? this.revenue,
    spent: spent ?? this.spent,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'plotIndex': plotIndex,
    'jobId': jobId,
    'phase': phase.name,
    'buildElapsedSec': buildElapsedSec,
    'buildingType': buildingType,
    'districtId': districtId,
    'neighborhood': neighborhood,
    'phaseStarted': phaseStarted,
    'unitsTotal': unitsTotal,
    'unitsSold': unitsSold,
    'revenue': revenue,
    'spent': spent,
  };

  factory ConstructionProject.fromJson(Map<String, dynamic> j) =>
      ConstructionProject(
        id: j['id'] as String,
        plotIndex: j['plotIndex'] as int,
        jobId: j['jobId'] as String,
        phase: ConstructionPhase.values.byName(j['phase'] as String),
        buildElapsedSec: (j['buildElapsedSec'] as num).toDouble(),
        buildingType: j['buildingType'] as String?,
        districtId: j['districtId'] as String?,
        neighborhood: j['neighborhood'] as String?,
        phaseStarted: (j['phaseStarted'] as bool?) ?? false,
        unitsTotal: (j['unitsTotal'] as int?) ?? 0,
        unitsSold: (j['unitsSold'] as int?) ?? 0,
        revenue: (j['revenue'] as int?) ?? 0,
        spent: (j['spent'] as int?) ?? 0,
      );
}
