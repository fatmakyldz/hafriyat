// Ajan 3 — Şantiyeler sekmesinin giriş noktası (adı ve imzası sabit, lib/app bağlar).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import '../ui/kit/kit.dart';
import 'chance/chance_card_view.dart';
import 'payment/auto_paid_notice.dart';
import 'payment/payment_screen.dart';
import 'site_address.dart';
import 'site_panel.dart';
import 'site_providers.dart';
import 'site_scene_view.dart';
import 'site_tokens.dart';

class SiteTabPage extends ConsumerStatefulWidget {
  const SiteTabPage({super.key});

  @override
  ConsumerState<SiteTabPage> createState() => _SiteTabPageState();
}

class _SiteTabPageState extends ConsumerState<SiteTabPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeOpenPayment());
  }

  /// Biten iş için hakediş ekranını (her iş için bir kez) kendiliğinden açar.
  void _maybeOpenPayment() {
    if (!mounted) return;
    if (ref.read(currentTabProvider) != ShellTab.sites) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final shown = ref.read(shownPaymentsProvider.notifier);
    for (final job in ref.read(gameStateProvider).finishedJobs) {
      if (shown.mark(job.id)) {
        openPaymentScreen(context, job.id);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      gameStateProvider.select(
        (s) => s.finishedJobs.map((j) => j.id).join(','),
      ),
      (_, _) => WidgetsBinding.instance.addPostFrameCallback(
        (_) => _maybeOpenPayment(),
      ),
    );
    // Muhasebeci hakedişi kendisi tahsil edince küçük bildirim.
    ref.listen(gameStateProvider, (prev, next) {
      final paid = autoPaidJobs(prev, next, ref.read(shownPaymentsProvider));
      if (paid.isEmpty) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(autoPaidNoticesProvider.notifier).add(paid);
      });
    });
    final state = ref.watch(gameStateProvider);
    final jobs = state.jobs.where((j) => j.status != JobStatus.paid).toList();
    if (jobs.isEmpty) return const _EmptySites();

    final selectedId = ref.watch(selectedSiteProvider);
    final job =
        jobs.where((j) => j.id == selectedId).firstOrNull ??
        state.activeJobs.firstOrNull ??
        jobs.first;
    final economy = ref.watch(economyProvider);
    final rate = economy.autoDigRate(job, state);

    return PanelLayout(
      main: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (jobs.length > 1) _SiteTabs(jobs: jobs, selectedId: job.id),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                SiteSceneView(job: job, autoDigRate: rate),
                Positioned(
                  top: AppSizes.gap,
                  right: AppSizes.gap,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const AutoPaidBanner(),
                      ChanceCardHost(job: job, autoDigRate: rate),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      panel: SitePanel(
        job: job,
        autoDigRate: rate,
        expensePerSec: economy.expensePerSec(job, state),
        onOpenPayment: () => openPaymentScreen(context, job.id),
      ),
    );
  }
}

class _SiteTabs extends ConsumerWidget {
  const _SiteTabs({required this.jobs, required this.selectedId});

  final List<Job> jobs;
  final String selectedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final city = ref.watch(cityProvider);
    return SizedBox(
      height: SiteUiTokens.tabBarHeight,
      child: ColoredBox(
        color: AppColors.asphalt,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (final job in jobs)
              _SiteTabChip(
                label: siteAddress(l, city, job),
                selected: job.id == selectedId,
                finished: job.status == JobStatus.finished,
                onTap: () =>
                    ref.read(selectedSiteProvider.notifier).select(job.id),
              ),
          ],
        ),
      ),
    );
  }
}

class _SiteTabChip extends StatelessWidget {
  const _SiteTabChip({
    required this.label,
    required this.selected,
    required this.finished,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool finished;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.yellow : AppColors.steel;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: SiteUiTokens.tabMinWidth),
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.gapLarge),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.yellow : Colors.transparent,
              width: SiteUiTokens.tabIndicator,
            ),
          ),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (finished) ...[
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.profit,
                size: SiteUiTokens.tabIconSize,
              ),
              const SizedBox(width: AppSizes.gap),
            ],
            Text(
              label,
              style: displayStyle(SiteUiTokens.tabLabelSize, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySites extends ConsumerWidget {
  const _EmptySites();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return PanelLayout(
      main: Stack(
        children: [
          Positioned.fill(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.gapLarge),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.construction_rounded,
                      size: SiteUiTokens.emptyIconSize,
                      color: AppColors.steel,
                    ),
                    const SizedBox(height: AppSizes.gap),
                    Text(
                      l.siteEmptyTitle,
                      textAlign: TextAlign.center,
                      style: displayStyle(SiteUiTokens.emptyTitleSize),
                    ),
                    const SizedBox(height: AppSizes.gap),
                    Text(
                      l.siteEmptyBody,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.steel,
                        fontSize: SiteUiTokens.bodySize,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Positioned(
            top: AppSizes.gap,
            left: AppSizes.gap,
            child: AutoPaidBanner(),
          ),
        ],
      ),
      panel: Padding(
        padding: const EdgeInsets.all(SiteUiTokens.panelPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            PrimaryButton(
              label: l.siteGoToTenders,
              icon: Icons.gavel_rounded,
              expand: true,
              onPressed: () {
                ref.read(feedbackProvider).buttonTap();
                ref.read(currentTabProvider.notifier).go(ShellTab.tenders);
              },
            ),
          ],
        ),
      ),
    );
  }
}
