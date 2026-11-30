import 'dart:math' as math;
import 'dart:math' show Random;

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/tender/logic/auction.dart';

import 'fakes.dart';

const tender = Tender(
  id: 't1',
  tier: 1,
  regionId: 'kartal',
  volumeM3: 500,
  durationSec: 90,
  estimatedValue: 180000,
  minHaul: 1,
  minDig: 1,
);

void main() {
  final balance = loadBalance();
  final rules = AuctionRules.fromBalance(balance);
  const step = 0.05;

  Auction setup(int seed, {bool first = false, int cost = 64000}) =>
      Auction.setup(
        balance: balance,
        tender: tender,
        estimatedCost: cost,
        firstTender: first,
        rivalNameIndexes: [for (var i = 1; i <= 19; i++) i],
        random: Random(seed),
      );

  void runToEnd(Auction a, {void Function(Auction a)? onStep}) {
    var t = 0.0;
    while (!a.finished) {
      t += step;
      a.advanceTo(t);
      if (!a.finished) onStep?.call(a);
    }
  }

  test(
    'sayaç auctionSec ile başlar, kimse teklif vermezse oyuncu kazanmaz',
    () {
      final a = Auction(rules: rules, startPrice: 1000, bots: []);
      expect(a.endsAt, rules.auctionSec);
      a.advanceTo(rules.auctionSec);
      expect(a.finished, isTrue);
      expect(a.playerWon, isFalse);
      expect(a.extendsUsed, 0);
    },
  );

  test('son pencerede gelen teklif uzatır, en fazla maxExtends kez', () {
    final a = Auction(rules: rules, startPrice: 1000000, bots: []);
    a.advanceTo(rules.auctionSec - rules.extendWindowSec - 1);
    a.playerCut();
    expect(a.extendsUsed, 0, reason: 'pencere dışındaki teklif uzatmaz');
    var t = a.now;
    while (!a.finished) {
      t += step;
      a.advanceTo(t);
      if (!a.finished && a.remainingSec < 1) a.playerCut();
    }
    expect(a.extendsUsed, rules.maxExtends);
    expect(
      a.endsAt,
      closeTo(rules.auctionSec + rules.maxExtends * rules.extendBySec, 1e-9),
    );
    expect(a.bids.where((b) => b.extended).length, rules.maxExtends);
  });

  test('en düşük teklif kazanır; teklifler hep azalır', () {
    for (var seed = 0; seed < 50; seed++) {
      final a = setup(seed);
      var presses = 0;
      runToEnd(
        a,
        onStep: (a) {
          if (!a.playerLeading && presses < 3) {
            a.playerCut();
            presses++;
          }
        },
      );
      for (var i = 1; i < a.bids.length; i++) {
        expect(a.bids[i].amount, lessThan(a.bids[i - 1].amount));
      }
      final min = a.bids.map((b) => b.amount).reduce(math.min);
      expect(a.leader!.amount, min);
      expect(a.playerWon, a.leader!.isPlayer);
      expect(a.bids.every((b) => b.atSec <= a.endsAt), isTrue);
    }
  });

  test('botlar kendi tahminlerinde stopMargin altına inmez', () {
    for (var seed = 0; seed < 100; seed++) {
      final a = setup(seed);
      runToEnd(a);
      for (final b in a.bids) {
        final bot = a.bots[b.bidder];
        final margin = (b.amount - bot.estimatedCost) / b.amount;
        expect(margin, greaterThanOrEqualTo(bot.stopMargin - 1e-9));
      }
      final noise = balance.tender.d('botEstimateNoise');
      for (final bot in a.bots) {
        expect(
          bot.estimatedCost,
          greaterThanOrEqualTo(64000 * (1 - noise) - 1),
        );
        expect(bot.estimatedCost, lessThanOrEqualTo(64000 * (1 + noise) + 1));
        final p = bot.profile;
        expect(
          bot.stopMargin,
          inInclusiveRange(p.stopMarginMin, p.stopMarginMax),
        );
      }
    }
  });

  test(
    'bot sayısı botCountMin..Max; blöfçü/temkinli süresi dolunca kırmaz',
    () {
      final t = balance.tender;
      for (var seed = 0; seed < 100; seed++) {
        final a = setup(seed);
        expect(
          a.bots.length,
          inInclusiveRange(t.i('botCountMin'), t.i('botCountMax')),
        );
        expect(a.bots.map((b) => b.nameIndex).toSet().length, a.bots.length);
        runToEnd(a);
        for (final b in a.bids) {
          final bot = a.bots[b.bidder];
          if (bot.personality == BotPersonality.bluffer) {
            expect(b.atSec, lessThanOrEqualTo(bot.profile.aggressiveSec!));
          }
          final until = bot.profile.activeUntilSec;
          if (until != null) expect(b.atSec, lessThanOrEqualTo(until));
        }
      }
    },
  );

  test('ilk ihale: firstTender botları, oyuncu 30 sn içinde kârla kazanır', () {
    final economy = FakeEconomy(balance);
    final ft = balance.tender.sub('firstTender');
    for (var seed = 0; seed < 100; seed++) {
      final a = setup(seed, first: true);
      expect(a.bots.length, ft.i('botCount'));
      expect(
        a.bots.every((b) => b.personality.name == ft.s('personality')),
        isTrue,
      );
      runToEnd(
        a,
        onStep: (a) {
          if (!a.playerLeading) a.playerCut();
        },
      );
      expect(a.playerWon, isTrue);
      expect(a.endsAt, lessThanOrEqualTo(30));
      expect(economy.profitLevel(a.playerBid!, 64000), ProfitLevel.profit);
    }
  });
}
