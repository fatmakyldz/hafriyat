// Ajan 1 — oyun motoru akışı: yeni oyun → ihale → kazı → hakediş → kayıt → yeniden yükleme.
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';
import 'package:hafriyat_patronu/core/engine/game_controller.dart';

import 'helpers.dart';

void main() {
  final b = loadBalance();
  final eco = DefaultEconomy(b);
  final dt = b.clock.d('tickMs') / 1000;

  test('tam akış: kasa artar, kayıttan yeniden yüklenince durur', () async {
    final repo = InMemorySaveRepository();
    final c = makeContainer(balance: b, repo: repo);
    addTearDown(c.dispose);
    final ctl = c.read(gameControllerProvider.notifier);
    final actions = c.read(gameActionsProvider);
    final startCash = c.read(gameStateProvider).company.cash;

    final tender = tenderForTier(b, 1);
    ctl.setTenderBoard([tender, tenderForTier(b, 1, id: 't2')]);
    final estimate = eco.estimateCost(tender, c.read(gameStateProvider));
    final jobId = actions.startJob(tender, tender.estimatedValue)!;

    var s = c.read(gameStateProvider);
    expect(s.tenderBoard.map((t) => t.id), ['t2']);
    expect(s.company.stats.tendersWon, 1);
    expect(s.vehicles.every((v) => v.jobId == jobId), isTrue);
    expect(s.activeJobs.length, 1);

    // İkinci iş alınamaz (araç yok + şantiye sınırı).
    expect(actions.startJob(tenderForTier(b, 1, id: 't2'), 1), isNull);

    // Dokunmadan bitene kadar ilerlet.
    var guard = 0;
    while (c.read(gameStateProvider).jobById(jobId)!.status ==
        JobStatus.active) {
      ctl.advance(dt);
      expect(++guard, lessThan(100000));
    }
    s = c.read(gameStateProvider);
    final job = s.jobById(jobId)!;
    expect(job.status, JobStatus.finished);
    expect(job.dugM3, job.volumeM3);
    expect(s.company.totalDugM3, closeTo(job.volumeM3, 1e-6));
    // Araçlar hakedişe kadar serbest değil.
    expect(s.vehicles.every((v) => v.jobId == jobId), isTrue);
    expect(s.playTimeSec, greaterThan(0));

    // estimateCost == dokunmadan biten işin giderleri.
    final preview = eco.computePayment(job, s);
    expect(preview.expenses, closeTo(estimate, 2));

    final p = actions.collectPayment(jobId);
    expect(p.net, greaterThan(0));
    s = c.read(gameStateProvider);
    expect(s.company.cash, startCash + p.net);
    expect(s.jobById(jobId)!.status, JobStatus.paid);
    expect(s.vehicles.every((v) => v.jobId == null), isTrue);
    expect(s.company.stats.jobsCompleted, 1);
    expect(s.company.stats.totalEarned, p.net);
    expect(s.jobsSinceInterstitial, 1);

    await ctl.flush();
    final saved = await repo.load();
    expect(saved, isNotNull);

    final c2 = makeContainer(balance: b, repo: repo, initial: saved);
    addTearDown(c2.dispose);
    final s2 = c2.read(gameStateProvider);
    expect(s2.company.cash, startCash + p.net);
    expect(s2.company.stats.jobsCompleted, 1);
    expect(s2.vehicles.every((v) => v.isIdle), isTrue);
  });

  test('dokunmak işi hızlandırır ve tahminden fazla kâr eder', () {
    final c = makeContainer(balance: b, repo: InMemorySaveRepository());
    addTearDown(c.dispose);
    final ctl = c.read(gameControllerProvider.notifier);
    final tender = tenderForTier(b, 1);
    final estimate = eco.estimateCost(tender, c.read(gameStateProvider));
    final jobId = ctl.startJob(tender, tender.estimatedValue)!;

    var taps = 0;
    while (c.read(gameStateProvider).jobById(jobId)!.status ==
        JobStatus.active) {
      ctl.tapDig(jobId, b.site.i('comboMax'));
      taps++;
      ctl.advance(dt);
    }
    final s = c.read(gameStateProvider);
    final job = s.jobById(jobId)!;
    expect(s.company.stats.tapDigs, taps);
    expect(job.elapsedSec, lessThan(job.volumeM3 / eco.autoDigRate(job, s)));
    final p = eco.computePayment(job, s);
    expect(p.expenses, lessThan(estimate));
    expect(ctl.tapDig(jobId, 1), 0); // bitmiş işe dokunuş etkisiz
  });

  test('tapDig kalan hacimle sınırlı ve işi bitirir', () {
    final c = makeContainer(balance: b, repo: InMemorySaveRepository());
    addTearDown(c.dispose);
    final ctl = c.read(gameControllerProvider.notifier);
    final jobId = ctl.startJob(tenderForTier(b, 1), 100000)!;
    ctl.modifyJob(jobId, (j) => j.copyWith(volumeM3: 1));
    final got = ctl.tapDig(jobId, 5);
    expect(got, closeTo(1, 1e-9));
    expect(
      c.read(gameStateProvider).jobById(jobId)!.status,
      JobStatus.finished,
    );
  });

  test('davetli iş tendersWon artırmaz; kaybedilen ihale sayılır', () {
    final c = makeContainer(balance: b, repo: InMemorySaveRepository());
    addTearDown(c.dispose);
    final ctl = c.read(gameControllerProvider.notifier);
    final inv = tenderForTier(b, 1, id: 'inv', invited: true);
    ctl.setTenderBoard([inv, tenderForTier(b, 1, id: 'x')]);
    expect(ctl.startJob(inv, inv.invitedPrice!), isNotNull);
    ctl.recordTenderLost('x');
    final s = c.read(gameStateProvider);
    expect(s.company.stats.tendersWon, 0);
    expect(s.company.stats.tendersLost, 1);
    expect(s.tenderBoard, isEmpty);
    expect(s.jobs.single.invited, isTrue);
  });

  test('leasing kesintisi hakedişte borçtan düşer', () {
    final repo = InMemorySaveRepository();
    final base = freshState(b);
    final debt = 5000;
    final initial = base.copyWith(
      vehicles: [
        base.vehicles.first.copyWith(leaseRemaining: debt),
        ...base.vehicles.skip(1),
      ],
    );
    final c = makeContainer(balance: b, repo: repo, initial: initial);
    addTearDown(c.dispose);
    final ctl = c.read(gameControllerProvider.notifier);
    final jobId = ctl.startJob(tenderForTier(b, 1), 180000)!;
    ctl.modifyJob(jobId, (j) => j.copyWith(volumeM3: 1));
    ctl.tapDig(jobId, 1);
    final cashBefore = c.read(gameStateProvider).company.cash;
    final p = ctl.collectPayment(jobId);
    expect(p.leaseDeduction, debt);
    final s = c.read(gameStateProvider);
    expect(s.vehicles.first.leaseRemaining, 0);
    expect(s.company.cash, cashBefore + p.net);
  });

  test('ödüllü çarpan yalnızca pozitif net\'e uygulanır', () {
    final c = makeContainer(balance: b, repo: InMemorySaveRepository());
    addTearDown(c.dispose);
    final ctl = c.read(gameControllerProvider.notifier);
    final jobId = ctl.startJob(tenderForTier(b, 1), 180000)!;
    ctl.modifyJob(jobId, (j) => j.copyWith(volumeM3: 1));
    ctl.tapDig(jobId, 1);
    final before = c.read(gameStateProvider).company.cash;
    final mult = b.payment.i('rewardedAdMultiplier');
    final p = ctl.collectPayment(jobId, multiplier: mult);
    expect(c.read(gameStateProvider).company.cash, before + p.net * mult);
    // İkinci çağrı kasayı tekrar değiştirmez.
    ctl.collectPayment(jobId, multiplier: mult);
    expect(c.read(gameStateProvider).company.cash, before + p.net * mult);
  });

  test('ödenmiş işler sınırlı tutulur', () {
    final c = makeContainer(balance: b, repo: InMemorySaveRepository());
    addTearDown(c.dispose);
    final ctl = c.read(gameControllerProvider.notifier);
    final keep = b.company.i('keepPaidJobs');
    for (var i = 0; i < keep + 3; i++) {
      final id = ctl.startJob(tenderForTier(b, 1, id: 't$i'), 180000)!;
      ctl.modifyJob(id, (j) => j.copyWith(volumeM3: 1));
      ctl.tapDig(id, 1);
      ctl.collectPayment(id);
    }
    final s = c.read(gameStateProvider);
    expect(s.jobs.length, keep);
    expect(s.company.stats.jobsCompleted, keep + 3);
  });

  test('botlar büyür, seviye güncellenir; sıralama ilçe açmaz (Aşama 6)', () {
    final base = freshState(b);
    final initialM3 = b.rivals.dList('initialM3');
    // Oyuncuyu bölge açılacak sıraya yakın koy.
    final pendik = b.region('pendik');
    final target = initialM3[pendik.unlockRank - 1] + 1;
    final initial = base.copyWith(
      company: base.company.copyWith(totalDugM3: target),
    );
    final c = makeContainer(
      balance: b,
      repo: InMemorySaveRepository(),
      initial: initial,
    );
    addTearDown(c.dispose);
    final ctl = c.read(gameControllerProvider.notifier);
    final rival0 = c.read(gameStateProvider).rivals.first.totalDugM3;
    ctl.advance(b.clock.d('rivalUpdateSec'));
    final s = c.read(gameStateProvider);
    expect(s.rivals.first.totalDugM3, greaterThan(rival0));
    expect(s.company.unlockedRegionIds, isNot(contains('pendik')));
    // Aşama 7: yalnız m³ sınıf atlatmaz (ciro ve İtibar şartı da var).
    expect(eco.companyLevelFor(target), greaterThan(1));
    expect(s.company.level, 1);
  });

  test('newId benzersiz', () {
    final c = makeContainer(balance: b, repo: InMemorySaveRepository());
    addTearDown(c.dispose);
    final ctl = c.read(gameControllerProvider.notifier);
    final a = ctl.newId('tender');
    final bId = ctl.newId('tender');
    expect(a, isNot(bId));
    final s = c.read(gameStateProvider);
    final used = {...s.vehicles.map((v) => v.id), ...s.staff.map((x) => x.id)};
    expect(used.contains(a) || used.contains(bId), isFalse);
  });

  test('resetGame kaydı siler ve yeni oyun kurar', () async {
    final repo = InMemorySaveRepository();
    final c = makeContainer(balance: b, repo: repo);
    addTearDown(c.dispose);
    final ctl = c.read(gameControllerProvider.notifier);
    ctl.addCash(12345);
    await ctl.flush();
    await ctl.resetGame();
    expect(c.read(gameStateProvider).company.cash, b.start.i('cash'));
    expect((await repo.load())!.company.cash, b.start.i('cash'));
  });
}
