// Ajan 5 — yatay kabuk (Bölüm 6.1): üst şerit + sekme içeriği + alt simge menüsü.
// Giriş noktası sabit: AppShell().
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../company/company_class.dart';
import '../company/holding_page.dart';
import '../company/identity_page.dart';
import '../kit/kit.dart';
import '../map/city_explorer_page.dart';
import '../tutorial/tutorial_overlay.dart';
import 'next_goal.dart';
import 'tab_meta.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  /// Yalnızca açılmış sekmeler kurulur; kurulan sekme bir daha atılmaz
  /// (IndexedStack): sekme değişince sayfa durumu kaybolmaz.
  final Set<ShellTab> _built = {};

  /// İş Gücü sekmesinde görülmüş son aday günü (kabuk içi geçici durum).
  int? _seenCandidatesDay;

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(currentTabProvider);
    final pages = ref.watch(shellPagesProvider);
    final overlays = ref.watch(shellOverlaysProvider);
    _built.add(tab);
    if (tab == ShellTab.workforce) {
      // Sekme açıkken gelen adaylar da görülmüş sayılır.
      _seenCandidatesDay = ref.watch(
        gameStateProvider.select((s) => s.candidatesDay),
      );
    }

    final content = IndexedStack(
      index: tab.index,
      sizing: StackFit.expand,
      children: [
        for (final t in ShellTab.values)
          _built.contains(t)
              ? TickerMode(
                  enabled: t == tab,
                  child: ShellTabScope(
                    tab: t,
                    child: Builder(builder: pages[t]!),
                  ),
                )
              : const SizedBox.shrink(),
      ],
    );

    return UiScale(
      child: Scaffold(
        backgroundColor: AppColors.asphalt,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            Column(
              children: [
                const _TopBar(),
                Expanded(
                  // Çentik / yuvarlak köşe: güvenli alan her iki yanda.
                  child: SafeArea(top: false, bottom: false, child: content),
                ),
                _BottomNav(
                  selected: tab,
                  seenCandidatesDay: _seenCandidatesDay,
                ),
              ],
            ),
            const Positioned.fill(child: _IdentityInvite()),
            const Positioned.fill(child: TutorialOverlay()),
            // Kabuk yuvası: her katman kendi konumunu ve görünürlüğünü yönetir.
            if (overlays.isNotEmpty)
              Positioned.fill(
                child: Stack(
                  children: [for (final b in overlays) Builder(builder: b)],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Üst şerit (32 px): logo · kasa · hedef · firma sınıfı · sıra ─────────────────────────────

class _TopBar extends ConsumerWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cash = ref.watch(gameStateProvider.select((s) => s.company.cash));
    final level = ref.watch(gameStateProvider.select((s) => s.company.level));
    final total = ref.watch(
      gameStateProvider.select((s) => s.rivals.length + 1),
    );
    final economy = ref.watch(economyProvider);
    final rank = ref.watch(gameStateProvider.select(economy.playerRank));
    final actions = ref.watch(shellTopActionsProvider);
    final identity = ref.watch(gameStateProvider.select((s) => s.identity));
    final textStyle = displayStyle(AppSizes.topBarText);

    return ColoredBox(
      color: AppColors.bar,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: AppSizes.topBarHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.gapLarge),
            child: Row(
              children: [
                // Firma kimliği: küçük logo + ad (dokununca kimlik ekranı).
                Flexible(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => openIdentityPage(context),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CompanyLogo.of(identity, size: AppSizes.logoTopBar),
                        const SizedBox(width: AppSizes.gap - AppSizes.gapTiny),
                        Flexible(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppSizes.topBarNameMaxWidth,
                            ),
                            child: Text(
                              companyDisplayName(l, identity),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: bodyStyle(
                                AppSizes.statLabel,
                                color: AppColors.steel,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.gapMedium),
                const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: AppSizes.topBarIcon,
                  color: AppColors.yellow,
                ),
                const SizedBox(width: AppSizes.gapTiny),
                Semantics(
                  label: l.uiCompanyCash,
                  child: MoneyText(
                    cash,
                    size: AppSizes.topBarMoney,
                    countDownColor: AppColors.loss,
                  ),
                ),
                // Kabuk yuvası: kasanın sağında küçük eylem simgeleri.
                for (final b in actions) ...[
                  const SizedBox(width: AppSizes.gap),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: AppSizes.topBarHeight,
                    ),
                    child: Builder(builder: b),
                  ),
                ],
                const SizedBox(width: AppSizes.gapTiny),
                const CityMapButton(compact: true),
                const SizedBox(width: AppSizes.gapTiny),
                const Expanded(child: _GoalChip()),
                const SizedBox(width: AppSizes.gapMedium),
                _TopChip(
                  icon: Icons.workspace_premium_rounded,
                  text: l.uiTopClass(companyClassName(l, level)),
                  style: textStyle,
                  onTap: () => ref
                      .read(currentTabProvider.notifier)
                      .go(ShellTab.company),
                ),
                const SizedBox(width: AppSizes.gapMedium),
                _TopChip(
                  icon: Icons.emoji_events_rounded,
                  text: l.uiTopRank(rank, total),
                  style: textStyle,
                  onTap: () => ref
                      .read(currentTabProvider.notifier)
                      .go(ShellTab.company),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sonraki hedef rozeti (Bölüm 14.4): ince, tek satır; dokununca ilgili sekme.
class _GoalChip extends ConsumerWidget {
  const _GoalChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final balance = ref.watch(balanceProvider);
    final economy = ref.watch(economyProvider);
    final goal = ref.watch(
      gameStateProvider.select(
        (s) => nextGoalFor(
          s,
          balance,
          economy.playerRank(s),
          branchCash: economy.branchCashCost(s),
          branchReputation: economy.branchReputationCost(s),
        ),
      ),
    );
    final ready =
        goal.kind == NextGoalKind.perkReady ||
        goal.kind == NextGoalKind.branchReady;
    final text = switch (goal.kind) {
      NextGoalKind.level => switch (goal.need) {
        ClassNeed.m3 => l.uiGoalClassM3(
          companyClassName(l, goal.target),
          formatVolumeShort(context, goal.remaining),
        ),
        ClassNeed.turnover => l.uiGoalClassTurnover(
          companyClassName(l, goal.target),
          formatMoney(context, goal.remaining.round()),
        ),
        ClassNeed.reputation => l.uiGoalClassReputation(
          companyClassName(l, goal.target),
          goal.remaining.round(),
        ),
      },
      NextGoalKind.rank => l.uiGoalRank(
        goal.target,
        formatVolumeShort(context, goal.remainingM3),
      ),
      NextGoalKind.perk => l.uiGoalPerk(goal.target),
      NextGoalKind.perkReady => l.uiGoalPerkReady,
      NextGoalKind.branch => l.uiGoalBranch(goal.target),
      NextGoalKind.branchReady => l.uiGoalBranchReady,
      NextGoalKind.leader => l.uiGoalLeader,
    };
    final color = ready ? AppColors.yellow : AppColors.text;
    return Semantics(
      button: true,
      label: [l.uiGoalHint, text].join(': '),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          ref.read(feedbackProvider).buttonTap();
          if (goal.opensHolding) {
            openHoldingPage(context);
          } else {
            ref.read(currentTabProvider.notifier).go(goal.tab);
          }
        },
        child: SizedBox(
          height: AppSizes.topBarHeight,
          child: Align(
            alignment: Alignment.centerRight,
            widthFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.goalChipMaxWidth,
              ),
              child: Container(
                height: AppSizes.goalChipHeight,
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.gap),
                decoration: BoxDecoration(
                  color: AppColors.goalChip,
                  borderRadius: BorderRadius.circular(AppSizes.goalChipHeight),
                  border: Border.all(
                    color: ready ? AppColors.yellow : AppColors.divider,
                    width: AppSizes.cardBorder,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      goal.opensHolding
                          ? Icons.apartment_rounded
                          : goal.kind == NextGoalKind.branch ||
                                goal.kind == NextGoalKind.branchReady
                          ? Icons.add_business_rounded
                          : Icons.flag_rounded,
                      size: AppSizes.topBarIcon - AppSizes.cardBorder * 2,
                      color: AppColors.yellow,
                    ),
                    const SizedBox(width: AppSizes.gapTiny),
                    Flexible(
                      child: Text(
                        text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: bodyStyle(
                          AppSizes.goalText,
                          color: color,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// İlk hakedişten sonra bir kez, nazik kimlik daveti (Bölüm 14.2). Modal değil:
/// ana alanın sol altında küçük kart; sağ paneldeki ana düğmeyi örtmez.
/// İlk kullanım yönlendirmesi sürerken görünmez.
class _IdentityInvite extends ConsumerWidget {
  const _IdentityInvite();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final show = ref.watch(
      gameStateProvider.select(
        (s) =>
            s.company.stats.jobsCompleted >= 1 &&
            !s.identity.asked &&
            s.tutorialDone,
      ),
    );
    final l = AppLocalizations.of(context);
    final safe = MediaQuery.paddingOf(context);
    return Stack(
      children: [
        Positioned(
          left: safe.left + AppSizes.gapLarge,
          bottom: safe.bottom + AppSizes.bottomNavHeight + AppSizes.gapMedium,
          child: IgnorePointer(
            ignoring: !show,
            child: AnimatedOpacity(
              opacity: show ? 1 : 0,
              duration: AppDurations.tutorialFade,
              child: !show
                  ? const SizedBox.shrink()
                  : ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppSizes.inviteMaxWidth,
                      ),
                      child: Material(
                        color: AppColors.card,
                        elevation: AppSizes.tutorialElevation,
                        borderRadius: BorderRadius.circular(
                          AppSizes.buttonRadius,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(AppSizes.gapMedium),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              AppSizes.buttonRadius,
                            ),
                            border: Border.all(
                              color: AppColors.yellow,
                              width: AppSizes.cardBorder,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  const CompanyLogo(
                                    logoId: 0,
                                    colorIndex: 0,
                                    size: AppSizes.logoTopBar,
                                  ),
                                  const SizedBox(width: AppSizes.gap),
                                  Expanded(
                                    child: Text(
                                      l.uiIdentityInviteTitle,
                                      style: displayStyle(AppSizes.titleText),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSizes.gapTiny),
                              Text(
                                l.uiIdentityInviteBody,
                                style: bodyStyle(
                                  AppSizes.smallText,
                                  color: AppColors.steel,
                                ),
                              ),
                              const SizedBox(height: AppSizes.gap),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: () {
                                      final actions = ref.read(
                                        gameActionsProvider,
                                      );
                                      final identity = ref
                                          .read(gameStateProvider)
                                          .identity;
                                      actions.setIdentity(
                                        identity.copyWith(asked: true),
                                      );
                                    },
                                    child: Text(l.uiLater),
                                  ),
                                  const SizedBox(width: AppSizes.gap),
                                  Flexible(
                                    child: PrimaryButton(
                                      label: l.uiIdentityInviteTitle,
                                      icon: Icons.edit_rounded,
                                      feedback: true,
                                      onPressed: () =>
                                          openIdentityPage(context),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TopChip extends StatelessWidget {
  const _TopChip({
    required this.icon,
    required this.text,
    required this.style,
    this.onTap,
  });

  final IconData icon;
  final String text;
  final TextStyle style;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSizes.topBarIcon, color: AppColors.steel),
        const SizedBox(width: AppSizes.gapTiny),
        Text(text, style: style, maxLines: 1),
      ],
    );
    if (onTap == null) return row;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(height: AppSizes.topBarHeight, child: row),
    );
  }
}

// ── Alt simge menüsü (52 px, 7 sekme, ortalanmış) ──────────────────────

class _BottomNav extends ConsumerWidget {
  const _BottomNav({required this.selected, required this.seenCandidatesDay});

  final ShellTab selected;
  final int? seenCandidatesDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasPayment = ref.watch(
      gameStateProvider.select((s) => s.finishedJobs.isNotEmpty),
    );
    final balance = ref.watch(balanceProvider);
    // Başında eleman olmayan araç var mı / boştaki elemanla eşleşir mi.
    final (crewless, idleMatch) = ref.watch(
      gameStateProvider.select((s) {
        final needs = {
          for (final v in s.vehicles)
            if (!v.hasCrew) balance.vehicles[v.type]!.crew,
        };
        return (
          needs.isNotEmpty,
          s.staff.any((m) => m.vehicleId == null && needs.contains(m.role)),
        );
      }),
    );
    final today = localDayIndex(ref.read(clockProvider).nowMs());
    final newCandidates = ref.watch(
      gameStateProvider.select(
        (s) =>
            s.candidatesDay == today &&
            s.candidates.isNotEmpty &&
            s.candidatesDay != seenCandidatesDay,
      ),
    );
    final badges = {
      ShellTab.sites: hasPayment,
      ShellTab.fleet: crewless,
      ShellTab.workforce: newCandidates || idleMatch,
    };
    final l = AppLocalizations.of(context);
    final hints = {
      ShellTab.sites: l.uiSiteBadgeHint,
      ShellTab.fleet: l.uiFleetBadgeHint,
      ShellTab.workforce: newCandidates
          ? l.uiWorkforceBadgeHint
          : l.uiWorkforceIdleBadgeHint,
    };
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.bar,
        border: Border(
          top: BorderSide(color: AppColors.divider, width: AppSizes.cardBorder),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSizes.bottomNavHeight,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.bottomNavMaxWidth,
              ),
              child: Row(
                children: [
                  for (final tab in ShellTab.values)
                    Expanded(
                      child: _NavItem(
                        tab: tab,
                        selected: tab == selected,
                        badgeHint: (badges[tab] ?? false) ? hints[tab] : null,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends ConsumerWidget {
  const _NavItem({
    required this.tab,
    required this.selected,
    required this.badgeHint,
  });

  final ShellTab tab;
  final bool selected;

  /// null değilse simgenin köşesinde turuncu nokta; erişilebilirlik metni.
  final String? badgeHint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final color = selected ? AppColors.yellow : AppColors.steel;
    final label = shellTabLabel(l, tab);
    final badge = badgeHint != null;
    return Semantics(
      button: true,
      selected: selected,
      label: badge ? '$label, $badgeHint' : label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: () {
          if (selected) return;
          ref.read(feedbackProvider).buttonTap();
          ref.read(currentTabProvider.notifier).go(tab);
        },
        containedInkWell: true,
        highlightShape: BoxShape.rectangle,
        splashColor: AppColors.selectedTint,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AnimatedContainer(
              duration: AppDurations.tabSwitch,
              width: AppSizes.bottomNavIndicatorWidth,
              height: AppSizes.bottomNavIndicatorHeight,
              decoration: BoxDecoration(
                color: selected ? AppColors.yellow : Colors.transparent,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(AppSizes.bottomNavIndicatorHeight),
                ),
              ),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedSwitcher(
                  duration: AppDurations.tabSwitch,
                  child: ShellTabIcon(
                    tab,
                    key: ValueKey(selected),
                    size: AppSizes.bottomNavIcon,
                    color: color,
                  ),
                ),
                if (badge)
                  const Positioned(
                    top: AppSizes.badgeOffset,
                    right: AppSizes.badgeOffset,
                    child: _BadgeDot(),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.gapTiny),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: bodyStyle(
                  AppSizes.bottomNavLabel,
                  color: color,
                  weight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeDot extends StatelessWidget {
  const _BadgeDot();

  @override
  Widget build(BuildContext context) => Container(
    width: AppSizes.badgeDot,
    height: AppSizes.badgeDot,
    decoration: const BoxDecoration(
      color: AppColors.warning,
      shape: BoxShape.circle,
      border: Border.fromBorderSide(
        BorderSide(color: AppColors.bar, width: AppSizes.cardBorder),
      ),
    ),
  );
}
