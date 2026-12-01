// Ajan 6 — "Sen yokken" özeti (Bölüm 5). state.pendingOffline varsa kabuğun üstünde.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/kit/kit.dart';
import '../logic/rewards.dart';
import '../meta_tokens.dart';
import 'common.dart';

class OfflineReportOverlay extends ConsumerStatefulWidget {
  const OfflineReportOverlay({super.key});

  @override
  ConsumerState<OfflineReportOverlay> createState() =>
      _OfflineReportOverlayState();
}

class _OfflineReportOverlayState extends ConsumerState<OfflineReportOverlay> {
  bool _busy = false;

  void _collect() {
    ref.read(gameActionsProvider).takeOfflineReport();
    ref.read(feedbackProvider).coin();
  }

  Future<void> _double() async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await ref
        .read(adServiceProvider)
        .showRewarded(RewardedPlacement.doubleOffline);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      showMetaSnack(context, AppLocalizations.of(context).metaAdNotReady);
      return;
    }
    final mult = ref.read(balanceProvider).payment.i('rewardedAdMultiplier');
    ref.read(gameActionsProvider).takeOfflineReport(multiplier: mult);
    ref.read(feedbackProvider).coin();
  }

  @override
  Widget build(BuildContext context) {
    final report = ref.watch(gameStateProvider.select((s) => s.pendingOffline));
    if (report == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final mult = ref.watch(balanceProvider).payment.i('rewardedAdMultiplier');

    Widget stat(String label, Widget value) => Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: AppColors.steel)),
        ),
        value,
      ],
    );

    return Positioned.fill(
      child: ColoredBox(
        color: AppColors.scrim,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(MetaTokens.pagePadding),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: MetaTokens.offlineCardMaxWidth,
                ),
                child: GameCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.nightlight_round,
                            size: MetaTokens.offlineIcon,
                            color: AppColors.yellow,
                          ),
                          const SizedBox(width: AppSizes.gapMedium),
                          Expanded(
                            child: Text(
                              l.metaOfflineTitle,
                              style: displayStyle(MetaTokens.pageTitle),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.gapTiny),
                      const HazardStripe(),
                      const SizedBox(height: AppSizes.gapMedium),
                      stat(
                        l.metaOfflineDuration,
                        Text(
                          formatMetaDuration(
                            l,
                            Duration(seconds: report.seconds),
                          ),
                          style: displayStyle(MetaTokens.offlineStatSize),
                        ),
                      ),
                      stat(
                        l.metaOfflineDug,
                        Text(
                          formatVolume(context, report.dugM3),
                          style: displayStyle(MetaTokens.offlineStatSize),
                        ),
                      ),
                      stat(
                        l.metaOfflineEarned,
                        MoneyText(
                          report.cash,
                          size: MetaTokens.offlineStatSize,
                          color: AppColors.profit,
                        ),
                      ),
                      const SizedBox(height: AppSizes.gapLarge),
                      Row(
                        children: [
                          Expanded(
                            child: PrimaryButton(
                              label: l.metaOfflineCollect,
                              color: AppColors.profit,
                              expand: true,
                              onPressed: _busy ? null : _collect,
                            ),
                          ),
                          const SizedBox(width: AppSizes.gapMedium),
                          Expanded(
                            child: PrimaryButton(
                              label: l.metaOfflineDouble(mult),
                              icon: Icons.ondemand_video_rounded,
                              expand: true,
                              onPressed: _busy ? null : _double,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.gapTiny),
                      Align(
                        alignment: Alignment.centerRight,
                        child: MoneyText(
                          offlinePayout(report, mult),
                          size: MetaTokens.bodyText,
                          color: AppColors.steel,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
