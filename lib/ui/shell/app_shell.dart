// Ajan 5 — yatay kabuk (Bölüm 6.1): üst şerit + sekme içeriği + alt simge menüsü.
// Giriş noktası sabit: AppShell().
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../kit/kit.dart';
import '../tutorial/tutorial_overlay.dart';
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

    return Scaffold(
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
    );
  }
}

// ── Üst şerit (36 px): kasa · seviye · sıra ─────────────────────────────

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
                const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: AppSizes.topBarIcon,
                  color: AppColors.yellow,
                ),
                const SizedBox(width: AppSizes.gap),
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
                  const SizedBox(width: AppSizes.gapMedium),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: AppSizes.topBarHeight,
                    ),
                    child: Builder(builder: b),
                  ),
                ],
                const Spacer(),
                _TopChip(
                  icon: Icons.trending_up_rounded,
                  text: l.uiTopLevel(level),
                  style: textStyle,
                ),
                const SizedBox(width: AppSizes.gapLarge),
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

// ── Alt simge menüsü (56 px, 5 sekme, ortalanmış) ──────────────────────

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
                  child: Icon(
                    shellTabIcon(tab),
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
