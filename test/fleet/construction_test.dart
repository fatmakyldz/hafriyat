// Ajan 4 — eski arsa projelerinin gösterim hesapları (saf mantık).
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
}
