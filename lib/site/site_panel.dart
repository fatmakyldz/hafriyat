// Ajan 3 — Şantiyeler sağ paneli: kombo sayacı, ilerleme ve kalan süre öne çıkar; hız,
// gider, bedel ve şans kartı etkileri küçük ayrıntı satırlarıdır + ana eylem düğmesi (kazı sürerken "İhalelere dön", bitince
// "Hakedişi al"). İş erken aşamadaysa ana düğmenin üstünde küçük ikincil
// "Reklam izle, hemen bitir" düğmesi durur; ana düğmenin yeri hiç değişmez (ilk kullanım balonu).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import '../ui/kit/kit.dart';
import 'dig/combo_meter.dart';
import 'site_address.dart';
import 'site_tokens.dart';

class SitePanel extends ConsumerWidget {
  const SitePanel({
    super.key,
    required this.job,
    required this.autoDigRate,
    required this.expensePerSec,
    required this.onOpenPayment,
  });

  final Job job;
  final double autoDigRate;
  final double expensePerSec;
  final VoidCallback onOpenPayment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final whole = NumberFormat('#,##0', locale);
    final oneDecimal = NumberFormat('#,##0.#', locale);
    final finished = job.status != JobStatus.active;

    final remaining = (job.durationSec - job.elapsedSec).ceil();
    final late = remaining < 0;
    final rush = job.rushDeadlineSec;
    final rushLeft = rush == null || job.paymentMult <= 1
        ? null
        : (rush - job.elapsedSec).ceil();
    final slowUntil = job.slowUntilSec;
    final rainLeft = slowUntil == null || job.slowMult >= 1
        ? null
        : (slowUntil - job.elapsedSec).ceil();
    final instantMax = ref
        .watch(balanceProvider)
        .site
        .d('instantFinishMaxProgress');
    final canInstant =
        !finished &&
        job.progress < instantMax &&
        ref.watch(adServiceProvider).rewardedReady;

    return Padding(
      padding: const EdgeInsets.all(SiteUiTokens.panelPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            siteAddress(l, ref.watch(cityProvider), job),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: displayStyle(
              SiteUiTokens.titleSize,
              color: AppColors.yellow,
            ),
          ),
          const SizedBox(height: AppSizes.gapTiny),
          Row(
            children: [
              Flexible(
                child: Text(
                  l.jobTierName(job.tier),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.steel,
                    fontSize: SiteUiTokens.subtitleSize,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.gapTiny),
              SoilBadge(soil: job.soil),
            ],
          ),
          const SizedBox(height: SiteUiTokens.statGap),
          if (!finished) ...[
            const ComboMeter(),
            const SizedBox(height: SiteUiTokens.statGap),
          ],
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Öne çıkan iki satır: ilerleme ve kalan süre. Gerisi küçük ayrıntı.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: _Stat(
                          label: l.siteProgressLabel,
                          value: l.coreVolumeM3(
                            l.siteProgressValue(
                              whole.format(job.dugM3.floor()),
                              whole.format(job.volumeM3.round()),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.gap),
                      _Stat(
                        label: late ? l.siteLateLabel : l.siteTimeLeftLabel,
                        value: late
                            ? l.siteLateValue(formatSiteDuration(l, -remaining))
                            : formatSiteDuration(l, remaining),
                        color: late ? AppColors.warning : AppColors.text,
                        end: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.gapTiny),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(
                      SiteUiTokens.progressRadius,
                    ),
                    child: LinearProgressIndicator(
                      value: job.progress,
                      minHeight: SiteUiTokens.progressHeight,
                      color: finished ? AppColors.profit : AppColors.yellow,
                      backgroundColor: AppColors.asphalt,
                    ),
                  ),
                  const SizedBox(height: SiteUiTokens.statGap),
                  if (!finished && rushLeft != null && rushLeft >= 0)
                    _Detail(
                      label: l.siteRushLabel(
                        oneDecimal.format(job.paymentMult),
                      ),
                      value: formatSiteDuration(l, rushLeft),
                      color: AppColors.yellow,
                    ),
                  if (!finished && rainLeft != null && rainLeft > 0)
                    _Detail(
                      label: l.siteRainLabel(
                        ((1 - job.slowMult) * 100).round(),
                      ),
                      value: formatSiteDuration(l, rainLeft),
                      color: AppColors.steel,
                    ),
                  _Detail(
                    label: l.siteAutoRateLabel,
                    value: l.siteRateValue(oneDecimal.format(autoDigRate)),
                  ),
                  _Detail(
                    label: l.siteExpenseLabel,
                    value: l.siteExpenseValue(
                      formatMoney(context, expensePerSec.round()),
                    ),
                    color: AppColors.loss,
                  ),
                  _Detail(
                    label: l.siteContractLabel,
                    value: formatMoney(context, job.contractPrice),
                    color: AppColors.profit,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.gap),
          if (canInstant) ...[
            _InstantFinishButton(jobId: job.id),
            const SizedBox(height: AppSizes.gap),
          ],
          if (finished)
            PrimaryButton(
              label: l.siteOpenPayment,
              icon: Icons.payments_rounded,
              color: AppColors.profit,
              expand: true,
              onPressed: () {
                ref.read(feedbackProvider).buttonTap();
                onOpenPayment();
              },
            )
          else
            PrimaryButton(
              label: l.siteBackToTenders,
              icon: Icons.gavel_rounded,
              expand: true,
              onPressed: () {
                ref.read(feedbackProvider).buttonTap();
                ref.read(currentTabProvider.notifier).go(ShellTab.tenders);
              },
            ),
        ],
      ),
    );
  }
}

/// İkincil, küçük düğme — ödüllü reklam "işi anında bitir" (Bölüm 5):
/// showRewarded(instantFinish) → finishJobInstantly. PrimaryButton değildir: ana
/// eylem (ve ilk kullanım balonunun hedefi) alttaki düğme kalır. Geçen süre değişmez, erken prim buna göre hesaplanır.
class _InstantFinishButton extends ConsumerStatefulWidget {
  const _InstantFinishButton({required this.jobId});

  final String jobId;

  @override
  ConsumerState<_InstantFinishButton> createState() =>
      _InstantFinishButtonState();
}

class _InstantFinishButtonState extends ConsumerState<_InstantFinishButton> {
  bool _busy = false;

  Future<void> _watch() async {
    if (_busy) return;
    ref.read(feedbackProvider).buttonTap();
    setState(() => _busy = true);
    final ok = await ref
        .read(adServiceProvider)
        .showRewarded(RewardedPlacement.instantFinish);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).sitePaymentAdFailed),
        ),
      );
      return;
    }
    ref.read(gameActionsProvider).finishJobInstantly(widget.jobId);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !_busy;
    final fg = enabled ? AppColors.profit : AppColors.disabledText;
    final radius = BorderRadius.circular(AppSizes.buttonRadius);
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: fg, width: AppSizes.cardBorder),
      ),
      child: InkWell(
        onTap: enabled ? _watch : null,
        borderRadius: radius,
        child: SizedBox(
          height: SiteUiTokens.secondaryButtonHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SiteUiTokens.chanceButtonPadH,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.play_circle_fill_rounded,
                  color: fg,
                  size: SiteUiTokens.secondaryButtonIcon,
                ),
                const SizedBox(width: AppSizes.gapTiny),
                Flexible(
                  child: Text(
                    AppLocalizations.of(context).siteInstantFinish,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: displayStyle(
                      SiteUiTokens.secondaryButtonText,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Küçük zemin rozeti (Aşama 6): yumuşak / killi / kayalık. Hız farkı motordadır;
/// rozet yalnızca gösterir.
class SoilBadge extends StatelessWidget {
  const SoilBadge({super.key, required this.soil});

  final SoilType soil;

  static String label(AppLocalizations l, SoilType soil) => switch (soil) {
    SoilType.soft => l.siteSoilSoft,
    SoilType.clay => l.siteSoilClay,
    SoilType.rock => l.siteSoilRock,
  };

  static IconData icon(SoilType soil) => switch (soil) {
    SoilType.soft => Icons.grain_rounded,
    SoilType.clay => Icons.water_drop_rounded,
    SoilType.rock => Icons.landscape_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final color = SiteSceneColors.soilBadge[soil]!;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SiteUiTokens.soilBadgePadH,
        vertical: SiteUiTokens.soilBadgePadV,
      ),
      decoration: BoxDecoration(
        color: AppColors.asphalt,
        borderRadius: BorderRadius.circular(SiteUiTokens.soilBadgeRadius),
        border: Border.all(color: color, width: SiteUiTokens.soilBadgeBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon(soil), size: SiteUiTokens.soilBadgeIcon, color: color),
          const SizedBox(width: AppSizes.gapTiny),
          Text(
            label(AppLocalizations.of(context), soil),
            maxLines: 1,
            style: displayStyle(SiteUiTokens.soilBadgeSize, color: color),
          ),
        ],
      ),
    );
  }
}

/// "1 dk 05 sn" / "45 sn".
String formatSiteDuration(AppLocalizations l, int seconds) {
  const perMin = SiteUiTokens.secondsPerMinute;
  return seconds >= perMin
      ? l.coreDurationMinSec(seconds ~/ perMin, seconds % perMin)
      : l.coreDurationSec(seconds);
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    this.color,
    this.end = false,
  });

  final String label;
  final String value;
  final Color? color;

  /// Sağa yaslı (satırın sağındaki kalan süre).
  final bool end;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          color: AppColors.steel,
          fontSize: SiteUiTokens.labelSize,
        ),
      ),
      Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: displayStyle(
          SiteUiTokens.valueSize,
          color: color ?? AppColors.text,
        ),
      ),
    ],
  );
}

/// Küçük ayrıntı satırı: solda etiket, sağda değer (tek satır).
class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: SiteUiTokens.detailGap),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.steel,
              fontSize: SiteUiTokens.detailSize,
            ),
          ),
        ),
        const SizedBox(width: AppSizes.gapTiny),
        Text(
          value,
          maxLines: 1,
          style: displayStyle(
            SiteUiTokens.detailValueSize,
            color: color ?? AppColors.text,
          ),
        ),
      ],
    ),
  );
}
