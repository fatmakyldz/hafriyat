// Ajan 3 — şantiye sahnesi (Flame). Yalnızca GÖRSELLEŞTİRİR: hacim, süre ve para
// motordadır (GameState). Sahne her durum değişiminde [sync] ile yeni anlık görüntüyü
// alır; component'ler bir kez kurulur, durum değişiminde yeniden yaratılmaz. Parçacıklar
// sabit havuzlardır (kare başına nesne üretilmez).
//
// Katmanlar (arkadan öne): gökyüzü · bölge silüeti · vinç · komşu binalar · iskele · çit ·
// levha → toprak kesiti (strata) · ayrıntılar · çukur (karartılmış arka duvar, iksa,
// kuşaklar, rampa) · zemin şeridi · yol → kamyon kuyruğu · işçiler · kamyonlar ·
// ekskavatör → toprak / toz / kıvılcım / konfeti.
//
// Zemin (Aşama 6, job.soil) yalnızca görünümü değiştirir: kesit sprite'ı, toprak tonu;
// kayalıkta çukur duvarında kaya katmanları ve kovanın yerine kırıcı uç (kazıda kıvılcım).
// Hız farkı motordadır (Economy.soilSpeedMult).
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/painting.dart' show TextPainter, TextSpan;

import '../../core/core.dart' show SoilType;
import '../../ui/kit/kit.dart' show displayStyle;
import '../site_tokens.dart';
import 'site_sprites.dart';

typedef _T = SiteSceneTokens;
typedef _C = SiteSceneColors;

/// Sahnenin motordan aldığı her şey.
class SiteSceneSnapshot {
  const SiteSceneSnapshot({
    required this.jobId,
    required this.progress,
    required this.dugM3,
    required this.finished,
    required this.autoDigRate,
    this.regionId,
    this.truckCount = 1,
    this.workerCount = 1,
    this.signTitle = '',
    this.signSubtitle = '',
    this.soil = SoilType.clay,
  });

  /// İşin zemini (job.soil): kesit, toprak tonu, kayalıkta kırıcı.
  final SoilType soil;

  final String jobId;

  /// İşin bölgesi (balance.json regions[].id): arka plan silüeti için.
  final String? regionId;

  /// 0..1 (job.progress).
  final double progress;
  final double dugM3;
  final bool finished;

  /// economy.autoDigRate, m³/sn.
  final double autoDigRate;

  /// İşteki kamyon sayısı: biri yüklenir, kalanı (en fazla [SiteSceneTokens.queueMax])
  /// arka şeritte bekler.
  final int truckCount;

  /// Sahnedeki işçi sayısı (1..[SiteSceneTokens.maxWorkers]).
  final int workerCount;

  /// Şantiye levhası (ARB'den, görünüm verir).
  final String signTitle;
  final String signSubtitle;
}

/// balance.json "site" bölümünden sahnenin kullandığı değerler.
class SiteSceneConfig {
  const SiteSceneConfig({
    required this.truckLoadM3,
    required this.maxPitDepthFraction,
  });

  final double truckLoadM3;
  final double maxPitDepthFraction;
}

class SiteGame extends FlameGame {
  SiteGame(this.config) : spriteImages = Images(prefix: SiteSprites.prefix);

  final SiteSceneConfig config;
  final Images spriteImages;

  SiteSceneSnapshot? _snap;
  final _rng = math.Random();

  /// Ekrandaki çukur derinliği, toprak derinliğinin oranı (yumuşatılmış).
  double pitDepthFrac = 0;
  double _targetDepthFrac = 0;

  // Kamyon döngüsü (dugM3'e bağlı, motorla senkron).
  double _truckStartDug = 0;
  double truckFill = 0;

  /// Bitişten beri geçen süre (sn); < 0: iş sürüyor.
  double finishT = -1;

  /// Sahne saati (işçi ve kuyruk animasyonu).
  double clock = 0;

  late final _Backdrop _backdrop;
  _RegionSkyline get _skyline => _backdrop.skyline;
  late final _Ground _ground;
  late final _TruckQueue _queue;
  late final _Workers _workers;
  late final _Excavator _excavator;
  late final List<_Truck> _trucks;
  late final _DirtParticles _dirt;
  late final _Dust _dust;
  late final _GoldenBucket _golden;
  late final _DirtParticles _sparks;
  late final _DirtParticles _confetti;
  int _parked = 0;

  /// Ekskavatör her kova döngüsünü tamamladığında (iş sürerken) çağrılır;
  /// altın kova zarını görünüm atar (bkz. [showGolden]).
  void Function()? onBucket;

  @override
  Color backgroundColor() => _C.sky;

  @override
  Future<void> onLoad() async {
    _backdrop = _Backdrop();
    _ground = _Ground();
    _queue = _TruckQueue();
    _workers = _Workers();
    _excavator = _Excavator();
    _trucks = [_Truck(), _Truck()];
    _dirt = _DirtParticles(
      _rng,
      _C.soilDirt[SoilType.clay]!,
      _T.dirtPoolSize,
      _T.dirtGravity,
    );
    _dust = _Dust(_rng);
    _golden = _GoldenBucket();
    _sparks = _DirtParticles(
      _rng,
      _C.sparkColors,
      _T.dirtPoolSize,
      _T.dirtGravity,
    );
    _confetti = _DirtParticles(
      _rng,
      _C.confetti,
      _T.confettiPoolSize,
      _T.confettiGravity,
    );
    await addAll([
      _backdrop,
      _ground,
      _queue,
      _workers,
      ..._trucks,
      _excavator,
      _dirt,
      _dust,
      _golden,
      _sparks,
      _confetti,
    ]);
    _trucks[0].park();
    _trucks[1].hide();
    final snap = _snap;
    if (snap != null) _resetFor(snap);
    await _loadSprites();
  }

  Future<void> _loadSprites() async {
    Future<void> load(PlaceholderSprite p, String file) async =>
        p.sprite = await tryLoadSprite(spriteImages, file);
    await Future.wait([
      load(_backdrop.sky, SiteSprites.sky),
      load(_backdrop.crane, SiteSprites.sceneCrane),
      load(_backdrop.buildingA, SiteSprites.sceneBuildingA),
      load(_backdrop.buildingB, SiteSprites.sceneBuildingB),
      load(_backdrop.scaffold, SiteSprites.sceneScaffold),
      load(_backdrop.fence, SiteSprites.sceneFence),
      load(_backdrop.sign, SiteSprites.sceneSign),
      load(_ground.groundTop, SiteSprites.groundTop),
      load(_ground.strata, SiteSprites.sceneStrata),
      for (final e in _ground.strataBySoil.entries)
        load(e.value, SiteSprites.sceneStrataFor(e.key)),
      load(_excavator.breaker, SiteSprites.sceneBreaker),
      load(_ground.rock, SiteSprites.sceneRock),
      load(_ground.root, SiteSprites.sceneRoot),
      load(_ground.pipe, SiteSprites.scenePipe),
      load(_workers.digDown, SiteSprites.sceneWorkerDigDown),
      load(_workers.digUp, SiteSprites.sceneWorkerDigUp),
      load(_workers.cheer, SiteSprites.sceneWorkerCheer),
      load(_excavator.body, SiteSprites.excBody),
      load(_excavator.boom, SiteSprites.excBoom),
      load(_excavator.arm, SiteSprites.excArm),
      load(_excavator.bucket, SiteSprites.excBucket),
      load(_queue.truck, SiteSprites.truck),
      for (final t in _trucks) load(t.body, SiteSprites.truck),
      load(_golden.bucket, SiteSprites.goldenBucket),
    ]);
    unawaited(_loadRegion(_snap?.regionId));
  }

  /// Bölge silüeti: işin bölgesi değişince yüklenir; dosya yoksa çizilmez.
  Future<void> _loadRegion(String? regionId) async {
    if (regionId == _skyline.regionId) return;
    _skyline
      ..regionId = regionId
      ..sprite = null;
    if (regionId == null) return;
    final sprite = await tryLoadSprite(
      spriteImages,
      SiteSprites.region(regionId),
    );
    if (_skyline.regionId == regionId) _skyline.sprite = sprite;
  }

  // ── Motor → sahne ────────────────────────────────────────────────

  SiteSceneSnapshot? get snapshot => _snap;
  bool get finished => _snap?.finished ?? false;
  SoilType get soil => _snap?.soil ?? SoilType.clay;
  bool get rocky => soil == SoilType.rock;

  void sync(SiteSceneSnapshot snap) {
    final prev = _snap;
    _snap = snap;
    if (!isLoaded) return;
    if (prev == null || prev.jobId != snap.jobId) {
      _resetFor(snap);
      return;
    }
    if (prev.soil != snap.soil) _applySoil(snap.soil);
    _targetDepthFrac = snap.progress * config.maxPitDepthFraction;
    if (!prev.finished && snap.finished) _celebrate();
    final load = _sceneLoad(snap);
    var fill = (snap.dugM3 - _truckStartDug) / load;
    if (fill >= 1 && !snap.finished) {
      _truckStartDug = snap.dugM3 - (snap.dugM3 - _truckStartDug) % load;
      fill = (snap.dugM3 - _truckStartDug) / load;
      _swapTrucks();
    }
    truckFill = fill.clamp(0, 1);
  }

  void _resetFor(SiteSceneSnapshot snap) {
    _targetDepthFrac = snap.progress * config.maxPitDepthFraction;
    pitDepthFrac = _targetDepthFrac;
    final load = _sceneLoad(snap);
    _truckStartDug = snap.dugM3 - snap.dugM3 % load;
    truckFill = snap.finished
        ? 1
        : ((snap.dugM3 - _truckStartDug) / load).clamp(0, 1);
    _parked = 0;
    _trucks[0].park();
    _trucks[1].hide();
    _excavator.resetCycle();
    _golden.hide();
    finishT = snap.finished ? _T.finishStampSec : -1;
    _applySoil(snap.soil);
    unawaited(_loadRegion(snap.regionId));
  }

  /// Zemine göre toprak tonu (parçacık, kasa yükü, kovadaki yük, çukur tabanı).
  void _applySoil(SoilType soil) {
    final dirt = _C.soilDirt[soil]!;
    _dirt.recolor(dirt);
    _ground.floorColor = _C.soilPitFloor[soil]!;
    _excavator.loadColor = dirt.first;
    for (final t in _trucks) {
      t.loadColor = dirt.first;
    }
  }

  /// Bitiş anı: konfeti, işçiler sevinir, çukurun üstünde onay mührü.
  void _celebrate() {
    finishT = 0;
    _golden.hide();
    final cx = (pitLeftX + pitRightX) / 2;
    for (final x in [cx, size.x * _T.excCenterXFrac]) {
      _confetti.burst(
        x,
        groundY,
        count: _T.confettiPerBurst,
        speedMin: _T.confettiSpeedMin,
        speedMax: _T.confettiSpeedMax,
        life: _T.confettiLifeSec,
      );
    }
  }

  /// Görsel kamyon yükü: hızlı işlerde kamyonlar ekrandan uçmasın diye büyütülür.
  double _sceneLoad(SiteSceneSnapshot s) =>
      math.max(config.truckLoadM3, s.autoDigRate * _T.truckMinCycleSec);

  void _swapTrucks() {
    _trucks[_parked].leave();
    _parked = 1 - _parked;
    _trucks[_parked].enter();
    _queue.nudge();
  }

  /// Ekskavatör döngü süresi (sn): kamyon döngüsünden türer. null = beklemede.
  double? get excavatorCycleSec {
    final s = _snap;
    if (s == null || s.finished || s.autoDigRate <= 0) return null;
    final truckCycle = _sceneLoad(s) / s.autoDigRate;
    return (truckCycle / _T.bucketsPerTruck).clamp(
      _T.excCycleMinSec,
      _T.excCycleMaxSec,
    );
  }

  bool _isParkedTruck(_Truck t) => identical(t, _trucks[_parked]);

  // ── Dokunuş geri bildirimi ───────────────────────────────────────

  /// Dokun-kaz sonrası: kova sarsıntısı + dokunulan yerde toprak fışkırması ve toz.
  void onTapDig(Vector2 at) {
    if (!isLoaded) return;
    _excavator.kick();
    final left = pitLeftX + unit * _T.frontPileW * 2;
    final right = math.max(left, pitFloorRightX);
    final x = at.x.clamp(left, right);
    _dirt.burst(x, pitFloorY);
    if (rocky) {
      _sparks.burst(
        x,
        pitFloorY,
        count: _T.sparksPerTapRock,
        speedMin: _T.breakerSparkSpeedMin,
        speedMax: _T.breakerSparkSpeedMax * 2,
        life: _T.breakerSparkLifeSec,
      );
    }
    for (var i = 0; i < _T.dustPerTap; i++) {
      _dust.puff(x, pitFloorY);
    }
  }

  // ── Altın kova ─────────────────────────────────────────────────

  void _bucketCompleted() {
    final s = _snap;
    if (s == null || s.finished) return;
    onBucket?.call();
  }

  bool get goldenVisible => isLoaded && _golden.visible;

  /// Altın kovayı [visibleSec] boyunca kazı alanının üstünde gösterir.
  void showGolden(double visibleSec) {
    if (!isLoaded || _golden.visible || (_snap?.finished ?? true)) return;
    final x =
        size.x * _lerp(_T.goldenXMinFrac, _T.goldenXMaxFrac, _rng.nextDouble());
    final y =
        size.y * _lerp(_T.goldenYMinFrac, _T.goldenYMaxFrac, _rng.nextDouble());
    _golden.show(Vector2(x, y), visibleSec);
  }

  /// [at] altın kovaya isabet ettiyse toplar (kıvılcım) ve true döner.
  bool tryCollectGolden(Vector2 at) {
    if (!isLoaded || !_golden.hits(at, unit)) return false;
    final c = _golden.center;
    _golden.hide();
    _sparks.burst(c.x, c.y);
    return true;
  }

  // ── Ortak ölçüler ───────────────────────────────────────────────

  /// Ölçü birimi: araç ve zemin boyları bunun oranıdır. Yalnızca yüksekliğe bağlı
  /// olsaydı dar (tablet, ~1:1) sahnede ekskavatör ile kamyon üst üste binerdi;
  /// genişlik sınırı yerleşimi en dar halde [SiteSceneTokens.sceneRefAspect] oranındaki
  /// gibi tutar (yatay konumlar w oranı olduğu için oran korunur).
  double get unit => math.min(size.y, size.x / _T.sceneRefAspect);

  /// Kazılabilir toprak derinliği (çukurun en derin hali bunun oranı).
  double get soilDepthPx => unit * (1 - _T.groundYFrac);

  /// Zemin çizgisi. Uzun (tablet) sahnede artan yükseklik gökyüzü ile toprak
  /// arasında paylaşılır.
  double get groundY =>
      size.y - soilDepthPx - (size.y - unit) * _T.tallExtraSoilShare;
  double get groundTopPx => unit * _T.groundTopThickFrac;
  double get pitDepthPx =>
      math.max(unit * _T.pitMinVisibleDepthFrac, pitDepthFrac * soilDepthPx);

  /// Kazının ilerleyişi (0..1), çukurun açılması bundan türer.
  double get digRatio => config.maxPitDepthFraction <= 0
      ? 0.0
      : (pitDepthFrac / config.maxPitDepthFraction).clamp(0.0, 1.0);

  double get pitLeftX =>
      size.x * _lerp(_T.pitLeftStartFrac, _T.pitLeftFrac, digRatio);
  double get pitRightX =>
      size.x * _lerp(_T.pitRightStartFrac, _T.pitRightFrac, digRatio);
  double get pitFloorY => groundY + pitDepthPx;
  double get pitFloorRightX => math.max(
    pitLeftX + size.x * _T.pitMinFloorFrac,
    pitRightX - pitDepthPx * _T.pitRampRunPerDepth,
  );

  double get truckParkX => size.x * _T.truckParkXFrac;

  /// Yüklenen kamyonun kasasındaki yığının üstü (toprak akışı burada durur).
  double get truckBedTopY =>
      groundY -
      unit * (_T.truckWheelR + _T.truckH + _T.truckBedHeapMax * truckFill);

  // Arka plan yerleşimi (çizim ve işçi konumu paylaşır).
  double get backdropBase => groundY - groundTopPx * _T.backdropSink;
  Rect get buildingARect {
    final h = unit * _T.buildingAH;
    final x = size.x * _T.buildingAX;
    return Rect.fromLTWH(x, backdropBase - h, h * _T.buildingAAspect, h);
  }

  Rect get scaffoldRect {
    final h = unit * _T.scaffoldH;
    final x = buildingARect.right - unit * _T.scaffoldOverlap;
    return Rect.fromLTWH(x, backdropBase - h, h * _T.scaffoldAspect, h);
  }

  @override
  void update(double dt) {
    clock += dt;
    if (finishT >= 0) finishT += dt;
    pitDepthFrac +=
        (_targetDepthFrac - pitDepthFrac) *
        math.min(1, dt * _T.pitDepthLerpPerSec);
    super.update(dt);
  }
}

/// [sprite]ı en/boy oranını koruyarak alt-sol köşesi ([left], [bottom]) olacak şekilde
/// çizer; dosya yoksa yer tutucu dikdörtgen.
void _drawFit(
  Canvas canvas,
  PlaceholderSprite part,
  double left,
  double bottom,
  double height,
  double aspect, {
  Paint? paint,
}) {
  final w = height * aspect;
  final s = part.sprite;
  if (s == null) {
    part.render(canvas, Rect.fromLTWH(left, bottom - height, w, height));
    return;
  }
  s.render(
    canvas,
    position: Vector2(left, bottom - height),
    size: Vector2(w, height),
    overridePaint: paint,
  );
}

// ── Arka plan: gökyüzü, silüet, vinç, binalar, iskele, çit, levha ─────

class _Backdrop extends Component with HasGameReference<SiteGame> {
  final sky = PlaceholderSprite(_C.sky);
  final crane = PlaceholderSprite(_C.craneTint);
  final buildingA = PlaceholderSprite(_C.concrete);
  final buildingB = PlaceholderSprite(_C.concrete);
  final scaffold = PlaceholderSprite(_C.pile);
  final fence = PlaceholderSprite(_C.road);
  final sign = PlaceholderSprite(_C.signFallback);
  final skyline = _RegionSkyline();
  final _skyLow = Paint()..color = _C.skyLow;
  final _farRim = Paint()..color = _C.farRim;
  final _cranePaint = Paint()..color = _C.craneTint;
  final _bPaint = Paint()..color = _C.buildingBTint;

  final _title = TextPainter(
    maxLines: 1,
    ellipsis: '…',
    textDirection: TextDirection.ltr,
  );
  final _sub = TextPainter(
    maxLines: 1,
    ellipsis: '…',
    textDirection: TextDirection.ltr,
  );
  String? _laidTitle, _laidSub;
  double _laidW = 0;

  @override
  void render(Canvas canvas) {
    final w = game.size.x;
    final g = game.groundY;
    final u = game.unit;
    final top = game.groundTopPx;
    final base = game.backdropBase;

    sky.render(canvas, Rect.fromLTWH(0, 0, w, g));
    if (sky.sprite == null) {
      canvas.drawRect(Rect.fromLTWH(0, g * 0.5, w, g * 0.5), _skyLow);
    }
    skyline.render(canvas, game);

    // Uzak vinç (kule ekseni sabit oranda) ve yandaki yüksek blok.
    final ch = u * _T.craneH;
    final cw = ch * _T.craneAspect;
    _drawFit(
      canvas,
      crane,
      w * _T.craneTowerXFrac - cw * _T.craneTowerInImage,
      base,
      ch,
      _T.craneAspect,
      paint: _cranePaint,
    );
    _drawFit(
      canvas,
      buildingB,
      w * _T.buildingBX,
      base,
      u * _T.buildingBH,
      _T.buildingBAspect,
      paint: _bPaint,
    );

    // Çukurun karşı kenarı: çukur açıkken görünen uzak zemin şeridi.
    canvas.drawRect(Rect.fromLTWH(0, g - top, w, top), _farRim);

    final a = game.buildingARect;
    _drawFit(canvas, buildingA, a.left, a.bottom, a.height, _T.buildingAAspect);
    final sc = game.scaffoldRect;
    _drawFit(
      canvas,
      scaffold,
      sc.left,
      sc.bottom,
      sc.height,
      _T.scaffoldAspect,
    );

    // Çit: iskeleden yola kadar döşenir.
    final fh = u * _T.fenceH;
    final fw = fh * _T.fenceAspect;
    final roadX = w * _T.roadLeftFrac;
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(sc.right, 0, roadX, g));
    for (var x = sc.right; x < roadX; x += fw) {
      _drawFit(canvas, fence, x, base, fh, _T.fenceAspect);
    }
    canvas.restore();

    _renderSign(canvas, w * _T.signX, base, u * _T.signH);
  }

  void _renderSign(Canvas canvas, double left, double bottom, double h) {
    final w = h * _T.signAspect;
    _drawFit(canvas, sign, left, bottom, h, _T.signAspect);
    final snap = game.snapshot;
    if (snap == null) return;
    final face = Rect.fromLTRB(
      left + w * _T.signFaceL,
      bottom - h + h * _T.signFaceT,
      left + w * _T.signFaceR,
      bottom - h + h * _T.signFaceB,
    );
    final maxW = face.width * (1 - 2 * _T.signPad);
    if (_laidTitle != snap.signTitle ||
        _laidSub != snap.signSubtitle ||
        _laidW != maxW) {
      _laidTitle = snap.signTitle;
      _laidSub = snap.signSubtitle;
      _laidW = maxW;
      _title
        ..text = TextSpan(
          text: snap.signTitle,
          style: displayStyle(
            face.height * _T.signTitleShare,
            color: _C.signTitle,
          ),
        )
        ..layout(maxWidth: maxW);
      // Alt satır (adres) sığmazsa yazı küçülür (en az signSubMinScale), sonra kırpılır.
      final subSize = face.height * _T.signSubShare;
      _sub
        ..text = TextSpan(
          text: snap.signSubtitle,
          style: displayStyle(subSize, color: _C.signSub),
        )
        ..layout();
      final scale = (maxW / math.max(1.0, _sub.width)).clamp(
        _T.signSubMinScale,
        1.0,
      );
      if (scale < 1) {
        _sub.text = TextSpan(
          text: snap.signSubtitle,
          style: displayStyle(subSize * scale, color: _C.signSub),
        );
      }
      _sub.layout(maxWidth: maxW);
    }
    final total = _title.height + _sub.height;
    var y = face.center.dy - total / 2;
    _title.paint(canvas, Offset(face.center.dx - _title.width / 2, y));
    y += _title.height;
    _sub.paint(canvas, Offset(face.center.dx - _sub.width / 2, y));
  }
}

// ── Bölge silüeti: gökyüzü ile zemin arasında, yatay döşenir ─────────

class _RegionSkyline {
  String? regionId;
  Sprite? sprite;
  final _paint = Paint()..color = _C.regionTint;
  final Vector2 _pos = Vector2.zero();
  final Vector2 _size = Vector2.zero();

  void render(Canvas canvas, SiteGame game) {
    final s = sprite;
    if (s == null || s.srcSize.y <= 0) return;
    final th = game.unit * _T.regionHeight;
    final tw = th * s.srcSize.x / s.srcSize.y;
    if (tw <= 0) return;
    // Alt kenar zemin üst şeridinin arkasında kalır (şerit sonra çizilir).
    final top = game.groundY - th;
    _size.setValues(tw, th);
    for (var x = 0.0; x < game.size.x; x += tw) {
      _pos.setValues(x, top);
      s.render(canvas, position: _pos, size: _size, overridePaint: _paint);
    }
  }
}

// ── Zemin: toprak kesiti, ayrıntılar, çukur + iksa, zemin şeridi, yol ──

class _Ground extends Component with HasGameReference<SiteGame> {
  final groundTop = PlaceholderSprite(_C.groundTop);
  final strata = PlaceholderSprite(_C.soilLight);

  /// Zemine göre kesit; dosya yoksa [strata].
  final strataBySoil = {
    for (final s in SoilType.values) s: PlaceholderSprite(_C.soilLight),
  };
  final rock = PlaceholderSprite(_C.pile);
  final root = PlaceholderSprite(_C.soilDark);
  final pipe = PlaceholderSprite(_C.pileBack);

  final _bands = [
    for (final c in [
      _C.strataTop,
      _C.strataClay,
      _C.strataGravel,
      _C.strataRock,
    ])
      Paint()..color = c,
  ];
  final _shade = Paint()..color = _C.pitShade;
  final _floor = Paint()..color = _C.pitFloor;
  set floorColor(Color c) => _floor.color = c;

  // Kayalık çukur duvarı: katman dolguları, kontur, ışık; kırık kenar sabit dizi.
  final _rockBands = [for (final c in _C.rockWall) Paint()..color = c];
  final _rockInk = Paint()
    ..color = _C.ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = _T.rockWallStroke;
  final _rockLight = Paint()
    ..color = _C.rockWallLight
    ..style = PaintingStyle.stroke
    ..strokeWidth = _T.rockWallHighlight;
  final _rockPath = Path();
  final _rockEdge = Path();
  final List<double> _jag = () {
    final r = math.Random(_T.rockWallJagSeed);
    return [
      for (var i = 0; i < _T.rockWallJagCount; i++) r.nextDouble() * 2 - 1,
    ];
  }();
  final _pileBack = Paint()..color = _C.pileBack;
  final _pile = Paint()..color = _C.pile;
  final _waler = Paint()..color = _C.waler;
  final _ink = Paint()
    ..color = _C.ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = _T.pileStroke;
  final _raker = Paint()
    ..color = _C.waler
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final _rakerInk = Paint()
    ..color = _C.ink
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final _ramp = Paint()
    ..color = _C.groundTop
    ..style = PaintingStyle.stroke;
  final _road = Paint()..color = _C.road;
  final _dash = Paint()..color = _C.roadDash;
  final _guardPost = Paint()..color = _C.guardPost;
  final _guardRail = Paint()
    ..color = _C.guardRail
    ..style = PaintingStyle.stroke;
  final _concrete = Paint()..color = _C.concrete;
  final _stamp = Paint()..color = _C.stamp;
  final _check = Paint()
    ..color = _C.stampCheck
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final _rim = Paint()
    ..color = _C.pitRim
    ..style = PaintingStyle.stroke
    ..strokeWidth = _T.pitRimStroke;
  final _path = Path();
  final _checkPath = Path();

  @override
  void render(Canvas canvas) {
    final w = game.size.x, h = game.size.y;
    final u = game.unit;
    final g = game.groundY;
    final top = game.groundTopPx;
    // Kesit bantları kazılabilir derinliğe göre (tablette alttaki fazlalık kayadır).
    final soilH = game.soilDepthPx;

    _renderStrata(canvas, w, g, h, soilH);
    _detail(
      canvas,
      root,
      w * _T.rootX,
      g + soilH * _T.rootY,
      u * _T.rootH,
      _T.rootAspect,
    );
    _detail(
      canvas,
      root,
      w * _T.root2X,
      g + soilH * _T.root2Y,
      u * _T.root2H,
      _T.rootAspect,
    );
    _detail(
      canvas,
      rock,
      w * _T.rockX,
      g + soilH * _T.rockY,
      u * _T.rockH,
      _T.rockAspect,
    );
    _detail(
      canvas,
      rock,
      w * _T.rock2X,
      g + soilH * _T.rock2Y,
      u * _T.rock2H,
      _T.rockAspect,
    );

    // Çukur: sol duvar dik, sağda rampa.
    final pl = game.pitLeftX, pr = game.pitRightX;
    final floor = game.pitFloorY;
    final fr = game.pitFloorRightX;
    final depth = floor - g;
    _path
      ..reset()
      ..moveTo(pl, g)
      ..lineTo(pl, floor)
      ..lineTo(fr, floor)
      ..lineTo(pr, g)
      ..close();
    canvas
      ..save()
      ..clipPath(_path)
      ..drawRect(Rect.fromLTRB(pl, g, pr, floor), _shade);
    // Arka duvarın iksası: dikey kazıklar + yatay kuşaklar (derinleştikçe çoğalır).
    final ps = u * _T.pileSpacing, pw = u * _T.pileW;
    if (game.rocky) _renderRockWall(canvas, pl, pr, g, floor, soilH, u);
    for (var x = pl + ps / 2; x < pr; x += ps) {
      canvas.drawRect(Rect.fromLTWH(x - pw / 2, g, pw, depth), _pileBack);
    }
    final wh = u * _T.walerH;
    for (
      var d = u * _T.walerEvery;
      d < depth - wh * 2;
      d += u * _T.walerEvery
    ) {
      final r = Rect.fromLTRB(pl, g + d, pr, g + d + wh);
      canvas
        ..drawRect(r, _waler)
        ..drawRect(r, _ink);
    }
    // Taban: gevşek toprak; bitince grobeton.
    final ft = u * _T.pitFloorThick;
    canvas.drawRect(Rect.fromLTRB(pl, floor - ft, pr, floor), _floor);
    if (game.finishT >= 0) {
      final t = _smooth(game.finishT / _T.finishStampSec);
      final ch = u * _T.finishConcreteH * t;
      canvas.drawRect(Rect.fromLTRB(pl, floor - ch, pr, floor), _concrete);
    }
    canvas.restore();

    // Rampa yüzeyi (sıkıştırılmış yol) ve çukur konturu.
    _ramp.strokeWidth = top;
    canvas
      ..drawLine(Offset(fr, floor), Offset(pr, g), _ramp)
      ..drawPath(_path, _rim);

    // Sol duvarın kazığı (kesitte) ve eğik destek.
    final fpw = u * _T.frontPileW;
    final pile = Rect.fromLTRB(pl - fpw, g - u * _T.pileCapH, pl, floor + ft);
    canvas
      ..drawRect(pile, _pile)
      ..drawRect(pile, _ink);
    if (depth > u * _T.rakerMinDepth) {
      final a = Offset(pl, g + u * _T.walerEvery);
      final b = Offset(pl + u * _T.rakerRun, floor - ft);
      _rakerInk.strokeWidth = wh + _T.pileStroke * 2;
      _raker.strokeWidth = wh;
      canvas
        ..drawLine(a, b, _rakerInk)
        ..drawLine(a, b, _raker);
    }

    // Eski boru: sol duvarın içinden geçer; çukur ona inince duvardan taşar.
    final py = g + soilH * _T.pipeY;
    final ph = u * _T.pipeH;
    final exposed = floor > py + ph / 2;
    if (pipe.sprite != null) {
      final right = pl + (exposed ? u * _T.pipeStick : -fpw);
      pipe.render(
        canvas,
        Rect.fromLTRB(right - u * _T.pipeLen, py - ph / 2, right, py + ph / 2),
      );
    }

    // Zemin üst şeridi (çukurun iki yanında), korkuluk ve yol.
    final roadX = w * _T.roadLeftFrac;
    groundTop.render(canvas, Rect.fromLTWH(0, g - top, pl - fpw, top));
    groundTop.render(canvas, Rect.fromLTWH(pr, g - top, roadX - pr, top));
    final gh = u * _T.guardH;
    _guardRail.strokeWidth = _T.pitRimStroke;
    final gl = math.max(0.0, pl - fpw - u * _T.guardLen);
    for (var x = pl - fpw; x >= gl; x -= u * _T.guardPostEvery) {
      canvas.drawRect(
        Rect.fromLTWH(
          x - _T.pitRimStroke,
          g - top - gh,
          _T.pitRimStroke * 2,
          gh,
        ),
        _guardPost,
      );
    }
    canvas.drawLine(
      Offset(gl, g - top - gh),
      Offset(pl - fpw, g - top - gh),
      _guardRail,
    );
    canvas.drawRect(
      Rect.fromLTWH(roadX, g - top, w - roadX, top + u * _T.roadDepth),
      _road,
    );
    final dy = g - top / 2 - u * _T.roadDashH / 2;
    for (
      var x = roadX + u * _T.roadDashGap;
      x < w;
      x += u * (_T.roadDashW + _T.roadDashGap)
    ) {
      canvas.drawRect(
        Rect.fromLTWH(x, dy, u * _T.roadDashW, u * _T.roadDashH),
        _dash,
      );
    }

    if (game.finishT >= 0) {
      _renderStamp(canvas, (pl + pr) / 2, g + depth * _T.finishStampYFrac);
    }
  }

  void _renderStrata(
    Canvas canvas,
    double w,
    double g,
    double h,
    double soilH,
  ) {
    canvas.drawRect(Rect.fromLTRB(0, g + soilH - 1, w, h), _bands.last);
    final s = strataBySoil[game.soil]?.sprite ?? strata.sprite;
    if (s != null) {
      // Tam piksel genişlik + 1 px bindirme: döşeme dikişi görünmesin.
      final tw = (soilH * _T.strataAspect).roundToDouble();
      for (var x = 0.0; x < w; x += tw) {
        s.render(canvas, position: Vector2(x, g), size: Vector2(tw + 1, soilH));
      }
      return;
    }
    final edges = [
      0.0,
      _T.strataClayAt,
      _T.strataGravelAt,
      _T.strataRockAt,
      1.0,
    ];
    for (var i = 0; i < _bands.length; i++) {
      canvas.drawRect(
        Rect.fromLTRB(0, g + soilH * edges[i], w, g + soilH * edges[i + 1]),
        _bands[i],
      );
    }
  }

  /// Kayalık: çukurun arka duvarında kırık kenarlı kaya katmanları ve düşey derzler.
  /// Katmanlar zemine sabittir (çukur derinleştikçe alttakiler açığa çıkar).
  void _renderRockWall(
    Canvas canvas,
    double pl,
    double pr,
    double g,
    double floor,
    double soilH,
    double u,
  ) {
    final band = soilH * _T.rockWallBand;
    final step = u * _T.rockWallStep;
    final jag = u * _T.rockWallJag;
    final n = _jag.length;
    // Kırık kenar x'e (zemine) bağlı: çukur genişleyince kenar kaymaz.
    double edgeY(double top, double x, int layer) =>
        top +
        _jag[((x / step).floor() + layer * _T.rockWallLayerShift) % n] * jag;
    var layer = 0;
    for (
      var top = g + soilH * _T.rockWallStart;
      top < floor;
      top += band, layer++
    ) {
      final x0 = (pl / step).floor() * step;
      _rockEdge.reset();
      _rockPath
        ..reset()
        ..moveTo(x0, edgeY(top, x0, layer));
      _rockEdge.moveTo(x0, edgeY(top, x0, layer));
      for (var x = x0 + step; x <= pr + step; x += step) {
        final y = edgeY(top, x, layer);
        _rockPath.lineTo(x, y);
        _rockEdge.lineTo(x, y);
      }
      _rockPath
        ..lineTo(pr + step, top + band + jag)
        ..lineTo(x0, top + band + jag)
        ..close();
      canvas
        ..drawPath(_rockPath, _rockBands[layer % _rockBands.length])
        ..drawPath(_rockEdge, _rockInk);
      canvas
        ..save()
        ..translate(0, _T.rockWallStroke + _T.rockWallHighlight)
        ..drawPath(_rockEdge, _rockLight)
        ..restore();
      // Düşey derzler: her katmanda yarım aralık kaydırılmış (tuğla düzeni).
      final every = u * _T.rockWallJointEvery;
      final shift = layer.isEven ? 0.0 : every / 2;
      for (var x = (pl / every).floor() * every + shift; x < pr; x += every) {
        canvas.drawLine(
          Offset(x, edgeY(top, x, layer)),
          Offset(x + jag, top + band),
          _rockInk,
        );
      }
    }
  }

  /// Ortası (x, y) olan toprak ayrıntısı.
  void _detail(
    Canvas canvas,
    PlaceholderSprite part,
    double cx,
    double cy,
    double h,
    double aspect,
  ) {
    if (part.sprite == null) return; // yer tutucu dikdörtgen çizilmez
    _drawFit(canvas, part, cx - h * aspect / 2, cy + h / 2, h, aspect);
  }

  void _renderStamp(Canvas canvas, double cx, double cy) {
    final t = _smooth(game.finishT / _T.finishStampSec);
    final r = game.unit * _T.finishStampSize / 2 * t;
    if (r <= 0) return;
    canvas.drawCircle(Offset(cx, cy), r, _stamp);
    _check.strokeWidth = game.unit * _T.finishCheckStroke * t;
    _checkPath
      ..reset()
      ..moveTo(cx + r * _T.checkAX, cy + r * _T.checkAY)
      ..lineTo(cx + r * _T.checkBX, cy + r * _T.checkBY)
      ..lineTo(cx + r * _T.checkCX, cy + r * _T.checkCY);
    canvas.drawPath(_checkPath, _check);
  }
}

// ── Bekleyen kamyonlar (arka şerit) ───────────────────────────────────

class _TruckQueue extends Component with HasGameReference<SiteGame> {
  final truck = PlaceholderSprite(_C.truckBody);
  final _paint = Paint()
    ..colorFilter = ColorFilter.mode(_C.queueTint, BlendMode.modulate);
  double _nudge = 0;

  void nudge() => _nudge = 1;

  @override
  void update(double dt) {
    _nudge = math.max(0, _nudge - dt / _T.queueNudgeSec);
  }

  @override
  void render(Canvas canvas) {
    final n = math.min(
      _T.queueMax,
      math.max(0, (game.snapshot?.truckCount ?? 0) - 1),
    );
    if (n == 0) return;
    final u = game.unit;
    final tw = u * _T.truckW * _T.queueScale;
    final th = u * _T.truckH * _T.queueScale;
    final r = u * _T.truckWheelR * _T.queueScale;
    final shift = u * _T.queueNudge * _smooth(_nudge);
    for (var i = 0; i < n; i++) {
      final cx =
          game.truckParkX +
          u * (_T.queueFirstOffset + i * _T.queueSpacing) +
          shift;
      final bob =
          u *
          _T.queueIdleAmp *
          math.sin(game.clock * _T.queueIdleHz * 2 * math.pi + i);
      final bottom = game.groundY - u * _T.queueLaneLift - r + bob;
      final s = truck.sprite;
      if (s == null) {
        truck.render(canvas, Rect.fromLTWH(cx - tw / 2, bottom - th, tw, th));
      } else {
        s.render(
          canvas,
          position: Vector2(cx - tw / 2, bottom - th),
          size: Vector2(tw, th),
          overridePaint: _paint,
        );
      }
    }
  }
}

// ── İşçiler: çukur tabanında kürekçi, yol kenarında işaretçi, iskelede usta ─

class _Workers extends Component with HasGameReference<SiteGame> {
  final digDown = PlaceholderSprite(_C.guardPost);
  final digUp = PlaceholderSprite(_C.guardPost);
  final cheer = PlaceholderSprite(_C.guardPost);

  @override
  void render(Canvas canvas) {
    final snap = game.snapshot;
    if (snap == null) return;
    final n = snap.workerCount.clamp(1, _T.maxWorkers);
    final u = game.unit;
    final h = u * _T.workerH;
    final w = h * _T.workerAspect;
    final done = game.finished;
    final t = game.clock;

    PlaceholderSprite pose(double phase) {
      if (done) return cheer;
      return ((t / _T.workerSwingSec) + phase).floor().isEven ? digDown : digUp;
    }

    double jump(double phase) => done
        ? u *
              _T.workerCheerJump *
              math.sin((t * _T.workerCheerHz + phase) * math.pi).abs()
        : 0.0;

    // 1) Çukur tabanında.
    final fl = game.pitLeftX, fr = game.pitFloorRightX;
    final x1 = fl + (fr - fl) * _T.workerFloorX - w / 2;
    final b1 = game.pitFloorY - u * _T.pitFloorThick / 2 - jump(0);
    _drawFit(canvas, pose(0), x1, b1, h, _T.workerAspect);
    if (n < 2) return;
    // 2) Yol kenarında (kamyonlara yol gösterir; kürek dinlenir).
    final x2 = game.size.x * _T.worker2XFrac - w / 2;
    final b2 = game.groundY - game.groundTopPx / 2 - jump(0.5);
    _drawFit(canvas, done ? cheer : digDown, x2, b2, h, _T.workerAspect);
    if (n < _T.maxWorkers) return;
    // 3) İskelenin tahtasında.
    final sc = game.scaffoldRect;
    final x3 = sc.center.dx - w / 2;
    final b3 = sc.bottom - sc.height * _T.worker3OnScaffold - jump(1);
    _drawFit(canvas, pose(0.5), x3, b3, h, _T.workerAspect);
  }
}

// ── Ekskavatör: gövde + bom + kol + kova ──────────────────────────────

class _Excavator extends Component with HasGameReference<SiteGame> {
  final body = PlaceholderSprite(_C.excBody);
  final boom = PlaceholderSprite(_C.excBoom);
  final arm = PlaceholderSprite(_C.excArm);
  final bucket = PlaceholderSprite(_C.excBucket);

  /// Kayalıkta kovanın yerine (kol ekseninde) çizilir.
  final breaker = PlaceholderSprite(_C.breakerFallback);
  final _track = Paint()..color = _C.excTrack;
  final _load = Paint()..color = _C.dirt;
  set loadColor(Color c) => _load.color = c;
  double _sparkAcc = 0;

  double _phase = 0;
  double _kick = 0;
  double _boomA = _T.boomRest, _armA = _T.armRest, _bucketA = _T.bucketRest;
  double _dustAcc = 0, _streamAcc = 0;

  // Son hesaplanan eklem konumları (update'te; render ve parçacıklar okur).
  double _px = 0, _py = 0, _bx = 0, _by = 0, _ax = 0, _ay = 0;
  double _boomLen = 0, _armDrawA = 0, _bucketDrawA = 0;

  void resetCycle() {
    _phase = 0;
    _kick = 0;
  }

  void kick() {
    _kick = 1;
    if (game.excavatorCycleSec != null) _advance(_T.tapPhaseBoost);
  }

  /// Döngüyü ilerletir; 1'i geçince bir kova tamamlanmış olur.
  void _advance(double by) {
    final next = _phase + by;
    _phase = next % 1;
    if (next >= 1) game._bucketCompleted();
  }

  @override
  void update(double dt) {
    _kick = math.max(0, _kick - dt * _T.tapKickDecayPerSec);
    final cycle = game.excavatorCycleSec;
    if (cycle == null) {
      _boomA = _T.boomRest;
      _armA = _T.armRest;
      _bucketA = _T.bucketRest;
    } else {
      _advance(dt / cycle);
      _pose(_phase);
    }
    _solve();
    if (cycle != null) _emit(dt);
  }

  void _pose(double p) {
    final d = game.digRatio;
    final reachBoom = _lerp(_T.boomReachShallow, _T.boomReachDeep, d);
    final reachArm = _lerp(_T.armReachShallow, _T.armReachDeep, d);
    final keys = [
      (0.0, reachBoom, reachArm, _T.bucketReach),
      (_T.phaseLiftAt, _T.boomLift, _T.armLift, _T.bucketLift),
      (_T.phaseSwingAt, _T.boomSwing, _T.armSwing, _T.bucketSwing),
      (_T.phaseDumpAt, _T.boomDump, _T.armDump, _T.bucketDump),
      (_T.phaseReturnAt, _T.boomDump, _T.armDump, _T.bucketDump),
      (1.0, reachBoom, reachArm, _T.bucketReach),
    ];
    for (var i = 0; i < keys.length - 1; i++) {
      final a = keys[i], b = keys[i + 1];
      if (p <= b.$1) {
        final t = _smooth((p - a.$1) / (b.$1 - a.$1));
        _boomA = _lerp(a.$2, b.$2, t);
        _armA = _lerp(a.$3, b.$3, t);
        _bucketA = _lerp(a.$4, b.$4, t);
        return;
      }
    }
  }

  /// Eklem konumları (ileri kinematik).
  void _solve() {
    final h = game.unit;
    final bw = h * _T.excBodyW, bh = h * _T.excBodyH;
    final left = game.size.x * _T.excCenterXFrac - bw / 2;
    final top = game.groundY - bh;
    _px = left + bw * _T.excBoomPivotX;
    _py = top + bh * _T.excBoomPivotY;
    final shorten =
        _T.boomForeshortenMin +
        (1 - _T.boomForeshortenMin) * math.cos(_boomA).abs();
    _boomLen = h * _T.excBoomLen * shorten;
    final kick = _kick * _T.tapKickAngle;
    _armDrawA = _armA + kick * 0.5;
    _bucketDrawA = _bucketA - kick;
    _bx = _px + _boomLen * math.cos(_boomA);
    _by = _py + _boomLen * math.sin(_boomA);
    final armLen = h * _T.excArmLen;
    _ax = _bx + armLen * math.cos(_armDrawA);
    _ay = _by + armLen * math.sin(_armDrawA);
  }

  /// Kırıcının vuruş titreşimi (kol ekseninde ileri-geri), yalnızca kazı evresinde.
  double get _hammer =>
      _phase < _T.dustUntilPhase && game.excavatorCycleSec != null
      ? game.unit *
            _T.breakerAmp *
            math.sin(game.clock * _T.breakerHz * 2 * math.pi)
      : 0.0;

  /// Kırıcı keski ucu.
  Offset get _breakerTip {
    final len =
        game.unit * _T.excBucketSize * _T.breakerLen * _T.breakerTipAt +
        _hammer;
    return Offset(
      _ax + len * math.cos(_armDrawA),
      _ay + len * math.sin(_armDrawA),
    );
  }

  /// Kazarken kovanın ucunda toz (kayalıkta kırıcı ucunda kıvılcım ve taş kırığı);
  /// boşaltırken kovadan kasaya toprak akışı.
  void _emit(double dt) {
    final s = game.unit * _T.excBucketSize;
    var mx = _ax + s * 0.5 * math.cos(_bucketDrawA);
    var my = _ay + s * 0.5 * math.sin(_bucketDrawA);
    if (game.rocky && _phase < _T.dustUntilPhase) {
      final tip = _breakerTip;
      mx = tip.dx;
      my = tip.dy;
      if (my > game.groundY) {
        _sparkAcc += dt * _T.breakerSparksPerSec;
        while (_sparkAcc >= 1) {
          _sparkAcc -= 1;
          final y = math.min(my, game.pitFloorY);
          game._sparks.burst(
            mx,
            y,
            count: _T.breakerSparkCount,
            speedMin: _T.breakerSparkSpeedMin,
            speedMax: _T.breakerSparkSpeedMax,
            life: _T.breakerSparkLifeSec,
          );
          game._dirt.burst(
            mx,
            y,
            count: _T.breakerChipCount,
            speedMin: _T.breakerSparkSpeedMin,
            speedMax: _T.breakerSparkSpeedMax,
            life: _T.breakerSparkLifeSec,
          );
        }
      }
    }
    if (_phase < _T.dustUntilPhase && my > game.groundY) {
      _dustAcc += dt * _T.dustPerSec;
      while (_dustAcc >= 1) {
        _dustAcc -= 1;
        game._dust.puff(mx, math.min(my, game.pitFloorY));
      }
    }
    if (_phase > _T.streamFromPhase && _phase < _T.phaseReturnAt) {
      _streamAcc += dt * _T.streamPerSec;
      while (_streamAcc >= 1) {
        _streamAcc -= 1;
        game._dirt.stream(mx, my, game.truckBedTopY);
      }
    }
  }

  bool get _carrying =>
      game.excavatorCycleSec != null &&
      _phase > _T.phaseLiftAt &&
      _phase < _T.phaseDumpAt;

  @override
  void render(Canvas canvas) {
    final h = game.unit;
    final g = game.groundY;
    final bw = h * _T.excBodyW, bh = h * _T.excBodyH;
    final left = game.size.x * _T.excCenterXFrac - bw / 2;
    final top = g - bh;
    final trackH = h * _T.excTrackH;

    canvas.drawRect(Rect.fromLTWH(left, g - trackH, bw, trackH), _track);
    body.render(canvas, Rect.fromLTWH(left, top, bw, bh - trackH));

    _bar(canvas, boom, _px, _py, _boomA, _boomLen, h * _T.excBoomThick);
    _bar(
      canvas,
      arm,
      _bx,
      _by,
      _armDrawA,
      h * _T.excArmLen,
      h * _T.excArmThick,
    );
    final s = h * _T.excBucketSize;
    if (game.rocky) {
      final len = s * _T.breakerLen;
      final th = s * _T.breakerThick;
      final hm = _hammer;
      // Keski çukur tabanına gömülür: tabanın altı kırpılır.
      canvas
        ..save()
        ..clipRect(
          Rect.fromLTRB(
            0,
            0,
            game.size.x,
            game.pitFloorY - h * _T.pitFloorThick * _T.breakerEmbed,
          ),
        );
      _bar(
        canvas,
        breaker,
        _ax + hm * math.cos(_armDrawA),
        _ay + hm * math.sin(_armDrawA),
        _armDrawA,
        len,
        th,
      );
      canvas.restore();
      return;
    }
    if (_carrying) {
      // Kovanın ağzından taşan toprak (kovanın arkasında).
      final mx = _ax + s * _T.excBucketLoadAt * math.cos(_bucketDrawA);
      final my = _ay + s * _T.excBucketLoadAt * math.sin(_bucketDrawA);
      canvas.drawCircle(Offset(mx, my), s * _T.excBucketLoadRadius, _load);
    }
    _bar(canvas, bucket, _ax, _ay, _bucketDrawA, s, s);
  }

  void _bar(
    Canvas canvas,
    PlaceholderSprite part,
    double x,
    double y,
    double angle,
    double len,
    double thick,
  ) {
    canvas
      ..save()
      ..translate(x, y)
      ..rotate(angle);
    part.render(canvas, Rect.fromLTWH(0, -thick / 2, len, thick));
    canvas.restore();
  }
}

// ── Kamyon: girer, dolar, çıkar ──────────────────────────────────────

enum _TruckState { hidden, entering, parked, leaving }

class _Truck extends Component with HasGameReference<SiteGame> {
  final body = PlaceholderSprite(_C.truckBody);
  final _cab = Paint()..color = _C.truckCab;
  final _wheel = Paint()..color = _C.truckWheel;
  final _load = Paint()..color = _C.truckLoad;
  set loadColor(Color c) => _load.color = c;
  final _heapInk = Paint()
    ..color = _C.ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = _T.pileStroke;
  final _heap = Path();

  _TruckState _state = _TruckState.hidden;
  double _t = 0;

  void park() {
    _state = _TruckState.parked;
    _t = 0;
  }

  void hide() => _state = _TruckState.hidden;

  void enter() {
    _state = _TruckState.entering;
    _t = 0;
  }

  void leave() {
    _state = _TruckState.leaving;
    _t = 0;
  }

  @override
  void update(double dt) {
    if (_state == _TruckState.entering || _state == _TruckState.leaving) {
      _t += dt / _T.truckDriveSec;
      if (_t >= 1) {
        _state = _state == _TruckState.entering
            ? _TruckState.parked
            : _TruckState.hidden;
        _t = 0;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (_state == _TruckState.hidden) return;
    final w = game.size.x, h = game.unit;
    final tw = h * _T.truckW, th = h * _T.truckH;
    final park = game.truckParkX;
    final off = w + tw / 2;
    final cx = switch (_state) {
      _TruckState.entering => _lerp(off, park, _smooth(_t)),
      _TruckState.leaving => _lerp(park, off, _smooth(_t)),
      _ => park,
    };
    final fill = _state == _TruckState.leaving
        ? 1.0
        : (game._isParkedTruck(this) ? game.truckFill : 0.0);

    final r = h * _T.truckWheelR;
    final left = cx - tw / 2;
    final top = game.groundY - r - th;
    final cabW = tw * _T.truckCabFrac;
    final heap = h * _T.truckBedHeapMax * fill;
    if (heap > 0) {
      // Kasadaki yığın: kenarlardan ortaya kabaran tümsek.
      final x0 = left + cabW + tw * _T.truckHeapInset;
      final x1 = left + tw - tw * _T.truckHeapInset;
      final base = top + th * _T.truckHeapSink;
      _heap
        ..reset()
        ..moveTo(x0, base)
        ..cubicTo(x0, top - heap, x1, top - heap, x1, base)
        ..close();
      canvas
        ..drawPath(_heap, _load)
        ..drawPath(_heap, _heapInk);
    }
    body.render(canvas, Rect.fromLTWH(left, top, tw, th));
    if (body.sprite == null) {
      canvas.drawRect(Rect.fromLTWH(left, top, cabW, th), _cab);
      final wy = game.groundY - r;
      canvas
        ..drawCircle(Offset(left + cabW / 2, wy), r, _wheel)
        ..drawCircle(Offset(left + tw - cabW / 2, wy), r, _wheel);
    }
  }
}

// ── Toprak parçacıkları: sabit havuz, dokunuşta component üretilmez ──

class _DirtParticles extends Component with HasGameReference<SiteGame> {
  _DirtParticles(this._rng, List<Color> colors, this._n, this._gravity)
    : _paints = [for (final c in colors) Paint()..color = c],
      _x = List<double>.filled(_n, 0),
      _y = List<double>.filled(_n, 0),
      _vx = List<double>.filled(_n, 0),
      _vy = List<double>.filled(_n, 0),
      _size = List<double>.filled(_n, 0),
      _life = List<double>.filled(_n, 0),
      _floor = List<double>.filled(_n, double.infinity),
      _color = List<int>.filled(_n, 0);

  final math.Random _rng;
  final List<Paint> _paints;

  /// Renkleri yerinde değiştirir (zemin değişince); renk sayısı korunur.
  void recolor(List<Color> colors) {
    for (var i = 0; i < _paints.length; i++) {
      _paints[i].color = colors[i % colors.length];
    }
  }

  final int _n;
  final double _gravity; // u/sn²
  final List<double> _x, _y, _vx, _vy, _size, _life, _floor;
  final List<int> _color;
  int _next = 0;

  void _spawn(
    double x,
    double y,
    double vx,
    double vy,
    double size,
    double life,
    double floor,
  ) {
    final i = _next;
    _next = (_next + 1) % _n;
    _x[i] = x;
    _y[i] = y;
    _vx[i] = vx;
    _vy[i] = vy;
    _size[i] = size;
    _life[i] = life;
    _floor[i] = floor;
    _color[i] = _rng.nextInt(_paints.length);
  }

  /// Yukarı doğru yelpaze fışkırma.
  void burst(
    double x,
    double y, {
    int count = _T.dirtPerTap,
    double speedMin = _T.dirtSpeedMin,
    double speedMax = _T.dirtSpeedMax,
    double life = _T.dirtLifeSec,
  }) {
    final h = game.unit;
    for (var k = 0; k < count; k++) {
      final angle =
          -math.pi / 2 + (_rng.nextDouble() - 0.5) * 2 * _T.dirtSpreadRad;
      final speed = h * _lerp(speedMin, speedMax, _rng.nextDouble());
      _spawn(
        x,
        y,
        speed * math.cos(angle),
        speed * math.sin(angle),
        h * _lerp(_T.dirtSizeMin, _T.dirtSizeMax, _rng.nextDouble()),
        life,
        double.infinity,
      );
    }
  }

  /// Kovadan dökülen tek tane: aşağı düşer, [floor] çizgisinde (kasa) söner.
  void stream(double x, double y, double floor) {
    final h = game.unit;
    _spawn(
      x + (_rng.nextDouble() - 0.5) * h * _T.excBucketSize * 0.5,
      y,
      (_rng.nextDouble() - 0.5) * 2 * h * _T.streamSpread,
      0,
      h * _lerp(_T.streamSizeMin, _T.streamSizeMax, _rng.nextDouble()),
      _T.streamLifeSec,
      floor,
    );
  }

  @override
  void update(double dt) {
    final gravity = game.unit * _gravity;
    for (var i = 0; i < _n; i++) {
      if (_life[i] <= 0) continue;
      _life[i] -= dt;
      _vy[i] += gravity * dt;
      _x[i] += _vx[i] * dt;
      _y[i] += _vy[i] * dt;
      if (_y[i] >= _floor[i]) _life[i] = 0;
    }
  }

  @override
  void render(Canvas canvas) {
    for (var i = 0; i < _n; i++) {
      if (_life[i] <= 0) continue;
      final s = _size[i];
      canvas.drawRect(
        Rect.fromLTWH(_x[i] - s / 2, _y[i] - s / 2, s, s),
        _paints[_color[i]],
      );
    }
  }
}

// ── Toz bulutu: büyüyüp sönen yarı saydam daireler (sabit havuz) ─────

class _Dust extends Component with HasGameReference<SiteGame> {
  _Dust(this._rng);

  final math.Random _rng;
  final _paint = Paint();
  final _x = List<double>.filled(_T.dustPoolSize, 0);
  final _y = List<double>.filled(_T.dustPoolSize, 0);
  final _vx = List<double>.filled(_T.dustPoolSize, 0);
  final _life = List<double>.filled(_T.dustPoolSize, 0);
  int _next = 0;

  void puff(double x, double y) {
    final i = _next;
    _next = (_next + 1) % _T.dustPoolSize;
    _x[i] = x;
    _y[i] = y;
    _vx[i] = (_rng.nextDouble() - 0.5) * 2 * game.unit * _T.dustDrift;
    _life[i] = _T.dustLifeSec;
  }

  @override
  void update(double dt) {
    final rise = game.unit * _T.dustRise;
    for (var i = 0; i < _T.dustPoolSize; i++) {
      if (_life[i] <= 0) continue;
      _life[i] -= dt;
      _x[i] += _vx[i] * dt;
      _y[i] -= rise * dt;
    }
  }

  @override
  void render(Canvas canvas) {
    final u = game.unit;
    for (var i = 0; i < _T.dustPoolSize; i++) {
      if (_life[i] <= 0) continue;
      final t = 1 - _life[i] / _T.dustLifeSec;
      _paint.color = _C.dust.withValues(alpha: _T.dustAlpha * (1 - t));
      canvas.drawCircle(
        Offset(_x[i], _y[i]),
        u * _lerp(_T.dustR0, _T.dustR1, t),
        _paint,
      );
    }
  }
}

// ── Altın kova: gökyüzünde süzülür, dokunulursa toplanır ─────────────

class _GoldenBucket extends Component with HasGameReference<SiteGame> {
  final bucket = PlaceholderSprite(_C.golden);
  final _glow = Paint()..color = _C.goldenGlow;
  final _handle = Paint()
    ..color = _C.goldenHandle
    ..style = PaintingStyle.stroke;

  final Vector2 _pos = Vector2.zero();
  double _left = 0;
  double _total = 0;
  double _t = 0;

  bool get visible => _left > 0;

  Vector2 get center => Vector2(_pos.x, _pos.y + _bob);

  double get _bob =>
      game.unit * _T.goldenBobAmp * math.sin(_t * _T.goldenBobRadPerSec);

  void show(Vector2 at, double sec) {
    _pos.setFrom(at);
    _left = sec;
    _total = sec;
    _t = 0;
  }

  void hide() => _left = 0;

  bool hits(Vector2 p, double h) {
    if (!visible) return false;
    final r = h * (_T.goldenSize / 2 + _T.goldenHitPad);
    return center.distanceTo(p) <= r;
  }

  @override
  void update(double dt) {
    if (!visible) return;
    _t += dt;
    _left = math.max(0, _left - dt);
  }

  @override
  void render(Canvas canvas) {
    if (!visible) return;
    final blinking = _total > 0 && _left / _total < _T.goldenBlinkShare;
    if (blinking && (_t * _T.goldenBlinkHz).floor().isOdd) return;
    final s = game.unit * _T.goldenSize;
    final c = center;
    canvas.drawCircle(Offset(c.x, c.y), s * _T.goldenGlowRadius, _glow);
    _handle.strokeWidth = s * _T.goldenHandleStroke;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(c.x, c.y - s / 2), width: s, height: s),
      math.pi,
      math.pi,
      false,
      _handle,
    );
    bucket.render(
      canvas,
      Rect.fromCenter(
        center: Offset(c.x, c.y),
        width: s,
        height: s * _T.goldenAspect,
      ),
    );
  }
}

double _lerp(double a, double b, double t) => a + (b - a) * t;
double _smooth(double t) {
  final x = t.clamp(0.0, 1.0);
  return x * x * (3 - 2 * x); // num-ok
}
