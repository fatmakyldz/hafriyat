// Ajan 3 — şans kartları (Bölüm 3.3). Saf kurallar: hangi işte kart çıkar, hangi
// ilerlemede, hangi kart, her kartın etkisi ve parası (test/site/chance_cards_test.dart).
// Hiçbir kart cezalandırmaz: kasadan para düşmez; her etkiyi oyuncu seçer.
import 'dart:math' as math;

import '../../core/core.dart';

/// Altı kart. Adları balance.json "chanceCards" alt bölümleriyle aynıdır.
enum ChanceCardType { extraWork, rushBonus, fillBuyer, rockVein, rain, scrap }

/// Bir işin kart planı: kimlikten türetilir, yeniden açılışta aynı kalır.
class ChancePlan {
  const ChancePlan({
    required this.hasCard,
    required this.triggerProgress,
    required this.pickRoll,
    required this.cashRoll,
  });

  /// Bu işte kart çıkacak mı (probabilityPerJob).
  final bool hasCard;

  /// Kartın çıkacağı ilerleme (triggerProgressMin..Max).
  final double triggerProgress;

  /// Kart seçimi için [0,1) zar (uygun kartlar arasında ağırlıklı).
  final double pickRoll;

  /// Hurda nakdi için [0,1) zar.
  final double cashRoll;

  /// Kart şimdi açılmalı mı?
  bool isDue(Job job) =>
      hasCard &&
      !job.chanceCardShown &&
      job.status == JobStatus.active &&
      job.progress >= triggerProgress;
}

class ChanceCardRules {
  const ChanceCardRules({
    required this.probabilityPerJob,
    required this.triggerProgressMin,
    required this.triggerProgressMax,
    required this.weights,
    required this.extraWorkVolumeFraction,
    required this.rushWindowSec,
    required this.rushPaymentMult,
    required this.rushMaxAutoTimeFactor,
    required this.fillCashPerM3,
    required this.rockBreakerCostMin,
    required this.rockValueMin,
    required this.rockBreakerCostFraction,
    required this.rockValueFraction,
    required this.rainSlowMult,
    required this.rainDurationSec,
    required this.scrapCashMin,
    required this.scrapCashMax,
    required this.scrapCashMinFraction,
    required this.scrapCashMaxFraction,
  });

  factory ChanceCardRules.fromBalance(BalanceConfig balance) {
    final c = balance.chanceCards;
    final extra = c.sub('extraWork');
    final rush = c.sub('rushBonus');
    final fill = c.sub('fillBuyer');
    final rock = c.sub('rockVein');
    final rain = c.sub('rain');
    final scrap = c.sub('scrap');
    return ChanceCardRules(
      probabilityPerJob: c.d('probabilityPerJob'),
      triggerProgressMin: c.d('triggerProgressMin'),
      triggerProgressMax: c.d('triggerProgressMax'),
      weights: {
        for (final t in ChanceCardType.values) t: c.sub(t.name).d('weight'),
      },
      extraWorkVolumeFraction: extra.d('volumeFraction'),
      rushWindowSec: rush.d('windowSec'),
      rushPaymentMult: rush.d('paymentMult'),
      rushMaxAutoTimeFactor: rush.d('maxAutoTimeFactor'),
      fillCashPerM3: fill.d('cashPerM3'),
      rockBreakerCostMin: rock.i('breakerCost'),
      rockValueMin: rock.i('rockValue'),
      rockBreakerCostFraction: rock.d('breakerCostContractFraction'),
      rockValueFraction: rock.d('rockValueContractFraction'),
      rainSlowMult: rain.d('slowMult'),
      rainDurationSec: rain.d('durationSec'),
      scrapCashMin: scrap.i('cashMin'),
      scrapCashMax: scrap.i('cashMax'),
      scrapCashMinFraction: scrap.d('cashMinContractFraction'),
      scrapCashMaxFraction: scrap.d('cashMaxContractFraction'),
    );
  }

  final double probabilityPerJob;
  final double triggerProgressMin;
  final double triggerProgressMax;
  final Map<ChanceCardType, double> weights;
  final double extraWorkVolumeFraction;
  final double rushWindowSec;
  final double rushPaymentMult;

  /// Acele primi yalnızca kalan iş dokunmadan bu kadar pencerede bitebiliyorsa çıkar
  /// (kalan sn ≤ windowSec × bu). Yetişilemeyecek kart göstermeyiz.
  final double rushMaxAutoTimeFactor;
  final double fillCashPerM3;

  /// Kaya damarı ve hurda tutarları işin sözleşme bedeliyle ölçeklenir
  /// (bedel × *Fraction); sabit tutarlar alt sınırdır (küçük işlerde de anlamlı kalsın).
  final int rockBreakerCostMin;
  final int rockValueMin;
  final double rockBreakerCostFraction;
  final double rockValueFraction;
  final double rainSlowMult;
  final double rainDurationSec;
  final int scrapCashMin;
  final int scrapCashMax;
  final double scrapCashMinFraction;
  final double scrapCashMaxFraction;

  // ── Plan ve seçim ──────────────────────────────────────────────

  /// İş kimliğinden belirlenimci plan (uygulama kapatılıp açılsa da aynı).
  ChancePlan planFor(String jobId) => planFrom(math.Random(stableSeed(jobId)));

  ChancePlan planFrom(math.Random rng) {
    final has = rng.nextDouble() < probabilityPerJob;
    final lo = math.min(triggerProgressMin, triggerProgressMax);
    final hi = math.max(triggerProgressMin, triggerProgressMax);
    return ChancePlan(
      hasCard: has,
      triggerProgress: lo + (hi - lo) * rng.nextDouble(),
      pickRoll: rng.nextDouble(),
      cashRoll: rng.nextDouble(),
    );
  }

  /// Bu iş için şu an gösterilebilir mi? [autoDigRate] m³/sn (economy.autoDigRate).
  bool isEligible(ChanceCardType type, Job job, double autoDigRate) {
    if ((weights[type] ?? 0) <= 0) return false;
    // Müteahhitlik temel kazısı hakediş ödemez: yalnızca nakit kartları anlamlı.
    final construction = job.constructionId != null;
    return switch (type) {
      ChanceCardType.extraWork => !construction && extraWorkVolumeFraction > 0,
      ChanceCardType.rushBonus =>
        !construction &&
            job.rushDeadlineSec == null &&
            rushPaymentMult > 1 &&
            autoDigRate > 0 &&
            job.remainingM3 / autoDigRate <=
                rushWindowSec * rushMaxAutoTimeFactor,
      ChanceCardType.fillBuyer => fillBuyerCash(job) > 0,
      ChanceCardType.rockVein => rockVeinNet(job) > 0,
      ChanceCardType.rain => !construction && job.slowUntilSec == null,
      ChanceCardType.scrap => scrapCash(job, 1) > 0,
    };
  }

  /// Uygun kartlar arasından ağırlıklı seçim; hiçbiri uygun değilse null.
  ChanceCardType? pick(double roll, Job job, double autoDigRate) {
    final eligible = [
      for (final t in ChanceCardType.values)
        if (isEligible(t, job, autoDigRate)) t,
    ];
    if (eligible.isEmpty) return null;
    final total = eligible.fold<double>(0, (a, t) => a + weights[t]!);
    var x = roll.clamp(0.0, 1.0) * total;
    for (final t in eligible) {
      x -= weights[t]!;
      if (x < 0) return t;
    }
    return eligible.last;
  }

  // ── Etkiler ve para ────────────────────────────────────────────

  /// Ek iş: eklenen hacim (m³).
  double extraWorkAddedM3(Job job) => job.volumeM3 * extraWorkVolumeFraction;

  /// Ek iş: sözleşmeye eklenen bedel — aynı birim fiyat (bedel/hacim × eklenen hacim).
  int extraWorkAddedPrice(Job job) =>
      (job.contractPrice * extraWorkVolumeFraction).round();

  /// Ek iş kabul edildi (modifyJob: volumeM3 + contractPrice).
  Job applyExtraWork(Job job) => job.copyWith(
    volumeM3: job.volumeM3 + extraWorkAddedM3(job),
    contractPrice: job.contractPrice + extraWorkAddedPrice(job),
  );

  /// Acele primi kabul edildi: şu andan itibaren windowSec içinde biterse paymentMult.
  Job applyRush(Job job) => job.copyWith(
    rushDeadlineSec: () => job.elapsedSec + rushWindowSec,
    paymentMult: rushPaymentMult,
  );

  /// Yağmur, branda çekilmedi: durationSec boyunca slowMult.
  Job applyRainSlow(Job job) => job.copyWith(
    slowUntilSec: () => job.elapsedSec + rainDurationSec,
    slowMult: rainSlowMult,
  );

  /// Dolgu alıcısı: cashPerM3 × işin toplam hacmi.
  int fillBuyerCash(Job job) => (fillCashPerM3 * job.volumeM3).round();

  /// Kaya damarı kırıcı ücreti: max(breakerCost, bedel × breakerCostContractFraction).
  int rockBreakerCost(Job job) =>
      _scaled(rockBreakerCostMin, job.contractPrice, rockBreakerCostFraction);

  /// Kayanın satış değeri: max(rockValue, bedel × rockValueContractFraction).
  int rockValue(Job job) =>
      _scaled(rockValueMin, job.contractPrice, rockValueFraction);

  /// Kaya damarı: kayanın değeri − kırıcı ücreti; kasaya tek pozitif tutar girer.
  int rockVeinNet(Job job) =>
      math.max(0, rockValue(job) - rockBreakerCost(job));

  /// Hurda: [roll] ∈ [0,1) → alt..üst; alt = max(cashMin, bedel × cashMinContractFraction),
  /// üst = max(cashMax, bedel × cashMaxContractFraction).
  int scrapCash(Job job, double roll) {
    final a = _scaled(scrapCashMin, job.contractPrice, scrapCashMinFraction);
    final b = _scaled(scrapCashMax, job.contractPrice, scrapCashMaxFraction);
    final lo = math.min(a, b), hi = math.max(a, b);
    return lo + ((hi - lo) * roll.clamp(0.0, 1.0)).round();
  }

  /// max(alt sınır, bedel × oran).
  static int _scaled(int floor, int contractPrice, double fraction) =>
      math.max(floor, (contractPrice * fraction).round());

  /// Yağmur yavaşlaması, yüzde (ör. 20).
  int get rainSlowPercent => ((1 - rainSlowMult) * 100).round();
}

/// Dart'ın String.hashCode'u çalıştırmalar arası garanti değil: FNV-1a (32 bit).
int stableSeed(String s) {
  const prime = 0x01000193;
  var h = 0x811c9dc5;
  for (final c in s.codeUnits) {
    h ^= c;
    h = (h * prime) & 0xFFFFFFFF;
  }
  return h;
}
