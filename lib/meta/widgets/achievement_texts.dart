// Ajan 6 — başarım başlıkları ve simgeleri (tür + hedeften üretilir).
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/kit/kit.dart';
import '../logic/achievements.dart';
import 'common.dart';

String achievementTitle(BuildContext context, AchievementDef def) {
  final l = AppLocalizations.of(context);
  final n = formatCount(context, def.target);
  return switch (def.type) {
    AchievementType.tendersWon => l.metaAchTendersWon(n),
    AchievementType.totalDugM3 => l.metaAchTotalDugM3(
      formatVolume(context, def.target.toDouble()),
    ),
    AchievementType.jobsCompleted => l.metaAchJobsCompleted(n),
    AchievementType.bestCombo => l.metaAchBestCombo(n),
    AchievementType.goldenBuckets => l.metaAchGoldenBuckets(n),
    AchievementType.purchases => l.metaAchPurchases(n),
    AchievementType.vehicles => l.metaAchVehicles(n),
    AchievementType.companyLevel => l.metaAchCompanyLevel(n),
    AchievementType.rank =>
      def.target <= 1 ? l.metaAchRankFirst : l.metaAchRank(n),
    AchievementType.prestigeResets => l.metaAchPrestigeResets(n),
    AchievementType.reputationEarned => l.metaAchReputationEarned(n),
    AchievementType.cash => l.metaAchCash(formatMoney(context, def.target)),
    AchievementType.managersOwned => l.metaAchManagersOwned(n),
    AchievementType.constructionsSold => l.metaAchConstructionsSold(n),
  };
}

IconData achievementIcon(AchievementType type) => switch (type) {
  AchievementType.tendersWon => Icons.gavel_rounded,
  AchievementType.totalDugM3 => Icons.landscape_rounded,
  AchievementType.jobsCompleted => Icons.task_alt_rounded,
  AchievementType.bestCombo => Icons.bolt_rounded,
  AchievementType.goldenBuckets => Icons.workspace_premium_rounded,
  AchievementType.purchases => Icons.shopping_cart_rounded,
  AchievementType.vehicles => Icons.local_shipping_rounded,
  AchievementType.companyLevel => Icons.trending_up_rounded,
  AchievementType.rank => Icons.leaderboard_rounded,
  AchievementType.prestigeResets => Icons.account_balance_rounded,
  AchievementType.reputationEarned => Icons.star_rounded,
  AchievementType.cash => Icons.savings_rounded,
  AchievementType.managersOwned => Icons.badge_rounded,
  AchievementType.constructionsSold => Icons.apartment_rounded,
};
