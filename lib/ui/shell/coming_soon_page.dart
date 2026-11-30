// Ajan 5 — Aşama 2'de Ajan 4'ün dolduracağı sekmeler (Filo, İş Gücü) için yer tutucu.
// Giriş noktası sabit: ComingSoonTabPage(). Hangi sekmede olduğunu ShellTabScope'tan okur.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../kit/kit.dart';
import 'tab_meta.dart';

class ComingSoonTabPage extends ConsumerWidget {
  const ComingSoonTabPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final tab = ShellTabScope.maybeOf(context) ?? ShellTab.fleet;
    final s = ref.watch(gameStateProvider);
    final workforce = tab == ShellTab.workforce;

    final rows = workforce
        ? [
            for (final m in s.staff)
              _Row(
                title: l.staffRoleName(m.role),
                detail: l.uiStars(m.stars),
                status: m.vehicleId == null ? l.uiIdle : l.uiOnJob,
                stars: m.stars,
              ),
          ]
        : [
            for (final v in s.vehicles)
              _Row(
                title: l.vehicleName(v.type),
                detail: v.rented ? l.uiRented : null,
                status: !v.hasCrew
                    ? l.uiNoCrew
                    : v.isIdle
                    ? l.uiIdle
                    : l.uiOnJob,
              ),
          ];

    return PanelLayout(
      main: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(title: shellTabLabel(l, tab)),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.gapLarge,
              AppSizes.gapMedium,
              AppSizes.gapLarge,
              AppSizes.gap,
            ),
            child: Text(
              workforce
                  ? l.uiWorkforceSummary(s.staff.length)
                  : l.uiFleetSummary(s.vehicles.length),
              style: displayStyle(AppSizes.titleText),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.gapLarge,
                0,
                AppSizes.gapLarge,
                AppSizes.gapLarge,
              ),
              itemCount: rows.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSizes.gap),
              itemBuilder: (context, i) => GameCard(child: rows[i]),
            ),
          ),
        ],
      ),
      panel: SidePanel(
        scrollable: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              shellTabIcon(tab),
              size: AppSizes.comingSoonIcon,
              color: AppColors.steel,
            ),
            const SizedBox(height: AppSizes.gap),
            Text(
              l.uiComingSoon,
              style: displayStyle(
                AppSizes.headlineText,
                color: AppColors.yellow,
              ),
            ),
            const SizedBox(height: AppSizes.gap),
            Text(
              workforce ? l.uiWorkforceComingSoonBody : l.uiFleetComingSoonBody,
              style: bodyStyle(AppSizes.smallText, color: AppColors.steel),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    required this.status,
    this.detail,
    this.stars,
  });

  final String title;
  final String status;
  final String? detail;
  final int? stars;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: displayStyle(AppSizes.bodyText),
            ),
            if (stars != null)
              Semantics(
                label: detail,
                excludeSemantics: true,
                child: Row(
                  children: [
                    for (var i = 0; i < stars!; i++)
                      const Icon(
                        Icons.star_rounded,
                        size: AppSizes.topBarIcon,
                        color: AppColors.yellow,
                      ),
                  ],
                ),
              )
            else if (detail != null)
              Text(
                detail!,
                style: bodyStyle(AppSizes.captionText, color: AppColors.steel),
              ),
          ],
        ),
      ),
      Text(
        status,
        style: bodyStyle(AppSizes.smallText, color: AppColors.steel),
      ),
    ],
  );
}
