// Ajan 3 — Şantiyeler sağ paneli: ilerleme, süre, hız, gider, bedel + ana eylem düğmesi.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import '../ui/kit/kit.dart';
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

    return Padding(
      padding: const EdgeInsets.all(SiteUiTokens.panelPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${l.jobTierName(job.tier)} · ${l.regionName(job.regionId)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: displayStyle(
              SiteUiTokens.titleSize,
              color: AppColors.yellow,
            ),
          ),
          const SizedBox(height: SiteUiTokens.statGap),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Stat(
                    label: l.siteProgressLabel,
                    value: l.coreVolumeM3(
                      l.siteProgressValue(
                        whole.format(job.dugM3.floor()),
                        whole.format(job.volumeM3.round()),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.gap / 2),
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
                  _Stat(
                    label: late ? l.siteLateLabel : l.siteTimeLeftLabel,
                    value: late
                        ? l.siteLateValue(formatSiteDuration(l, -remaining))
                        : formatSiteDuration(l, remaining),
                    color: late ? AppColors.warning : AppColors.text,
                  ),
                  const SizedBox(height: SiteUiTokens.statGap),
                  _Stat(
                    label: l.siteAutoRateLabel,
                    value: l.siteRateValue(oneDecimal.format(autoDigRate)),
                  ),
                  const SizedBox(height: SiteUiTokens.statGap),
                  _Stat(
                    label: l.siteExpenseLabel,
                    value: l.siteExpenseValue(
                      formatMoney(context, expensePerSec.round()),
                    ),
                    color: AppColors.loss,
                  ),
                  const SizedBox(height: SiteUiTokens.statGap),
                  _Stat(
                    label: l.siteContractLabel,
                    value: formatMoney(context, job.contractPrice),
                    color: AppColors.profit,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.gap),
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

/// "1 dk 05 sn" / "45 sn".
String formatSiteDuration(AppLocalizations l, int seconds) {
  const perMin = SiteUiTokens.secondsPerMinute;
  return seconds >= perMin
      ? l.coreDurationMinSec(seconds ~/ perMin, seconds % perMin)
      : l.coreDurationSec(seconds);
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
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
