// Ajan 0 — dondurulmuş sözleşme. Gerçek uygulama: Ajan 6 (Aşama 3).

/// v1'de tek ürün var: "Reklamları Kaldır". Para paketi YOK (Bölüm 11).
abstract interface class PurchaseService {
  Future<void> init();

  bool get removeAdsOwned;

  /// Başarılıysa true; GameActions.setRemoveAds(true) çağıran taraftır.
  Future<bool> buyRemoveAds();

  Future<bool> restorePurchases();
}
