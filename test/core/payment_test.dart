// Ajan 1 — hakediş: erken prim, geç kesinti, gider kalemleri, net, leasing kesintisi.
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';

import 'helpers.dart';

void main() {
  final b = loadBalance();
  final eco = DefaultEconomy(b);
  final pay = b.payment;
  const price = 200000;
  const duration = 100;

  Job finished(GameState s, double elapsed) => jobWithAllVehicles(
    s,
    contractPrice: price,
    durationSec: duration,
    elapsedSec: elapsed,
    dugM3: 500,
  ).copyWith(status: JobStatus.finished);

  group('süre ayarı', () {
    final s = freshState(b);

    test('hemen biterse en yüksek erken prim', () {
      final p = eco.computePayment(finished(s, 0), s);
      expect(p.timeAdjustment, (price * pay.d('earlyBonusMax')).round());
    });

    test('tam süresinde biterse en düşük erken prim', () {
      final p = eco.computePayment(finished(s, duration.toDouble()), s);
      expect(p.timeAdjustment, (price * pay.d('earlyBonusMin')).round());
    });

    test('yarı sürede biterse prim doğrusal olarak ortada', () {
      final p = eco.computePayment(finished(s, duration / 2), s);
      final mid = (pay.d('earlyBonusMin') + pay.d('earlyBonusMax')) / 2;
      expect(p.timeAdjustment, (price * mid).round());
    });

    test('geç biterse yalnızca lateCut kesintisi', () {
      final p = eco.computePayment(finished(s, duration * 3), s);
      expect(p.timeAdjustment, -(price * pay.d('lateCut')).round());
    });

    test('erken bitiş primi her zaman pozitif', () {
      for (var e = 0.0; e <= duration; e += 7) {
        expect(
          eco.computePayment(finished(s, e), s).timeAdjustment,
          greaterThan(0),
        );
      }
    });
  });

  group('brüt ve giderler', () {
    final s = freshState(b);

    test('acele primi tutulursa paymentMult, kaçarsa 1', () {
      final kept = finished(
        s,
        30,
      ).copyWith(paymentMult: 2, rushDeadlineSec: () => 60);
      expect(eco.computePayment(kept, s).gross, price * 2);
      final missed = finished(
        s,
        70,
      ).copyWith(paymentMult: 2, rushDeadlineSec: () => 60);
      expect(eco.computePayment(missed, s).gross, price);
      final none = finished(s, 30).copyWith(paymentMult: 2);
      expect(eco.computePayment(none, s).gross, price);
    });

    test('gider kalemleri saniyelik × gerçek süre, döküm × m³', () {
      const elapsed = 80.0;
      final truck = b.vehicles[VehicleType.truck]!;
      final exc = b.vehicles[VehicleType.excavator20]!;
      final wage = b.staff.dList('wagePerSecByStars')[0];
      final p = eco.computePayment(finished(s, elapsed), s);
      expect(
        p.fuelCost,
        ((truck.fuelPerSec + exc.fuelPerSec) * elapsed).round(),
      );
      expect(
        p.rentCost,
        (exc.rentPerSec * elapsed).round(),
      ); // yalnızca kiralık
      expect(p.wageCost, (2 * wage * elapsed).round());
      expect(p.dumpCost, (pay.d('dumpCostPerM3') * 500).round());
      expect(p.leaseDeduction, 0);
      expect(
        p.net,
        p.gross +
            p.timeAdjustment -
            p.fuelCost -
            p.wageCost -
            p.rentCost -
            p.dumpCost,
      );
      expect(p.expenses, p.fuelCost + p.wageCost + p.rentCost + p.dumpCost);
    });

    test('bonusCash net\'e dahil değil, yalnızca gösterilir', () {
      final j = finished(s, 50);
      final a = eco.computePayment(j, s);
      final c = eco.computePayment(j.copyWith(bonusCash: 9999), s);
      expect(c.bonusCash, 9999);
      expect(c.net, a.net);
    });
  });

  group('leasing kesintisi', () {
    final base = freshState(b);
    final frac = b.lease.d('deductionFraction');

    GameState withDebt(int debt) => base.copyWith(
      vehicles: [
        base.vehicles.first.copyWith(leaseRemaining: debt),
        ...base.vehicles.skip(1),
      ],
    );

    test('brütün deductionFraction kadarı kesilir', () {
      final s = withDebt(10000000);
      final p = eco.computePayment(finished(s, 50), s);
      expect(p.leaseDeduction, (price * frac).round());
      final noDebt = eco.computePayment(finished(base, 50), base);
      expect(p.net, noDebt.net - p.leaseDeduction);
    });

    test('kalan borçla sınırlı', () {
      final s = withDebt(1234);
      final p = eco.computePayment(finished(s, 50), s);
      expect(p.leaseDeduction, 1234);
    });

    test('net eksiye düşmez (kesinti net kadar)', () {
      final s = withDebt(10000000);
      // Sözleşme bedeli giderlerin hemen üstünde: kesinti tam olsa net eksiye düşerdi.
      final base = eco.computePayment(finished(s, 50), s);
      // gross + zaman ayarı − gider = 5000 olacak bedel (zaman ayarı bedelle orantılı).
      final f = base.timeAdjustment / base.gross;
      final price = ((base.expenses + 5000) / (1 + f)).round();
      final cheap = finished(s, 50).copyWith(contractPrice: price);
      final p = eco.computePayment(cheap, s);
      expect(p.net, greaterThanOrEqualTo(0));
      expect(p.leaseDeduction, lessThan((price * frac).round()));
    });
  });
}
