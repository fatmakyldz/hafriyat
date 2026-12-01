// Ajan 0 — core barrel. Diğer modüller yalnızca bunu import eder:
//   import 'package:hafriyat_patronu/core/core.dart';
export 'config/balance.dart';
export 'config/city.dart';
export 'config/city_map.dart';
export 'config/client_names.dart';
export 'contracts/ad_service.dart';
export 'contracts/economy.dart';
export 'contracts/feedback.dart';
export 'contracts/game_actions.dart';
export 'contracts/game_center_service.dart';
export 'contracts/game_clock.dart';
export 'contracts/notification_service.dart';
export 'contracts/providers.dart';
export 'contracts/purchase_service.dart';
export 'contracts/save_repository.dart';
export 'contracts/shell.dart';
export 'engine/missions_progress.dart'
    show missionProgress, missionComplete, missionCounter;
export 'l10n_names.dart';
export 'models/models.dart';
export 'time.dart';
