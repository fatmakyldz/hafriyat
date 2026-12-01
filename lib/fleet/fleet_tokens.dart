// Ajan 4 — Filo / İş Gücü / yan işler ekranlarının görsel ölçüleri (oyun dengesi değildir).
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';

abstract final class FleetTokens {
  static const sectionTitleText = 18.0;
  static const cardTitleText = 18.0;
  static const panelTitleText = 24.0;
  static const valueText = 18.0;
  static const smallText = 13.0;
  static const cardIcon = 32.0;
  static const panelIcon = 44.0;
  static const starIcon = 16.0;
  static const panelStarIcon = 22.0;
  static const badgeRadius = 6.0;
  static const badgePadH = 8.0;
  static const badgePadV = 2.0;
  static const badgeText = 12.0;
  static const levelPipWidth = 14.0;
  static const levelPipHeight = 6.0;
  static const levelPipGap = 3.0;
  static const managerCardWidth = 170.0;
  static const managerCardHeight = 132.0;
  static const sideButtonWidth = 200.0;

  /// Araç sprite'ı (yandan, oranları farklı → BoxFit.contain) liste kartında.
  static const vehicleSpriteWidth = 72.0;
  static const vehicleSpriteHeight = 40.0;

  /// Sağ panel başındaki araç / yönetici görseli yüksekliği.
  static const panelSpriteHeight = 64.0;

  /// Yönetici kartındaki portre kenarı.
  static const managerPortrait = 48.0;

  /// Personeli olmayan aracın sprite'ı soluk çizilir.
  static const idleSpriteOpacity = 0.55;

  /// Sağ panel kaydırma alanının altındaki solma şeridi.
  static const panelFadeHeight = 24.0;

  /// Saniye → saat dönüşümü (çevrimdışı tavanı metni).
  static const secPerHour = 3600;

  /// Saniye → dakika dönüşümü (süre metni).
  static const secPerMin = 60;

  /// Kesir → yüzde gösterimi.
  static const percent = 100;
}

/// Filo / İş Gücü sprite dosyaları (Ajan 5, assets/sprites/). Tek eşleme tablosu.
abstract final class FleetSprites {
  static const prefix = 'assets/sprites/';

  static const vehicles = <VehicleType, String>{
    VehicleType.truck: 'truck',
    VehicleType.tir: 'tir',
    VehicleType.excavator20: 'excavator_20',
    VehicleType.excavator30: 'excavator_30',
    VehicleType.excavator50: 'excavator_50',
    VehicleType.loader: 'loader',
    VehicleType.dozer: 'dozer',
  };

  static const managers = <ManagerType, String>{
    ManagerType.siteChief: 'manager_site_chief',
    ManagerType.accountant: 'manager_accountant',
    ManagerType.tenderExpert: 'manager_tender_expert',
    ManagerType.logisticsChief: 'manager_logistics_chief',
  };

  static String vehicle(VehicleType type) => '$prefix${vehicles[type]}.png';
  static String manager(ManagerType type) => '$prefix${managers[type]}.png';
}

/// Araç türü simgeleri (sprite yoksa yedek).
IconData fleetVehicleIcon(String role) => switch (role) {
  'haul' => Icons.local_shipping,
  'dig' => Icons.construction,
  'load' => Icons.agriculture,
  _ => Icons.precision_manufacturing,
};
