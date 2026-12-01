// Ajan 0 — bileşim kökü. Sözleşme sağlayıcılarını gerçek uygulamalara bağlar.
// Modüller birbirini import etmez; bağlantı yalnızca burada yapılır.
import 'package:flutter_riverpod/misc.dart';

import '../core/core.dart';
import '../core/engine/default_economy.dart';
import '../core/engine/game_controller.dart';
import '../fleet/company_sections.dart';
import '../fleet/fleet_tab.dart';
import '../fleet/projects_tab.dart';
import '../fleet/workforce_tab.dart';
import '../meta/meta_entry.dart';
import '../meta/mock/mock_ad_service.dart';
import '../meta/mock/mock_purchase_service.dart';
import '../site/site_tab.dart';
import '../tender/tender_tab.dart';
import '../ui/company/company_tab.dart';
import '../ui/dashboard/dashboard_tab.dart';
import '../ui/feedback/app_feedback.dart';
import 'real_services_stub.dart' if (dart.library.io) 'real_services_io.dart';

List<Override> appOverrides({
  required BalanceConfig balance,
  required SaveRepository saveRepository,
  required GameState? savedState,
  CityConfig? city,
  CityMap? cityMap,
  List<ClientName>? clientNames,

  /// false: reklam / satın alım / bildirim için sahte servisler (testler).
  bool realServices = true,
}) => [
  balanceProvider.overrideWithValue(balance),
  saveRepositoryProvider.overrideWithValue(saveRepository),
  initialGameStateProvider.overrideWithValue(savedState),
  if (city != null) cityProvider.overrideWithValue(city),
  if (cityMap != null) cityMapProvider.overrideWithValue(cityMap),
  if (clientNames != null) clientNamesProvider.overrideWithValue(clientNames),
  economyProvider.overrideWith(
    (ref) => DefaultEconomy(ref.watch(balanceProvider), city: city),
  ),
  gameStateProvider.overrideWith((ref) => ref.watch(gameControllerProvider)),
  gameActionsProvider.overrideWith(
    (ref) => ref.watch(gameControllerProvider.notifier),
  ),
  if (realServices && realServiceOverrides().isNotEmpty)
    ...realServiceOverrides()
  else ...[
    adServiceProvider.overrideWith(
      (ref) => MockAdService(ref.watch(balanceProvider)),
    ),
    purchaseServiceProvider.overrideWith((ref) => MockPurchaseService()),
  ],
  feedbackProvider.overrideWith(AppFeedback.new),
  shellPagesProvider.overrideWithValue({
    ShellTab.dashboard: (_) => const DashboardTabPage(),
    ShellTab.projects: (_) => const ProjectsTabPage(),
    ShellTab.tenders: (_) => const TenderTabPage(),
    ShellTab.sites: (_) => const SiteTabPage(),
    ShellTab.fleet: (_) => const FleetTabPage(),
    ShellTab.workforce: (_) => const WorkforceTabPage(),
    ShellTab.company: (_) => const CompanyTabPage(),
  }),
  shellTopActionsProvider.overrideWithValue(metaTopActions),
  shellOverlaysProvider.overrideWithValue(metaOverlays),
  companySectionsProvider.overrideWithValue(fleetCompanySections),
];
