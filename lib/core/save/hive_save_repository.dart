// Ajan 1 — iskelet Ajan 0'dan. Sözleşme: core/contracts/save_repository.dart.
// GameState tek JSON olarak bir Hive kutusunda tutulur (adapter / kod üretimi yok).
import '../contracts/save_repository.dart';
import '../models/game_state.dart';

class HiveSaveRepository implements SaveRepository {
  HiveSaveRepository._();

  /// Hive.initFlutter + kutu açma. bootstrap içinde runApp'ten önce çağrılır.
  static Future<HiveSaveRepository> open() async {
    // TODO(Ajan1)
    return HiveSaveRepository._();
  }

  @override
  Future<GameState?> load() async => null; // TODO(Ajan1)

  @override
  Future<void> save(GameState state) async {} // TODO(Ajan1)

  @override
  Future<void> clear() async {} // TODO(Ajan1)
}
