// Web önizleme: tarayıcı dik tutulurken oyun 90° döndürülerek çizilir; sistem klavyesi ise
// tarayıcıyla birlikte dik açılır. Bu durumda metin alanları oyun içi yatay klavyeyi kullanır.
// iOS'ta uygulama yataya kilitli olduğundan sistem klavyesi zaten yatay açılır.
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'keyboard_tokens.dart';
import 'theme.dart';
import 'tokens.dart';

/// Oyunun 90° döndürülerek çizildiğini alt ağaca bildirir.
class RotatedViewScope extends InheritedWidget {
  const RotatedViewScope({
    super.key,
    required this.rotated,
    required super.child,
  });

  final bool rotated;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RotatedViewScope>()?.rotated ??
      false;

  @override
  bool updateShouldNotify(RotatedViewScope oldWidget) =>
      rotated != oldWidget.rotated;
}

/// Oyun içi klavyeyi alttan açar; [controller]'ı doğrudan düzenler.
Future<void> showGameKeyboard(
  BuildContext context, {
  required TextEditingController controller,
  required int maxLength,
  String? hint,
}) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: AppColors.bar,
  isScrollControlled: true,
  builder: (_) =>
      GameKeyboard(controller: controller, maxLength: maxLength, hint: hint),
);

class GameKeyboard extends StatefulWidget {
  const GameKeyboard({
    super.key,
    required this.controller,
    required this.maxLength,
    this.hint,
  });

  final TextEditingController controller;
  final int maxLength;
  final String? hint;

  @override
  State<GameKeyboard> createState() => _GameKeyboardState();
}

class _GameKeyboardState extends State<GameKeyboard> {
  late bool _shift = widget.controller.text.isEmpty;

  String get _text => widget.controller.text;

  void _set(String value) {
    widget.controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    setState(() {});
  }

  void _type(String key) {
    if (_text.characters.length >= widget.maxLength) return;
    final ch = _shift ? KeyboardTokens.upper(key) : key;
    _set(_text + ch);
    // Kelime başında otomatik büyük harf (firma adı gibi).
    setState(() => _shift = false);
  }

  void _space() {
    if (_text.isEmpty || _text.endsWith(KeyboardTokens.space)) return;
    _type(KeyboardTokens.space);
    setState(() => _shift = true);
  }

  void _backspace() {
    if (_text.isEmpty) return;
    final chars = _text.characters;
    final next = chars.take(chars.length - 1).toString();
    _set(next);
    setState(
      () => _shift = next.isEmpty || next.endsWith(KeyboardTokens.space),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: KeyboardTokens.maxWidth),
          child: Padding(
            padding: const EdgeInsets.all(KeyboardTokens.padding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Preview(text: _text, hint: widget.hint),
                const SizedBox(height: KeyboardTokens.keyGap),
                for (final row in KeyboardTokens.rows)
                  _Row(
                    children: [
                      for (final key in row)
                        _Key(
                          label: _shift ? KeyboardTokens.upper(key) : key,
                          onTap: () => _type(key),
                        ),
                    ],
                  ),
                _Row(
                  children: [
                    _Key(
                      flex: KeyboardTokens.actionFlex,
                      icon: Icons.arrow_upward,
                      highlighted: _shift,
                      onTap: () => setState(() => _shift = !_shift),
                    ),
                    _Key(
                      flex: KeyboardTokens.spaceFlex,
                      label: l.uiKeyboardSpace,
                      onTap: _space,
                    ),
                    _Key(
                      flex: KeyboardTokens.actionFlex,
                      icon: Icons.backspace_outlined,
                      onTap: _backspace,
                    ),
                    _Key(
                      flex: KeyboardTokens.actionFlex,
                      label: l.uiKeyboardDone,
                      highlighted: true,
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.text, this.hint});

  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSizes.gap,
      vertical: KeyboardTokens.padding,
    ),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
      border: Border.all(color: AppColors.yellow),
    ),
    child: Text(
      text.isEmpty ? (hint ?? '') : text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: bodyStyle(
        KeyboardTokens.previewText,
        color: text.isEmpty ? AppColors.steel : AppColors.text,
      ),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: KeyboardTokens.keyGap),
    child: Row(children: children),
  );
}

class _Key extends StatelessWidget {
  const _Key({
    this.label,
    this.icon,
    this.flex = KeyboardTokens.keyFlex,
    this.highlighted = false,
    required this.onTap,
  });

  final String? label;
  final IconData? icon;
  final int flex;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = highlighted ? AppColors.asphalt : AppColors.text;
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: KeyboardTokens.keyGap / 2,
        ),
        child: Material(
          color: highlighted ? AppColors.yellow : AppColors.card,
          borderRadius: BorderRadius.circular(KeyboardTokens.keyRadius),
          child: InkWell(
            borderRadius: BorderRadius.circular(KeyboardTokens.keyRadius),
            onTap: onTap,
            child: SizedBox(
              height: KeyboardTokens.keyHeight,
              child: Center(
                child: icon != null
                    ? Icon(icon, size: KeyboardTokens.keyIcon, color: fg)
                    : Text(
                        label ?? '',
                        style: bodyStyle(
                          KeyboardTokens.keyText,
                          color: fg,
                          weight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
