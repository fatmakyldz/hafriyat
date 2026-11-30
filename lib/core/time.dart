// Ajan 0 — ortak takvim yardımcısı (Aşama 2 sonu). Günlük adaylar, çark ve görevler
// aynı "gün" tanımını kullanır.

/// Yerel takvim günü: yerel tarihin UTC gece yarısının epoch'tan gün sayısı.
int localDayIndex(int epochMs) {
  final local = DateTime.fromMillisecondsSinceEpoch(epochMs);
  return DateTime.utc(
        local.year,
        local.month,
        local.day,
      ).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
}

/// Bir sonraki yerel gece yarısına kalan süre.
Duration untilNextLocalDay(int epochMs) {
  final local = DateTime.fromMillisecondsSinceEpoch(epochMs);
  final next = DateTime(local.year, local.month, local.day + 1);
  return next.difference(local);
}
