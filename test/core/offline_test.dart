// Ajan 1 — çevrimdışı geçen süre (tavanlı).
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/engine/offline.dart';

import 'helpers.dart';

void main() {
  final cap = loadBalance().clock.d('offlineCapSec');

  test('kısa süre olduğu gibi', () {
    expect(
      offlineElapsedSec(lastActiveAtMs: 1000, nowMs: 61000, capSec: cap),
      60,
    );
  });

  test('tavanı geçemez', () {
    final now = 1000 + (cap * 3 * 1000).round();
    expect(
      offlineElapsedSec(lastActiveAtMs: 1000, nowMs: now, capSec: cap),
      cap,
    );
  });

  test('saat geri gittiyse ya da kayıt anı yoksa 0', () {
    expect(
      offlineElapsedSec(lastActiveAtMs: 5000, nowMs: 1000, capSec: cap),
      0,
    );
    expect(offlineElapsedSec(lastActiveAtMs: 0, nowMs: 99999, capSec: cap), 0);
  });
}
