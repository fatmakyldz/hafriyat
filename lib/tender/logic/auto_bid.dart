// Ajan 2 — İhale Uzmanı otomatik teklifi (Bölüm 4.2). Saf Dart: ekran açmadan,
// logic/auction.dart eksiltmesini oyuncu yerine "asgari marja kadar kıran" bir
// politikayla anında sonuna kadar oynatır.
import 'dart:math';

import '../../core/core.dart';
import 'auction.dart';

class AutoBidOutcome {
  const AutoBidOutcome({
    required this.tender,
    required this.won,
    required this.cost,
    required this.price,
    required this.margin,
  });

  final Tender tender;
  final bool won;

  /// economy.estimateCost(tender, state) — kâr göstergesiyle aynı gider.
  final int cost;

  /// Uzmanın son teklifi (hiç teklif vermediyse null).
  final int? price;

  /// economy.profitMargin(price, cost); teklif yoksa null.
  final double? margin;

  /// Tahmini kâr (₺); teklif yoksa null.
  int? get profit => price == null ? null : price! - cost;
}

class AutoBidder {
  AutoBidder({required this.balance, required this.economy, Random? random})
    : random = random ?? Random();

  final BalanceConfig balance;
  final Economy economy;
  final Random random;

  BalanceSection get _s => balance.tender.sub('autoBid');

  static T _byLevel<T>(List<T> list, int level) =>
      list[(level - 1).clamp(0, list.length - 1)];

  /// Kart seviyesine göre iki değerlendirme arası süre (sn).
  double intervalSec(int level) =>
      _byLevel(_s.dList('intervalSecByLevel'), level);

  /// Kart seviyesine göre uzmanın her rakip teklifine karşılık verme olasılığı.
  double reactChance(int level) =>
      _byLevel(_s.dList('reactChanceByLevel'), level);

  /// Asgari marj ayarının sınırları (kaydırıcı).
  double get minMarginMin => _s.d('minMarginMin');
  double get minMarginMax => _s.d('minMarginMax');
  int get minMarginDivisions => _s.i('minMarginDivisions');

  /// [bid] teklifi asgari marjı sağlıyor mu.
  bool meetsMargin(int bid, int cost, double minMargin) =>
      bid > 0 && economy.profitMargin(bid, cost) >= minMargin;

  /// Değerlendirilecek ihale: normal (davetli değil), alınabilir (canTake) ve
  /// açılış bedeli bile asgari marjın altında olmayan ilk ihale.
  Tender? pick(GameState state, double minMargin, {String? skipId}) {
    for (final t in state.tenderBoard) {
      if (t.invited || t.id == skipId) continue;
      if (!economy.canTake(t, state)) continue;
      final cost = economy.estimateCost(t, state);
      final start = (t.estimatedValue * balance.tender.d('startPriceMult'))
          .round();
      final firstCut = Auction.cutBid(
        start,
        balance.tender.d('playerCutFraction'),
      );
      if (meetsMargin(firstCut, cost, minMargin)) return t;
    }
    return null;
  }

  /// Eksiltmeyi baştan sona anında oynatır. Uzman yalnızca öndeyken beklemez; geride
  /// kaldığında (kart seviyesindeki olasılıkla) %2 kırar, ama asla asgari marjın altına inmez.
  AutoBidOutcome simulate({
    required Tender tender,
    required GameState state,
    required int level,
    required double minMargin,
  }) {
    final cost = economy.estimateCost(tender, state);
    final stats = state.company.stats;
    final auction = Auction.setup(
      balance: balance,
      tender: tender,
      estimatedCost: cost,
      firstTender: stats.tendersWon == 0 && stats.tendersLost == 0,
      rivalNameIndexes: [for (final r in state.rivals) r.nameIndex],
      tenderEdge: economy.perkEffect(HoldingPerk.tenderEdge, state),
      random: random,
    );
    final chance = reactChance(level);
    var first = true;
    while (!auction.finished) {
      if (!auction.playerLeading &&
          meetsMargin(auction.nextPlayerBid, cost, minMargin) &&
          (first || random.nextDouble() < chance)) {
        auction.playerCut();
      }
      first = false;
      double target = auction.endsAt;
      for (final b in auction.bots) {
        if (!b.out && b.nextActAt < target) target = b.nextActAt;
      }
      auction.advanceTo(target);
    }
    final price = auction.playerBid;
    return AutoBidOutcome(
      tender: tender,
      won: auction.playerWon,
      cost: cost,
      price: price,
      margin: price == null ? null : economy.profitMargin(price, cost),
    );
  }
}
