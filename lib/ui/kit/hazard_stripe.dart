// Ajan 5 — sarı-siyah çapraz ikaz şeridi (imza öğe).
// Yalnızca ekran başlığı altında ve ihale sayacında kullanılır; her yere serpilmez.
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

class HazardStripe extends StatelessWidget {
  const HazardStripe({
    super.key,
    this.height = AppSizes.hazardStripeHeight,
    this.band = AppSizes.hazardStripeBand,
  });

  final double height;

  /// Tek bir sarı (ya da siyah) çizginin yatay genişliği.
  final double band;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: HazardStripePainter(band: band),
      ),
    ),
  );
}

/// 45° eğik sarı-siyah bantlar. Sahne ya da sayaç içinde de kullanılabilir.
class HazardStripePainter extends CustomPainter {
  const HazardStripePainter({
    this.band = AppSizes.hazardStripeBand,
    this.light = AppColors.yellow,
    this.dark = AppColors.asphalt,
  });

  final double band;
  final Color light;
  final Color dark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipRect(rect);
    canvas.drawRect(rect, Paint()..color = dark);
    final paint = Paint()
      ..color = light
      ..isAntiAlias = true;
    final h = size.height;
    final step = band * 2;
    final start = -h - step;
    final count = ((size.width - start) / step).ceil();
    for (var i = 0; i <= count; i++) {
      final x = start + i * step;
      // Sola yatık paralelkenar: alt kenar h kadar sağa kayar (45°).
      final path = Path()
        ..moveTo(x + h, 0)
        ..lineTo(x + h + band, 0)
        ..lineTo(x + band, h)
        ..lineTo(x, h)
        ..close();
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(HazardStripePainter old) =>
      old.band != band || old.light != light || old.dark != dark;
}
