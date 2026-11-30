// Ajan 6 — reklam birimi ve mağaza ürün kimlikleri (CONTRACTS §12).
// Gerçek kimlikler yayın öncesi --dart-define ile verilir:
//   flutter build ios --dart-define=ADMOB_REWARDED_ID=ca-app-pub-XXX/YYY \
//     --dart-define=ADMOB_INTERSTITIAL_ID=ca-app-pub-XXX/ZZZ \
//     --dart-define=IAP_REMOVE_ADS_ID=com.firma.hafriyat.remove_ads
// Verilmezse Google'ın herkese açık iOS TEST birimleri kullanılır (gerçek gelir getirmez).
// Uygulama kimliği (GADApplicationIdentifier) ios/Runner/Info.plist içindedir.

abstract final class MetaConfig {
  /// Ödüllü reklam birimi. Varsayılan: Google iOS test ödüllü birimi.
  static const rewardedAdUnitId = String.fromEnvironment(
    'ADMOB_REWARDED_ID',
    defaultValue: 'ca-app-pub-3940256099942544/1712485313',
  );

  /// Geçiş reklamı birimi. Varsayılan: Google iOS test geçiş birimi.
  static const interstitialAdUnitId = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_ID',
    defaultValue: 'ca-app-pub-3940256099942544/4411468910',
  );

  /// App Store Connect'teki "Reklamları Kaldır" ürününün kimliği (non-consumable).
  static const removeAdsProductId = String.fromEnvironment(
    'IAP_REMOVE_ADS_ID',
    defaultValue: 'remove_ads',
  );
}
