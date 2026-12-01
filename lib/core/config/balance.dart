// Ajan 0 — dondurulmuş sözleşme. Değişiklik için docs/requests/ altına istek yaz.
//
// assets/config/balance.json dosyasının okunması. Koddaki her oyun sayısı buradan gelir.
// Çekirdeğin kullandığı bölümler tipli sınıflarla, modüllerin kendi bölümleri
// (tender, site, chanceCards, ads) genel [BalanceSection] erişimcisiyle okunur.

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/enums.dart';

/// JSON içindeki bir nesneye tipli, hata veren erişim.
/// Eksik anahtar sessizce varsayılan değere düşmez: [StateError] fırlatır.
class BalanceSection {
  BalanceSection(this.path, this.raw);

  final String path;
  final Map<String, dynamic> raw;

  dynamic _get(String key) {
    if (!raw.containsKey(key)) {
      throw StateError('balance.json: "$path.$key" yok');
    }
    return raw[key];
  }

  bool has(String key) => raw.containsKey(key);
  double d(String key) => (_get(key) as num).toDouble();
  int i(String key) => (_get(key) as num).round();
  String s(String key) => _get(key) as String;
  bool b(String key) => _get(key) as bool;
  List<double> dList(String key) =>
      (_get(key) as List).map((e) => (e as num).toDouble()).toList();
  List<int> iList(String key) =>
      (_get(key) as List).map((e) => (e as num).round()).toList();
  BalanceSection sub(String key) =>
      BalanceSection('$path.$key', (_get(key) as Map).cast<String, dynamic>());
  List<BalanceSection> subList(String key) => [
    for (final (idx, e) in (_get(key) as List).indexed)
      BalanceSection('$path.$key[$idx]', (e as Map).cast<String, dynamic>()),
  ];
  Iterable<String> get keys => raw.keys;
}

class VehicleSpec {
  VehicleSpec(this.type, BalanceSection s)
    : role = s.s('role'),
      crew = StaffRole.values.byName(s.s('crew')),
      price = s.i('price'),
      haulM3PerSec = s.d('haulM3PerSec'),
      digM3PerSec = s.d('digM3PerSec'),
      fuelPerSec = s.d('fuelPerSec'),
      rentPerSec = s.d('rentPerSec'),
      haulBoost = s.has('haulBoost') ? s.d('haulBoost') : 0,
      siteBoost = s.has('siteBoost') ? s.d('siteBoost') : 0;

  final VehicleType type;

  /// haul | dig | load | push
  final String role;
  final StaffRole crew;
  final int price;
  final double haulM3PerSec;
  final double digM3PerSec;
  final double fuelPerSec;
  final double rentPerSec;
  final double haulBoost;
  final double siteBoost;
}

class TierSpec {
  TierSpec(BalanceSection s)
    : tier = s.i('tier'),
      volumeM3 = s.d('volumeM3'),
      durationSec = s.i('durationSec'),
      unitPrice = s.d('unitPrice'),
      unlockLevel = s.i('unlockLevel'),
      minHaul = s.sub('minFleet').i('haul'),
      minDig = s.sub('minFleet').i('dig');

  final int tier;
  final double volumeM3;
  final int durationSec;
  final double unitPrice;
  final int unlockLevel;
  final int minHaul;
  final int minDig;
}

class RegionSpec {
  RegionSpec(BalanceSection s)
    : id = s.s('id'),
      priceMult = s.d('priceMult'),
      unlockRank = s.i('unlockRank');

  final String id;
  final double priceMult;
  final int unlockRank;
}

/// Tüm denge değerleri. Uygulama açılışında bir kez yüklenir, değişmez.
class BalanceConfig {
  BalanceConfig(Map<String, dynamic> json) : root = BalanceSection('', json) {
    vehicles = {
      for (final t in VehicleType.values)
        t: VehicleSpec(t, root.sub('vehicles').sub(t.name)),
    };
    tiers = [for (final s in root.subList('tiers')) TierSpec(s)];
    regions = [for (final s in root.subList('regions')) RegionSpec(s)];
  }

  static const assetPath = 'assets/config/balance.json';

  static Future<BalanceConfig> load() async =>
      BalanceConfig.fromJsonString(await rootBundle.loadString(assetPath));

  factory BalanceConfig.fromJsonString(String source) =>
      BalanceConfig((jsonDecode(source) as Map).cast<String, dynamic>());

  final BalanceSection root;
  late final Map<VehicleType, VehicleSpec> vehicles;
  late final List<TierSpec> tiers;
  late final List<RegionSpec> regions;

  int get schemaVersion => root.i('schemaVersion');

  BalanceSection get start => root.sub('start');
  BalanceSection get clock => root.sub('clock');
  BalanceSection get upgrades => root.sub('upgrades');
  BalanceSection get staff => root.sub('staff');
  BalanceSection get managers => root.sub('managers');
  BalanceSection get payment => root.sub('payment');
  BalanceSection get lease => root.sub('lease');
  BalanceSection get company => root.sub('company');
  BalanceSection get rivals => root.sub('rivals');

  /// Aşama 2 eki: yan işler (Ajan 1), müteahhitlik (Ajan 4).
  BalanceSection get sideBusinesses => root.sub('sideBusinesses');
  BalanceSection get construction => root.sub('construction');

  /// Aşama 3 eki: Ajan 6'nın bölümleri ve çevrimdışı (Ajan 1).
  BalanceSection get wheel => root.sub('wheel');
  BalanceSection get missions => root.sub('missions');
  BalanceSection get notifications => root.sub('notifications');
  BalanceSection get offline => root.sub('offline');

  /// Aşama 5 eki: holding (Ajan 1), başarımlar ve Game Center (Ajan 6).
  BalanceSection get prestige => root.sub('prestige');
  BalanceSection get perks => root.sub('perks');
  BalanceSection get achievements => root.sub('achievements');
  BalanceSection get gameCenter => root.sub('gameCenter');

  /// Aşama 6 eki: zemin, İtibar, şube (Ajan 1), doğrudan teklifler (Ajan 2).
  BalanceSection get soil => root.sub('soil');
  BalanceSection get reputation => root.sub('reputation');
  BalanceSection get branches => root.sub('branches');
  BalanceSection get offers => root.sub('offers');

  /// Aşama 7 eki (Bölüm 16): merkez, ofis/garaj, konut projeleri (Ajan 1).
  BalanceSection get dashboard => root.sub('dashboard');
  BalanceSection get office => root.sub('office');
  BalanceSection get garage => root.sub('garage');
  BalanceSection get projects => root.sub('projects');

  /// Aşama 8 eki: hafriyat keşfi (Ajan 1 / Ajan 2).
  BalanceSection get survey => root.sub('survey');

  /// Ajan 2'nin bölümü.
  BalanceSection get tender => root.sub('tender');

  /// Ajan 3'ün bölümü.
  BalanceSection get site => root.sub('site');
  BalanceSection get chanceCards => root.sub('chanceCards');

  /// Ajan 6'nın bölümü.
  BalanceSection get ads => root.sub('ads');

  TierSpec tier(int tier) => tiers.firstWhere((t) => t.tier == tier);
  RegionSpec region(String id) => regions.firstWhere((r) => r.id == id);
}
