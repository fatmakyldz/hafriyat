// Ajan 1 — çevrimdışı geçen süre hesabı (saf fonksiyon).
// Aşama 1'de uygulanmaz (Şantiye Şefi yok); Aşama 3 çevrimdışı kazanç bunu kullanır.

/// Son etkin an ile şimdi arasındaki süre (sn), [capSec] ile sınırlı.
/// Kayıt anı bilinmiyorsa (≤ 0) ya da saat geri gitmişse 0.
double offlineElapsedSec({
  required int lastActiveAtMs,
  required int nowMs,
  required double capSec,
}) {
  if (lastActiveAtMs <= 0 || nowMs <= lastActiveAtMs) return 0;
  final sec =
      Duration(milliseconds: nowMs - lastActiveAtMs).inMicroseconds /
      Duration.microsecondsPerSecond;
  return sec > capSec ? capSec : sec;
}
