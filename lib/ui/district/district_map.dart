// Ajan 5 — İstanbul ilçe haritası (Bölüm 15.1): gerçek ilçe sınırları (© OpenStreetMap
// katkıcıları, ODbL), yakınlaştır / kaydır. İlçe seçimi ve şube açma ekranları bunu paylaşır.
// İlçe adları veriden (özel ad), açıklamalar ARB'den.
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals, mapEquals, setEquals;
import 'package:flutter/semantics.dart' show SemanticsProperties;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../kit/kit.dart';
import 'district_map_geometry.dart';
import 'district_map_tokens.dart';

export 'district_map_geometry.dart';

const _trio = 3; // num-ok

/// Fiyat çarpanı → 1 (₺), 2 (₺₺), 3 (₺₺₺).
int districtPriceTier(District d) => d.priceMult >= DistrictPriceTiers.three
    ? 3 // num-ok
    : d.priceMult >= DistrictPriceTiers.two
    ? 2
    : 1;

String districtPriceText(AppLocalizations l, District d) =>
    switch (districtPriceTier(d)) {
      1 => l.uiDistrictPriceTier1,
      2 => l.uiDistrictPriceTier2,
      _ => l.uiDistrictPriceTier3,
    };

/// En ağır basan zemin.
SoilType dominantSoil(District d) => SoilType.values.reduce(
  (a, b) => (d.soilWeights[b] ?? 0) > (d.soilWeights[a] ?? 0) ? b : a,
);

String soilName(AppLocalizations l, SoilType s) => switch (s) {
  SoilType.soft => l.uiSoilSoft,
  SoilType.clay => l.uiSoilClay,
  SoilType.rock => l.uiSoilRock,
};

Color soilColor(SoilType s) => switch (s) {
  SoilType.soft => AppColors.soilSoft,
  SoilType.clay => AppColors.soilClay,
  SoilType.rock => AppColors.soilRock,
};

/// Ekran okuyucu ve yuva metni: "Kadıköy, ₺₺₺, Killi zemin, Dar sokak".
String districtSummary(AppLocalizations l, District d) => [
  d.name,
  districtPriceText(l, d),
  soilName(l, dominantSoil(d)),
  if (d.narrowStreets) l.uiDistrictNarrow,
].join(', ');

/// Önerilen [count] ilçe: aynı yakada, haritada birbirine komşu; ortalama fiyatı dengeli,
/// dar sokağı ve kayası az. Harita yoksa ya da komşu üçlü yoksa tek tek en iyi puanlılar.
List<String> suggestedDistricts(
  List<District> districts,
  int count, {
  DistrictGeometry? geometry,
}) {
  double score(Iterable<District> ds) {
    final n = ds.length;
    final mean = ds.map((d) => d.priceMult).reduce((a, b) => a + b) / n;
    final narrow = ds.where((d) => d.narrowStreets).length;
    final rock =
        ds
            .map((d) => d.soilWeights[SoilType.rock] ?? 0)
            .reduce((a, b) => a + b) /
        n;
    return (mean - DistrictSuggestion.targetPriceMult).abs() +
        narrow * DistrictSuggestion.narrowPenalty +
        rock * DistrictSuggestion.rockPenalty;
  }

  bool near(District a, District b) =>
      a.side == b.side && (geometry?.adjacent(a.id, b.id) ?? false);

  if (geometry != null && count == _trio && districts.length >= count) {
    List<District>? best;
    var bestScore = double.infinity;
    final n = districts.length;
    for (var i = 0; i < n; i++) {
      for (var j = i + 1; j < n; j++) {
        if (!near(districts[i], districts[j])) continue;
        for (var k = j + 1; k < n; k++) {
          final trio = [districts[i], districts[j], districts[k]];
          if (!near(trio[0], trio[2]) || !near(trio[1], trio[2])) continue;
          final s = score(trio);
          if (s < bestScore) {
            bestScore = s;
            best = trio;
          }
        }
      }
    }
    if (best != null) return [for (final d in best) d.id];
  }
  final sorted = [...districts]
    ..sort((a, b) => score([a]).compareTo(score([b])));
  return [for (final d in sorted.take(count)) d.id];
}

/// Haritanın kutuya sığdırılışı: tüm il ortalanmış, en/boy korunmuş ("contain").
@immutable
class MapFit {
  factory MapFit(Size box, double aspect) {
    final s = box.width < box.height / aspect ? box.width : box.height / aspect;
    return MapFit._(
      box,
      s,
      Offset((box.width - s) / 2, (box.height - s * aspect) / 2),
    );
  }

  const MapFit._(this.box, this.scale, this.offset);

  final Size box;

  /// Bir harita biriminin (ölçek 1'de) piksel karşılığı.
  final double scale;

  /// Haritanın (0, 0) köşesinin kutudaki yeri.
  final Offset offset;

  Offset toBox(MapPoint p) => offset + Offset(p.x, p.y) * scale;
  MapPoint toMap(Offset o) =>
      (x: (o.dx - offset.dx) / scale, y: (o.dy - offset.dy) / scale);
  Rect rectToBox(Rect r) => Rect.fromPoints(
    toBox((x: r.left, y: r.top)),
    toBox((x: r.right, y: r.bottom)),
  );

  /// [area] (normalize) dikdörtgenini kutuya sığdıran InteractiveViewer matrisi.
  Matrix4 viewOf(Rect area, {double maxScale = DistrictMapSizes.maxScale}) {
    final r = rectToBox(area);
    var k = box.width / r.width < box.height / r.height
        ? box.width / r.width
        : box.height / r.height;
    k = k.clamp(DistrictMapSizes.minScale, maxScale);
    final tx = (box.width / 2 - k * r.center.dx).clamp(
      box.width * (1 - k),
      0.0,
    );
    final ty = (box.height / 2 - k * r.center.dy).clamp(
      box.height * (1 - k),
      0.0,
    );
    return Matrix4.diagonal3Values(k, k, 1)..setTranslationRaw(tx, ty, 0);
  }

  @override
  bool operator ==(Object other) =>
      other is MapFit && other.box == box && other.scale == scale;

  @override
  int get hashCode => Object.hash(box, scale);
}

/// İlçenin haritadaki durumu.
enum DistrictMapState { normal, dimmed, owned, selected }

/// Harita işareti türü (gezgin, Aşama 8).
enum MapMarkerKind { site, tender, project, survey, surveyDone }

/// Haritada bir mahallenin (veri yoksa ilçenin) etiket noktasında gösterilen küçük simge.
@immutable
class MapMarker {
  const MapMarker({
    required this.districtId,
    required this.kind,
    this.neighborhood,
  });

  final String districtId;
  final String? neighborhood;
  final MapMarkerKind kind;

  @override
  bool operator ==(Object other) =>
      other is MapMarker &&
      other.districtId == districtId &&
      other.neighborhood == neighborhood &&
      other.kind == kind;

  @override
  int get hashCode => Object.hash(districtId, neighborhood, kind);
}

IconData mapMarkerIcon(MapMarkerKind k) => switch (k) {
  MapMarkerKind.site => Icons.construction_rounded,
  MapMarkerKind.tender => Icons.gavel_rounded,
  MapMarkerKind.project => Icons.apartment_rounded,
  MapMarkerKind.survey => Icons.travel_explore_rounded,
  MapMarkerKind.surveyDone => Icons.layers_rounded,
};

Color mapMarkerColor(MapMarkerKind k) => switch (k) {
  MapMarkerKind.site => DistrictMapColors.markerSite,
  MapMarkerKind.tender => DistrictMapColors.markerTender,
  MapMarkerKind.project => DistrictMapColors.markerProject,
  MapMarkerKind.survey => DistrictMapColors.markerSurvey,
  MapMarkerKind.surveyDone => DistrictMapColors.markerSurveyDone,
};

/// Seçili mahalle.
typedef NeighborhoodRef = ({String districtId, String name});

/// Gerçek ilçe sınırlarıyla çizilmiş İstanbul haritası (yakınlaştır / kaydır).
/// [owned] seçilemez (şube var; [ownedTappable] değilse); [full] iken seçili olmayanlar soluk.
///
/// Gezgin kipi ([neighborhoodLayer], Aşama 8): yakınlaşınca ekrandaki ilçelerin mahalleleri
/// ([neighborhoodShapesProvider]) ince sınırlarla ve adlarıyla çizilir; mahalleye dokunmak
/// [onNeighborhoodTap]'i çağırır. Mahalle verisi olan ilçeye uzaktan dokununca harita o ilçeye
/// yakınlaşır; verisi olmayan ilçe [onTap]'e gider. [markers] mahalle (yoksa ilçe) etiket
/// noktasında küçük simgelerdir.
class DistrictMap extends ConsumerStatefulWidget {
  const DistrictMap({
    super.key,
    required this.districts,
    required this.selected,
    required this.onTap,
    this.owned = const {},
    this.suggested = const {},
    this.full = false,
    this.ownedTappable = false,
    this.showInfoCard = true,
    this.maxScale = DistrictMapSizes.maxScale,
    this.neighborhoodLayer = false,
    this.markers = const [],
    this.selectedNeighborhood,
    this.onNeighborhoodTap,
    this.reservedLeft = 0,
    this.reservedBottomLeft = Size.zero,
  });

  final List<District> districts;
  final Set<String> selected;
  final Set<String> owned;
  final Set<String> suggested;
  final bool full;
  final ValueChanged<String> onTap;
  final bool ownedTappable;
  final bool showInfoCard;
  final double maxScale;
  final bool neighborhoodLayer;
  final List<MapMarker> markers;
  final NeighborhoodRef? selectedNeighborhood;
  final void Function(String districtId, String name)? onNeighborhoodTap;

  /// Soldan bu genişlikte şerit üstte bir kartla örtülür; etiketler kaçınır.
  final double reservedLeft;

  /// Sol altta üstte duran bir ipucu vb. (etiketler kaçınır).
  final Size reservedBottomLeft;

  @override
  ConsumerState<DistrictMap> createState() => _DistrictMapState();
}

class _DistrictMapState extends ConsumerState<DistrictMap>
    with SingleTickerProviderStateMixin {
  TransformationController? _view;
  MapFit? _fit;
  DistrictGeometry? _geo;
  String? _focus;

  /// Mahalle verisi istenen ilçeler (yalnızca büyür; sağlayıcı önbelleğe alır).
  final _loadIds = <String>{};
  Map<String, NeighborhoodGeometry> _hoods = const {};
  final _labels = _LabelCache();
  late final _anim = AnimationController(
    vsync: this,
    duration: DistrictMapViews.animation,
  )..addListener(_animate);
  Animation<Matrix4>? _tween;

  @override
  void dispose() {
    _anim.dispose();
    _view?.removeListener(_onView);
    _view?.dispose();
    _labels.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(DistrictMap old) {
    super.didUpdateWidget(old);
    final sel = widget.selectedNeighborhood;
    if (sel != null && sel != old.selectedNeighborhood) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(sel));
    }
  }

  /// Seçili mahalle soldaki kartın altında kaldıysa haritayı sağa kaydır.
  void _reveal(NeighborhoodRef sel) {
    final view = _view;
    final fit = _fit;
    final shape = _hoods[sel.districtId]?.byName(sel.name);
    if (!mounted || view == null || fit == null || shape == null) return;
    final p = MatrixUtils.transformPoint(view.value, fit.toBox(shape.label));
    final minX = widget.reservedLeft + DistrictMapSizes.revealMargin;
    if (p.dx >= minX) return;
    final m = view.value.clone();
    final t = m.getTranslation();
    _goTo(m..setTranslationRaw(t.x + minX - p.dx, t.y, t.z));
  }

  bool _tappable(String id) =>
      widget.ownedTappable || !widget.owned.contains(id);

  /// Yakınlaşınca ekrana giren ilçelerin mahalle verisini iste.
  void _onView() {
    final view = _view;
    final fit = _fit;
    final geo = _geo;
    if (!widget.neighborhoodLayer ||
        view == null ||
        fit == null ||
        geo == null) {
      return;
    }
    if (!neighborhoodLayerVisible(fit.scale * view.value.getMaxScaleOnAxis())) {
      return;
    }
    final a = fit.toMap(view.toScene(Offset.zero));
    final b = fit.toMap(view.toScene(fit.box.bottomRight(Offset.zero)));
    final seen = Rect.fromLTRB(a.x, a.y, b.x, b.y);
    final add = [
      for (final MapEntry(key: id, value: r) in geo.bounds.entries)
        if (!_loadIds.contains(id) && r.overlaps(seen)) id,
    ];
    if (add.isNotEmpty && mounted) setState(() => _loadIds.addAll(add));
  }

  /// Uzaktan dokunulan ilçe: mahalle verisi varsa yakınlaş, yoksa [DistrictMap.onTap].
  Future<void> _tapDistrictFar(String id, DistrictGeometry geo) async {
    final shapes = await ref.read(neighborhoodShapesProvider(id).future);
    if (!mounted) return;
    final fit = _fit;
    if (shapes.isEmpty || fit == null) {
      widget.onTap(id);
      return;
    }
    setState(() => _loadIds.add(id));
    final b = geo.bounds[id]!;
    _goTo(
      fit.viewOf(
        b.inflate(b.longestSide * DistrictMapViews.districtZoomPad),
        maxScale: widget.maxScale,
      ),
    );
  }

  void _animate() {
    final t = _tween;
    if (t != null) _view?.value = t.value;
  }

  void _goTo(Matrix4 target) {
    final view = _view;
    if (view == null) return;
    _tween = Matrix4Tween(
      begin: view.value.clone(),
      end: target,
    ).chain(CurveTween(curve: Curves.easeInOutCubic)).animate(_anim);
    _anim.forward(from: 0);
  }

  DistrictMapState _stateOf(String id) => widget.selected.contains(id)
      ? DistrictMapState.selected
      : widget.owned.contains(id)
      ? DistrictMapState.owned
      : widget.full
      ? DistrictMapState.dimmed
      : DistrictMapState.normal;

  void _tap(Offset local, DistrictGeometry geo, Set<String> known) {
    final view = _view;
    final fit = _fit;
    if (view == null || fit == null) return;
    final point = fit.toMap(view.toScene(local));
    var id = geo.hitTest(point);
    if (id == null) {
      // Denize dokunuldu: küçük ilçeler için en yakın etiket (ekran pikseli).
      var best = DistrictMapSizes.tapSlop;
      for (final s in geo.map.shapes.values) {
        final p = MatrixUtils.transformPoint(view.value, fit.toBox(s.label));
        final dist = (p - local).distance;
        if (dist < best) {
          best = dist;
          id = s.id;
        }
      }
    }
    if (id == null || !known.contains(id)) return;
    setState(() => _focus = id);
    if (!_tappable(id)) return;
    ref.read(feedbackProvider).buttonTap();
    if (widget.neighborhoodLayer) {
      final ppu = fit.scale * view.value.getMaxScaleOnAxis();
      final hoods = _hoods[id];
      if (neighborhoodLayerVisible(ppu) && hoods != null && !hoods.isEmpty) {
        final name = hoods.hitTest(point);
        if (name != null) {
          widget.onNeighborhoodTap?.call(id, name);
        } else {
          widget.onTap(id);
        }
        return;
      }
      if (!neighborhoodLayerVisible(ppu)) {
        _tapDistrictFar(id, geo);
        return;
      }
    }
    widget.onTap(id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final geo = _geo = DistrictGeometry.of(ref.watch(cityMapProvider));
    if (widget.neighborhoodLayer) {
      // İşaretler mahalle etiketine otursun diye o ilçelerin verisi baştan istenir.
      _loadIds.addAll(widget.markers.map((m) => m.districtId));
      final sel = widget.selectedNeighborhood;
      if (sel != null) _loadIds.add(sel.districtId);
      _hoods = {
        for (final id in _loadIds)
          if (geo.paths.containsKey(id))
            if (ref.watch(neighborhoodShapesProvider(id)).value
                case final shapes? when shapes.isNotEmpty)
              id: NeighborhoodGeometry.of(shapes),
      };
    }
    final byId = {
      for (final d in widget.districts)
        if (geo.paths.containsKey(d.id)) d.id: d,
    };
    final states = {for (final id in geo.paths.keys) id: _stateOf(id)};
    final focus = byId[_focus];

    return ClipRRect(
      borderRadius: BorderRadius.circular(DistrictMapSizes.radius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: DistrictMapColors.sea,
          border: Border.all(
            color: DistrictMapColors.seaEdge,
            width: DistrictMapSizes.border,
          ),
          borderRadius: BorderRadius.circular(DistrictMapSizes.radius),
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final fit = MapFit(box.biggest, geo.map.aspect);
            final urban = fit.viewOf(DistrictMapViews.urban);
            final view = _view ??= TransformationController(urban)
              ..addListener(_onView);
            if (_fit != null && _fit != fit) {
              // Boyut değişti (döndürme): kentsel görünüme dön.
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) view.value = urban;
              });
            }
            _fit = fit;
            return Stack(
              children: [
                GestureDetector(
                  onTapUp: (d) => _tap(d.localPosition, geo, byId.keys.toSet()),
                  child: InteractiveViewer(
                    transformationController: view,
                    minScale: DistrictMapSizes.minScale,
                    maxScale: widget.maxScale,
                    onInteractionStart: (_) => _anim.stop(),
                    child: CustomPaint(
                      size: fit.box,
                      painter: _ShapePainter(
                        geometry: geo,
                        fit: fit,
                        view: view,
                        states: states,
                        neighborhoods: _hoods,
                        selectedNeighborhood: widget.selectedNeighborhood,
                        tappable: {
                          for (final id in byId.keys)
                            if (_tappable(id)) id,
                        },
                        semantics: {
                          for (final d in byId.values)
                            d.id: [
                              districtSummary(l, d),
                              if (widget.owned.contains(d.id)) l.uiBranchOwned,
                              if (widget.suggested.contains(d.id) &&
                                  !widget.selected.contains(d.id))
                                l.uiDistrictSuggested,
                            ].join(', '),
                        },
                        onTap: (id) {
                          if (!_tappable(id)) return;
                          setState(() => _focus = id);
                          widget.onTap(id);
                        },
                      ),
                    ),
                  ),
                ),
                IgnorePointer(
                  child: CustomPaint(
                    size: fit.box,
                    painter: _LabelPainter(
                      geometry: geo,
                      fit: fit,
                      view: view,
                      names: {for (final d in byId.values) d.id: d.name},
                      states: states,
                      suggested: widget.suggested,
                      cache: _labels,
                      neighborhoods: _hoods,
                      selectedNeighborhood: widget.selectedNeighborhood,
                      markers: widget.markers,
                      obstacles: [
                        if (!widget.reservedBottomLeft.isEmpty)
                          Rect.fromLTWH(
                            0,
                            fit.box.height - widget.reservedBottomLeft.height,
                            widget.reservedBottomLeft.width,
                            widget.reservedBottomLeft.height,
                          ),
                        if (widget.reservedLeft > 0)
                          Rect.fromLTWH(
                            0,
                            0,
                            widget.reservedLeft,
                            fit.box.height,
                          ),
                        if (focus != null && widget.showInfoCard)
                          const Rect.fromLTWH(
                            0,
                            0,
                            DistrictMapSizes.infoMaxWidth + AppSizes.gap,
                            DistrictMapSizes.infoZoneHeight,
                          ),
                        Rect.fromLTWH(
                          fit.box.width - DistrictMapSizes.chipZoneWidth,
                          0,
                          DistrictMapSizes.chipZoneWidth,
                          DistrictMapSizes.chipZoneHeight,
                        ),
                        Rect.fromLTWH(
                          fit.box.width - DistrictMapSizes.attributionWidth,
                          fit.box.height - DistrictMapSizes.attributionHeight,
                          DistrictMapSizes.attributionWidth,
                          DistrictMapSizes.attributionHeight,
                        ),
                      ],
                    ),
                  ),
                ),
                if (focus != null && widget.showInfoCard)
                  Positioned(
                    left: AppSizes.gap,
                    top: AppSizes.gap,
                    child: _InfoCard(
                      district: focus,
                      owned: widget.owned.contains(focus.id),
                    ),
                  ),
                Positioned(
                  right: AppSizes.gap,
                  top: AppSizes.gap,
                  child: ListenableBuilder(
                    listenable: view,
                    builder: (context, _) {
                      final zoomed =
                          view.value.getMaxScaleOnAxis() >
                          DistrictMapViews.zoomedScale;
                      return _MapChip(
                        icon: zoomed
                            ? Icons.zoom_out_map_rounded
                            : Icons.center_focus_strong_rounded,
                        label: zoomed ? l.uiMapViewAll : l.uiMapViewCenter,
                        onTap: () => _goTo(zoomed ? Matrix4.identity() : urban),
                      );
                    },
                  ),
                ),
                Positioned(
                  right: AppSizes.gapTiny,
                  bottom: AppSizes.gapTiny,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.gapTiny,
                      ),
                      decoration: BoxDecoration(
                        color: DistrictMapColors.overlay,
                        borderRadius: BorderRadius.circular(
                          DistrictMapSizes.labelRadius,
                        ),
                      ),
                      child: Text(
                        l.uiMapAttribution,
                        maxLines: 1,
                        style: bodyStyle(
                          DistrictMapSizes.attributionText,
                          color: DistrictMapColors.attribution,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// İlçe dolguları ve konturları. Path'ler [DistrictGeometry]'de bir kez kurulur;
/// kontur kalınlığı yakınlaştırmadan bağımsız (ekran pikseli) kalsın diye [view] dinlenir.
class _ShapePainter extends CustomPainter {
  _ShapePainter({
    required this.geometry,
    required this.fit,
    required this.view,
    required this.states,
    required this.semantics,
    required this.onTap,
    this.neighborhoods = const {},
    this.selectedNeighborhood,
    this.tappable = const {},
  }) : super(repaint: view);

  final DistrictGeometry geometry;
  final MapFit fit;
  final TransformationController view;
  final Map<String, DistrictMapState> states;
  final Map<String, String> semantics;
  final ValueChanged<String> onTap;
  final Map<String, NeighborhoodGeometry> neighborhoods;
  final NeighborhoodRef? selectedNeighborhood;
  final Set<String> tappable;

  @override
  void paint(Canvas canvas, Size size) {
    final px = 1 / (fit.scale * view.value.getMaxScaleOnAxis());
    canvas
      ..save()
      ..translate(fit.offset.dx, fit.offset.dy)
      ..scale(fit.scale);
    const land = DistrictMapColors.land;
    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..color = DistrictMapColors.landBorder
      ..strokeWidth = DistrictMapSizes.stroke * px;
    for (final MapEntry(key: id, value: path) in geometry.paths.entries) {
      fill.color = switch (states[id]) {
        DistrictMapState.selected => DistrictMapColors.selected,
        DistrictMapState.owned => DistrictMapColors.owned,
        DistrictMapState.dimmed => Color.lerp(
          land[geometry.tone(id, land.length)],
          DistrictMapColors.sea,
          DistrictMapColors.dimBlend,
        )!,
        _ => land[geometry.tone(id, land.length)],
      };
      canvas
        ..drawPath(path, fill)
        ..drawPath(path, stroke);
    }
    _paintNeighborhoods(canvas, px);
    // Vurgulu konturlar en üstte: komşunun konturu altında kalmasın.
    for (final (state, color, width) in [
      (
        DistrictMapState.owned,
        DistrictMapColors.ownedBorder,
        DistrictMapSizes.ownedStroke,
      ),
      (
        DistrictMapState.selected,
        DistrictMapColors.selectedBorder,
        DistrictMapSizes.selectedStroke,
      ),
    ]) {
      stroke
        ..color = color
        ..strokeWidth = width * px;
      for (final MapEntry(key: id, value: path) in geometry.paths.entries) {
        if (states[id] == state) canvas.drawPath(path, stroke);
      }
    }
    canvas.restore();
  }

  /// Mahalle sınırları (yakınlaşınca) ve seçili mahalle.
  void _paintNeighborhoods(Canvas canvas, double px) {
    if (neighborhoods.isEmpty) return;
    final sel = selectedNeighborhood;
    final selPath = sel == null
        ? null
        : neighborhoods[sel.districtId]?.paths[sel.name];
    if (neighborhoodLayerVisible(1 / px)) {
      final thin = Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..color = DistrictMapColors.neighborhoodBorder
        ..strokeWidth = DistrictMapSizes.neighborhoodStroke * px;
      for (final hoods in neighborhoods.values) {
        for (final path in hoods.paths.values) {
          canvas.drawPath(path, thin);
        }
      }
    }
    if (selPath != null) {
      canvas
        ..drawPath(
          selPath,
          Paint()..color = DistrictMapColors.neighborhoodSelectedFill,
        )
        ..drawPath(
          selPath,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..color = DistrictMapColors.selected
            ..strokeWidth = DistrictMapSizes.neighborhoodSelectedStroke * px,
        );
    }
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder =>
      (size) => [
        for (final MapEntry(key: id, value: label) in semantics.entries)
          CustomPainterSemantics(
            key: ValueKey(id),
            rect: fit.rectToBox(geometry.bounds[id]!),
            properties: SemanticsProperties(
              label: label,
              textDirection: TextDirection.ltr,
              button: tappable.contains(id),
              enabled: tappable.contains(id),
              selected: states[id] == DistrictMapState.selected,
              onTap: () => onTap(id),
            ),
          ),
      ];

  @override
  bool shouldRepaint(_ShapePainter old) =>
      old.geometry != geometry ||
      old.fit != fit ||
      old.view != view ||
      !mapEquals(old.states, states) ||
      !mapEquals(old.neighborhoods, neighborhoods) ||
      old.selectedNeighborhood != selectedNeighborhood;

  @override
  bool shouldRebuildSemantics(_ShapePainter old) =>
      shouldRepaint(old) ||
      !mapEquals(old.semantics, semantics) ||
      !setEquals(old.tappable, tappable);
}

enum _LabelKind { normal, dim, selected, hood }

/// Etiket TextPainter'ları: ad + tür başına bir kez dizilir.
class _LabelCache {
  final _fill = <(String, _LabelKind), TextPainter>{};
  final _halo = <(String, _LabelKind), TextPainter>{};

  TextStyle _style(_LabelKind kind) => switch (kind) {
    _LabelKind.selected => displayStyle(
      DistrictMapSizes.labelSelected,
      color: DistrictMapColors.labelSelectedText,
    ),
    _LabelKind.dim => displayStyle(
      DistrictMapSizes.label,
      color: DistrictMapColors.labelDimText,
      weight: FontWeight.w600,
    ),
    _LabelKind.normal => displayStyle(
      DistrictMapSizes.label,
      color: DistrictMapColors.labelText,
      weight: FontWeight.w600,
    ),
    _LabelKind.hood => displayStyle(
      DistrictMapSizes.neighborhoodLabel,
      color: DistrictMapColors.neighborhoodLabelText,
      weight: FontWeight.w600,
    ),
  };

  final _glyphs = <IconData, TextPainter>{};

  /// İşaret simgesi (simge yazı tipinden tek karakter).
  TextPainter glyph(IconData icon) => _glyphs[icon] ??= TextPainter(
    text: TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        fontSize: DistrictMapSizes.markerGlyph,
        height: 1,
        color: DistrictMapColors.markerGlyph,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  TextPainter fill(String text, _LabelKind kind) =>
      _fill[(text, kind)] ??= TextPainter(
        text: TextSpan(text: text, style: _style(kind)),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();

  TextPainter halo(String text, _LabelKind kind) =>
      _halo[(text, kind)] ??= TextPainter(
        text: TextSpan(
          text: text,
          style: _style(kind).copyWith(
            color: null,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = DistrictMapSizes.labelHalo
              ..strokeJoin = StrokeJoin.round
              ..color = DistrictMapColors.labelHalo,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();

  void dispose() {
    for (final p in [..._fill.values, ..._halo.values, ..._glyphs.values]) {
      p.dispose();
    }
    _fill.clear();
    _halo.clear();
    _glyphs.clear();
  }
}

/// İlçe adları ve önerilen yıldızları: ekran pikselinde sabit boyut, yakınlaştırmaya göre
/// görünürlük ([districtLabelVisible]) ve çakışma ayıklama ([placeLabels]).
class _LabelPainter extends CustomPainter {
  _LabelPainter({
    required this.geometry,
    required this.fit,
    required this.view,
    required this.names,
    required this.states,
    required this.suggested,
    required this.cache,
    required this.obstacles,
    this.neighborhoods = const {},
    this.selectedNeighborhood,
    this.markers = const [],
  }) : super(repaint: view);

  /// Etiketlerin kaçınacağı dikdörtgenler (düğme, atıf).
  final List<Rect> obstacles;
  final Map<String, NeighborhoodGeometry> neighborhoods;
  final NeighborhoodRef? selectedNeighborhood;
  final List<MapMarker> markers;

  final DistrictGeometry geometry;
  final MapFit fit;
  final TransformationController view;
  final Map<String, String> names;
  final Map<String, DistrictMapState> states;
  final Set<String> suggested;
  final _LabelCache cache;

  int _rank(String id) => switch (states[id]) {
    DistrictMapState.selected => 0,
    _ when suggested.contains(id) => 1,
    DistrictMapState.owned => 2,
    _ => 3, // num-ok
  };

  @override
  void paint(Canvas canvas, Size size) {
    final m = view.value;
    final ppu = fit.scale * m.getMaxScaleOnAxis();
    final screen = Offset.zero & size;
    const star = DistrictMapSizes.star;
    final pos = <String, Offset>{};
    final kinds = <String, _LabelKind>{};
    final texts = <String, String>{...names};
    final candidates = <LabelCandidate>[];
    final markerRows = _markerRows(m, screen);
    final ids = names.keys.toList()
      ..sort((a, b) {
        final r = _rank(a).compareTo(_rank(b));
        return r != 0
            ? r
            : (geometry.areas[b] ?? 0).compareTo(geometry.areas[a] ?? 0);
      });
    for (final id in ids) {
      final shape = geometry.map.shapes[id]!;
      final p = MatrixUtils.transformPoint(m, fit.toBox(shape.label));
      pos[id] = p;
      final state = states[id];
      final always = state == DistrictMapState.selected;
      final visible = districtLabelVisible(
        area: geometry.areas[id] ?? 0,
        pxPerUnit: ppu,
        always: always || suggested.contains(id),
      );
      if (!visible || !screen.contains(p)) continue;
      final kind = switch (state) {
        DistrictMapState.selected => _LabelKind.selected,
        DistrictMapState.dimmed => _LabelKind.dim,
        _ => _LabelKind.normal,
      };
      kinds[id] = kind;
      final tp = cache.fill(names[id]!, kind);
      final extra = suggested.contains(id)
          ? star * 2 + DistrictMapSizes.labelGap
          : 0.0;
      final w = tp.width + extra + DistrictMapSizes.labelPadH * 2;
      final h = tp.height + DistrictMapSizes.labelPadV * 2;
      candidates.add((
        id: id,
        rect: Rect.fromCenter(center: p, width: w, height: h),
        always: always,
      ));
    }
    _hoodCandidates(m, ppu, screen, kinds, texts, candidates);
    final rects = placeLabels(
      candidates,
      obstacles: [...obstacles, ...markerRows.map((r) => r.rect)],
      bounds: screen.deflate(DistrictMapSizes.labelGap),
    );
    final placed = rects.keys.toSet();

    for (final id in placed) {
      final r = rects[id]!;
      final kind = kinds[id]!;
      final fill = cache.fill(texts[id]!, kind);
      var x = r.left + DistrictMapSizes.labelPadH;
      if (kind == _LabelKind.selected) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            r,
            const Radius.circular(DistrictMapSizes.labelRadius),
          ),
          Paint()..color = DistrictMapColors.selected,
        );
      }
      if (suggested.contains(id)) {
        _star(canvas, Offset(x + star, r.center.dy));
        x += star * 2 + DistrictMapSizes.labelGap;
      }
      final o = Offset(x, r.center.dy - fill.height / 2);
      if (kind != _LabelKind.selected) {
        cache.halo(texts[id]!, kind).paint(canvas, o);
      }
      fill.paint(canvas, o);
    }
    for (final row in markerRows) {
      _paintMarkers(canvas, row);
    }
    // Etiketi sığmayan önerilen ilçe: yalnızca yıldız.
    for (final id in suggested) {
      final p = pos[id];
      if (p != null && !placed.contains(id) && screen.contains(p)) {
        _star(canvas, p);
      }
    }
  }

  /// Mahalle adayları (en düşük öncelik); seçili mahalle her zaman.
  void _hoodCandidates(
    Matrix4 m,
    double ppu,
    Rect screen,
    Map<String, _LabelKind> kinds,
    Map<String, String> texts,
    List<LabelCandidate> out,
  ) {
    if (!neighborhoodLayerVisible(ppu)) return;
    final sel = selectedNeighborhood;
    final hood = <LabelCandidate>[];
    for (final MapEntry(key: did, value: g) in neighborhoods.entries) {
      for (final shape in g.shapes) {
        final selected = sel?.districtId == did && sel?.name == shape.name;
        if (!selected &&
            !neighborhoodLabelVisible(
              area: g.areas[shape.name] ?? 0,
              pxPerUnit: ppu,
            )) {
          continue;
        }
        final p = MatrixUtils.transformPoint(m, fit.toBox(shape.label));
        if (!screen.contains(p)) continue;
        final id = '$did/${shape.name}';
        final kind = selected ? _LabelKind.selected : _LabelKind.hood;
        kinds[id] = kind;
        texts[id] = shape.name;
        final tp = cache.fill(shape.name, kind);
        final c = (
          id: id,
          rect: Rect.fromCenter(
            center: p,
            width: tp.width + DistrictMapSizes.labelPadH * 2,
            height: tp.height + DistrictMapSizes.labelPadV * 2,
          ),
          always: selected,
        );
        selected ? out.insert(0, c) : hood.add(c);
      }
    }
    hood.sort((a, b) => (b.rect.width).compareTo(a.rect.width));
    out.addAll(hood);
  }

  /// İşaretler: aynı noktadaki türler yan yana, noktanın hemen üstünde.
  List<({Rect rect, List<MapMarkerKind> kinds})> _markerRows(
    Matrix4 m,
    Rect screen,
  ) {
    if (markers.isEmpty) return const [];
    final groups = <String, ({MapPoint at, Set<MapMarkerKind> kinds})>{};
    for (final mk in markers) {
      final shape = geometry.map.shapes[mk.districtId];
      if (shape == null) continue;
      final hood = mk.neighborhood == null
          ? null
          : neighborhoods[mk.districtId]?.byName(mk.neighborhood!);
      final key = hood == null
          ? mk.districtId
          : '${mk.districtId}/${hood.name}';
      final g = groups[key] ??= (at: hood?.label ?? shape.label, kinds: {});
      g.kinds.add(mk.kind);
    }
    const r = DistrictMapSizes.marker;
    const step = r * 2 + DistrictMapSizes.markerGap;
    return [
      for (final g in groups.values)
        if (MatrixUtils.transformPoint(m, fit.toBox(g.at)) case final p
            when screen.contains(p))
          (
            rect: Rect.fromCenter(
              center: p.translate(0, -(r + DistrictMapSizes.markerLift)),
              width: step * g.kinds.length - DistrictMapSizes.markerGap,
              height: r * 2,
            ),
            kinds: g.kinds.toList()..sort((a, b) => a.index - b.index),
          ),
    ];
  }

  void _paintMarkers(
    Canvas canvas,
    ({Rect rect, List<MapMarkerKind> kinds}) row,
  ) {
    const r = DistrictMapSizes.marker;
    const step = r * 2 + DistrictMapSizes.markerGap;
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = DistrictMapSizes.markerEdge
      ..color = DistrictMapColors.markerEdge;
    for (var i = 0; i < row.kinds.length; i++) {
      final k = row.kinds[i];
      final c = Offset(row.rect.left + r + step * i, row.rect.center.dy);
      canvas
        ..drawCircle(c, r, Paint()..color = mapMarkerColor(k))
        ..drawCircle(c, r, edge);
      final g = cache.glyph(mapMarkerIcon(k));
      g.paint(canvas, c - Offset(g.width / 2, g.height / 2));
    }
  }

  void _star(Canvas canvas, Offset c) {
    final path = Path();
    const r = DistrictMapSizes.star;
    const inner = r * DistrictMapSizes.starInner;
    const points = 5; // num-ok
    for (var i = 0; i < points * 2; i++) {
      final a = -math.pi / 2 + i * math.pi / points;
      final rr = i.isEven ? r : inner;
      final p = c + Offset(math.cos(a), math.sin(a)) * rr;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = DistrictMapSizes.labelHalo
          ..strokeJoin = StrokeJoin.round
          ..color = DistrictMapColors.starEdge,
      )
      ..drawPath(path, Paint()..color = DistrictMapColors.star);
  }

  @override
  bool shouldRepaint(_LabelPainter old) =>
      old.geometry != geometry ||
      old.fit != fit ||
      old.view != view ||
      !mapEquals(old.names, names) ||
      !mapEquals(old.states, states) ||
      !setEquals(old.suggested, suggested) ||
      !listEquals(old.obstacles, obstacles) ||
      !mapEquals(old.neighborhoods, neighborhoods) ||
      old.selectedNeighborhood != selectedNeighborhood ||
      !listEquals(old.markers, markers);
}

/// Son dokunulan ilçenin bilgisi (haritanın sol üstü).
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.district, required this.owned});

  final District district;
  final bool owned;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      constraints: const BoxConstraints(
        maxWidth: DistrictMapSizes.infoMaxWidth,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: DistrictMapSizes.chipPadH,
        vertical: DistrictMapSizes.chipPadV,
      ),
      decoration: BoxDecoration(
        color: DistrictMapColors.overlay,
        borderRadius: BorderRadius.circular(DistrictMapSizes.radius),
        border: Border.all(
          color: AppColors.divider,
          width: AppSizes.cardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            district.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: displayStyle(AppSizes.bodyText),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: DistrictMeta(district: district),
          ),
          if (owned)
            Text(
              AppLocalizations.of(context).uiBranchOwned,
              maxLines: 1,
              style: bodyStyle(
                AppSizes.captionText,
                color: DistrictMapColors.ownedBorder,
              ),
            ),
        ],
      ),
    ),
  );
}

class _MapChip extends ConsumerWidget {
  const _MapChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        ref.read(feedbackProvider).buttonTap();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: DistrictMapSizes.chipPadH,
          vertical: DistrictMapSizes.chipPadV,
        ),
        decoration: BoxDecoration(
          color: DistrictMapColors.overlay,
          borderRadius: BorderRadius.circular(DistrictMapSizes.radius),
          border: Border.all(
            color: AppColors.divider,
            width: AppSizes.cardBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: DistrictMapSizes.chipIcon, color: AppColors.text),
            const SizedBox(width: DistrictMapSizes.chipGap),
            Text(
              label,
              maxLines: 1,
              style: displayStyle(DistrictMapSizes.chipText),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Fiyat (₺₺), baskın zemin noktası ve dar sokak simgesi.
class DistrictMeta extends StatelessWidget {
  const DistrictMeta({super.key, required this.district, this.color});

  final District district;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = color ?? AppColors.steel;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          districtPriceText(l, district),
          maxLines: 1,
          style: displayStyle(AppSizes.districtMeta, color: c),
        ),
        const SizedBox(width: AppSizes.gapTiny),
        Container(
          width: AppSizes.districtSoilDot,
          height: AppSizes.districtSoilDot,
          decoration: BoxDecoration(
            color: soilColor(dominantSoil(district)),
            shape: BoxShape.circle,
            border: Border.all(color: c, width: AppSizes.cardBorder / 2),
          ),
        ),
        if (district.narrowStreets) ...[
          const SizedBox(width: AppSizes.gapTiny),
          Icon(narrowStreetIcon, size: AppSizes.districtIcon, color: c),
        ],
      ],
    );
  }
}

const narrowStreetIcon = Icons.compare_arrows_rounded;

/// Simge açıklaması: fiyat, zemin renkleri, dar sokak.
class DistrictLegend extends StatelessWidget {
  const DistrictLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final style = bodyStyle(AppSizes.captionText, color: AppColors.steel);
    Widget item(Widget mark, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: AppSizes.gapTiny),
        Text(text, maxLines: 1, style: style),
      ],
    );
    return ExcludeSemantics(
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: AppSizes.gapMedium,
        runSpacing: AppSizes.cardBorder,
        children: [
          item(
            Text(
              l.uiDistrictPriceTier3,
              style: displayStyle(AppSizes.captionText, color: AppColors.text),
            ),
            l.uiDistrictPriceLegend,
          ),
          item(
            const Icon(
              narrowStreetIcon,
              size: AppSizes.districtIcon,
              color: AppColors.text,
            ),
            l.uiDistrictNarrowLegend,
          ),
          for (final s in SoilType.values)
            item(
              Container(
                width: AppSizes.districtSoilDot,
                height: AppSizes.districtSoilDot,
                decoration: BoxDecoration(
                  color: soilColor(s),
                  shape: BoxShape.circle,
                ),
              ),
              soilName(l, s),
            ),
        ],
      ),
    );
  }
}
