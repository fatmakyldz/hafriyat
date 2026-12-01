// Ajan 6 — dükkân: "Reklamları Kaldır" + "Satın alımları geri yükle" (App Store şartı)
// + gerekiyorsa UMP gizlilik seçenekleri. Para paketi YOK (Bölüm 11).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/kit/kit.dart';
import '../meta_tokens.dart';
import '../services/admob_ad_service.dart';
import '../services/store_purchase_service.dart';
import 'common.dart';

class ShopPage extends ConsumerStatefulWidget {
  const ShopPage({super.key});

  @override
  ConsumerState<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends ConsumerState<ShopPage> {
  bool _busy = false;
  bool _privacyRequired = false;

  @override
  void initState() {
    super.initState();
    final ads = ref.read(adServiceProvider);
    if (ads is AdMobAdService) {
      ads.privacyOptionsRequired().then((v) {
        if (mounted) setState(() => _privacyRequired = v);
      });
    }
  }

  Future<void> _buy() async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await ref.read(purchaseServiceProvider).buyRemoveAds();
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    if (ok) {
      ref.read(gameActionsProvider).setRemoveAds(true);
      ref.read(feedbackProvider).coin();
    }
    setState(() => _busy = false);
    showMetaSnack(context, ok ? l.metaBuyDone : l.metaBuyFailed);
  }

  Future<void> _restore() async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await ref.read(purchaseServiceProvider).restorePurchases();
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    if (ok) ref.read(gameActionsProvider).setRemoveAds(true);
    setState(() => _busy = false);
    showMetaSnack(context, ok ? l.metaRestoreDone : l.metaRestoreNone);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final owned = ref.watch(
      gameStateProvider.select((s) => s.company.removeAds),
    );
    final purchases = ref.watch(purchaseServiceProvider);
    final price = purchases is StorePurchaseService
        ? purchases.removeAdsPrice
        : null;

    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MetaPageHeader(title: l.metaShopTitle, icon: Icons.storefront_rounded),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(MetaTokens.pagePadding),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: MetaTokens.shopCardMaxWidth,
                ),
                child: GameCard(
                  selected: owned,
                  child: Row(
                    children: [
                      Icon(
                        owned ? Icons.verified_rounded : Icons.block_rounded,
                        size: MetaTokens.shopIcon,
                        color: owned ? AppColors.profit : AppColors.yellow,
                      ),
                      const SizedBox(width: AppSizes.gapLarge),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.metaRemoveAdsTitle,
                              style: displayStyle(MetaTokens.pageTitle),
                            ),
                            const SizedBox(height: AppSizes.gapTiny),
                            Text(l.metaRemoveAdsBody),
                            if (owned) ...[
                              const SizedBox(height: AppSizes.gap),
                              Text(
                                l.metaRemoveAdsOwned,
                                style: displayStyle(
                                  MetaTokens.bodyText,
                                  color: AppColors.profit,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );

    final panel = SidePanel(
      title: l.metaShopTitle,
      action: PrimaryButton(
        label: owned
            ? l.metaRemoveAdsOwned
            : price == null
            ? l.metaRemoveAdsBuy
            : l.metaRemoveAdsBuyPrice(price),
        icon: Icons.block_rounded,
        expand: true,
        large: true,
        onPressed: owned || _busy ? null : _buy,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: _busy ? null : _restore,
            icon: const Icon(Icons.restore_rounded),
            label: Text(l.metaRestore),
          ),
          if (_privacyRequired) ...[
            const SizedBox(height: AppSizes.gap),
            OutlinedButton.icon(
              onPressed: () {
                final ads = ref.read(adServiceProvider);
                if (ads is AdMobAdService) ads.showPrivacyOptions();
              },
              icon: const Icon(Icons.privacy_tip_rounded),
              label: Text(l.metaPrivacyOptions),
            ),
          ],
        ],
      ),
    );

    return FullScreenLayout(main: metaDense(main), panel: metaDense(panel));
  }
}
