// Ajan 5 — yatay yerleşim (Bölüm 6.1). Ajan 0 tohumu; imzalar sabit.
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Kabuk içindeki her sekme sayfası bunu döndürür: solda ANA ALAN (~%65),
/// sağda SAĞ PANEL (~%35). Ana eylem düğmesi panelin sağ altına konur.
/// Üst şerit ve alt menü kabuğundur; burada çizilmez.
class PanelLayout extends StatelessWidget {
  const PanelLayout({super.key, required this.main, required this.panel});

  final Widget main;
  final Widget panel;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(flex: (AppSizes.mainAreaFraction * 100).round(), child: main),
      Expanded(
        flex: ((1 - AppSizes.mainAreaFraction) * 100).round(),
        child: ColoredBox(color: AppColors.card, child: panel),
      ),
    ],
  );
}

/// Tam ekran sayfa (eksiltme, hakediş): alt menü yok, güvenli alan uygulanır.
/// Navigator.push ile kabuğun üstüne açılır.
class FullScreenLayout extends StatelessWidget {
  const FullScreenLayout({super.key, required this.main, required this.panel});

  final Widget main;
  final Widget panel;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: PanelLayout(main: main, panel: panel),
    ),
  );
}
