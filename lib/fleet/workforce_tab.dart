// Ajan 4 — İş Gücü sekmesinin giriş noktası (adı ve imzası sabit, lib/app bağlar).
//
// Ana alan: "ne eksik" özeti, Bugünün adayları, Elemanlarım, Yönetici kartları.
// Sağ panel: seçili adayın / elemanın / kartın ayrıntısı ve ana eylem.
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import '../ui/kit/kit.dart';
import 'fleet_tokens.dart';
import 'logic/candidates.dart';
import 'widgets/fleet_widgets.dart';

/// Sağ paneldeki seçim: aday, eleman ya da yönetici kartı.
sealed class _Selection {
  const _Selection();
}

class _CandidateSel extends _Selection {
  const _CandidateSel(this.id);
  final String id;
}

class _StaffSel extends _Selection {
  const _StaffSel(this.id);
  final String id;
}

class _ManagerSel extends _Selection {
  const _ManagerSel(this.type);
  final ManagerType type;
}

class WorkforceTabPage extends ConsumerStatefulWidget {
  const WorkforceTabPage({super.key});

  @override
  ConsumerState<WorkforceTabPage> createState() => _WorkforceTabPageState();
}

class _WorkforceTabPageState extends ConsumerState<WorkforceTabPage> {
  final _random = Random();
  _Selection? _selection;
  bool _fillScheduled = false;

  int _today() => localDayIndex(ref.read(clockProvider).nowMs());

  /// Gün değiştiyse günün adaylarını üretip yazar (çizim sırasında durum değiştirilmez).
  void _scheduleCandidates() {
    if (_fillScheduled) return;
    _fillScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fillScheduled = false;
      if (!mounted) return;
      final today = _today();
      if (!needsCandidates(ref.read(gameStateProvider), today)) return;
      final balance = ref.read(balanceProvider);
      final actions = ref.read(gameActionsProvider);
      actions.setCandidates(
        generateCandidates(
          count: balance.staff.i('dailyCandidates'),
          maxStars: balance.staff.i('maxStars'),
          random: _random,
          newId: actions.newId,
        ),
        today,
      );
    });
  }

  /// Seçim geçersizse (aday işe alındı vb.) ilk uygun öğeye düşer.
  _Selection _resolve(GameState state) {
    final sel = _selection;
    switch (sel) {
      case _CandidateSel(:final id)
          when state.candidates.any((c) => c.id == id):
        return sel;
      case _StaffSel(:final id) when state.staffById(id) != null:
        return sel;
      case _ManagerSel():
        return sel;
      default:
        final c = state.candidates.firstOrNull;
        if (c != null) return _CandidateSel(c.id);
        return _ManagerSel(ManagerType.values.first);
    }
  }

  void _select(_Selection s) => setState(() => _selection = s);

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameStateProvider);
    if (needsCandidates(state, _today())) _scheduleCandidates();
    final sel = _resolve(state);

    final Widget panel = switch (sel) {
      _CandidateSel(:final id) => _CandidatePanel(
        key: ValueKey(id),
        candidate: state.candidates.firstWhere((c) => c.id == id),
      ),
      _StaffSel(:final id) => _StaffPanel(
        key: ValueKey(id),
        staff: state.staffById(id)!,
      ),
      _ManagerSel(:final type) => _ManagerPanel(
        key: ValueKey(type),
        type: type,
      ),
    };

    return PanelLayout(
      main: _WorkforceList(selection: sel, onSelect: _select),
      panel: panel,
    );
  }
}

// ── Ana alan ─────────────────────────────────────────────────────────

class _WorkforceList extends ConsumerWidget {
  const _WorkforceList({required this.selection, required this.onSelect});

  final _Selection selection;
  final ValueChanged<_Selection> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(gameStateProvider);
    final sel = selection;

    Widget spaced(Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.gap),
      child: child,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(title: l.fleetWorkforceTitle),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSizes.gap),
            children: [
              const FleetCapacityCard(),
              FleetSectionTitle(l.fleetCandidatesTitle),
              if (state.candidates.isEmpty) FleetNote(l.fleetCandidatesEmpty),
              for (final c in state.candidates)
                spaced(
                  _PersonCard(
                    person: c,
                    candidate: true,
                    selected: sel is _CandidateSel && sel.id == c.id,
                    onTap: () => onSelect(_CandidateSel(c.id)),
                  ),
                ),
              FleetSectionTitle(l.fleetStaffTitle),
              if (state.staff.isEmpty) FleetNote(l.fleetStaffEmpty),
              for (final s in state.staff)
                spaced(
                  _PersonCard(
                    person: s,
                    candidate: false,
                    selected: sel is _StaffSel && sel.id == s.id,
                    onTap: () => onSelect(_StaffSel(s.id)),
                  ),
                ),
              FleetSectionTitle(l.fleetManagersTitle),
              Wrap(
                spacing: AppSizes.gap,
                runSpacing: AppSizes.gap,
                children: [
                  for (final t in ManagerType.values)
                    _ManagerCardTile(
                      type: t,
                      selected: sel is _ManagerSel && sel.type == t,
                      onTap: () => onSelect(_ManagerSel(t)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

IconData _roleIcon(StaffRole role) => switch (role) {
  StaffRole.driver => Icons.person,
  StaffRole.operator => Icons.engineering,
};

class _PersonCard extends ConsumerWidget {
  const _PersonCard({
    required this.person,
    required this.candidate,
    required this.selected,
    required this.onTap,
  });

  final Staff person;
  final bool candidate;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(gameStateProvider);
    final maxStars = ref.watch(balanceProvider).staff.i('maxStars');
    final vehicle = person.vehicleId == null
        ? null
        : state.vehicleById(person.vehicleId!);

    final Widget trailing;
    if (candidate) {
      trailing = MoneyText(
        ref.watch(economyProvider).hireCost(person.stars),
        size: FleetTokens.valueText,
        color: AppColors.text,
      );
    } else {
      trailing = Text(
        vehicle == null ? l.fleetStaffIdle : l.vehicleName(vehicle.type),
        maxLines: 1,
        style: bodyStyle(
          AppSizes.smallText,
          color: vehicle == null ? AppColors.warning : AppColors.steel,
        ),
      );
    }

    return GameCard(
      selected: selected,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
        child: Row(
          children: [
            Icon(
              _roleIcon(person.role),
              size: FleetTokens.cardIcon,
              color: candidate ? AppColors.steel : AppColors.yellow,
            ),
            const SizedBox(width: AppSizes.gapMedium),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      l.staffRoleName(person.role),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: displayStyle(FleetTokens.cardTitleText),
                    ),
                  ),
                  const SizedBox(width: AppSizes.gap),
                  FleetStars(stars: person.stars, max: maxStars),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.gap),
            Flexible(child: trailing),
          ],
        ),
      ),
    );
  }
}

class _ManagerCardTile extends ConsumerWidget {
  const _ManagerCardTile({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final ManagerType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final card = ref.watch(gameStateProvider.select((s) => s.manager(type)));
    final maxLevel = ref.watch(balanceProvider).managers.i('maxLevel');
    return SizedBox(
      width: FleetTokens.managerCardWidth,
      height: FleetTokens.managerCardHeight,
      child: GameCard(
        selected: selected,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  managerIcon(type),
                  size: FleetTokens.cardIcon,
                  color: card.owned ? AppColors.yellow : AppColors.steel,
                ),
                const Spacer(),
                if (!card.owned) FleetBadge(l.fleetManagerLocked),
              ],
            ),
            const SizedBox(height: AppSizes.gapTiny),
            Text(
              l.managerName(type),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: displayStyle(FleetTokens.cardTitleText),
            ),
            const Spacer(),
            FleetLevelPips(level: card.level, max: maxLevel),
          ],
        ),
      ),
    );
  }
}

IconData managerIcon(ManagerType type) => switch (type) {
  ManagerType.siteChief => Icons.construction,
  ManagerType.accountant => Icons.calculate,
  ManagerType.tenderExpert => Icons.gavel,
  ManagerType.logisticsChief => Icons.route,
};

/// Kartın [level] seviyesindeki etkisi (kısa metin; sayılar balance.json'dan).
String managerEffect(
  BuildContext context,
  AppLocalizations l,
  BalanceConfig balance,
  ManagerType type,
  int level,
) {
  double atLevel(String key) {
    final list = balance.managers.sub(type.name).dList(key);
    return list[(level - 1).clamp(0, list.length - 1)];
  }

  return switch (type) {
    ManagerType.siteChief => l.fleetManagerEffectSiteChief(
      Duration(seconds: balance.clock.i('offlineCapSec')).inHours,
    ),
    ManagerType.accountant => l.fleetManagerEffectAccountant(
      fleetPercent(context, atLevel('expenseCutByLevel')),
    ),
    ManagerType.tenderExpert => l.fleetManagerEffectTenderExpert,
    ManagerType.logisticsChief => l.fleetManagerEffectLogistics(
      fleetPercent(context, atLevel('haulBoostByLevel')),
    ),
  };
}

// ── Sağ panel ────────────────────────────────────────────────────────

class _CandidatePanel extends ConsumerWidget {
  const _CandidatePanel({super.key, required this.candidate});

  final Staff candidate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final balance = ref.watch(balanceProvider);
    final state = ref.watch(gameStateProvider);
    final cost = ref.watch(economyProvider).hireCost(candidate.stars);
    final reason = fleetCashShortReason(context, state.company.cash, cost);
    final role = candidate.role;
    final hasSeat = state.vehicles.any(
      (v) => !v.hasCrew && balance.vehicles[v.type]!.crew == role,
    );

    return SidePanel(
      title: l.staffRoleName(role),
      action: PrimaryButton(
        expand: true,
        label: l.fleetHireButton(formatMoney(context, cost)),
        onPressed: reason != null
            ? null
            : () => runFleetPurchase(
                context,
                ref,
                (a) => a.hireStaff(candidate.id),
              ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FleetInfoRow(
            label: l.fleetStarsLabelShort,
            value: FleetStars(
              stars: candidate.stars,
              max: balance.staff.i('maxStars'),
              size: FleetTokens.panelStarIcon,
            ),
          ),
          FleetInfoRow(
            label: l.fleetSpeedLabel,
            value: fleetValue(
              l.fleetSpeedValue(
                fleetMult(
                  context,
                  starValue(balance, 'speedByStars', candidate.stars),
                ),
              ),
            ),
          ),
          FleetInfoRow(
            label: l.fleetWageLabel,
            value: fleetValue(
              l.fleetPerSecValue(
                formatMoney(
                  context,
                  starValue(
                    balance,
                    'wagePerSecByStars',
                    candidate.stars,
                  ).round(),
                ),
              ),
            ),
          ),
          FleetInfoRow(
            label: l.fleetHireCostLabel,
            value: MoneyText(cost, size: FleetTokens.valueText),
          ),
          FleetNote(
            hasSeat
                ? l.fleetHireAutoAssign
                : l.fleetHireNoSeat(l.staffRoleName(role)),
            color: hasSeat ? AppColors.steel : AppColors.warning,
          ),
          FleetNote(l.fleetCandidatesDailyHint),
          if (reason != null) FleetNote(reason, color: AppColors.warning),
        ],
      ),
    );
  }
}

class _StaffPanel extends ConsumerWidget {
  const _StaffPanel({super.key, required this.staff});

  final Staff staff;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final balance = ref.watch(balanceProvider);
    final state = ref.watch(gameStateProvider);
    final vehicle = staff.vehicleId == null
        ? null
        : state.vehicleById(staff.vehicleId!);
    final job = vehicle?.jobId == null ? null : state.jobById(vehicle!.jobId!);

    return SidePanel(
      title: l.staffRoleName(staff.role),
      action: vehicle != null
          ? null
          : PrimaryButton(
              expand: true,
              icon: Icons.local_shipping,
              label: l.fleetGoFleetButton,
              onPressed: () {
                ref.read(feedbackProvider).buttonTap();
                ref.read(currentTabProvider.notifier).go(ShellTab.fleet);
              },
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FleetInfoRow(
            label: l.fleetStarsLabelShort,
            value: FleetStars(
              stars: staff.stars,
              max: balance.staff.i('maxStars'),
              size: FleetTokens.panelStarIcon,
            ),
          ),
          FleetInfoRow(
            label: l.fleetSpeedLabel,
            value: fleetValue(
              l.fleetSpeedValue(
                fleetMult(
                  context,
                  starValue(balance, 'speedByStars', staff.stars),
                ),
              ),
            ),
          ),
          FleetInfoRow(
            label: l.fleetWageLabel,
            value: fleetValue(
              l.fleetPerSecValue(
                formatMoney(
                  context,
                  starValue(balance, 'wagePerSecByStars', staff.stars).round(),
                ),
              ),
            ),
          ),
          FleetInfoRow(
            label: l.fleetVehicleLabel,
            value: fleetValue(
              vehicle == null ? l.fleetStaffIdle : l.vehicleName(vehicle.type),
              color: vehicle == null ? AppColors.warning : AppColors.text,
            ),
          ),
          FleetInfoRow(
            label: l.fleetJobLabel,
            value: fleetValue(
              job == null ? l.fleetIdle : l.jobTierName(job.tier),
            ),
          ),
          if (vehicle == null) FleetNote(l.fleetStaffIdleHint),
        ],
      ),
    );
  }
}

class _ManagerPanel extends ConsumerWidget {
  const _ManagerPanel({super.key, required this.type});

  final ManagerType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final balance = ref.watch(balanceProvider);
    final state = ref.watch(gameStateProvider);
    final card = state.manager(type);
    final maxLevel = balance.managers.i('maxLevel');
    final cost = ref.watch(economyProvider).managerUpgradeCost(type, state);
    final reason = cost == null
        ? l.fleetMaxLevelReason
        : fleetCashShortReason(context, state.company.cash, cost);

    final String label;
    if (cost == null) {
      label = l.fleetMaxLevelButton;
    } else if (card.owned) {
      label = l.fleetUpgradeButton(formatMoney(context, cost));
    } else {
      label = l.fleetManagerBuyButton(formatMoney(context, cost));
    }

    return SidePanel(
      title: l.managerName(type),
      action: PrimaryButton(
        expand: true,
        label: label,
        onPressed: reason != null
            ? null
            : () =>
                  runFleetPurchase(context, ref, (a) => a.upgradeManager(type)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FleetInfoRow(
            label: l.fleetLevelLabel,
            value: card.owned
                ? fleetValue(l.fleetLevelValue(card.level, maxLevel))
                : fleetValue(l.fleetManagerLocked, color: AppColors.steel),
          ),
          if (card.owned) ...[
            FleetSectionTitle(l.fleetManagerNowLabel),
            FleetNote(
              managerEffect(context, l, balance, type, card.level),
              color: AppColors.text,
            ),
          ],
          if (card.level < maxLevel) ...[
            FleetSectionTitle(
              card.owned ? l.fleetNextLevelLabel : l.fleetManagerOnBuyLabel,
            ),
            FleetNote(
              managerEffect(context, l, balance, type, card.level + 1),
              color: AppColors.profit,
            ),
          ],
          if (cost != null)
            FleetInfoRow(
              label: l.fleetPriceLabel,
              value: MoneyText(cost, size: FleetTokens.valueText),
            ),
          if (reason != null && cost != null)
            FleetNote(reason, color: AppColors.warning),
        ],
      ),
    );
  }
}
