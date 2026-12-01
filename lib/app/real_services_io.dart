// Ajan 0 — iOS (ve dart:io olan her platform): AdMob, App Store satın alımı, yerel bildirim.
import 'package:flutter_riverpod/misc.dart';

import '../core/core.dart';
import '../meta/services/admob_ad_service.dart';
import '../meta/services/game_center_service_impl.dart';
import '../meta/services/local_notification_service.dart';
import '../meta/services/store_purchase_service.dart';

List<Override> realServiceOverrides() => [
  adServiceProvider.overrideWith(AdMobAdService.new),
  purchaseServiceProvider.overrideWith(StorePurchaseService.new),
  notificationServiceProvider.overrideWith(LocalNotificationService.new),
  gameCenterProvider.overrideWith(GamesServicesGameCenter.new),
];
