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

  /// Firma logosu zemin paleti (Bölüm 14.2; CompanyIdentity.colorIndex bu listenin sırasıdır).
  static const logoPalette = <Color>[
    Color(0xFFFFC20E), // iş makinesi sarısı
    Color(0xFFFF6A00), // ikaz turuncusu
    Color(0xFFE5483F), // kırmızı
    Color(0xFF3DBE5A), // yeşil
    Color(0xFF2E6BD9), // mavi
    Color(0xFF7B4FD6), // mor
    Color(0xFFA9744F), // toprak
    Color(0xFF45484F), // grafit
  ];

  /// Sonraki hedef rozeti zemini (üst şerit).
  static const goalChip = Color(0xFF26282C);

  /// İlçe haritası: Boğaz şeridi ve deniz.
  static const sea = Color(0xFF1F4E79);
  static const seaText = Color(0xFF9CC3E6);

  /// İlçe zemin noktaları: kum, kil (kiremit), kaya.
  static const soilSoft = Color(0xFFE2C48F);
  static const soilClay = Color(0xFFC0582B);
  static const soilRock = Color(0xFFB4BAC4);

  /// Merkez grafiği: net alanı dolgusu (sarının saydam tonu).
  static const chartNetFill = Color(0x33FFC20E);
  static const chartGrid = Color(0xFF34373D);
}

abstract final class AppSizes {
  // Kabuk
  static const topBarHeight = 32.0;
  static const bottomNavHeight = 52.0;

  /// Yüzen bildirimin sağ boşluğu: sağ paneldeki ana düğmeyi örtmesin.
  static const snackBarRightInset = 320.0;
  static const bottomNavMaxWidth = 720.0;
  static const bottomNavIcon = 22.0;
  static const bottomNavLabel = 10.5;
  static const bottomNavIndicatorWidth = 24.0;
  static const bottomNavIndicatorHeight = 3.0;
  static const badgeDot = 8.0;
  static const badgeOffset = -3.0;
  static const topBarIcon = 14.0;
  static const topBarMoney = 16.0;
  static const topBarText = 13.0;

  // Yerleşim
  /// Telefonda ana alan payı (~%65).
  static const mainAreaFraction = 0.65;

  /// Tablette ana alan payı; sağ panel genişler.
  static const mainAreaFractionTablet = 0.58;

  /// Kısa kenarı bundan büyük cihaz tablet sayılır.
  static const tabletShortestSide = 600.0;

  /// Sağ panelin altına inmeyeceği genişlik (dar 16:9 telefonlarda ana düğme sığsın).
  static const panelMinWidth = 230.0;

  // Düğme
  static const buttonRadius = 10.0;
  static const buttonShadow = 3.0;
  static const minTouch = 44.0;
  static const buttonLargeHeight = 50.0;
  static const buttonPaddingH = 14.0;
  static const buttonText = 15.0;
  static const buttonTextLarge = 18.0;
  static const buttonIcon = 17.0;
  static const buttonLetterSpacing = 0.4;

  // Kart
  static const cardBorderSelected = 2.0;
  static const cardBorder = 1.0;

  // Boşluklar
  static const gapTiny = 4.0;
  static const gap = 8.0;
  static const gapMedium = 10.0;
  static const gapLarge = 14.0;
  static const gapXLarge = 20.0;

  // İkaz şeridi
  static const hazardStripeHeight = 5.0;

  /// Şerit içindeki tek çizgi genişliği (sarı + siyah bir çift = 2 ×).
  static const hazardStripeBand = 8.0;

  // Yazı
  static const bodyText = 13.0;
  static const displayLineHeight = 1.1;
  static const smallText = 12.0;
  static const captionText = 11.0;
  static const titleText = 18.0;
  static const headlineText = 22.0;
  static const statValue = 16.0;
  static const statLabel = 11.0;

  // Açılış ekranı
  static const entryTitle = 44.0;
  static const entryTagline = 14.0;
  static const entryStripeHeight = 10.0;
  static const entryStripeWidth = 360.0;
  static const entryButtonWidth = 200.0;
  static const entryIcon = 52.0;

  // Şirket sekmesi
  static const rankRowHeight = 28.0;
  static const rankNumberWidth = 28.0;

  /// Sıralama kutusunda aynı anda görünen satır sayısı (kutu yüksekliği).
  static const rankVisibleRows = 5.0;
  static const progressHeight = 6.0;
  static const regionChipHeight = 28.0;
  static const settingsRowHeight = 44.0;

  // Yer tutucu sekme
  static const comingSoonIcon = 48.0;

  // İlk kullanım balonu
  static const tutorialMaxWidth = 280.0;
  static const tutorialArrow = 10.0;
  static const tutorialRadius = 10.0;
  static const tutorialText = 13.0;
  static const tutorialStepText = 10.5;
  static const tutorialElevation = 6.0;
  static const tutorialSkipHeight = 30.0;

  /// Sağa bakan okun balonun alt kenarından yüksekliği.
  static const tutorialArrowLift = 12.0;

  /// Şantiye sahnesindeki küçük balon: sahnenin sağ altında, yer altındaki boş toprakta
  /// (çukur solda, ekskavatör/kamyon zeminin üstünde kalır), "Dokun, kaz!" ipucunun üstünde.
  static const tutorialSceneBottomClear = 54.0;
  static const tutorialSceneLeftShare =
      0.44; // ana alan genişliğinin; çukur ~%40'ta biter
  static const tutorialSceneMaxWidth = 340.0;
  static const tutorialCompactText = 12.0;

  // Diyalog
  static const dialogMaxWidth = 400.0;

  // Tablet ölçeği: kısa kenar / taban, [1, azami] aralığında; tüm arayüz orantılı büyür.
  static const tabletUiScaleBase = 600.0;
  static const tabletUiScaleMax = 1.35;

  // Firma kimliği
  static const logoTopBar = 22.0;
  static const logoRank = 20.0;
  static const logoCard = 44.0;
  static const logoPreview = 88.0;
  static const logoGridCell = 52.0;
  static const logoRadiusFraction = 0.22;
  static const logoInsetFraction = 0.1;
  static const colorSwatch = 34.0;
  static const companyNameMaxLength = 24;
  static const topBarNameMaxWidth = 120.0;

  // Sonraki hedef rozeti (üst şerit)
  static const goalChipHeight = 22.0;
  static const goalChipMaxWidth = 260.0;
  static const goalText = 11.5;

  // Kimlik daveti (kabuk üstü)
  static const inviteMaxWidth = 380.0;

  // Holding
  static const perkCardWidth = 168.0;
  static const perkPipSize = 7.0;

  // İlçe haritası (ilçe seçimi, şube açma)
  static const districtTileGap = 3.0;
  static const districtTileMaxAspect = 1.15;
  static const districtTileBaseHeight = 46.0;
  static const districtTileMaxScale = 1.5;
  static const districtTileRadius = 7.0;
  static const districtName = 11.5;
  static const districtMeta = 9.5;
  static const districtIcon = 10.0;
  static const districtSoilDot = 7.0;
  static const districtFlag = 11.0;
  static const districtBosphorus = 18.0;
  static const districtBosphorusSpacing = 1.6;
  static const districtSideLabel = 14.0;
  static const districtBarHeight = 50.0;
  static const districtSlotWidth = 132.0;
  static const districtConfirmWidth = 190.0;
  static const districtListTileWidth = 120.0;
  static const districtListTileHeight = 46.0;
  static const districtDisabledOpacity = 0.4;

  // Firma sınıfı rozeti ve şart çubukları (Aşama 7)
  static const classBadge = 46.0;
  static const classBadgeCompact = 34.0;
  static const classBadgeTopBar = 18.0;
  static const classBadgeTextFraction = 0.62;
  static const progressHeightThin = 4.0;

  // Merkez (dashboard)
  static const kpiTileHeight = 50.0;
  static const kpiValue = 17.0;
  static const kpiIcon = 13.0;
  static const kpiColumnsWide = 6;
  static const kpiColumnsMedium = 4;
  static const kpiColumnsNarrow = 3;
  static const kpiWideMinWidth = 640.0;
  static const kpiMediumMinWidth = 440.0;
  static const dashTopRowHeight = 172.0;
  static const dashChartFlex = 3;
  static const dashSideFlex = 2;
  static const dashChartBarFill = 0.7;
  static const dashChartNetLine = 2.0;
  static const dashChartNetDot = 2.5;
  static const dashChartZeroLine = 1.0;
  static const dashChartAxisText = 9.5;
  static const dashChartMinHeadroom = 0.08;
  static const dashLegendDot = 7.0;
  static const dashSiteRows = 4;
  static const dashSiteRowHeight = 36.0;
  static const dashJobRows = 8;
  static const dashJobRowHeight = 26.0;
  static const dashJobFlexAddress = 4;
  static const dashJobFlexClient = 3;
  static const dashJobFlexMoney = 2;
  static const dashOnTimeColumn = 30.0;
  static const dashAlertRowHeight = 30.0;
  static const dashPendingValue = 20.0;
  static const dashEmptyIcon = 28.0;

  // Şirket: ofis / garaj kartları
  static const facilityIcon = 30.0;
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
