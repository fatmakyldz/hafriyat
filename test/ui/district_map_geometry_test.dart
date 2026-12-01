// Ajan 5 — ilçe haritası geometrisi: point-in-polygon, etiket görünürlüğü ve yerleşimi.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/ui/district/district_map.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final map = CityMap.fromJsonString(
    File(CityMap.assetPath).readAsStringSync(),
  );
  final city = CityConfig.fromJsonString(
    File(CityConfig.assetPath).readAsStringSync(),
  );
  final geo = DistrictGeometry.of(map);

  test('ringContains: kare içi / dışı', () {
    const ring = [
      (x: 0.0, y: 0.0),
      (x: 1.0, y: 0.0),
      (x: 1.0, y: 1.0),
      (x: 0.0, y: 1.0),
    ];
    expect(ringContains(ring, 0.5, 0.5), isTrue);
    expect(ringContains(ring, 1.5, 0.5), isFalse);
    expect(ringArea(ring), closeTo(1, 1e-9));
  });

  test('her ilçenin haritası var ve etiket noktası kendi ilçesine düşer', () {
    for (final d in city.districts) {
      expect(map.shapes, contains(d.id), reason: d.id);
    }
    for (final s in map.shapes.values) {
      if (s.id == 'adalar') continue; // etiket adalar arası denizde olabilir
      expect(geo.hitTest(s.label), s.id, reason: s.id);
    }
  });

  test('denizde ilçe yok', () {
    expect(geo.hitTest((x: 0.5, y: 0.02)), isNull); // Karadeniz
    expect(geo.hitTest((x: 0.45, y: 0.48)), isNull); // Marmara
  });

  test('etiket görünürlüğü: küçük ilçe yakınlaşınca, seçili her zaman', () {
    final area = geo.areas['beyoglu']!;
    expect(districtLabelVisible(area: area, pxPerUnit: 400), isFalse);
    expect(districtLabelVisible(area: area, pxPerUnit: 4000), isTrue);
    expect(
      districtLabelVisible(area: area, pxPerUnit: 400, always: true),
      isTrue,
    );
  });

  test('placeLabels: çakışan düşer, seçili kaydırılarak kalır', () {
    const a = Rect.fromLTWH(0, 0, 40, 10);
    const b = Rect.fromLTWH(10, 2, 40, 10);
    final placed = placeLabels([
      (id: 'a', rect: a, always: false),
      (id: 'b', rect: b, always: false),
    ]);
    expect(placed.keys, ['a']);
    final both = placeLabels([
      (id: 'a', rect: a, always: true),
      (id: 'b', rect: b, always: true),
    ]);
    expect(both.keys, containsAll(['a', 'b']));
    expect(both['a']!.overlaps(both['b']!), isFalse);
    expect(
      placeLabels([(id: 'a', rect: a, always: false)], obstacles: [b]),
      isEmpty,
    );
  });

  test('önerilen üçlü haritada komşu ve aynı yakada', () {
    final ids = suggestedDistricts(city.districts, 3, geometry: geo);
    expect(ids, hasLength(3));
    for (final x in ids) {
      for (final y in ids) {
        if (x != y) expect(geo.adjacent(x, y), isTrue, reason: '$x-$y');
      }
    }
  });
}
