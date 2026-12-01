// Ajan 4 — müteahhitlik gösterim hesapları (saf mantık).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/fleet/logic/construction.dart';

void main() {
  final balance = BalanceConfig.fromJsonString(
    File('assets/config/balance.json').readAsStringSync(),
  );
  final plots = plotSpecs(balance);

  test('arsalar balance.json construction.plots ile birebir', () {
    final raw = balance.construction.subList('plots');
    expect(plots, hasLength(raw.length));
    for (var i = 0; i < plots.length; i++) {
      expect(plots[i].index, i);
      expect(plots[i].price, raw[i].i('price'));
      expect(plots[i].salePrice, raw[i].i('salePrice'));
      expect(plots[i].volumeM3, raw[i].d('volumeM3'));
      expect(plots[i].buildSec, raw[i].d('buildSec'));
    }
  });

  test('tahmini kâr = satış − arsa − kazı gideri', () {
    final p = plots.first;
    expect(plotEstimatedProfit(p, 0), p.salePrice - p.price);
    expect(plotEstimatedProfit(p, 1000), p.salePrice - p.price - 1000);
    // Gider satıştan büyükse zarar (negatif) gösterilir.
    expect(plotEstimatedProfit(p, p.salePrice), -p.price);
  });

  test('her arsa kazı gideri yokken kârlı (denge sağlaması)', () {
    for (final p in plots) {
      expect(plotEstimatedProfit(p, 0), greaterThan(0));
    }
  });

  test('alınamama nedeni önceliği: kasa → şantiye → filo', () {
    PlotBlock? r({
      int cash = 100,
      int open = 0,
      int max = 2,
      bool fleet = true,
    }) => plotBlockReason(
      cash: cash,
      price: 100,
      openSites: open,
      maxSites: max,
      fleetReady: fleet,
    );
    expect(r(), isNull);
    expect(r(cash: 99, open: 2, fleet: false), PlotBlock.cash);
    expect(r(open: 2, fleet: false), PlotBlock.sites);
    expect(r(fleet: false), PlotBlock.fleet);
  });

  test('kaba inşaat ilerlemesi ve kalan süre', () {
    const p = ConstructionProject(
      id: 'c',
      plotIndex: 0,
      jobId: 'j',
      phase: ConstructionPhase.building,
      buildElapsedSec: 150.5,
    );
    expect(buildProgress(p, 600), closeTo(150.5 / 600, 1e-9));
    expect(buildRemainingSec(p, 600), 450);
    expect(buildProgress(p, 100), 1);
    expect(buildRemainingSec(p, 100), 0);
    expect(buildProgress(p, 0), 1);
  });

  test('açık şantiye sayımı ödenmemiş işleri sayar', () {
    Job job(String id, JobStatus status) => Job(
      id: id,
      tier: 1,
      regionId: 'kartal',
      volumeM3: 1,
      contractPrice: 0,
      durationSec: 1,
      vehicleIds: const [],
      status: status,
    );
    final state = GameState(
      company: const Company(cash: 0),
      vehicles: const [],
      staff: const [],
      managers: const [],
      tenderBoard: const [],
      jobs: [
        job('a', JobStatus.active),
        job('b', JobStatus.finished),
        job('c', JobStatus.paid),
      ],
      rivals: const [],
    );
    expect(openSiteCount(state), 2);
  });

  test(
    'yoklama ihalesi ilk kademenin filo şartını ve arsanın hacmini taşır',
    () {
      const state = GameState(
        company: Company(cash: 0),
        vehicles: [],
        staff: [],
        managers: [],
        tenderBoard: [],
        jobs: [],
        rivals: [],
      );
      final p = plots.last;
      final t = plotProbeTender(balance, state, p);
      expect(t.volumeM3, p.volumeM3);
      expect(t.durationSec, p.durationSec);
      expect(t.minHaul, balance.tiers.first.minHaul);
      expect(t.minDig, balance.tiers.first.minDig);
      expect(t.estimatedValue, 0);
    },
  );
}
