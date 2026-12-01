// Ajan 5 — ilçe haritasının geometrisi: Path'ler (bir kez kurulur), alanlar, dokunma
// (point-in-polygon), komşuluk ve etiket görünürlüğü. Saf hesap; widget'tan bağımsız test edilir.
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import 'district_map_tokens.dart';

/// Çift-tek kuralıyla nokta halkanın içinde mi (ışın atma).
bool ringContains(List<MapPoint> ring, double x, double y) {
  var inside = false;
  for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
    final a = ring[i];
    final b = ring[j];
    if ((a.y > y) != (b.y > y) &&
        x < (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x) {
      inside = !inside;
    }
  }
  return inside;
}

double ringArea(List<MapPoint> ring) {
  var s = 0.0;
  for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
    s += ring[j].x * ring[i].y - ring[i].x * ring[j].y;
  }
  return s.abs() / 2;
}

/// Etiketin çizilip çizilmeyeceği: ilçenin ekrandaki alanı eşiğin üstündeyse ya da
/// [always] (seçili / önerilen) ise. [pxPerUnit]: bir harita biriminin ekran pikseli.
bool districtLabelVisible({
  required double area,
  required double pxPerUnit,
  bool always = false,
}) => always || area * pxPerUnit * pxPerUnit >= DistrictMapSizes.labelMinAreaPx;

/// Etiket adayı: [rect] ekran dikdörtgeni; [always] ise çakışsa da çizilir.
typedef LabelCandidate = ({String id, Rect rect, bool always});

/// Öncelik sırasıyla verilen adaylardan çakışmayanları yerleştirir; dönüş: id → son
/// dikdörtgen. [always] olanlar her zaman yerleşir (birbirine binerse dikeyde kaydırılır)
/// ve sonrakilerin yerini kapatır. [obstacles] (düğmeler vb.) ile [bounds] dışı elenir.
Map<String, Rect> placeLabels(
  List<LabelCandidate> candidates, {
  List<Rect> obstacles = const [],
  Rect? bounds,
}) {
  final taken = <Rect>[];
  final out = <String, Rect>{};
  bool free(Rect r) =>
      !taken.any((t) => t.overlaps(r)) &&
      !obstacles.any((o) => o.overlaps(r)) &&
      (bounds == null ||
          (bounds.contains(r.topLeft) && bounds.contains(r.bottomRight)));
  for (final c in candidates.where((c) => c.always)) {
    final h = c.rect.height;
    var r = c.rect;
    for (final dy in [0.0, h, -h, h * 2, -h * 2]) {
      final t = c.rect.shift(Offset(0, dy));
      if (!taken.any((x) => x.overlaps(t))) {
        r = t;
        break;
      }
    }
    taken.add(r);
    out[c.id] = r;
  }
  for (final c in candidates.where((c) => !c.always)) {
    if (!free(c.rect)) continue;
    taken.add(c.rect);
    out[c.id] = c.rect;
  }
  return out;
}

/// [CityMap] başına bir kez kurulan geometri.
class DistrictGeometry {
  DistrictGeometry._(this.map) {
    for (final s in map.shapes.values) {
      final path = Path()..fillType = PathFillType.evenOdd;
      var area = 0.0;
      var minX = double.infinity, minY = double.infinity;
      var maxX = -double.infinity, maxY = -double.infinity;
      for (final ring in s.rings) {
        if (ring.isEmpty) continue;
        path.moveTo(ring.first.x, ring.first.y);
        for (final p in ring.skip(1)) {
          path.lineTo(p.x, p.y);
        }
        path.close();
        area += ringArea(ring);
        for (final p in ring) {
          if (p.x < minX) minX = p.x;
          if (p.y < minY) minY = p.y;
          if (p.x > maxX) maxX = p.x;
          if (p.y > maxY) maxY = p.y;
        }
      }
      paths[s.id] = path;
      areas[s.id] = area;
      bounds[s.id] = Rect.fromLTRB(minX, minY, maxX, maxY);
    }
  }

  static final _cache = Expando<DistrictGeometry>();

  factory DistrictGeometry.of(CityMap map) =>
      _cache[map] ??= DistrictGeometry._(map);

  final CityMap map;
  final paths = <String, Path>{};
  final areas = <String, double>{};
  final bounds = <String, Rect>{};
  Map<String, Set<String>>? _adjacent;
  Map<String, int>? _tones;

  Size get size => Size(1, map.aspect);

  /// Noktayı içeren ilçe (yoksa null).
  String? hitTest(MapPoint p) {
    for (final s in map.shapes.values) {
      final b = bounds[s.id];
      if (b == null || !b.contains(Offset(p.x, p.y))) continue;
      var inside = false;
      for (final ring in s.rings) {
        if (ringContains(ring, p.x, p.y)) inside = !inside;
      }
      if (inside) return s.id;
    }
    return null;
  }

  /// Sınırı paylaşan (noktaları çok yakın) ilçeler.
  bool adjacent(String a, String b) =>
      (_adjacent ??= _buildAdjacency())[a]?.contains(b) ?? false;

  /// Komşuları farklı tonda olacak şekilde açgözlü boyama: 0..[count]-1.
  int tone(String id, int count) {
    final tones = _tones ??= () {
      final adj = _adjacent ??= _buildAdjacency();
      final ids = adj.keys.toList()
        ..sort((a, b) => adj[b]!.length.compareTo(adj[a]!.length));
      final out = <String, int>{};
      for (final id in ids) {
        final used = {for (final n in adj[id]!) ?out[n]};
        var t = 0;
        while (used.contains(t) && t < count - 1) {
          t++;
        }
        out[id] = t;
      }
      return out;
    }();
    return (tones[id] ?? 0) % count;
  }

  Map<String, Set<String>> _buildAdjacency() {
    const eps = DistrictSuggestion.adjacencyEps;
    const eps2 = eps * eps;
    final ids = map.shapes.keys.toList();
    final out = {for (final id in ids) id: <String>{}};
    for (var i = 0; i < ids.length; i++) {
      for (var j = i + 1; j < ids.length; j++) {
        final a = ids[i], b = ids[j];
        if (!bounds[a]!.inflate(eps).overlaps(bounds[b]!)) continue;
        final pb = [for (final r in map.shapes[b]!.rings) ...r];
        var near = false;
        outer:
        for (final r in map.shapes[a]!.rings) {
          for (final p in r) {
            for (final q in pb) {
              final dx = p.x - q.x, dy = p.y - q.y;
              if (dx * dx + dy * dy <= eps2) {
                near = true;
                break outer;
              }
            }
          }
        }
        if (near) {
          out[a]!.add(b);
          out[b]!.add(a);
        }
      }
    }
    return out;
  }
}

/// Bir ilçenin mahalle sınırları için bir kez kurulan geometri (Aşama 8).
/// Mahalleler ilçe haritasıyla aynı normalize düzlemdedir.
class NeighborhoodGeometry {
  NeighborhoodGeometry._(this.shapes) {
    for (final s in shapes) {
      final path = Path()..fillType = PathFillType.evenOdd;
      var area = 0.0;
      var minX = double.infinity, minY = double.infinity;
      var maxX = -double.infinity, maxY = -double.infinity;
      for (final ring in s.rings) {
        if (ring.isEmpty) continue;
        path.moveTo(ring.first.x, ring.first.y);
        for (final p in ring.skip(1)) {
          path.lineTo(p.x, p.y);
        }
        path.close();
        area += ringArea(ring);
        for (final p in ring) {
          if (p.x < minX) minX = p.x;
          if (p.y < minY) minY = p.y;
          if (p.x > maxX) maxX = p.x;
          if (p.y > maxY) maxY = p.y;
        }
      }
      paths[s.name] = path;
      areas[s.name] = area;
      if (minX.isFinite) bounds[s.name] = Rect.fromLTRB(minX, minY, maxX, maxY);
    }
  }

  static final _cache = Expando<NeighborhoodGeometry>();

  /// Aynı liste nesnesi için önbellekten döner (sağlayıcı değeri kalıcıdır).
  factory NeighborhoodGeometry.of(List<NeighborhoodShape> shapes) =>
      _cache[shapes] ??= NeighborhoodGeometry._(shapes);

  final List<NeighborhoodShape> shapes;
  final paths = <String, Path>{};
  final areas = <String, double>{};
  final bounds = <String, Rect>{};

  bool get isEmpty => shapes.isEmpty;

  NeighborhoodShape? byName(String name) =>
      shapes.where((s) => s.name == name).firstOrNull;

  /// Noktayı içeren mahalle adı (yoksa null).
  String? hitTest(MapPoint p) {
    for (final s in shapes) {
      final b = bounds[s.name];
      if (b == null || !b.contains(Offset(p.x, p.y))) continue;
      var inside = false;
      for (final ring in s.rings) {
        if (ringContains(ring, p.x, p.y)) inside = !inside;
      }
      if (inside) return s.name;
    }
    return null;
  }
}

/// Mahalle katmanı bu yakınlaştırmada mı (bir harita biriminin ekran pikseli).
bool neighborhoodLayerVisible(double pxPerUnit) =>
    pxPerUnit >= DistrictMapSizes.neighborhoodMinPxPerUnit;

/// Mahalle adı bu yakınlaştırmada çizilir mi.
bool neighborhoodLabelVisible({
  required double area,
  required double pxPerUnit,
}) =>
    neighborhoodLayerVisible(pxPerUnit) &&
    area * pxPerUnit * pxPerUnit >= DistrictMapSizes.neighborhoodLabelMinAreaPx;
