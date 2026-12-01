// Ajan 1 — Hive kaydı. Sözleşme: core/contracts/save_repository.dart.
// GameState tek JSON dizesi olarak tek bir Hive kutusunda tutulur (adapter / kod üretimi yok).
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../contracts/save_repository.dart';
import '../models/game_state.dart';
import '../models/holding.dart';

class HiveSaveRepository implements SaveRepository {
  HiveSaveRepository._(this._box);

  /// Hive önceden başlatılmışsa (ör. testte Hive.init) doğrudan kutuyla kurulur.
  @visibleForTesting
  HiveSaveRepository.forBox(Box<String> box) : _box = box;

  static const boxName = 'hafriyat_save';
  static const stateKey = 'game_state';

  final Box<String> _box;

  /// Hive.initFlutter + kutu açma. bootstrap içinde runApp'ten önce çağrılır.
  static Future<HiveSaveRepository> open() async {
    await Hive.initFlutter();
    final box = await openBox();
    return HiveSaveRepository._(box);
  }

  /// Kutuyu açar; kutu dosyası bozuksa silip boş açar (çökme yok).
  static Future<Box<String>> openBox() async {
    try {
      return await Hive.openBox<String>(boxName);
    } catch (e) {
      debugPrint('save box corrupt, recreating: $e');
      await Hive.deleteBoxFromDisk(boxName);
      return Hive.openBox<String>(boxName);
    }
  }

  @override
  Future<GameState?> load() async {
    try {
      final raw = _box.get(stateKey);
      if (raw == null) return null;
      final json = (jsonDecode(raw) as Map).cast<String, dynamic>();
      if (json['schemaVersion'] != GameState.currentSchemaVersion) return null;
      return restoreV11Fields(GameState.fromJson(json), json);
    } catch (e) {
      debugPrint('save unreadable, starting new game: $e');
      return null;
    }
  }

  @override
  Future<void> save(GameState state) async {
    await _box.put(stateKey, jsonEncode(state.toJson()));
    await _box.flush();
  }

  @override
  Future<void> clear() => _box.delete(stateKey);
}

/// Aşama 5 (v1.1) alanları: kimlik, holding, başarımlar, aday yenileme anı.
/// GameState.fromJson bunları okumazsa buradan geri yüklenir; eski kayıtta yoksa
/// varsayılanlar kalır (boş kimlik, sıfır holding, başarım yok, aday hemen yenilenir).
GameState restoreV11Fields(GameState state, Map<String, dynamic> json) {
  Map<String, dynamic>? map(String k) =>
      (json[k] as Map?)?.cast<String, dynamic>();
  final identity = map('identity');
  final holding = map('holding');
  final achievements = json['achievements'] as List?;
  final refreshAt = json['candidatesRefreshAtMs'] as num?;
  return state.copyWith(
    identity: identity == null ? null : CompanyIdentity.fromJson(identity),
    holding: holding == null ? null : HoldingState.fromJson(holding),
    achievements: achievements == null
        ? null
        : List<String>.unmodifiable(achievements.cast<String>()),
    candidatesRefreshAtMs: refreshAt?.toInt(),
  );
}
