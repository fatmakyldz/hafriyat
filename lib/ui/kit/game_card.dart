// Ajan 5 — ortak kart. İmza sabit (CONTRACTS §3.7).
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Antrasit zeminli, 12 px köşeli kart. [selected] ise sarı çerçeve ve hafif
/// sarı iz; listede hangi ihalenin / aracın seçili olduğu bir bakışta görünür.
class GameCard extends StatelessWidget {
  const GameCard({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
    this.padding = const EdgeInsets.all(AppSizes.gapMedium),
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSizes.buttonRadius);
    return AnimatedContainer(
      duration: AppDurations.pressDown,
      decoration: BoxDecoration(
        color: selected
            ? Color.alphaBlend(AppColors.selectedTint, AppColors.card)
            : AppColors.card,
        borderRadius: radius,
        border: Border.all(
          color: selected ? AppColors.yellow : AppColors.divider,
          width: selected ? AppSizes.cardBorderSelected : AppSizes.cardBorder,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: AppColors.selectedTint,
          highlightColor: AppColors.selectedTint,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
