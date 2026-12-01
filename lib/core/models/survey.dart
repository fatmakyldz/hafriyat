// Ajan 0 — dondurulmuş sözleşme (Aşama 8). Hafriyat keşfi.

/// Bir mahallede yapılan keşif. Ekip gider (doneAtSec'e kadar), zemini ortaya çıkarır;
/// biten keşif bir kereye mahsus primli doğrudan teklif doğurur (Ajan 2).
class Survey {
  const Survey({
    required this.districtId,
    required this.neighborhood,
    required this.startedAtSec,
    required this.doneAtSec,
    this.soil,
    this.offerUsed = false,
  });

  final String districtId;
  final String neighborhood;

  /// GameState.playTimeSec ölçeğinde başlangıç ve bitiş.
  final double startedAtSec;
  final double doneAtSec;

  /// Keşif bitince ortaya çıkan zemin (SoilType.name). null = sürüyor.
  final String? soil;

  /// Keşif teklifi üretildi mi.
  final bool offerUsed;

  bool get done => soil != null;
  String get key => '$districtId/$neighborhood';

  Survey copyWith({String? soil, bool? offerUsed}) => Survey(
    districtId: districtId,
    neighborhood: neighborhood,
    startedAtSec: startedAtSec,
    doneAtSec: doneAtSec,
    soil: soil ?? this.soil,
    offerUsed: offerUsed ?? this.offerUsed,
  );

  Map<String, dynamic> toJson() => {
    'districtId': districtId,
    'neighborhood': neighborhood,
    'startedAtSec': startedAtSec,
    'doneAtSec': doneAtSec,
    'soil': soil,
    'offerUsed': offerUsed,
  };

  factory Survey.fromJson(Map<String, dynamic> j) => Survey(
    districtId: j['districtId'] as String,
    neighborhood: j['neighborhood'] as String,
    startedAtSec: (j['startedAtSec'] as num).toDouble(),
    doneAtSec: (j['doneAtSec'] as num).toDouble(),
    soil: j['soil'] as String?,
    offerUsed: (j['offerUsed'] as bool?) ?? false,
  );
}
