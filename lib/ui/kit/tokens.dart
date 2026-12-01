// Ajan 5 — tasarım sabitleri (Bölüm 6).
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

  // Türetilmiş tonlar (yalnızca kabuk ve kit içinde).
  /// Düğme altındaki "koyu gölge" için karartma oranı.
  static const shadowDarken = 0.35;

  /// Üst şerit ve alt menü zemini: asfaltın bir ton koyusu.
  static const bar = Color(0xFF17181A);

  /// Kart / panel ayırıcı çizgi.
  static const divider = Color(0xFF3A3D43);

  /// Pasif düğme zemini ve yazısı.
  static const disabledFill = Color(0xFF45484F);
  static const disabledText = Color(0xFF8A8F98);

  /// Seçili kartın zemin tonu (sarının çok hafif izi).
  static const selectedTint = Color(0x1FFFC20E);

  /// İpucu balonu zemini ve diyalog örtüsü.
  static const tutorialBubble = Color(0xFFFFC20E);
  static const scrim = Color(0xB3000000);
}

abstract final class AppSizes {
  // Kabuk
  static const topBarHeight = 36.0;
  static const bottomNavHeight = 56.0;
  static const bottomNavMaxWidth = 720.0;
  static const bottomNavIcon = 26.0;
  static const bottomNavLabel = 11.0;
  static const bottomNavIndicatorWidth = 28.0;
  static const bottomNavIndicatorHeight = 3.0;
  static const badgeDot = 9.0;
  static const badgeOffset = -3.0;
  static const topBarIcon = 16.0;
  static const topBarMoney = 22.0;
  static const topBarText = 15.0;

  // Yerleşim
  /// Telefonda ana alan payı (~%65).
  static const mainAreaFraction = 0.65;

  /// Tablette ana alan payı; sağ panel genişler.
  static const mainAreaFractionTablet = 0.58;

  /// Kısa kenarı bundan büyük cihaz tablet sayılır.
  static const tabletShortestSide = 600.0;

  /// Sağ panelin altına inmeyeceği genişlik (dar 16:9 telefonlarda ana düğme sığsın).
  static const panelMinWidth = 240.0;

  // Düğme
  static const buttonRadius = 12.0;
  static const buttonShadow = 4.0;
  static const minTouch = 48.0;
  static const buttonLargeHeight = 60.0;
  static const buttonPaddingH = 20.0;
  static const buttonText = 20.0;
  static const buttonTextLarge = 26.0;
  static const buttonIcon = 22.0;
  static const buttonLetterSpacing = 0.6;

  // Kart
  static const cardBorderSelected = 2.0;
  static const cardBorder = 1.0;

  // Boşluklar
  static const gapTiny = 4.0;
  static const gap = 8.0;
  static const gapMedium = 12.0;
  static const gapLarge = 16.0;
  static const gapXLarge = 24.0;

  // İkaz şeridi
  static const hazardStripeHeight = 6.0;

  /// Şerit içindeki tek çizgi genişliği (sarı + siyah bir çift = 2 ×).
  static const hazardStripeBand = 10.0;

  // Yazı
  static const bodyText = 16.0;
  static const displayLineHeight = 1.1;
  static const smallText = 13.0;
  static const captionText = 11.0;
  static const titleText = 24.0;
  static const headlineText = 32.0;
  static const statValue = 26.0;
  static const statLabel = 12.0;

  // Açılış ekranı
  static const entryTitle = 64.0;
  static const entryTagline = 18.0;
  static const entryStripeHeight = 14.0;
  static const entryStripeWidth = 360.0;
  static const entryButtonWidth = 240.0;
  static const entryIcon = 72.0;

  // Şirket sekmesi
  static const rankRowHeight = 36.0;
  static const rankNumberWidth = 32.0;

  /// Sıralama kutusunda aynı anda görünen satır sayısı (kutu yüksekliği).
  static const rankVisibleRows = 5.0;
  static const progressHeight = 8.0;
  static const regionChipHeight = 32.0;
  static const settingsRowHeight = 48.0;

  // Yer tutucu sekme
  static const comingSoonIcon = 64.0;

  // İlk kullanım balonu
  static const tutorialMaxWidth = 300.0;
  static const tutorialArrow = 10.0;
  static const tutorialRadius = 10.0;
  static const tutorialText = 14.0;
  static const tutorialStepText = 11.0;
  static const tutorialElevation = 6.0;
  static const tutorialSkipHeight = 32.0;

  /// Sağa bakan okun balonun alt kenarından yüksekliği.
  static const tutorialArrowLift = 12.0;

  /// Şantiye sahnesindeki küçük balon: sahnenin sağ altında, yer altındaki boş toprakta
  /// (çukur solda, ekskavatör/kamyon zeminin üstünde kalır), "Dokun, kaz!" ipucunun üstünde.
  static const tutorialSceneBottomClear = 54.0;
  static const tutorialSceneLeftShare =
      0.44; // ana alan genişliğinin; çukur ~%40'ta biter
  static const tutorialSceneMaxWidth = 340.0;
  static const tutorialCompactText = 13.0;

  // Diyalog
  static const dialogMaxWidth = 420.0;
}

abstract final class AppFonts {
  static const display = 'BarlowCondensed';
  static const body = 'Inter';
}

abstract final class AppDurations {
  static const moneyCountUp = Duration(milliseconds: 800);
  static const pressDown = Duration(milliseconds: 80);
  static const tabSwitch = Duration(milliseconds: 180);
  static const entryFade = Duration(milliseconds: 350);
  static const tutorialFade = Duration(milliseconds: 250);
  static const rankScroll = Duration(milliseconds: 400);
}
