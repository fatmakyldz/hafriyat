// Ajan 1 — oyun motoru. Public imzalar core/contracts/game_actions.dart ile sabittir.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/balance.dart';
import '../config/city.dart';
import '../contracts/economy.dart';
import '../contracts/game_actions.dart';
import '../contracts/game_clock.dart';
import '../contracts/providers.dart';
import '../contracts/save_repository.dart';
import '../models/models.dart';
import 'candidates_gen.dart';
import 'ledger.dart';
import 'missions_progress.dart';
import 'new_game.dart';
import 'offline.dart';
import 'projects.dart';
import 'settle.dart';

/// Tek oyun durumu sahibi. lib/app/overrides.dart bunu gameStateProvider ve
/// gameActionsProvider'a bağlar. Diğer modüller bu dosyayı import ETMEZ.
final gameControllerProvider = NotifierProvider<GameController, GameState>(
  GameController.new,
);

/// Oyun saati (Timer) ve yaşam döngüsü dinleyicisi açık mı. Testler false verir
/// ve zamanı [GameController.advance] ile kendisi ilerletir.
final gameEngineRuntimeProvider = Provider<bool>((ref) => true);

/// Motorun rastgelelik kaynağı (aday üretimi). Testler tohumlu verebilir.
final engineRandomProvider = Provider<math.Random>((ref) => math.Random());

class GameController extends Notifier<GameState> implements GameActions {
  Timer? _timer;
  AppLifecycleListener? _lifecycle;
  Future<void> _saveChain = Future<void>.value();

  // Sık değişmeyen alanlar için biriktiriciler (gereksiz nesne üretimini azaltır).
  double _pendingPlaySec = 0;
  double _pendingRivalSec = 0;
  double _sinceSaveSec = 0;
  double _pendingPassiveSec = 0;

  /// Takvime henüz yazılmamış süre (state.dayElapsedSec'e katlanır).
  double _pendingDaySec = 0;

  /// Pasif gelirin tam ₺'ye varmayan kalanı, bir sonraki ödemeye eklenir.
  double _passiveRemainder = 0;

  final Map<String, PaymentBreakdown> _paidBreakdowns = {};

  /// Son öne gelişte hesaplanan çevrimdışı süre (sn, tavanlı). Aşama 3 kullanır.
  double lastOfflineSec = 0;

  BalanceConfig get _balance => ref.read(balanceProvider);
  Economy get _economy => ref.read(economyProvider);
  GameClock get _clock => ref.read(clockProvider);
  SaveRepository get _repo => ref.read(saveRepositoryProvider);
  late final math.Random _random = ref.read(engineRandomProvider);

  /// İlçe verisi; verilmemişse (testler) null — ilçe kimlikleri doğrulanmaz.
  CityConfig? get _city {
    try {
      return ref.read(cityProvider);
    } on Object {
      return null;
    }
  }

  bool _validDistrict(String id) {
    final city = _city;
    return city == null ? id.isNotEmpty : city.byId(id) != null;
  }

  @override
  GameState build() {
    final saved = ref.read(initialGameStateProvider);
    final now = _clock.nowMs();
    GameState initial;
    var dirty = false;
    if (saved == null) {
      initial = newGameState(_balance, _economy, now);
      dirty = true;
    } else {
      final migrated = _migrateConstructions(_migrateHolding(saved));
      lastOfflineSec = _offlineSince(migrated, now);
      final applied = _applyOffline(migrated, lastOfflineSec);
      initial = applied.copyWith(lastActiveAtMs: now);
      dirty = !identical(applied, saved);
    }
    // Yeni oyunda (ya da süresi dolmuşsa) adaylar hemen gelir.
    if (now >= initial.candidatesRefreshAtMs) {
      initial = _withNewCandidates(initial, now);
      dirty = true;
    }
    if (dirty) _persist(initial);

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
    _pendingDaySec += dtSec;
    final dayDue = s.dayElapsedSec + _pendingDaySec >= clock.d('daySec');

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

    // Proje aşama süreleri ve satış.
    final projectsTick = projectsNeedTick(s);

    if (jobs != null ||
        rivals != null ||
        passive > 0 ||
        projectsTick ||
        dayDue) {
      var next = s.copyWith(
        jobs: jobs,
        rivals: rivals,
        playTimeSec: s.playTimeSec + _pendingPlaySec,
        company: passive > 0
            ? s.company.copyWith(cash: s.company.cash + passive)
            : null,
      );
      _pendingPlaySec = 0;
      next = advanceCalendar(_balance, next, _pendingDaySec);
      _pendingDaySec = 0;
      next = bookDay(_balance, next, income: passive);
      if (projectsTick) {
        next = advanceProjects(
          _balance,
          eco,
          next,
          dtSec,
          creditCash: true,
        ).state;
      }
      next = progressCompany(_balance, eco, next, dug);
      state = next;
    }

    final surveyed = _resolveSurveys();
    if (state.jobs.any((j) => j.status == JobStatus.finished)) _settleAuto();
    final refreshed = _refreshCandidatesIfDue();
    if (anyFinished ||
        refreshed ||
        surveyed ||
        _sinceSaveSec >= clock.d('autosaveSec')) {
      unawaited(_save());
    }
  }

  // ── Adaylar ve holding yardımcıları ────────────────────────────

  GameState _withNewCandidates(GameState s, int nowMs) =>
      refreshCandidatesState(
        balance: _balance,
        state: s,
        count: _economy.candidateCount(s),
        random: _random,
        nowMs: nowMs,
      );

  /// candidatesRefreshAtMs geldiyse adayları yeniler. Dönüş: yenilendi mi.
  bool _refreshCandidatesIfDue() {
    final now = _clock.nowMs();
    if (now < state.candidatesRefreshAtMs) return false;
    state = _withNewCandidates(state, now);
    return true;
  }

  /// Eski kayıt (holding yokken oynanmış): bu dönemin hacmi şirket toplamıdır.
  GameState _migrateHolding(GameState s) {
    final h = s.holding;
    if (h.resets > 0 || h.runDugM3 > 0 || s.company.totalDugM3 <= 0) return s;
    return s.copyWith(holding: h.copyWith(runDugM3: s.company.totalDugM3));
  }

  /// Eski müteahhitlik kayıtları: building → structure (süre işler), ready → sales.
  GameState _migrateConstructions(GameState s) {
    if (!s.constructions.any(
      (c) =>
          c.phase == ConstructionPhase.building ||
          c.phase == ConstructionPhase.ready,
    )) {
      return s;
    }
    return s.copyWith(
      constructions: [for (final c in s.constructions) migrateLegacyPhase(c)],
    );
  }

  void _resetAccumulators() {
    _pendingPlaySec = 0;
    _pendingDaySec = 0;
    _pendingRivalSec = 0;
    _sinceSaveSec = 0;
    _pendingPassiveSec = 0;
    _passiveRemainder = 0;
    _paidBreakdowns.clear();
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

  /// Çevrimdışı süre; tavan holding offlineCap yatırımıyla genişler.
  double _offlineSince(GameState s, int nowMs) => offlineElapsedSec(
    lastActiveAtMs: s.lastActiveAtMs,
    nowMs: nowMs,
    capSec:
        _balance.clock.d('offlineCapSec') *
        (1 + _economy.perkEffect(HoldingPerk.offlineCap, s)),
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
    // Biriken oynama süresini ve takvimi de yaz.
    state = advanceCalendar(
      _balance,
      state.copyWith(
        lastActiveAtMs: _clock.nowMs(),
        playTimeSec: state.playTimeSec + _pendingPlaySec,
      ),
      _pendingDaySec,
    );
    _pendingPlaySec = 0;
    _pendingDaySec = 0;
    return _persist(state);
  }

  void _onBackground() => unawaited(flush());

  /// Takvim çevrimdışı süre kadar her durumda ilerler; Şantiye Şefi varsa işler ve
  /// projeler de ilerler. Süre 0 ise [s] aynen döner.
  GameState _applyOffline(GameState s, double seconds) {
    if (seconds <= 0) return s;
    return applyOfflineProgress(
      balance: _balance,
      economy: _economy,
      state: advanceCalendar(_balance, s, seconds),
      seconds: seconds,
    ).state;
  }

  /// Uygulama öne geldi: arada geçen süre (tavanlı) Şantiye Şefi varsa işlenir.
  /// Yaşam döngüsü dinleyicisi çağırır; testler doğrudan çağırabilir.
  void onResume() {
    final now = _clock.nowMs();
    lastOfflineSec = _offlineSince(state, now);
    final before = state;
    state = _applyOffline(before, lastOfflineSec).copyWith(lastActiveAtMs: now);
    final refreshed = _refreshCandidatesIfDue();
    if (refreshed || !identical(before.pendingOffline, state.pendingOffline)) {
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
      neighborhood: tender.neighborhood,
      soil: tender.soil,
      clientId: tender.clientId,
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
      company: s.company.copyWith(
        stats: tender.invited
            ? stats.copyWith(directJobsTaken: stats.directJobsTaken + 1)
            : stats.copyWith(tendersWon: stats.tendersWon + 1),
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
    final cash = math.max<int>(0, s.company.cash + amount);
    var next = s.copyWith(
      company: s.company.copyWith(
        cash: cash,
        stats: goldenBucket
            ? stats.copyWith(goldenBuckets: stats.goldenBuckets + 1)
            : null,
      ),
    );
    next = bookCash(_balance, next, cash - s.company.cash);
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
    var closed = closeJob(
      _balance,
      s,
      jobId,
      p,
      cashDelta: credited,
      interstitial: true,
    );
    // Gelir = kasaya giren + iş giderleri + leasing; gider = iş giderleri + leasing.
    final costs = p.expenses + p.leaseDeduction;
    closed = bookDay(
      _balance,
      closed,
      income: closed.company.cash - s.company.cash + costs,
      expenses: costs,
    );
    closed = recordJobHistory(_balance, closed, job, credited);
    state = rewardFinishedJob(_balance, _economy, closed, job);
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
    final before = state.company.cash;
    final next = state.copyWith(
      company: state.company.copyWith(cash: math.max<int>(0, before + amount)),
    );
    state = bookCash(_balance, next, next.company.cash - before);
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
    _resetAccumulators();
    lastOfflineSec = 0;
    final now = _clock.nowMs();
    state = _withNewCandidates(newGameState(_balance, _economy, now), now);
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
    next = bookDay(_balance, next, expenses: cost);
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
    // Garaj sınırı (kiralık araçlar dahil).
    if (state.vehicles.length >= eco.vehicleCapacity(state)) return false;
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
    // Ofisin eleman sınırı.
    if (state.staff.length >= _economy.staffCapacity(state)) return false;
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
    state = bookDay(_balance, s, income: mission.reward).copyWith(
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
    final next = s.copyWith(
      pendingOffline: () => null,
      company: s.company.copyWith(
        cash: s.company.cash + credited,
        stats: stats.copyWith(totalEarned: stats.totalEarned + credited),
      ),
    );
    state = updateClass(_economy, bookDay(_balance, next, income: credited));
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
    state = bookDay(_balance, s, expenses: price).copyWith(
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
    // Eski arsa projesi: ready (eski kayıt) ya da sales (Aşama 7 adı) satılabilir.
    if (project == null ||
        project.buildingType != null ||
        (project.phase != ConstructionPhase.ready &&
            project.phase != ConstructionPhase.sales)) {
      return false;
    }
    final sale = _balance.construction
        .subList('plots')[project.plotIndex]
        .i('salePrice');
    final stats = s.company.stats;
    final next = bookDay(_balance, s, income: sale).copyWith(
      constructions: [
        for (final c in s.constructions)
          if (c.id != projectId) c,
      ],
      company: s.company.copyWith(
        cash: s.company.cash + sale,
        stats: stats.copyWith(
          totalEarned: stats.totalEarned + sale,
          constructionsSold: stats.constructionsSold + 1,
        ),
      ),
    );
    state = updateClass(_economy, next);
    unawaited(_save());
    return true;
  }

  // ── Aşama 5 eki (v1.1) ──────────────────────────────────────────

  @override
  void setIdentity(CompanyIdentity identity) {
    state = state.copyWith(identity: identity);
    unawaited(_save());
  }

  @override
  void refreshCandidates() {
    state = _withNewCandidates(state, _clock.nowMs());
    unawaited(_save());
  }

  @override
  bool prestige() {
    final s = state;
    final eco = _economy;
    if (!eco.canPrestige(s)) return false;
    final rep = eco.reputationFor(s);
    final h = s.holding;
    final resets = h.resets + 1;
    final holding = h.copyWith(
      resets: resets,
      reputation: h.reputation + rep,
      reputationEarned: h.reputationEarned + rep,
      runDugM3: 0,
    );
    final now = _clock.nowMs();
    final fresh = newGameState(
      _balance,
      eco,
      now,
      // Aşama 6: startCash yatırımının etkisi yok (sıfırlama kaldırıldı, Bölüm 14).
      rivalScale: math
          .pow(_balance.prestige.d('rivalScalePerReset'), resets)
          .toDouble(),
      firstId: s.nextId,
    );
    // Günlük görevlerin ilerlemesi korunur: sayaçlar sıfırlandığı için taban kaydırılır.
    final daily = s.daily.copyWith(
      missions: [
        for (final m in s.daily.missions)
          Mission(
            id: m.id,
            type: m.type,
            target: m.target,
            baseline:
                m.baseline -
                missionCounter(m.type, s) +
                missionCounter(m.type, fresh),
            reward: m.reward,
            claimed: m.claimed,
          ),
      ],
    );
    final kept = fresh.copyWith(
      company: fresh.company.copyWith(removeAds: s.company.removeAds),
      tutorialStep: s.tutorialStep,
      tutorialDone: s.tutorialDone,
      settings: s.settings,
      playTimeSec: s.playTimeSec + _pendingPlaySec,
      jobsSinceInterstitial: s.jobsSinceInterstitial,
      daily: daily,
      identity: s.identity,
      holding: holding,
      achievements: s.achievements,
    );
    _resetAccumulators();
    state = _withNewCandidates(kept, now);
    unawaited(_save());
    return true;
  }

  @override
  bool buyPerk(HoldingPerk perk) {
    final s = state;
    final level = s.holding.perk(perk);
    final cost = _economy.perkCost(perk, level);
    if (cost == null || cost < 0 || s.holding.reputation < cost) return false;
    state = s.copyWith(
      holding: s.holding.copyWith(
        reputation: s.holding.reputation - cost,
        perks: {...s.holding.perks, perk: level + 1},
      ),
    );
    unawaited(_save());
    return true;
  }

  @override
  bool unlockAchievement(String id) {
    final s = state;
    if (s.achievements.contains(id)) return false;
    final def = _balance.achievements
        .subList('list')
        .where((a) => a.s('id') == id)
        .firstOrNull;
    if (def == null) return false;
    final reward = def.has('reward') ? def.i('reward') : 0;
    state = bookDay(_balance, s, income: reward).copyWith(
      achievements: List.unmodifiable([...s.achievements, id]),
      company: s.company.copyWith(
        cash: math.max<int>(0, s.company.cash + reward),
      ),
    );
    unawaited(_save());
    return true;
  }

  // ── Aşama 6 eki (semtler, işverenler) ──────────────────────────

  @override
  bool chooseHomeDistricts(List<String> districtIds) {
    final s = state;
    if (s.company.unlockedRegionIds.isNotEmpty) return false;
    final ids = districtIds.toSet().toList();
    if (ids.isEmpty ||
        ids.length != districtIds.length ||
        ids.length > _balance.branches.i('homeDistricts') ||
        !ids.every(_validDistrict)) {
      return false;
    }
    state = s.copyWith(
      company: s.company.copyWith(unlockedRegionIds: List.unmodifiable(ids)),
    );
    unawaited(_save());
    return true;
  }

  @override
  bool openBranch(String districtId) {
    final s = state;
    final c = s.company;
    if (c.unlockedRegionIds.isEmpty ||
        c.unlockedRegionIds.contains(districtId) ||
        !_validDistrict(districtId)) {
      return false;
    }
    final eco = _economy;
    final cash = eco.branchCashCost(s);
    final rep = eco.branchReputationCost(s);
    if (c.cash < cash || s.holding.reputation < rep) return false;
    state = bookDay(_balance, s, expenses: cash).copyWith(
      company: c.copyWith(
        cash: c.cash - cash,
        unlockedRegionIds: List.unmodifiable([
          ...c.unlockedRegionIds,
          districtId,
        ]),
      ),
      holding: s.holding.copyWith(reputation: s.holding.reputation - rep),
    );
    unawaited(_save());
    return true;
  }

  @override
  void addClient(Client client) {
    final s = state;
    if (s.clientById(client.id) != null) return;
    state = s.copyWith(clients: List.unmodifiable([...s.clients, client]));
    unawaited(_save());
  }

  // ── Aşama 7 eki (Bölüm 16) ──────────────────────────────────────

  @override
  bool upgradeOffice() => _purchase(
    _economy.officeUpgradeCost(state),
    (s) => s.copyWith(officeLevel: s.officeLevel + 1),
  );

  @override
  bool upgradeGarage() => _purchase(
    _economy.garageUpgradeCost(state),
    (s) => s.copyWith(garageLevel: s.garageLevel + 1),
  );

  /// İlçenin zemin ağırlıklarına göre rastgele zemin; ilçe verisi yoksa killi.
  SoilType _randomSoil(District? district) {
    if (district == null) return SoilType.clay;
    final weights = district.soilWeights;
    final total = weights.values.fold<double>(0, (a, w) => a + w);
    if (total <= 0) return SoilType.clay;
    var r = _random.nextDouble() * total;
    for (final soil in SoilType.values) {
      r -= weights[soil] ?? 0;
      if (r < 0) return soil;
    }
    return SoilType.values.last;
  }

  @override
  String? startProject(String buildingTypeId, String districtId) {
    final s = state;
    final eco = _economy;
    final b = _balance;
    final type = projectTypeOf(b, buildingTypeId);
    if (type == null ||
        !eco.projectTypeUnlocked(buildingTypeId, s) ||
        !s.company.unlockedRegionIds.contains(districtId)) {
      return null;
    }
    final land = eco.projectLandCost(buildingTypeId, districtId);
    if (s.company.cash < land) return null;

    // Filo şartı: ilk kademe kadar (canTake ile aynı mantık; şantiye kapasitesi dahil).
    // Boşta daha çok araç varsa hacme uygun kademenin istediği kadarı atanır.
    final volume = type.d('volumeM3');
    final base = b.tiers.first;
    final wanted = b.tier(tierForVolume(b, volume));
    int idleCrewed(String role) => s.vehicles
        .where((v) => v.isIdle && v.hasCrew && b.vehicles[v.type]!.role == role)
        .length;
    final probe = Tender(
      id: 'project_$buildingTypeId',
      tier: wanted.tier,
      regionId: districtId,
      volumeM3: volume,
      // Süre kademenin m³ başına süresiyle ölçeklenir (yalnızca gösterim; bedel 0).
      durationSec: math.max(
        1,
        (wanted.durationSec * volume / wanted.volumeM3).round(),
      ),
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

    final district = _city?.byId(districtId);
    final hoods = district?.neighborhoods ?? const <String>[];
    final neighborhood = hoods.isEmpty
        ? null
        : hoods[_random.nextInt(hoods.length)];
    final n = s.nextId;
    final jobId = 'job_$n';
    final projectId = 'con_${n + 1}';
    final ids = {for (final v in picked) v.id};
    final job = Job(
      id: jobId,
      tier: probe.tier,
      regionId: districtId,
      volumeM3: volume,
      contractPrice: 0,
      durationSec: probe.durationSec,
      vehicleIds: ids.toList(),
      constructionId: projectId,
      neighborhood: neighborhood,
      soil: _randomSoil(district),
    );
    final project = ConstructionProject(
      id: projectId,
      // Konut projelerinde arsa construction.plots'tan gelmez (anlamsız, 0).
      plotIndex: 0,
      jobId: jobId,
      phase: ConstructionPhase.excavation,
      buildingType: buildingTypeId,
      districtId: districtId,
      neighborhood: neighborhood,
      unitsTotal: type.i('units'),
      spent: land,
    );
    state = bookDay(b, s, expenses: land).copyWith(
      nextId: n + 2,
      jobs: [...s.jobs, job],
      constructions: [...s.constructions, project],
      vehicles: [
        for (final v in s.vehicles)
          ids.contains(v.id) ? v.copyWith(jobId: () => jobId) : v,
      ],
      company: s.company.copyWith(cash: s.company.cash - land),
    );
    unawaited(_save());
    return projectId;
  }

  @override
  bool startProjectPhase(String projectId) {
    final s = state;
    final project = s.constructions.where((c) => c.id == projectId).firstOrNull;
    if (project == null ||
        project.buildingType == null ||
        project.phaseStarted ||
        !paidProjectPhases.contains(project.phase)) {
      return false;
    }
    final cost = _economy.projectPhaseCost(project, project.phase);
    if (cost < 0 || s.company.cash < cost) return false;
    state = bookDay(_balance, s, expenses: cost).copyWith(
      company: s.company.copyWith(cash: s.company.cash - cost),
      constructions: [
        for (final c in s.constructions)
          c.id == projectId
              ? c.copyWith(
                  phaseStarted: true,
                  buildElapsedSec: 0,
                  spent: c.spent + cost,
                )
              : c,
      ],
    );
    unawaited(_save());
    return true;
  }

  // ── Aşama 8 eki — TODO(Ajan1) ───────────────────────────────────

  @override
  bool startSurvey(String districtId, String neighborhood) {
    final s = state;
    final cfg = _balance.survey;
    if (neighborhood.isEmpty || !_validDistrict(districtId)) return false;
    final key = '$districtId/$neighborhood';
    if (s.surveys.any((v) => v.key == key && (!v.done || !v.offerUsed))) {
      return false;
    }
    if (s.surveys.where((v) => !v.done).length >= cfg.i('maxActive')) {
      return false;
    }
    final cost = _economy.surveyCost(s, districtId);
    if (cost < 0 || s.company.cash < cost) return false;
    final now = s.playTimeSec + _pendingPlaySec;
    _pendingPlaySec = 0;
    final survey = Survey(
      districtId: districtId,
      neighborhood: neighborhood,
      startedAtSec: now,
      doneAtSec: now + cfg.d('durationSec'),
    );
    state = bookDay(_balance, s, expenses: cost).copyWith(
      playTimeSec: now,
      company: s.company.copyWith(cash: s.company.cash - cost),
      surveys: _pruneSurveys([
        for (final v in s.surveys)
          if (v.key != key) v,
        survey,
      ]),
    );
    unawaited(_save());
    return true;
  }

  @override
  void markSurveyOfferUsed(String districtId, String neighborhood) {
    final key = '$districtId/$neighborhood';
    final s = state;
    if (!s.surveys.any((v) => v.key == key && v.done && !v.offerUsed)) return;
    state = s.copyWith(
      surveys: _pruneSurveys([
        for (final v in s.surveys)
          v.key == key && v.done ? v.copyWith(offerUsed: true) : v,
      ]),
    );
    unawaited(_save());
  }

  /// Süresi dolan keşiflere zemini (ilçe ağırlığıyla) yazar. Dönüş: değişti mi.
  bool _resolveSurveys() {
    final s = state;
    final now = s.playTimeSec + _pendingPlaySec;
    if (!s.surveys.any((v) => !v.done && v.doneAtSec <= now)) return false;
    state = s.copyWith(
      surveys: [
        for (final v in s.surveys)
          !v.done && v.doneAtSec <= now
              ? v.copyWith(soil: _randomSoil(_city?.byId(v.districtId)).name)
              : v,
      ],
    );
    return true;
  }

  /// Süren ve teklifi kullanılmamış keşifler kalır; teklifi kullanılmışlardan mahalle
  /// başına en yenisi, toplamda son balance.survey.historyKeep kaydı tutulur.
  List<Survey> _pruneSurveys(List<Survey> list) {
    final keep = _balance.survey.i('historyKeep');
    bool used(Survey v) => v.done && v.offerUsed;
    final latestUsed = <String, int>{};
    for (var i = 0; i < list.length; i++) {
      if (used(list[i])) latestUsed[list[i].key] = i;
    }
    // Mahalle başına en yeni kullanılmış kayıt; sırayla son [keep] tanesi.
    final usedIdx = latestUsed.values.toList()..sort();
    final kept = usedIdx.skip(math.max(0, usedIdx.length - keep)).toSet();
    return List.unmodifiable([
      for (var i = 0; i < list.length; i++)
        if (!used(list[i]) || kept.contains(i)) list[i],
    ]);
  }
}
