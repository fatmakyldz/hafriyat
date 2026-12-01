// Ajan 5 — tek tema (koyu). Açık tema yok (Bölüm 6).
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

ThemeData buildAppTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    fontFamily: AppFonts.body,
    scaffoldBackgroundColor: AppColors.asphalt,
    canvasColor: AppColors.asphalt,
    dividerColor: AppColors.divider,
    splashFactory: InkRipple.splashFactory,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.yellow,
      onPrimary: AppColors.asphalt,
      secondary: AppColors.yellowDark,
      onSecondary: AppColors.asphalt,
      surface: AppColors.card,
      onSurface: AppColors.text,
      surfaceContainerHighest: AppColors.card,
      outline: AppColors.steel,
      outlineVariant: AppColors.divider,
      error: AppColors.loss,
      onError: AppColors.text,
    ),
  );
  final text = base.textTheme.apply(
    bodyColor: AppColors.text,
    displayColor: AppColors.text,
  );
  TextStyle? display(TextStyle? s) =>
      s?.copyWith(fontFamily: AppFonts.display, fontWeight: FontWeight.w700);
  return base.copyWith(
    // Bildirimler alt menünün üstünde yüzer; menüyü örtmez (Ajan 0, Aşama 7 sonu).
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.card,
      actionTextColor: AppColors.yellow,
      contentTextStyle: TextStyle(color: AppColors.text),
      insetPadding: EdgeInsets.fromLTRB(
        AppSizes.gapLarge,
        AppSizes.gap,
        AppSizes.snackBarRightInset,
        AppSizes.bottomNavHeight + AppSizes.gap,
      ),
    ),
    textTheme: text.copyWith(
      displayLarge: display(text.displayLarge),
      displayMedium: display(text.displayMedium),
      displaySmall: display(text.displaySmall),
      headlineLarge: display(text.headlineLarge),
      headlineMedium: display(text.headlineMedium),
      headlineSmall: display(text.headlineSmall),
      titleLarge: display(text.titleLarge),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.divider,
      thickness: AppSizes.cardBorder,
      space: AppSizes.gapLarge,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
      ),
      titleTextStyle: displayStyle(AppSizes.titleText),
      contentTextStyle: const TextStyle(
        fontFamily: AppFonts.body,
        fontSize: AppSizes.bodyText,
        color: AppColors.text,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.asphalt
            : AppColors.steel,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.yellow
            : AppColors.asphalt,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.yellow
            : AppColors.steel,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.yellow,
        minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
        textStyle: displayStyle(AppSizes.buttonText),
      ),
    ),
    scrollbarTheme: const ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(AppColors.steel),
    ),
  );
}

/// Başlık ve rakam yazısı (Barlow Condensed kalın). Rakamlar sabit genişlikli
/// (tabular) çizilir; sayaçlar titremez.
TextStyle displayStyle(
  double size, {
  Color color = AppColors.text,
  FontWeight weight = FontWeight.w700,
}) => TextStyle(
  fontFamily: AppFonts.display,
  fontWeight: weight,
  fontSize: size,
  color: color,
  height: AppSizes.displayLineHeight,
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// Gövde yazısı (Inter).
TextStyle bodyStyle(
  double size, {
  Color color = AppColors.text,
  FontWeight weight = FontWeight.w400,
}) => TextStyle(
  fontFamily: AppFonts.body,
  fontWeight: weight,
  fontSize: size,
  color: color,
);
