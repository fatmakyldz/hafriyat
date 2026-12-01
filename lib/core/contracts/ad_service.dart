// Ajan 0 — dondurulmuş sözleşme. Gerçek uygulama: Ajan 6 (Aşama 3).
// Aşama 1-2'de lib/meta/mock/mock_ad_service.dart kullanılır.

/// Ödüllü reklam noktaları (Bölüm 5).
enum RewardedPlacement {
  doublePayment,
  instantFinish,
  doubleOffline,
  extraSpin,
  rainTarp,

  /// Aşama 5: İş Gücü adaylarını hemen yenile.
  refreshCandidates,
}

abstract interface class AdService {
  Future<void> init();

  bool get rewardedReady;

  /// Ödül kazanıldıysa true. Kullanıcı yarıda kapattıysa false.
  Future<bool> showRewarded(RewardedPlacement placement);

  /// Bölüm 5 kurallarına uyuyorsa geçiş reklamı gösterir: her 3 işte en fazla 1,
  /// ilk 10 dk yok, reklamlar kaldırıldıysa yok. İhale/şantiye sırasında ÇAĞRILMAZ;
  /// yalnızca hakediş ekranı kapanırken çağrılır.
  Future<void> maybeShowInterstitial();
}
