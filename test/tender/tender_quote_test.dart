// Ajan 2 — ihale kâr özeti (marj, birim fiyat) ve tenderEdge ile bot alt sınırı.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/tender/logic/auction.dart';
import 'package:hafriyat_patronu/tender/logic/auto_bid.dart';
import 'package:hafriyat_patronu/tender/logic/tender_quote.dart';

import 'fakes.dart';

const tender = Tender(
  id: 't1',
  tier: 1,
  regionId: 'kartal',
  volumeM3: 500,
  durationSec: 90,
  estimatedValue: 200000,
  minHaul: 1,
  minDig: 1,
);

void main() {
  final balance = loadBalance();

  group('TenderQuote', () {
    test('marj = (bedel − gider) / bedel; kâr ve birim fiyat', () {
      final q = TenderQuote.of(
        FakeEconomy(balance),
        price: 200000,
        cost: 172000,
        volumeM3: 500,
      );
      expect(q.margin, closeTo(0.14, 1e-9));
      expect(q.profit, 28000);
      expect(q.unitPrice, 400);
      expect(q.unitCost, 344);
    });

    test('zararda marj negatif, bedel yoksa -1, hacim yoksa birim fiyat 0', () {
      expect(TenderQuote.marginOf(100000, 125000), closeTo(-0.25, 1e-9));
      expect(TenderQuote.marginOf(0, 5000), -1);
      expect(TenderQuote.unitPriceOf(1000, 0), 0);
    });

    test('renk düzeyi economy.profitLevel ile aynı', () {
      final e = FakeEconomy(balance);
      for (final cost in [50000, 190000, 260000]) {
        final q = TenderQuote.of(e, price: 200000, cost: cost, volumeM3: 1);
        expect(q.level, e.profitLevel(200000, cost));
      }
    });

    test('forTender: davetliyse davetli bedel, gider estimateCost', () {
      final e = FakeEconomy(balance, cost: 120000);
      final state = stateWith();
      final normal = TenderQuote.forTender(e, tender, state);
      expect(normal.price, tender.estimatedValue);
      expect(normal.cost, 120000);
      expect(normal.margin, closeTo(0.4, 1e-9));
      final invited = TenderQuote.forTender(
        e,
        const Tender(
          id: 't2',
          tier: 1,
          regionId: 'kartal',
          volumeM3: 500,
          durationSec: 90,
          estimatedValue: 200000,
          minHaul: 1,
          minDig: 1,
          invited: true,
          invitedPrice: 150000,
        ),
        state,
      );
      expect(invited.price, 150000);
      expect(invited.margin, closeTo(0.2, 1e-9));
    });
  });

  group('tenderEdge', () {
    test('bot alt sınırı tenderEdge oranı kadar yükselir', () {
      final base = AuctionBot.floorPrice(80000, 0.2);
      expect(base, 100000);
      expect(
        AuctionBot.floorPrice(80000, 0.2, tenderEdge: 0.1),
        closeTo(110000, 1),
      );
      final bot = AuctionBot(
        nameIndex: 1,
        profile: BotProfile.fromBalance(balance, BotPersonality.values.first),
        estimatedCost: 80000,
        stopMargin: 0.2,
        nextActAt: 0,
        tenderEdge: 0.05,
      );
      expect(bot.floor, closeTo(105000, 1));
    });

    test(
      'Auction.setup: aynı tohumla her botun alt sınırı (1 + edge) katı',
      () {
        Auction make(double edge) => Auction.setup(
          balance: balance,
          tender: tender,
          estimatedCost: 64000,
          firstTender: false,
          rivalNameIndexes: [for (var i = 1; i <= 19; i++) i],
          tenderEdge: edge,
          random: Random(7),
        );
        final plain = make(0);
        final edged = make(0.1);
        expect(edged.bots.length, plain.bots.length);
        for (final (i, b) in edged.bots.indexed) {
          final p = plain.bots[i];
          expect(b.estimatedCost, p.estimatedCost);
          expect(b.stopMargin, p.stopMargin);
          expect(
            b.floor,
            AuctionBot.floorPrice(
              p.estimatedCost,
              p.stopMargin,
              tenderEdge: 0.1,
            ),
          );
          expect(b.floor, greaterThan(p.floor));
        }
      },
    );

    test(
      'botlar tenderEdge ile daha erken bırakır (en düşük teklif yüksek kalır)',
      () {
        var plainSum = 0;
        var edgedSum = 0;
        for (var seed = 0; seed < 40; seed++) {
          int run(double edge) {
            final a = Auction.setup(
              balance: balance,
              tender: tender,
              estimatedCost: 120000,
              firstTender: false,
              rivalNameIndexes: [for (var i = 1; i <= 19; i++) i],
              tenderEdge: edge,
              random: Random(seed),
            );
            var t = 0.0;
            while (!a.finished) {
              t += 0.05;
              a.advanceTo(t);
            }
            return a.lowest;
          }

          final p = run(0);
          final e = run(0.1);
          expect(e, greaterThanOrEqualTo(p));
          plainSum += p;
          edgedSum += e;
        }
        expect(edgedSum, greaterThan(plainSum));
      },
    );

    test('otomatik teklif economy.perkEffect(tenderEdge) okur', () {
      final economy = _RecordingEconomy(balance);
      AutoBidder(
        balance: balance,
        economy: economy,
        random: Random(1),
      ).simulate(tender: tender, state: stateWith(), level: 5, minMargin: 0);
      expect(economy.asked, contains(HoldingPerk.tenderEdge));
    });
  });
}

class _RecordingEconomy extends FakeEconomy {
  _RecordingEconomy(super.balance) : super(cost: 120000, tenderEdge: 0.1);

  final asked = <HoldingPerk>[];

  @override
  double perkEffect(HoldingPerk perk, GameState state) {
    asked.add(perk);
    return super.perkEffect(perk, state);
  }
}
