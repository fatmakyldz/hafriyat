// Ajan 0 — dondurulmuş sözleşme.
import 'company.dart';
import 'enums.dart';
import 'job.dart';
import 'manager_card.dart';
import 'staff.dart';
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

  List<Job> get activeJobs =>
      jobs.where((j) => j.status == JobStatus.active).toList();
  List<Job> get finishedJobs =>
      jobs.where((j) => j.status == JobStatus.finished).toList();
  Job? jobById(String id) => jobs.where((j) => j.id == id).firstOrNull;
  Vehicle? vehicleById(String id) =>
      vehicles.where((v) => v.id == id).firstOrNull;
  Staff? staffById(String id) => staff.where((s) => s.id == id).firstOrNull;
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
  };

  factory GameState.fromJson(Map<String, dynamic> j) {
    List<Map<String, dynamic>> list(String k) => [
      for (final e in j[k] as List) (e as Map).cast<String, dynamic>(),
    ];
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
    );
  }
}
