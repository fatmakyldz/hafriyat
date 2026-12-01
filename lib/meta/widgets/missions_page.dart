// Ajan 6 — günlük 3 görev paneli (Bölüm 5): ilerleme, tamamlananı "Al".
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/kit/kit.dart';
import '../meta_tokens.dart';
import 'common.dart';

class MissionsPage extends ConsumerWidget {
  const MissionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(gameStateProvider);
    final now = ref.watch(clockProvider).nowMs();
    final missions = state.daily.missions;

    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MetaPageHeader(
          title: l.metaMissionsTitle,
          icon: Icons.assignment_turned_in_rounded,
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(MetaTokens.pagePadding),
            itemCount: missions.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: MetaTokens.missionCardGap),
            itemBuilder: (context, i) =>
                _MissionCard(mission: missions[i], state: state),
          ),
        ),
      ],
    );

    final panel = SidePanel(
      title: l.metaMissionsTitle,
      action: PrimaryButton(
        label: l.metaClose,
        expand: true,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.metaMissionsHint),
          const SizedBox(height: AppSizes.gapMedium),
          Text(
            l.metaMissionsResetIn(
              formatMetaDuration(l, untilNextLocalDay(now)),
            ),
            style: const TextStyle(color: AppColors.steel),
          ),
        ],
      ),
    );

    return FullScreenLayout(main: metaDense(main), panel: metaDense(panel));
  }
}

class _MissionCard extends ConsumerWidget {
  const _MissionCard({required this.mission, required this.state});

  final Mission mission;
  final GameState state;

  String _title(BuildContext context, AppLocalizations l) =>
      switch (mission.type) {
        MissionType.winTenders => l.metaMissionWinTenders(mission.target),
        MissionType.digM3 => l.metaMissionDigM3(
          formatVolume(context, mission.target.toDouble()),
        ),
        MissionType.reachCombo => l.metaMissionReachCombo(mission.target),
        MissionType.completeJobs => l.metaMissionCompleteJobs(mission.target),
        MissionType.goldenBuckets => l.metaMissionGoldenBuckets(mission.target),
      };

  IconData get _icon => switch (mission.type) {
    MissionType.winTenders => Icons.gavel_rounded,
    MissionType.digM3 => Icons.landscape_rounded,
    MissionType.reachCombo => Icons.bolt_rounded,
    MissionType.completeJobs => Icons.task_alt_rounded,
    MissionType.goldenBuckets => Icons.workspace_premium_rounded,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final progress = math.min(
      missionProgress(mission, state),
      mission.target.toDouble(),
    );
    final done = missionComplete(mission, state);
    final fraction = mission.target <= 0 ? 1.0 : progress / mission.target;

    final Widget trailing;
    if (mission.claimed) {
      trailing = Text(
        l.metaMissionClaimed,
        textAlign: TextAlign.center,
        style: displayStyle(MetaTokens.bodyText, color: AppColors.steel),
      );
    } else {
      trailing = PrimaryButton(
        label: l.metaMissionClaim,
        color: AppColors.profit,
        onPressed: done
            ? () {
                if (ref.read(gameActionsProvider).claimMission(mission.id)) {
                  ref.read(feedbackProvider).coin();
                }
              }
            : null,
      );
    }

    return GameCard(
      selected: done && !mission.claimed,
      child: Row(
        children: [
          Icon(_icon, size: MetaTokens.missionIcon, color: AppColors.yellow),
          const SizedBox(width: AppSizes.gapMedium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _title(context, l),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: displayStyle(MetaTokens.bodyText),
                ),
                const SizedBox(height: AppSizes.gapTiny),
                ClipRRect(
                  borderRadius: BorderRadius.circular(
                    MetaTokens.missionProgressHeight / 2,
                  ),
                  child: LinearProgressIndicator(
                    value: fraction.clamp(0.0, 1.0),
                    minHeight: MetaTokens.missionProgressHeight,
                    backgroundColor: AppColors.divider,
                    color: done ? AppColors.profit : AppColors.yellow,
                  ),
                ),
                const SizedBox(height: AppSizes.gapTiny),
                Row(
                  children: [
                    Text(
                      l.metaMissionProgress(
                        formatCount(context, progress.floor()),
                        formatCount(context, mission.target),
                      ),
                      style: const TextStyle(
                        color: AppColors.steel,
                        fontSize: MetaTokens.smallText,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      l.metaMissionReward,
                      style: const TextStyle(
                        color: AppColors.steel,
                        fontSize: MetaTokens.smallText,
                      ),
                    ),
                    const SizedBox(width: AppSizes.gapTiny),
                    MoneyText(
                      mission.reward,
                      size: MetaTokens.bodyText,
                      color: AppColors.profit,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.gapMedium),
          SizedBox(width: MetaTokens.missionClaimWidth, child: trailing),
        ],
      ),
    );
  }
}
