// Ajan 4 — Konut projeleri (Bölüm 16.5): Projeler sekmesinin saf hesapları.
// Durumu değiştirmez; para tutarları Economy'den gelir (projectLandCost, projectPhaseCost,
// projectUnitPrice), burada yalnızca toplanır, sıralanır ve gösterime hazırlanır.
import 'dart:math' as math;

import '../../core/core.dart';

/// Zaman çizelgesindeki aşamalar (eski building/ready bunlara çevrilir).
const projectStages = [
  ConstructionPhase.excavation,
  ConstructionPhase.foundation,
  ConstructionPhase.structure,
  ConstructionPhase.finishing,
  ConstructionPhase.sales,
  ConstructionPhase.done,
];

/// Bedeli başlatırken ödenen inşaat aşamaları.
const projectPaidPhases = [
  ConstructionPhase.foundation,
  ConstructionPhase.structure,
  ConstructionPhase.finishing,
];

/// Eski kayıt adlarını yeni aşamalara çevirir (building → kaba, ready → satış).
ConstructionPhase displayPhase(ConstructionPhase p) => switch (p) {
  ConstructionPhase.building => ConstructionPhase.structure,
  ConstructionPhase.ready => ConstructionPhase.sales,
  _ => p,
};

int stageIndex(ConstructionPhase p) => projectStages.indexOf(displayPhase(p));

/// Eski arsa projesi (Aşama 4, plotIndex'li, yapı türü yok).
bool isLegacyProject(ConstructionProject p) => p.buildingType == null;

/// balance.json → projects.types[].
class ProjectTypeSpec {
  const ProjectTypeSpec({
    required this.id,
    required this.unlockLevel,
    required this.units,
    required this.volumeM3,
    required this.salesPerDay,
    required this.phaseSecs,
  });

  factory ProjectTypeSpec.fromSection(BalanceSection s) {
    final phases = s.sub('phases');
    return ProjectTypeSpec(
      id: s.s('id'),
      unlockLevel: s.i('unlockLevel'),
      units: s.i('units'),
      volumeM3: s.d('volumeM3'),
      salesPerDay: s.d('salesPerDay'),
      phaseSecs: {
        for (final ph in projectPaidPhases)
          ph: phases.dList(ph.name)[1].round(),
      },
    );
  }

  final String id;
  final int unlockLevel;
  final int units;
  final double volumeM3;
  final double salesPerDay;

  /// Temel / kaba / ince süreleri (sn).
  final Map<ConstructionPhase, int> phaseSecs;

  int get buildSec => phaseSecs.values.fold(0, (a, b) => a + b);
}

List<ProjectTypeSpec> projectTypeSpecs(BalanceConfig balance) => [
  for (final s in balance.projects.subList('types'))
    ProjectTypeSpec.fromSection(s),
];

ProjectTypeSpec? projectTypeSpec(BalanceConfig balance, String? id) =>
    id == null
    ? null
    : projectTypeSpecs(balance).where((t) => t.id == id).firstOrNull;

/// Henüz başlatılmamış proje için Economy hesaplarına verilecek geçici kayıt.
ConstructionProject previewProject(ProjectTypeSpec type, String districtId) =>
    ConstructionProject(
      id: 'preview_${type.id}_$districtId',
      plotIndex: -1,
      jobId: '',
      phase: ConstructionPhase.excavation,
      buildingType: type.id,
      districtId: districtId,
      unitsTotal: type.units,
    );

/// Yeni proje özeti: yatırım, hasılat, kâr.
class ProjectPlan {
  const ProjectPlan({
    required this.landCost,
    required this.units,
    required this.unitPrice,
    required this.excavationCost,
    required this.phaseCosts,
    required this.phaseSecs,
  });

  final int landCost;
  final int units;
  final int unitPrice;

  /// Hafriyatın kendi filonla tahmini gideri (ihalesiz; hakediş yok).
  final int excavationCost;
  final Map<ConstructionPhase, int> phaseCosts;
  final Map<ConstructionPhase, int> phaseSecs;

  int get buildCost => phaseCosts.values.fold(0, (a, b) => a + b);
  int get totalInvestment => landCost + excavationCost + buildCost;
  int get revenue => units * unitPrice;
  int get profit => revenue - totalInvestment;
  int get buildSec => phaseSecs.values.fold(0, (a, b) => a + b);

  /// Kâr / yatırım; yatırım 0 ise 0.
  double get returnOnInvestment =>
      totalInvestment <= 0 ? 0 : profit / totalInvestment;
}

/// Yeni proje başlatılamıyorsa neden (öncelik sırası bu).
enum ProjectBlock { locked, district, cash, sites, fleet }

ProjectBlock? projectBlockReason({
  required bool typeUnlocked,
  required bool districtOpen,
  required int cash,
  required int landCost,
  required int openSites,
  required int siteCapacity,
  required bool fleetReady,
}) {
  if (!typeUnlocked) return ProjectBlock.locked;
  if (!districtOpen) return ProjectBlock.district;
  if (cash < landCost) return ProjectBlock.cash;
  if (openSites >= siteCapacity) return ProjectBlock.sites;
  if (!fleetReady) return ProjectBlock.fleet;
  return null;
}

/// Bedeli ödenmeyi bekleyen aşama (temel / kaba / ince); yoksa null.
ConstructionPhase? pendingPhase(ConstructionProject p) {
  if (isLegacyProject(p) || p.phaseStarted) return null;
  return projectPaidPhases.contains(p.phase) ? p.phase : null;
}

/// İçinde bulunulan aşamanın ilerlemesi 0..1.
/// [jobProgress]: hafriyat işinin ilerlemesi (iş yoksa hafriyat bitmiş sayılır).
/// [phaseSec]: içinde bulunulan inşaat aşamasının süresi (eski kayıtta buildSec).
double phaseProgress(
  ConstructionProject p, {
  double? jobProgress,
  double phaseSec = 0,
}) {
  double timed() =>
      phaseSec <= 0 ? 1 : (p.buildElapsedSec / phaseSec).clamp(0.0, 1.0);
  return switch (p.phase) {
    ConstructionPhase.excavation => (jobProgress ?? 1).clamp(0.0, 1.0),
    ConstructionPhase.building => timed(),
    ConstructionPhase.foundation ||
    ConstructionPhase.structure ||
    ConstructionPhase.finishing => p.phaseStarted ? timed() : 0,
    ConstructionPhase.sales =>
      p.unitsTotal <= 0 ? 0 : (p.unitsSold / p.unitsTotal).clamp(0.0, 1.0),
    ConstructionPhase.ready => 0,
    ConstructionPhase.done => 1,
  };
}

/// Süreli aşamanın kalan süresi (sn, yukarı yuvarlanmış).
int phaseRemainingSec(ConstructionProject p, double phaseSec) =>
    math.max(0, (phaseSec - p.buildElapsedSec).ceil());

/// Henüz ödenmemiş aşama bedellerinin toplamı (içinde bulunulan aşama başlamadıysa o da).
int remainingPhaseCost(
  ConstructionProject p,
  int Function(ConstructionPhase phase) costOf,
) {
  final current = stageIndex(p.phase);
  var sum = 0;
  for (final ph in projectPaidPhases) {
    final i = stageIndex(ph);
    if (i > current || (i == current && !p.phaseStarted)) sum += costOf(ph);
  }
  return sum;
}

/// Tahmini kâr = (gelen hasılat + kalan dairelerin bedeli) − harcanan − kalan aşama bedelleri.
int projectEstimatedProfit({
  required int revenue,
  required int unitsTotal,
  required int unitsSold,
  required int unitPrice,
  required int spent,
  required int remainingPhaseCost,
}) =>
    revenue +
    math.max(0, unitsTotal - unitsSold) * unitPrice -
    spent -
    remainingPhaseCost;

/// Oyun günü başına satılan konut = türün salesPerDay × ilçe çarpanı ^ salesDistrictExponent
/// (motorla aynı formül; balance.json → projects).
double salesPerDayFor({
  required double baseSalesPerDay,
  required double districtMult,
  required double exponent,
}) => baseSalesPerDay * math.pow(districtMult, exponent).toDouble();

/// Eski arsa projesi satışa hazır mı (sellConstruction bekliyor; eski "ready" ya da
/// motorun çevirdiği yapı türsüz "sales").
bool legacyAwaitingSale(ConstructionProject p) =>
    isLegacyProject(p) &&
    (p.phase == ConstructionPhase.ready || p.phase == ConstructionPhase.sales);

/// Kalan dairelerin satışı için tahmini oyun günü; satış hızı yoksa null.
int? salesDaysLeft(int unitsLeft, double salesPerDay) {
  if (unitsLeft <= 0) return 0;
  if (salesPerDay <= 0) return null;
  return (unitsLeft / salesPerDay).ceil();
}

/// Hafriyatın gider tahmini ve "filo yetiyor mu" yoklaması için ihale (ilk kademe şartı).
Tender projectProbeTender(
  BalanceConfig balance,
  ProjectTypeSpec type,
  String districtId,
) {
  final base = balance.tiers.first;
  return Tender(
    id: 'project_${type.id}_$districtId',
    tier: base.tier,
    regionId: districtId,
    volumeM3: type.volumeM3,
    durationSec: 0,
    estimatedValue: 0,
    minHaul: base.minHaul,
    minDig: base.minDig,
  );
}
