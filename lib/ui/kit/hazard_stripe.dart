// Ajan 5 — sarı-siyah çapraz ikaz şeridi. Yalnızca ekran başlığı altında ve ihale sayacında.
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

class HazardStripe extends StatelessWidget {
  const HazardStripe({super.key, this.height = AppSizes.hazardStripeHeight});

  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: const ColoredBox(color: AppColors.yellow),
  );
}
