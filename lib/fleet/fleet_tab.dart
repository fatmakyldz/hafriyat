// Ajan 4 — Filo sekmesinin giriş noktası (adı ve imzası sabit, lib/app bağlar).
//
// Ana alan: "ne eksik" özeti, Filom (sahip olunan / kiralık araçlar), Satın al (7 tür).
// Sağ panel: seçili aracın / türün ayrıntısı, sağ altta ana eylem.
// Para hesabı motordadır (economy / gameActions); bu dosya yalnızca gösterir ve çağırır.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import '../ui/kit/kit.dart';
import 'fleet_tokens.dart';
import 'logic/fleet_summary.dart';
import 'widgets/fleet_widgets.dart';

class FleetTabPage extends ConsumerStatefulWidget {
  const FleetTabPage({super.key});

  @override
  ConsumerState<FleetTabPage> createState() => _FleetTabPageState();
}

class _FleetTabPageState extends ConsumerState<FleetTabPage> {
  String? _vehicleId;
  VehicleType? _buyType;

  void _selectVehicle(Vehicle v) => setState(() {
    _vehicleId = v.id;
    _buyType = null;
  });

  void _selectType(VehicleType t) => setState(() {
    _buyType = t;
    _vehicleId = null;
  });

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameStateProvider);
    final vehicles = state.vehicles;
    final selectedVehicle = _buyType != null
        ? null
        : (_vehicleId == null ? null : state.vehicleById(_vehicleId!)) ??
              vehicles.firstOrNull;
    final selectedType = selectedVehicle == null
        ? (_buyType ?? VehicleType.values.first)
        : null;

    return PanelLayout(
      main: _FleetList(
        vehicles: vehicles,
        selectedVehicleId: selectedVehicle?.id,
        selectedType: selectedType,
        onVehicle: _selectVehicle,
        onType: _selectType,
      ),
      panel: selectedVehicle != null
          ? _VehiclePanel(
              key: ValueKey(selectedVehicle.id),
              vehicle: selectedVehicle,
            )
          : _BuyPanel(key: ValueKey(selectedType), type: selectedType!),
    );
  }
}

// ── Ana alan ─────────────────────────────────────────────────────────

class _FleetList extends ConsumerWidget {
  const _FleetList({
    required this.vehicles,
    required this.selectedVehicleId,
    required this.selectedType,
    required this.onVehicle,
    required this.onType,
  });

  final List<Vehicle> vehicles;
  final String? selectedVehicleId;
  final VehicleType? selectedType;
  final ValueChanged<Vehicle> onVehicle;
  final ValueChanged<VehicleType> onType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final garage = CapacityUse.vehicles(
      ref.watch(gameStateProvider),
      ref.watch(economyProvider),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          title: l.fleetTitle,
          trailing: FleetCapacityBadge(
            text: l.fleetVehiclesCapacity(garage.used, garage.max),
            full: garage.full,
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSizes.gap),
            children: [
              const FleetCapacityCard(),
              FleetSectionTitle(l.fleetOwnedTitle),
              if (vehicles.isEmpty) FleetNote(l.fleetOwnedEmpty),
              for (final v in vehicles)
                Padding(
                  padding: const EdgeInsets.only(bottom: FleetTokens.rowGap),
                  child: _VehicleCard(
                    vehicle: v,
                    selected: v.id == selectedVehicleId,
                    onTap: () => onVehicle(v),
                  ),
                ),
              FleetSectionTitle(l.fleetShopTitle),
              for (final t in VehicleType.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: FleetTokens.rowGap),
                  child: _ShopCard(
                    type: t,
                    selected: t == selectedType,
                    onTap: () => onType(t),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

String fleetRoleName(AppLocalizations l, String role) => switch (role) {
  'haul' => l.fleetRoleHaul,
  'dig' => l.fleetRoleDig,
  'load' => l.fleetRoleLoad,
  _ => l.fleetRolePush,
};

class _VehicleCard extends ConsumerWidget {
  const _VehicleCard({
    required this.vehicle,
    required this.selected,
    required this.onTap,
  });

  final Vehicle vehicle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final balance = ref.watch(balanceProvider);
    final state = ref.watch(gameStateProvider);
    final spec = balance.vehicles[vehicle.type]!;
    final maxLevel = balance.upgrades.i('maxLevel');
    final crew = vehicle.staffId == null
        ? null
        : state.staffById(vehicle.staffId!);
    final job = vehicle.jobId == null ? null : state.jobById(vehicle.jobId!);

    final status = [
      if (crew == null)
        l.fleetNoCrew
      else
        l.fleetCrewValue(l.staffRoleName(crew.role), crew.stars),
      if (job == null) l.fleetIdle else l.fleetOnJob(l.jobTierName(job.tier)),
    ].join(' · ');

    return GameCard(
      padding: fleetCardPadding,
      selected: selected,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: FleetTokens.cardMinHeight),
        child: Row(
          children: [
            FleetSprite.vehicle(
              vehicle.type,
              spec,
              fallbackColor: crew == null ? AppColors.steel : AppColors.yellow,
              dimmed: crew == null,
            ),
            const SizedBox(width: AppSizes.gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          l.vehicleName(vehicle.type),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: displayStyle(FleetTokens.cardTitleText),
                        ),
                      ),
                      const SizedBox(width: AppSizes.gap),
                      FleetLevelPips(level: vehicle.level, max: maxLevel),
                      if (vehicle.rented) ...[
                        const SizedBox(width: AppSizes.gap),
                        FleetBadge(l.fleetRentedBadge),
                      ],
                      if (vehicle.leaseRemaining > 0) ...[
                        const SizedBox(width: AppSizes.gap),
                        FleetBadge(l.fleetLeaseBadge, color: AppColors.yellow),
                      ],
                    ],
                  ),
                  Text(
                    status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: bodyStyle(
                      FleetTokens.bodyText,
                      color: crew == null ? AppColors.warning : AppColors.steel,
                    ),
                  ),
                ],
              ),
            ),
            if (vehicle.leaseRemaining > 0) ...[
              const SizedBox(width: AppSizes.gap),
              MoneyText(
                vehicle.leaseRemaining,
                size: FleetTokens.valueText,
                color: AppColors.steel,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ShopCard extends ConsumerWidget {
  const _ShopCard({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final VehicleType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final spec = ref.watch(balanceProvider).vehicles[type]!;
    final price = ref.watch(economyProvider).vehiclePrice(type);
    final cash = ref.watch(gameStateProvider.select((s) => s.company.cash));
    return GameCard(
      padding: fleetCardPadding,
      selected: selected,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: FleetTokens.cardMinHeight),
        child: Row(
          children: [
            FleetSprite.vehicle(type, spec),
            const SizedBox(width: AppSizes.gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.vehicleName(type),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: displayStyle(FleetTokens.cardTitleText),
                  ),
                  Text(
                    [
                      fleetRoleName(l, spec.role),
                      _specStat(context, l, spec),
                    ].join(' · '),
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
            MoneyText(
              price,
              size: FleetTokens.valueText,
              color: cash >= price ? AppColors.text : AppColors.steel,
            ),
          ],
        ),
      ),
    );
  }
}

/// Türün temel katkısı: taşıma / kazma hızı ya da yüzde artış.
String _specStat(BuildContext context, AppLocalizations l, VehicleSpec spec) {
  if (spec.haulM3PerSec > 0) {
    return l.fleetStatHaul(fleetRate(context, spec.haulM3PerSec));
  }
  if (spec.digM3PerSec > 0) {
    return l.fleetStatDig(fleetRate(context, spec.digM3PerSec));
  }
  if (spec.haulBoost > 0) {
    return l.fleetStatHaulBoost(fleetPercent(context, spec.haulBoost));
  }
  return l.fleetStatSiteBoost(fleetPercent(context, spec.siteBoost));
}

/// Seviyeye göre katkı (upgrades.statBonusPerLevel). Gösterim içindir; hız motorda hesaplanır.
String _levelStat(
  BuildContext context,
  AppLocalizations l,
  VehicleSpec spec,
  BalanceConfig balance,
  int level,
) {
  final mult = 1 + balance.upgrades.d('statBonusPerLevel') * (level - 1);
  if (spec.haulM3PerSec > 0) {
    return l.fleetStatHaul(fleetRate(context, spec.haulM3PerSec * mult));
  }
  if (spec.digM3PerSec > 0) {
    return l.fleetStatDig(fleetRate(context, spec.digM3PerSec * mult));
  }
  return l.fleetStatLevelBonus(fleetPercent(context, mult - 1));
}

// ── Sağ panel: sahip olunan araç ─────────────────────────────────────

class _VehiclePanel extends ConsumerWidget {
  const _VehiclePanel({super.key, required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final balance = ref.watch(balanceProvider);
    final economy = ref.watch(economyProvider);
    final state = ref.watch(gameStateProvider);
    final spec = balance.vehicles[vehicle.type]!;
    final maxLevel = balance.upgrades.i('maxLevel');
    final maxStars = balance.staff.i('maxStars');
    final cash = state.company.cash;
    final crew = vehicle.staffId == null
        ? null
        : state.staffById(vehicle.staffId!);
    final job = vehicle.jobId == null ? null : state.jobById(vehicle.jobId!);

    // Yükseltme her araçta (kirada da serbest); kiralıksa ayrıca "Satın al".
    final upgradeCost = economy.upgradeCost(vehicle);
    final String upgradeLabel;
    final VoidCallback? onUpgrade;
    if (upgradeCost == null) {
      upgradeLabel = l.fleetMaxLevelButton;
      onUpgrade = null;
    } else {
      upgradeLabel = l.fleetUpgradeButton(formatMoney(context, upgradeCost));
      onUpgrade = fleetCashShortReason(context, cash, upgradeCost) != null
          ? null
          : () => runFleetPurchase(
              context,
              ref,
              (a) => a.upgradeVehicle(vehicle.id),
            );
    }
    final String? reason = upgradeCost == null
        ? l.fleetMaxLevelReason
        : fleetCashShortReason(context, cash, upgradeCost);
    final buyOutPrice = vehicle.rented
        ? economy.vehiclePrice(vehicle.type)
        : null;
    final VoidCallback? onBuyOut =
        buyOutPrice == null ||
            fleetCashShortReason(context, cash, buyOutPrice) != null
        ? null
        : () =>
              runFleetPurchase(context, ref, (a) => a.buyOutRental(vehicle.id));

    return SidePanel(
      scrollable: false,
      title: l.vehicleName(vehicle.type),
      action: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (crew == null) ...[
            PrimaryButton(
              expand: true,
              color: AppColors.warning,
              icon: Icons.engineering,
              label: l.fleetGoWorkforceButton,
              onPressed: () {
                ref.read(feedbackProvider).buttonTap();
                ref.read(currentTabProvider.notifier).go(ShellTab.workforce);
              },
            ),
            const SizedBox(height: AppSizes.gap),
          ],
          if (buyOutPrice != null) ...[
            PrimaryButton(
              expand: true,
              color: AppColors.steel,
              label: l.fleetBuyOutButton(formatMoney(context, buyOutPrice)),
              onPressed: onBuyOut,
            ),
            const SizedBox(height: AppSizes.gap),
          ],
          PrimaryButton(
            expand: true,
            label: upgradeLabel,
            onPressed: onUpgrade,
          ),
        ],
      ),
      child: FleetPanelBody(
        children: [
          FleetSprite.vehicle(
            vehicle.type,
            spec,
            width: double.infinity,
            height: FleetTokens.panelSpriteHeight,
            fallbackColor: crew == null ? AppColors.steel : AppColors.yellow,
            dimmed: crew == null,
          ),
          const SizedBox(height: AppSizes.gap),
          FleetInfoRow(
            label: l.fleetRoleLabel,
            value: fleetValue(fleetRoleName(l, spec.role)),
          ),
          FleetInfoRow(
            label: l.fleetLevelLabel,
            value: fleetValue(l.fleetLevelValue(vehicle.level, maxLevel)),
          ),
          FleetInfoRow(
            label: l.fleetStatLabel,
            value: fleetValue(
              _levelStat(context, l, spec, balance, vehicle.level),
            ),
          ),
          if (vehicle.level < maxLevel)
            FleetInfoRow(
              label: l.fleetNextLevelLabel,
              value: fleetValue(
                _levelStat(context, l, spec, balance, vehicle.level + 1),
                color: AppColors.profit,
              ),
            ),
          FleetInfoRow(
            label: l.fleetCrewLabel,
            value: crew == null
                ? fleetValue(l.fleetNoCrew, color: AppColors.warning)
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      fleetValue(l.staffRoleName(crew.role)),
                      const SizedBox(width: AppSizes.gapTiny),
                      FleetStars(stars: crew.stars, max: maxStars),
                    ],
                  ),
          ),
          FleetInfoRow(
            label: l.fleetJobLabel,
            value: fleetValue(
              job == null ? l.fleetIdle : l.jobTierName(job.tier),
            ),
          ),
          FleetInfoRow(
            label: l.fleetOwnershipLabel,
            value: fleetValue(
              vehicle.rented ? l.fleetRentedBadge : l.fleetOwnedValue,
            ),
          ),
          if (vehicle.rented)
            FleetNote(
              l.fleetRentedHint(formatMoney(context, spec.rentPerSec.round())),
            ),
          if (vehicle.leaseRemaining > 0) ...[
            FleetInfoRow(
              label: l.fleetLeaseRemainingLabel,
              value: MoneyText(
                vehicle.leaseRemaining,
                size: FleetTokens.valueText,
              ),
            ),
            FleetNote(
              l.fleetLeaseDeductionHint(
                fleetPercent(context, balance.lease.d('deductionFraction')),
              ),
            ),
          ],
          if (crew == null)
            FleetNote(
              l.fleetCrewNeededHint(l.staffRoleName(spec.crew)),
              color: AppColors.warning,
            ),
          if (reason != null) FleetNote(reason, color: AppColors.warning),
        ],
      ),
    );
  }
}

// ── Sağ panel: satın alınacak tür ────────────────────────────────────

class _BuyPanel extends ConsumerWidget {
  const _BuyPanel({super.key, required this.type});

  final VehicleType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final balance = ref.watch(balanceProvider);
    final economy = ref.watch(economyProvider);
    final state = ref.watch(gameStateProvider);
    final cash = state.company.cash;
    final spec = balance.vehicles[type]!;
    final price = economy.vehiclePrice(type);
    final down = economy.leaseDownPayment(type);
    final garage = CapacityUse.vehicles(state, economy);
    final cashReason = fleetCashShortReason(context, cash, price);
    final leaseReason = fleetCashShortReason(context, cash, down);

    return SidePanel(
      scrollable: false,
      title: l.vehicleName(type),
      action: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            expand: true,
            color: AppColors.steel,
            label: l.fleetLeaseButton(formatMoney(context, down)),
            onPressed: leaseReason != null || garage.full
                ? null
                : () => runFleetPurchase(
                    context,
                    ref,
                    (a) => a.buyVehicle(type, lease: true),
                  ),
          ),
          const SizedBox(height: AppSizes.gap),
          PrimaryButton(
            expand: true,
            label: l.fleetBuyButton(formatMoney(context, price)),
            onPressed: cashReason != null || garage.full
                ? null
                : () =>
                      runFleetPurchase(context, ref, (a) => a.buyVehicle(type)),
          ),
        ],
      ),
      child: FleetPanelBody(
        children: [
          FleetSprite.vehicle(
            type,
            spec,
            width: double.infinity,
            height: FleetTokens.panelSpriteHeight,
          ),
          const SizedBox(height: AppSizes.gap),
          FleetInfoRow(
            label: l.fleetRoleLabel,
            value: fleetValue(fleetRoleName(l, spec.role)),
          ),
          FleetInfoRow(
            label: l.fleetStatLabel,
            value: fleetValue(_specStat(context, l, spec)),
          ),
          FleetInfoRow(
            label: l.fleetCrewLabel,
            value: fleetValue(l.staffRoleName(spec.crew)),
          ),
          FleetInfoRow(
            label: l.fleetPriceLabel,
            value: MoneyText(price, size: FleetTokens.valueText),
          ),
          FleetInfoRow(
            label: l.fleetLeaseDownLabel,
            value: MoneyText(down, size: FleetTokens.valueText),
          ),
          FleetInfoRow(
            label: l.fleetLeaseRestLabel,
            value: MoneyText(price - down, size: FleetTokens.valueText),
          ),
          FleetNote(
            l.fleetLeaseHint(
              fleetPercent(context, balance.lease.d('downPaymentFraction')),
              fleetPercent(context, balance.lease.d('deductionFraction')),
            ),
          ),
          FleetNote(l.fleetBuyCrewHint(l.staffRoleName(spec.crew))),
          if (garage.full)
            FleetCapacityFullNote(
              text: l.fleetGarageFull(garage.used, garage.max),
              buttonLabel: l.fleetGoGarageButton,
            )
          else if (cashReason != null)
            FleetNote(
              leaseReason == null ? l.fleetLeaseOnlyHint : cashReason,
              color: AppColors.warning,
            ),
        ],
      ),
    );
  }
}
