// Ajan 1 — eski (Aşama 4) arsa akışı: buyPlot → temel kazısı → structure → sales → sell.
// Aşama 7: building/ready adları structure (süre işler) / sales oldu.
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';
import 'package:hafriyat_patronu/core/engine/game_controller.dart';

import 'helpers.dart';

void main() {
  final b = loadBalance();
  final eco = DefaultEconomy(b);
  final plot = b.construction.subList('plots').first;

  GameState licensed({int? cash}) {
    final s = freshState(b);
    return s.copyWith(
      company: s.company.copyWith(
        totalDugM3: 1e12,
        cash: cash ?? plot.i('price') * 2,
      ),
    );
  }

  test('belgesiz ya da kasa yetmezse null, durum değişmez', () {
    final c1 = makeContainer(
      balance: b,
      repo: InMemorySaveRepository(),
      initial: freshState(b),
    );
    addTearDown(c1.dispose);
    expect(c1.read(gameActionsProvider).buyPlot(0), isNull);

    final poor = licensed(cash: plot.i('price') - 1);
    final c2 = makeContainer(
      balance: b,
      repo: InMemorySaveRepository(),
      initial: poor,
    );
    addTearDown(c2.dispose);
    expect(c2.read(gameActionsProvider).buyPlot(0), isNull);
    expect(c2.read(gameActionsProvider).buyPlot(99), isNull);
    final after = c2.read(gameStateProvider);
    expect(after.company.cash, poor.company.cash);
    expect(after.constructions, isEmpty);
    expect(after.jobs, isEmpty);
  });

  test('tam akış', () {
    final s0 = licensed();
    final c = makeContainer(
      balance: b,
      repo: InMemorySaveRepository(),
      initial: s0,
    );
    addTearDown(c.dispose);
    final ctl = c.read(gameControllerProvider.notifier);
    final a = c.read(gameActionsProvider);

    final projectId = a.buyPlot(0)!;
    var s = c.read(gameStateProvider);
    final project = s.constructions.single;
    expect(project.id, projectId);
    expect(project.phase, ConstructionPhase.excavation);
    final job = s.jobById(project.jobId)!;
    expect(job.constructionId, projectId);
    expect(job.contractPrice, 0);
    expect(job.volumeM3, plot.d('volumeM3'));
    expect(s.vehicles.every((v) => v.jobId == job.id), isTrue);
    expect(s.company.cash, s0.company.cash - plot.i('price'));
    expect(s.company.stats.purchases, 1);
    // Araçlar meşgul: ikinci arsa alınamaz.
    expect(a.buyPlot(0), isNull);

    // Kazı: iş bitince hakediş ekranı yok, motor kapatır, giderler kasadan.
    final cashBefore = s.company.cash;
    var guard = 0;
    while (c.read(gameStateProvider).constructions.single.phase ==
        ConstructionPhase.excavation) {
      ctl.advance(1);
      expect(++guard, lessThan(100000));
    }
    s = c.read(gameStateProvider);
    final closed = s.jobById(job.id)!;
    expect(closed.status, JobStatus.paid);
    expect(s.finishedJobs, isEmpty);
    expect(s.vehicles.every((v) => v.isIdle), isTrue);
    final expenses = eco
        .computePayment(closed.copyWith(status: JobStatus.finished), s)
        .expenses;
    expect(s.company.cash, cashBefore - expenses);
    expect(s.constructions.single.phase, ConstructionPhase.structure);
    expect(s.constructions.single.phaseStarted, isTrue);
    expect(a.sellConstruction(projectId), isFalse); // henüz hazır değil

    // Kaba inşaat sayacı.
    final buildSec = plot.d('buildSec');
    ctl.advance(buildSec / 2);
    expect(
      c.read(gameStateProvider).constructions.single.buildElapsedSec,
      closeTo(buildSec / 2, 1e-6),
    );
    ctl.advance(buildSec);
    s = c.read(gameStateProvider);
    expect(s.constructions.single.phase, ConstructionPhase.sales);

    // Sat.
    final cashReady = s.company.cash;
    expect(a.sellConstruction(projectId), isTrue);
    s = c.read(gameStateProvider);
    expect(s.constructions, isEmpty);
    expect(s.company.cash, cashReady + plot.i('salePrice'));
    expect(a.sellConstruction(projectId), isFalse);
  });

  test('dokunarak bitirilen temel kazısı da anında kapanır', () {
    final c = makeContainer(
      balance: b,
      repo: InMemorySaveRepository(),
      initial: licensed(),
    );
    addTearDown(c.dispose);
    final a = c.read(gameActionsProvider);
    final projectId = a.buyPlot(0)!;
    final jobId = c.read(gameStateProvider).constructions.single.jobId;
    a.finishJobInstantly(jobId);
    final s = c.read(gameStateProvider);
    expect(s.jobById(jobId)!.status, JobStatus.paid);
    expect(
      s.constructions.firstWhere((p) => p.id == projectId).phase,
      ConstructionPhase.structure,
    );
  });
}
