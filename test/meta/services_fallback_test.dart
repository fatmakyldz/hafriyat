// Ajan 6 — eklenti kanalı yokken (flutter test) gerçek servisler oyunu bozmaz.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';
import 'package:hafriyat_patronu/core/engine/new_game.dart';
import 'package:hafriyat_patronu/meta/services/admob_ad_service.dart';
import 'package:hafriyat_patronu/meta/services/local_notification_service.dart';
import 'package:hafriyat_patronu/meta/services/store_purchase_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final balance = BalanceConfig.fromJsonString(
    File(BalanceConfig.assetPath).readAsStringSync(),
  );
  final state = newGameState(balance, DefaultEconomy(balance), 1000);

  ProviderContainer container() {
    final c = ProviderContainer(
      overrides: [
        balanceProvider.overrideWithValue(balance),
        gameStateProvider.overrideWithValue(
          state.copyWith(jobsSinceInterstitial: 9, playTimeSec: 9999),
        ),
        adServiceProvider.overrideWith(AdMobAdService.new),
        purchaseServiceProvider.overrideWith(StorePurchaseService.new),
        notificationServiceProvider.overrideWith(LocalNotificationService.new),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('AdMob: init hatası yutulur, ödüllü false, geçiş sessiz', () async {
    final ads = container().read(adServiceProvider);
    await ads.init();
    expect(ads.rewardedReady, isFalse);
    expect(await ads.showRewarded(RewardedPlacement.extraSpin), isFalse);
    await ads.maybeShowInterstitial();
  });

  test('Mağaza yok: satın alma ve geri yükleme false', () async {
    final iap = container().read(purchaseServiceProvider);
    await iap.init();
    expect(iap.removeAdsOwned, isFalse);
    expect(await iap.buyRemoveAds(), isFalse);
    expect(await iap.restorePurchases(), isFalse);
  });

  test('Bildirim eklentisi yok: çağrılar hata vermez', () async {
    final n = container().read(notificationServiceProvider);
    await n.init();
    expect(await n.requestPermission(), isFalse);
    await n.reschedule(
      jobDoneIn: const Duration(minutes: 1),
      wheelReadyIn: const Duration(hours: 1),
    );
    await n.cancelAll();
  });
}
