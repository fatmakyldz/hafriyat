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
  static const wheelResultSize = 34.0;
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
  static const missionIcon = 30.0;
  static const missionProgressHeight = 10.0;
  static const missionClaimWidth = 120.0;

  // Mağaza
  static const shopIcon = 56.0;
  static const shopCardMaxWidth = 460.0;

  // "Sen yokken" paneli
  static const offlineCardMaxWidth = 520.0;
  static const offlineIcon = 40.0;
  static const offlineStatSize = 22.0;

  // Sayfa
  static const closeIcon = 26.0;
  static const pagePadding = 16.0;

  // Zamanlama
  static const dayCheckInterval = Duration(minutes: 1);
  static const restoreTimeout = Duration(seconds: 20);
  static const adShowTimeout = Duration(minutes: 3);
  static const adRetryDelay = Duration(seconds: 30);

  // Yerel bildirim kimlikleri
  static const notifIdJobDone = 1;
  static const notifIdWheel = 2;
}
