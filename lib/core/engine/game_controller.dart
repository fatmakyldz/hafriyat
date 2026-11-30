// Ajan 1 — iskelet Ajan 0'dan. Gövdeleri Ajan 1 doldurur; public imzalar
// core/contracts/game_actions.dart ile sabittir.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../contracts/game_actions.dart';
import '../contracts/providers.dart';
import '../models/models.dart';

/// Tek oyun durumu sahibi. lib/app/overrides.dart bunu gameStateProvider ve
/// gameActionsProvider'a bağlar. Diğer modüller bu dosyayı import ETMEZ.
final gameControllerProvider = NotifierProvider<GameController, GameState>(
  GameController.new,
);

class GameController extends Notifier<GameState> implements GameActions {
  @override
  GameState build() {
    final saved = ref.watch(initialGameStateProvider);
    // TODO(Ajan1): saved == null ise balance.start'tan yeni oyun kur;
    // oyun saati (Timer, clock.tickMs), periyodik kayıt, yaşam döngüsü dinleyicisi.
    return saved ?? (throw UnimplementedError('Ajan 1: yeni oyun'));
  }

  @override
  void setTenderBoard(List<Tender> board) => throw UnimplementedError();

  @override
  String newId(String prefix) => throw UnimplementedError();

  @override
  String? startJob(Tender tender, int contractPrice) =>
      throw UnimplementedError();

  @override
  void recordTenderLost(String tenderId) => throw UnimplementedError();

  @override
  double tapDig(String jobId, int combo) => throw UnimplementedError();

  @override
  void addJobBonusCash(String jobId, int amount) => throw UnimplementedError();

  @override
  void recordCombo(int combo) => throw UnimplementedError();

  @override
  void modifyJob(String jobId, Job Function(Job job) update) =>
      throw UnimplementedError();

  @override
  PaymentBreakdown collectPayment(String jobId, {int multiplier = 1}) =>
      throw UnimplementedError();

  @override
  void setTutorialStep(int step, {bool done = false}) =>
      throw UnimplementedError();

  @override
  void updateSettings(GameSettings settings) => throw UnimplementedError();

  @override
  void addCash(int amount) => throw UnimplementedError();

  @override
  void setRemoveAds(bool value) => throw UnimplementedError();

  @override
  void resetInterstitialCounter() => throw UnimplementedError();

  @override
  Future<void> flush() => throw UnimplementedError();

  @override
  Future<void> resetGame() => throw UnimplementedError();
}
