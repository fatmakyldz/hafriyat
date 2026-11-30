// Ajan 1 — iskelet Ajan 0'dan. Sözleşme: core/contracts/economy.dart.
import '../config/balance.dart';
import '../contracts/economy.dart';
import '../models/models.dart';

class DefaultEconomy implements Economy {
  DefaultEconomy(this.balance);

  final BalanceConfig balance;

  @override
  double autoDigRate(Job job, GameState state) => throw UnimplementedError();

  @override
  double tapBucketM3(Job job, GameState state) => throw UnimplementedError();

  @override
  double expensePerSec(Job job, GameState state) => throw UnimplementedError();

  @override
  int estimateCost(Tender tender, GameState state) =>
      throw UnimplementedError();

  @override
  double profitMargin(int bid, int estimatedCost) => throw UnimplementedError();

  @override
  ProfitLevel profitLevel(int bid, int estimatedCost) =>
      throw UnimplementedError();

  @override
  PaymentBreakdown computePayment(Job job, GameState state) =>
      throw UnimplementedError();

  @override
  List<Vehicle> pickVehiclesFor(Tender tender, GameState state) =>
      throw UnimplementedError();

  @override
  bool canTake(Tender tender, GameState state) => throw UnimplementedError();

  @override
  int companyLevelFor(double totalDugM3) => throw UnimplementedError();

  @override
  int maxConcurrentSites(int level) => throw UnimplementedError();

  @override
  int playerRank(GameState state) => throw UnimplementedError();
}
