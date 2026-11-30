// Ajan 0 — dondurulmuş sözleşme.

/// İhale panosundaki bir iş. [invited] true ise davetli iştir:
/// eksiltmesiz, sabit [invitedPrice] bedelle alınır.
class Tender {
  const Tender({
    required this.id,
    required this.tier,
    required this.regionId,
    required this.volumeM3,
    required this.durationSec,
    required this.estimatedValue,
    required this.minHaul,
    required this.minDig,
    this.invited = false,
    this.invitedPrice,
  });

  final String id;

  /// 1..6 (6 = mega). İş türü adı kademeden gelir (ARB: coreJobTier1..6).
  final int tier;
  final String regionId;
  final double volumeM3;
  final int durationSec;

  /// Tahmini bedel (₺). Eksiltme bu bedelle başlar.
  final int estimatedValue;

  /// Gereken asgari filo: taşıyıcı (kamyon/tır) ve kazıcı (ekskavatör) sayısı.
  final int minHaul;
  final int minDig;

  final bool invited;
  final int? invitedPrice;

  Map<String, dynamic> toJson() => {
    'id': id,
    'tier': tier,
    'regionId': regionId,
    'volumeM3': volumeM3,
    'durationSec': durationSec,
    'estimatedValue': estimatedValue,
    'minHaul': minHaul,
    'minDig': minDig,
    'invited': invited,
    'invitedPrice': invitedPrice,
  };

  factory Tender.fromJson(Map<String, dynamic> j) => Tender(
    id: j['id'] as String,
    tier: j['tier'] as int,
    regionId: j['regionId'] as String,
    volumeM3: (j['volumeM3'] as num).toDouble(),
    durationSec: j['durationSec'] as int,
    estimatedValue: j['estimatedValue'] as int,
    minHaul: j['minHaul'] as int,
    minDig: j['minDig'] as int,
    invited: j['invited'] as bool,
    invitedPrice: j['invitedPrice'] as int?,
  );
}
