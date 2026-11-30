// Ajan 6 — gerçek yerel bildirim servisi (Aşama 3). lib/app/overrides.dart bağlar:
//   notificationServiceProvider.overrideWith(LocalNotificationService.new)
// Yalnızca "işin bitti" ve "çarkın hazır"; günde en fazla notifications.maxPerDay.
// Metinler ARB'den: bildirim kurulurken context yok, lookupAppLocalizations kullanılır.
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// timezone flutter_local_notifications'ın bağımlılığı; zonedSchedule TZDateTime ister.
// Doğrudan bağımlılık isteği: docs/requests/ajan6.md.
// ignore: depend_on_referenced_packages
import 'package:timezone/timezone.dart' as tz;

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../logic/notification_plan.dart';
import '../meta_tokens.dart';

class LocalNotificationService implements NotificationService {
  LocalNotificationService(this.ref);

  final Ref ref;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void>? _initFuture;
  bool _ready = false;

  /// Son kurulan planın ateşlenme anları. Bir sonraki planda ya da iptalde,
  /// zamanı geçmiş olanlar gönderilmiş sayılır (recordNotification).
  List<PlannedNotification> _planned = const [];

  @override
  Future<void> init() => _initFuture ??= _init();

  Future<void> _init() async {
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      _ready = true;
    } catch (e) {
      debugPrint('Notifications init skipped: $e');
    }
  }

  @override
  Future<bool> requestPermission() async {
    await init();
    if (!_ready) return false;
    try {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return await ios?.requestPermissions(alert: true, sound: true) ?? false;
    } catch (e) {
      debugPrint('Notifications permission error: $e');
      return false;
    }
  }

  @override
  Future<void> reschedule({Duration? jobDoneIn, Duration? wheelReadyIn}) async {
    await cancelAll();
    if (!_ready) return;
    final now = ref.read(clockProvider).nowMs();
    final state = ref.read(gameStateProvider);
    final today = localDayIndex(now);
    final plan = planNotifications(
      nowMs: now,
      maxPerDay: ref.read(balanceProvider).notifications.i('maxPerDay'),
      notificationsToday: state.daily.dayIndex == today
          ? state.daily.notificationsToday
          : 0,
      jobDoneIn: jobDoneIn,
      wheelReadyIn: wheelReadyIn,
    );
    if (plan.isEmpty) return;
    final l = _localizations(state.settings.localeCode);
    final scheduled = <PlannedNotification>[];
    for (final p in plan) {
      final (id, title, body) = switch (p.kind) {
        MetaNotificationKind.jobDone => (
          MetaTokens.notifIdJobDone,
          l.metaNotifJobDoneTitle,
          l.metaNotifJobDoneBody,
        ),
        MetaNotificationKind.wheelReady => (
          MetaTokens.notifIdWheel,
          l.metaNotifWheelTitle,
          l.metaNotifWheelBody,
        ),
      };
      try {
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: tz.TZDateTime.fromMillisecondsSinceEpoch(
            tz.UTC,
            p.fireAtMs,
          ),
          notificationDetails: const NotificationDetails(
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
        scheduled.add(p);
      } catch (e) {
        debugPrint('Notification schedule error: $e');
      }
    }
    _planned = scheduled;
  }

  @override
  Future<void> cancelAll() async {
    _settleDelivered();
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('Notifications cancel error: $e');
    }
  }

  /// Zamanı gelmiş (gönderilmiş) bugünkü bildirimleri günlük sayaca yazar.
  void _settleDelivered() {
    if (_planned.isEmpty) return;
    final now = ref.read(clockProvider).nowMs();
    final today = localDayIndex(now);
    final actions = ref.read(gameActionsProvider);
    for (final p in _planned) {
      if (p.fireAtMs <= now && localDayIndex(p.fireAtMs) == today) {
        actions.recordNotification();
      }
    }
    _planned = const [];
  }

  /// Ayardaki dil, yoksa cihaz dili; desteklenmiyorsa ilk desteklenen dil.
  static AppLocalizations _localizations(String? localeCode) {
    final code = localeCode ?? PlatformDispatcher.instance.locale.languageCode;
    final supported = AppLocalizations.supportedLocales;
    final locale = supported.firstWhere(
      (l) => l.languageCode == code,
      orElse: () => supported.first,
    );
    return lookupAppLocalizations(Locale(locale.languageCode));
  }
}
