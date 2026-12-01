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
import 'missions_progress.dart';
import 'new_game.dart';
import 'offline.dart';
import 'settle.dart';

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
  double _pendingPassiveSec = 0;

  /// Pasif gelirin tam ₺'ye varmayan kalanı, bir sonraki ödemeye eklenir.
  double _passiveRemainder = 0;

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
      final applied = _applyOffline(saved, lastOfflineSec);
      initial = applied.copyWith(lastActiveAtMs: now);
      if (!identical(applied, saved)) _persist(initial);
    }

    if (ref.read(gameEngineRuntimeProvider)) {
      final tick = Duration(milliseconds: _balance.clock.i('tickMs'));
      final dt = tick.inMicroseconds / Duration.microsecondsPerSecond;
      _timer = Timer.periodic(tick, (_) => advance(dt));
      _lifecycle = AppLifecycleListener(
        onHide: _onBackground,
        onPause: _onBackground,
        onResume: onResume,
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
    _pendingPassiveSec += dtSec;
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

    // Pasif gelir (döküm sahası, taş ocağı) seyrek ödenir.
    var passive = 0;
    if (_pendingPassiveSec >= clock.d('passiveIncomeSec')) {
      final amount =
          eco.passiveIncomePerSec(s) * _pendingPassiveSec + _passiveRemainder;
      _pendingPassiveSec = 0;
      passive = amount.floor();
      _passiveRemainder = amount - passive;
    }

    // Kaba inşaat sayacı.
    List<ConstructionProject>? constructions;
    if (s.constructions.any((c) => c.phase == ConstructionPhase.building)) {
      constructions = [
        for (final c in s.constructions) advanceBuilding(_balance, c, dtSec),
      ];
    }

    if (jobs != null ||
        rivals != null ||
        passive > 0 ||
        constructions != null) {
      var next = s.copyWith(
        jobs: jobs,
        rivals: rivals,
        constructions: constructions,
        playTimeSec: s.playTimeSec + _pendingPlaySec,
        company: passive > 0
            ? s.company.copyWith(cash: s.company.cash + passive)
            : null,
      );
      _pendingPlaySec = 0;
      next = progressCompany(_balance, eco, next, dug);
      state = next;
    }

    if (state.jobs.any((j) => j.status == JobStatus.finished)) _settleAuto();
    if (anyFinished || _sinceSaveSec >= clock.d('autosaveSec')) {
      unawaited(_save());
    }
  }

  /// Hakediş ekranı açılmayan biten işler: inşaat temel kazısı her zaman motorca
  /// kapatılır; Muhasebeci varsa diğer biten işler de otomatik tahsil edilir.
  void _settleAuto() {
    var s = state;
    var changed = false;
    for (final job in s.jobs) {
      if (job.status == JobStatus.finished && job.constructionId != null) {
        s = closeConstructionJob(_balance, _economy, s, job.id);
        changed = true;
      }
    }
    if (changed) {
      state = s;
      unawaited(_save());
    }
    if (!state.manager(ManagerType.accountant).owned) return;
    for (final job in state.finishedJobs) {
      if (job.constructionId == null) collectPayment(job.id);
    }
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

  /// Şantiye Şefi varsa çevrimdışı ilerlemeyi uygular (yoksa [s] aynen döner).
  GameState _applyOffline(GameState s, double seconds) => applyOfflineProgress(
    balance: _balance,
    economy: _economy,
    state: s,
    seconds: seconds,
  ).state;

  /// Uygulama öne geldi: arada geçen süre (tavanlı) Şantiye Şefi varsa işlenir.
  /// Yaşam döngüsü dinleyicisi çağırır; testler doğrudan çağırabilir.
  void onResume() {
    final now = _clock.nowMs();
    lastOfflineSec = _offlineSince(state.lastActiveAtMs, now);
    final before = state;
    state = _applyOffline(before, lastOfflineSec).copyWith(lastActiveAtMs: now);
    if (!identical(before.pendingOffline, state.pendingOffline)) {
      unawaited(_save());
    }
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
    next = progressCompany(_balance, _economy, next, amount);
    state = next;
    if (done) {
      _settleAuto();
      unawaited(_save());
    }
    return amount;
  }

  @override
  void addJobBonusCash(String jobId, int amount, {bool goldenBucket = false}) {
    final s = state;
    final i = _jobIndex(jobId);
    final stats = s.company.stats;
    var next = s.copyWith(
      company: s.company.copyWith(
        cash: math.max<int>(0, s.company.cash + amount),
        stats: goldenBucket
            ? stats.copyWith(goldenBuckets: stats.goldenBuckets + 1)
            : null,
      ),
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
    final s = state;
    final stats = s.company.stats;
    final best = combo > stats.bestCombo;
    final today = combo > s.daily.bestComboToday;
    if (!best && !today) return;
    state = s.copyWith(
      company: best
          ? s.company.copyWith(stats: stats.copyWith(bestCombo: combo))
          : null,
      daily: today ? s.daily.copyWith(bestComboToday: combo) : null,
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
    final finished = next.status == JobStatus.active && next.isDone;
    if (finished) next = next.copyWith(status: JobStatus.finished);
    state = _replaceJob(state, i, next);
    if (finished) _settleAuto();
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
    state = closeJob(
      _balance,
      s,
      jobId,
      p,
      cashDelta: credited,
      interstitial: true,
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
    _pendingPassiveSec = 0;
    _passiveRemainder = 0;
    _paidBreakdowns.clear();
    lastOfflineSec = 0;
    state = newGameState(_balance, _economy, _clock.nowMs());
    await _persist(state);
  }

  // ── Ortak alım yardımcıları ─────────────────────────────────────

  /// Kasa [cost]'u karşılıyorsa düşer, stats.purchases++ yapar, ardından [apply]
  /// ile durumu değiştirip elemanları otomatik atar. Yetmezse false, durum aynı.
  bool _purchase(int? cost, GameState Function(GameState s) apply) {
    final s = state;
    if (cost == null || cost < 0 || s.company.cash < cost) return false;
    final stats = s.company.stats;
    var next = s.copyWith(
      company: s.company.copyWith(
        cash: s.company.cash - cost,
        stats: stats.copyWith(purchases: stats.purchases + 1),
      ),
    );
    next = autoAssignCrew(_balance, apply(next));
    state = next;
    unawaited(_save());
    return true;
  }

  // ── Şantiye (Aşama 3) ──────────────────────────────────────────

  @override
  void finishJobInstantly(String jobId) {
    final s = state;
    final i = _jobIndex(jobId);
    if (i < 0) return;
    final job = s.jobs[i];
    if (job.status != JobStatus.active) return;
    final amount = job.remainingM3;
    var next = _replaceJob(
      s,
      i,
      job.copyWith(dugM3: job.volumeM3, status: JobStatus.finished),
    );
    next = progressCompany(_balance, _economy, next, amount);
    state = next;
    _settleAuto();
    unawaited(_save());
  }

  // ── Filo ve iş gücü ────────────────────────────────────────────

  @override
  bool buyVehicle(VehicleType type, {bool lease = false}) {
    final eco = _economy;
    final price = eco.vehiclePrice(type);
    final pay = lease ? eco.leaseDownPayment(type) : price;
    return _purchase(pay, (s) {
      final n = s.nextId;
      final vehicle = Vehicle(
        id: 'veh_$n',
        type: type,
        leaseRemaining: lease ? price - pay : 0,
      );
      return s.copyWith(nextId: n + 1, vehicles: [...s.vehicles, vehicle]);
    });
  }

  @override
  bool upgradeVehicle(String vehicleId) {
    final v = state.vehicleById(vehicleId);
    if (v == null) return false;
    return _purchase(
      _economy.upgradeCost(v),
      (s) => s.copyWith(
        vehicles: [
          for (final x in s.vehicles)
            x.id == vehicleId ? x.copyWith(level: x.level + 1) : x,
        ],
      ),
    );
  }

  @override
  bool buyOutRental(String vehicleId) {
    final v = state.vehicleById(vehicleId);
    if (v == null || !v.rented) return false;
    return _purchase(
      _economy.vehiclePrice(v.type),
      (s) => s.copyWith(
        vehicles: [
          for (final x in s.vehicles)
            x.id == vehicleId ? x.copyWith(rented: false) : x,
        ],
      ),
    );
  }

  @override
  void setCandidates(List<Staff> candidates, int dayIndex) {
    state = state.copyWith(
      candidates: List.unmodifiable(candidates),
      candidatesDay: dayIndex,
    );
    unawaited(_save());
  }

  @override
  bool hireStaff(String candidateId) {
    final candidate = state.candidates
        .where((c) => c.id == candidateId)
        .firstOrNull;
    if (candidate == null) return false;
    return _purchase(_economy.hireCost(candidate.stars), (s) {
      var n = s.nextId;
      var id = candidate.id;
      if (s.staffById(id) != null) id = 'staff_${n++}';
      final hired = Staff(id: id, role: candidate.role, stars: candidate.stars);
      return s.copyWith(
        nextId: n,
        staff: [...s.staff, hired],
        candidates: [
          for (final c in s.candidates)
            if (c.id != candidateId) c,
        ],
      );
    });
  }

  @override
  bool upgradeManager(ManagerType type) =>
      _purchase(_economy.managerUpgradeCost(type, state), (s) {
        final current = s.manager(type);
        final upgraded = current.copyWith(level: current.level + 1);
        final has = s.managers.any((m) => m.type == type);
        return s.copyWith(
          managers: has
              ? [for (final m in s.managers) m.type == type ? upgraded : m]
              : [...s.managers, upgraded],
        );
      });

  @override
  bool buyDumpSite() {
    if (state.dumpSiteOwned) return false;
    return _purchase(
      _economy.dumpSitePrice(),
      (s) => s.copyWith(dumpSiteOwned: true),
    );
  }

  @override
  bool upgradeQuarry() => _purchase(
    _economy.quarryUpgradeCost(state.quarryLevel),
    (s) => s.copyWith(quarryLevel: s.quarryLevel + 1),
  );

  @override
  void setAutoBid({required bool enabled, required double minMargin}) {
    state = state.copyWith(
      autoBidEnabled: enabled,
      autoBidMinMargin: minMargin.clamp(0.0, 1.0),
    );
    unawaited(_save());
  }

  // ── Gelir / bağlılık (Aşama 3) ─────────────────────────────────

  @override
  void setDaily(DailyState daily) {
    state = state.copyWith(daily: daily);
    unawaited(_save());
  }

  @override
  void recordSpin({required bool ad}) {
    final d = state.daily;
    state = state.copyWith(
      daily: ad
          ? d.copyWith(adSpinsUsed: d.adSpinsUsed + 1)
          : d.copyWith(freeSpinsUsed: d.freeSpinsUsed + 1),
    );
    unawaited(_save());
  }

  @override
  bool claimMission(String missionId) {
    final s = state;
    final mission = s.daily.missions
        .where((m) => m.id == missionId)
        .firstOrNull;
    if (mission == null || mission.claimed || !missionComplete(mission, s)) {
      return false;
    }
    state = s.copyWith(
      company: s.company.copyWith(cash: s.company.cash + mission.reward),
      daily: s.daily.copyWith(
        missions: [
          for (final m in s.daily.missions)
            m.id == missionId ? m.copyWith(claimed: true) : m,
        ],
      ),
    );
    unawaited(_save());
    return true;
  }

  @override
  OfflineReport? takeOfflineReport({int multiplier = 1}) {
    final s = state;
    final report = s.pendingOffline;
    if (report == null) return null;
    final credited = report.cash * math.max<int>(1, multiplier);
    final stats = s.company.stats;
    state = s.copyWith(
      pendingOffline: () => null,
      company: s.company.copyWith(
        cash: s.company.cash + credited,
        stats: stats.copyWith(totalEarned: stats.totalEarned + credited),
      ),
    );
    unawaited(_save());
    return report;
  }

  @override
  void recordNotification() {
    final d = state.daily;
    state = state.copyWith(
      daily: d.copyWith(notificationsToday: d.notificationsToday + 1),
    );
    unawaited(_save());
  }

  // ── Müteahhitlik (Aşama 4) ─────────────────────────────────────

  @override
  String? buyPlot(int plotIndex) {
    final s = state;
    final eco = _economy;
    final b = _balance;
    if (!eco.contractorLicensed(s)) return null;
    final plots = b.construction.subList('plots');
    if (plotIndex < 0 || plotIndex >= plots.length) return null;
    final plot = plots[plotIndex];
    final price = plot.i('price');
    if (s.company.cash < price) return null;

    // Filo şartı: ilk kademe kadar (canTake ile aynı mantık). Boşta daha çok araç
    // varsa hacme uygun kademenin istediği kadarı atanır.
    final volume = plot.d('volumeM3');
    final base = b.tiers.first;
    final wanted = b.tier(tierForVolume(b, volume));
    int idleCrewed(String role) => s.vehicles
        .where((v) => v.isIdle && v.hasCrew && b.vehicles[v.type]!.role == role)
        .length;
    final probe = Tender(
      id: 'plot_$plotIndex',
      tier: wanted.tier,
      regionId: s.company.unlockedRegionIds.isEmpty
          ? b.start.s('regionId')
          : s.company.unlockedRegionIds.first,
      volumeM3: volume,
      durationSec: plot.i('durationSec'),
      estimatedValue: 0,
      minHaul: math.max(
        base.minHaul,
        math.min(wanted.minHaul, idleCrewed('haul')),
      ),
      minDig: math.max(base.minDig, math.min(wanted.minDig, idleCrewed('dig'))),
    );
    if (!eco.canTake(probe, s)) return null;
    final picked = eco.pickVehiclesFor(probe, s);
    if (picked.isEmpty) return null;

    final n = s.nextId;
    final jobId = 'job_$n';
    final projectId = 'con_${n + 1}';
    final ids = {for (final v in picked) v.id};
    final job = Job(
      id: jobId,
      tier: probe.tier,
      regionId: probe.regionId,
      volumeM3: volume,
      contractPrice: 0,
      durationSec: probe.durationSec,
      vehicleIds: ids.toList(),
      constructionId: projectId,
    );
    final project = ConstructionProject(
      id: projectId,
      plotIndex: plotIndex,
      jobId: jobId,
      phase: ConstructionPhase.excavation,
    );
    final stats = s.company.stats;
    state = s.copyWith(
      nextId: n + 2,
      jobs: [...s.jobs, job],
      constructions: [...s.constructions, project],
      vehicles: [
        for (final v in s.vehicles)
          ids.contains(v.id) ? v.copyWith(jobId: () => jobId) : v,
      ],
      company: s.company.copyWith(
        cash: s.company.cash - price,
        stats: stats.copyWith(purchases: stats.purchases + 1),
      ),
    );
    unawaited(_save());
    return projectId;
  }

  @override
  bool sellConstruction(String projectId) {
    final s = state;
    final project = s.constructions.where((c) => c.id == projectId).firstOrNull;
    if (project == null || project.phase != ConstructionPhase.ready) {
      return false;
    }
    final sale = _balance.construction
        .subList('plots')[project.plotIndex]
        .i('salePrice');
    final stats = s.company.stats;
    state = s.copyWith(
      constructions: [
        for (final c in s.constructions)
          if (c.id != projectId) c,
      ],
      company: s.company.copyWith(
        cash: s.company.cash + sale,
        stats: stats.copyWith(totalEarned: stats.totalEarned + sale),
      ),
    );
    unawaited(_save());
    return true;
  }

  // ── Aşama 5 eki — TODO(Ajan1) ───────────────────────────────────

  @override
  void setIdentity(CompanyIdentity identity) => throw UnimplementedError();

  @override
  void refreshCandidates() => throw UnimplementedError();

  @override
  bool prestige() => throw UnimplementedError();

  @override
  bool buyPerk(HoldingPerk perk) => throw UnimplementedError();

  @override
  bool unlockAchievement(String id) => throw UnimplementedError();
}
