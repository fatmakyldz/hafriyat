// Ajan 4 — Filo / İş Gücü / yan işler ekranlarının görsel ölçüleri (oyun dengesi değildir).
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';

abstract final class FleetTokens {
  // Telefon (844×390 pt) yoğunluğu: başlık ≤ 18, gövde 12–13, etiket 11.
  static const sectionTitleText = 15.0;
  static const cardTitleText = 14.0;
  static const panelTitleText = 18.0;
  static const valueText = 14.0;
  static const smallText = 13.0;

  /// Kart / panel açıklama ve durum satırı.
  static const bodyText = 12.0;

  /// Bilgi satırı etiketi, rozet, ikincil düğme.
  static const labelText = 11.0;
  static const cardIcon = 24.0;
  static const panelIcon = 36.0;
  static const starIcon = 13.0;
  static const panelStarIcon = 16.0;
  static const badgeRadius = 6.0;
  static const badgePadH = 6.0;
  static const badgePadV = 1.0;
  static const badgeText = 11.0;
  static const levelPipWidth = 10.0;
  static const levelPipHeight = 5.0;
  static const levelPipGap = 2.0;
  static const managerCardWidth = 168.0;
  static const managerCardHeight = 60.0;
  static const sideButtonWidth = 180.0;

  /// Liste kartlarının iç boşluğu ve en küçük satır yüksekliği.
  static const cardPadH = 10.0;
  static const cardPadV = 6.0;
  static const cardMinHeight = 36.0;

  /// Bilgi satırları arası boşluk.
  static const rowGap = 4.0;

  /// İkincil (reklam) düğmesi.
  static const secondaryButtonHeight = 32.0;
  static const secondaryButtonIcon = 14.0;
  static const secondaryButtonRadius = 8.0;

  /// Aday geri sayımının güncellenme aralığı.
  static const countdownTick = Duration(seconds: 1);

  /// Araç sprite'ı (yandan, oranları farklı → BoxFit.contain) liste kartında.
  static const vehicleSpriteWidth = 52.0;
  static const vehicleSpriteHeight = 28.0;

  /// Sağ panel başındaki araç / yönetici görseli yüksekliği.
  static const panelSpriteHeight = 48.0;

  /// Yönetici kartındaki portre kenarı.
  static const managerPortrait = 36.0;

  /// Personeli olmayan aracın sprite'ı soluk çizilir.
  static const idleSpriteOpacity = 0.55;

  /// Sağ panel kaydırma alanının altındaki solma şeridi.
  static const panelFadeHeight = 16.0;

  /// Saniye → saat dönüşümü (çevrimdışı tavanı metni).
  static const secPerHour = 3600;

  /// Saniye → dakika dönüşümü (süre metni).
  static const secPerMin = 60;

  /// Kesir → yüzde gösterimi.
  static const percent = 100;

  // ── Projeler sekmesi ────────────────────────────────────────────
  /// Aşama zaman çizelgesi şeridinin yüksekliği ve dilimler arası boşluk.
  static const timelineBarHeight = 5.0;
  static const timelineGap = 3.0;

  /// Zaman çizelgesi etiketi (gövdeden küçük; altı aşama tek satıra sığar).
  static const timelineText = 11.0;

  /// Yapı türü kartı (yeni proje) en küçük yüksekliği.
  static const typeCardMinHeight = 58.0;

  /// Boş durum kartındaki simge.
  static const emptyIcon = 40.0;

  /// İlçe seçim çipi.
  static const chipHeight = 28.0;
  static const chipRadius = 14.0;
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
