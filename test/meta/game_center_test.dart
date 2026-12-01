// Ajan 6 — Game Center eklentisi yokken (flutter test / web / Game Center kapalı) servis
// hata vermez, Noop gibi davranır.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/meta/services/game_center_service_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final balance = BalanceConfig.fromJsonString(
    File(BalanceConfig.assetPath).readAsStringSync(),
  );

  ProviderContainer container() {
    final c = ProviderContainer(
      overrides: [
        balanceProvider.overrideWithValue(balance),
        gameCenterProvider.overrideWith(GamesServicesGameCenter.new),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<void> exercise(GameCenterService gc) async {
    await gc.init();
    await gc.init(); // ikinci çağrı aynı işi bekler
    expect(gc.signedIn, isFalse);
    expect(gc.playerAlias, isNull);
    await gc.submitScore(Leaderboard.totalDug, 1000);
    await gc.submitScore(Leaderboard.reputation, 10);
    await gc.reportAchievement('first_tender');
    await gc.showLeaderboards();
    await gc.showAchievements();
  }

  test('desteklenmeyen platform: hiçbir kanal çağrılmaz, hata yok', () async {
    await exercise(container().read(gameCenterProvider));
  });

  test('iOS ama eklenti yok: sessiz giriş hatası yutulur', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final gc = container().read(gameCenterProvider);
    expect(gc, isA<GamesServicesGameCenter>());
    await exercise(gc);
  });
}
