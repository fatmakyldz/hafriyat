// Ajan 5 — Merkez ofis ve garaj kartları (Bölüm 16.4). Ofis şantiye ve eleman sınırını,
// garaj araç sınırını belirler; bedel Economy.officeUpgradeCost / garageUpgradeCost.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../kit/kit.dart';

/// Ofis ve garaj yan yana.
class FacilityCards extends ConsumerWidget {
  const FacilityCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(gameStateProvider);
    final economy = ref.watch(economyProvider);
    final balance = ref.watch(balanceProvider);
    final actions = ref.read(gameActionsProvider);
    final office = balance.office;
    final garage = balance.garage;

    int? at(List<int> list, int index) =>
        index >= 0 && index < list.length ? list[index] : null;

    final sitesNext = at(office.iList('maxSitesByLevel'), s.officeLevel);
    final staffNext = at(office.iList('maxStaffByLevel'), s.officeLevel);
    final vehiclesNext = at(garage.iList('maxVehiclesByLevel'), s.garageLevel);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.uiFacilitiesBody,
          style: bodyStyle(AppSizes.captionText, color: AppColors.steel),
        ),
        const SizedBox(height: AppSizes.gapTiny),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _FacilityCard(
                  icon: Icons.business_rounded,
                  title: l.uiOfficeTitle,
                  level: s.officeLevel,
                  maxLevel: office.i('maxLevel'),
                  limits: l.uiOfficeLimits(
                    economy.siteCapacity(s),
                    economy.staffCapacity(s),
                  ),
                  next: sitesNext == null || staffNext == null
                      ? null
                      : l.uiOfficeLimits(sitesNext, staffNext),
                  cost: economy.officeUpgradeCost(s),
                  cash: s.company.cash,
                  onUpgrade: actions.upgradeOffice,
                ),
              ),
              const SizedBox(width: AppSizes.gap),
              Expanded(
                child: _FacilityCard(
                  icon: Icons.garage_rounded,
                  title: l.uiGarageTitle,
                  level: s.garageLevel,
                  maxLevel: garage.i('maxLevel'),
                  limits: l.uiGarageLimits(economy.vehicleCapacity(s)),
                  next: vehiclesNext == null
                      ? null
                      : l.uiGarageLimits(vehiclesNext),
                  cost: economy.garageUpgradeCost(s),
                  cash: s.company.cash,
                  onUpgrade: actions.upgradeGarage,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FacilityCard extends ConsumerWidget {
  const _FacilityCard({
    required this.icon,
    required this.title,
    required this.level,
    required this.maxLevel,
    required this.limits,
    required this.next,
    required this.cost,
    required this.cash,
    required this.onUpgrade,
  });

  final IconData icon;
  final String title;
  final int level;
  final int maxLevel;
  final String limits;

  /// Bir sonraki seviyenin sınırları; azamide null.
  final String? next;

  /// Bir sonraki seviyenin bedeli; azamide null.
  final int? cost;
  final int cash;
  final bool Function() onUpgrade;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final atMax = cost == null;
    final affordable = !atMax && cash >= cost!;
    return GameCard(
      padding: const EdgeInsets.all(AppSizes.gap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: AppSizes.facilityIcon, color: AppColors.yellow),
              const SizedBox(width: AppSizes.gap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: displayStyle(AppSizes.statValue),
                    ),
                    Text(
                      l.uiFacilityLevel(level, maxLevel),
                      maxLines: 1,
                      style: bodyStyle(
                        AppSizes.captionText,
                        color: AppColors.steel,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.gapTiny),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.progressHeight),
            child: LinearProgressIndicator(
              value: maxLevel <= 0 ? 1 : (level / maxLevel).clamp(0, 1),
              minHeight: AppSizes.progressHeightThin,
              color: AppColors.yellow,
              backgroundColor: AppColors.asphalt,
            ),
          ),
          const SizedBox(height: AppSizes.gapTiny),
          Text(
            limits,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: bodyStyle(AppSizes.smallText, weight: FontWeight.w600),
          ),
          Text(
            next == null ? l.uiFacilityMax : l.uiFacilityNext(next!),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: bodyStyle(
              AppSizes.captionText,
              color: next == null ? AppColors.profit : AppColors.steel,
            ),
          ),
          const Spacer(),
          const SizedBox(height: AppSizes.gap),
          if (!atMax)
            PrimaryButton(
              label: [
                l.uiFacilityUpgrade,
                formatMoney(context, cost!),
              ].join(' · '),
              icon: Icons.upgrade_rounded,
              expand: true,
              feedback: true,
              onPressed: affordable
                  ? () {
                      if (onUpgrade()) ref.read(feedbackProvider).coin();
                    }
                  : null,
            ),
        ],
      ),
    );
  }
}
