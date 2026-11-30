// Ajan 3 — hakediş ekranının gösterim modeli (saf; test/site/payment_view_test.dart).
// Para hesabı motorda (economy.computePayment); burada yalnızca satırlara ayrılır
// ve ödüllü reklam çarpanı gösterim için uygulanır.
import '../../core/core.dart';

enum PaymentLine {
  gross,
  earlyBonus,
  lateCut,
  fuel,
  wage,
  rent,
  dump,
  lease,

  /// İş sırasında kasaya zaten girmiş ek nakit; net'e dahil değil, bilgi satırı.
  bonusCash,
}

class PaymentRow {
  const PaymentRow(this.line, this.amount);

  final PaymentLine line;

  /// İşaretli tutar: gelir +, gider −.
  final int amount;

  bool get countsToNet => line != PaymentLine.bonusCash;
}

class PaymentView {
  const PaymentView._(this.rows, this.net);

  factory PaymentView.from(PaymentBreakdown b) {
    final rows = <PaymentRow>[
      PaymentRow(PaymentLine.gross, b.gross),
      if (b.timeAdjustment > 0)
        PaymentRow(PaymentLine.earlyBonus, b.timeAdjustment)
      else if (b.timeAdjustment < 0)
        PaymentRow(PaymentLine.lateCut, b.timeAdjustment),
      PaymentRow(PaymentLine.fuel, -b.fuelCost),
      PaymentRow(PaymentLine.wage, -b.wageCost),
      PaymentRow(PaymentLine.rent, -b.rentCost),
      PaymentRow(PaymentLine.dump, -b.dumpCost),
      if (b.leaseDeduction != 0)
        PaymentRow(PaymentLine.lease, -b.leaseDeduction),
      if (b.bonusCash != 0) PaymentRow(PaymentLine.bonusCash, b.bonusCash),
    ];
    return PaymentView._(rows, b.net);
  }

  final List<PaymentRow> rows;

  /// Kasaya girecek net (çarpansız).
  final int net;

  /// Ödüllü reklam çarpanı yalnızca pozitif net'e uygulanır (GameActions.collectPayment).
  int netWith(int multiplier) => net > 0 ? net * multiplier : net;
}
