// Ajan 3 — dokun-kaz akışı. Aşama 1'de kombo sabit 1; Aşama 3'te [ComboCounter]'ın
// gerçek uygulaması (balance.site: comboMax, comboTapsPerStep, comboTapWindowSec,
// comboDecaySec) [FixedCombo]'nun yerine verilir, çağıran kod değişmez.
import '../../core/core.dart';

/// Dokunuş ritminden kombo çarpanı üretir.
abstract interface class ComboCounter {
  /// Yeni dokunuşu kaydeder, bu dokunuşa uygulanacak çarpanı döndürür.
  int onTap(Duration now);

  /// Ekranda gösterilecek güncel çarpan (sönmüşse 1).
  int current(Duration now);

  void reset();
}

/// Aşama 1: kombo yok, her dokunuş x1.
class FixedCombo implements ComboCounter {
  const FixedCombo();

  @override
  int onTap(Duration now) => 1;

  @override
  int current(Duration now) => 1;

  @override
  void reset() {}
}

/// Tek dokunuşun motor tarafı: kombo → tapDig → (ileride) recordCombo.
/// Para/hacim DEĞİŞTİRMEZ; yalnızca GameActions'ı çağırır.
class TapDigger {
  TapDigger({this.combo = const FixedCombo()});

  final ComboCounter combo;
  final Stopwatch _clock = Stopwatch()..start();

  /// Kazılan m³ (iş aktif değilse 0).
  double tap(GameActions actions, Job job) {
    if (job.status != JobStatus.active) return 0;
    final multiplier = combo.onTap(_clock.elapsed);
    return actions.tapDig(job.id, multiplier);
  }
}
