// Ajan 5 — sekme simgesi, etiketi ve kabuğun sekme kapsamı.
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';

/// Sekme simgeleri (Bölüm 12): beyaz silüet PNG'ler (tool/art/make_sprites.py),
/// ImageIcon ile seçili/pasif renge boyanır.
String shellTabImage(ShellTab tab) => switch (tab) {
  // Ajan 0 geçici: Merkez ve Projeler simgeleri Ajan 5'te (Aşama 7).
  ShellTab.dashboard => 'assets/sprites/tab_company.png',
  ShellTab.projects => 'assets/sprites/tab_sites.png',
  ShellTab.tenders => 'assets/sprites/tab_tenders.png',
  ShellTab.sites => 'assets/sprites/tab_sites.png',
  ShellTab.fleet => 'assets/sprites/tab_fleet.png',
  ShellTab.workforce => 'assets/sprites/tab_workforce.png',
  ShellTab.company => 'assets/sprites/tab_company.png',
};

/// Sekme simgesi, verilen renge boyanmış.
class ShellTabIcon extends StatelessWidget {
  const ShellTabIcon(this.tab, {super.key, required this.size, this.color});

  final ShellTab tab;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) =>
      ImageIcon(AssetImage(shellTabImage(tab)), size: size, color: color);
}

String shellTabLabel(AppLocalizations l, ShellTab tab) => switch (tab) {
  ShellTab.dashboard => l.uiTabCompany,
  ShellTab.projects => l.uiTabSites,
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
