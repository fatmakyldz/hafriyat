// Ajan 6 — görünmez kabuk katmanı: servisleri başlatır, gün değişimini yakalar
// (açılış, dakikada bir, öne geliş), arka plana geçerken bildirimleri yeniden kurar,
// ilk iş bitince bildirim izni ister. Aşama 5: Game Center sessiz girişi, başarımları
// periyodik değerlendirip açar (toast + Game Center), skorları seyrek gönderir
// (birkaç dakikada bir, devirde ve arka plana geçerken), holding devrinde günlük
// durumu korur.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/core.dart';
import '../logic/achievements.dart';
import '../logic/missions_gen.dart';
import '../logic/notification_plan.dart';
import '../meta_tokens.dart';
import 'achievement_state.dart';
import 'achievement_toast.dart';
import 'common.dart';

class MetaLifecycle extends ConsumerStatefulWidget {
  const MetaLifecycle({super.key});

  @override
  ConsumerState<MetaLifecycle> createState() => _MetaLifecycleState();
}

class _MetaLifecycleState extends ConsumerState<MetaLifecycle> {
  Timer? _dayTimer;
  Timer? _achievementTimer;
  Timer? _scoreTimer;
  late final List<AchievementDef> _achievementDefs;

  /// unlockAchievement henüz uygulanmamışsa (motor) denetim durur, oyun etkilenmez.
  bool _achievementsBroken = false;
  AppLifecycleListener? _lifecycle;
  final _random = math.Random();

  @override
  void initState() {
    super.initState();
    _dayTimer = Timer.periodic(MetaTokens.dayCheckInterval, (_) => _rollDay());
    _achievementDefs = achievementDefs(ref.read(balanceProvider));
    _achievementTimer = Timer.periodic(
      MetaTokens.achievementCheckInterval,
      (_) => _checkAchievements(),
    );
    _scoreTimer = Timer.periodic(
      MetaTokens.scoreSubmitInterval,
      (_) => _submitScores(),
    );
    _lifecycle = AppLifecycleListener(
      onHide: _onBackground,
      onPause: _onBackground,
      onResume: _onResume,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _rollDay();
      _listenTransitions();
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

  /// Durum geçişleri: holding devri (günlük durum korunur, skor gönderilir) ve bina satışı.
  void _listenTransitions() {
    ref.listenManual(gameStateProvider, (prev, next) {
      if (prev == null || identical(prev, next)) return;
      final sold = soldBetween(prev, next);
      if (sold > 0) ref.read(soldConstructionsProvider.notifier).add(sold);
      final daily = dailyAfterPrestige(before: prev, after: next);
      if (daily != null) {
        // Bildirim sırasında durum yazmamak için bir sonraki mikro görevde.
        scheduleMicrotask(() {
          if (!mounted) return;
          ref.read(gameActionsProvider).setDaily(daily);
          _submitScores();
        });
      }
    });
  }

  void _checkAchievements() {
    if (!mounted || _achievementsBroken) return;
    final input = ref.read(achievementInputsProvider);
    final reached = newlyReached(
      _achievementDefs,
      input,
      input.state.achievements,
    );
    if (reached.isEmpty) return;
    final actions = ref.read(gameActionsProvider);
    final gc = ref.read(gameCenterProvider);
    var any = false;
    for (final d in reached) {
      final bool ok;
      try {
        ok = actions.unlockAchievement(d.id);
      } catch (e) {
        _achievementsBroken = true;
        debugPrint('achievements: $e');
        return;
      }
      if (!ok) continue;
      any = true;
      ref.read(achievementToastProvider.notifier).push(d.id);
      unawaited(gc.reportAchievement(d.id));
    }
    if (any) ref.read(feedbackProvider).coin();
  }

  void _submitScores() {
    if (!mounted) return;
    final gc = ref.read(gameCenterProvider);
    if (!gc.signedIn) return;
    final s = ref.read(gameStateProvider);
    unawaited(
      gc.submitScore(
        Leaderboard.totalDug,
        totalDugScore(ref.read(balanceProvider), s),
      ),
    );
    unawaited(
      gc.submitScore(Leaderboard.reputation, s.holding.reputationEarned),
    );
  }

  /// Girişten sonra: daha önce (girişsiz) açılmış başarımlar ve güncel skorlar gönderilir.
  Future<void> _initGameCenter() async {
    try {
      final gc = ref.read(gameCenterProvider);
      await gc.init();
      if (!mounted || !gc.signedIn) return;
      for (final id in ref.read(gameStateProvider).achievements) {
        await gc.reportAchievement(id);
        if (!mounted) return;
      }
      _submitScores();
    } catch (e) {
      debugPrint('game center init: $e');
    }
  }

  @override
  void dispose() {
    _dayTimer?.cancel();
    _achievementTimer?.cancel();
    _scoreTimer?.cancel();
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
    if (mounted) unawaited(_initGameCenter());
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
    _submitScores();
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
