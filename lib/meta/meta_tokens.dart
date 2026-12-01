// Ajan 6 — meta modülünün görsel ölçüleri ve süreleri (denge değeri değildir).
import '../ui/kit/kit.dart';

abstract final class MetaTokens {
  // Üst şerit simgeleri
  static const topIconBox = 36.0;
  static const topIcon = 22.0;
  static const dot = 9.0;
  static const dotInset = 4.0;

  // Çark
  static const wheelPadding = 16.0;
  static const wheelExtraTurns = 6;
  static const wheelLabelSize = 14.0;
  static const wheelLabelRadiusFactor = 0.68;
  static const wheelHubFactor = 0.14;
  static const wheelRim = 4.0;
  static const wheelPointer = 22.0;
  static const wheelResultSize = 24.0;
  static const wheelSegmentColors = [
    AppColors.yellow,
    AppColors.card,
    AppColors.soilLight,
    AppColors.divider,
  ];
  static const wheelLabelOnLight = AppColors.asphalt;
  static const wheelLabelOnDark = AppColors.text;

  // Görevler
  static const missionCardGap = 10.0;
  static const missionIcon = 24.0;
  static const missionProgressHeight = 10.0;
  static const missionClaimWidth = 120.0;

  // Mağaza
  static const shopIcon = 56.0;
  static const shopCardMaxWidth = 460.0;

  // "Sen yokken" paneli
  static const offlineCardMaxWidth = 520.0;
  static const offlineIcon = 40.0;
  static const offlineStatSize = 18.0;

  // Sayfa
  static const closeIcon = 26.0;
  static const pagePadding = 16.0;

  // Yoğun telefon yazısı (v1.1 Bölüm 14.5): başlık ≤ 18, gövde 12–13
  static const pageTitle = 18.0;
  static const bodyText = 13.0;
  static const smallText = 12.0;

  // Başarımlar
  static const achievementIcon = 24.0;
  static const achievementRowGap = 6.0;
  static const achievementProgressHeight = 6.0;
  static const achievementRowPadding = 8.0;
  static const toastTop = 44.0;
  static const toastMaxWidth = 360.0;
  static const toastIcon = 22.0;
  static const toastRadius = 12.0;
  static const toastPaddingH = 14.0;
  static const toastPaddingV = 8.0;
  static const toastElevation = 6.0;
  static const toastVisible = Duration(milliseconds: 2800);
  static const toastFade = Duration(milliseconds: 250);

  // Zamanlama
  static const achievementCheckInterval = Duration(seconds: 5);
  static const scoreSubmitInterval = Duration(minutes: 5);
  static const gameCenterTimeout = Duration(seconds: 15);
  static const dayCheckInterval = Duration(minutes: 1);
  static const restoreTimeout = Duration(seconds: 20);
  static const adShowTimeout = Duration(minutes: 3);
  static const adRetryDelay = Duration(seconds: 30);

  // Yerel bildirim kimlikleri
  static const notifIdJobDone = 1;
  static const notifIdWheel = 2;
}
