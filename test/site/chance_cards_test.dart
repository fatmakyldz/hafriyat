import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/site/chance/chance_cards.dart';

const _job = Job(
  id: 'job_7',
  tier: 1,
  regionId: 'kartal',
  volumeM3: 500,
  dugM3: 200,
  elapsedSec: 30,
  contractPrice: 200000,
  durationSec: 90,
  vehicleIds: ['v1', 'v2'],
);

void main() {
  final balance = BalanceConfig.fromJsonString(
    File(BalanceConfig.assetPath).readAsStringSync(),
  );
  final rules = ChanceCardRules.fromBalance(balance);
  final c = balance.chanceCards;

  group('para hesapları', () {
    test('ek iş: +volumeFraction hacim, aynı birim fiyat', () {
      final f = c.sub('extraWork').d('volumeFraction');
      final j = rules.applyExtraWork(_job);
      expect(j.volumeM3, closeTo(_job.volumeM3 * (1 + f), 1e-9));
      expect(j.contractPrice, (_job.contractPrice * (1 + f)).round());
      // Birim fiyat değişmez.
      expect(
        j.contractPrice / j.volumeM3,
        closeTo(_job.contractPrice / _job.volumeM3, 1e-6),
      );
      expect(j.dugM3, _job.dugM3);
      expect(j.elapsedSec, _job.elapsedSec);
    });

    test('ek iş örnek: 500 m³ / 200.000 ₺, %40 → 700 m³ / 280.000 ₺', () {
      final r = ChanceCardRules.fromBalance(balance);
      final custom = ChanceCardRules(
        probabilityPerJob: r.probabilityPerJob,
        triggerProgressMin: r.triggerProgressMin,
        triggerProgressMax: r.triggerProgressMax,
        weights: r.weights,
        extraWorkVolumeFraction: 0.4,
        rushWindowSec: r.rushWindowSec,
        rushPaymentMult: r.rushPaymentMult,
        rushMaxAutoTimeFactor: r.rushMaxAutoTimeFactor,
        fillCashPerM3: r.fillCashPerM3,
        rockBreakerCostMin: r.rockBreakerCostMin,
        rockValueMin: r.rockValueMin,
        rockBreakerCostFraction: r.rockBreakerCostFraction,
        rockValueFraction: r.rockValueFraction,
        rainSlowMult: r.rainSlowMult,
        rainDurationSec: r.rainDurationSec,
        scrapCashMin: r.scrapCashMin,
        scrapCashMax: r.scrapCashMax,
        scrapCashMinFraction: r.scrapCashMinFraction,
        scrapCashMaxFraction: r.scrapCashMaxFraction,
      );
      final j = custom.applyExtraWork(_job);
      expect(j.volumeM3, closeTo(700, 1e-9));
      expect(j.contractPrice, 280000);
      expect(custom.extraWorkAddedPrice(_job), 80000);
    });

    test('dolgu alıcısı: cashPerM3 × toplam hacim', () {
      expect(
        rules.fillBuyerCash(_job),
        (c.sub('fillBuyer').d('cashPerM3') * _job.volumeM3).round(),
      );
    });

    // Büyük kademe işi: sözleşme bedeli alt sınırların çok üstünde.
    final big = _job.copyWith(volumeM3: 250000, contractPrice: 80000000);

    test('kaya damarı küçük işte: sabit tutarlar alt sınır', () {
      final rock = c.sub('rockVein');
      // 200.000 ₺'lik işte oranlı tutarlar alt sınırın altında kalır.
      expect(
        _job.contractPrice * rock.d('rockValueContractFraction'),
        lessThan(rock.i('rockValue')),
      );
      expect(rules.rockValue(_job), rock.i('rockValue'));
      expect(rules.rockBreakerCost(_job), rock.i('breakerCost'));
      expect(
        rules.rockVeinNet(_job),
        rock.i('rockValue') - rock.i('breakerCost'),
      );
      expect(rules.rockVeinNet(_job), greaterThan(0));
    });

    test('kaya damarı büyük işte: sözleşme bedeliyle ölçeklenir', () {
      final rock = c.sub('rockVein');
      final value = (big.contractPrice * rock.d('rockValueContractFraction'))
          .round();
      final cost = (big.contractPrice * rock.d('breakerCostContractFraction'))
          .round();
      expect(rules.rockValue(big), value);
      expect(rules.rockBreakerCost(big), cost);
      expect(rules.rockVeinNet(big), value - cost);
      expect(rules.rockVeinNet(big), greaterThan(rules.rockVeinNet(_job)));
    });

    test('kaya damarı neti bedelle hiç azalmaz, asla negatif değil', () {
      var prev = 0;
      for (var p = 0; p <= 2000000; p += 10000) {
        final net = rules.rockVeinNet(_job.copyWith(contractPrice: p));
        expect(net, greaterThanOrEqualTo(prev), reason: 'bedel $p');
        prev = net;
      }
      expect(prev, greaterThan(0));
    });

    test('hurda küçük işte: cashMin..cashMax', () {
      final s = c.sub('scrap');
      expect(rules.scrapCash(_job, 0), s.i('cashMin'));
      expect(rules.scrapCash(_job, 1), s.i('cashMax'));
      final rng = math.Random(3);
      for (var i = 0; i < 500; i++) {
        expect(
          rules.scrapCash(_job, rng.nextDouble()),
          inInclusiveRange(s.i('cashMin'), s.i('cashMax')),
        );
      }
    });

    test('hurda büyük işte: bedel × oran aralığı', () {
      final s = c.sub('scrap');
      final lo = (big.contractPrice * s.d('cashMinContractFraction')).round();
      final hi = (big.contractPrice * s.d('cashMaxContractFraction')).round();
      expect(lo, greaterThan(s.i('cashMin')));
      expect(rules.scrapCash(big, 0), lo);
      expect(rules.scrapCash(big, 1), hi);
      expect(rules.scrapCash(big, 0.5), inInclusiveRange(lo, hi));
    });

    test('acele primi: şu andan windowSec sonrası, paymentMult', () {
      final j = rules.applyRush(_job);
      expect(
        j.rushDeadlineSec,
        _job.elapsedSec + c.sub('rushBonus').d('windowSec'),
      );
      expect(j.paymentMult, c.sub('rushBonus').d('paymentMult'));
    });

    test('yağmur (branda yok): durationSec boyunca slowMult', () {
      final j = rules.applyRainSlow(_job);
      expect(j.slowUntilSec, _job.elapsedSec + c.sub('rain').d('durationSec'));
      expect(j.slowMult, c.sub('rain').d('slowMult'));
      expect(rules.rainSlowPercent, 20);
    });
  });

  group('tetik ve seçim', () {
    test('plan kimlikten belirlenimci', () {
      final a = rules.planFor('job_42');
      final b = rules.planFor('job_42');
      expect(a.hasCard, b.hasCard);
      expect(a.triggerProgress, b.triggerProgress);
      expect(a.pickRoll, b.pickRoll);
    });

    test('kart olasılığı probabilityPerJob\'a yakın, tetik aralıkta', () {
      const n = 20000;
      var cards = 0;
      for (var i = 0; i < n; i++) {
        final p = rules.planFor('job_$i');
        if (p.hasCard) cards++;
        expect(
          p.triggerProgress,
          inInclusiveRange(rules.triggerProgressMin, rules.triggerProgressMax),
        );
      }
      expect(cards / n, closeTo(rules.probabilityPerJob, 0.015));
    });

    test('isDue: ilerleme, aktiflik ve "gösterildi" bayrağı', () {
      const plan = ChancePlan(
        hasCard: true,
        triggerProgress: 0.3,
        pickRoll: 0.5,
        cashRoll: 0.5,
      );
      expect(plan.isDue(_job.copyWith(dugM3: 100)), isFalse); // 0.2
      expect(plan.isDue(_job.copyWith(dugM3: 150)), isTrue); // 0.3
      expect(plan.isDue(_job.copyWith(chanceCardShown: true)), isFalse);
      expect(plan.isDue(_job.copyWith(status: JobStatus.finished)), isFalse);
      const none = ChancePlan(
        hasCard: false,
        triggerProgress: 0.3,
        pickRoll: 0.5,
        cashRoll: 0.5,
      );
      expect(none.isDue(_job), isFalse);
    });

    test('eşit ağırlıkta her kart seçilebilir, dağılım düzgün', () {
      // Hızlı iş: acele primi de uygun.
      const rate = 100.0;
      final counts = <ChanceCardType, int>{};
      const n = 6000;
      for (var i = 0; i < n; i++) {
        final t = rules.pick((i + 0.5) / n, _job, rate)!;
        counts[t] = (counts[t] ?? 0) + 1;
      }
      expect(counts.keys.toSet(), ChanceCardType.values.toSet());
      for (final v in counts.values) {
        expect(v / n, closeTo(1 / ChanceCardType.values.length, 0.01));
      }
    });

    test('yetişilemeyecek acele primi gösterilmez', () {
      // Kalan 300 m³, 1 m³/sn → 300 sn > windowSec × factor.
      expect(rules.isEligible(ChanceCardType.rushBonus, _job, 1), isFalse);
      expect(rules.isEligible(ChanceCardType.rushBonus, _job, 100), isTrue);
      for (var i = 0; i < 100; i++) {
        expect(rules.pick(i / 100, _job, 1), isNot(ChanceCardType.rushBonus));
      }
    });

    test('ikinci kez acele/yağmur verilmez', () {
      final rushed = rules.applyRush(_job);
      expect(rules.isEligible(ChanceCardType.rushBonus, rushed, 100), isFalse);
      final rained = rules.applyRainSlow(_job);
      expect(rules.isEligible(ChanceCardType.rain, rained, 100), isFalse);
    });

    test('stableSeed sabittir', () {
      expect(stableSeed(''), 0x811c9dc5);
      expect(stableSeed('a'), 0xe40c292c);
    });
  });
}
