// Ajan 0 — dondurulmuş sözleşme.
import 'enums.dart';

/// Kazanılmış ve yürütülen iş (şantiye).
class Job {
  const Job({
    required this.id,
    required this.tier,
    required this.regionId,
    required this.volumeM3,
    required this.contractPrice,
    required this.durationSec,
    required this.vehicleIds,
    this.dugM3 = 0,
    this.elapsedSec = 0,
    this.status = JobStatus.active,
    this.invited = false,
    this.paymentMult = 1,
    this.rushDeadlineSec,
    this.slowUntilSec,
    this.slowMult = 1,
    this.chanceCardShown = false,
    this.bonusCash = 0,
    this.constructionId,
    this.neighborhood,
    this.soil = SoilType.clay,
    this.clientId,
  });

  final String id;
  final int tier;
  final String regionId;

  /// Toplam hacim. Şans kartı (ek iş) artırabilir.
  final double volumeM3;
  final double dugM3;

  /// Sözleşme bedeli (₺): kazanılan teklif ya da davetli iş bedeli.
  /// Ek iş kartı aynı birim fiyatla artırır.
  final int contractPrice;
  final int durationSec;

  /// İşin başlangıcından beri geçen oyun süresi (sn).
  final double elapsedSec;
  final List<String> vehicleIds;
  final JobStatus status;
  final bool invited;

  /// Hakediş çarpanı (acele primi kartı 2.0 yapar).
  final double paymentMult;

  /// Acele primi: bu elapsedSec'ten önce biterse [paymentMult] geçerli.
  final double? rushDeadlineSec;

  /// Yağmur: elapsedSec bu değere gelene kadar hız [slowMult] ile çarpılır.
  final double? slowUntilSec;
  final double slowMult;
  final bool chanceCardShown;

  /// İş sırasında toplanan ek nakit (altın kova, hurda, dolgu satışı…).
  /// Kasaya anında girer; burada yalnızca hakediş ekranında göstermek için tutulur.
  final int bonusCash;

  /// Müteahhitlik temel kazısı ise projenin kimliği (Aşama 4). Böyle bir iş
  /// hakediş ödemez: bitince motor giderini düşer ve projeyi building'e geçirir.
  final String? constructionId;

  // ── Aşama 6 eki ── regionId = İstanbul ilçe kimliği.
  final String? neighborhood;
  final SoilType soil;

  /// İşveren; iş bitince o işverenin müdavimliği artar (motor).
  final String? clientId;

  double get progress => volumeM3 <= 0 ? 1 : (dugM3 / volumeM3).clamp(0, 1);
  bool get isDone => dugM3 >= volumeM3;
  double get remainingM3 => (volumeM3 - dugM3).clamp(0, volumeM3);

  Job copyWith({
    double? volumeM3,
    double? dugM3,
    int? contractPrice,
    double? elapsedSec,
    List<String>? vehicleIds,
    JobStatus? status,
    double? paymentMult,
    double? Function()? rushDeadlineSec,
    double? Function()? slowUntilSec,
    double? slowMult,
    bool? chanceCardShown,
    int? bonusCash,
  }) => Job(
    id: id,
    tier: tier,
    regionId: regionId,
    volumeM3: volumeM3 ?? this.volumeM3,
    dugM3: dugM3 ?? this.dugM3,
    contractPrice: contractPrice ?? this.contractPrice,
    durationSec: durationSec,
    elapsedSec: elapsedSec ?? this.elapsedSec,
    vehicleIds: vehicleIds ?? this.vehicleIds,
    status: status ?? this.status,
    invited: invited,
    paymentMult: paymentMult ?? this.paymentMult,
    rushDeadlineSec: rushDeadlineSec != null
        ? rushDeadlineSec()
        : this.rushDeadlineSec,
    slowUntilSec: slowUntilSec != null ? slowUntilSec() : this.slowUntilSec,
    slowMult: slowMult ?? this.slowMult,
    chanceCardShown: chanceCardShown ?? this.chanceCardShown,
    bonusCash: bonusCash ?? this.bonusCash,
    constructionId: constructionId,
    neighborhood: neighborhood,
    soil: soil,
    clientId: clientId,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'tier': tier,
    'regionId': regionId,
    'volumeM3': volumeM3,
    'dugM3': dugM3,
    'contractPrice': contractPrice,
    'durationSec': durationSec,
    'elapsedSec': elapsedSec,
    'vehicleIds': vehicleIds,
    'status': status.name,
    'invited': invited,
    'paymentMult': paymentMult,
    'rushDeadlineSec': rushDeadlineSec,
    'slowUntilSec': slowUntilSec,
    'slowMult': slowMult,
    'chanceCardShown': chanceCardShown,
    'bonusCash': bonusCash,
    'constructionId': constructionId,
    'neighborhood': neighborhood,
    'soil': soil.name,
    'clientId': clientId,
  };

  factory Job.fromJson(Map<String, dynamic> j) => Job(
    id: j['id'] as String,
    tier: j['tier'] as int,
    regionId: j['regionId'] as String,
    volumeM3: (j['volumeM3'] as num).toDouble(),
    dugM3: (j['dugM3'] as num).toDouble(),
    contractPrice: j['contractPrice'] as int,
    durationSec: j['durationSec'] as int,
    elapsedSec: (j['elapsedSec'] as num).toDouble(),
    vehicleIds: (j['vehicleIds'] as List).cast<String>(),
    status: JobStatus.values.byName(j['status'] as String),
    invited: j['invited'] as bool,
    paymentMult: (j['paymentMult'] as num).toDouble(),
    rushDeadlineSec: (j['rushDeadlineSec'] as num?)?.toDouble(),
    slowUntilSec: (j['slowUntilSec'] as num?)?.toDouble(),
    slowMult: (j['slowMult'] as num).toDouble(),
    chanceCardShown: j['chanceCardShown'] as bool,
    bonusCash: j['bonusCash'] as int,
    constructionId: j['constructionId'] as String?,
    neighborhood: j['neighborhood'] as String?,
    soil: SoilType.values.byName((j['soil'] as String?) ?? SoilType.clay.name),
    clientId: j['clientId'] as String?,
  );
}
