// Ajan 5 — tek tema (koyu). Ajan 0 tohumu.
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

ThemeData buildAppTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    fontFamily: AppFonts.body,
    scaffoldBackgroundColor: AppColors.asphalt,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.yellow,
      onPrimary: AppColors.asphalt,
      secondary: AppColors.yellowDark,
      surface: AppColors.card,
      onSurface: AppColors.text,
      error: AppColors.loss,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    ),
  );
}

/// Başlık ve rakam yazısı (Barlow Condensed kalın).
TextStyle displayStyle(double size, {Color color = AppColors.text}) =>
    TextStyle(
      fontFamily: AppFonts.display,
      fontWeight: FontWeight.w700,
      fontSize: size,
      color: color,
    );
