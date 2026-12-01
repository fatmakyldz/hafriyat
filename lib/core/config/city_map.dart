// Ajan 0 — dondurulmuş sözleşme (Aşama 7 eki). assets/config/istanbul_map.json okuyucusu.
// İlçe sınırları © OpenStreetMap katkıcıları, ODbL 1.0; tool/map/build_map.py ile sadeleştirilir.
// Koordinatlar normalize: x 0..1 (batı→doğu), y 0..aspect (kuzey→güney); en/boy oranı korunur.
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

typedef MapPoint = ({double x, double y});

class DistrictShape {
  DistrictShape(this.id, Map<String, dynamic> j)
    : rings = [
        for (final r in j['rings'] as List)
          [
            for (final p in r as List)
              (
                x: ((p as List)[0] as num).toDouble(),
                y: (p[1] as num).toDouble(),
              ),
          ],
      ],
      label = (
        x: ((j['label'] as List)[0] as num).toDouble(),
        y: ((j['label'] as List)[1] as num).toDouble(),
      );

  /// istanbul.json → districts[].id ile aynı.
  final String id;

  /// Dış halkalar (adalar gibi birden çok parça olabilir).
  final List<List<MapPoint>> rings;

  /// Ad etiketi için en büyük parçanın ağırlık merkezi.
  final MapPoint label;
}

class CityMap {
  CityMap(Map<String, dynamic> json)
    : aspect = (json['aspect'] as num).toDouble(),
      shapes = {
        for (final e in (json['districts'] as Map).entries)
          e.key as String: DistrictShape(
            e.key as String,
            (e.value as Map).cast<String, dynamic>(),
          ),
      };

  static const assetPath = 'assets/config/istanbul_map.json';

  static Future<CityMap> load() async =>
      CityMap.fromJsonString(await rootBundle.loadString(assetPath));

  factory CityMap.fromJsonString(String source) =>
      CityMap((jsonDecode(source) as Map).cast<String, dynamic>());

  /// Yükseklik / genişlik.
  final double aspect;
  final Map<String, DistrictShape> shapes;
}

/// Bir ilçenin mahalle sınırları (Aşama 8). `assets/config/mahalle/<ilçe>.json`;
/// ilçe haritasıyla AYNI normalize koordinat düzlemindedir (üst üste çizilir).
class NeighborhoodShape {
  NeighborhoodShape(this.name, Map<String, dynamic> j)
    : rings = [
        for (final r in j['rings'] as List)
          [
            for (final p in r as List)
              (
                x: ((p as List)[0] as num).toDouble(),
                y: (p[1] as num).toDouble(),
              ),
          ],
      ],
      label = (
        x: ((j['label'] as List)[0] as num).toDouble(),
        y: ((j['label'] as List)[1] as num).toDouble(),
      );

  /// Mahalle adı (OSM; "Mahallesi" eki atılmış). istanbul.json neighborhoods ile aynı.
  final String name;
  final List<List<MapPoint>> rings;
  final MapPoint label;
}

abstract final class NeighborhoodMaps {
  static String assetPath(String districtId) =>
      'assets/config/mahalle/$districtId.json';

  static List<NeighborhoodShape> fromJsonString(String source) => [
    for (final e
        in ((jsonDecode(source) as Map)['neighborhoods'] as Map).entries)
      NeighborhoodShape(
        e.key as String,
        (e.value as Map).cast<String, dynamic>(),
      ),
  ];

  /// İlçenin mahalleleri; dosya yoksa boş liste.
  static Future<List<NeighborhoodShape>> load(String districtId) async {
    try {
      return fromJsonString(await rootBundle.loadString(assetPath(districtId)));
    } on Object {
      return const [];
    }
  }
}
