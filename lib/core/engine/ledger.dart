// Ajan 1 — oyun takvimi, günlük kayıtlar (ledger) ve iş geçmişi (Bölüm 16.2).
//
// Tanım (DayRecord ile tutarlı): income − expenses = o gün kasaya giren net.
// - Hakediş: income = kasaya giren + iş giderleri + leasing kesintisi (brüt + zaman ayarı,
//   reklam çarpanı dahil); expenses = iş giderleri + leasing kesintisi.
// - Bonus nakit, ödüller, pasif gelir, çevrimdışı rapor, proje satışı → income.
// - Araç / eleman / yükseltme / yönetici / ofis / garaj / şube / arsa / proje aşaması ve
//   inşaat hafriyatı giderleri → expenses.
import 'dart:math' as math;

import '../config/balance.dart';
import '../models/models.dart';

/// Ledger son dashboard.keepDays günü tutar (en yeni sonda).
List<DayRecord> _trimDays(BalanceConfig b, List<DayRecord> ledger) {
  final keep = b.dashboard.i('keepDays');
  return ledger.length <= keep ? ledger : ledger.sublist(ledger.length - keep);
}

/// Bugünün (state.gameDay) kaydına ekler; kayıt yoksa açar.
GameState bookDay(
  BalanceConfig b,
  GameState s, {
  int income = 0,
  int expenses = 0,
  int jobs = 0,
  double dug = 0,
  int reputation = 0,
}) {
  if (income == 0 &&
      expenses == 0 &&
      jobs == 0 &&
      dug == 0 &&
      reputation == 0) {
    return s;
  }
  final ledger = [...s.ledger];
  final today = ledger.isNotEmpty && ledger.last.day == s.gameDay
      ? ledger.removeLast()
      : DayRecord(day: s.gameDay);
  ledger.add(
    today.add(
      income: income,
      expenses: expenses,
      jobs: jobs,
      dug: dug,
      reputation: reputation,
    ),
  );
  return s.copyWith(ledger: List.unmodifiable(_trimDays(b, ledger)));
}

/// Kasaya [delta] kadar giriş (+) ya da çıkış (−) kaydı.
GameState bookCash(BalanceConfig b, GameState s, int delta) =>
    delta >= 0 ? bookDay(b, s, income: delta) : bookDay(b, s, expenses: -delta);

/// Takvimi [dtSec] ilerletir: clock.daySec dolunca gameDay++ ve yeni (boş) gün kaydı.
/// Çok gün birden geçerse (çevrimdışı) en fazla dashboard.keepDays boş kayıt yazılır.
GameState advanceCalendar(BalanceConfig b, GameState s, double dtSec) {
  if (dtSec <= 0) return s;
  final daySec = b.clock.d('daySec');
  var elapsed = s.dayElapsedSec + dtSec;
  if (elapsed < daySec) return s.copyWith(dayElapsedSec: elapsed);
  final days = (elapsed / daySec).floor();
  elapsed -= days * daySec;
  final day = s.gameDay + days;
  final keep = b.dashboard.i('keepDays');
  final ledger = [
    ...s.ledger,
    for (var d = math.max(s.gameDay + 1, day - keep + 1); d <= day; d++)
      DayRecord(day: d),
  ];
  return s.copyWith(
    gameDay: day,
    dayElapsedSec: elapsed,
    ledger: List.unmodifiable(_trimDays(b, ledger)),
  );
}

/// Biten işi jobHistory'ye yazar (son dashboard.keepJobs, en yeni sonda).
/// [net] kasaya giren (çarpan dahil). İnşaat hafriyatı yazılmaz.
GameState recordJobHistory(BalanceConfig b, GameState s, Job job, int net) {
  if (job.constructionId != null) return s;
  final record = JobRecord(
    jobId: job.id,
    tier: job.tier,
    regionId: job.regionId,
    neighborhood: job.neighborhood,
    clientId: job.clientId,
    contractPrice: job.contractPrice,
    net: net,
    dugM3: job.volumeM3,
    durationSec: job.elapsedSec,
    finishedDay: s.gameDay,
    invited: job.invited,
    onTime: job.elapsedSec <= job.durationSec,
  );
  final keep = b.dashboard.i('keepJobs');
  final history = [...s.jobHistory, record];
  return s.copyWith(
    jobHistory: List.unmodifiable(
      history.length <= keep ? history : history.sublist(history.length - keep),
    ),
  );
}
