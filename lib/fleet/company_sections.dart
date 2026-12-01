// Ajan 4 — Şirket sekmesine eklenen bölümler (yan işler + müteahhitlik).
// Liste adı sabit, lib/app bağlar.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import '../ui/kit/kit.dart';
import 'fleet_tokens.dart';
import 'widgets/construction_section.dart';
import 'widgets/fleet_widgets.dart';

final List<WidgetBuilder> fleetCompanySections = [
  (_) => const _DumpSiteSection(),
  (_) => const _QuarrySection(),
  (_) => const ConstructionSection(),
];

/// Yan iş kartı: simge + başlık + açıklama + durum satırları + kendi düğmesi.
class _SideBusinessCard extends StatelessWidget {
  const _SideBusinessCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.lines,
    required this.button,
    this.reason,
  });

  final IconData icon;
  final String title;
  final String description;
  final List<Widget> lines;
  final Widget button;
  final String? reason;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSizes.gap),
    child: GameCard(
      padding: fleetCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: FleetTokens.cardIcon, color: AppColors.yellow),
              const SizedBox(width: AppSizes.gap),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: displayStyle(FleetTokens.cardTitleText),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.gapTiny),
          FleetNote(description),
          // Durum satırları solda, düğme sağda: telefonda kart bir satır kısalır.
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...lines,
                    if (reason != null)
                      FleetNote(reason!, color: AppColors.warning),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.gapMedium),
              SizedBox(width: FleetTokens.sideButtonWidth, child: button),
            ],
          ),
        ],
      ),
    ),
  );
}

String _perSec(BuildContext context, double amount) =>
    AppLocalizations.of(context)
        .fleetPerSecValue(formatMoney(context, amount.round()));

class _DumpSiteSection extends ConsumerWidget {
  const _DumpSiteSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final balance = ref.watch(balanceProvider);
    final economy = ref.watch(economyProvider);
    final owned = ref.watch(gameStateProvider.select((s) => s.dumpSiteOwned));
    final cash = ref.watch(gameStateProvider.select((s) => s.company.cash));
    final income = balance.sideBusinesses
        .sub('dumpSite')
        .d('passiveIncomePerSec');

    if (owned) {
      return _SideBusinessCard(
        icon: Icons.landscape,
        title: l.fleetDumpSiteTitle,
        description: l.fleetDumpSiteDescription(
          formatMoney(context, balance.payment.i('dumpCostPerM3')),
        ),
        lines: [
          FleetInfoRow(
            label: l.fleetPassiveIncomeLabel,
            value: fleetValue(
              _perSec(context, income),
              color: AppColors.profit,
            ),
          ),
        ],
        button: PrimaryButton(label: l.fleetOwnedValue, onPressed: null),
      );
    }

    final price = economy.dumpSitePrice();
    final reason = fleetCashShortReason(context, cash, price);
    return _SideBusinessCard(
      icon: Icons.landscape,
      title: l.fleetDumpSiteTitle,
      description: l.fleetDumpSiteDescription(
        formatMoney(context, balance.payment.i('dumpCostPerM3')),
      ),
      lines: [
        FleetInfoRow(
          label: l.fleetPassiveIncomeLabel,
          value: fleetValue(_perSec(context, income)),
        ),
      ],
      reason: reason,
      button: PrimaryButton(
        label: l.fleetBuyButton(formatMoney(context, price)),
        onPressed: reason != null
            ? null
            : () => runFleetPurchase(context, ref, (a) => a.buyDumpSite()),
      ),
    );
  }
}

class _QuarrySection extends ConsumerWidget {
  const _QuarrySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final balance = ref.watch(balanceProvider);
    final economy = ref.watch(economyProvider);
    final level = ref.watch(gameStateProvider.select((s) => s.quarryLevel));
    final cash = ref.watch(gameStateProvider.select((s) => s.company.cash));
    final incomes = balance.sideBusinesses
        .sub('quarry')
        .dList('incomePerSecByLevel');
    final maxLevel = incomes.length;
    final cost = economy.quarryUpgradeCost(level);
    final reason = cost == null
        ? null
        : fleetCashShortReason(context, cash, cost);

    final String label;
    if (cost == null) {
      label = l.fleetMaxLevelButton;
    } else if (level == 0) {
      label = l.fleetBuyButton(formatMoney(context, cost));
    } else {
      label = l.fleetUpgradeButton(formatMoney(context, cost));
    }

    return _SideBusinessCard(
      icon: Icons.terrain,
      title: l.fleetQuarryTitle,
      description: l.fleetQuarryDescription,
      lines: [
        FleetInfoRow(
          label: l.fleetLevelLabel,
          value: level == 0
              ? fleetValue(l.fleetManagerLocked, color: AppColors.steel)
              : FleetLevelPips(level: level, max: maxLevel),
        ),
        if (level > 0)
          FleetInfoRow(
            label: l.fleetPassiveIncomeLabel,
            value: fleetValue(
              _perSec(context, incomes[level - 1]),
              color: AppColors.profit,
            ),
          ),
        if (level < maxLevel)
          FleetInfoRow(
            label: level == 0
                ? l.fleetManagerOnBuyLabel
                : l.fleetNextLevelLabel,
            value: fleetValue(_perSec(context, incomes[level])),
          ),
        FleetInfoRow(
          label: l.fleetTotalPassiveLabel,
          value: fleetValue(
            _perSec(
              context,
              economy.passiveIncomePerSec(ref.watch(gameStateProvider)),
            ),
          ),
        ),
      ],
      reason: reason,
      button: PrimaryButton(
        label: label,
        onPressed: cost == null || reason != null
            ? null
            : () => runFleetPurchase(context, ref, (a) => a.upgradeQuarry()),
      ),
    );
  }
}
