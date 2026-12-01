// Ajan 1 — ekonomi motoru. Sözleşme: core/contracts/economy.dart.
//
// Saf hesaplar: durum değiştirilmez. Tüm oyun sayıları balance.json'dan gelir.
// estimateCost ve computePayment AYNI gider formülünü (_costs) kullanır (CONTRACTS §3.4).
import 'dart:math' as math;

import '../config/balance.dart';
import '../config/city.dart';
import '../contracts/economy.dart';
import '../models/models.dart';

/// Gider kalemleri (₺, pozitif). estimateCost ve computePayment ortak kullanır.
class CostItems {
  const CostItems({
    required this.fuel,
    required this.wage,
    required this.rent,
    required this.dump,
  });

  final int fuel;
  final int wage;
  final int rent;
  final int dump;

  int get total => fuel + wage + rent + dump;
}

class DefaultEconomy implements Economy {
  /// [city] null ise (testler) ilçe çarpanı 1, döküm uzaklığı 0, dar sokak yok.
  DefaultEconomy(this.balance, {this.city});

  final BalanceConfig balance;
  final CityConfig? city;

  static const _roleHaul = 'haul';
  static const _roleDig = 'dig';

  // ── Yardımcılar ────────────────────────────────────────────────

  Staff? _crewOf(Vehicle v, GameState state) =>
      v.staffId == null ? null : state.staffById(v.staffId!);

  double _starSpeed(Staff s) {
    final speeds = balance.staff.dList('speedByStars');
    return speeds[(s.stars - 1).clamp(0, speeds.length - 1)];
  }

  double _starWage(Staff s) {
    final wages = balance.staff.dList('wagePerSecByStars');
    return wages[(s.stars - 1).clamp(0, wages.length - 1)];
  }

  double _upgradeMult(Vehicle v) =>
      1 + balance.upgrades.d('statBonusPerLevel') * (v.level - 1);

  /// Aracın eleman + yükseltme çarpanı. Elemansız araç 0 döner (çalışmaz).
  double _workMult(Vehicle v, GameState state) {
    final crew = _crewOf(v, state);
    if (crew == null) return 0;
    return _starSpeed(crew) * _upgradeMult(v);
  }

  double _haulRate(Vehicle v, GameState state) =>
      balance.vehicles[v.type]!.haulM3PerSec * _workMult(v, state);

  double _digRate(Vehicle v, GameState state) =>
      balance.vehicles[v.type]!.digM3PerSec * _workMult(v, state);

  /// Muhasebeci gider indirimi (0 = sahip değil).
  double _expenseCut(GameState state) {
    final card = state.manager(ManagerType.accountant);
    if (!card.owned) return 0;
    final cuts = balance.managers.sub('accountant').dList('expenseCutByLevel');
    return cuts[(card.level - 1).clamp(0, cuts.length - 1)];
  }

  /// Lojistik Şefi taşıma artışı (0 = sahip değil).
  double _logisticsBoost(GameState state) {
    final card = state.manager(ManagerType.logisticsChief);
    if (!card.owned) return 0;
    final boosts = balance.managers
        .sub('logisticsChief')
        .dList('haulBoostByLevel');
    return boosts[(card.level - 1).clamp(0, boosts.length - 1)];
  }

  /// Bir araç kümesinin dokunmadan kazı hızı (yağmur hariç), m³/sn.
  double fleetRate(List<Vehicle> vehicles, GameState state) {
    var dig = 0.0;
    var haul = 0.0;
    var haulBoost = 0.0;
    var siteBoost = 0.0;
    for (final v in vehicles) {
      final spec = balance.vehicles[v.type]!;
      if (_crewOf(v, state) == null) continue;
      dig += _digRate(v, state);
      haul += _haulRate(v, state);
      haulBoost += spec.haulBoost;
      siteBoost += spec.siteBoost;
    }
    haul *= 1 + haulBoost + _logisticsBoost(state);
    // Holding yatırımları (kalıcı): kazı ve taşıma hızı.
    dig *= 1 + perkEffect(HoldingPerk.digSpeed, state);
    haul *= 1 + perkEffect(HoldingPerk.haulSpeed, state);
    return math.min(dig, haul) * (1 + siteBoost);
  }

  /// Bir araç kümesinin saniyelik gider kalemleri (indirim öncesi): yakıt, maaş, kira.
  ({double fuel, double wage, double rent}) _perSec(
    List<Vehicle> vehicles,
    GameState state,
  ) {
    var fuel = 0.0;
    var wage = 0.0;
    var rent = 0.0;
    for (final v in vehicles) {
      final spec = balance.vehicles[v.type]!;
      fuel += spec.fuelPerSec;
      if (v.rented) rent += spec.rentPerSec;
      final crew = _crewOf(v, state);
      if (crew != null) wage += _starWage(crew);
    }
    return (fuel: fuel, wage: wage, rent: rent);
  }

  District? _district(String districtId) => city?.byId(districtId);

  /// İlçenin döküm sahasına uzaklığı (km); bilinmeyen ilçe / şehir verisi yoksa 0.
  double dumpKmOf(String districtId) => _district(districtId)?.dumpKm ?? 0;

  /// Dar sokaklı ilçe mi (tır giremez).
  bool narrowStreets(String districtId) =>
      _district(districtId)?.narrowStreets ?? false;

  /// m³ başına döküm bedeli: dumpCostPerM3 + dumpCostPerKmPerM3 × ilçe döküm km.
  /// Döküm sahası sahibinin döküm gideri yoktur.
  double dumpCostPerM3For(String districtId, GameState state) {
    if (state.dumpSiteOwned) return 0;
    final pay = balance.payment;
    return pay.d('dumpCostPerM3') +
        pay.d('dumpCostPerKmPerM3') * dumpKmOf(districtId);
  }

  /// Ortak gider formülü: (yakıt + maaş + kira)/sn × süre + döküm × m³,
  /// her kalem muhasebeci indirimiyle. Döküm bedeli ilçenin döküm uzaklığını içerir.
  CostItems costsFor(
    List<Vehicle> vehicles,
    double durationSec,
    double volumeM3,
    GameState state, {
    String? districtId,
  }) {
    final keep = 1 - _expenseCut(state);
    final p = _perSec(vehicles, state);
    final dumpPerM3 = districtId == null
        ? (state.dumpSiteOwned ? 0.0 : balance.payment.d('dumpCostPerM3'))
        : dumpCostPerM3For(districtId, state);
    return CostItems(
      fuel: (p.fuel * durationSec * keep).round(),
      wage: (p.wage * durationSec * keep).round(),
      rent: (p.rent * durationSec * keep).round(),
      dump: (dumpPerM3 * volumeM3 * keep).round(),
    );
  }

  List<Vehicle> _jobVehicles(Job job, GameState state) => [
    for (final id in job.vehicleIds) ?state.vehicleById(id),
  ];

  // ── Economy ────────────────────────────────────────────────────

  @override
  double autoDigRate(Job job, GameState state) {
    final rate =
        fleetRate(_jobVehicles(job, state), state) * soilSpeedMult(job.soil);
    final slowUntil = job.slowUntilSec;
    if (slowUntil != null && job.elapsedSec < slowUntil) {
      return rate * job.slowMult;
    }
    return rate;
  }

  @override
  double tapBucketM3(Job job, GameState state) => balance.site.d('tapBucketM3');

  @override
  double expensePerSec(Job job, GameState state) {
    final p = _perSec(_jobVehicles(job, state), state);
    return (p.fuel + p.wage + p.rent) * (1 - _expenseCut(state));
  }

  @override
  int estimateCost(Tender tender, GameState state) {
    var vehicles = pickVehiclesFor(tender, state);
    // Filo şu an meşgulse, araçlar boşalmış gibi tahmin et (gösterge yine anlamlı kalsın).
    if (vehicles.isEmpty) {
      vehicles = _pick(tender, state, requireIdle: false);
    }
    // autoDigRate ile aynı hız (zemin dahil); süre = hacim / hız (dokunmadan).
    final rate = fleetRate(vehicles, state) * soilSpeedMult(tender.soil);
    if (vehicles.isEmpty || rate <= 0) return tender.estimatedValue;
    final duration = tender.volumeM3 / rate;
    return costsFor(
      vehicles,
      duration,
      tender.volumeM3,
      state,
      districtId: tender.regionId,
    ).total;
  }

  @override
  double profitMargin(int bid, int estimatedCost) =>
      bid == 0 ? -1 : (bid - estimatedCost) / bid;

  @override
  ProfitLevel profitLevel(int bid, int estimatedCost) {
    final m = profitMargin(bid, estimatedCost);
    if (m >= balance.tender.d('profitGreenMinMargin')) {
      return ProfitLevel.profit;
    }
    if (m >= balance.tender.d('profitYellowMinMargin')) {
      return ProfitLevel.breakEven;
    }
    return ProfitLevel.loss;
  }

  @override
  PaymentBreakdown computePayment(Job job, GameState state) {
    final pay = balance.payment;

    final rush = job.rushDeadlineSec;
    final rushKept = rush != null && job.elapsedSec <= rush;
    final gross = (job.contractPrice * (rushKept ? job.paymentMult : 1))
        .round();

    // Erken bitiş: kalan süre oranıyla doğrusal prim; geç bitiş: sabit kesinti.
    final int timeAdjustment;
    if (job.elapsedSec <= job.durationSec && job.durationSec > 0) {
      final early = ((job.durationSec - job.elapsedSec) / job.durationSec)
          .clamp(0.0, 1.0);
      final minB = pay.d('earlyBonusMin');
      final maxB = pay.d('earlyBonusMax');
      timeAdjustment = (job.contractPrice * (minB + (maxB - minB) * early))
          .round();
    } else {
      timeAdjustment = -(job.contractPrice * pay.d('lateCut')).round();
    }

    final costs = costsFor(
      _jobVehicles(job, state),
      job.elapsedSec,
      job.volumeM3,
      state,
      districtId: job.regionId,
    );

    // Leasing: brütün sabit oranı, toplam kalan borçla ve eksiye düşürmeyecek kadarla sınırlı.
    final debt = state.vehicles.fold<int>(0, (a, v) => a + v.leaseRemaining);
    final beforeLease = gross + timeAdjustment - costs.total;
    final lease = debt <= 0
        ? 0
        : math.min(
            math.min(
              (gross * balance.lease.d('deductionFraction')).round(),
              debt,
            ),
            math.max(0, beforeLease),
          );

    return PaymentBreakdown(
      jobId: job.id,
      gross: gross,
      timeAdjustment: timeAdjustment,
      fuelCost: costs.fuel,
      wageCost: costs.wage,
      rentCost: costs.rent,
      dumpCost: costs.dump,
      leaseDeduction: lease,
      bonusCash: job.bonusCash,
    );
  }

  List<Vehicle> _pick(
    Tender tender,
    GameState state, {
    required bool requireIdle,
  }) {
    // Dar sokaklı ilçeye tır giremez.
    final noTir = narrowStreets(tender.regionId);
    final usable = [
      for (final v in state.vehicles)
        if ((!requireIdle || v.isIdle) &&
            _crewOf(v, state) != null &&
            !(noTir && v.type == VehicleType.tir))
          v,
    ];
    List<Vehicle> best(String role, double Function(Vehicle) rate) {
      final list = [
        for (final v in usable)
          if (balance.vehicles[v.type]!.role == role) v,
      ]..sort((a, b) => rate(b).compareTo(rate(a)));
      return list;
    }

    final haulers = best(_roleHaul, (v) => _haulRate(v, state));
    final diggers = best(_roleDig, (v) => _digRate(v, state));
    if (haulers.length < tender.minHaul || diggers.length < tender.minDig) {
      return const [];
    }
    return [...haulers.take(tender.minHaul), ...diggers.take(tender.minDig)];
  }

  @override
  List<Vehicle> pickVehiclesFor(Tender tender, GameState state) =>
      _pick(tender, state, requireIdle: true);

  @override
  bool canTake(Tender tender, GameState state) {
    final openSites = state.jobs
        .where((j) => j.status != JobStatus.paid)
        .length;
    if (openSites >= siteCapacity(state)) return false;
    return pickVehiclesFor(tender, state).isNotEmpty;
  }

  @override
  int companyLevelFor(double totalDugM3) {
    final thresholds = balance.company.dList('levelThresholdsM3');
    final reached = thresholds.where((t) => totalDugM3 >= t).length;
    return reached.clamp(1, thresholds.length);
  }

  @override
  int maxConcurrentSites(int level) {
    final sites = balance.company.iList('maxSitesByLevel');
    return sites[(level - 1).clamp(0, sites.length - 1)];
  }

  @override
  int playerRank(GameState state) {
    final mine = state.company.totalDugM3;
    return 1 + state.rivals.where((r) => r.totalDugM3 > mine).length;
  }

  // ── Aşama 2 eki ─────────────────────────────────────────────────

  BalanceSection get _dumpSite => balance.sideBusinesses.sub('dumpSite');
  BalanceSection get _quarry => balance.sideBusinesses.sub('quarry');

  @override
  int vehiclePrice(VehicleType type) => balance.vehicles[type]!.price;

  @override
  int leaseDownPayment(VehicleType type) =>
      (vehiclePrice(type) * balance.lease.d('downPaymentFraction')).round();

  @override
  int? upgradeCost(Vehicle vehicle) {
    final fractions = balance.upgrades.dList('costFractionOfPrice');
    final maxLevel = balance.upgrades.i('maxLevel');
    final idx = vehicle.level - 1;
    if (vehicle.level >= maxLevel || idx < 0 || idx >= fractions.length) {
      return null;
    }
    return (vehiclePrice(vehicle.type) * fractions[idx]).round();
  }

  @override
  int hireCost(int stars) {
    final costs = balance.staff.iList('hireCostByStars');
    return costs[(stars - 1).clamp(0, costs.length - 1)];
  }

  @override
  int? managerUpgradeCost(ManagerType type, GameState state) {
    final level = state.manager(type).level;
    final costs = balance.managers.sub(type.name).iList('costByLevel');
    final maxLevel = balance.managers.i('maxLevel');
    if (level < 0 || level >= maxLevel || level >= costs.length) return null;
    final discount = perkEffect(HoldingPerk.managerDiscount, state);
    return (costs[level] * (1 - discount.clamp(0.0, 1.0))).round();
  }

  @override
  int dumpSitePrice() => _dumpSite.i('price');

  @override
  int? quarryUpgradeCost(int currentLevel) {
    final costs = _quarry.iList('costByLevel');
    if (currentLevel < 0 || currentLevel >= costs.length) return null;
    return costs[currentLevel];
  }

  @override
  double passiveIncomePerSec(GameState state) {
    var income = 0.0;
    if (state.dumpSiteOwned) income += _dumpSite.d('passiveIncomePerSec');
    if (state.quarryLevel > 0) {
      final byLevel = _quarry.dList('incomePerSecByLevel');
      income += byLevel[(state.quarryLevel - 1).clamp(0, byLevel.length - 1)];
    }
    return income * (1 + perkEffect(HoldingPerk.passiveIncome, state));
  }

  @override
  bool contractorLicensed(GameState state) =>
      playerRank(state) <= balance.construction.i('licenseRank');

  // ── Aşama 5 eki (holding, adaylar) ─────────────────────────────

  BalanceSection get _prestige => balance.prestige;

  @override
  bool canPrestige(GameState state) =>
      state.company.level >= _prestige.i('minLevel') &&
      playerRank(state) <= _prestige.i('maxRank');

  /// İtibar = floor(prestige.reputationPerSqrtM3 × √(bu dönem kazılan m³)).
  /// Karekök: devir başına İtibar, rakipler her devirde güçlendikçe (dolayısıyla
  /// gereken hacim katlanarak büyüdükçe) yumuşak artar; yatırımlar hızla tükenmez.
  @override
  int reputationFor(GameState state) {
    final m3 = state.holding.runDugM3;
    if (m3 <= 0) return 0;
    return (_prestige.d('reputationPerSqrtM3') * math.sqrt(m3)).floor();
  }

  @override
  int? perkCost(HoldingPerk perk, int currentLevel) {
    final costs = balance.perks.sub(perk.name).iList('costByLevel');
    final maxLevel = balance.perks.i('maxLevel');
    if (currentLevel < 0 ||
        currentLevel >= maxLevel ||
        currentLevel >= costs.length) {
      return null;
    }
    return costs[currentLevel];
  }

  @override
  double perkEffect(HoldingPerk perk, GameState state) {
    final level = state.holding.perk(perk);
    if (level <= 0) return 0;
    final effects = balance.perks.sub(perk.name).dList('effectByLevel');
    if (effects.isEmpty) return 0;
    return effects[(level - 1).clamp(0, effects.length - 1)];
  }

  @override
  int candidateCount(GameState state) {
    final counts = balance.staff.iList('candidateCountByLevel');
    if (counts.isEmpty) return 0;
    return counts[(state.company.level - 1).clamp(0, counts.length - 1)];
  }

  // ── Aşama 6 eki (semtler, zemin, İtibar) ───────────────────────

  @override
  double districtPriceMult(String districtId) =>
      _district(districtId)?.priceMult ?? 1.0;

  @override
  double soilSpeedMult(SoilType soil) =>
      balance.soil.sub(soil.name).d('speedMult');

  @override
  double soilPriceMult(SoilType soil) =>
      balance.soil.sub(soil.name).d('priceMult');

  /// İtibar = kademe tabanı × ilçe fiyat çarpanı ^ districtPriceExponent;
  /// süresinde (elapsed ≤ süre) biterse × (1 + earlyFinishBonus), geç biterse
  /// × lateFinishMult. En az 1. İnşaat temel kazısı İtibar vermez (0).
  @override
  int reputationForJob(Job job, GameState state) {
    if (job.constructionId != null) return 0;
    final r = balance.reputation;
    final byTier = r.dList('perJobByTier');
    if (byTier.isEmpty) return 0;
    var rep =
        byTier[(job.tier - 1).clamp(0, byTier.length - 1)] *
        math
            .pow(districtPriceMult(job.regionId), r.d('districtPriceExponent'))
            .toDouble();
    if (job.elapsedSec <= job.durationSec) {
      rep *= 1 + r.d('earlyFinishBonus');
    } else {
      rep *= r.d('lateFinishMult');
    }
    return math.max(1, rep.round());
  }

  /// Başlangıç ilçeleri (branches.homeDistricts) bedava; sonrası
  /// base × growth ^ (açık ilçe − homeDistricts).
  int _branchCost(GameState state, String base, String growth) {
    final b = balance.branches;
    final extra = math.max(
      0,
      state.company.unlockedRegionIds.length - b.i('homeDistricts'),
    );
    return (b.d(base) * math.pow(b.d(growth), extra)).round();
  }

  @override
  int branchCashCost(GameState state) =>
      _branchCost(state, 'cashCostBase', 'cashCostGrowth');

  @override
  int branchReputationCost(GameState state) =>
      _branchCost(state, 'reputationCostBase', 'reputationCostGrowth');

  // ── Aşama 7 eki (Bölüm 16) ──────────────────────────────────────

  /// Listeden seviyeye (1'den) göre değer; liste dışı seviyeler uca kırpılır.
  static T _byLevel<T>(List<T> list, int level) =>
      list[(level - 1).clamp(0, list.length - 1)];

  /// Ofis/garaj için bir sonraki seviyenin bedeli (costByLevel[level − 1]); azamide null.
  static int? _nextLevelCost(BalanceSection section, int level) {
    final costs = section.iList('costByLevel');
    final idx = level - 1;
    if (level >= section.i('maxLevel') || idx < 0 || idx >= costs.length) {
      return null;
    }
    return costs[idx];
  }

  @override
  int siteCapacity(GameState state) =>
      _byLevel(balance.office.iList('maxSitesByLevel'), state.officeLevel);

  @override
  int vehicleCapacity(GameState state) =>
      _byLevel(balance.garage.iList('maxVehiclesByLevel'), state.garageLevel);

  @override
  int staffCapacity(GameState state) =>
      _byLevel(balance.office.iList('maxStaffByLevel'), state.officeLevel);

  @override
  int? officeUpgradeCost(GameState state) =>
      _nextLevelCost(balance.office, state.officeLevel);

  @override
  int? garageUpgradeCost(GameState state) =>
      _nextLevelCost(balance.garage, state.garageLevel);

  /// Sınıf (company.level) L'den L+1'e: levelThresholdsM3[L], levelTurnover[L],
  /// levelReputation[L] üçü birlikte (stats.totalEarned, holding.reputationEarned).
  @override
  ({double dugM3, int turnover, int reputation})? nextClassRequirements(
    GameState state,
  ) {
    final c = balance.company;
    final m3 = c.dList('levelThresholdsM3');
    final turnover = c.iList('levelTurnover');
    final rep = c.iList('levelReputation');
    final idx = state.company.level;
    if (idx < 0 ||
        idx >= m3.length ||
        idx >= turnover.length ||
        idx >= rep.length) {
      return null;
    }
    return (dugM3: m3[idx], turnover: turnover[idx], reputation: rep[idx]);
  }

  /// balance.json → projects.types[] içinde [id]; yoksa null.
  BalanceSection? projectType(String? id) {
    if (id == null) return null;
    return balance.projects
        .subList('types')
        .where((t) => t.s('id') == id)
        .firstOrNull;
  }

  /// Aşamanın [bedel oranı, süre sn] çifti; bedelsiz/süresiz aşamada null.
  List<double>? projectPhaseSpec(String? buildingTypeId, ConstructionPhase p) {
    final type = projectType(buildingTypeId);
    if (type == null) return null;
    final phases = type.sub('phases');
    if (!phases.has(p.name)) return null;
    return phases.dList(p.name);
  }

  @override
  int projectLandCost(String buildingTypeId, String districtId) {
    final type = projectType(buildingTypeId);
    if (type == null) return 0;
    return (type.d('landPerUnit') *
            type.i('units') *
            districtPriceMult(districtId))
        .round();
  }

  @override
  int projectPhaseCost(ConstructionProject project, ConstructionPhase phase) {
    final type = projectType(project.buildingType);
    final spec = projectPhaseSpec(project.buildingType, phase);
    if (type == null || spec == null || spec.isEmpty) return 0;
    return (type.d('unitPrice') *
            project.unitsTotal *
            spec.first *
            districtPriceMult(project.districtId ?? ''))
        .round();
  }

  @override
  int projectUnitPrice(ConstructionProject project) {
    final type = projectType(project.buildingType);
    if (type == null) return 0;
    return (type.d('unitPrice') * districtPriceMult(project.districtId ?? ''))
        .round();
  }

  @override
  bool projectTypeUnlocked(String buildingTypeId, GameState state) {
    final type = projectType(buildingTypeId);
    return type != null && type.i('unlockLevel') <= state.company.level;
  }

  // ── Aşama 8 eki — TODO(Ajan1) ───────────────────────────────────

  @override
  int surveyCost(GameState state, String districtId) {
    final cfg = balance.survey;
    final inside = state.company.unlockedRegionIds.contains(districtId);
    return (cfg.d('cost') * (inside ? 1 : cfg.d('outsideMult'))).round();
  }
}
