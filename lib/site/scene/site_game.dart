// Ajan 3 — şantiye sahnesi (Flame). Yalnızca GÖRSELLEŞTİRİR: hacim, süre ve para
// motordadır (GameState). Sahne her durum değişiminde [sync] ile yeni anlık görüntüyü
// alır; component'ler bir kez kurulur, durum değişiminde yeniden yaratılmaz.
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';

import '../site_tokens.dart';
import 'site_sprites.dart';

typedef _T = SiteSceneTokens;

/// Sahnenin motordan aldığı her şey.
class SiteSceneSnapshot {
  const SiteSceneSnapshot({
    required this.jobId,
    required this.progress,
    required this.dugM3,
    required this.finished,
    required this.autoDigRate,
    this.regionId,
  });

  final String jobId;

  /// İşin bölgesi (balance.json regions[].id): arka plan silüeti için.
  final String? regionId;

  /// 0..1 (job.progress).
  final double progress;
  final double dugM3;
  final bool finished;

  /// economy.autoDigRate, m³/sn.
  final double autoDigRate;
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

  late final _Backdrop _backdrop;
  _RegionSkyline get _skyline => _backdrop.skyline;
  late final _Excavator _excavator;
  late final List<_Truck> _trucks;
  late final _DirtParticles _dirt;
  late final _GoldenBucket _golden;
  late final _DirtParticles _sparks;
  int _parked = 0;

  /// Ekskavatör her kova döngüsünü tamamladığında (iş sürerken) çağrılır;
  /// altın kova zarını görünüm atar (bkz. [showGolden]).
  void Function()? onBucket;

  @override
  Color backgroundColor() => SiteSceneColors.sky;

  @override
  Future<void> onLoad() async {
    _backdrop = _Backdrop();
    _excavator = _Excavator();
    _trucks = [_Truck(), _Truck()];
    _dirt = _DirtParticles(_rng, SiteSceneColors.dirt);
    _golden = _GoldenBucket();
    _sparks = _DirtParticles(_rng, SiteSceneColors.sparks);
    await addAll([_backdrop, ..._trucks, _excavator, _dirt, _golden, _sparks]);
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
      load(_backdrop.groundTop, SiteSprites.groundTop),
      load(_backdrop.soil, SiteSprites.soilTile),
      load(_excavator.body, SiteSprites.excBody),
      load(_excavator.boom, SiteSprites.excBoom),
      load(_excavator.arm, SiteSprites.excArm),
      load(_excavator.bucket, SiteSprites.excBucket),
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

  void sync(SiteSceneSnapshot snap) {
    final prev = _snap;
    _snap = snap;
    if (!isLoaded) return;
    if (prev == null || prev.jobId != snap.jobId) {
      _resetFor(snap);
      return;
    }
    _targetDepthFrac = snap.progress * config.maxPitDepthFraction;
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
    unawaited(_loadRegion(snap.regionId));
  }

  /// Görsel kamyon yükü: hızlı işlerde kamyonlar ekrandan uçmasın diye büyütülür.
  double _sceneLoad(SiteSceneSnapshot s) =>
      math.max(config.truckLoadM3, s.autoDigRate * _T.truckMinCycleSec);

  void _swapTrucks() {
    _trucks[_parked].leave();
    _parked = 1 - _parked;
    _trucks[_parked].enter();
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

  /// Dokun-kaz sonrası: kova sarsıntısı + dokunulan yerde toprak fışkırması.
  void onTapDig(Vector2 at) {
    if (!isLoaded) return;
    _excavator.kick();
    final g = groundY;
    final floor = g + pitDepthPx;
    final left = size.x * _T.pitLeftFrac + size.x * _T.pitSlopeFrac;
    final right = size.x * _T.pitRightFrac - size.x * _T.pitSlopeFrac;
    _dirt.burst(at.x.clamp(left, right), floor);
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
  double get pitDepthPx =>
      math.max(unit * _T.pitMinVisibleDepthFrac, pitDepthFrac * soilDepthPx);

  @override
  void update(double dt) {
    pitDepthFrac +=
        (_targetDepthFrac - pitDepthFrac) *
        math.min(1, dt * _T.pitDepthLerpPerSec);
    super.update(dt);
  }
}

// ── Zemin, toprak, çukur, yol ─────────────────────────────────────────

class _Backdrop extends Component with HasGameReference<SiteGame> {
  final sky = PlaceholderSprite(SiteSceneColors.sky);
  final groundTop = PlaceholderSprite(SiteSceneColors.groundTop);
  final soil = PlaceholderSprite(SiteSceneColors.soilLight);
  final skyline = _RegionSkyline();
  final _skyLow = Paint()..color = SiteSceneColors.skyLow;
  final _soilDark = Paint()..color = SiteSceneColors.soilDark;
  final _pit = Paint()..color = SiteSceneColors.pit;
  final _road = Paint()..color = SiteSceneColors.road;
  final _rim = Paint()
    ..color = SiteSceneColors.pitRim
    ..style = PaintingStyle.stroke
    ..strokeWidth = _T.pitRimStroke;
  final _path = Path();

  @override
  void render(Canvas canvas) {
    final w = game.size.x, h = game.size.y;
    final g = game.groundY;
    final top = game.unit * _T.groundTopThickFrac;
    final lightBottom = g + (h - g) * _T.soilLightShareOfDepth;

    sky.render(canvas, Rect.fromLTWH(0, 0, w, g));
    if (sky.sprite == null) {
      canvas.drawRect(Rect.fromLTWH(0, g * 0.5, w, g * 0.5), _skyLow);
    }
    skyline.render(canvas, game);
    soil.render(canvas, Rect.fromLTWH(0, g, w, lightBottom - g));
    canvas.drawRect(
      Rect.fromLTWH(0, lightBottom, w, h - lightBottom),
      _soilDark,
    );

    // Çukur: yamuk, yukarıda geniş.
    final pl = w * _T.pitLeftFrac, pr = w * _T.pitRightFrac;
    final slope = w * _T.pitSlopeFrac;
    final floor = g + game.pitDepthPx;
    _path
      ..reset()
      ..moveTo(pl, g)
      ..lineTo(pl + slope, floor)
      ..lineTo(pr - slope, floor)
      ..lineTo(pr, g)
      ..close();
    canvas.drawPath(_path, _pit);
    canvas.drawPath(_path, _rim);

    // Zemin üst şeridi (çukurun iki yanında) ve sağda yol.
    groundTop.render(canvas, Rect.fromLTWH(0, g - top, pl, top));
    final roadX = w * _T.roadLeftFrac;
    groundTop.render(canvas, Rect.fromLTWH(pr, g - top, roadX - pr, top));
    canvas.drawRect(Rect.fromLTWH(roadX, g - top, w - roadX, top), _road);
  }
}

// ── Bölge silüeti: gökyüzü ile zemin arasında, yatay döşenir ─────────

class _RegionSkyline {
  String? regionId;
  Sprite? sprite;
  final _paint = Paint()..color = SiteSceneColors.regionTint;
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

// ── Ekskavatör: gövde + bom + kol + kova ──────────────────────────────

class _Excavator extends Component with HasGameReference<SiteGame> {
  final body = PlaceholderSprite(SiteSceneColors.excBody);
  final boom = PlaceholderSprite(SiteSceneColors.excBoom);
  final arm = PlaceholderSprite(SiteSceneColors.excArm);
  final bucket = PlaceholderSprite(SiteSceneColors.excBucket);
  final _track = Paint()..color = SiteSceneColors.excTrack;
  final _load = Paint()..color = SiteSceneColors.dirt;

  double _phase = 0;
  double _kick = 0;
  double _boomA = _T.boomRest, _armA = _T.armRest, _bucketA = _T.bucketRest;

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
      return;
    }
    _advance(dt / cycle);
    _pose(_phase);
  }

  void _pose(double p) {
    final d = game.config.maxPitDepthFraction <= 0
        ? 0.0
        : (game.pitDepthFrac / game.config.maxPitDepthFraction).clamp(0.0, 1.0);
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

    final px = left + bw * _T.excBoomPivotX;
    final py = top + bh * _T.excBoomPivotY;
    final shorten =
        _T.boomForeshortenMin +
        (1 - _T.boomForeshortenMin) * math.cos(_boomA).abs();
    final boomLen = h * _T.excBoomLen * shorten;
    final armLen = h * _T.excArmLen;
    final kick = _kick * _T.tapKickAngle;

    final armA = _armA + kick * 0.5;
    final bucketA = _bucketA - kick;
    final bx = px + boomLen * math.cos(_boomA);
    final by = py + boomLen * math.sin(_boomA);
    final ax = bx + armLen * math.cos(armA);
    final ay = by + armLen * math.sin(armA);

    _bar(canvas, boom, px, py, _boomA, boomLen, h * _T.excBoomThick);
    _bar(canvas, arm, bx, by, armA, armLen, h * _T.excArmThick);
    final s = h * _T.excBucketSize;
    _bar(canvas, bucket, ax, ay, bucketA, s, s);
    if (_carrying) {
      canvas.drawCircle(Offset(ax, ay), s * _T.excBucketLoadRadius, _load);
    }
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
  final body = PlaceholderSprite(SiteSceneColors.truckBody);
  final _cab = Paint()..color = SiteSceneColors.truckCab;
  final _wheel = Paint()..color = SiteSceneColors.truckWheel;
  final _load = Paint()..color = SiteSceneColors.truckLoad;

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
    final park = w * _T.truckParkXFrac;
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
      canvas.drawRect(
        Rect.fromLTWH(left + cabW, top - heap, tw - cabW, heap),
        _load,
      );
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
  _DirtParticles(this._rng, Color color) : _paint = Paint()..color = color;

  final math.Random _rng;
  final Paint _paint;
  final _x = List<double>.filled(_T.dirtPoolSize, 0);
  final _y = List<double>.filled(_T.dirtPoolSize, 0);
  final _vx = List<double>.filled(_T.dirtPoolSize, 0);
  final _vy = List<double>.filled(_T.dirtPoolSize, 0);
  final _size = List<double>.filled(_T.dirtPoolSize, 0);
  final _life = List<double>.filled(_T.dirtPoolSize, 0);
  int _next = 0;

  void burst(double x, double y) {
    final h = game.unit;
    for (var k = 0; k < _T.dirtPerTap; k++) {
      final i = _next;
      _next = (_next + 1) % _T.dirtPoolSize;
      final angle =
          -math.pi / 2 + (_rng.nextDouble() - 0.5) * 2 * _T.dirtSpreadRad;
      final speed =
          h * _lerp(_T.dirtSpeedMin, _T.dirtSpeedMax, _rng.nextDouble());
      _x[i] = x;
      _y[i] = y;
      _vx[i] = speed * math.cos(angle);
      _vy[i] = speed * math.sin(angle);
      _size[i] = h * _lerp(_T.dirtSizeMin, _T.dirtSizeMax, _rng.nextDouble());
      _life[i] = _T.dirtLifeSec;
    }
  }

  @override
  void update(double dt) {
    final gravity = game.unit * _T.dirtGravity;
    for (var i = 0; i < _T.dirtPoolSize; i++) {
      if (_life[i] <= 0) continue;
      _life[i] -= dt;
      _vy[i] += gravity * dt;
      _x[i] += _vx[i] * dt;
      _y[i] += _vy[i] * dt;
    }
  }

  @override
  void render(Canvas canvas) {
    for (var i = 0; i < _T.dirtPoolSize; i++) {
      if (_life[i] <= 0) continue;
      final s = _size[i];
      canvas.drawRect(
        Rect.fromLTWH(_x[i] - s / 2, _y[i] - s / 2, s, s),
        _paint,
      );
    }
  }
}

// ── Altın kova: gökyüzünde süzülür, dokunulursa toplanır ─────────────

class _GoldenBucket extends Component with HasGameReference<SiteGame> {
  final bucket = PlaceholderSprite(SiteSceneColors.golden);
  final _glow = Paint()..color = SiteSceneColors.goldenGlow;
  final _handle = Paint()
    ..color = SiteSceneColors.goldenHandle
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
