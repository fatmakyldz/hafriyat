// Ajan 1 — konut projeleri (Bölüm 16.5): aşama süreleri ve satış (saf dönüşümler).
//
// Akış: excavation (hafriyat işi) → foundation → structure → finishing → sales → done.
// Temel / kaba / ince: bedel startProjectPhase ile ödenir (phaseStarted = true), süre
// projects.types[].phases.X[1] sn dolunca sonraki aşamaya phaseStarted = false geçer.
// Satış: oyun günü başına salesPerDay × ilçe çarpanı ^ salesDistrictExponent daire; kesirli
// birikim satış aşamasında geçen süreden (buildElapsedSec) hesaplanır.
// Eski (Aşama 4) arsa projeleri (buildingType null): structure (phaseStarted) plots[].buildSec
// sürer, sonra sales'te sellConstruction bekler; building → ready eski akışı da işler.
import 'dart:math' as math;

import '../config/balance.dart';
import '../contracts/economy.dart';
import '../models/models.dart';
import 'ledger.dart';
import 'settle.dart';

const _eps = 1e-9; // num-ok

/// balance.json → projects.types[] içinde [id]; yoksa null.
BalanceSection? projectTypeOf(BalanceConfig b, String? id) {
  if (id == null) return null;
  return b.projects.subList('types').where((t) => t.s('id') == id).firstOrNull;
}

/// Bedeli ödenerek başlatılan aşamalar.
const paidProjectPhases = {
  ConstructionPhase.foundation,
  ConstructionPhase.structure,
  ConstructionPhase.finishing,
};

/// Eski kayıt adlarını çevirir: building → structure (süre işler), ready → sales.
ConstructionProject migrateLegacyPhase(ConstructionProject c) =>
    switch (c.phase) {
      ConstructionPhase.building => c.copyWith(
        phase: ConstructionPhase.structure,
        phaseStarted: true,
      ),
      ConstructionPhase.ready => c.copyWith(phase: ConstructionPhase.sales),
      _ => c,
    };

/// Süreli aşamanın toplam süresi (sn); süresiz aşamada 0.
double projectPhaseDurationSec(BalanceConfig b, ConstructionProject c) {
  if (c.buildingType == null) {
    return c.phase == ConstructionPhase.structure
        ? buildSecFor(b, c.plotIndex)
        : 0;
  }
  final type = projectTypeOf(b, c.buildingType);
  if (type == null || !paidProjectPhases.contains(c.phase)) return 0;
  final phases = type.sub('phases');
  if (!phases.has(c.phase.name)) return 0;
  return phases.dList(c.phase.name).last;
}

ConstructionPhase _nextPhase(ConstructionProject c) {
  if (c.buildingType == null) return ConstructionPhase.sales;
  return switch (c.phase) {
    ConstructionPhase.foundation => ConstructionPhase.structure,
    ConstructionPhase.structure => ConstructionPhase.finishing,
    _ => ConstructionPhase.sales,
  };
}

/// Oyun günü başına satılan daire.
double projectSalesPerDay(BalanceConfig b, Economy eco, ConstructionProject c) {
  final type = projectTypeOf(b, c.buildingType);
  if (type == null) return 0;
  return type.d('salesPerDay') *
      math
          .pow(
            eco.districtPriceMult(c.districtId ?? ''),
            b.projects.d('salesDistrictExponent'),
          )
          .toDouble();
}

/// Projeler [dtSec] ilerler. Satış hasılatı [creditCash] true ise kasaya, ciroya
/// (stats.totalEarned) ve günün gelirine yazılır; false ise (çevrimdışı) yalnızca
/// [salesCash] olarak döner, çağıran rapora ekler. Biten projeye İtibar ödülü verilir.
({GameState state, int salesCash}) advanceProjects(
  BalanceConfig b,
  Economy eco,
  GameState s,
  double dtSec, {
  required bool creditCash,
  String? onlyProjectId,
}) {
  if (dtSec <= 0 || s.constructions.isEmpty) return (state: s, salesCash: 0);
  final daySec = b.clock.d('daySec');
  var cash = 0;
  var rep = 0;
  var finished = 0;
  var changed = false;
  final projects = <ConstructionProject>[];
  for (final c in s.constructions) {
    if (onlyProjectId != null && c.id != onlyProjectId) {
      projects.add(c);
      continue;
    }
    var p = c;
    if (p.phase == ConstructionPhase.building) {
      p = advanceBuilding(b, p, dtSec);
    } else if (p.phaseStarted &&
        (paidProjectPhases.contains(p.phase) ||
            (p.buildingType == null &&
                p.phase == ConstructionPhase.structure))) {
      final duration = projectPhaseDurationSec(b, p);
      final elapsed = p.buildElapsedSec + dtSec;
      p = elapsed >= duration
          ? p.copyWith(
              phase: _nextPhase(p),
              phaseStarted: false,
              buildElapsedSec: 0,
            )
          : p.copyWith(buildElapsedSec: elapsed);
    } else if (p.phase == ConstructionPhase.sales &&
        p.buildingType != null &&
        p.unitsTotal > 0) {
      final elapsed = p.buildElapsedSec + dtSec;
      final target = math.min(
        p.unitsTotal,
        // Kayan nokta hatasına karşı küçük pay. num-ok
        (elapsed / daySec * projectSalesPerDay(b, eco, p) + _eps).floor(),
      );
      final sold = math.max(0, target - p.unitsSold);
      final income = sold * eco.projectUnitPrice(p);
      cash += income;
      final done = target >= p.unitsTotal;
      if (done) {
        finished++;
        rep += _projectReputation(b, p.buildingType!);
      }
      p = p.copyWith(
        buildElapsedSec: elapsed,
        unitsSold: math.max(p.unitsSold, target),
        revenue: p.revenue + income,
        phase: done ? ConstructionPhase.done : null,
      );
    }
    if (!identical(p, c)) changed = true;
    projects.add(p);
  }
  if (!changed) return (state: s, salesCash: 0);

  final stats = s.company.stats;
  final h = s.holding;
  var next = s.copyWith(
    constructions: List.unmodifiable(projects),
    company: s.company.copyWith(
      cash: creditCash ? s.company.cash + cash : null,
      stats: stats.copyWith(
        totalEarned: creditCash ? stats.totalEarned + cash : null,
        constructionsSold: stats.constructionsSold + finished,
      ),
    ),
    holding: rep > 0
        ? h.copyWith(
            reputation: h.reputation + rep,
            reputationEarned: h.reputationEarned + rep,
          )
        : null,
  );
  next = bookDay(b, next, income: creditCash ? cash : 0, reputation: rep);
  if (creditCash || rep > 0) next = updateClass(eco, next);
  return (state: next, salesCash: creditCash ? 0 : cash);
}

/// reputation.projectDoneByType[tür]; tanımsızsa 0.
int _projectReputation(BalanceConfig b, String typeId) {
  final r = b.reputation;
  if (!r.has('projectDoneByType')) return 0;
  final byType = r.sub('projectDoneByType');
  return byType.has(typeId) ? byType.i(typeId) : 0;
}

/// Süre işleyen ya da satışta olan bir proje var mı (tick'te iş var mı).
bool projectsNeedTick(GameState s) => s.constructions.any(
  (c) =>
      c.phase == ConstructionPhase.building ||
      (c.phaseStarted &&
          (paidProjectPhases.contains(c.phase) ||
              c.phase == ConstructionPhase.structure)) ||
      (c.phase == ConstructionPhase.sales &&
          c.buildingType != null &&
          c.unitsTotal > 0),
);
