// Ajan 0 — dondurulmuş sözleşme.
import 'enums.dart';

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
    this.neighborhood,
    this.ada = 0,
    this.parsel = 0,
    this.soil = SoilType.clay,
    this.announcedAtMs = 0,
    this.deadlineAtMs = 0,
    this.clientId,
    this.negotiated = false,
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

  // ── Aşama 6 eki ──────────────────────────────────────────────────
  // regionId artık İSTANBUL İLÇE kimliğidir (assets/config/istanbul.json → districts[].id).
  // invited == true: ihalesiz doğrudan iş teklifi (işverenden), invitedPrice istenen bedel.

  /// Mahalle adı (istanbul.json'dan). null: eski kayıt.
  final String? neighborhood;

  /// Tapu: ada / parsel (gösterim).
  final int ada;
  final int parsel;
  final SoilType soil;

  /// Duyuru anı ve son teklif / teklif geçerlilik anı (epoch ms). 0: süresiz (eski kayıt).
  final int announcedAtMs;
  final int deadlineAtMs;

  /// İşveren (GameState.clients). İhalelerde null olabilir.
  final String? clientId;

  /// Doğrudan teklifte pazarlık hakkı kullanıldı mı (tek tur).
  final bool negotiated;

  Tender copyWith({int? invitedPrice, bool? negotiated, int? deadlineAtMs}) =>
      Tender(
        id: id,
        tier: tier,
        regionId: regionId,
        volumeM3: volumeM3,
        durationSec: durationSec,
        estimatedValue: estimatedValue,
        minHaul: minHaul,
        minDig: minDig,
        invited: invited,
        invitedPrice: invitedPrice ?? this.invitedPrice,
        neighborhood: neighborhood,
        ada: ada,
        parsel: parsel,
        soil: soil,
        announcedAtMs: announcedAtMs,
        deadlineAtMs: deadlineAtMs ?? this.deadlineAtMs,
        clientId: clientId,
        negotiated: negotiated ?? this.negotiated,
      );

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
    'neighborhood': neighborhood,
    'ada': ada,
    'parsel': parsel,
    'soil': soil.name,
    'announcedAtMs': announcedAtMs,
    'deadlineAtMs': deadlineAtMs,
    'clientId': clientId,
    'negotiated': negotiated,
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
    neighborhood: j['neighborhood'] as String?,
    ada: (j['ada'] as int?) ?? 0,
    parsel: (j['parsel'] as int?) ?? 0,
    soil: SoilType.values.byName((j['soil'] as String?) ?? SoilType.clay.name),
    announcedAtMs: (j['announcedAtMs'] as int?) ?? 0,
    deadlineAtMs: (j['deadlineAtMs'] as int?) ?? 0,
    clientId: j['clientId'] as String?,
    negotiated: (j['negotiated'] as bool?) ?? false,
  );
}
