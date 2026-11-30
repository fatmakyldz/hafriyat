import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/site/payment/payment_view.dart';

PaymentBreakdown _b({
  int gross = 180000,
  int time = 0,
  int fuel = 20000,
  int wage = 10000,
  int rent = 15000,
  int dump = 15000,
  int lease = 0,
  int bonus = 0,
}) => PaymentBreakdown(
  jobId: 'job_1',
  gross: gross,
  timeAdjustment: time,
  fuelCost: fuel,
  wageCost: wage,
  rentCost: rent,
  dumpCost: dump,
  leaseDeduction: lease,
  bonusCash: bonus,
);

int _sum(PaymentView v) =>
    v.rows.where((r) => r.countsToNet).fold(0, (a, r) => a + r.amount);

void main() {
  test('satırların toplamı motorun net değerine eşit', () {
    for (final b in [
      _b(),
      _b(time: 27000),
      _b(time: -18000),
      _b(lease: 12000, bonus: 9000),
    ]) {
      final v = PaymentView.from(b);
      expect(_sum(v), b.net);
      expect(v.net, b.net);
    }
  });

  test('erken prim artı, geç kesinti eksi satır; sıfırsa satır yok', () {
    final early = PaymentView.from(_b(time: 27000));
    expect(early.rows.map((r) => r.line), contains(PaymentLine.earlyBonus));
    expect(early.rows.map((r) => r.line), isNot(contains(PaymentLine.lateCut)));

    final late = PaymentView.from(_b(time: -18000));
    final cut = late.rows.firstWhere((r) => r.line == PaymentLine.lateCut);
    expect(cut.amount, -18000);

    final onTime = PaymentView.from(_b());
    expect(
      onTime.rows.map((r) => r.line),
      isNot(
        anyOf(contains(PaymentLine.earlyBonus), contains(PaymentLine.lateCut)),
      ),
    );
  });

  test('giderler eksi işaretli; leasing ve ek nakit yalnızca varsa', () {
    final v = PaymentView.from(_b());
    for (final line in [
      PaymentLine.fuel,
      PaymentLine.wage,
      PaymentLine.rent,
      PaymentLine.dump,
    ]) {
      expect(v.rows.firstWhere((r) => r.line == line).amount, isNegative);
    }
    expect(v.rows.map((r) => r.line), isNot(contains(PaymentLine.lease)));
    expect(v.rows.map((r) => r.line), isNot(contains(PaymentLine.bonusCash)));

    final w = PaymentView.from(_b(lease: 12000, bonus: 9000));
    expect(
      w.rows.firstWhere((r) => r.line == PaymentLine.lease).amount,
      -12000,
    );
    final bonus = w.rows.firstWhere((r) => r.line == PaymentLine.bonusCash);
    expect(bonus.amount, 9000);
    expect(bonus.countsToNet, isFalse);
  });

  test('reklam çarpanı yalnızca pozitif net’e uygulanır', () {
    final v = PaymentView.from(_b());
    expect(v.netWith(2), v.net * 2);
    expect(v.netWith(1), v.net);

    final loss = PaymentView.from(_b(gross: 10000));
    expect(loss.net, isNegative);
    expect(loss.netWith(2), loss.net);
  });
}
