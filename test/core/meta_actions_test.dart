// Ajan 1 — Aşama 3 motor eylemleri: görev ilerlemesi ve claimMission, altın kova,
// günlük kombo, çark, bildirim sayacı, işi anında bitir.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/game_controller.dart';
import 'package:hafriyat_patronu/core/engine/missions_progress.dart';

import 'helpers.dart';

void main() {
  final b = loadBalance();

  ProviderContainer container([GameState? initial]) {
    final c = makeContainer(
      balance: b,
      repo: InMemorySaveRepository(),
      initial: initial,
    );
    addTearDown(c.dispose);
    return c;
  }

  group('missionProgress', () {
    final base = freshState(b);
    final s = base.copyWith(
      company: base.company.copyWith(
        totalDugM3: 4500,
        stats: const CompanyStats(
          tendersWon: 5,
          jobsCompleted: 4,
          goldenBuckets: 3,
        ),
      ),
      daily: const DailyState(bestComboToday: 4),
    );
    Mission m(MissionType t, double baseline) =>
        Mission(id: 'm', type: t, target: 2, baseline: baseline, reward: 100);

    test('sayaç eksi baseline', () {
      expect(missionProgress(m(MissionType.winTenders, 2), s), 3);
      expect(missionProgress(m(MissionType.digM3, 1500), s), 3000);
      expect(missionProgress(m(MissionType.completeJobs, 4), s), 0);
      expect(missionProgress(m(MissionType.goldenBuckets, 1), s), 2);
    });

    test('reachCombo günlük en iyi kombo, baseline yok sayılır', () {
      expect(missionProgress(m(MissionType.reachCombo, 99), s), 4);
    });

    test('eksiye inmez; missionCounter baseline verir', () {
      expect(missionProgress(m(MissionType.winTenders, 10), s), 0);
      expect(missionCounter(MissionType.digM3, s), 4500);
      expect(missionCounter(MissionType.reachCombo, s), 0);
    });
  });

  group('claimMission', () {
    test('tamamlanmamışsa false, tamamlanınca ödül bir kez', () {
      final c = container(freshState(b));
      final a = c.read(gameActionsProvider);
      a.setDaily(
        const DailyState(
          dayIndex: 10,
          missions: [
            Mission(
              id: 'gold',
              type: MissionType.goldenBuckets,
              target: 2,
              baseline: 0,
              reward: 7777,
            ),
          ],
        ),
      );
      final cash0 = c.read(gameStateProvider).company.cash;
      expect(a.claimMission('gold'), isFalse);
      expect(a.claimMission('yok'), isFalse);

      a.addJobBonusCash('yok', 100, goldenBucket: true);
      a.addJobBonusCash('yok', 100);
      expect(c.read(gameStateProvider).company.stats.goldenBuckets, 1);
      expect(a.claimMission('gold'), isFalse);
      a.addJobBonusCash('yok', 100, goldenBucket: true);

      expect(a.claimMission('gold'), isTrue);
      final s = c.read(gameStateProvider);
      expect(s.company.cash, cash0 + 300 + 7777);
      expect(s.daily.missions.single.claimed, isTrue);
      expect(a.claimMission('gold'), isFalse);
      expect(c.read(gameStateProvider).company.cash, cash0 + 300 + 7777);
    });

    test('reachCombo: recordCombo günlük en iyiyi günceller', () {
      final c = container(freshState(b));
      final a = c.read(gameActionsProvider);
      a.setDaily(
        const DailyState(
          dayIndex: 1,
          missions: [
            Mission(
              id: 'combo',
              type: MissionType.reachCombo,
              target: 5,
              baseline: 0,
              reward: 1000,
            ),
          ],
        ),
      );
      a.recordCombo(3);
      expect(a.claimMission('combo'), isFalse);
      a.recordCombo(5);
      a.recordCombo(2);
      final s = c.read(gameStateProvider);
      expect(s.daily.bestComboToday, 5);
      expect(s.company.stats.bestCombo, 5);
      expect(a.claimMission('combo'), isTrue);

      // Yeni gün: tüm zamanların en iyisi 5 kalır, günlük yeniden yükselir.
      a.setDaily(const DailyState(dayIndex: 2));
      a.recordCombo(3);
      final s2 = c.read(gameStateProvider);
      expect(s2.daily.bestComboToday, 3);
      expect(s2.company.stats.bestCombo, 5);
    });
  });

  test('çark ve bildirim sayaçları', () {
    final c = container(freshState(b));
    final a = c.read(gameActionsProvider);
    a.setDaily(const DailyState(dayIndex: 3));
    a.recordSpin(ad: false);
    a.recordSpin(ad: true);
    a.recordSpin(ad: true);
    a.recordNotification();
    final d = c.read(gameStateProvider).daily;
    expect(d.dayIndex, 3);
    expect(d.freeSpinsUsed, 1);
    expect(d.adSpinsUsed, 2);
    expect(d.notificationsToday, 1);
  });

  test('finishJobInstantly: hacim tamam, süre değişmez, prim yüksek', () {
    final c = container(freshState(b));
    final ctl = c.read(gameControllerProvider.notifier);
    final a = c.read(gameActionsProvider);
    final tender = tenderForTier(b, 1);
    final jobId = a.startJob(tender, tender.estimatedValue)!;
    ctl.advance(5);
    final before = c.read(gameStateProvider);
    final elapsed = before.jobById(jobId)!.elapsedSec;
    a.finishJobInstantly(jobId);
    final s = c.read(gameStateProvider);
    final job = s.jobById(jobId)!;
    expect(job.status, JobStatus.finished);
    expect(job.dugM3, job.volumeM3);
    expect(job.elapsedSec, elapsed);
    expect(s.company.totalDugM3, closeTo(job.volumeM3, 1e-6));
    final p = a.collectPayment(jobId);
    expect(p.timeAdjustment, greaterThan(0));
    // Bitmiş işe ikinci çağrı etkisiz.
    a.finishJobInstantly(jobId);
  });
}
