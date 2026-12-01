// Ajan 0 — dondurulmuş sözleşme.
//
// Modüller birbirine YALNIZCA bu sağlayıcılar üzerinden erişir.
// Hepsi lib/app/overrides.dart içinde gerçek uygulamalarla değiştirilir;
// testte ProviderContainer(overrides: ...) ile sahtesi verilir.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/balance.dart';
import '../config/city.dart';
import '../config/city_map.dart';
import '../models/models.dart';
import 'ad_service.dart';
import 'economy.dart';
import 'feedback.dart';
import 'game_actions.dart';
import 'game_center_service.dart';
import 'game_clock.dart';
import 'notification_service.dart';
import 'purchase_service.dart';
import 'save_repository.dart';

Never _missing(String name) =>
    throw UnimplementedError('$name lib/app/overrides.dart içinde verilmeli');

/// Açılışta yüklenen denge değerleri.
final balanceProvider = Provider<BalanceConfig>(
  (ref) => _missing('balanceProvider'),
);

/// İstanbul ilçe/mahalle verisi (Aşama 6).
final cityProvider = Provider<CityConfig>((ref) => _missing('cityProvider'));

/// İstanbul ilçe sınırları haritası (Aşama 7 eki; ODbL).
final cityMapProvider = Provider<CityMap>((ref) => _missing('cityMapProvider'));

/// İlçenin mahalle sınırları (Aşama 8); yakınlaşınca tembel yüklenir. Testte override edilir.
final neighborhoodShapesProvider =
    FutureProvider.family<List<NeighborhoodShape>, String>(
      (ref, districtId) => NeighborhoodMaps.load(districtId),
    );

/// Uydurma işveren adları (assets/config/clients.json; Aşama 6). Ham liste.
final clientNamesProvider = Provider<List<({String name, ClientType type})>>(
  (ref) => _missing('clientNamesProvider'),
);

/// Açılışta diskten okunan kayıt. null = yeni oyun.
final initialGameStateProvider = Provider<GameState?>(
  (ref) => _missing('initialGameStateProvider'),
);

final saveRepositoryProvider = Provider<SaveRepository>(
  (ref) => _missing('saveRepositoryProvider'),
);

final clockProvider = Provider<GameClock>((ref) => const SystemGameClock());

final economyProvider = Provider<Economy>((ref) => _missing('economyProvider'));

/// Güncel oyun durumu. ref.watch ile dinlenir.
final gameStateProvider = Provider<GameState>(
  (ref) => _missing('gameStateProvider'),
);

/// Durumu değiştiren eylemler. ref.read ile çağrılır.
final gameActionsProvider = Provider<GameActions>(
  (ref) => _missing('gameActionsProvider'),
);

final adServiceProvider = Provider<AdService>(
  (ref) => _missing('adServiceProvider'),
);

final purchaseServiceProvider = Provider<PurchaseService>(
  (ref) => _missing('purchaseServiceProvider'),
);

final feedbackProvider = Provider<GameFeedback>(
  (ref) => const SilentFeedback(),
);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => const NoopNotificationService(),
);

final gameCenterProvider = Provider<GameCenterService>(
  (ref) => const NoopGameCenterService(),
);
