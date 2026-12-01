// Ajan 5 — Holding ekranı (Bölüm 14.4): İtibar bakiyesi ve 8 kalıcı holding yatırımı (devir yok).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../kit/kit.dart';

/// Holding ekranını kabuğun üstüne tam ekran açar.
Future<void> openHoldingPage(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const HoldingPage()));

/// Ekranda gösterilen yatırımlar. "Başlangıç kasası" sıfırlama olmadığı için etkisizdir
/// (Bölüm 14.4) ve gösterilmez.
final shownPerks = [
  for (final p in HoldingPerk.values)
    if (p != HoldingPerk.startCash) p,
];

String perkName(AppLocalizations l, HoldingPerk p) => switch (p) {
  HoldingPerk.digSpeed => l.uiPerkDigSpeed,
  HoldingPerk.haulSpeed => l.uiPerkHaulSpeed,
  HoldingPerk.tenderEdge => l.uiPerkTenderEdge,
  HoldingPerk.startCash => l.uiPerkStartCash,
  HoldingPerk.offlineCap => l.uiPerkOfflineCap,
  HoldingPerk.passiveIncome => l.uiPerkPassiveIncome,
  HoldingPerk.managerDiscount => l.uiPerkManagerDiscount,
  HoldingPerk.goldenChance => l.uiPerkGoldenChance,
};

String perkDescription(AppLocalizations l, HoldingPerk p) => switch (p) {
  HoldingPerk.digSpeed => l.uiPerkDigSpeedDesc,
  HoldingPerk.haulSpeed => l.uiPerkHaulSpeedDesc,
  HoldingPerk.tenderEdge => l.uiPerkTenderEdgeDesc,
  HoldingPerk.startCash => l.uiPerkStartCashDesc,
  HoldingPerk.offlineCap => l.uiPerkOfflineCapDesc,
  HoldingPerk.passiveIncome => l.uiPerkPassiveIncomeDesc,
  HoldingPerk.managerDiscount => l.uiPerkManagerDiscountDesc,
  HoldingPerk.goldenChance => l.uiPerkGoldenChanceDesc,
};

IconData perkIcon(HoldingPerk p) => switch (p) {
  HoldingPerk.digSpeed => Icons.construction_rounded,
  HoldingPerk.haulSpeed => Icons.local_shipping_rounded,
  HoldingPerk.tenderEdge => Icons.gavel_rounded,
  HoldingPerk.startCash => Icons.account_balance_wallet_rounded,
  HoldingPerk.offlineCap => Icons.bedtime_rounded,
  HoldingPerk.passiveIncome => Icons.savings_rounded,
  HoldingPerk.managerDiscount => Icons.badge_rounded,
  HoldingPerk.goldenChance => Icons.auto_awesome_rounded,
};

/// Yatırım etkisi metni: indirim eksi, diğerleri artı yüzde.
String perkEffectText(BuildContext context, HoldingPerk p, double effect) {
  final l = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).toString();
  final percent = NumberFormat('#,##0.#', locale).format(effect * 100);
  return p == HoldingPerk.managerDiscount
      ? l.uiPerkEffectMinus(percent)
      : l.uiPerkEffectPlus(percent);
}

class HoldingPage extends ConsumerWidget {
  const HoldingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      const FullScreenLayout(main: _HoldingMain(), panel: _ReputationPanel());
}

// ── Ana alan: göstergeler + yatırım kartları ───────────────────────────

class _HoldingMain extends ConsumerWidget {
  const _HoldingMain();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          title: l.uiHoldingTitle,
          trailing: const CloseIconButton(),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.gapLarge,
              AppSizes.gapMedium,
              AppSizes.gapLarge,
              AppSizes.gapLarge,
            ),
            children: [
              Row(
                children: [
                  const PlayerCompanyBadge(
                    logoSize: AppSizes.logoCard,
                    textSize: AppSizes.titleText,
                  ),
                ],
              ),
              SectionLabel(l.uiHoldingInvestments),
              LayoutBuilder(
                builder: (context, c) {
                  final columns =
                      ((c.maxWidth + AppSizes.gap) /
                              (AppSizes.perkCardWidth + AppSizes.gap))
                          .floor()
                          .clamp(1, shownPerks.length);
                  final width =
                      (c.maxWidth - AppSizes.gap * (columns - 1)) / columns;
                  return Wrap(
                    spacing: AppSizes.gap,
                    runSpacing: AppSizes.gap,
                    children: [
                      for (final p in shownPerks)
                        SizedBox(
                          width: width,
                          child: _PerkCard(perk: p),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PerkCard extends ConsumerWidget {
  const _PerkCard({required this.perk});

  final HoldingPerk perk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(gameStateProvider);
    final economy = ref.watch(economyProvider);
    final maxLevel = ref.watch(balanceProvider).perks.i('maxLevel');
    final level = state.holding.perk(perk);
    final cost = economy.perkCost(perk, level);
    final current = economy.perkEffect(perk, state);
    final next = cost == null
        ? null
        : economy.perkEffect(
            perk,
            state.copyWith(
              holding: state.holding.copyWith(
                perks: {...state.holding.perks, perk: level + 1},
              ),
            ),
          );
    final affordable = cost != null && state.holding.reputation >= cost;
    final effect = next == null
        ? perkEffectText(context, perk, current)
        : l.uiPerkEffectNext(
            perkEffectText(context, perk, current),
            perkEffectText(context, perk, next),
          );

    return GameCard(
      padding: const EdgeInsets.all(AppSizes.gap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                perkIcon(perk),
                size: AppSizes.topBarIcon,
                color: AppColors.yellow,
              ),
              const SizedBox(width: AppSizes.gapTiny),
              Expanded(
                child: Text(
                  perkName(l, perk),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: displayStyle(AppSizes.bodyText),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.gapTiny),
          Text(
            perkDescription(l, perk),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: bodyStyle(AppSizes.captionText, color: AppColors.steel),
          ),
          const SizedBox(height: AppSizes.gapTiny),
          Row(
            children: [
              Semantics(
                label: l.uiPerkLevel(level, maxLevel),
                excludeSemantics: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < maxLevel; i++)
                      Container(
                        width: AppSizes.perkPipSize,
                        height: AppSizes.perkPipSize,
                        margin: const EdgeInsets.only(right: AppSizes.gapTiny),
                        decoration: BoxDecoration(
                          color: i < level
                              ? AppColors.yellow
                              : AppColors.disabledFill,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
              const Spacer(),
              Flexible(
                flex: 4, // num-ok
                child: Text(
                  effect,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: displayStyle(
                    AppSizes.smallText,
                    color: AppColors.profit,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.gap),
          PrimaryButton(
            label: cost == null ? l.uiPerkMax : l.uiPerkCost(cost),
            icon: cost == null ? null : Icons.add_rounded,
            expand: true,
            onPressed: affordable
                ? () {
                    if (ref.read(gameActionsProvider).buyPerk(perk)) {
                      ref.read(feedbackProvider).coin();
                    }
                  }
                : null,
          ),
        ],
      ),
    );
  }
}

// ── Sağ panel: İtibar bakiyesi ─────────────────────────────────────────
// Holding devri (sıfırlama) v1.1'de kaldırıldı (kullanıcı kararı): yalnızca kalıcı
// yatırımlar ve İtibar bakiyesi kalır; İtibar biten işlerden gelir (Ajan 1).

class _ReputationPanel extends ConsumerWidget {
  const _ReputationPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final reputation = ref.watch(
      gameStateProvider.select((s) => s.holding.reputation),
    );
    return SidePanel(
      title: l.uiHoldingReputation,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.military_tech_rounded,
                size: AppSizes.logoTopBar,
                color: AppColors.yellow,
              ),
              const SizedBox(width: AppSizes.gap),
              Text(
                reputation.toString(),
                style: displayStyle(
                  AppSizes.headlineText,
                  color: AppColors.yellow,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.gap),
          Text(
            l.uiHoldingRepHint,
            style: bodyStyle(AppSizes.smallText, color: AppColors.steel),
          ),
        ],
      ),
    );
  }
}
