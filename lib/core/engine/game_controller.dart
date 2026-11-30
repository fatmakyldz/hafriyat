// Ajan 1 — oyun motoru. Public imzalar core/contracts/game_actions.dart ile sabittir.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/balance.dart';
import '../contracts/economy.dart';
import '../contracts/game_actions.dart';
import '../contracts/game_clock.dart';
import '../contracts/providers.dart';
import '../contracts/save_repository.dart';
import '../models/models.dart';
import 'new_game.dart';
import 'offline.dart';

/// Tek oyun durumu sahibi. lib/app/overrides.dart bunu gameStateProvider ve
/// gameActionsProvider'a bağlar. Diğer modüller bu dosyayı import ETMEZ.
final gameControllerProvider = NotifierProvider<GameController, GameState>(
  GameController.new,
);

/// Oyun saati (Timer) ve yaşam döngüsü dinleyicisi açık mı. Testler false verir
/// ve zamanı [GameController.advance] ile kendisi ilerletir.
final gameEngineRuntimeProvider = Provider<bool>((ref) => true);

class GameController extends Notifier<GameState> implements GameActions {
  Timer? _timer;
  AppLifecycleListener? _lifecycle;
  Future<void> _saveChain = Future<void>.value();

  // Sık değişmeyen alanlar için biriktiriciler (gereksiz nesne üretimini azaltır).
  double _pendingPlaySec = 0;
  double _pendingRivalSec = 0;
  double _sinceSaveSec = 0;

  final Map<String, PaymentBreakdown> _paidBreakdowns = {};

  /// Son öne gelişte hesaplanan çevrimdışı süre (sn, tavanlı). Aşama 3 kullanır.
  double lastOfflineSec = 0;

  BalanceConfig get _balance => ref.read(balanceProvider);
  Economy get _economy => ref.read(economyProvider);
  GameClock get _clock => ref.read(clockProvider);
  SaveRepository get _repo => ref.read(saveRepositoryProvider);

  @override
  GameState build() {
    final saved = ref.read(initialGameStateProvider);
    final now = _clock.nowMs();
    final GameState initial;
    if (saved == null) {
      initial = newGameState(_balance, _economy, now);
      _persist(initial);
    } else {
      lastOfflineSec = _offlineSince(saved.lastActiveAtMs, now);
      initial = saved;
    }

    if (ref.read(gameEngineRuntimeProvider)) {
      final tick = Duration(milliseconds: _balance.clock.i('tickMs'));
      final dt = tick.inMicroseconds / Duration.microsecondsPerSecond;
      _timer = Timer.periodic(tick, (_) => advance(dt));
      _lifecycle = AppLifecycleListener(
        onHide: _onBackground,
        onPause: _onBackground,
        onResume: _onResume,
      );
    }
    ref.onDispose(() {
      _timer?.cancel();
      _timer = null;
      _lifecycle?.dispose();
      _lifecycle = null;
    });
    return initial;
  }

  // ── Oyun saati ─────────────────────────────────────────────────

  /// Oyun zamanını [dtSec] kadar ilerletir (tick mantığı). Testler doğrudan çağırır.
  void advance(double dtSec) {
    if (dtSec <= 0) return;
    final s = state;
    final eco = _economy;
    final clock = _balance.clock;

    _pendingPlaySec += dtSec;
    _pendingRivalSec += dtSec;
    _sinceSaveSec += dtSec;

    // Aktif işler.
    List<Job>? jobs;
    var dug = 0.0;
    var anyFinished = false;
    for (var i = 0; i < s.jobs.length; i++) {
      final job = s.jobs[i];
      if (job.status != JobStatus.active) continue;
      final rate = eco.autoDigRate(job, s);
      final remaining = job.remainingM3;
      var step = dtSec;
      var amount = rate * dtSec;
      final done = remaining <= 0 || amount >= remaining;
      if (done) {
        amount = remaining;
        // İş tick ortasında bitti: elapsedSec yalnızca gereken kadar artar.
        step = rate > 0 ? remaining / rate : 0;
        anyFinished = true;
      }
      dug += amount;
      (jobs ??= [...s.jobs])[i] = job.copyWith(
        dugM3: done ? job.volumeM3 : job.dugM3 + amount,
        elapsedSec: job.elapsedSec + step,
        status: done ? JobStatus.finished : null,
      );
    }

    // Botlar daha seyrek güncellenir.
    List<Rival>? rivals;
    if (_pendingRivalSec >= clock.d('rivalUpdateSec')) {
      final t = _pendingRivalSec;
      _pendingRivalSec = 0;
      rivals = [
        for (final r in s.rivals)
          r.copyWith(totalDugM3: r.totalDugM3 + r.growthPerSec * t),
      ];
    }

    if (jobs != null || rivals != null) {
      var next = s.copyWith(
        jobs: jobs,
        rivals: rivals,
        playTimeSec: s.playTimeSec + _pendingPlaySec,
      );
      _pendingPlaySec = 0;
      next = next.copyWith(company: _progressCompany(next, dug));
      state = next;
    }

    if (anyFinished || _sinceSaveSec >= clock.d('autosaveSec')) {
      unawaited(_save());
    }
  }

  /// Kazılan hacmi ekler; seviye ve bölge kilidini günceller.
  Company _progressCompany(GameState s, double dug) {
    final c = s.company;
    final total = c.totalDugM3 + dug;
    final level = math.max(c.level, _economy.companyLevelFor(total));
    final withTotal = s.copyWith(
      company: c.copyWith(totalDugM3: total, level: level),
    );
    final regions = mergeUnlockedRegions(
      _balance,
      c.unlockedRegionIds,
      _economy.playerRank(withTotal),
    );
    return withTotal.company.copyWith(unlockedRegionIds: regions);
  }

  // ── Kayıt ve yaşam döngüsü ─────────────────────────────────────

  double _offlineSince(int lastActiveAtMs, int nowMs) => offlineElapsedSec(
    lastActiveAtMs: lastActiveAtMs,
    nowMs: nowMs,
    capSec: _balance.clock.d('offlineCapSec'),
  );

  Future<void> _persist(GameState snapshot) {
    final repo = _repo;
    _saveChain = _saveChain.then((_) => repo.save(snapshot)).catchError((
      Object e,
      StackTrace st,
    ) {
      debugPrint('save failed: $e');
    });
    return _saveChain;
  }

  Future<void> _save() {
    _sinceSaveSec = 0;
    // Biriken oynama süresini de yaz.
    state = state.copyWith(
      lastActiveAtMs: _clock.nowMs(),
      playTimeSec: state.playTimeSec + _pendingPlaySec,
    );
    _pendingPlaySec = 0;
    return _persist(state);
  }

  void _onBackground() => unawaited(flush());

  void _onResume() {
    final now = _clock.nowMs();
    // Aşama 1: Şantiye Şefi yok, çevrimdışı ilerleme uygulanmaz; süre yalnızca hesaplanır.
    lastOfflineSec = _offlineSince(state.lastActiveAtMs, now);
    state = state.copyWith(lastActiveAtMs: now);
  }

  // ── Yardımcılar ────────────────────────────────────────────────

  int _jobIndex(String jobId) => state.jobs.indexWhere((j) => j.id == jobId);

  GameState _replaceJob(GameState s, int index, Job job) =>
      s.copyWith(jobs: [...s.jobs]..[index] = job);

  // ── İhale ──────────────────────────────────────────────────────

  @override
  void setTenderBoard(List<Tender> board) {
    state = state.copyWith(tenderBoard: List.unmodifiable(board));
  }

  @override
  String newId(String prefix) {
    final n = state.nextId;
    state = state.copyWith(nextId: n + 1);
    return '${prefix}_$n';
  }

  @override
  String? startJob(Tender tender, int contractPrice) {
    final s = state;
    final eco = _economy;
    if (!eco.canTake(tender, s)) return null;
    final picked = eco.pickVehiclesFor(tender, s);
    if (picked.isEmpty) return null;

    final n = s.nextId;
    final jobId = 'job_$n';
    final ids = {for (final v in picked) v.id};
    final job = Job(
      id: jobId,
      tier: tender.tier,
      regionId: tender.regionId,
      volumeM3: tender.volumeM3,
      contractPrice: contractPrice,
      durationSec: tender.durationSec,
      vehicleIds: ids.toList(),
      invited: tender.invited,
    );
    final stats = s.company.stats;
    state = s.copyWith(
      nextId: n + 1,
      jobs: [...s.jobs, job],
      vehicles: [
        for (final v in s.vehicles)
          ids.contains(v.id) ? v.copyWith(jobId: () => jobId) : v,
      ],
      tenderBoard: [
        for (final t in s.tenderBoard)
          if (t.id != tender.id) t,
      ],
      company: tender.invited
          ? null
          : s.company.copyWith(
              stats: stats.copyWith(tendersWon: stats.tendersWon + 1),
            ),
    );
    unawaited(_save());
    return jobId;
  }

  @override
  void recordTenderLost(String tenderId) {
    final s = state;
    final stats = s.company.stats;
    state = s.copyWith(
      tenderBoard: [
        for (final t in s.tenderBoard)
          if (t.id != tenderId) t,
      ],
      company: s.company.copyWith(
        stats: stats.copyWith(tendersLost: stats.tendersLost + 1),
      ),
    );
  }

  // ── Şantiye ────────────────────────────────────────────────────

  @override
  double tapDig(String jobId, int combo) {
    final s = state;
    final i = _jobIndex(jobId);
    if (i < 0) return 0;
    final job = s.jobs[i];
    if (job.status != JobStatus.active) return 0;

    final want = _economy.tapBucketM3(job, s) * math.max(1, combo);
    final amount = math.min(want, job.remainingM3);
    final done = job.dugM3 + amount >= job.volumeM3;
    var next = _replaceJob(
      s,
      i,
      job.copyWith(
        dugM3: done ? job.volumeM3 : job.dugM3 + amount,
        status: done ? JobStatus.finished : null,
      ),
    );
    final stats = s.company.stats;
    next = next.copyWith(
      company: s.company.copyWith(
        stats: stats.copyWith(tapDigs: stats.tapDigs + 1),
      ),
    );
    next = next.copyWith(company: _progressCompany(next, amount));
    state = next;
    if (done) unawaited(_save());
    return amount;
  }

  @override
  void addJobBonusCash(String jobId, int amount, {bool goldenBucket = false}) {
    final s = state;
    final i = _jobIndex(jobId);
    var next = s.copyWith(
      company: s.company.copyWith(cash: s.company.cash + amount),
    );
    if (i >= 0) {
      final job = s.jobs[i];
      next = _replaceJob(
        next,
        i,
        job.copyWith(bonusCash: job.bonusCash + amount),
      );
    }
    state = next;
  }

  @override
  void recordCombo(int combo) {
    final stats = state.company.stats;
    if (combo <= stats.bestCombo) return;
    state = state.copyWith(
      company: state.company.copyWith(stats: stats.copyWith(bestCombo: combo)),
    );
  }

  @override
  void modifyJob(String jobId, Job Function(Job job) update) {
    final i = _jobIndex(jobId);
    if (i < 0) return;
    final job = state.jobs[i];
    if (job.status == JobStatus.paid) return;
    final u = update(job);
    // Yalnızca izin verilen alanlar alınır.
    var next = job.copyWith(
      volumeM3: u.volumeM3,
      contractPrice: u.contractPrice,
      paymentMult: u.paymentMult,
      rushDeadlineSec: () => u.rushDeadlineSec,
      slowUntilSec: () => u.slowUntilSec,
      slowMult: u.slowMult,
      chanceCardShown: u.chanceCardShown,
    );
    if (next.status == JobStatus.active && next.isDone) {
      next = next.copyWith(status: JobStatus.finished);
    }
    state = _replaceJob(state, i, next);
  }

  @override
  PaymentBreakdown collectPayment(String jobId, {int multiplier = 1}) {
    final s = state;
    final i = _jobIndex(jobId);
    if (i < 0) {
      final cached = _paidBreakdowns[jobId];
      if (cached != null) return cached;
      throw StateError('collectPayment: job $jobId not found');
    }
    final job = s.jobs[i];
    if (job.status == JobStatus.paid) {
      final cached = _paidBreakdowns[jobId];
      if (cached != null) return cached;
    }
    if (job.status != JobStatus.finished) {
      throw StateError('collectPayment: job $jobId is ${job.status.name}');
    }

    final p = _economy.computePayment(job, s);
    final credited = p.net > 0 ? p.net * math.max<int>(1, multiplier) : p.net;

    // Leasing kesintisini borçlu araçlara sırayla dağıt; işin araçlarını serbest bırak.
    var leaseLeft = p.leaseDeduction;
    final vehicles = <Vehicle>[];
    for (final v in s.vehicles) {
      var nv = v;
      if (leaseLeft > 0 && v.leaseRemaining > 0) {
        final take = math.min(leaseLeft, v.leaseRemaining);
        leaseLeft -= take;
        nv = nv.copyWith(leaseRemaining: v.leaseRemaining - take);
      }
      if (nv.jobId == job.id) nv = nv.copyWith(jobId: () => null);
      vehicles.add(nv);
    }

    // İşi paid yap; eski paid işlerden yalnızca son birkaçını tut.
    final keep = _balance.company.i('keepPaidJobs');
    final jobs = [...s.jobs]..[i] = job.copyWith(status: JobStatus.paid);
    var paidCount = jobs.where((j) => j.status == JobStatus.paid).length;
    jobs.removeWhere((j) {
      if (j.status != JobStatus.paid || paidCount <= keep) return false;
      paidCount--;
      return true;
    });

    final c = s.company;
    final stats = c.stats;
    state = s.copyWith(
      vehicles: vehicles,
      jobs: jobs,
      jobsSinceInterstitial: s.jobsSinceInterstitial + 1,
      company: c.copyWith(
        cash: math.max<int>(0, c.cash + credited),
        stats: stats.copyWith(
          jobsCompleted: stats.jobsCompleted + 1,
          totalEarned: stats.totalEarned + math.max<int>(0, credited),
        ),
      ),
    );
    _paidBreakdowns[jobId] = p;
    unawaited(flush());
    return p;
  }

  // ── Arayüz ─────────────────────────────────────────────────────

  @override
  void setTutorialStep(int step, {bool done = false}) {
    state = state.copyWith(tutorialStep: step, tutorialDone: done);
    unawaited(_save());
  }

  @override
  void updateSettings(GameSettings settings) {
    state = state.copyWith(settings: settings);
    unawaited(_save());
  }

  // ── Gelir / bağlılık ───────────────────────────────────────────

  @override
  void addCash(int amount) {
    state = state.copyWith(
      company: state.company.copyWith(
        cash: math.max<int>(0, state.company.cash + amount),
      ),
    );
    unawaited(_save());
  }

  @override
  void setRemoveAds(bool value) {
    state = state.copyWith(company: state.company.copyWith(removeAds: value));
    unawaited(_save());
  }

  @override
  void resetInterstitialCounter() {
    state = state.copyWith(jobsSinceInterstitial: 0);
  }

  // ── Yaşam döngüsü ──────────────────────────────────────────────

  @override
  Future<void> flush() => _save();

  @override
  Future<void> resetGame() async {
    await _saveChain;
    await _repo.clear();
    _pendingPlaySec = 0;
    _pendingRivalSec = 0;
    _sinceSaveSec = 0;
    _paidBreakdowns.clear();
    lastOfflineSec = 0;
    state = newGameState(_balance, _economy, _clock.nowMs());
    await _persist(state);
  }

  // ── Aşama 2-4 eki — TODO(Ajan1) ─────────────────────────────────

  @override
  void finishJobInstantly(String jobId) => throw UnimplementedError();

  @override
  bool buyVehicle(VehicleType type, {bool lease = false}) =>
      throw UnimplementedError();

  @override
  bool upgradeVehicle(String vehicleId) => throw UnimplementedError();

  @override
  bool buyOutRental(String vehicleId) => throw UnimplementedError();

  @override
  void setCandidates(List<Staff> candidates, int dayIndex) =>
      throw UnimplementedError();

  @override
  bool hireStaff(String candidateId) => throw UnimplementedError();

  @override
  bool upgradeManager(ManagerType type) => throw UnimplementedError();

  @override
  bool buyDumpSite() => throw UnimplementedError();

  @override
  bool upgradeQuarry() => throw UnimplementedError();

  @override
  void setAutoBid({required bool enabled, required double minMargin}) =>
      throw UnimplementedError();

  @override
  void setDaily(DailyState daily) => throw UnimplementedError();

  @override
  void recordSpin({required bool ad}) => throw UnimplementedError();

  @override
  bool claimMission(String missionId) => throw UnimplementedError();

  @override
  OfflineReport? takeOfflineReport({int multiplier = 1}) =>
      throw UnimplementedError();

  @override
  void recordNotification() => throw UnimplementedError();

  @override
  String? buyPlot(int plotIndex) => throw UnimplementedError();

  @override
  bool sellConstruction(String projectId) => throw UnimplementedError();
}
