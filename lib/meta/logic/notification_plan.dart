// Ajan 6 — yerel bildirim planı (saf, birim testli).
import '../../core/core.dart';

enum MetaNotificationKind { jobDone, wheelReady }

typedef PlannedNotification = ({MetaNotificationKind kind, int fireAtMs});

/// Arka plana geçerken kurulacak bildirimler. Her takvim gününde en fazla
/// [maxPerDay]; bugün için [notificationsToday] zaten sayılmıştır.
List<PlannedNotification> planNotifications({
  required int nowMs,
  required int maxPerDay,
  required int notificationsToday,
  Duration? jobDoneIn,
  Duration? wheelReadyIn,
}) {
  final candidates = <PlannedNotification>[
    if (jobDoneIn != null && jobDoneIn > Duration.zero)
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

  final today = localDayIndex(nowMs);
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
