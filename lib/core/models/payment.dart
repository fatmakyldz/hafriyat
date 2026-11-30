// Ajan 0 — dondurulmuş sözleşme.

/// Hakediş dökümü. Tüm tutarlar ₺, gider kalemleri pozitif sayı olarak tutulur.
///
/// net = gross + timeAdjustment - fuelCost - wageCost - rentCost - dumpCost - leaseDeduction
/// gross = contractPrice × paymentMult (acele primi)
/// timeAdjustment: erken bitişte +prim, geç bitişte -kesinti (Bölüm 3.2).
/// bonusCash iş sırasında kasaya zaten girmiştir; net'e dahil DEĞİLDİR, yalnızca gösterilir.
class PaymentBreakdown {
  const PaymentBreakdown({
    required this.jobId,
    required this.gross,
    required this.timeAdjustment,
    required this.fuelCost,
    required this.wageCost,
    required this.rentCost,
    required this.dumpCost,
    required this.leaseDeduction,
    required this.bonusCash,
  });

  final String jobId;
  final int gross;
  final int timeAdjustment;
  final int fuelCost;
  final int wageCost;
  final int rentCost;
  final int dumpCost;
  final int leaseDeduction;
  final int bonusCash;

  int get expenses => fuelCost + wageCost + rentCost + dumpCost;

  int get net => gross + timeAdjustment - expenses - leaseDeduction;
}
