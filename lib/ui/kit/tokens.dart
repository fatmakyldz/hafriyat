// Ajan 5 — tasarım sabitleri (Bölüm 6). Ajan 0 tohumu.
// Görsel ölçüler oyun dengesi değildir; bu dosya gömülü sayı taramasından muaftır.
import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const yellow = Color(0xFFFFC20E);
  static const yellowDark = Color(0xFFE0A800);
  static const asphalt = Color(0xFF1E1F22);
  static const card = Color(0xFF2B2D31);
  static const steel = Color(0xFF8A8F98);
  static const soilLight = Color(0xFFA9744F);
  static const soilDark = Color(0xFF6B4226);
  static const warning = Color(0xFFFF6A00);
  static const profit = Color(0xFF3DBE5A);
  static const loss = Color(0xFFE5483F);
  static const text = Color(0xFFF4F1EA);
}

abstract final class AppSizes {
  static const topBarHeight = 36.0;
  static const bottomNavHeight = 56.0;
  static const mainAreaFraction = 0.65;
  static const buttonRadius = 12.0;
  static const buttonShadow = 4.0;
  static const minTouch = 48.0;
  static const gap = 8.0;
  static const gapLarge = 16.0;
  static const hazardStripeHeight = 6.0;
  static const bodyText = 16.0;
}

abstract final class AppFonts {
  static const display = 'BarlowCondensed';
  static const body = 'Inter';
}

abstract final class AppDurations {
  static const moneyCountUp = Duration(milliseconds: 800);
  static const pressDown = Duration(milliseconds: 80);
}
