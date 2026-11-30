// Ajan 4 — Müteahhitlik (Bölüm 4.6): arsa kartı ve proje gösterimi için saf hesaplar.
// Durumu değiştirmez; satın alma / satış motordadır (gameActions.buyPlot / sellConstruction).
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

/// Tahmini kâr = satış bedeli − arsa bedeli − temel kazısı gideri.
/// (Kazı ihalesiz yapılır: hakediş yok, giderler kasadan düşer.)
int plotEstimatedProfit(PlotSpec plot, int excavationCost) =>
    plot.salePrice - plot.price - excavationCost;

/// Motorun buyPlot'taki filo şartıyla aynı asgari şart (ilk kademe) için yoklama
/// ihalesi: gider tahmini ve "filo yetiyor mu" bununla bakılır.
Tender plotProbeTender(BalanceConfig balance, GameState state, PlotSpec plot) {
  final base = balance.tiers.first;
  final regions = state.company.unlockedRegionIds;
  return Tender(
    id: 'plot_${plot.index}',
    tier: base.tier,
    regionId: regions.isEmpty ? balance.start.s('regionId') : regions.first,
    volumeM3: plot.volumeM3,
    durationSec: plot.durationSec,
    estimatedValue: 0,
    minHaul: base.minHaul,
    minDig: base.minDig,
  );
}

/// Arsa alınamıyorsa neden (öncelik: kasa → şantiye sınırı → filo).
enum PlotBlock { cash, sites, fleet }

PlotBlock? plotBlockReason({
  required int cash,
  required int price,
  required int openSites,
  required int maxSites,
  required bool fleetReady,
}) {
  if (cash < price) return PlotBlock.cash;
  if (openSites >= maxSites) return PlotBlock.sites;
  if (!fleetReady) return PlotBlock.fleet;
  return null;
}

/// Açık (ödenmemiş) şantiye sayısı — motorun canTake'iyle aynı sayım.
int openSiteCount(GameState state) =>
    state.jobs.where((j) => j.status != JobStatus.paid).length;

/// Kaba inşaat ilerlemesi 0..1.
double buildProgress(ConstructionProject project, double buildSec) =>
    buildSec <= 0 ? 1 : (project.buildElapsedSec / buildSec).clamp(0, 1);

/// Kaba inşaatın kalan süresi (sn, yukarı yuvarlanmış).
int buildRemainingSec(ConstructionProject project, double buildSec) =>
    math.max(0, (buildSec - project.buildElapsedSec).ceil());
