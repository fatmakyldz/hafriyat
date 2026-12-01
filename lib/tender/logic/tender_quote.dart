// Ajan 2 — ihale kartı / sağ panel / eksiltme için kâr özeti. Saf Dart.
// Gider her zaman economy.estimateCost(tender, state) (mevcut filoyla); marj
// sözleşmedeki tanımla (bedel − gider) / bedel; renk economy.profitLevel ile.
import '../../core/core.dart';

class TenderQuote {
  const TenderQuote({
    required this.price,
    required this.cost,
    required this.volumeM3,
    required this.level,
  });

  /// [price] bedelinin [cost] gideriyle özeti; renk düzeyi [economy]'den.
  factory TenderQuote.of(
    Economy economy, {
    required int price,
    required int cost,
    required double volumeM3,
  }) => TenderQuote(
    price: price,
    cost: cost,
    volumeM3: volumeM3,
    level: economy.profitLevel(price, cost),
  );

  /// Panodaki ihalenin özeti: davetliyse davetli bedel, değilse tahmini bedel;
  /// gider economy.estimateCost(tender, state).
  factory TenderQuote.forTender(
    Economy economy,
    Tender tender,
    GameState state,
  ) => TenderQuote.of(
    economy,
    price: tender.invited
        ? tender.invitedPrice ?? tender.estimatedValue
        : tender.estimatedValue,
    cost: economy.estimateCost(tender, state),
    volumeM3: tender.volumeM3,
  );

  /// Bedel (₺): tahmini bedel, davetli bedel ya da eksiltmedeki teklif.
  final int price;

  /// Mevcut filoyla tahmini gider (₺).
  final int cost;
  final double volumeM3;
  final ProfitLevel level;

  /// Tahmini kâr (₺); negatifse zarar.
  int get profit => price - cost;

  /// Tahmini kâr marjı: (bedel − gider) / bedel. Bedel yoksa -1 (tam zarar).
  double get margin => marginOf(price, cost);

  /// Piyasa dili: birim fiyat (₺/m³) = bedel / hacim.
  double get unitPrice => unitPriceOf(price, volumeM3);

  /// Gider birim fiyatı (₺/m³).
  double get unitCost => unitPriceOf(cost, volumeM3);

  static double marginOf(int price, int cost) =>
      price <= 0 ? -1 : (price - cost) / price;

  static double unitPriceOf(int price, double volumeM3) =>
      volumeM3 <= 0 ? 0 : price / volumeM3;
}
