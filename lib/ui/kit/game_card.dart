// Ajan 5 — ortak kart. Ajan 0 tohumu.
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

class GameCard extends StatelessWidget {
  const GameCard({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.card,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
      side: BorderSide(color: selected ? AppColors.yellow : Colors.transparent),
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
      child: Padding(padding: const EdgeInsets.all(AppSizes.gap), child: child),
    ),
  );
}
