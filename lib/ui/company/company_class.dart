// Ajan 5 — firma sınıfı (H → A, Bölüm 16.3): ad, rozet ve bir sonraki sınıfa üç şartlı
// ilerleme. Merkez ve Şirket sekmesi ortak kullanır.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../dashboard/dashboard_stats.dart';
import '../kit/kit.dart';

/// Sınıf harfi: company.level − 1 → 0 = H … 7 = A.
String companyClassName(AppLocalizations l, int level) => switch (level - 1) {
  <= 0 => l.uiClass0,
  1 => l.uiClass1,
  2 => l.uiClass2,
  3 => l.uiClass3,
  4 => l.uiClass4,
  5 => l.uiClass5,
  6 => l.uiClass6,
  _ => l.uiClass7,
};

/// Kare sınıf rozeti: sarı zemin, koyu harf.
class ClassBadge extends StatelessWidget {
  const ClassBadge({super.key, required this.level, required this.size});

  final int level;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Semantics(
      label: l.uiTopClass(companyClassName(l, level)),
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.yellow,
          borderRadius: BorderRadius.circular(
            size * AppSizes.logoRadiusFraction,
          ),
          border: Border.all(
            color: AppColors.yellowDark,
            width: AppSizes.cardBorderSelected,
          ),
        ),
        child: Text(
          companyClassName(l, level),
          style: displayStyle(
            size * AppSizes.classBadgeTextFraction,
            color: AppColors.asphalt,
          ),
        ),
      ),
    );
  }
}

/// Rozet + "Sınıf F şartları" + üç ilerleme çubuğu (m³, ciro, İtibar).
/// [compact] Merkez kartındaki sıkı yerleşim.
class ClassProgress extends ConsumerWidget {
  const ClassProgress({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final economy = ref.watch(economyProvider);
    final s = ref.watch(gameStateProvider);
    final level = s.company.level;
    final reqs = classRequirements(s, economy.nextClassRequirements(s));
    final next = companyClassName(l, level + 1);
    final badge = compact ? AppSizes.classBadgeCompact : AppSizes.classBadge;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            ClassBadge(level: level, size: badge),
            const SizedBox(width: AppSizes.gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l.uiClassTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: bodyStyle(
                      AppSizes.statLabel,
                      color: AppColors.steel,
                    ),
                  ),
                  Text(
                    reqs == null ? l.uiClassMax : l.uiClassNext(next),
                    maxLines: compact ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: displayStyle(AppSizes.bodyText),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (reqs != null) ...[
          const SizedBox(height: AppSizes.gapTiny),
          _ReqBar(
            label: l.uiClassReqM3,
            value: l.uiProgressValue(
              formatVolumeShort(context, reqs.dug.current),
              formatVolumeShort(context, reqs.dug.target),
            ),
            req: reqs.dug,
          ),
          _ReqBar(
            label: l.uiClassReqTurnover,
            value: l.uiProgressValue(
              formatMoney(context, reqs.turnover.current.round()),
              formatMoney(context, reqs.turnover.target.round()),
            ),
            req: reqs.turnover,
          ),
          _ReqBar(
            label: l.uiClassReqReputation,
            value: l.uiProgressValue(
              reqs.reputation.current.round().toString(),
              reqs.reputation.target.round().toString(),
            ),
            req: reqs.reputation,
          ),
        ],
        if (!compact) ...[
          const SizedBox(height: AppSizes.gap),
          Text(
            l.uiClassUnlocks,
            style: bodyStyle(AppSizes.captionText, color: AppColors.steel),
          ),
        ],
      ],
    );
  }
}

class _ReqBar extends StatelessWidget {
  const _ReqBar({required this.label, required this.value, required this.req});

  final String label;
  final String value;
  final ClassRequirement req;

  @override
  Widget build(BuildContext context) {
    final color = req.met ? AppColors.profit : AppColors.yellow;
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.gapTiny),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (req.met) ...[
                const Icon(
                  Icons.check_circle_rounded,
                  size: AppSizes.topBarIcon - AppSizes.cardBorderSelected,
                  color: AppColors.profit,
                ),
                const SizedBox(width: AppSizes.gapTiny),
              ],
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: bodyStyle(
                    AppSizes.captionText,
                    color: AppColors.steel,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.gapTiny),
              Text(
                value,
                maxLines: 1,
                style: bodyStyle(
                  AppSizes.captionText,
                  color: AppColors.text,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.cardBorderSelected),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.progressHeight),
            child: LinearProgressIndicator(
              value: req.progress,
              minHeight: AppSizes.progressHeightThin,
              color: color,
              backgroundColor: AppColors.asphalt,
            ),
          ),
        ],
      ),
    );
  }
}
