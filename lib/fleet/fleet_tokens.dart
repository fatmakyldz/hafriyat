// Ajan 4 — Filo / İş Gücü / yan işler ekranlarının görsel ölçüleri (oyun dengesi değildir).
import 'package:material_ui/material_ui.dart';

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

  /// Saniye → saat dönüşümü (çevrimdışı tavanı metni).
  static const secPerHour = 3600;

  /// Saniye → dakika dönüşümü (süre metni).
  static const secPerMin = 60;

  /// Kesir → yüzde gösterimi.
  static const percent = 100;
}

/// Araç türü simgeleri (sprite gelene kadar).
IconData fleetVehicleIcon(String role) => switch (role) {
  'haul' => Icons.local_shipping,
  'dig' => Icons.construction,
  'load' => Icons.agriculture,
  _ => Icons.precision_manufacturing,
};
