// Ajan 5 — sekme simgesi, etiketi ve kabuğun sekme kapsamı.
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';

/// Sekme simgeleri (Bölüm 12'deki 5 sekme simgesi gelene kadar Material simgeleri).
IconData shellTabIcon(ShellTab tab) => switch (tab) {
  ShellTab.tenders => Icons.gavel_rounded,
  ShellTab.sites => Icons.construction_rounded,
  ShellTab.fleet => Icons.local_shipping_rounded,
  ShellTab.workforce => Icons.engineering_rounded,
  ShellTab.company => Icons.apartment_rounded,
};

String shellTabLabel(AppLocalizations l, ShellTab tab) => switch (tab) {
  ShellTab.tenders => l.uiTabTenders,
  ShellTab.sites => l.uiTabSites,
  ShellTab.fleet => l.uiTabFleet,
  ShellTab.workforce => l.uiTabWorkforce,
  ShellTab.company => l.uiTabCompany,
};

/// Kabuk her sekme sayfasını bununla sarar; aynı sayfa sınıfı birden çok sekmede
/// kullanıldığında (ComingSoonTabPage) hangi sekmede olduğunu buradan okur.
class ShellTabScope extends InheritedWidget {
  const ShellTabScope({super.key, required this.tab, required super.child});

  final ShellTab tab;

  static ShellTab? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellTabScope>()?.tab;

  @override
  bool updateShouldNotify(ShellTabScope oldWidget) => oldWidget.tab != tab;
}

/// Yerel takvim günü, epoch'tan gün sayısı (GameState.candidatesDay /
/// DailyState.dayIndex ölçeği).
int localDayIndex(int nowMs) {
  final now = DateTime.fromMillisecondsSinceEpoch(nowMs);
  return DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
}
