// Ajan 5 — ortak düğme. Ajan 0 tohumu; imza sabit, görünüm Ajan 5'te.
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Kalın, 12 px köşeli, altında 4 px koyu gölge; basınca çöker.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = AppColors.yellow,
    this.expand = false,
  });

  final String label;

  /// null ise pasif.
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = ElevatedButton.icon(
      onPressed: onPressed,
      icon: icon == null ? null : Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: AppColors.asphalt,
        minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
