// Ajan 6 — Aşama 1-2 için sahte satın alım (Ajan 0 tohumu).
import '../../core/core.dart';

class MockPurchaseService implements PurchaseService {
  bool _owned = false;

  @override
  Future<void> init() async {}

  @override
  bool get removeAdsOwned => _owned;

  @override
  Future<bool> buyRemoveAds() async => _owned = true;

  @override
  Future<bool> restorePurchases() async => _owned;
}
