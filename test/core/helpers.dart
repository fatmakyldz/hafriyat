// Ajan 1 — test yardımcıları.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';
import 'package:hafriyat_patronu/core/engine/game_controller.dart';
import 'package:hafriyat_patronu/core/engine/new_game.dart';

CityConfig loadCity() =>
    CityConfig.fromJsonString(File(CityConfig.assetPath).readAsStringSync());

BalanceConfig loadBalance() => BalanceConfig.fromJsonString(
  File(BalanceConfig.assetPath).readAsStringSync(),
);

class FakeClock implements GameClock {
  FakeClock(this.ms);
  int ms;
  @override
  int nowMs() => ms;
}

GameState freshState(BalanceConfig b) =>
    newGameState(b, DefaultEconomy(b), 1000);

Tender tenderForTier(
  BalanceConfig b,
  int tier, {
  String id = 't1',
  bool invited = false,
}) {
  final t = b.tier(tier);
  return Tender(
    id: id,
    tier: tier,
    regionId: b.regions.first.id,
    volumeM3: t.volumeM3,
    durationSec: t.durationSec,
    estimatedValue: (t.volumeM3 * t.unitPrice).round(),
    minHaul: t.minHaul,
    minDig: t.minDig,
    invited: invited,
    invitedPrice: invited ? (t.volumeM3 * t.unitPrice).round() : null,
  );
}

/// Durumdaki tüm araçları verilen işe atanmış bir Job.
Job jobWithAllVehicles(
  GameState s, {
  String id = 'job_x',
  double volumeM3 = 500,
  int contractPrice = 180000,
  int durationSec = 90,
  double elapsedSec = 0,
  double dugM3 = 0,
}) => Job(
  id: id,
  tier: 1,
  regionId: 'kartal',
  volumeM3: volumeM3,
  contractPrice: contractPrice,
  durationSec: durationSec,
  vehicleIds: [for (final v in s.vehicles) v.id],
  elapsedSec: elapsedSec,
  dugM3: dugM3,
);

ProviderContainer makeContainer({
  required BalanceConfig balance,
  required SaveRepository repo,
  GameState? initial,
  FakeClock? clock,
  CityConfig? city,
}) => ProviderContainer(
  overrides: [
    balanceProvider.overrideWithValue(balance),
    if (city != null) cityProvider.overrideWithValue(city),
    initialGameStateProvider.overrideWithValue(initial),
    saveRepositoryProvider.overrideWithValue(repo),
    economyProvider.overrideWith((ref) => DefaultEconomy(balance, city: city)),
    clockProvider.overrideWithValue(clock ?? FakeClock(1000)),
    gameEngineRuntimeProvider.overrideWithValue(false),
    gameStateProvider.overrideWith((ref) => ref.watch(gameControllerProvider)),
    gameActionsProvider.overrideWith(
      (ref) => ref.watch(gameControllerProvider.notifier),
    ),
  ],
);
