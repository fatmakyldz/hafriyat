// Ajan 0 — dondurulmuş sözleşme (Aşama 7). Merkez (dashboard) için kayıtlar.

/// Bir oyun gününün özeti. Motor her gün kapanışında yazar; son dashboard.keepDays tutulur.
class DayRecord {
  const DayRecord({
    required this.day,
    this.income = 0,
    this.expenses = 0,
    this.jobsCompleted = 0,
    this.dugM3 = 0,
    this.reputation = 0,
  });

  /// Oyun günü (0'dan başlar).
  final int day;

  /// Kasaya giren (hakediş brütü + bonuslar + proje satışları + pasif gelir), ₺.
  final int income;

  /// Kasadan çıkan iş giderleri ve harcamalar (araç, eleman, yükseltme, proje aşaması…), ₺.
  final int expenses;
  final int jobsCompleted;
  final double dugM3;
  final int reputation;

  DayRecord add({
    int income = 0,
    int expenses = 0,
    int jobs = 0,
    double dug = 0,
    int reputation = 0,
  }) => DayRecord(
    day: day,
    income: this.income + income,
    expenses: this.expenses + expenses,
    jobsCompleted: jobsCompleted + jobs,
    dugM3: dugM3 + dug,
    reputation: this.reputation + reputation,
  );

  Map<String, dynamic> toJson() => {
    'day': day,
    'income': income,
    'expenses': expenses,
    'jobsCompleted': jobsCompleted,
    'dugM3': dugM3,
    'reputation': reputation,
  };

  factory DayRecord.fromJson(Map<String, dynamic> j) => DayRecord(
    day: j['day'] as int,
    income: (j['income'] as int?) ?? 0,
    expenses: (j['expenses'] as int?) ?? 0,
    jobsCompleted: (j['jobsCompleted'] as int?) ?? 0,
    dugM3: (j['dugM3'] as num?)?.toDouble() ?? 0,
    reputation: (j['reputation'] as int?) ?? 0,
  );
}

/// Biten bir işin kaydı (son işler tablosu). Son dashboard.keepJobs tutulur.
class JobRecord {
  const JobRecord({
    required this.jobId,
    required this.tier,
    required this.regionId,
    required this.contractPrice,
    required this.net,
    required this.dugM3,
    required this.durationSec,
    required this.finishedDay,
    this.neighborhood,
    this.clientId,
    this.invited = false,
    this.onTime = true,
  });

  final String jobId;
  final int tier;

  /// İlçe kimliği.
  final String regionId;
  final String? neighborhood;
  final String? clientId;
  final int contractPrice;

  /// Hakedişte kasaya giren net (çarpan dahil).
  final int net;
  final double dugM3;
  final double durationSec;
  final int finishedDay;
  final bool invited;
  final bool onTime;

  Map<String, dynamic> toJson() => {
    'jobId': jobId,
    'tier': tier,
    'regionId': regionId,
    'neighborhood': neighborhood,
    'clientId': clientId,
    'contractPrice': contractPrice,
    'net': net,
    'dugM3': dugM3,
    'durationSec': durationSec,
    'finishedDay': finishedDay,
    'invited': invited,
    'onTime': onTime,
  };

  factory JobRecord.fromJson(Map<String, dynamic> j) => JobRecord(
    jobId: j['jobId'] as String,
    tier: j['tier'] as int,
    regionId: j['regionId'] as String,
    neighborhood: j['neighborhood'] as String?,
    clientId: j['clientId'] as String?,
    contractPrice: j['contractPrice'] as int,
    net: j['net'] as int,
    dugM3: (j['dugM3'] as num).toDouble(),
    durationSec: (j['durationSec'] as num).toDouble(),
    finishedDay: j['finishedDay'] as int,
    invited: (j['invited'] as bool?) ?? false,
    onTime: (j['onTime'] as bool?) ?? true,
  );
}
