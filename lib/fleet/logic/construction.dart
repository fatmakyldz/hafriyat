// Ajan 4 — Eski arsa projeleri (Bölüm 4.6, Aşama 4 kaydı) için saf hesaplar. Aşama 7'de yeni
// arsa alınmaz; eski kayıtlar Projeler sekmesinde gösterilir (satış: gameActions.sellConstruction).
import 'dart:math' as math;

import '../../core/core.dart';

/// balance.json → construction.plots[i].
class PlotSpec {
  const PlotSpec({
    required this.index,
    required this.price,
    required this.volumeM3,
    required this.durationSec,
    required this.buildSec,
    required this.salePrice,
  });

  factory PlotSpec.fromBalance(BalanceConfig balance, int index) {
    final p = balance.construction.subList('plots')[index];
    return PlotSpec(
      index: index,
      price: p.i('price'),
      volumeM3: p.d('volumeM3'),
      durationSec: p.i('durationSec'),
      buildSec: p.d('buildSec'),
      salePrice: p.i('salePrice'),
    );
  }

  final int index;
  final int price;
  final double volumeM3;
  final int durationSec;
  final double buildSec;
  final int salePrice;
}

List<PlotSpec> plotSpecs(BalanceConfig balance) => [
  for (var i = 0; i < balance.construction.subList('plots').length; i++)
    PlotSpec.fromBalance(balance, i),
];

/// Açık (ödenmemiş) şantiye sayısı — motorun canTake'iyle aynı sayım.
int openSiteCount(GameState state) =>
    state.jobs.where((j) => j.status != JobStatus.paid).length;

/// Kaba inşaat ilerlemesi 0..1.
double buildProgress(ConstructionProject project, double buildSec) =>
    buildSec <= 0 ? 1 : (project.buildElapsedSec / buildSec).clamp(0, 1);

/// Kaba inşaatın kalan süresi (sn, yukarı yuvarlanmış).
int buildRemainingSec(ConstructionProject project, double buildSec) =>
    math.max(0, (buildSec - project.buildElapsedSec).ceil());
