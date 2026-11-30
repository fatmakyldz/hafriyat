// Ajan 2 — eksiltme kâr göstergesini besleyen saf hesaplar.
// Renk her zaman economy.profitLevel(teklif, economy.estimateCost(tender, state)) ile
// belirlenir (CONTRACTS §3.4); burada yalnızca okuma bir araya getirilir.
import '../../core/core.dart';

class ProfitReading {
  const ProfitReading({
    required this.bid,
    required this.cost,
    required this.level,
    required this.margin,
  });

  final int bid;
  final int cost;
  final ProfitLevel level;
  final double margin;

  /// Tahmini kâr (₺); negatifse zarar.
  int get profit => bid - cost;
}

class ProfitGauge {
  const ProfitGauge(this.economy, this.estimatedCost);

  final Economy economy;

  /// economy.estimateCost(tender, state) — eksiltme başında bir kez alınır.
  final int estimatedCost;

  ProfitReading read(int bid) => ProfitReading(
    bid: bid,
    cost: estimatedCost,
    level: economy.profitLevel(bid, estimatedCost),
    margin: economy.profitMargin(bid, estimatedCost),
  );
}
