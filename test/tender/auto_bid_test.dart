// Ajan 2 — İhale Uzmanı otomatik teklifi: asgari marjın altına inmez, kâr hesabı tutarlı.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/tender/logic/auto_bid.dart';
import 'package:hafriyat_patronu/tender/logic/tender_board.dart';

import 'fakes.dart';

void main() {
  final balance = loadBalance();
  final gen = TenderBoardGenerator(balance, random: Random(1));
  final tier = balance.tier(1);
  final region = TenderPlace.region(balance.regions.first);

  Tender tender(String id, {bool invited = false}) => gen.build(
    tier: tier,
    place: region,
    volumeM3: tier.volumeM3,
    id: id,
    invitedPrice: invited ? tier.volumeM3.round() : null,
  );

  // Oyuncu daha önce ihaleye girmiş olsun: ilk ihale kolaylığı devre dışı.
  final state = stateWith(
    stats: const CompanyStats(tendersWon: 3, tendersLost: 2),
  );

  test('asgari marjın altına asla inmez, kâr = teklif - gider', () {
    for (final minMargin in [0.0, 0.1, 0.2, 0.3]) {
      for (var seed = 0; seed < 60; seed++) {
        final t = tender('t$seed');
        final economy = FakeEconomy(
          balance,
          cost: (t.estimatedValue * 0.6).round(),
        );
        final bidder = AutoBidder(
          balance: balance,
          economy: economy,
          random: Random(seed),
        );
        final o = bidder.simulate(
          tender: t,
          state: state,
          level: 1 + seed % 5,
          minMargin: minMargin,
        );
        expect(o.cost, economy.cost);
        if (o.price != null) {
          expect(o.margin, greaterThanOrEqualTo(minMargin));
          expect(o.profit, o.price! - o.cost);
          expect(o.margin, economy.profitMargin(o.price!, o.cost));
          expect(o.price, lessThan(t.estimatedValue));
        }
        if (o.won) expect(o.price, isNotNull);
      }
    }
  });

  test('marj hiç izin vermiyorsa teklif vermez ve kaybeder', () {
    final t = tender('t');
    final economy = FakeEconomy(balance, cost: t.estimatedValue);
    final o = AutoBidder(
      balance: balance,
      economy: economy,
      random: Random(3),
    ).simulate(tender: t, state: state, level: 5, minMargin: 0.1);
    expect(o.price, isNull);
    expect(o.won, isFalse);
    expect(o.profit, isNull);
  });

  test('yüksek seviye uzman, düşük marjla çoğunlukla kazanır', () {
    var wins = 0;
    const runs = 100;
    for (var seed = 0; seed < runs; seed++) {
      final t = tender('t$seed');
      final economy = FakeEconomy(
        balance,
        cost: (t.estimatedValue * 0.5).round(),
      );
      final o = AutoBidder(
        balance: balance,
        economy: economy,
        random: Random(seed),
      ).simulate(tender: t, state: state, level: 5, minMargin: 0);
      if (o.won) wins++;
    }
    expect(wins, greaterThan(runs ~/ 2));
  });

  test('seviye ayarları balance.tender.autoBid içinden', () {
    final b = AutoBidder(balance: balance, economy: FakeEconomy(balance));
    final s = balance.tender.sub('autoBid');
    expect(b.intervalSec(1), s.dList('intervalSecByLevel').first);
    expect(b.intervalSec(5), s.dList('intervalSecByLevel').last);
    expect(b.reactChance(5), s.dList('reactChanceByLevel').last);
    // Aralık dışı seviye sınıra oturur.
    expect(b.intervalSec(99), s.dList('intervalSecByLevel').last);
  });

  test('pick: davetli işi ve alınamayanı atlar, marj tutmayanı seçmez', () {
    final economy = FakeEconomy(balance);
    final bidder = AutoBidder(balance: balance, economy: economy);
    final inv = tender('inv', invited: true);
    final normal = tender('n');
    final board = stateWith(board: [inv, normal], stats: state.company.stats);
    economy.cost = (normal.estimatedValue * 0.5).round();
    expect(bidder.pick(board, 0.2)?.id, 'n');
    // Açılış bedelinden bir kırış bile marjın altına düşürüyorsa seçilmez.
    expect(bidder.pick(board, 0.6), isNull);
    economy.takeable = false;
    expect(bidder.pick(board, 0), isNull);
  });
}
