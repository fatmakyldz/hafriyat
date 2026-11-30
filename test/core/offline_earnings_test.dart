// Ajan 1 — Şantiye Şefi ile çevrimdışı kazanç: şefle/şefsiz, tavan, çift sayma yok, 2x.
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';
import 'package:hafriyat_patronu/core/engine/game_controller.dart';
import 'package:hafriyat_patronu/core/engine/offline.dart';

import 'helpers.dart';

void main() {
  final b = loadBalance();
  final eco = DefaultEconomy(b);
  final minSec = b.offline.d('minSecForReport');
  final cap = b.clock.d('offlineCapSec');

  GameState withChief(GameState s, {bool chief = true}) => s.copyWith(
    managers: [
      for (final t in ManagerType.values)
        ManagerCard(
          type: t,
          level: t == ManagerType.siteChief && chief ? 1 : 0,
        ),
    ],
  );

  /// Başlangıç filosu bir tier-1 işinde, [lastActiveMs]'de kaydedilmiş durum.
  GameState savedWithJob({
    bool chief = true,
    bool passive = false,
    double volumeM3 = 500,
  }) {
    var s = withChief(freshState(b), chief: chief);
    final job = jobWithAllVehicles(s, id: 'job_off', volumeM3: volumeM3);
    s = s.copyWith(
      jobs: [job],
      vehicles: [for (final v in s.vehicles) v.copyWith(jobId: () => job.id)],
      dumpSiteOwned: passive,
      lastActiveAtMs: 1000,
    );
    return s;
  }

  group('applyOfflineProgress (saf)', () {
    test('şef yoksa hiçbir şey olmaz', () {
      final s = savedWithJob(chief: false, passive: true);
      final r = applyOfflineProgress(
        balance: b,
        economy: eco,
        state: s,
        seconds: 3600,
      );
      expect(r.report, isNull);
      expect(identical(r.state, s), isTrue);
    });

    test('minSecForReport altında hiçbir şey olmaz', () {
      final s = savedWithJob(passive: true);
      final r = applyOfflineProgress(
        balance: b,
        economy: eco,
        state: s,
        seconds: minSec - 1,
      );
      expect(r.report, isNull);
      expect(identical(r.state, s), isTrue);
    });

    test('iş biter: net hakediş + pasif gelir rapora, kasaya değil', () {
      final s = savedWithJob(passive: true);
      final job = s.jobs.single;
      final rate = eco.autoDigRate(job, s);
      final finishSec = job.volumeM3 / rate;
      final seconds = finishSec + 600;
      final r = applyOfflineProgress(
        balance: b,
        economy: eco,
        state: s,
        seconds: seconds,
      );
      final finished = job.copyWith(
        dugM3: job.volumeM3,
        elapsedSec: finishSec,
        status: JobStatus.finished,
      );
      final net = eco.computePayment(finished, s).net;
      final passive = eco.passiveIncomePerSec(s) * seconds;

      final out = r.state;
      expect(out.company.cash, s.company.cash); // kasa değişmedi
      expect(out.jobById('job_off')!.status, JobStatus.paid); // çift sayma yok
      expect(out.vehicles.every((v) => v.isIdle), isTrue);
      expect(out.company.stats.jobsCompleted, 1);
      expect(out.company.totalDugM3, closeTo(job.volumeM3, 1e-6));
      expect(r.report!.cash, closeTo(net + passive, 1));
      expect(r.report!.dugM3, closeTo(job.volumeM3, 1e-6));
      expect(r.report!.seconds, seconds.round());
      expect(out.pendingOffline, same(r.report));
    });

    test('bitmeyen iş süre kadar ilerler, para yok', () {
      final s = savedWithJob(volumeM3: 50000);
      final job = s.jobs.single;
      final rate = eco.autoDigRate(job, s);
      final seconds = job.volumeM3 / rate / 2;
      final r = applyOfflineProgress(
        balance: b,
        economy: eco,
        state: s,
        seconds: seconds,
      );
      final j = r.state.jobById('job_off')!;
      expect(j.status, JobStatus.active);
      expect(j.dugM3, closeTo(job.volumeM3 / 2, 1e-6));
      expect(j.elapsedSec, closeTo(seconds, 1e-6));
      expect(r.report!.cash, 0);
      expect(r.report!.dugM3, closeTo(job.volumeM3 / 2, 1e-6));
    });

    test('bekleyen raporun üstüne eklenir', () {
      final s = savedWithJob(passive: true).copyWith(
        jobs: const [],
        vehicles: [for (final v in freshState(b).vehicles) v],
        pendingOffline: () =>
            const OfflineReport(seconds: 100, cash: 5000, dugM3: 10),
      );
      final r = applyOfflineProgress(
        balance: b,
        economy: eco,
        state: s,
        seconds: 1000,
      );
      expect(r.report!.seconds, 1100);
      expect(
        r.report!.cash,
        5000 + (eco.passiveIncomePerSec(s) * 1000).round(),
      );
      expect(r.report!.dugM3, 10);
    });
  });

  group('GameController', () {
    test('açılışta: süre tavanlanır, rapor yazılır, take 2x kasaya, ikinci kez null', () {
      final saved = savedWithJob(passive: true);
      final clock = FakeClock(1000 + (cap * 3 * 1000).round());
      final c = makeContainer(
        balance: b,
        repo: InMemorySaveRepository(),
        initial: saved,
        clock: clock,
      );
      addTearDown(c.dispose);
      final ctl = c.read(gameControllerProvider.notifier);
      final s = c.read(gameStateProvider);
      expect(ctl.lastOfflineSec, cap);
      final report = s.pendingOffline!;
      expect(report.seconds, cap.round());
      expect(s.company.cash, saved.company.cash);

      final a = c.read(gameActionsProvider);
      final taken = a.takeOfflineReport(multiplier: 2)!;
      expect(taken.cash, report.cash);
      final after = c.read(gameStateProvider);
      expect(after.company.cash, saved.company.cash + report.cash * 2);
      expect(after.pendingOffline, isNull);
      expect(a.takeOfflineReport(), isNull);
      expect(
        c.read(gameStateProvider).company.cash,
        saved.company.cash + report.cash * 2,
      );
    });

    test('açılışta şef yoksa rapor yok, iş ilerlemez', () {
      final saved = savedWithJob(chief: false, passive: true);
      final c = makeContainer(
        balance: b,
        repo: InMemorySaveRepository(),
        initial: saved,
        clock: FakeClock(1000 + 3600 * 1000),
      );
      addTearDown(c.dispose);
      final s = c.read(gameStateProvider);
      expect(s.pendingOffline, isNull);
      expect(s.jobById('job_off')!.dugM3, 0);
      expect(s.company.cash, saved.company.cash);
    });

    test('öne gelişte (onResume) rapor yazılır', () {
      final saved = savedWithJob(passive: true);
      final clock = FakeClock(1000);
      final c = makeContainer(
        balance: b,
        repo: InMemorySaveRepository(),
        initial: saved,
        clock: clock,
      );
      addTearDown(c.dispose);
      final ctl = c.read(gameControllerProvider.notifier);
      expect(c.read(gameStateProvider).pendingOffline, isNull);
      clock.ms += 2 * 3600 * 1000;
      ctl.onResume();
      final s = c.read(gameStateProvider);
      expect(ctl.lastOfflineSec, 2 * 3600);
      expect(s.pendingOffline, isNotNull);
      expect(s.jobById('job_off')!.status, JobStatus.paid);
      expect(s.lastActiveAtMs, clock.ms);
      // Hemen ikinci öne geliş: süre ~0, rapor değişmez.
      final pending = s.pendingOffline;
      ctl.onResume();
      expect(c.read(gameStateProvider).pendingOffline, same(pending));
    });
  });
}
