// Ajan 6 — yerel bildirim planı ve günlük sayaç (saf, birim testli).
//
// Günlük sınır (notifications.maxPerDay) kayda plan yazmadan şöyle tutulur:
// 1. Arka plana geçerken kurulan plandaki BUGÜNE düşen bildirimler hemen
//    sayaca "gönderilmiş" diye yazılır (reservedToday). Uygulama kapatılsa da
//    sayılmış olurlar; çalmadan önce açılırsa bile fazla sayılır, asla eksik değil.
// 2. Uygulama aynı oturumda öne gelirse henüz çalmamış (iptal edilen) bugünkü
//    bildirimler iade edilir (refundOnResume).
// 3. Plan yalnızca bugüne ve yarına bildirim kurar: "işin bitti" yalnızca bugün
//    (gece yarısını geçen iş bildirimi kurulmaz), "çarkın hazır" yarın
//    notifications.wheelReadyHour'da. Yeni gün kurulurken dünkü planın çark
//    hatırlatması saati geçtiyse gönderilmiş sayılır (carriedOverNotifications).
import '../../core/core.dart';

enum MetaNotificationKind { jobDone, wheelReady }

typedef PlannedNotification = ({MetaNotificationKind kind, int fireAtMs});

/// Arka plana geçerken kurulacak bildirimler. Her bildirim kendi takvim gününe
/// sayılır, her günde en fazla [maxPerDay]; bugün için [notificationsToday] zaten
/// sayılmıştır. "İşin bitti" bugüne düşmüyorsa kurulmaz (bkz. dosya başı, 3).
List<PlannedNotification> planNotifications({
  required int nowMs,
  required int maxPerDay,
  required int notificationsToday,
  Duration? jobDoneIn,
  Duration? wheelReadyIn,
}) {
  final today = localDayIndex(nowMs);
  final candidates = <PlannedNotification>[
    if (jobDoneIn != null &&
        jobDoneIn > Duration.zero &&
        localDayIndex(nowMs + jobDoneIn.inMilliseconds) == today)
      (
        kind: MetaNotificationKind.jobDone,
        fireAtMs: nowMs + jobDoneIn.inMilliseconds,
      ),
    if (wheelReadyIn != null && wheelReadyIn > Duration.zero)
      (
        kind: MetaNotificationKind.wheelReady,
        fireAtMs: nowMs + wheelReadyIn.inMilliseconds,
      ),
  ]..sort((a, b) => a.fireAtMs.compareTo(b.fireAtMs));

  final used = <int, int>{today: notificationsToday};
  final out = <PlannedNotification>[];
  for (final c in candidates) {
    final day = localDayIndex(c.fireAtMs);
    final n = used[day] ?? 0;
    if (n >= maxPerDay) continue;
    used[day] = n + 1;
    out.add(c);
  }
  return out;
}

/// "Çarkın hazır" hatırlatmasına kalan süre: ertesi yerel gün [hour]:00
/// (gece yarısı değil; çark gece yarısı yenilenir, hatırlatma sabah çalar).
Duration untilWheelReminder(int nowMs, int hour) {
  final local = DateTime.fromMillisecondsSinceEpoch(nowMs);
  final at = DateTime(local.year, local.month, local.day + 1, hour);
  return at.difference(local);
}

/// Plandaki bugüne düşen bildirim sayısı: kurulurken sayaca yazılır.
int reservedToday(List<PlannedNotification> plan, int nowMs) {
  final today = localDayIndex(nowMs);
  return plan.where((p) => localDayIndex(p.fireAtMs) == today).length;
}

/// Aynı oturumda öne gelişte iade edilecek sayı: [plannedAtMs] gününe ayrılmış,
/// gün hâlâ aynı ve henüz çalmamış (şimdi iptal edilen) bildirimler.
int refundOnResume({
  required List<PlannedNotification> planned,
  required int plannedAtMs,
  required int nowMs,
}) {
  final today = localDayIndex(nowMs);
  if (localDayIndex(plannedAtMs) != today) return 0;
  return planned
      .where((p) => p.fireAtMs > nowMs && localDayIndex(p.fireAtMs) == today)
      .length;
}

/// Yeni gün kurulurken sayacın başlangıcı. Son günlük durum dünse, dün arka
/// plana geçerken yarına (bugüne) kurulan çark hatırlatması [wheelHour]
/// geçtiyse çalmış sayılır (uygulama arada kapatılmış olabilir). Daha eski
/// günlerin planları geçmişte kalmıştır, bugüne sayılmaz.
int carriedOverNotifications({
  required int previousDayIndex,
  required int nowMs,
  required int wheelHour,
}) {
  final today = localDayIndex(nowMs);
  if (previousDayIndex != today - 1) return 0;
  final local = DateTime.fromMillisecondsSinceEpoch(nowMs);
  return local.hour >= wheelHour ? 1 : 0;
}

/// Şantiye Şefi varsa (iş oyun kapalıyken ilerler) en erken bitecek aktif işin
/// kalan süresi = kalan m³ / autoDigRate. Çevrimdışı tavanını aşıyorsa null.
Duration? earliestJobDoneIn({
  required GameState state,
  required Economy economy,
  required double offlineCapSec,
}) {
  if (!state.manager(ManagerType.siteChief).owned) return null;
  double? best;
  for (final job in state.activeJobs) {
    final rate = economy.autoDigRate(job, state);
    if (rate <= 0) continue;
    final sec = job.remainingM3 / rate;
    if (best == null || sec < best) best = sec;
  }
  if (best == null || best > offlineCapSec) return null;
  return Duration(microseconds: (best * Duration.microsecondsPerSecond).ceil());
}
