// Ajan 0 — bileşim kökü. Sözleşme sağlayıcılarını gerçek uygulamalara bağlar.
// Modüller birbirini import etmez; bağlantı yalnızca burada yapılır.
import 'package:flutter_riverpod/misc.dart';

import '../core/core.dart';
import '../core/engine/default_economy.dart';
import '../core/engine/game_controller.dart';
import '../meta/mock/mock_ad_service.dart';
import '../meta/mock/mock_purchase_service.dart';
import '../site/site_tab.dart';
import '../tender/tender_tab.dart';
import '../ui/company/company_tab.dart';
import '../ui/feedback/app_feedback.dart';
import '../ui/shell/coming_soon_page.dart';

List<Override> appOverrides({
  required BalanceConfig balance,
  required SaveRepository saveRepository,
  required GameState? savedState,
}) => [
  balanceProvider.overrideWithValue(balance),
  saveRepositoryProvider.overrideWithValue(saveRepository),
  initialGameStateProvider.overrideWithValue(savedState),
  economyProvider.overrideWith(
    (ref) => DefaultEconomy(ref.watch(balanceProvider)),
  ),
  gameStateProvider.overrideWith((ref) => ref.watch(gameControllerProvider)),
  gameActionsProvider.overrideWith(
    (ref) => ref.watch(gameControllerProvider.notifier),
  ),
  adServiceProvider.overrideWith(
    (ref) => MockAdService(ref.watch(balanceProvider)),
  ),
  purchaseServiceProvider.overrideWith((ref) => MockPurchaseService()),
  feedbackProvider.overrideWith(AppFeedback.new),
  shellPagesProvider.overrideWithValue({
    ShellTab.tenders: (_) => const TenderTabPage(),
    ShellTab.sites: (_) => const SiteTabPage(),
    ShellTab.fleet: (_) => const ComingSoonTabPage(),
    ShellTab.workforce: (_) => const ComingSoonTabPage(),
    ShellTab.company: (_) => const CompanyTabPage(),
  }),
];
