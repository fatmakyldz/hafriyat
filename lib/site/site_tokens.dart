// Ajan 3 — şantiye görsel ölçüleri, animasyon süreleri ve yer tutucu renkleri.
// Oyun dengesi DEĞİLDİR (o balance.json "site" bölümünde); dosya adı tokens.dart ile
// bittiği için gömülü sayı taramasından muaftır.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/core.dart' show SoilType;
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

  /// Çukur: sol duvar dik (iksalı), sağ yan rampa. İş başında dar; kazı ilerledikçe
  /// (derinlik oranı d = 0..1) sol duvar sola, üst sağ kenar sağa açılır.
  static const pitLeftStartFrac = 0.14; // w, d = 0
  static const pitLeftFrac = 0.05; // w, d = 1
  static const pitRightStartFrac = 0.30; // w, d = 0
  static const pitRightFrac = 0.41; // w, d = 1
  static const pitRampRunPerDepth = 0.55; // rampa yatay / düşey
  static const pitMinFloorFrac = 0.10; // w, taban en az bu kadar geniş
  static const pitMinVisibleDepthFrac = 0.015; // u, iş başında hafif çukur
  static const pitDepthLerpPerSec = 3.0;
  static const pitRimStroke = 2.0;
  static const pitShadeAlpha = 0.58; // çukurun arka duvarı (strata) karartması
  static const pitFloorThick = 0.022; // u, gevşek toprak tabanı
  static const roadLeftFrac = 0.55; // w
  static const roadDepth = 0.05; // u, asfaltın zeminden aşağı kalınlığı
  static const roadDashW = 0.05; // u
  static const roadDashGap = 0.05; // u
  static const roadDashH = 0.006; // u

  /// Toprak kesiti (scene_strata.png) bant sınırları, toprak derinliğinin oranı —
  /// tool/art/site_scene/make_scene.py BANDS ile aynı. Kod bunları ayrıntı yerleşimi için okur.
  static const strataClayAt = 0.12;
  static const strataGravelAt = 0.32;
  static const strataRockAt = 0.50;

  // ── İksa (çukurun arka duvarı ve sol duvarı) ─────────────────────
  static const pileSpacing = 0.075; // u
  static const pileW = 0.012; // u (arka duvar)
  static const frontPileW = 0.022; // u (sol duvar, kesitte)
  static const pileCapH = 0.018; // u, zeminin üstünde kalan baş
  static const walerEvery = 0.11; // u, kuşak aralığı (zeminden)
  static const walerH = 0.014; // u
  static const rakerMinDepth = 0.16; // u, bu derinlikten sonra eğik destek
  static const rakerRun = 0.09; // u
  static const pileStroke = 1.2;
  static const guardPostEvery = 0.05; // u
  static const guardH = 0.04; // u
  static const guardLen = 0.12; // u, sol duvarın solunda

  // ── Toprak ayrıntıları (x: w oranı, y: toprak derinliği oranı, boy: u) ─
  static const rockX = 0.27, rockY = 0.62, rockH = 0.07;
  static const rock2X = 0.50, rock2Y = 0.78, rock2H = 0.09;
  static const rootX = 0.47, rootY = 0.0, rootH = 0.07;
  static const root2X = 0.10, root2Y = 0.0, root2H = 0.06;
  static const pipeY = 0.20; // eski boru (sol duvardan çukura uzanır)
  static const pipeH = 0.035;
  static const pipeLen = 0.16; // u
  static const pipeStick = 0.035; // u, açığa çıkınca duvardan taşan kısım

  // ── Arka plan (alt kenar zemin çizgisi; boy u oranı) ─────────────
  static const craneTowerXFrac = 0.70; // w, kule ekseni
  static const craneTowerInImage = 0.70; // resim genişliğinin oranı
  static const craneH = 0.46;
  static const craneOpacity = 0.55;
  static const buildingAX = -0.02; // w, sol kenar
  static const buildingAH = 0.36;
  static const buildingBX = 0.86; // w
  static const buildingBH = 0.40;
  static const buildingBOpacity = 0.85;
  static const scaffoldH = 0.25;
  static const scaffoldOverlap = 0.04; // u, binanın önüne biner
  static const fenceH = 0.065;
  static const signX = 0.21; // w, sol kenar
  static const signH = 0.17;
  static const backdropSink =
      0.5; // zemin şeridinin bu payı kadar aşağıdan başlar

  /// scene_sign.png yazı alanı (resmin oranı) — make_scene.py SIGN_FACE ile aynı.
  static const craneAspect =
      640 / 720; // make_scene.py çıktı boyutları (gen/boy)
  static const buildingAAspect = 400 / 600;
  static const buildingBAspect = 300 / 640;
  static const scaffoldAspect = 200 / 420;
  static const fenceAspect = 512 / 96;
  static const signAspect = 420 / 250;
  static const rockAspect = 200 / 150;
  static const rootAspect = 280 / 170;
  static const strataAspect = 1024 / 512;
  static const signFaceL = 0.07,
      signFaceT = 0.08,
      signFaceR = 0.93,
      signFaceB = 0.66;
  static const signTitleShare = 0.40; // yazı alanı yüksekliğinin
  static const signSubShare = 0.26;
  static const signSubMinScale =
      0.6; // adres sığmazsa en fazla bu kadar küçülür
  static const signPad = 0.04; // yazı alanı genişliğinin

  // ── İşçiler ───────────────────────────────────────────────────────
  static const maxWorkers = 3;
  static const workerH = 0.11; // u
  static const workerAspect = 120 / 180;
  static const workerSwingSec = 0.45; // kürek pozu değişimi
  static const workerFloorX = 0.30; // taban genişliğinin oranı (soldan)
  static const worker2XFrac = 0.60; // w, yol kenarı
  static const worker3OnScaffold = 0.55; // iskele yüksekliğinin oranı (alttan)
  static const workerCheerJump = 0.02; // u
  static const workerCheerHz = 3.0;

  // ── Kamyon kuyruğu (arka şerit) ───────────────────────────────────
  static const queueMax = 3;
  static const queueScale = 0.72;
  static const queueFirstOffset = 0.17; // u, yükleme noktasından sağa
  static const queueSpacing = 0.30; // u
  static const queueLaneLift = 0.025; // u
  static const queueDim = 0.78; // renk çarpanı (uzak)
  static const queueIdleAmp = 0.003; // u, motor titremesi
  static const queueIdleHz = 9.0;
  static const queueNudgeSec = 0.6;
  static const queueNudge = 0.08; // u, kamyon değişiminde ileri kayma

  // ── Bitiş anı ─────────────────────────────────────────────────────
  static const finishStampSize = 0.22; // u
  static const finishStampSec = 0.6;
  static const finishStampYFrac = 0.45; // çukur derinliğinin
  static const finishConcreteH = 0.025; // u, grobeton tabanı
  static const finishCheckStroke = 0.035; // u
  static const confettiPerBurst = 40;

  /// Onay işareti köşeleri (mühür yarıçapının oranı).
  static const checkAX = -0.45, checkAY = 0.0;
  static const checkBX = -0.1, checkBY = 0.35;
  static const checkCX = 0.5, checkCY = -0.35;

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
  static const excBucketLoadRadius = 0.28; // kova boyunun, taşınan toprak
  static const excBucketLoadAt = 0.55; // kova boyunun, pivottan ağza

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
  static const truckHeapInset = 0.03; // genişliğin, kasa kenarından
  static const truckHeapSink = 0.25; // yüksekliğin, yığın tabanı kasanın içinde
  static const truckParkXFrac = 0.78; // w, yükleme noktası (kamyon ortası)
  static const truckDriveSec = 0.7;

  /// Görsel kamyon döngüsü bundan kısa olamaz: hızlı işlerde sahne yükü büyütülür.
  static const truckMinCycleSec = 1.4;

  // ── Toprak parçacıkları ───────────────────────────────────────────
  static const dirtPoolSize = 96;
  static const dirtPerTap = 7;
  static const dirtLifeSec = 0.6;
  static const dirtSpeedMin = 0.35; // u/sn
  static const dirtSpeedMax = 0.75; // u/sn
  static const dirtGravity = 1.8; // u/sn²
  static const dirtSizeMin = 0.012; // u
  static const dirtSizeMax = 0.028; // u
  static const dirtSpreadRad = math.pi / 3;

  /// Kova boşaltırken toprak akışı (kovadan kamyon kasasına).
  static const streamFromPhase = 0.58;
  static const streamPerSec = 70.0;
  static const streamSpread = 0.05; // u/sn yatay
  static const streamSizeMin = 0.010;
  static const streamSizeMax = 0.022;
  static const streamLifeSec = 1.2;

  /// Kazarken toz bulutu (kovanın ucunda).
  static const dustPoolSize = 28;
  static const dustUntilPhase = 0.22;
  static const dustPerSec = 14.0;
  static const dustPerTap = 3;
  static const dustLifeSec = 0.9;
  static const dustR0 = 0.012; // u
  static const dustR1 = 0.05; // u
  static const dustRise = 0.06; // u/sn
  static const dustDrift = 0.04; // u/sn
  static const dustAlpha = 0.55;

  static const confettiPoolSize = 80;
  static const confettiSpeedMin = 0.5;
  static const confettiSpeedMax = 1.1;
  static const confettiLifeSec = 1.6;
  static const confettiGravity = 0.9;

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

  // ── Zemin çeşidi (Aşama 6, job.soil) ──────────────────────────────
  /// Kayalık: çukurun arka duvarındaki kaya katmanları (toprak derinliği oranı).
  static const rockWallStart = 0.07; // ilk katmanın üstü
  static const rockWallBand = 0.085; // katman kalınlığı
  static const rockWallStep = 0.035; // u, kırık kenar nokta aralığı
  static const rockWallJag = 0.010; // u, kenar kırıklığı
  static const rockWallJointEvery = 0.11; // u, düşey derz aralığı
  static const rockWallStroke = 2.0;
  static const rockWallHighlight = 1.5;
  static const rockWallJagSeed = 7;
  static const rockWallJagCount = 23;
  static const rockWallLayerShift = 5; // katmanlar arası kırık deseni kayması

  /// Kırıcı uç (scene_breaker.png, 384×160): kol ekseninde, kova boyunun katı.
  static const breakerLen = 1.15;
  static const breakerThick = 0.48;
  static const breakerEmbed =
      0.5; // pitFloorThick oranı: keski tabana bu kadar gömülür
  static const breakerTipAt = 0.97; // boyun oranı, keski ucu
  static const breakerHz = 18.0; // vuruş titreşimi
  static const breakerAmp = 0.006; // u
  static const breakerSparksPerSec = 26.0;
  static const breakerSparkCount = 3;
  static const breakerChipCount = 2;
  static const breakerSparkSpeedMin = 0.25; // u/sn
  static const breakerSparkSpeedMax = 0.75;
  static const breakerSparkLifeSec = 0.32;
  static const sparksPerTapRock = 9;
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
  static final farRim = Color.lerp(
    AppColors.soilLight,
    AppColors.asphalt,
    0.25,
  )!;
  static const signFallback = AppColors.yellow;
  static final roadDash = AppColors.text.withValues(alpha: 0.7);
  static final pitShade = AppColors.asphalt.withValues(
    alpha: SiteSceneTokens.pitShadeAlpha,
  );
  static final pitFloor = Color.lerp(
    AppColors.soilDark,
    AppColors.soilLight,
    0.35,
  )!;
  static final strataTop = Color.lerp(
    AppColors.soilDark,
    AppColors.asphalt,
    0.28,
  )!;
  static final strataClay = Color.lerp(
    AppColors.soilLight,
    AppColors.warning,
    0.1,
  )!;
  static final strataGravel = Color.lerp(
    AppColors.soilDark,
    AppColors.steel,
    0.22,
  )!;
  static final strataRock = Color.lerp(
    AppColors.card,
    AppColors.soilDark,
    0.45,
  )!;
  static const pile = AppColors.steel;
  static final pileBack = Color.lerp(AppColors.steel, AppColors.asphalt, 0.35)!;
  static const waler = AppColors.yellowDark;
  static const ink = Color(0xFF141518);
  static const guardPost = AppColors.warning;
  static const guardRail = AppColors.text;
  static const signTitle = AppColors.asphalt;
  static const signSub = AppColors.soilDark;
  static final concrete = Color.lerp(AppColors.steel, AppColors.text, 0.55)!;
  static const stamp = AppColors.profit;
  static const stampCheck = AppColors.text;
  static final dust = Color.lerp(AppColors.soilLight, AppColors.text, 0.45)!;
  static final queueTint = Color.lerp(
    AppColors.asphalt,
    AppColors.text,
    SiteSceneTokens.queueDim,
  )!;
  static const confetti = [
    AppColors.yellow,
    AppColors.warning,
    AppColors.profit,
    AppColors.text,
  ];
  static final craneTint = AppColors.text.withValues(
    alpha: SiteSceneTokens.craneOpacity,
  );
  static final buildingBTint = AppColors.text.withValues(
    alpha: SiteSceneTokens.buildingBOpacity,
  );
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

  /// Kıvılcım havuzu (kırıcı ve altın kova): sarı, turuncu, beyaz.
  static const sparkColors = [
    AppColors.yellow,
    AppColors.warning,
    AppColors.text,
  ];

  /// Zemine göre toprak tonu: [açık, koyu] — parçacık, kasa yükü ve çukur tabanı.
  /// Yumuşak açık/gevşek, killi koyu/plastik, kayalık gri kırma taş.
  static final soilDirt = <SoilType, List<Color>>{
    SoilType.soft: [
      Color.lerp(AppColors.soilLight, AppColors.text, 0.32)!,
      Color.lerp(AppColors.soilLight, AppColors.text, 0.15)!,
    ],
    SoilType.clay: [
      Color.lerp(AppColors.soilDark, AppColors.loss, 0.22)!,
      Color.lerp(AppColors.soilDark, AppColors.asphalt, 0.25)!,
    ],
    SoilType.rock: [
      AppColors.steel,
      Color.lerp(AppColors.steel, AppColors.asphalt, 0.4)!,
    ],
  };
  static final soilPitFloor = <SoilType, Color>{
    SoilType.soft: Color.lerp(AppColors.soilLight, AppColors.text, 0.22)!,
    SoilType.clay: Color.lerp(AppColors.soilDark, AppColors.loss, 0.15)!,
    SoilType.rock: Color.lerp(AppColors.steel, AppColors.soilDark, 0.45)!,
  };

  /// Kayalık çukur duvarı katmanları (gölgede: koyulaştırılmış) ve kontur.
  static final rockWall = [
    Color.lerp(AppColors.steel, AppColors.asphalt, 0.38)!,
    Color.lerp(AppColors.steel, AppColors.soilDark, 0.5)!,
    Color.lerp(AppColors.steel, AppColors.asphalt, 0.55)!,
  ];
  static final rockWallLight = Color.lerp(
    AppColors.steel,
    AppColors.text,
    0.35,
  )!;
  static const breakerFallback = AppColors.yellowDark;

  /// Sağ paneldeki zemin rozetinin rengi.
  static final soilBadge = <SoilType, Color>{
    SoilType.soft: Color.lerp(AppColors.soilLight, AppColors.text, 0.35)!,
    SoilType.clay: Color.lerp(AppColors.soilLight, AppColors.loss, 0.35)!,
    SoilType.rock: Color.lerp(AppColors.steel, AppColors.text, 0.25)!,
  };

  /// Bölge silüetine uygulanan saydamlık (uzak görünsün).
  static final regionTint = AppColors.text.withValues(
    alpha: SiteSceneTokens.regionOpacity,
  );
}

/// Şantiyeler sekmesi ve hakediş ekranı arayüz ölçüleri.
abstract final class SiteUiTokens {
  static const tabBarHeight = 40.0;
  static const tabMinWidth = 96.0;
  static const tabIndicator = 3.0;
  static const tabIconSize = 16.0;
  static const tabLabelSize = 14.0;
  static const secondsPerMinute = 60;
  static const panelPadding = 10.0;
  static const statGap = 8.0;
  static const progressHeight = 8.0;
  static const progressRadius = 4.0;
  static const labelSize = 12.0;
  static const bodySize = 13.0;
  static const detailSize = 12.0; // sağ paneldeki küçük ayrıntı satırları
  static const detailValueSize = 13.0;
  static const detailGap = 3.0;
  static const valueSize = 18.0;
  static const titleSize = 16.0;
  static const subtitleSize = 12.0; // panel başlığı altındaki iş türü satırı
  static const soilBadgeSize = 11.0;
  static const soilBadgeIcon = 13.0;
  static const soilBadgePadH = 6.0;
  static const soilBadgePadV = 2.0;
  static const soilBadgeRadius = 8.0;
  static const soilBadgeBorder = 1.5;
  static const emptyIconSize = 48.0;
  static const emptyTitleSize = 18.0;
  static const tapHintSize = 13.0;
  static const tapHintPadding = 5.0;
  static const tapHintOpacity = 0.55;

  // Panelde ana düğmenin üstündeki ikincil düğme ("Reklam izle, hemen bitir")
  static const secondaryButtonHeight = 36.0;
  static const secondaryButtonText = 13.0;
  static const secondaryButtonIcon = 16.0;

  // Hakediş
  static const paymentTitleSize = 18.0;
  static const paymentAddressSize = 13.0;
  static const paymentBadgeLogo = 36.0;
  static const paymentBadgeText = 16.0;
  static const paymentRowLabelSize = 13.0;
  static const paymentRowValueSize = 16.0;
  static const paymentRowGap = 4.0;
  static const paymentNetLabelSize = 15.0;
  static const paymentNetSize = 48.0;
  static const paymentPadding = 16.0;
  static const paymentRowsDuration = Duration(milliseconds: 900);
  static const paymentNetCountUp = Duration(milliseconds: 1400);
  static const paymentRowFade =
      0.35; // her satırın görünme payı (0..1 aralığında)
  static const paymentDoubledHold = Duration(milliseconds: 1500);

  // Kombo sayacı (sağ panel)
  static const comboLabelSize = 12.0;
  static const comboValueSize = 24.0;
  static const comboHintSize = 11.0;
  static const comboBarHeight = 4.0;
  static const comboPopScale = 1.35;
  static const comboPopDuration = Duration(milliseconds: 280);
  static const comboPadding = 6.0;
  static const comboRadius = 10.0;
  static const comboBorder = 2.0;

  // Altın kova uçan para
  static const cashPopDuration = Duration(milliseconds: 1000);
  static const cashPopRise = 80.0;
  static const cashPopSize = 18.0;
  static const cashPopIcon = 18.0;
  static const cashPopOffsetX = 40.0;

  // Şans kartı (ana alanın üstünde)
  static const chanceCardWidth = 260.0;
  static const chanceCardPadding = 8.0;
  static const chanceCardRadius = 12.0;
  static const chanceCardBorder = 2.0;
  static const chanceIconBox = 32.0;
  static const chanceIconSize = 20.0;
  static const chanceSpriteSize = 36.0; // card_*.png (kendi zemini var)
  static const chanceTitleSize = 15.0;
  static const chanceBodySize = 12.0;
  static const chanceBodyMaxLines = 3;
  static const chanceButtonText = 13.0;
  static const chanceButtonPadH = 10.0;
  static const chanceSlideDuration = Duration(milliseconds: 250);
  static const chanceSlideOffset = -0.3;

  // Muhasebeci bildirimi
  static const noticeMaxWidth = 300.0;
  static const noticeTitleSize = 14.0;
  static const noticeBodySize = 12.0;
  static const noticeIconSize = 18.0;
  static const noticeVisible = Duration(seconds: 5);
}
