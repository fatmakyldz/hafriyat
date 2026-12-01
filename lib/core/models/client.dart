// Ajan 0 — dondurulmuş sözleşme (Aşama 6). Doğrudan iş getiren işveren.
import 'enums.dart';

class Client {
  const Client({
    required this.id,
    required this.nameIndex,
    required this.type,
    required this.districtId,
    this.loyalty = 0,
    this.patience = 0.5,
  });

  final String id;

  /// assets/config/clients.json → names[nameIndex] (uydurma ad; TR/EN aynı).
  final int nameIndex;
  final ClientType type;

  /// İşverenin iş getirdiği ilçe.
  final String districtId;

  /// Bu işverenle başarıyla biten iş sayısı (müdavimlik). Motor collectPayment'ta artırır.
  final int loyalty;

  /// Pazarlık sabrı 0..1 (yüksek = karşı teklife açık).
  final double patience;

  Client copyWith({int? loyalty}) => Client(
    id: id,
    nameIndex: nameIndex,
    type: type,
    districtId: districtId,
    loyalty: loyalty ?? this.loyalty,
    patience: patience,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nameIndex': nameIndex,
    'type': type.name,
    'districtId': districtId,
    'loyalty': loyalty,
    'patience': patience,
  };

  factory Client.fromJson(Map<String, dynamic> j) => Client(
    id: j['id'] as String,
    nameIndex: j['nameIndex'] as int,
    type: ClientType.values.byName(j['type'] as String),
    districtId: j['districtId'] as String,
    loyalty: (j['loyalty'] as int?) ?? 0,
    patience: (j['patience'] as num?)?.toDouble() ?? 0.5,
  );
}
