// Ajan 0 — dondurulmuş sözleşme.
import 'client.dart';
import 'company.dart';
import 'construction.dart';
import 'daily.dart';
import 'holding.dart';
import 'enums.dart';
import 'job.dart';
import 'manager_card.dart';
import 'records.dart';
import 'staff.dart';
import 'survey.dart';
import 'tender.dart';
import 'vehicle.dart';

/// Kullanıcı ayarları (Şirket sekmesi).
class GameSettings {
  const GameSettings({
    this.localeCode,
    this.soundOn = true,
    this.hapticsOn = true,
  });

  /// 'tr' | 'en' | null (cihaz dili).
  final String? localeCode;
  final bool soundOn;
  final bool hapticsOn;

  GameSettings copyWith({
    String? Function()? localeCode,
    bool? soundOn,
    bool? hapticsOn,
  }) => GameSettings(
    localeCode: localeCode != null ? localeCode() : this.localeCode,
    soundOn: soundOn ?? this.soundOn,
    hapticsOn: hapticsOn ?? this.hapticsOn,
  );

  Map<String, dynamic> toJson() => {
    'localeCode': localeCode,
    'soundOn': soundOn,
    'hapticsOn': hapticsOn,
  };

  factory GameSettings.fromJson(Map<String, dynamic> j) => GameSettings(
    localeCode: j['localeCode'] as String?,
    soundOn: j['soundOn'] as bool,
    hapticsOn: j['hapticsOn'] as bool,
  );
}

/// Oyunun tüm kalıcı durumu. Tek bir JSON olarak Hive'a yazılır.
/// Değiştirmenin tek yolu [GameActions] (core/contracts/game_actions.dart).
class GameState {
  const GameState({
    required this.company,
    required this.vehicles,
    required this.staff,
    required this.managers,
    required this.tenderBoard,
    required this.jobs,
    required this.rivals,
    this.schemaVersion = currentSchemaVersion,
    this.tutorialStep = 0,
    this.tutorialDone = false,
    this.settings = const GameSettings(),
    this.playTimeSec = 0,
    this.lastActiveAtMs = 0,
    this.nextId = 1,
    this.jobsSinceInterstitial = 0,
    this.candidates = const [],
    this.candidatesDay = -1,
    this.dumpSiteOwned = false,
    this.quarryLevel = 0,
    this.autoBidEnabled = false,
    this.autoBidMinMargin = 0,
    this.daily = const DailyState(),
    this.pendingOffline,
    this.constructions = const [],
    this.identity = const CompanyIdentity(),
    this.holding = const HoldingState(),
    this.achievements = const [],
    this.candidatesRefreshAtMs = 0,
    this.clients = const [],
    this.gameDay = 0,
    this.dayElapsedSec = 0,
    this.ledger = const [],
    this.jobHistory = const [],
    this.officeLevel = 1,
    this.garageLevel = 1,
    this.surveys = const [],
  });

  static const currentSchemaVersion = 1;

  final int schemaVersion;
  final Company company;
  final List<Vehicle> vehicles;
  final List<Staff> staff;
  final List<ManagerCard> managers;

  /// Ekrandaki ihaleler: boardSize normal + invitedCount davetli.
  final List<Tender> tenderBoard;

  /// Aktif, bitmiş (hakediş bekleyen) ve yakın zamanda ödenmiş işler.
  final List<Job> jobs;
  final List<Rival> rivals;

  /// İlk kullanım yönlendirmesi (Ajan 5). 0..4, tutorialDone true ise gösterilmez.
  final int tutorialStep;
  final bool tutorialDone;
  final GameSettings settings;

  /// Toplam oynanan süre (sn). Geçiş reklamı ilk 10 dk kuralı buna bakar.
  final double playTimeSec;

  /// Son kayıt anı (epoch ms). Çevrimdışı süre hesabı için.
  final int lastActiveAtMs;

  /// Kimlik üretimi için artan sayaç.
  final int nextId;

  /// Geçiş reklamı sayacı (Ajan 6).
  final int jobsSinceInterstitial;

  // ── Aşama 2 eki ──────────────────────────────────────────────────

  /// İş Gücü ekranındaki günün adayları (Ajan 4 üretir, setCandidates ile yazar).
  final List<Staff> candidates;

  /// Adayların üretildiği gün (DailyState.dayIndex ile aynı ölçek).
  final int candidatesDay;

  /// Döküm sahası: döküm gideri sıfır + pasif gelir.
  final bool dumpSiteOwned;

  /// Taş ocağı seviyesi, 0 = yok.
  final int quarryLevel;

  /// İhale Uzmanı otomatik teklifi (Ajan 2, Aşama 3).
  final bool autoBidEnabled;

  /// Otomatik teklifte inilecek asgari kâr marjı (0..1).
  final double autoBidMinMargin;

  // ── Aşama 3 eki ──────────────────────────────────────────────────

  final DailyState daily;

  /// Gösterilmeyi bekleyen "Sen yokken" özeti.
  final OfflineReport? pendingOffline;

  // ── Aşama 4 eki (kesilebilir) ────────────────────────────────────

  final List<ConstructionProject> constructions;

  // ── Aşama 5 eki (v1.1) ───────────────────────────────────────────

  final CompanyIdentity identity;

  /// Devirden etkilenmeyen holding durumu (İtibar, yatırımlar).
  final HoldingState holding;

  /// Açılmış başarımların kimlikleri (balance.json → achievements[].id).
  final List<String> achievements;

  /// Adayların bir sonraki yenilenme anı (epoch ms). Motor bu ana gelince yeniler.
  final int candidatesRefreshAtMs;

  // ── Aşama 6 eki ──────────────────────────────────────────────────
  // company.unlockedRegionIds artık oyuncunun çalıştığı İSTANBUL İLÇELERİDİR
  // (ilk seçilen 3 ilçe + açılan şubeler). Boşsa ilçe seçim ekranı gösterilir.

  /// Tanınan işverenler (doğrudan teklif getirenler, müdavimlik).
  final List<Client> clients;

  // ── Aşama 7 eki (Bölüm 16) ───────────────────────────────────────

  /// Oyun takvimi: gün (0'dan) ve gün içinde geçen süre (sn; clock.daySec'te gün kapanır).
  final int gameDay;
  final double dayElapsedSec;

  /// Son günlerin özeti (en yeni sonda) ve biten işlerin kaydı (en yeni sonda).
  final List<DayRecord> ledger;
  final List<JobRecord> jobHistory;

  /// Merkez ofis ve garaj seviyesi (1..6).
  final int officeLevel;
  final int garageLevel;

  /// Aşama 8: hafriyat keşifleri (sürenler ve bitenler).
  final List<Survey> surveys;

  List<Job> get activeJobs =>
      jobs.where((j) => j.status == JobStatus.active).toList();
  List<Job> get finishedJobs =>
      jobs.where((j) => j.status == JobStatus.finished).toList();
  Job? jobById(String id) => jobs.where((j) => j.id == id).firstOrNull;
  Vehicle? vehicleById(String id) =>
      vehicles.where((v) => v.id == id).firstOrNull;
  Staff? staffById(String id) => staff.where((s) => s.id == id).firstOrNull;
  Client? clientById(String id) => clients.where((c) => c.id == id).firstOrNull;
  ManagerCard manager(ManagerType t) => managers.firstWhere(
    (m) => m.type == t,
    orElse: () => ManagerCard(type: t),
  );

  GameState copyWith({
    Company? company,
    List<Vehicle>? vehicles,
    List<Staff>? staff,
    List<ManagerCard>? managers,
    List<Tender>? tenderBoard,
    List<Job>? jobs,
    List<Rival>? rivals,
    int? tutorialStep,
    bool? tutorialDone,
    GameSettings? settings,
    double? playTimeSec,
    int? lastActiveAtMs,
    int? nextId,
    int? jobsSinceInterstitial,
    List<Staff>? candidates,
    int? candidatesDay,
    bool? dumpSiteOwned,
    int? quarryLevel,
    bool? autoBidEnabled,
    double? autoBidMinMargin,
    DailyState? daily,
    OfflineReport? Function()? pendingOffline,
    List<ConstructionProject>? constructions,
    CompanyIdentity? identity,
    HoldingState? holding,
    List<String>? achievements,
    int? candidatesRefreshAtMs,
    List<Client>? clients,
    int? gameDay,
    double? dayElapsedSec,
    List<DayRecord>? ledger,
    List<JobRecord>? jobHistory,
    int? officeLevel,
    int? garageLevel,
    List<Survey>? surveys,
  }) => GameState(
    schemaVersion: schemaVersion,
    company: company ?? this.company,
    vehicles: vehicles ?? this.vehicles,
    staff: staff ?? this.staff,
    managers: managers ?? this.managers,
    tenderBoard: tenderBoard ?? this.tenderBoard,
    jobs: jobs ?? this.jobs,
    rivals: rivals ?? this.rivals,
    tutorialStep: tutorialStep ?? this.tutorialStep,
    tutorialDone: tutorialDone ?? this.tutorialDone,
    settings: settings ?? this.settings,
    playTimeSec: playTimeSec ?? this.playTimeSec,
    lastActiveAtMs: lastActiveAtMs ?? this.lastActiveAtMs,
    nextId: nextId ?? this.nextId,
    jobsSinceInterstitial: jobsSinceInterstitial ?? this.jobsSinceInterstitial,
    candidates: candidates ?? this.candidates,
    candidatesDay: candidatesDay ?? this.candidatesDay,
    dumpSiteOwned: dumpSiteOwned ?? this.dumpSiteOwned,
    quarryLevel: quarryLevel ?? this.quarryLevel,
    autoBidEnabled: autoBidEnabled ?? this.autoBidEnabled,
    autoBidMinMargin: autoBidMinMargin ?? this.autoBidMinMargin,
    daily: daily ?? this.daily,
    pendingOffline: pendingOffline != null
        ? pendingOffline()
        : this.pendingOffline,
    constructions: constructions ?? this.constructions,
    identity: identity ?? this.identity,
    holding: holding ?? this.holding,
    achievements: achievements ?? this.achievements,
    candidatesRefreshAtMs: candidatesRefreshAtMs ?? this.candidatesRefreshAtMs,
    clients: clients ?? this.clients,
    gameDay: gameDay ?? this.gameDay,
    dayElapsedSec: dayElapsedSec ?? this.dayElapsedSec,
    ledger: ledger ?? this.ledger,
    jobHistory: jobHistory ?? this.jobHistory,
    officeLevel: officeLevel ?? this.officeLevel,
    garageLevel: garageLevel ?? this.garageLevel,
    surveys: surveys ?? this.surveys,
  );

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'company': company.toJson(),
    'vehicles': [for (final v in vehicles) v.toJson()],
    'staff': [for (final s in staff) s.toJson()],
    'managers': [for (final m in managers) m.toJson()],
    'tenderBoard': [for (final t in tenderBoard) t.toJson()],
    'jobs': [for (final j in jobs) j.toJson()],
    'rivals': [for (final r in rivals) r.toJson()],
    'tutorialStep': tutorialStep,
    'tutorialDone': tutorialDone,
    'settings': settings.toJson(),
    'playTimeSec': playTimeSec,
    'lastActiveAtMs': lastActiveAtMs,
    'nextId': nextId,
    'jobsSinceInterstitial': jobsSinceInterstitial,
    'candidates': [for (final c in candidates) c.toJson()],
    'candidatesDay': candidatesDay,
    'dumpSiteOwned': dumpSiteOwned,
    'quarryLevel': quarryLevel,
    'autoBidEnabled': autoBidEnabled,
    'autoBidMinMargin': autoBidMinMargin,
    'daily': daily.toJson(),
    'pendingOffline': pendingOffline?.toJson(),
    'constructions': [for (final c in constructions) c.toJson()],
    'identity': identity.toJson(),
    'holding': holding.toJson(),
    'achievements': achievements,
    'candidatesRefreshAtMs': candidatesRefreshAtMs,
    'clients': [for (final c in clients) c.toJson()],
    'gameDay': gameDay,
    'dayElapsedSec': dayElapsedSec,
    'ledger': [for (final d in ledger) d.toJson()],
    'jobHistory': [for (final r in jobHistory) r.toJson()],
    'officeLevel': officeLevel,
    'garageLevel': garageLevel,
    'surveys': [for (final v in surveys) v.toJson()],
  };

  factory GameState.fromJson(Map<String, dynamic> j) {
    // Sonradan eklenen alanlar eksikse varsayılan değer alır (eski kayıt uyumu).
    List<Map<String, dynamic>> list(String k) => [
      for (final e in (j[k] as List?) ?? const [])
        (e as Map).cast<String, dynamic>(),
    ];
    Map<String, dynamic>? map(String k) =>
        (j[k] as Map?)?.cast<String, dynamic>();
    return GameState(
      schemaVersion: j['schemaVersion'] as int,
      company: Company.fromJson((j['company'] as Map).cast<String, dynamic>()),
      vehicles: list('vehicles').map(Vehicle.fromJson).toList(),
      staff: list('staff').map(Staff.fromJson).toList(),
      managers: list('managers').map(ManagerCard.fromJson).toList(),
      tenderBoard: list('tenderBoard').map(Tender.fromJson).toList(),
      jobs: list('jobs').map(Job.fromJson).toList(),
      rivals: list('rivals').map(Rival.fromJson).toList(),
      tutorialStep: j['tutorialStep'] as int,
      tutorialDone: j['tutorialDone'] as bool,
      settings: GameSettings.fromJson(
        (j['settings'] as Map).cast<String, dynamic>(),
      ),
      playTimeSec: (j['playTimeSec'] as num).toDouble(),
      lastActiveAtMs: j['lastActiveAtMs'] as int,
      nextId: j['nextId'] as int,
      jobsSinceInterstitial: j['jobsSinceInterstitial'] as int,
      candidates: list('candidates').map(Staff.fromJson).toList(),
      candidatesDay: (j['candidatesDay'] as int?) ?? -1,
      dumpSiteOwned: (j['dumpSiteOwned'] as bool?) ?? false,
      quarryLevel: (j['quarryLevel'] as int?) ?? 0,
      autoBidEnabled: (j['autoBidEnabled'] as bool?) ?? false,
      autoBidMinMargin: (j['autoBidMinMargin'] as num?)?.toDouble() ?? 0,
      daily: map('daily') == null
          ? const DailyState()
          : DailyState.fromJson(map('daily')!),
      pendingOffline: map('pendingOffline') == null
          ? null
          : OfflineReport.fromJson(map('pendingOffline')!),
      constructions: list('constructions')
          .map(ConstructionProject.fromJson)
          .toList(),
      identity: map('identity') == null
          ? const CompanyIdentity()
          : CompanyIdentity.fromJson(map('identity')!),
      holding: map('holding') == null
          ? const HoldingState()
          : HoldingState.fromJson(map('holding')!),
      achievements: ((j['achievements'] as List?) ?? const []).cast<String>(),
      candidatesRefreshAtMs: (j['candidatesRefreshAtMs'] as int?) ?? 0,
      clients: list('clients').map(Client.fromJson).toList(),
      gameDay: (j['gameDay'] as int?) ?? 0,
      dayElapsedSec: (j['dayElapsedSec'] as num?)?.toDouble() ?? 0,
      ledger: list('ledger').map(DayRecord.fromJson).toList(),
      jobHistory: list('jobHistory').map(JobRecord.fromJson).toList(),
      officeLevel: (j['officeLevel'] as int?) ?? 1,
      garageLevel: (j['garageLevel'] as int?) ?? 1,
      surveys: list('surveys').map(Survey.fromJson).toList(),
    );
  }
}
