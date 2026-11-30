// Ajan 6 — gerçek App Store satın alımı (Aşama 3). lib/app/overrides.dart bağlar:
//   purchaseServiceProvider.overrideWith(StorePurchaseService.new)
// v1'de tek ürün: "Reklamları Kaldır" (non-consumable). Para paketi YOK (Bölüm 11).
// Mağaza yoksa (flutter test, simülatör hesabı yok) her çağrı false döner.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../core/core.dart';
import '../meta_config.dart';
import '../meta_tokens.dart';

class StorePurchaseService implements PurchaseService {
  StorePurchaseService(this.ref);

  final Ref ref;

  Future<void>? _initFuture;
  bool _available = false;
  bool _owned = false;
  ProductDetails? _product;
  StreamSubscription<List<PurchaseDetails>>? _sub;
  Completer<bool>? _buying;
  Completer<bool>? _restoring;

  /// Mağazanın yerel fiyat metni (ör. "₺49,99"); ürün okunamadıysa null.
  String? get removeAdsPrice => _product?.price;

  bool get storeAvailable => _available && _product != null;

  @override
  Future<void> init() => _initFuture ??= _init();

  Future<void> _init() async {
    try {
      final iap = InAppPurchase.instance;
      _sub = iap.purchaseStream.listen(
        _onPurchases,
        onError: (Object e) => debugPrint('IAP stream: $e'),
      );
      ref.onDispose(() => _sub?.cancel());
      _available = await iap.isAvailable();
      if (!_available) return;
      final res = await iap.queryProductDetails({
        MetaConfig.removeAdsProductId,
      });
      if (res.error != null) debugPrint('IAP query: ${res.error!.message}');
      _product = res.productDetails
          .where((p) => p.id == MetaConfig.removeAdsProductId)
          .firstOrNull;
    } catch (e) {
      _available = false;
      debugPrint('IAP init skipped: $e');
    }
  }

  @override
  bool get removeAdsOwned =>
      _owned || ref.read(gameStateProvider).company.removeAds;

  @override
  Future<bool> buyRemoveAds() async {
    await init();
    final product = _product;
    if (!_available || product == null) return false;
    if (removeAdsOwned) return true;
    final pending = _buying = Completer<bool>();
    try {
      final started = await InAppPurchase.instance.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
      if (!started) _finish(_buying, false);
    } catch (e) {
      debugPrint('IAP buy error: $e');
      _finish(_buying, false);
    }
    return pending.future;
  }

  @override
  Future<bool> restorePurchases() async {
    await init();
    if (!_available) return false;
    final pending = _restoring = Completer<bool>();
    try {
      await InAppPurchase.instance.restorePurchases();
    } catch (e) {
      debugPrint('IAP restore error: $e');
      _finish(_restoring, removeAdsOwned);
    }
    // Geri yüklenecek bir şey yoksa mağaza olay göndermeyebilir.
    return pending.future.timeout(
      MetaTokens.restoreTimeout,
      onTimeout: () {
        _restoring = null;
        return removeAdsOwned;
      },
    );
  }

  void _finish(Completer<bool>? c, bool value) {
    if (c != null && !c.isCompleted) c.complete(value);
    if (identical(c, _buying)) _buying = null;
    if (identical(c, _restoring)) _restoring = null;
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      final ours = p.productID == MetaConfig.removeAdsProductId;
      switch (p.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (ours) {
            _owned = true;
            ref.read(gameActionsProvider).setRemoveAds(true);
            _finish(_buying, true);
            _finish(_restoring, true);
          }
        case PurchaseStatus.error:
        case PurchaseStatus.canceled:
          if (ours) _finish(_buying, false);
        case PurchaseStatus.pending:
          // "Satın almayı sor" vb.: sonuç daha sonra akıştan gelir.
          if (ours) _finish(_buying, false);
      }
      if (p.pendingCompletePurchase) {
        try {
          await InAppPurchase.instance.completePurchase(p);
        } catch (e) {
          debugPrint('IAP complete error: $e');
        }
      }
    }
  }
}
