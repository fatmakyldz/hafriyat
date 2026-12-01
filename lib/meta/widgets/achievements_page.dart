// Ajan 6 — başarımlar sayfası (v1.1): açık/kilitli liste, ilerleme, ödül; Game Center
// girişliyse "Game Center'da gör" ve "Liderlik tablosu".
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/kit/kit.dart';
import '../logic/achievements.dart';
import '../meta_tokens.dart';
import 'achievement_state.dart';
import 'achievement_texts.dart';
import 'common.dart';

class AchievementsPage extends ConsumerWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final defs = achievementDefs(ref.watch(balanceProvider));
    final input = ref.watch(achievementInputsProvider);
    final unlocked = input.state.achievements.toSet();
    // Açılanlar üstte, kilitliler ilerlemeye göre (en yakın önce).
    final sorted = [...defs]
      ..sort((a, b) {
        final ua = unlocked.contains(a.id), ub = unlocked.contains(b.id);
        if (ua != ub) return ua ? -1 : 1;
        if (ua) return 0;
        return achievementProgress(
          b,
          input,
        ).compareTo(achievementProgress(a, input));
      });
    final openCount = defs.where((d) => unlocked.contains(d.id)).length;

    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MetaPageHeader(
          title: l.metaAchievementsTitle,
          icon: Icons.emoji_events_rounded,
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(MetaTokens.achievementRowPadding),
            itemCount: sorted.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: MetaTokens.achievementRowGap),
            itemBuilder: (context, i) => _AchievementRow(
              def: sorted[i],
              unlocked: unlocked.contains(sorted[i].id),
              progress: achievementProgress(sorted[i], input),
            ),
          ),
        ),
      ],
    );

    final gc = ref.watch(gameCenterProvider);
    const small = TextStyle(
      color: AppColors.steel,
      fontSize: MetaTokens.smallText,
    );
    final panel = SidePanel(
      action: PrimaryButton(
        label: l.metaClose,
        expand: true,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.metaAchievementsCount(
              formatCount(context, openCount),
              formatCount(context, defs.length),
            ),
            style: displayStyle(MetaTokens.pageTitle),
          ),
          const SizedBox(height: AppSizes.gap),
          Text(
            l.metaAchievementsHint,
            style: const TextStyle(fontSize: MetaTokens.bodyText),
          ),
          const SizedBox(height: AppSizes.gapMedium),
          if (gc.signedIn) ...[
            if (gc.playerAlias != null)
              Text(l.metaAchievementsPlayer(gc.playerAlias!), style: small),
            const SizedBox(height: AppSizes.gap),
            _GcButton(
              icon: Icons.emoji_events_outlined,
              label: l.metaAchievementsGameCenter,
              onPressed: gc.showAchievements,
            ),
            const SizedBox(height: AppSizes.gap),
            _GcButton(
              icon: Icons.leaderboard_rounded,
              label: l.metaAchievementsLeaderboard,
              onPressed: gc.showLeaderboards,
            ),
          ] else
            Text(l.metaAchievementsOffline, style: small),
        ],
      ),
    );

    return FullScreenLayout(main: metaDense(main), panel: metaDense(panel));
  }
}

class _GcButton extends StatelessWidget {
  const _GcButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Future<void> Function() onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    icon: Icon(icon, size: MetaTokens.achievementIcon, color: AppColors.yellow),
    label: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: displayStyle(MetaTokens.bodyText),
    ),
    style: OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(AppSizes.minTouch),
      side: const BorderSide(color: AppColors.divider),
    ),
  );
}

class _AchievementRow extends StatelessWidget {
  const _AchievementRow({
    required this.def,
    required this.unlocked,
    required this.progress,
  });

  final AchievementDef def;
  final bool unlocked;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final color = unlocked ? AppColors.yellow : AppColors.steel;
    return GameCard(
      selected: unlocked,
      padding: const EdgeInsets.all(MetaTokens.achievementRowPadding),
      child: Row(
        children: [
          Icon(
            unlocked ? achievementIcon(def.type) : Icons.lock_rounded,
            size: MetaTokens.achievementIcon,
            color: color,
          ),
          const SizedBox(width: AppSizes.gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievementTitle(context, def),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: displayStyle(
                    MetaTokens.bodyText,
                    color: unlocked ? AppColors.text : AppColors.steel,
                  ),
                ),
                const SizedBox(height: AppSizes.gapTiny),
                if (unlocked)
                  Text(
                    l.metaAchievementDone,
                    style: const TextStyle(
                      color: AppColors.profit,
                      fontSize: MetaTokens.smallText,
                    ),
                  )
                else
                  ClipRRect(
                    borderRadius: BorderRadius.circular(
                      MetaTokens.achievementProgressHeight / 2,
                    ),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: MetaTokens.achievementProgressHeight,
                      backgroundColor: AppColors.divider,
                      color: AppColors.yellow,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.gap),
          MoneyText(
            def.reward,
            size: MetaTokens.bodyText,
            color: unlocked ? AppColors.steel : AppColors.profit,
          ),
        ],
      ),
    );
  }
}
