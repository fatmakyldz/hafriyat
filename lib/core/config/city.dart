// Ajan 0 — dondurulmuş sözleşme (Aşama 6). assets/config/istanbul.json okuyucusu.
// İlçe ve mahalle adları özel addır (TR/EN aynı) ve veri dosyasında durur; ARB'ye girmez.
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/enums.dart';

class District {
  District(Map<String, dynamic> j)
    : id = j['id'] as String,
      name = j['name'] as String,
      side = j['side'] as String,
      priceMult = (j['priceMult'] as num).toDouble(),
      soilWeights = {
        for (final s in SoilType.values)
          s: ((j['soil'] as Map)[s.name] as num).toDouble(),
      },
      dumpKm = (j['dumpKm'] as num).toDouble(),
      narrowStreets = j['narrowStreets'] as bool,
      neighborhoods = (j['neighborhoods'] as List).cast<String>();

  final String id;
  final String name;

  /// 'avrupa' | 'anadolu'
  final String side;
  final double priceMult;
  final Map<SoilType, double> soilWeights;

  /// Döküm sahasına ortalama uzaklık (km).
  final double dumpKm;

  /// Dar sokak: tır giremez (Economy.pickVehiclesFor tırı seçmez).
  final bool narrowStreets;
  final List<String> neighborhoods;
}

class CityConfig {
  CityConfig(Map<String, dynamic> json)
    : districts = [
        for (final d in json['districts'] as List)
          District((d as Map).cast<String, dynamic>()),
      ];

  static const assetPath = 'assets/config/istanbul.json';

  static Future<CityConfig> load() async =>
      CityConfig.fromJsonString(await rootBundle.loadString(assetPath));

  factory CityConfig.fromJsonString(String source) =>
      CityConfig((jsonDecode(source) as Map).cast<String, dynamic>());

  final List<District> districts;

  District? byId(String id) => districts.where((d) => d.id == id).firstOrNull;
}
