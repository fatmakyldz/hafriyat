// Ajan 1 — çevrimdışı geçen süre ve Şantiye Şefi ile çevrimdışı kazanç (saf fonksiyonlar).
import 'dart:math' as math;

import '../config/balance.dart';
import '../contracts/economy.dart';
import '../models/models.dart';
import 'ledger.dart';
import 'projects.dart';
import 'settle.dart';

/// Son etkin an ile şimdi arasındaki süre (sn), [capSec] ile sınırlı.
/// Kayıt anı bilinmiyorsa (≤ 0) ya da saat geri gitmişse 0.
double offlineElapsedSec({
  required int lastActiveAtMs,
  required int nowMs,
  required double capSec,
}) {
  if (lastActiveAtMs <= 0 || nowMs <= lastActiveAtMs) return 0;
  final sec =
      Duration(milliseconds: nowMs - lastActiveAtMs).inMicroseconds /
      Duration.microsecondsPerSecond;
  return sec > capSec ? capSec : sec;
}

/// Çevrimdışı ilerlemenin sonucu.
typedef OfflineOutcome = ({GameState state, OfflineReport? report});

/// Bölüm 5: Şantiye Şefi varsa oyun kapalıyken geçen [seconds] (zaten tavanlı) boyunca
/// aktif işler dokunmadan hızla kazılır. O sürede biten işlerin net hakedişi ve
/// pasif gelir kasaya DEĞİL rapora yazılır (`pendingOffline`, takeOfflineReport ile
/// kasaya geçer); biten işler paid yapılır, böylece çift sayılmaz. Temel kazısı biten
/// projeler sonraki aşamaya geçer (giderleri kasadan düşer); süreli aşamalar ilerler,
/// satıştaki projelerin hasılatı rapora yazılır.
/// Şef yoksa ya da süre offline.minSecForReport altındaysa hiçbir şey olmaz.
/// Bekleyen eski rapor varsa üstüne eklenir. Zararlı işlerin eksi neti raporu
/// sıfırın altına indirmez.
OfflineOutcome applyOfflineProgress({
  required BalanceConfig balance,
  required Economy economy,
  required GameState state,
  required double seconds,
}) {
  if (seconds < balance.offline.d('minSecForReport') ||
      !state.manager(ManagerType.siteChief).owned) {
    return (state: state, report: null);
  }

  var s = state;
  var reportCash = economy.passiveIncomePerSec(s) * seconds;
  var dugTotal = 0.0;

  // Süresi işleyen ve satıştaki projeler tüm süre boyunca ilerler; satış hasılatı rapora.
  final projects = advanceProjects(
    balance,
    economy,
    s,
    seconds,
    creditCash: false,
  );
  s = projects.state;
  reportCash += projects.salesCash;

  for (final original in state.jobs) {
    if (original.status != JobStatus.active) continue;
    final job = s.jobById(original.id);
    if (job == null) continue;
    final rate = economy.autoDigRate(job, s);
    if (rate <= 0) continue;
    final remaining = job.remainingM3;
    final finishSec = remaining / rate;
    final index = s.jobs.indexWhere((j) => j.id == job.id);
    if (finishSec > seconds) {
      final amount = rate * seconds;
      dugTotal += amount;
      s = s.copyWith(
        jobs: [...s.jobs]
          ..[index] = job.copyWith(
            dugM3: job.dugM3 + amount,
            elapsedSec: job.elapsedSec + seconds,
          ),
      );
      continue;
    }
    dugTotal += remaining;
    final done = job.copyWith(
      dugM3: job.volumeM3,
      elapsedSec: job.elapsedSec + finishSec,
      status: JobStatus.finished,
    );
    s = s.copyWith(jobs: [...s.jobs]..[index] = done);
    if (done.constructionId != null) {
      s = closeConstructionJob(
        balance,
        economy,
        s,
        done.id,
        buildHeadStartSec: seconds - finishSec,
      );
    } else {
      final p = economy.computePayment(done, s);
      reportCash += p.net;
      s = closeJob(balance, s, done.id, p, cashDelta: 0);
      s = recordJobHistory(balance, s, done, p.net);
      s = rewardFinishedJob(balance, economy, s, done);
    }
  }

  s = progressCompany(balance, economy, s, dugTotal);

  final cash = math.max(0, reportCash.round());
  if (cash <= 0 && dugTotal <= 0) return (state: s, report: null);

  final prev = s.pendingOffline;
  final report = OfflineReport(
    seconds: seconds.round() + (prev?.seconds ?? 0),
    cash: cash + (prev?.cash ?? 0),
    dugM3: dugTotal + (prev?.dugM3 ?? 0),
  );
  return (state: s.copyWith(pendingOffline: () => report), report: report);
}
