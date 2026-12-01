// Ajan 6 — üst şerit simgeleri: çark, görevler, başarımlar, dükkân (shellTopActionsProvider).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/kit/kit.dart';
import '../logic/rewards.dart';
import '../meta_tokens.dart';
import 'achievements_page.dart';
import 'missions_page.dart';
import 'shop_page.dart';
import 'wheel_page.dart';

class _TopIcon extends StatelessWidget {
  const _TopIcon({
    required this.icon,
    required this.tooltip,
    required this.dot,
    required this.page,
  });

  final IconData icon;
  final String tooltip;
  final bool dot;
  final WidgetBuilder page;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tooltip,
    child: InkResponse(
      radius: MetaTokens.topIconBox / 2,
      onTap: () =>
          Navigator.of(context).push(MaterialPageRoute<void>(builder: page)),
      child: SizedBox.square(
        dimension: MetaTokens.topIconBox,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: MetaTokens.topIcon, color: AppColors.yellow),
            if (dot)
              const Positioned(
                top: MetaTokens.dotInset,
                right: MetaTokens.dotInset,
                child: SizedBox.square(
                  dimension: MetaTokens.dot,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.warning,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class WheelTopAction extends ConsumerWidget {
  const WheelTopAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(balanceProvider);
    final ready = ref.watch(
      gameStateProvider.select((s) => freeSpinsLeft(balance, s.daily) > 0),
    );
    return _TopIcon(
      icon: Icons.casino_rounded,
      tooltip: AppLocalizations.of(context).metaWheelTooltip,
      dot: ready,
      page: (_) => const WheelPage(),
    );
  }
}

class MissionsTopAction extends ConsumerWidget {
  const MissionsTopAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final claimable = ref.watch(
      gameStateProvider.select(
        (s) => s.daily.missions.any((m) => !m.claimed && missionComplete(m, s)),
      ),
    );
    return _TopIcon(
      icon: Icons.assignment_turned_in_rounded,
      tooltip: AppLocalizations.of(context).metaMissionsTooltip,
      dot: claimable,
      page: (_) => const MissionsPage(),
    );
  }
}

class ShopTopAction extends StatelessWidget {
  const ShopTopAction({super.key});

  @override
  Widget build(BuildContext context) => _TopIcon(
    icon: Icons.storefront_rounded,
    tooltip: AppLocalizations.of(context).metaShopTooltip,
    dot: false,
    page: (_) => const ShopPage(),
  );
}

class AchievementsTopAction extends StatelessWidget {
  const AchievementsTopAction({super.key});

  @override
  Widget build(BuildContext context) => _TopIcon(
    icon: Icons.emoji_events_rounded,
    tooltip: AppLocalizations.of(context).metaAchievementsTooltip,
    dot: false,
    page: (_) => const AchievementsPage(),
  );
}
