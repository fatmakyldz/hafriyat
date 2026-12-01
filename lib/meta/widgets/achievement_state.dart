// Ajan 6 — başarım değerlendirmesinin oturum durumu (lifecycle ve sayfa paylaşır).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/core.dart';
import '../logic/achievements.dart';

/// Bu oturumda satılan bina sayısı. Durumda kalıcı sayaç olmadığından satış anı
/// (hazır projenin listeden çıkması) MetaLifecycle'da yakalanır.
class SoldConstructions extends Notifier<int> {
  @override
  int build() => 0;

  void add(int n) => state += n;
}

final soldConstructionsProvider = NotifierProvider<SoldConstructions, int>(
  SoldConstructions.new,
);

/// Güncel değerlendirme girdileri (sayfa dinler, MetaLifecycle okur).
final achievementInputsProvider = Provider<AchievementInputs>((ref) {
  final state = ref.watch(gameStateProvider);
  return AchievementInputs(
    state: state,
    rank: ref.watch(economyProvider).playerRank(state),
    constructionsSold: ref.watch(soldConstructionsProvider),
  );
});
