// Ajan 3 — şantiye görsel ölçüleri, animasyon süreleri ve yer tutucu renkleri.
// Oyun dengesi DEĞİLDİR (o balance.json "site" bölümünde); dosya adı tokens.dart ile
// bittiği için gömülü sayı taramasından muaftır.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../ui/kit/kit.dart';

/// Sahne yerleşimi: yatay konumlar sahne genişliği (w) oranı; boylar u oranıdır,
/// u = min(h, w / [sceneRefAspect]) (SiteGame.unit). Telefonda u = h.
abstract final class SiteSceneTokens {
  /// Yerleşimin tasarlandığı en dar en/boy oranı: daha dar (tablet) sahnede boylar
  /// genişliğe göre küçülür, ekskavatör ile kamyon arasında boşluk kalır.
  static const sceneRefAspect = 1.55;

  /// Uzun sahnede (h > u) artan yüksekliğin toprağa düşen payı (kalanı gökyüzü).
  static const tallExtraSoilShare = 0.35;

  // ── Bölge silüeti (region_<id>.png, yatay döşenir) ────────────────
  static const regionHeight = 0.30; // u
  static const regionOpacity = 0.55;

  // ── Zemin ──────────────────────────────────────────────────────────
  static const groundYFrac = 0.42; // u (telefonda h); toprak = (1 − bu) × u
  static const groundTopThickFrac = 0.035; // u
  static const soilLightShareOfDepth =
      0.45; // zeminden alta kadar olan derinliğin
  static const pitLeftFrac = 0.04; // w
  static const pitRightFrac = 0.40; // w
  static const pitSlopeFrac = 0.06; // w, taban kenar içe çekilme
  static const pitMinVisibleDepthFrac = 0.015; // u, iş başında hafif çukur
  static const pitDepthLerpPerSec = 3.0;
  static const pitRimStroke = 2.0;
  static const roadLeftFrac = 0.55; // w

  // ── Ekskavatör (u oranı) ──────────────────────────────────────────
  static const excCenterXFrac = 0.47; // w
  static const excBodyW = 0.30;
  static const excBodyH = 0.20;
  static const excTrackH = 0.06;
  static const excBoomPivotX = 0.30; // gövde genişliğinin oranı, soldan
  static const excBoomPivotY = 0.18; // gövde yüksekliğinin oranı, üstten
  static const excBoomLen = 0.36;
  static const excBoomThick = 0.055;
  static const excArmLen = 0.40;
  static const excArmThick = 0.045;
  static const excBucketSize = 0.10;
  static const excBucketLoadRadius = 0.45; // kova boyunun, taşınan toprak

  /// Dünya açıları (radyan, saat yönü pozitif, 0 = sağ). Poz anahtarları:
  /// kaz (sığ / derin çukur), kaldır, kamyona dön, boşalt.
  static const boomReachShallow = -2.60;
  static const boomReachDeep = -3.40;
  static const armReachShallow = 2.02;
  static const armReachDeep = 1.60;
  static const bucketReach = 2.40;
  static const boomLift = -2.75;
  static const armLift = 2.20;
  static const bucketLift = -2.30;
  static const boomSwing = -0.50;
  static const armSwing = 0.30;
  static const bucketSwing = -1.00;
  static const boomDump = -0.55;
  static const armDump = 0.45;
  static const bucketDump = 1.70;
  static const boomRest = -2.75;
  static const armRest = 2.60;
  static const bucketRest = 0.30;

  /// Bom yukarıdan dönerken (yandan bakışta) kısalmış görünür: |cos| ile bu oran arası.
  static const boomForeshortenMin = 0.6;

  /// Döngü içindeki poz sınırları (0..1): kaz → kaldır → dön → boşalt → geri.
  static const phaseLiftAt = 0.25;
  static const phaseSwingAt = 0.50;
  static const phaseDumpAt = 0.65;
  static const phaseReturnAt = 0.80;

  /// Bir kamyon kaç kovada dolar (ekskavatör döngüsü = kamyon döngüsü / bu).
  static const bucketsPerTruck = 3;
  static const excCycleMinSec = 1.1;
  static const excCycleMaxSec = 4.0;

  /// Dokunuş geri bildirimi: kova sarsıntısı (radyan) ve sönme hızı.
  static const tapKickAngle = 0.35;
  static const tapKickDecayPerSec = 6.0;
  static const tapPhaseBoost = 0.08;

  // ── Kamyon (u oranı) ──────────────────────────────────────────────
  static const truckW = 0.46;
  static const truckH = 0.17;
  static const truckCabFrac = 0.28; // genişliğin
  static const truckWheelR = 0.035;
  static const truckBedHeapMax = 0.08;
  static const truckParkXFrac = 0.78; // w, yükleme noktası (kamyon ortası)
  static const truckDriveSec = 0.7;

  /// Görsel kamyon döngüsü bundan kısa olamaz: hızlı işlerde sahne yükü büyütülür.
  static const truckMinCycleSec = 1.4;

  // ── Toprak parçacıkları ───────────────────────────────────────────
  static const dirtPoolSize = 32;
  static const dirtPerTap = 6;
  static const dirtLifeSec = 0.6;
  static const dirtSpeedMin = 0.35; // u/sn
  static const dirtSpeedMax = 0.75; // u/sn
  static const dirtGravity = 1.8; // u/sn²
  static const dirtSizeMin = 0.012; // u
  static const dirtSizeMax = 0.028; // u
  static const dirtSpreadRad = math.pi / 3;

  // ── Altın kova ────────────────────────────────────────────────────
  static const goldenSize = 0.14; // u
  static const goldenXMinFrac = 0.10; // w
  static const goldenXMaxFrac = 0.42; // w
  static const goldenYMinFrac = 0.10; // h (gökyüzü)
  static const goldenYMaxFrac = 0.26; // h
  static const goldenHitPad = 0.10; // u, parmak için cömert isabet payı
  static const goldenBobAmp = 0.015; // u
  static const goldenBobRadPerSec = 6.0;
  static const goldenGlowRadius = 0.85; // boyun
  static const goldenBlinkShare = 0.3; // son bu oranda yanıp söner
  static const goldenBlinkHz = 8.0;
  static const goldenHandleStroke = 0.12; // boyun
  static const goldenAspect = 0.75; // yükseklik / genişlik
}

/// Yer tutucu renkleri (sprite gelene kadar). Hepsi AppColors'tan türetilir.
abstract final class SiteSceneColors {
  static final sky = Color.lerp(AppColors.steel, AppColors.text, 0.35)!;
  static final skyLow = Color.lerp(AppColors.steel, AppColors.text, 0.6)!;
  static final groundTop = Color.lerp(
    AppColors.soilLight,
    AppColors.text,
    0.2,
  )!;
  static const soilLight = AppColors.soilLight;
  static const soilDark = AppColors.soilDark;
  static final pit = Color.lerp(AppColors.soilDark, AppColors.asphalt, 0.55)!;
  static const pitRim = AppColors.soilDark;
  static const road = AppColors.asphalt;
  static const excBody = AppColors.yellow;
  static const excTrack = AppColors.asphalt;
  static const excBoom = AppColors.yellowDark;
  static const excArm = AppColors.yellow;
  static const excBucket = AppColors.steel;
  static const truckBody = AppColors.warning;
  static final truckCab = Color.lerp(
    AppColors.warning,
    AppColors.asphalt,
    0.35,
  )!;
  static const truckWheel = AppColors.asphalt;
  static const truckLoad = AppColors.soilLight;
  static const dirt = AppColors.soilLight;
  static const golden = AppColors.yellow;
  static final goldenGlow = AppColors.yellow.withValues(alpha: 0.35);
  static const goldenHandle = AppColors.yellowDark;
  static const sparks = AppColors.yellow;

  /// Bölge silüetine uygulanan saydamlık (uzak görünsün).
  static final regionTint = AppColors.text.withValues(
    alpha: SiteSceneTokens.regionOpacity,
  );
}

/// Şantiyeler sekmesi ve hakediş ekranı arayüz ölçüleri.
abstract final class SiteUiTokens {
  static const tabBarHeight = 48.0;
  static const tabMinWidth = 96.0;
  static const tabIndicator = 3.0;
  static const tabIconSize = 18.0;
  static const tabLabelSize = 16.0;
  static const secondsPerMinute = 60;
  static const panelPadding = 12.0;
  static const statGap = 10.0;
  static const progressHeight = 14.0;
  static const progressRadius = 7.0;
  static const labelSize = 13.0;
  static const valueSize = 22.0;
  static const titleSize = 20.0;
  static const emptyIconSize = 64.0;
  static const emptyTitleSize = 28.0;
  static const tapHintSize = 18.0;
  static const tapHintPadding = 8.0;
  static const tapHintOpacity = 0.55;

  // Panelde ana düğmenin üstündeki ikincil düğme ("Reklam izle, hemen bitir")
  static const secondaryButtonHeight = 40.0;
  static const secondaryButtonText = 15.0;
  static const secondaryButtonIcon = 18.0;

  // Hakediş
  static const paymentTitleSize = 34.0;
  static const paymentRowLabelSize = 16.0;
  static const paymentRowValueSize = 22.0;
  static const paymentRowGap = 6.0;
  static const paymentNetLabelSize = 20.0;
  static const paymentNetSize = 48.0;
  static const paymentPadding = 20.0;
  static const paymentRowsDuration = Duration(milliseconds: 900);
  static const paymentNetCountUp = Duration(milliseconds: 1400);
  static const paymentRowFade =
      0.35; // her satırın görünme payı (0..1 aralığında)
  static const paymentDoubledHold = Duration(milliseconds: 1500);

  // Kombo sayacı (sağ panel)
  static const comboLabelSize = 14.0;
  static const comboValueSize = 44.0;
  static const comboHintSize = 12.0;
  static const comboBarHeight = 6.0;
  static const comboPopScale = 1.35;
  static const comboPopDuration = Duration(milliseconds: 280);
  static const comboPadding = 8.0;
  static const comboRadius = 12.0;
  static const comboBorder = 2.0;

  // Altın kova uçan para
  static const cashPopDuration = Duration(milliseconds: 1000);
  static const cashPopRise = 80.0;
  static const cashPopSize = 26.0;
  static const cashPopIcon = 24.0;
  static const cashPopOffsetX = 40.0;

  // Şans kartı (ana alanın üstünde)
  static const chanceCardWidth = 300.0;
  static const chanceCardPadding = 10.0;
  static const chanceCardRadius = 12.0;
  static const chanceCardBorder = 2.0;
  static const chanceIconBox = 40.0;
  static const chanceIconSize = 26.0;
  static const chanceSpriteSize = 48.0; // card_*.png (kendi zemini var)
  static const chanceTitleSize = 18.0;
  static const chanceBodySize = 13.0;
  static const chanceBodyMaxLines = 3;
  static const chanceButtonText = 15.0;
  static const chanceButtonPadH = 12.0;
  static const chanceSlideDuration = Duration(milliseconds: 250);
  static const chanceSlideOffset = -0.3;

  // Muhasebeci bildirimi
  static const noticeMaxWidth = 340.0;
  static const noticeTitleSize = 16.0;
  static const noticeBodySize = 13.0;
  static const noticeIconSize = 22.0;
  static const noticeVisible = Duration(seconds: 5);
}
