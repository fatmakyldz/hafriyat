// Ajan 2 — testler için küçük sahte Economy ve durum. Gerçek motor (Ajan 1) paralel yazılıyor.
import 'dart:io';

import 'package:hafriyat_patronu/core/core.dart';

BalanceConfig loadBalance() => BalanceConfig.fromJsonString(
  File('assets/config/balance.json').readAsStringSync(),
);

CityConfig loadCity() =>
    CityConfig.fromJsonString(File(CityConfig.assetPath).readAsStringSync());

List<ClientName> loadClientNames() =>
    ClientNames.fromJsonString(File(ClientNames.assetPath).readAsStringSync());

/// profitMargin / profitLevel sözleşmedeki tanımla (economy.dart) aynı;
/// eşikler balance.tender.profitGreenMinMargin / profitYellowMinMargin.
class FakeEconomy implements Economy {
  // Aşama 2 eki: ihale testlerinde kullanılmaz.
  @override
  int vehiclePrice(VehicleType type) => throw UnimplementedError();
  @override
  int leaseDownPayment(VehicleType type) => throw UnimplementedError();
  @override
  int? upgradeCost(Vehicle vehicle) => throw UnimplementedError();
  @override
  int hireCost(int stars) => throw UnimplementedError();
  @override
  int? managerUpgradeCost(ManagerType type, GameState state) =>
      throw UnimplementedError();
  @override
  int dumpSitePrice() => throw UnimplementedError();
  @override
  int? quarryUpgradeCost(int currentLevel) => throw UnimplementedError();
  @override
  double passiveIncomePerSec(GameState state) => throw UnimplementedError();
  @override
  bool contractorLicensed(GameState state) => throw UnimplementedError();
  @override
  bool canPrestige(GameState state) => throw UnimplementedError();
  @override
  int reputationFor(GameState state) => throw UnimplementedError();
  @override
  int? perkCost(HoldingPerk perk, int currentLevel) =>
      throw UnimplementedError();
  @override
  int candidateCount(GameState state) => throw UnimplementedError();

  /// İlçe / zemin fiyat çarpanları (verilmeyen 1).
  Map<String, double> districtMults = {};
  Map<SoilType, double> soilMults = {};
  @override
  double districtPriceMult(String districtId) => districtMults[districtId] ?? 1;
  @override
  double soilSpeedMult(SoilType soil) => 1;
  @override
  double soilPriceMult(SoilType soil) => soilMults[soil] ?? 1;
  @override
  int reputationForJob(Job job, GameState state) => throw UnimplementedError();
  @override
  int branchCashCost(GameState state) => throw UnimplementedError();
  @override
  int branchReputationCost(GameState state) => throw UnimplementedError();
  @override
  int siteCapacity(GameState state) => 1;
  @override
  int surveyCost(GameState state, String districtId) =>
      throw UnimplementedError();
  @override
  int vehicleCapacity(GameState state) => throw UnimplementedError();
  @override
  int staffCapacity(GameState state) => throw UnimplementedError();
  @override
  int? officeUpgradeCost(GameState state) => throw UnimplementedError();
  @override
  int? garageUpgradeCost(GameState state) => throw UnimplementedError();
  @override
  ({double dugM3, int turnover, int reputation})? nextClassRequirements(
    GameState state,
  ) => throw UnimplementedError();
  @override
  int projectLandCost(String buildingTypeId, String districtId) =>
      throw UnimplementedError();
  @override
  int projectPhaseCost(ConstructionProject project, ConstructionPhase phase) =>
      throw UnimplementedError();
  @override
  int projectUnitPrice(ConstructionProject project) =>
      throw UnimplementedError();
  @override
  bool projectTypeUnlocked(String buildingTypeId, GameState state) =>
      throw UnimplementedError();

  FakeEconomy(
    this.balance, {
    this.cost = 0,
    this.takeable = true,
    this.tenderEdge = 0,
  });

  /// perkEffect(HoldingPerk.tenderEdge) sonucu (diğer yatırımlar 0).
  double tenderEdge;

  @override
  double perkEffect(HoldingPerk perk, GameState state) =>
      perk == HoldingPerk.tenderEdge ? tenderEdge : 0;

  final BalanceConfig balance;
  int cost;

  /// canTake sonucu (otomatik teklif testleri).
  bool takeable;

  @override
  bool canTake(Tender tender, GameState state) => takeable;

  @override
  int estimateCost(Tender tender, GameState state) => cost;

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
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

GameState stateWith({
  int level = 1,
  List<String> regions = const ['kartal'],
  List<Tender> board = const [],
  CompanyStats stats = const CompanyStats(),
  List<Client> clients = const [],
  List<Vehicle> vehicles = const [],
}) => GameState(
  company: Company(
    cash: 0,
    level: level,
    unlockedRegionIds: regions,
    stats: stats,
  ),
  vehicles: vehicles,
  clients: clients,
  staff: const [],
  managers: const [],
  tenderBoard: board,
  jobs: const [],
  rivals: [
    for (var i = 1; i <= 19; i++)
      Rival(id: 'r$i', nameIndex: i, totalDugM3: 0, growthPerSec: 0),
  ],
);

class IdCounter {
  int n = 0;
  String call(String prefix) => '${prefix}_${++n}';
}
