// Ajan 5 — Merkez (dashboard) sekmesinin giriş noktası (Bölüm 16.1). Adı ve imzası sabit.
// Oyunun ana ekranı: şirketin anlık durumu, son 30 günün gelir–gider grafiği, aktif
// şantiyeler, bekleyenler, uyarılar ve son işler. Her kart ilgili sekmeye götürür.
// Merkez'e özel tam genişlik ızgara (sağ panel yok). Hesaplar: dashboard_stats.dart.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../company/company_class.dart';
import '../kit/kit.dart';
import '../map/city_explorer_page.dart';
import 'dashboard_chart.dart';
import 'dashboard_stats.dart';

class DashboardTabPage extends ConsumerWidget {
  const DashboardTabPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final gameDay = ref.watch(gameStateProvider.select((s) => s.gameDay));
    final monthDays = ref.watch(balanceProvider).dashboard.i('monthDays');
    const pad = EdgeInsets.fromLTRB(
      AppSizes.gapLarge,
      AppSizes.gapMedium,
      AppSizes.gapLarge,
      AppSizes.gapLarge,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          title: l.uiTabDashboard,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CityMapButton(),
              const SizedBox(width: AppSizes.gapMedium),
              _DateChip(
                text: l.uiDashDate(
                  gameDay ~/ monthDays + 1,
                  gameDay % monthDays + 1,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: pad,
            children: const [
              _KpiGrid(),
              SizedBox(height: AppSizes.gap),
              SizedBox(
                height: AppSizes.dashTopRowHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: AppSizes.dashChartFlex, child: _ChartCard()),
                    SizedBox(width: AppSizes.gap),
                    Expanded(flex: AppSizes.dashSideFlex, child: _ClassCard()),
                  ],
                ),
              ),
              SizedBox(height: AppSizes.gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: AppSizes.dashChartFlex, child: _SitesCard()),
                    SizedBox(width: AppSizes.gap),
                    Expanded(
                      flex: AppSizes.dashSideFlex,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _PendingCard(),
                          SizedBox(height: AppSizes.gap),
                          Expanded(child: _AlertsCard()),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppSizes.gap),
              _JobsCard(),
            ],
          ),
        ),
      ],
    );
  }
}

void _go(WidgetRef ref, ShellTab tab) {
  ref.read(feedbackProvider).buttonTap();
  ref.read(currentTabProvider.notifier).go(tab);
}

/// "İlçe · mahalle" (mahalle yoksa yalnızca ilçe).
String _address(
  AppLocalizations l,
  CityConfig? city,
  String regionId,
  String? neighborhood,
) {
  final district = city?.byId(regionId)?.name ?? l.regionName(regionId);
  return neighborhood == null || neighborhood.isEmpty
      ? district
      : l.uiDashAddress(district, neighborhood);
}

/// cityProvider testlerde verilmemiş olabilir.
CityConfig? _cityOrNull(WidgetRef ref) {
  try {
    return ref.watch(cityProvider);
  } on Object {
    return null;
  }
}

String _duration(AppLocalizations l, double seconds) {
  final s = seconds.ceil();
  const perMin = Duration.secondsPerMinute;
  return s >= perMin
      ? l.coreDurationMinSec(s ~/ perMin, s % perMin)
      : l.coreDurationSec(s);
}

class _DateChip extends StatelessWidget {
  const _DateChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(
        Icons.calendar_month_rounded,
        size: AppSizes.topBarIcon,
        color: AppColors.steel,
      ),
      const SizedBox(width: AppSizes.gapTiny),
      Text(
        text,
        maxLines: 1,
        style: displayStyle(AppSizes.bodyText, color: AppColors.steel),
      ),
    ],
  );
}

/// Kart başlığı: küçük simge + çelik gri başlık + isteğe bağlı sağ öğe.
class _CardTitle extends StatelessWidget {
  const _CardTitle({required this.icon, required this.text, this.trailing});

  final IconData icon;
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSizes.gapTiny),
    child: Row(
      children: [
        Icon(icon, size: AppSizes.topBarIcon, color: AppColors.yellow),
        const SizedBox(width: AppSizes.gapTiny),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: displayStyle(AppSizes.bodyText, color: AppColors.steel),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

// ── KPI kartları ──────────────────────────────────────────────────────

class _Kpi {
  const _Kpi(this.icon, this.label, this.value, this.tab, {this.color});

  final IconData icon;
  final String label;
  final Widget value;
  final ShellTab tab;
  final Color? color;
}

class _KpiGrid extends ConsumerWidget {
  const _KpiGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(gameStateProvider);
    final economy = ref.watch(economyProvider);
    final monthDays = ref.watch(balanceProvider).dashboard.i('monthDays');
    final month = periodTotals(s.ledger, today: s.gameDay, days: monthDays);
    final fleet = fleetUsage(s.vehicles);
    final rank = economy.playerRank(s);
    final netColor = month.net > 0
        ? AppColors.profit
        : month.net < 0
        ? AppColors.loss
        : AppColors.text;

    final kpis = [
      _Kpi(
        Icons.account_balance_wallet_rounded,
        l.uiCompanyCash,
        MoneyText(
          s.company.cash,
          size: AppSizes.kpiValue,
          color: AppColors.yellow,
          countDownColor: AppColors.loss,
        ),
        ShellTab.company,
        color: AppColors.yellow,
      ),
      _Kpi(
        Icons.south_west_rounded,
        l.uiKpiMonthIncome,
        Text(formatMoney(context, month.income)),
        ShellTab.sites,
      ),
      _Kpi(
        Icons.north_east_rounded,
        l.uiKpiMonthExpenses,
        Text(formatMoney(context, month.expenses)),
        ShellTab.fleet,
      ),
      _Kpi(
        Icons.insights_rounded,
        l.uiKpiMonthNet,
        Text(formatMoney(context, month.net)),
        ShellTab.company,
        color: netColor,
      ),
      _Kpi(
        Icons.payments_rounded,
        l.uiKpiTotalEarned,
        Text(formatMoney(context, s.company.stats.totalEarned)),
        ShellTab.company,
      ),
      _Kpi(
        Icons.event_available_rounded,
        l.uiKpiMonthJobs,
        Text(month.jobs.toString()),
        ShellTab.tenders,
      ),
      _Kpi(
        Icons.task_alt_rounded,
        l.uiKpiJobsDone,
        Text(s.company.stats.jobsCompleted.toString()),
        ShellTab.sites,
      ),
      _Kpi(
        Icons.landscape_rounded,
        l.uiCompanyTotalDug,
        Text(formatVolumeShort(context, s.company.totalDugM3)),
        ShellTab.company,
      ),
      _Kpi(
        Icons.construction_rounded,
        l.uiKpiSites,
        Text(l.uiSitesOf(openSiteCount(s), economy.siteCapacity(s))),
        ShellTab.sites,
      ),
      _Kpi(
        Icons.local_shipping_rounded,
        l.uiKpiFleet,
        Text(l.uiCountOf(fleet.busy, fleet.total)),
        ShellTab.fleet,
      ),
      _Kpi(
        Icons.star_rounded,
        l.uiHoldingReputation,
        Text(s.holding.reputation.toString()),
        ShellTab.company,
      ),
      _Kpi(
        Icons.emoji_events_rounded,
        l.uiCompanyRank,
        Text(l.uiRankOf(rank, s.rivals.length + 1)),
        ShellTab.company,
      ),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        final columns = c.maxWidth >= AppSizes.kpiWideMinWidth
            ? AppSizes.kpiColumnsWide
            : c.maxWidth >= AppSizes.kpiMediumMinWidth
            ? AppSizes.kpiColumnsMedium
            : AppSizes.kpiColumnsNarrow;
        final w = (c.maxWidth - AppSizes.gap * (columns - 1)) / columns;
        return Wrap(
          spacing: AppSizes.gap,
          runSpacing: AppSizes.gap,
          children: [
            for (final k in kpis)
              SizedBox(
                width: w,
                height: AppSizes.kpiTileHeight,
                child: _KpiTile(kpi: k),
              ),
          ],
        );
      },
    );
  }
}

class _KpiTile extends ConsumerWidget {
  const _KpiTile({required this.kpi});

  final _Kpi kpi;

  @override
  Widget build(BuildContext context, WidgetRef ref) => GameCard(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSizes.gap,
      vertical: AppSizes.gapTiny,
    ),
    onTap: () => _go(ref, kpi.tab),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Icon(kpi.icon, size: AppSizes.kpiIcon, color: AppColors.steel),
            const SizedBox(width: AppSizes.gapTiny),
            Expanded(
              child: Text(
                kpi.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: bodyStyle(AppSizes.statLabel, color: AppColors.steel),
              ),
            ),
          ],
        ),
        DefaultTextStyle.merge(
          style: displayStyle(
            AppSizes.kpiValue,
            color: kpi.color ?? AppColors.text,
          ),
          maxLines: 1,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: kpi.value,
          ),
        ),
      ],
    ),
  );
}

// ── Gelir–gider grafiği ──────────────────────────────────────────────

class _ChartCard extends ConsumerWidget {
  const _ChartCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final dash = ref.watch(balanceProvider).dashboard;
    final days = dash.i('chartDays');
    final series = ref.watch(
      gameStateProvider.select(
        (s) => chartSeries(s.ledger, today: s.gameDay, days: days),
      ),
    );
    final active = seriesHasActivity(series);
    return GameCard(
      onTap: () => _go(ref, ShellTab.sites),
      padding: const EdgeInsets.fromLTRB(
        AppSizes.gapMedium,
        AppSizes.gap,
        AppSizes.gapMedium,
        AppSizes.gap,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(
            icon: Icons.bar_chart_rounded,
            text: l.uiChartTitle(days),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Legend(color: AppColors.profit, text: l.uiChartIncome),
                _Legend(color: AppColors.loss, text: l.uiChartExpenses),
                _Legend(color: AppColors.yellow, text: l.uiChartNet),
              ],
            ),
          ),
          Expanded(
            child: active
                ? IncomeExpenseChart(series: series)
                : _EmptyState(
                    icon: Icons.show_chart_rounded,
                    text: l.uiChartEmpty,
                  ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: AppSizes.gap),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppSizes.dashLegendDot,
          height: AppSizes.dashLegendDot,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppSizes.cardBorderSelected),
          ),
        ),
        const SizedBox(width: AppSizes.gapTiny),
        Text(
          text,
          style: bodyStyle(AppSizes.captionText, color: AppColors.steel),
        ),
      ],
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSizes.dashEmptyIcon, color: AppColors.divider),
        const SizedBox(width: AppSizes.gap),
        Flexible(
          child: Text(
            text,
            style: bodyStyle(AppSizes.smallText, color: AppColors.steel),
          ),
        ),
      ],
    ),
  );
}

// ── Firma sınıfı ─────────────────────────────────────────────────────

class _ClassCard extends ConsumerWidget {
  const _ClassCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) => GameCard(
    onTap: () => _go(ref, ShellTab.company),
    padding: const EdgeInsets.all(AppSizes.gapMedium),
    child: const SingleChildScrollView(
      physics: NeverScrollableScrollPhysics(),
      child: ClassProgress(compact: true),
    ),
  );
}

// ── Aktif şantiyeler ─────────────────────────────────────────────────

class _SitesCard extends ConsumerWidget {
  const _SitesCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(gameStateProvider);
    final economy = ref.watch(economyProvider);
    final city = _cityOrNull(ref);
    final sites = openSitesSorted(s);
    final shown = sites.take(AppSizes.dashSiteRows).toList();
    return GameCard(
      onTap: () => _go(ref, ShellTab.sites),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _CardTitle(
            icon: Icons.construction_rounded,
            text: l.uiDashSitesTitle,
            trailing: Text(
              l.uiSitesOf(sites.length, economy.siteCapacity(s)),
              style: displayStyle(AppSizes.bodyText),
            ),
          ),
          if (sites.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSizes.gap),
              child: _EmptyState(
                icon: Icons.gavel_rounded,
                text: l.uiDashSitesEmpty,
              ),
            ),
          for (final j in shown)
            _SiteRow(
              job: j,
              address: _address(l, city, j.regionId, j.neighborhood),
            ),
          if (sites.length > shown.length)
            Text(
              l.uiDashSitesMore(sites.length - shown.length),
              style: bodyStyle(AppSizes.captionText, color: AppColors.steel),
            ),
        ],
      ),
    );
  }
}

class _SiteRow extends StatelessWidget {
  const _SiteRow({required this.job, required this.address});

  final Job job;
  final String address;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final finished = job.status == JobStatus.finished;
    final left = job.durationSec - job.elapsedSec;
    final (status, color) = finished
        ? (l.uiDashSitePaymentReady, AppColors.profit)
        : left <= 0
        ? (l.uiDashSiteLate, AppColors.loss)
        : (l.uiDashSiteLeft(_duration(l, left)), AppColors.steel);
    final project = job.constructionId != null;
    return SizedBox(
      height: AppSizes.dashSiteRowHeight,
      child: Row(
        children: [
          Icon(
            project ? Icons.apartment_rounded : Icons.landscape_rounded,
            size: AppSizes.buttonIcon,
            color: finished ? AppColors.profit : AppColors.yellow,
          ),
          const SizedBox(width: AppSizes.gap),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: bodyStyle(
                          AppSizes.smallText,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.gap),
                    Text(
                      project ? l.uiDashSiteProject : l.jobTierName(job.tier),
                      maxLines: 1,
                      style: bodyStyle(
                        AppSizes.captionText,
                        color: AppColors.steel,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.cardBorderSelected),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          AppSizes.progressHeight,
                        ),
                        child: LinearProgressIndicator(
                          value: ratio(job.dugM3, job.volumeM3),
                          minHeight: AppSizes.progressHeightThin,
                          color: finished ? AppColors.profit : AppColors.yellow,
                          backgroundColor: AppColors.asphalt,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.gap),
                    Text(
                      status,
                      maxLines: 1,
                      style: bodyStyle(
                        AppSizes.captionText,
                        color: color,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bekleyenler ──────────────────────────────────────────────────────

class _PendingCard extends ConsumerWidget {
  const _PendingCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = ref.watch(gameStateProvider.select(pendingCounts));
    return GameCard(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.gapMedium,
        AppSizes.gap,
        AppSizes.gapMedium,
        AppSizes.gapTiny,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _CardTitle(
            icon: Icons.pending_actions_rounded,
            text: l.uiDashPendingTitle,
          ),
          Row(
            children: [
              _PendingItem(
                label: l.uiDashPendingTenders,
                count: p.tenders,
                tab: ShellTab.tenders,
              ),
              _PendingItem(
                label: l.uiDashPendingOffers,
                count: p.offers,
                tab: ShellTab.tenders,
              ),
              _PendingItem(
                label: l.uiDashPendingPayments,
                count: p.payments,
                tab: ShellTab.sites,
                highlight: AppColors.profit,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PendingItem extends ConsumerWidget {
  const _PendingItem({
    required this.label,
    required this.count,
    required this.tab,
    this.highlight = AppColors.yellow,
  });

  final String label;
  final int count;
  final ShellTab tab;
  final Color highlight;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Expanded(
    child: Semantics(
      button: true,
      label: [label, count].join(': '),
      excludeSemantics: true,
      child: InkWell(
        onTap: () => _go(ref, tab),
        borderRadius: BorderRadius.circular(AppSizes.gap),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                count.toString(),
                style: displayStyle(
                  AppSizes.dashPendingValue,
                  color: count > 0 ? highlight : AppColors.steel,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: bodyStyle(AppSizes.captionText, color: AppColors.steel),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// ── Uyarılar ─────────────────────────────────────────────────────────

class _AlertsCard extends ConsumerWidget {
  const _AlertsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final economy = ref.watch(economyProvider);
    final freePerDay = ref.watch(balanceProvider).wheel.i('freeSpinsPerDay');
    final today = localDayIndex(ref.read(clockProvider).nowMs());
    final alerts = ref.watch(
      gameStateProvider.select(
        (s) => dashboardAlerts(
          s,
          siteCapacity: economy.siteCapacity(s),
          vehicleCapacity: economy.vehicleCapacity(s),
          wheelReady: freeSpinReady(s, today: today, freePerDay: freePerDay),
        ),
      ),
    );
    String text(DashboardAlert a) => switch (a.kind) {
      DashboardAlertKind.crewless => l.uiAlertCrewless(a.count),
      DashboardAlertKind.sitesFull => l.uiAlertSitesFull(a.count, a.total),
      DashboardAlertKind.garageFull => l.uiAlertGarageFull(a.count, a.total),
      DashboardAlertKind.missions => l.uiAlertMissions(a.count),
      DashboardAlertKind.wheel => l.uiAlertWheel,
    };
    return GameCard(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.gapMedium,
        AppSizes.gap,
        AppSizes.gapMedium,
        AppSizes.gapTiny,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _CardTitle(
            icon: Icons.notifications_active_rounded,
            text: l.uiDashAlertsTitle,
          ),
          if (alerts.isEmpty)
            _AlertRow(
              icon: Icons.check_circle_rounded,
              color: AppColors.profit,
              text: l.uiAlertNone,
            ),
          for (final a in alerts)
            _AlertRow(
              icon: a.tab == null
                  ? Icons.card_giftcard_rounded
                  : Icons.warning_amber_rounded,
              color: a.tab == null ? AppColors.yellow : AppColors.warning,
              text: text(a),
              onTap: a.tab == null ? null : () => _go(ref, a.tab!),
            ),
        ],
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({
    required this.icon,
    required this.color,
    required this.text,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppSizes.gap),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.dashAlertRowHeight),
      child: Row(
        children: [
          Icon(icon, size: AppSizes.buttonIcon, color: color),
          const SizedBox(width: AppSizes.gap),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: bodyStyle(AppSizes.smallText),
            ),
          ),
          if (onTap != null)
            const Icon(
              Icons.chevron_right_rounded,
              size: AppSizes.buttonIcon,
              color: AppColors.steel,
            ),
        ],
      ),
    ),
  );
}

// ── Son işler tablosu ────────────────────────────────────────────────

class _JobsCard extends ConsumerWidget {
  const _JobsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(gameStateProvider);
    final city = _cityOrNull(ref);
    final names = _clientNamesOrEmpty(ref);
    final jobs = recentJobs(s.jobHistory, limit: AppSizes.dashJobRows);

    String client(JobRecord r) {
      final c = r.clientId == null ? null : s.clientById(r.clientId!);
      if (c != null && c.nameIndex >= 0 && c.nameIndex < names.length) {
        return names[c.nameIndex].name;
      }
      return l.uiJobsTender;
    }

    final header = bodyStyle(AppSizes.captionText, color: AppColors.steel);
    return GameCard(
      onTap: () => _go(ref, ShellTab.sites),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _CardTitle(icon: Icons.receipt_long_rounded, text: l.uiDashJobsTitle),
          if (jobs.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSizes.gap),
              child: _EmptyState(
                icon: Icons.history_rounded,
                text: l.uiDashJobsEmpty,
              ),
            )
          else ...[
            _JobRow(
              cells: [
                Text(l.uiJobsColAddress, style: header),
                Text(l.uiJobsColClient, style: header),
                Text(l.uiJobsColPrice, style: header),
                Text(l.uiJobsColNet, style: header),
                Text(l.uiJobsColTime, style: header),
              ],
              trailing: const SizedBox.shrink(),
            ),
            const Divider(
              height: AppSizes.cardBorder,
              thickness: AppSizes.cardBorder,
              color: AppColors.divider,
            ),
            for (final r in jobs)
              _JobRow(
                cells: [
                  Text(
                    _address(l, city, r.regionId, r.neighborhood),
                    style: bodyStyle(
                      AppSizes.smallText,
                      weight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    client(r),
                    style: bodyStyle(
                      AppSizes.smallText,
                      color: AppColors.steel,
                    ),
                  ),
                  Text(
                    formatMoney(context, r.contractPrice),
                    style: displayStyle(AppSizes.bodyText),
                  ),
                  Text(
                    formatMoney(context, r.net),
                    style: displayStyle(
                      AppSizes.bodyText,
                      color: r.net >= 0 ? AppColors.profit : AppColors.loss,
                    ),
                  ),
                  Text(
                    _duration(l, r.durationSec),
                    style: bodyStyle(
                      AppSizes.captionText,
                      color: AppColors.steel,
                    ),
                  ),
                ],
                trailing: Semantics(
                  label: r.onTime ? l.uiJobsOnTime : l.uiJobsLate,
                  child: Icon(
                    r.onTime
                        ? Icons.check_circle_rounded
                        : Icons.schedule_rounded,
                    size: AppSizes.buttonIcon,
                    color: r.onTime ? AppColors.profit : AppColors.warning,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

List<ClientName> _clientNamesOrEmpty(WidgetRef ref) {
  try {
    return ref.watch(clientNamesProvider);
  } on Object {
    return const [];
  }
}

/// Tablo satırı: adres · işveren · bedel · net · süre · zamanında.
class _JobRow extends StatelessWidget {
  const _JobRow({required this.cells, required this.trailing});

  final List<Widget> cells;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    const flex = [
      AppSizes.dashJobFlexAddress,
      AppSizes.dashJobFlexClient,
      AppSizes.dashJobFlexMoney,
      AppSizes.dashJobFlexMoney,
      AppSizes.dashJobFlexMoney,
    ];
    return SizedBox(
      height: AppSizes.dashJobRowHeight,
      child: Row(
        children: [
          for (final (i, cell) in cells.indexed)
            Expanded(
              flex: flex[i],
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSizes.gap),
                child: Align(
                  alignment: i >= 2
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  child: DefaultTextStyle.merge(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    child: cell,
                  ),
                ),
              ),
            ),
          SizedBox(
            width: AppSizes.dashOnTimeColumn,
            child: Center(child: trailing),
          ),
        ],
      ),
    );
  }
}
