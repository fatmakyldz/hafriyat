import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/tender/logic/auction.dart';
import 'package:hafriyat_patronu/tender/logic/profit_gauge.dart';

import 'fakes.dart';

void main() {
  final balance = loadBalance();
  final economy = FakeEconomy(balance);
  const cost = 100000;
  final gauge = ProfitGauge(economy, cost);
  final green = balance.tender.d('profitGreenMinMargin');

  test('gösterge economy.profitLevel ve profitMargin ile beslenir', () {
    final r = gauge.read(200000);
    expect(r.cost, cost);
    expect(r.profit, 100000);
    expect(r.margin, closeTo(0.5, 1e-9));
    expect(r.level, ProfitLevel.profit);
    expect(gauge.read(cost).level, ProfitLevel.breakEven);
    expect(gauge.read(cost - 1).level, ProfitLevel.loss);
  });

  test('renk gerçek kârla tutarlı: yeşil kârda, kırmızı zararda', () {
    for (var bid = 50000; bid <= 300000; bid += 997) {
      final r = gauge.read(bid);
      switch (r.level) {
        case ProfitLevel.profit:
          expect(r.profit, greaterThan(0));
          expect(r.margin, greaterThanOrEqualTo(green));
        case ProfitLevel.breakEven:
          expect(r.profit, greaterThanOrEqualTo(0));
        case ProfitLevel.loss:
          expect(r.profit, lessThan(0));
      }
    }
  });

  test('renk teklif düştükçe yalnızca kötüleşir', () {
    var prev = ProfitLevel.profit;
    var bid = 300000;
    while (bid > 50000) {
      final level = gauge.read(bid).level;
      expect(level.index, greaterThanOrEqualTo(prev.index));
      prev = level;
      bid = Auction.cutBid(bid, balance.tender.d('playerCutFraction'));
    }
    expect(prev, ProfitLevel.loss);
  });

  test('"%2 KIR" teklifi en düşük teklifin playerCutFraction altı', () {
    final f = balance.tender.d('playerCutFraction');
    expect(Auction.cutBid(100000, f), (100000 * (1 - f)).floor());
    expect(Auction.cutBid(100000, f), lessThan(100000));
  });
}
