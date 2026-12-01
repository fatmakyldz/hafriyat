// Ajan 5 — ortak düğme. İmza sabit (CONTRACTS §3.7); yeni parametreler opsiyonel.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/contracts/providers.dart';
import 'panel_actions.dart';
import 'theme.dart';
import 'tokens.dart';

/// Kalın, yuvarlak köşeli, altında koyu gölge; basınca gölgenin içine çöker.
/// Asgari dokunma alanı 44 pt (iOS HIG). [onPressed] null ise pasif (gri).
/// [feedback] true ise basınca düğme sesi + titreşim (`feedbackProvider.buttonTap`)
/// verir; varsayılan false, çünkü modüller buttonTap'i kendileri çağırıyor.
class PrimaryButton extends ConsumerStatefulWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = AppColors.yellow,
    this.expand = false,
    this.large = false,
    this.feedback = false,
  });

  final String label;

  /// null ise pasif.
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final bool expand;

  /// Büyük ana eylem düğmesi (ör. "%2 KIR", "Başla").
  final bool large;

  /// Basınca buttonTap geri bildirimi (varsayılan kapalı).
  final bool feedback;

  @override
  ConsumerState<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends ConsumerState<PrimaryButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool value) {
    if (_pressed != value && mounted) setState(() => _pressed = value);
  }

  void _tap() {
    if (widget.feedback) ref.read(feedbackProvider).buttonTap();
    widget.onPressed?.call();
  }

  @override
  void dispose() {
    PanelActions.untrack(context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    PanelActions.track(context);
    final fill = _enabled ? widget.color : AppColors.disabledFill;
    final shadow = _enabled
        ? Color.lerp(fill, Colors.black, AppColors.shadowDarken)!
        : AppColors.asphalt;
    final onFill = !_enabled
        ? AppColors.disabledText
        : ThemeData.estimateBrightnessForColor(fill) == Brightness.dark
        ? AppColors.text
        : AppColors.asphalt;
    final height = widget.large
        ? AppSizes.buttonLargeHeight
        : AppSizes.minTouch;
    final textSize = widget.large
        ? AppSizes.buttonTextLarge
        : AppSizes.buttonText;
    final radius = BorderRadius.circular(AppSizes.buttonRadius);
    final sink = _pressed ? AppSizes.buttonShadow : 0.0;

    final face = AnimatedContainer(
      duration: AppDurations.pressDown,
      height: height,
      margin: EdgeInsets.only(top: sink, bottom: AppSizes.buttonShadow - sink),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.buttonPaddingH),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: shadow,
            offset: Offset(0, AppSizes.buttonShadow - sink),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.icon != null) ...[
            Icon(widget.icon, color: onFill, size: AppSizes.buttonIcon),
            const SizedBox(width: AppSizes.gap),
          ],
          Flexible(
            child: Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: displayStyle(
                textSize,
                color: onFill,
              ).copyWith(letterSpacing: AppSizes.buttonLetterSpacing),
            ),
          ),
        ],
      ),
    );

    final button = Semantics(
      button: true,
      enabled: _enabled,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: _enabled ? _tap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: AppSizes.minTouch),
          child: face,
        ),
      ),
    );
    return widget.expand
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }
}
