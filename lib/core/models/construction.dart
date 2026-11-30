// Ajan 0 — dondurulmuş sözleşme (Aşama 4 eki, kesilebilir özellik — Bölüm 4.6).

/// Müteahhitlik: arsa al → temeli kendi filonla kaz → kaba inşaat sayacı → sat.
enum ConstructionPhase { excavation, building, ready }

class ConstructionProject {
  const ConstructionProject({
    required this.id,
    required this.plotIndex,
    required this.jobId,
    required this.phase,
    this.buildElapsedSec = 0,
  });

  final String id;

  /// balance.json → construction.plots içindeki arsa.
  final int plotIndex;

  /// Temel kazısı için açılan iş (ihalesiz, contractPrice 0).
  final String jobId;
  final ConstructionPhase phase;
  final double buildElapsedSec;

  ConstructionProject copyWith({
    ConstructionPhase? phase,
    double? buildElapsedSec,
  }) => ConstructionProject(
    id: id,
    plotIndex: plotIndex,
    jobId: jobId,
    phase: phase ?? this.phase,
    buildElapsedSec: buildElapsedSec ?? this.buildElapsedSec,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'plotIndex': plotIndex,
    'jobId': jobId,
    'phase': phase.name,
    'buildElapsedSec': buildElapsedSec,
  };

  factory ConstructionProject.fromJson(Map<String, dynamic> j) =>
      ConstructionProject(
        id: j['id'] as String,
        plotIndex: j['plotIndex'] as int,
        jobId: j['jobId'] as String,
        phase: ConstructionPhase.values.byName(j['phase'] as String),
        buildElapsedSec: (j['buildElapsedSec'] as num).toDouble(),
      );
}
