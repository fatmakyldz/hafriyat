// Ajan 5 — yatay yerleşim (Bölüm 6.1). PanelLayout / FullScreenLayout imzaları sabit.
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'hazard_stripe.dart';
import 'panel_actions.dart';
import 'theme.dart';
import 'tokens.dart';

/// Cihaz tablet mi (kısa kenar ≥ [AppSizes.tabletShortestSide]).
bool isTablet(BuildContext context) =>
    MediaQuery.sizeOf(context).shortestSide >= AppSizes.tabletShortestSide;

/// Tablette arayüzün tamamı (yazı, simge, boşluk) bu katla büyütülür; telefonda 1.
/// Ölçüler telefona (844×390) göre yoğun tutulduğu için iPad'de orantı korunur.
double uiScaleFor(Size size) {
  final s = size.shortestSide / AppSizes.tabletUiScaleBase;
  if (size.shortestSide < AppSizes.tabletShortestSide || s <= 1) return 1;
  return s > AppSizes.tabletUiScaleMax ? AppSizes.tabletUiScaleMax : s;
}

/// Altındaki ağacı [uiScaleFor] katıyla orantılı büyütür: içerik küçük bir mantıksal
/// tuvale çizilir ve ekrana sığdırılır (dokunma koordinatları dönüşümle doğru kalır).
/// İç içe kullanılırsa yalnızca en dıştaki ölçekler.
class UiScale extends StatelessWidget {
  const UiScale({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scaled = context.getInheritedWidgetOfExactType<_UiScaled>();
    if (scaled != null) return child;
    final mq = MediaQuery.of(context);
    final scale = uiScaleFor(mq.size);
    if (scale == 1) return _UiScaled(child: child);
    // Üst öğe gevşek kısıt verebilir (AnimatedSwitcher'ın Stack'i); tam alanı doldur.
    return LayoutBuilder(
      builder: (context, c) => SizedBox(
        width: c.maxWidth,
        height: c.maxHeight,
        child: FittedBox(
          fit: BoxFit.fill,
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: c.maxWidth / scale,
            height: c.maxHeight / scale,
            child: MediaQuery(
              data: mq.copyWith(
                size: mq.size / scale,
                padding: mq.padding / scale,
                viewPadding: mq.viewPadding / scale,
                viewInsets: mq.viewInsets / scale,
              ),
              child: _UiScaled(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _UiScaled extends InheritedWidget {
  const _UiScaled({required super.child});

  @override
  bool updateShouldNotify(_UiScaled oldWidget) => false;
}

/// [width] genişliğindeki bir PanelLayout'ta ana alanın genişliği.
/// Telefonda ~%65, tablette ~%58 (sağ panel genişler); sağ panel hiçbir zaman
/// [AppSizes.panelMinWidth]'ın altına inmez ki ana düğme hep sığsın.
double panelLayoutMainWidth(double width, {required bool tablet}) {
  final fraction = tablet
      ? AppSizes.mainAreaFractionTablet
      : AppSizes.mainAreaFraction;
  final main = width * fraction;
  final maxMain = width - AppSizes.panelMinWidth;
  if (maxMain <= 0) return width / 2;
  return main > maxMain ? maxMain : main;
}

/// Kabuk içindeki her sekme sayfası bunu döndürür: solda ANA ALAN (~%65),
/// sağda SAĞ PANEL (~%35). Ana eylem düğmesi panelin sağ altına konur
/// (bkz. [SidePanel]). Üst şerit, alt menü ve güvenli alan kabuğundur;
/// burada çizilmez.
class PanelLayout extends StatelessWidget {
  const PanelLayout({super.key, required this.main, required this.panel});

  final Widget main;
  final Widget panel;

  @override
  Widget build(BuildContext context) {
    final tablet = isTablet(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final mainWidth = panelLayoutMainWidth(
          constraints.maxWidth,
          tablet: tablet,
        );
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: mainWidth,
              child: ClipRect(child: main),
            ),
            Expanded(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.card,
                  border: Border(
                    left: BorderSide(
                      color: AppColors.divider,
                      width: AppSizes.cardBorder,
                    ),
                  ),
                ),
                child: ClipRect(child: PanelSideScope(child: panel)),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Tam ekran sayfa (eksiltme, hakediş): alt menü yok, güvenli alan her iki
/// yanda uygulanır. Navigator.push ile kabuğun üstüne açılır.
class FullScreenLayout extends StatelessWidget {
  const FullScreenLayout({super.key, required this.main, required this.panel});

  final Widget main;
  final Widget panel;

  @override
  Widget build(BuildContext context) => UiScale(
    child: Scaffold(
      backgroundColor: AppColors.asphalt,
      body: SafeArea(
        child: PanelLayout(main: main, panel: panel),
      ),
    ),
  );
}

/// Sağ panel iskeleti: üstte isteğe bağlı başlık, ortada kayan içerik,
/// en altta SABİT ana eylem düğmesi (sağ başparmağın altı). İçerik ne kadar
/// uzun olursa olsun [action] hep görünür kalır (Aşama 1 kabul maddesi).
class SidePanel extends StatelessWidget {
  const SidePanel({
    super.key,
    this.title,
    required this.child,
    this.action,
    this.scrollable = true,
  });

  final String? title;
  final Widget child;

  /// Genelde bir [PrimaryButton] (expand: true).
  final Widget? action;

  /// false ise içerik kaydırılmaz (sabit göstergeler için); taşma kırpılır.
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    const pad = EdgeInsets.fromLTRB(
      AppSizes.gapMedium,
      AppSizes.gap,
      AppSizes.gapMedium,
      0,
    );
    final body = scrollable
        ? SingleChildScrollView(padding: pad, child: child)
        : Padding(padding: pad, child: child);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.gapMedium,
              AppSizes.gap,
              AppSizes.gapMedium,
              0,
            ),
            child: Text(
              title!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: displayStyle(AppSizes.titleText),
            ),
          ),
        Expanded(child: body),
        if (action != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.gapMedium,
              AppSizes.gapTiny,
              AppSizes.gapMedium,
              AppSizes.gap,
            ),
            child: action,
          ),
      ],
    );
  }
}

/// Ekran başlığı + altında ikaz şeridi (imza öğenin izinli iki yerinden biri).
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.gapLarge,
          AppSizes.gap,
          AppSizes.gapLarge,
          AppSizes.gapTiny + AppSizes.cardBorder,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: displayStyle(AppSizes.titleText),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
      const HazardStripe(),
    ],
  );
}

/// Küçük etiket + büyük rakam (kasa, seviye, sıra gibi göstergeler).
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value});

  final String label;

  /// Genelde Text(displayStyle) ya da MoneyText.
  final Widget value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: bodyStyle(AppSizes.statLabel, color: AppColors.steel),
      ),
      DefaultTextStyle.merge(
        style: displayStyle(AppSizes.statValue),
        maxLines: 1,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: value,
        ),
      ),
    ],
  );
}

/// Liste içi küçük bölüm başlığı (çelik gri, kalın).
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: AppSizes.gapMedium,
      bottom: AppSizes.gapTiny,
    ),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: displayStyle(AppSizes.bodyText, color: AppColors.steel),
    ),
  );
}

/// Tam ekran sayfaların başlığındaki kapat düğmesi (ScreenHeader.trailing).
class CloseIconButton extends StatelessWidget {
  const CloseIconButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context).uiClose,
    constraints: const BoxConstraints(
      minWidth: AppSizes.minTouch,
      minHeight: AppSizes.minTouch,
    ),
    padding: EdgeInsets.zero,
    visualDensity: VisualDensity.compact,
    icon: const Icon(Icons.close_rounded, color: AppColors.steel),
    onPressed: () => Navigator.of(context).maybePop(),
  );
}
