// Ajan 0 — dondurulmuş sözleşme. Uygulayan: Ajan 1 (core/save/hive_save_repository.dart).
import '../models/game_state.dart';

abstract interface class SaveRepository {
  /// Kayıt yoksa ya da okunamıyorsa null.
  Future<GameState?> load();
  Future<void> save(GameState state);
  Future<void> clear();
}

/// Testler için bellek içi kayıt.
class InMemorySaveRepository implements SaveRepository {
  Map<String, dynamic>? _json;

  @override
  Future<GameState?> load() async =>
      _json == null ? null : GameState.fromJson(_json!);

  @override
  Future<void> save(GameState state) async => _json = state.toJson();

  @override
  Future<void> clear() async => _json = null;
}
