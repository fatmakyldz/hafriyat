// Ajan 6 — görünmez kabuk katmanı: servisleri başlatır, gün değişimini yakalar
// (açılış, dakikada bir, öne geliş), arka plana geçerken bildirimleri yeniden kurar,
// ilk iş bitince bildirim izni ister.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/core.dart';
import '../logic/missions_gen.dart';
import '../logic/notification_plan.dart';
import '../meta_tokens.dart';
import 'common.dart';

class MetaLifecycle extends ConsumerStatefulWidget {
  const MetaLifecycle({super.key});

  @override
  ConsumerState<MetaLifecycle> createState() => _MetaLifecycleState();
}

class _MetaLifecycleState extends ConsumerState<MetaLifecycle> {
  Timer? _dayTimer;
  AppLifecycleListener? _lifecycle;
  final _random = math.Random();

  @override
  void initState() {
    super.initState();
    _dayTimer = Timer.periodic(MetaTokens.dayCheckInterval, (_) => _rollDay());
    _lifecycle = AppLifecycleListener(
      onHide: _onBackground,
      onPause: _onBackground,
      onResume: _onResume,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _rollDay();
      // Onay/ATT bittikten sonra: ilk iş tamamlanınca bildirim izni (oturumda bir kez).
      unawaited(_initServices().then((_) => _listenFirstJob()));
    });
  }

  void _listenFirstJob() {
    if (!mounted) return;
    ref.listenManual(
      gameStateProvider.select((s) => s.company.stats.jobsCompleted > 0),
      (_, done) {
        if (done) requestNotificationPermissionOnce(ref);
      },
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _dayTimer?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }

  Future<void> _initServices() async {
    try {
      await ref.read(notificationServiceProvider).init();
      await ref.read(notificationServiceProvider).cancelAll();
      final purchases = ref.read(purchaseServiceProvider);
      await purchases.init();
      if (!mounted) return;
      if (purchases.removeAdsOwned &&
          !ref.read(gameStateProvider).company.removeAds) {
        ref.read(gameActionsProvider).setRemoveAds(true);
      }
      await ref.read(adServiceProvider).init();
    } catch (e) {
      debugPrint('meta init: $e');
    }
  }

  /// Yerel gün değiştiyse yeni günlük durum (görevler, çark hakları) yazılır.
  void _rollDay() {
    if (!mounted) return;
    final state = ref.read(gameStateProvider);
    final balance = ref.read(balanceProvider);
    final now = ref.read(clockProvider).nowMs();
    final today = localDayIndex(now);
    if (state.daily.dayIndex == today) return;
    ref
        .read(gameActionsProvider)
        .setDaily(
          newDailyState(
            balance: balance,
            state: state,
            dayIndex: today,
            random: _random,
          ).copyWith(
            notificationsToday: carriedOverNotifications(
              previousDayIndex: state.daily.dayIndex,
              nowMs: now,
              wheelHour: balance.notifications.i('wheelReadyHour'),
            ),
          ),
        );
  }

  void _onResume() {
    _rollDay();
    unawaited(ref.read(notificationServiceProvider).cancelAll());
  }

  void _onBackground() {
    if (!mounted) return;
    final state = ref.read(gameStateProvider);
    final balance = ref.read(balanceProvider);
    final now = ref.read(clockProvider).nowMs();
    unawaited(
      ref
          .read(notificationServiceProvider)
          .reschedule(
            jobDoneIn: earliestJobDoneIn(
              state: state,
              economy: ref.read(economyProvider),
              offlineCapSec: balance.clock.d('offlineCapSec'),
            ),
            wheelReadyIn: untilWheelReminder(
              now,
              balance.notifications.i('wheelReadyHour'),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
