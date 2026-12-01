// Ajan 6 — kabuk yuvalarına giren gelir/bağlılık parçaları (Aşama 3).
// Liste adları sabit, lib/app bağlar.
import 'package:material_ui/material_ui.dart';

import 'widgets/achievement_toast.dart';
import 'widgets/meta_lifecycle.dart';
import 'widgets/offline_overlay.dart';
import 'widgets/top_actions.dart';

/// Üst şerit eylem simgeleri (çark, görevler, başarımlar, dükkân).
final List<WidgetBuilder> metaTopActions = [
  (_) => const WheelTopAction(),
  (_) => const MissionsTopAction(),
  (_) => const AchievementsTopAction(),
  (_) => const ShopTopAction(),
];

/// Kabuk üstü katmanlar: servis başlatma + gün değişimi + başarım denetimi (görünmez),
/// "Başarım açıldı" bildirimi, "Sen yokken" özeti.
final List<WidgetBuilder> metaOverlays = [
  (_) => const MetaLifecycle(),
  (_) => const AchievementToastOverlay(),
  (_) => const OfflineReportOverlay(),
];
