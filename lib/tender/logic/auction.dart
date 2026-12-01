// Ajan 2 — canlı eksiltme durum makinesi. Saf Dart; zaman dışarıdan verilir (advanceTo),
// rastgelelik enjekte edilir. Arayüz yalnızca bu sınıfı sürer ve okur.
import 'dart:math';

import '../../core/core.dart';

/// Oyuncunun teklif sahibi kimliği ([AuctionBid.bidder]).
const int playerBidder = -1;

/// balance.tender içindeki eksiltme kuralları.
class AuctionRules {
  const AuctionRules({
    required this.auctionSec,
    required this.extendWindowSec,
    required this.extendBySec,
    required this.maxExtends,
    required this.playerCutFraction,
    required this.startPriceMult,
  });

  factory AuctionRules.fromBalance(BalanceConfig b) {
    final t = b.tender;
    return AuctionRules(
      auctionSec: t.d('auctionSec'),
      extendWindowSec: t.d('extendWindowSec'),
      extendBySec: t.d('extendBySec'),
      maxExtends: t.i('maxExtends'),
      playerCutFraction: t.d('playerCutFraction'),
      startPriceMult: t.d('startPriceMult'),
    );
  }

  final double auctionSec;
  final double extendWindowSec;
  final double extendBySec;
  final int maxExtends;
  final double playerCutFraction;
  final double startPriceMult;
}

/// Bir bot kişiliğinin denge değerleri (balance.tender.bots içindeki kişilik).
class BotProfile {
  const BotProfile({
    required this.personality,
    required this.cutFractionMin,
    required this.cutFractionMax,
    required this.thinkSecMin,
    required this.thinkSecMax,
    required this.stopMarginMin,
    required this.stopMarginMax,
    this.aggressiveSec,
    this.quitAfterSec,
  });

  factory BotProfile.fromBalance(BalanceConfig b, BotPersonality p) {
    final s = b.tender.sub('bots').sub(p.name);
    return BotProfile(
      personality: p,
      cutFractionMin: s.d('cutFractionMin'),
      cutFractionMax: s.d('cutFractionMax'),
      thinkSecMin: s.d('thinkSecMin'),
      thinkSecMax: s.d('thinkSecMax'),
      stopMarginMin: s.d('stopMarginMin'),
      stopMarginMax: s.d('stopMarginMax'),
      aggressiveSec: s.has('aggressiveSec') ? s.d('aggressiveSec') : null,
      quitAfterSec: s.has('quitAfterSec') ? s.d('quitAfterSec') : null,
    );
  }

  final BotPersonality personality;
  final double cutFractionMin;
  final double cutFractionMax;
  final double thinkSecMin;
  final double thinkSecMax;
  final double stopMarginMin;
  final double stopMarginMax;

  /// Blöfçü: yalnızca bu süre boyunca kırar, sonra çekilir.
  final double? aggressiveSec;

  /// Temkinli: bu saniyeden sonra eksiltmeden çekilir (erken bırakır).
  final double? quitAfterSec;

  /// Bot bu saniyeden sonra teklif vermez (yoksa null).
  double? get activeUntilSec => aggressiveSec ?? quitAfterSec;
}

/// Eksiltmedeki rakip firma.
class AuctionBot {
  AuctionBot({
    required this.nameIndex,
    required this.profile,
    required this.estimatedCost,
    required this.stopMargin,
    required this.nextActAt,
    this.tenderEdge = 0,
  }) : floor = floorPrice(estimatedCost, stopMargin, tenderEdge: tenderEdge);

  /// Bot, kendi maliyet tahmininde [stopMargin] marjının altına düşmeyecek en düşük teklif.
  /// (teklif - maliyet) / teklif ≥ stopMargin  ⇔  teklif ≥ maliyet / (1 - stopMargin).
  /// Holding yatırımı "ihale avantajı" ([tenderEdge], CONTRACTS §14.2) bu alt sınırı
  /// o oran kadar yükseltir: botlar daha erken bırakır.
  static int floorPrice(int cost, double stopMargin, {double tenderEdge = 0}) =>
      (cost / (1 - stopMargin) * (1 + tenderEdge)).ceil();

  final int nameIndex;
  final BotProfile profile;

  /// Botun kendi (gürültülü) gider tahmini.
  final int estimatedCost;
  final double stopMargin;

  /// economy.perkEffect(HoldingPerk.tenderEdge, state) — eksiltme başında okunur.
  final double tenderEdge;
  final int floor;
  double nextActAt;
  bool out = false;

  BotPersonality get personality => profile.personality;
}

class AuctionBid {
  const AuctionBid({
    required this.bidder,
    required this.amount,
    required this.atSec,
    required this.previous,
    this.extended = false,
  });

  /// [playerBidder] ya da bot sırası (Auction.bots indeksi).
  final int bidder;
  final int amount;
  final double atSec;

  /// Bu tekliften önceki en düşük teklif.
  final int previous;

  /// Bu teklif sayacı uzattı mı.
  final bool extended;

  bool get isPlayer => bidder == playerBidder;
  double get cutFraction => previous <= 0 ? 0 : 1 - amount / previous;
}

class Auction {
  Auction({
    required this.rules,
    required this.startPrice,
    required this.bots,
    Random? random,
  }) : random = random ?? Random(),
       endsAt = rules.auctionSec;

  /// Eksiltmeyi kurar: bot sayısı ve kişilikleri, gürültülü maliyet tahminleri, adlar.
  /// [firstTender] true ise balance.tender.firstTender kullanılır (Bölüm 7: 30 sn hedefi).
  /// [tenderEdge]: economy.perkEffect(HoldingPerk.tenderEdge, state); bot alt sınırlarını
  /// bu oran kadar yükseltir.
  factory Auction.setup({
    required BalanceConfig balance,
    required Tender tender,
    required int estimatedCost,
    required bool firstTender,
    required List<int> rivalNameIndexes,
    double tenderEdge = 0,
    Random? random,
  }) {
    final rnd = random ?? Random();
    final t = balance.tender;
    final rules = AuctionRules.fromBalance(balance);
    final int count;
    BotPersonality? fixed;
    if (firstTender) {
      final ft = t.sub('firstTender');
      count = ft.i('botCount');
      fixed = BotPersonality.values.byName(ft.s('personality'));
    } else {
      final min = t.i('botCountMin');
      final max = t.i('botCountMax');
      count = min + rnd.nextInt(max - min + 1);
    }
    final names = rivalNameIndexes.isEmpty
        ? [for (var i = 1; i <= balance.rivals.i('count'); i++) i]
        : [...rivalNameIndexes];
    names.shuffle(rnd);
    final noise = t.d('botEstimateNoise');
    final bots = <AuctionBot>[];
    for (var i = 0; i < count; i++) {
      final p =
          fixed ??
          BotPersonality.values[rnd.nextInt(BotPersonality.values.length)];
      final profile = BotProfile.fromBalance(balance, p);
      final cost = (estimatedCost * (1 + noise * (2 * rnd.nextDouble() - 1)))
          .round();
      bots.add(
        AuctionBot(
          nameIndex: names[i % names.length],
          profile: profile,
          estimatedCost: cost,
          stopMargin: _between(
            rnd,
            profile.stopMarginMin,
            profile.stopMarginMax,
          ),
          nextActAt: _between(rnd, profile.thinkSecMin, profile.thinkSecMax),
          tenderEdge: tenderEdge,
        ),
      );
    }
    return Auction(
      rules: rules,
      startPrice: (tender.estimatedValue * rules.startPriceMult).round(),
      bots: bots,
      random: rnd,
    );
  }

  static double _between(Random r, double a, double b) =>
      a + (b - a) * r.nextDouble();

  final AuctionRules rules;
  final int startPrice;
  final List<AuctionBot> bots;
  final Random random;

  final List<AuctionBid> bids = [];
  double now = 0;
  double endsAt;
  int extendsUsed = 0;
  bool finished = false;

  /// Her teklif bir öncekinden düşük olduğundan en düşük teklif her zaman sonuncusudur.
  int get lowest => bids.isEmpty ? startPrice : bids.last.amount;
  AuctionBid? get leader => bids.isEmpty ? null : bids.last;
  bool get playerLeading => leader?.isPlayer ?? false;
  double get remainingSec => max(0, endsAt - now);

  /// Oyuncunun son teklifi (yoksa null).
  int? get playerBid {
    for (final b in bids.reversed) {
      if (b.isPlayer) return b.amount;
    }
    return null;
  }

  /// "%2 KIR" basılırsa oluşacak teklif: o anki en düşük teklifin playerCutFraction altı.
  int get nextPlayerBid => cutBid(lowest, rules.playerCutFraction);

  static int cutBid(int lowest, double fraction) =>
      (lowest * (1 - fraction)).floor();

  /// Bitti ve oyuncu kazandı mı. Kimse teklif vermediyse oyuncu kazanmaz.
  bool get playerWon => finished && playerLeading;

  /// "%2 KIR". Bitmişse yok sayılır. Dönüş: verilen teklif.
  int? playerCut() {
    if (finished) return null;
    final amount = nextPlayerBid;
    if (amount <= 0 || amount >= lowest) return null;
    _place(playerBidder, amount);
    return amount;
  }

  /// Zamanı [t] saniyeye ilerletir; bu ana kadar düşen bot hamlelerini sırayla işler.
  void advanceTo(double t) {
    if (finished) return;
    while (true) {
      AuctionBot? next;
      var nextIdx = -1;
      for (final (i, b) in bots.indexed) {
        if (b.out) continue;
        if (next == null || b.nextActAt < next.nextActAt) {
          next = b;
          nextIdx = i;
        }
      }
      if (next == null || next.nextActAt > t || next.nextActAt >= endsAt) {
        break;
      }
      now = next.nextActAt;
      _botAct(nextIdx, next);
    }
    if (t >= endsAt) {
      now = endsAt;
      finished = true;
    } else {
      now = max(now, t);
    }
  }

  void _botAct(int idx, AuctionBot bot) {
    final until = bot.profile.activeUntilSec;
    if (until != null && now > until) {
      bot.out = true;
      return;
    }
    final p = bot.profile;
    bot.nextActAt = now + _between(random, p.thinkSecMin, p.thinkSecMax);
    if (leader?.bidder == idx) return;
    final cut = _between(random, p.cutFractionMin, p.cutFractionMax);
    final amount = max(cutBid(lowest, cut), bot.floor);
    if (amount >= lowest) {
      bot.out = true;
      return;
    }
    _place(idx, amount);
  }

  void _place(int bidder, int amount) {
    var extended = false;
    if (endsAt - now <= rules.extendWindowSec &&
        extendsUsed < rules.maxExtends) {
      endsAt += rules.extendBySec;
      extendsUsed++;
      extended = true;
    }
    bids.add(
      AuctionBid(
        bidder: bidder,
        amount: amount,
        atSec: now,
        previous: lowest,
        extended: extended,
      ),
    );
  }
}
