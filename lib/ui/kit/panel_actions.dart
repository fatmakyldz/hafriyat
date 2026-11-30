// Ajan 5 — sağ paneldeki ana eylem düğmelerinin kaydı (kit.dart'tan export EDİLMEZ).
// İlk kullanım balonu okunu, modülün panel dolgusundan bağımsız olarak düğmenin
// gerçek yüzüne hizalamak için kullanılır.
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// [PanelLayout]'un sağ panelini işaretler; altındaki [PrimaryButton]'lar kendini kaydeder.
class PanelSideScope extends InheritedWidget {
  const PanelSideScope({super.key, required super.child});

  static bool isInside(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PanelSideScope>() != null;

  @override
  bool updateShouldNotify(PanelSideScope oldWidget) => false;
}

abstract final class PanelActions {
  /// Düğme bağlamı → etkin sekmede mi (TickerMode, düğmenin kendi build'inde okunur).
  static final Map<BuildContext, bool> _buttons = {};

  /// [PrimaryButton.build] çağırır.
  static void track(BuildContext context) {
    if (PanelSideScope.isInside(context)) {
      _buttons[context] = TickerMode.valuesOf(context).enabled;
    } else {
      _buttons.remove(context);
    }
  }

  static void untrack(BuildContext context) => _buttons.remove(context);

  /// Görünür (etkin sekmede; örtülmüş rota da TickerMode'u kapatır) en alttaki panel düğmesinin
  /// yüzünün (gölge payı hariç) [ancestor] koordinatlarındaki dikdörtgeni.
  static Rect? lowestVisible(RenderBox ancestor) {
    Rect? best;
    for (final MapEntry(key: context, value: visible) in _buttons.entries) {
      if (!visible || !context.mounted) continue;
      final box = context.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      final topLeft = box.localToGlobal(Offset.zero, ancestor: ancestor);
      final rect =
          topLeft &
          Size(box.size.width, box.size.height - AppSizes.buttonShadow);
      if (!(Offset.zero & ancestor.size).overlaps(rect)) continue;
      if (best == null || rect.bottom > best.bottom) best = rect;
    }
    return best;
  }
}
