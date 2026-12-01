// Ajan 4 — Projeler (konut projeleri) sekmesinin giriş noktası (Bölüm 16.5). Adı ve imzası sabit.
//
// Ana alan: Projelerim (yapı türü, adres, aşama zaman çizelgesi, para özeti) ve Yeni proje
// (dört yapı türü). Sağ panel: seçili projenin ayrıntısı ve ana eylemi (aşamayı başlat /
// şantiyeye git / sat) ya da seçili yapı türünün ilçe seçimi, yatırım özeti ve "Projeyi başlat".
// Para hesabı Economy / GameActions'tadır; bu dosya gösterir ve çağırır.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import '../ui/kit/kit.dart';
import 'fleet_tokens.dart';
import 'logic/construction.dart';
import 'logic/projects.dart';
import 'widgets/fleet_widgets.dart';

sealed class _Selection {
  const _Selection();
}

class _ProjectSel extends _Selection {
  const _ProjectSel(this.id);
  final String id;
}

class _TypeSel extends _Selection {
  const _TypeSel(this.typeId);
  final String typeId;
}

class ProjectsTabPage extends ConsumerStatefulWidget {
  const ProjectsTabPage({super.key});

  @override
  ConsumerState<ProjectsTabPage> createState() => _ProjectsTabPageState();
}

class _ProjectsTabPageState extends ConsumerState<ProjectsTabPage> {
  _Selection? _selection;
  String? _districtId;

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(balanceProvider);
    final economy = ref.watch(economyProvider);
    final state = ref.watch(gameStateProvider);
    final types = projectTypeSpecs(balance);
    // En yeni proje üstte.
    final projects = state.constructions.reversed.toList();

    final districts = _openDistricts(state, balance);
    final districtId = districts.contains(_districtId)
        ? _districtId!
        : districts.first;

    ConstructionProject? project;
    ProjectTypeSpec? type;
    final sel = _selection;
    if (sel is _ProjectSel) {
      project = projects.where((p) => p.id == sel.id).firstOrNull;
    } else if (sel is _TypeSel) {
      type = types.where((t) => t.id == sel.typeId).firstOrNull;
    }
    if (project == null && type == null) {
      project = projects.firstOrNull;
      if (project == null) {
        type =
            types
                .where((t) => economy.projectTypeUnlocked(t.id, state))
                .firstOrNull ??
            types.first;
      }
    }

    return PanelLayout(
      main: _ProjectList(
        projects: projects,
        types: types,
        selectedProjectId: project?.id,
        selectedTypeId: type?.id,
        onProject: (p) => setState(() => _selection = _ProjectSel(p.id)),
        onType: (t) => setState(() => _selection = _TypeSel(t.id)),
      ),
      panel: project != null
          ? _ProjectPanel(key: ValueKey(project.id), project: project)
          : _NewProjectPanel(
              key: ValueKey(type!.id),
              type: type,
              districts: districts,
              districtId: districtId,
              onDistrict: (id) => setState(() => _districtId = id),
              onStarted: (id) => setState(() => _selection = _ProjectSel(id)),
            ),
    );
  }
}

/// Oyuncunun çalıştığı ilçeler (boşsa başlangıç ilçesi).
List<String> _openDistricts(GameState state, BalanceConfig balance) {
  final ids = state.company.unlockedRegionIds;
  return ids.isEmpty ? [balance.start.s('regionId')] : ids;
}

// ── Biçim yardımcıları ───────────────────────────────────────────────

String _districtName(WidgetRef ref, String? id) {
  if (id == null) return '';
  return ref.read(cityProvider).byId(id)?.name ?? id;
}

String _typeName(AppLocalizations l, ConstructionProject p) =>
    isLegacyProject(p)
    ? l.fleetPlotTitle(p.plotIndex + 1)
    : l.fleetProjectType(p.buildingType!);

IconData _typeIcon(String? typeId) => switch (typeId) {
  'villa' => Icons.house,
  'apartman' => Icons.apartment,
  'site' => Icons.holiday_village,
  'rezidans' => Icons.location_city,
  _ => Icons.crop_square,
};

String _volume(BuildContext context, double m3) {
  final locale = Localizations.localeOf(context).toString();
  return AppLocalizations.of(context)
      .coreVolumeM3(NumberFormat.decimalPattern(locale).format(m3.round()));
}

/// Süre → oyun günü (1 gün = clock.daySec sn), yukarı yuvarlanmış.
int _gameDays(BalanceConfig balance, num sec) {
  final daySec = balance.clock.d('daySec');
  if (daySec <= 0 || sec <= 0) return 0;
  return (sec / daySec).ceil();
}

String _days(BuildContext context, BalanceConfig balance, num sec) =>
    AppLocalizations.of(context).fleetDaysValue(_gameDays(balance, sec));

/// Kalan süre: "3 gün · 2:45".
String _remaining(BuildContext context, BalanceConfig balance, int sec) => [
  _days(context, balance, sec),
  fleetCountdown(sec * Duration.millisecondsPerSecond),
].join(' · ');

Color _stageColor(ConstructionPhase p) => switch (displayPhase(p)) {
  ConstructionPhase.excavation => AppColors.soilLight,
  ConstructionPhase.sales || ConstructionPhase.done => AppColors.profit,
  _ => AppColors.yellow,
};

// ── Ana alan ─────────────────────────────────────────────────────────

class _ProjectList extends ConsumerWidget {
  const _ProjectList({
    required this.projects,
    required this.types,
    required this.selectedProjectId,
    required this.selectedTypeId,
    required this.onProject,
    required this.onType,
  });

  final List<ConstructionProject> projects;
  final List<ProjectTypeSpec> types;
  final String? selectedProjectId;
  final String? selectedTypeId;
  final ValueChanged<ConstructionProject> onProject;
  final ValueChanged<ProjectTypeSpec> onType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(gameStateProvider);
    final economy = ref.watch(economyProvider);
    final open = openSiteCount(state);
    final capacity = economy.siteCapacity(state);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          title: l.fleetProjectsTitle,
          trailing: FleetCapacityBadge(
            text: l.fleetSitesCapacity(open, capacity),
            full: open >= capacity,
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSizes.gap),
            children: [
              if (projects.isEmpty)
                const _EmptyProjects()
              else ...[
                FleetSectionTitle(l.fleetMyProjectsTitle),
                for (final p in projects)
                  Padding(
                    padding: const EdgeInsets.only(bottom: FleetTokens.rowGap),
                    child: _ProjectCard(
                      key: ValueKey(p.id),
                      project: p,
                      selected: p.id == selectedProjectId,
                      onTap: () => onProject(p),
                    ),
                  ),
              ],
              FleetSectionTitle(l.fleetNewProjectSection),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, t) in types.indexed) ...[
                    if (i > 0) const SizedBox(width: FleetTokens.rowGap),
                    Expanded(
                      child: _TypeCard(
                        type: t,
                        selected: t.id == selectedTypeId,
                        onTap: () => onType(t),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyProjects extends StatelessWidget {
  const _EmptyProjects();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.gapTiny),
      child: GameCard(
        padding: const EdgeInsets.all(AppSizes.gapMedium),
        child: Row(
          children: [
            const Icon(
              Icons.apartment,
              size: FleetTokens.emptyIcon,
              color: AppColors.yellow,
            ),
            const SizedBox(width: AppSizes.gapMedium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.fleetProjectsEmptyTitle,
                    style: displayStyle(FleetTokens.sectionTitleText),
                  ),
                  const SizedBox(height: AppSizes.gapTiny),
                  Text(
                    l.fleetProjectsEmptyBody,
                    style: bodyStyle(
                      FleetTokens.bodyText,
                      color: AppColors.steel,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectCard extends ConsumerWidget {
  const _ProjectCard({
    super.key,
    required this.project,
    required this.selected,
    required this.onTap,
  });

  final ConstructionProject project;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = project;
    final view = _ProjectView.of(ref, p);
    final address = [
      _districtName(ref, p.districtId),
      ?p.neighborhood,
    ].where((s) => s.isNotEmpty).join(' · ');

    final money = isLegacyProject(p)
        ? [
            l.fleetPlotSaleLabel,
            formatMoney(context, view.legacySalePrice),
          ].join(' ')
        : l.fleetProjectMoneyLine(
            formatMoney(context, p.spent),
            formatMoney(context, p.revenue),
            formatMoney(context, view.estimatedProfit),
          );

    return GameCard(
      padding: fleetCardPadding,
      selected: selected,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                _typeIcon(p.buildingType),
                size: FleetTokens.cardIcon,
                color: AppColors.yellow,
              ),
              const SizedBox(width: AppSizes.gap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _typeName(l, p),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: displayStyle(FleetTokens.cardTitleText),
                    ),
                    if (address.isNotEmpty)
                      Text(
                        address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: bodyStyle(
                          FleetTokens.bodyText,
                          color: AppColors.steel,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.gap),
              if (p.phase == ConstructionPhase.sales && !isLegacyProject(p))
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSizes.gap),
                  child: Text(
                    l.fleetUnitsSold(p.unitsSold, p.unitsTotal),
                    style: displayStyle(
                      FleetTokens.smallText,
                      color: AppColors.profit,
                    ),
                  ),
                ),
              FleetBadge(
                view.pending != null
                    ? l.fleetAwaitingBadge
                    : l.fleetStage(displayPhase(p.phase).name),
                color: view.pending != null
                    ? AppColors.warning
                    : _stageColor(p.phase),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.gapTiny),
          _Timeline(phase: p.phase, progress: view.progress),
          const SizedBox(height: AppSizes.gapTiny),
          Text(
            money,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: bodyStyle(FleetTokens.bodyText, color: AppColors.steel),
          ),
        ],
      ),
    );
  }
}

/// Hafriyat → Temel → Kaba → İnce → Satış → Bitti şeridi.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.phase, required this.progress});

  final ConstructionPhase phase;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final current = stageIndex(phase);
    final finished = displayPhase(phase) == ConstructionPhase.done;
    return Row(
      children: [
        for (final (i, stage) in projectStages.indexed) ...[
          if (i > 0) const SizedBox(width: FleetTokens.timelineGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(
                    FleetTokens.timelineBarHeight,
                  ),
                  child: LinearProgressIndicator(
                    value: i < current || finished
                        ? 1
                        : (i == current ? progress : 0),
                    minHeight: FleetTokens.timelineBarHeight,
                    color: i < current || finished
                        ? AppColors.profit
                        : _stageColor(stage),
                    backgroundColor: AppColors.divider,
                  ),
                ),
                Text(
                  l.fleetStage(stage.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: bodyStyle(
                    FleetTokens.timelineText,
                    color: i == current
                        ? AppColors.text
                        : (i < current ? AppColors.profit : AppColors.steel),
                    weight: i == current ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _TypeCard extends ConsumerWidget {
  const _TypeCard({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final ProjectTypeSpec type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(gameStateProvider);
    final unlocked = ref
        .watch(economyProvider)
        .projectTypeUnlocked(type.id, state);
    return GameCard(
      padding: fleetCardPadding,
      selected: selected,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: FleetTokens.typeCardMinHeight,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(
                  unlocked ? _typeIcon(type.id) : Icons.lock,
                  size: FleetTokens.starIcon + FleetTokens.rowGap,
                  color: unlocked ? AppColors.yellow : AppColors.steel,
                ),
                const SizedBox(width: AppSizes.gapTiny),
                Expanded(
                  child: Text(
                    l.fleetProjectType(type.id),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: displayStyle(
                      FleetTokens.cardTitleText,
                      color: unlocked ? AppColors.text : AppColors.steel,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              l.fleetUnitsCount(type.units),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: bodyStyle(FleetTokens.bodyText, color: AppColors.steel),
            ),
            Text(
              unlocked
                  ? _volume(context, type.volumeM3)
                  : l.fleetClassRequired(
                      l.fleetClassLetter(type.unlockLevel.toString()),
                    ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: bodyStyle(
                FleetTokens.bodyText,
                color: unlocked ? AppColors.steel : AppColors.warning,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Projenin gösterim değerleri ──────────────────────────────────────

class _ProjectView {
  const _ProjectView({
    required this.progress,
    required this.pending,
    required this.phaseSec,
    required this.unitPrice,
    required this.remainingCost,
    required this.estimatedProfit,
    required this.legacySalePrice,
    required this.type,
    required this.job,
  });

  factory _ProjectView.of(WidgetRef ref, ConstructionProject p) {
    final balance = ref.watch(balanceProvider);
    final economy = ref.watch(economyProvider);
    final job = ref.watch(gameStateProvider.select((s) => s.jobById(p.jobId)));
    if (isLegacyProject(p)) {
      final plot = PlotSpec.fromBalance(balance, p.plotIndex);
      return _ProjectView(
        progress: phaseProgress(
          p,
          jobProgress: job?.progress,
          phaseSec: plot.buildSec,
        ),
        pending: null,
        phaseSec: plot.buildSec,
        unitPrice: 0,
        remainingCost: 0,
        estimatedProfit: plot.salePrice - p.spent,
        legacySalePrice: plot.salePrice,
        type: null,
        job: job,
      );
    }
    final type = projectTypeSpec(balance, p.buildingType);
    final phaseSec = (type?.phaseSecs[p.phase] ?? 0).toDouble();
    final unitPrice = economy.projectUnitPrice(p);
    final remaining = remainingPhaseCost(
      p,
      (ph) => economy.projectPhaseCost(p, ph),
    );
    return _ProjectView(
      progress: phaseProgress(
        p,
        jobProgress: job?.progress,
        phaseSec: phaseSec,
      ),
      pending: pendingPhase(p),
      phaseSec: phaseSec,
      unitPrice: unitPrice,
      remainingCost: remaining,
      estimatedProfit: projectEstimatedProfit(
        revenue: p.revenue,
        unitsTotal: p.unitsTotal,
        unitsSold: p.unitsSold,
        unitPrice: unitPrice,
        spent: p.spent,
        remainingPhaseCost: remaining,
      ),
      legacySalePrice: 0,
      type: type,
      job: job,
    );
  }

  final double progress;
  final ConstructionPhase? pending;
  final double phaseSec;
  final int unitPrice;
  final int remainingCost;
  final int estimatedProfit;
  final int legacySalePrice;
  final ProjectTypeSpec? type;
  final Job? job;
}

// ── Sağ panel: proje ─────────────────────────────────────────────────

class _ProjectPanel extends ConsumerWidget {
  const _ProjectPanel({super.key, required this.project});

  final ConstructionProject project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final balance = ref.watch(balanceProvider);
    final economy = ref.watch(economyProvider);
    final cash = ref.watch(gameStateProvider.select((s) => s.company.cash));
    final p = project;
    final view = _ProjectView.of(ref, p);
    final legacy = isLegacyProject(p);
    final phase = displayPhase(p.phase);
    final pending = view.pending;
    final pendingCost = pending == null
        ? null
        : economy.projectPhaseCost(p, pending);
    final cashReason = pendingCost == null
        ? null
        : fleetCashShortReason(context, cash, pendingCost);

    final Widget? action;
    if (p.phase == ConstructionPhase.excavation) {
      action = PrimaryButton(
        expand: true,
        icon: Icons.construction,
        label: l.fleetGoSiteButton,
        onPressed: () {
          ref.read(feedbackProvider).buttonTap();
          ref.read(currentTabProvider.notifier).go(ShellTab.sites);
        },
      );
    } else if (pending != null) {
      action = PrimaryButton(
        expand: true,
        label: l.fleetStartPhaseButton(
          pending.name,
          formatMoney(context, pendingCost!),
        ),
        onPressed: cashReason != null
            ? null
            : () => runFleetPurchase(
                context,
                ref,
                (a) => a.startProjectPhase(p.id),
              ),
      );
    } else if (legacyAwaitingSale(p)) {
      action = PrimaryButton(
        expand: true,
        label: l.fleetSellButton(formatMoney(context, view.legacySalePrice)),
        onPressed: () =>
            runFleetPurchase(context, ref, (a) => a.sellConstruction(p.id)),
      );
    } else {
      action = null;
    }

    final address = [
      _districtName(ref, p.districtId),
      ?p.neighborhood,
    ].where((s) => s.isNotEmpty).join(' · ');
    final unitsLeft = p.unitsTotal - p.unitsSold;
    final salesPerDay = view.type == null
        ? 0.0
        : salesPerDayFor(
            baseSalesPerDay: view.type!.salesPerDay,
            districtMult: economy.districtPriceMult(p.districtId ?? ''),
            exponent: balance.projects.d('salesDistrictExponent'),
          );
    final eta = salesDaysLeft(unitsLeft, salesPerDay);

    final String? statusNote = switch (p.phase) {
      ConstructionPhase.excavation => l.fleetPhaseDugValue(
        fleetPercent(context, view.progress),
      ),
      ConstructionPhase.foundation ||
      ConstructionPhase.structure ||
      ConstructionPhase.finishing =>
        pending != null
            ? l.fleetPendingPhaseHint
            : l.fleetBuildRemaining(
                _remaining(
                  context,
                  balance,
                  phaseRemainingSec(p, view.phaseSec),
                ),
              ),
      ConstructionPhase.building => l.fleetBuildRemaining(
        _remaining(context, balance, buildRemainingSec(p, view.phaseSec)),
      ),
      ConstructionPhase.sales =>
        legacy ? null : l.fleetUnitsSold(p.unitsSold, p.unitsTotal),
      ConstructionPhase.ready => null,
      ConstructionPhase.done => l.fleetProjectDoneNote,
    };

    return SidePanel(
      scrollable: false,
      title: _typeName(l, p),
      action: action,
      child: FleetPanelBody(
        children: [
          if (address.isNotEmpty)
            FleetInfoRow(
              label: l.fleetAddressLabel,
              value: fleetValue(address),
            ),
          FleetInfoRow(
            label: l.fleetStageLabel,
            value: fleetValue(
              l.fleetStageLong(phase.name),
              color: _stageColor(p.phase),
            ),
          ),
          _Bar(progress: view.progress, color: _stageColor(p.phase)),
          if (statusNote != null)
            FleetNote(
              statusNote,
              color: pending != null ? AppColors.warning : AppColors.steel,
            ),
          if (legacy)
            FleetInfoRow(
              label: l.fleetPlotSaleLabel,
              value: MoneyText(
                view.legacySalePrice,
                size: FleetTokens.valueText,
              ),
            )
          else ...[
            FleetInfoRow(
              label: l.fleetUnitsLabel,
              value: fleetValue('${p.unitsTotal}'),
            ),
            FleetInfoRow(
              label: l.fleetUnitPriceLabel,
              value: MoneyText(view.unitPrice, size: FleetTokens.valueText),
            ),
            if (phase == ConstructionPhase.sales) ...[
              FleetInfoRow(
                label: l.fleetSalesSpeedLabel,
                value: fleetValue(
                  l.fleetSalesSpeedValue(fleetMult(context, salesPerDay)),
                ),
              ),
              FleetInfoRow(
                label: l.fleetUnitsLeftLabel,
                value: fleetValue('$unitsLeft'),
              ),
              if (eta != null)
                FleetInfoRow(
                  label: l.fleetSalesEtaLabel,
                  value: fleetValue(l.fleetDaysApproxValue(eta)),
                ),
            ],
            FleetInfoRow(
              label: l.fleetSpentLabel,
              value: MoneyText(p.spent, size: FleetTokens.valueText),
            ),
            FleetInfoRow(
              label: l.fleetRevenueLabel,
              value: MoneyText(
                p.revenue,
                size: FleetTokens.valueText,
                color: p.revenue > 0 ? AppColors.profit : AppColors.text,
              ),
            ),
            if (view.remainingCost > 0)
              FleetInfoRow(
                label: l.fleetRemainingCostLabel,
                value: MoneyText(
                  view.remainingCost,
                  size: FleetTokens.valueText,
                ),
              ),
            FleetInfoRow(
              label: l.fleetEstProfitLabel,
              value: MoneyText(
                view.estimatedProfit,
                size: FleetTokens.valueText,
                color: view.estimatedProfit >= 0
                    ? AppColors.profit
                    : AppColors.loss,
              ),
            ),
            if (phase == ConstructionPhase.sales) FleetNote(l.fleetSalesHint),
          ],
          if (cashReason != null)
            FleetNote(cashReason, color: AppColors.warning),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: FleetTokens.rowGap),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.progressHeight),
      child: LinearProgressIndicator(
        value: progress,
        minHeight: AppSizes.progressHeight,
        color: color,
        backgroundColor: AppColors.asphalt,
      ),
    ),
  );
}

// ── Sağ panel: yeni proje ────────────────────────────────────────────

/// Economy'den yeni proje özeti (arsa, aşama bedelleri, konut fiyatı, hafriyat gideri).
ProjectPlan _planFor(
  BalanceConfig balance,
  Economy economy,
  GameState state,
  ProjectTypeSpec type,
  String districtId,
) {
  final preview = previewProject(type, districtId);
  return ProjectPlan(
    landCost: economy.projectLandCost(type.id, districtId),
    units: type.units,
    unitPrice: economy.projectUnitPrice(preview),
    excavationCost: economy.estimateCost(
      projectProbeTender(balance, type, districtId),
      state,
    ),
    phaseCosts: {
      for (final ph in projectPaidPhases)
        ph: economy.projectPhaseCost(preview, ph),
    },
    phaseSecs: type.phaseSecs,
  );
}

class _NewProjectPanel extends ConsumerWidget {
  const _NewProjectPanel({
    super.key,
    required this.type,
    required this.districts,
    required this.districtId,
    required this.onDistrict,
    required this.onStarted,
  });

  final ProjectTypeSpec type;
  final List<String> districts;
  final String districtId;
  final ValueChanged<String> onDistrict;
  final ValueChanged<String> onStarted;

  ProjectBlock? _block(
    BalanceConfig balance,
    Economy economy,
    GameState s,
    ProjectPlan plan,
  ) => projectBlockReason(
    typeUnlocked: economy.projectTypeUnlocked(type.id, s),
    districtOpen: _openDistricts(s, balance).contains(districtId),
    cash: s.company.cash,
    landCost: plan.landCost,
    openSites: openSiteCount(s),
    siteCapacity: economy.siteCapacity(s),
    fleetReady: economy
        .pickVehiclesFor(projectProbeTender(balance, type, districtId), s)
        .isNotEmpty,
  );

  String? _reasonText(
    BuildContext context,
    BalanceConfig balance,
    ProjectBlock? block,
    int cash,
    int landCost,
  ) {
    final l = AppLocalizations.of(context);
    final base = balance.tiers.first;
    return switch (block) {
      null => null,
      ProjectBlock.locked => l.fleetClassRequired(
        l.fleetClassLetter(type.unlockLevel.toString()),
      ),
      ProjectBlock.district => l.fleetProjectBlockDistrict,
      ProjectBlock.cash => fleetCashShortReason(context, cash, landCost),
      ProjectBlock.sites => l.fleetPlotBlockSites,
      ProjectBlock.fleet => l.fleetPlotBlockFleet(base.minHaul, base.minDig),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final balance = ref.watch(balanceProvider);
    final economy = ref.watch(economyProvider);
    final state = ref.watch(gameStateProvider);
    final plan = _planFor(balance, economy, state, type, districtId);
    final block = _block(balance, economy, state, plan);
    final reason = _reasonText(
      context,
      balance,
      block,
      state.company.cash,
      plan.landCost,
    );

    void start() {
      final feedback = ref.read(feedbackProvider)..buttonTap();
      final id = ref
          .read(gameActionsProvider)
          .startProject(type.id, districtId);
      if (id != null) {
        feedback.coin();
        onStarted(id);
        return;
      }
      final s = ref.read(gameStateProvider);
      final b = _block(balance, economy, s, plan);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            _reasonText(context, balance, b, s.company.cash, plan.landCost) ??
                l.fleetActionFailed,
          ),
        ),
      );
    }

    return SidePanel(
      scrollable: false,
      title: l.fleetNewProjectTitle(l.fleetProjectType(type.id)),
      action: PrimaryButton(
        expand: true,
        label: l.fleetStartProjectButton(formatMoney(context, plan.landCost)),
        onPressed: reason == null ? start : null,
      ),
      child: FleetPanelBody(
        children: [
          Wrap(
            spacing: FleetTokens.rowGap,
            runSpacing: FleetTokens.rowGap,
            children: [
              for (final id in districts)
                _DistrictChip(
                  label: _districtName(ref, id),
                  selected: id == districtId,
                  onTap: () {
                    ref.read(feedbackProvider).buttonTap();
                    onDistrict(id);
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSizes.gap),
          FleetInfoRow(
            label: l.fleetLandCostLabel,
            value: MoneyText(plan.landCost, size: FleetTokens.valueText),
          ),
          FleetInfoRow(
            label: l.fleetTotalInvestmentLabel,
            value: MoneyText(plan.totalInvestment, size: FleetTokens.valueText),
          ),
          FleetInfoRow(
            label: l.fleetEstRevenueLabel,
            value: MoneyText(plan.revenue, size: FleetTokens.valueText),
          ),
          FleetInfoRow(
            label: l.fleetEstProfitLabel,
            value: fleetValue(
              l.fleetEstProfitValue(
                formatMoney(context, plan.profit),
                fleetPercent(context, plan.returnOnInvestment),
              ),
              color: plan.profit >= 0 ? AppColors.profit : AppColors.loss,
            ),
          ),
          FleetInfoRow(
            label: l.fleetDistrictMultLabel,
            value: fleetValue(
              l.fleetMultValue(
                fleetMult(context, economy.districtPriceMult(districtId)),
              ),
            ),
          ),
          FleetInfoRow(
            label: l.fleetUnitsLabel,
            value: fleetValue('${plan.units}'),
          ),
          FleetInfoRow(
            label: l.fleetUnitPriceLabel,
            value: MoneyText(plan.unitPrice, size: FleetTokens.valueText),
          ),
          FleetInfoRow(
            label: l.fleetExcavationLabel,
            value: fleetValue(
              [
                _volume(context, type.volumeM3),
                formatMoney(context, plan.excavationCost),
              ].join(' · '),
            ),
          ),
          for (final ph in projectPaidPhases)
            FleetInfoRow(
              label: l.fleetStageLong(ph.name),
              value: fleetValue(
                [
                  formatMoney(context, plan.phaseCosts[ph] ?? 0),
                  _days(context, balance, plan.phaseSecs[ph] ?? 0),
                ].join(' · '),
              ),
            ),
          FleetInfoRow(
            label: l.fleetBuildTimeLabel,
            value: fleetValue(_days(context, balance, plan.buildSec)),
          ),
          FleetInfoRow(
            label: l.fleetSalesSpeedLabel,
            value: fleetValue(
              l.fleetSalesSpeedValue(
                fleetMult(
                  context,
                  salesPerDayFor(
                    baseSalesPerDay: type.salesPerDay,
                    districtMult: economy.districtPriceMult(districtId),
                    exponent: balance.projects.d('salesDistrictExponent'),
                  ),
                ),
              ),
            ),
          ),
          FleetNote(l.fleetNewProjectHint),
          if (reason != null) FleetNote(reason, color: AppColors.warning),
        ],
      ),
    );
  }
}

class _DistrictChip extends StatelessWidget {
  const _DistrictChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.yellow : AppColors.steel;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(FleetTokens.chipRadius),
        child: Container(
          height: FleetTokens.chipHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.gapMedium),
          decoration: BoxDecoration(
            color: selected ? AppColors.selectedTint : null,
            border: Border.all(color: color),
            borderRadius: BorderRadius.circular(FleetTokens.chipRadius),
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              maxLines: 1,
              style: bodyStyle(
                FleetTokens.bodyText,
                color: selected ? AppColors.text : AppColors.steel,
                weight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
