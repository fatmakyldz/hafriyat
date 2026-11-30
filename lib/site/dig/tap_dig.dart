// Ajan 3 — dokun-kaz akışı: kombo → tapDig(jobId, çarpan) → recordCombo (en iyi).
// Gerçek kombo: combo.dart (RhythmCombo). Para/hacim DEĞİŞTİRMEZ; yalnızca GameActions'ı çağırır.
import 'package:flutter/foundation.dart';

import '../../core/core.dart';

/// Dokunuş ritminden kombo çarpanı üretir.
abstract interface class ComboCounter {
  /// Yeni dokunuşu kaydeder, bu dokunuşa uygulanacak çarpanı döndürür.
  int onTap(Duration now);

  /// Ekranda gösterilecek güncel çarpan (sönmüşse 1).
  int current(Duration now);

  void reset();
}

/// Kombo yok, her dokunuş x1 (yedek / test).
class FixedCombo implements ComboCounter {
  const FixedCombo();

  @override
  int onTap(Duration now) => 1;

  @override
  int current(Duration now) => 1;

  @override
  void reset() {}
}

/// Tek dokunuşun motor tarafı. Sağ paneldeki kombo sayacı aynı nesneyi dinler
/// (her dokunuşta [notifyListeners]); sönme, sayacın kendi Ticker'ıyla çizilir.
class TapDigger extends ChangeNotifier {
  TapDigger({this.combo = const FixedCombo(), Duration Function()? now})
    : _now = now ?? (Stopwatch()..start()).elapsedFunc;

  final ComboCounter combo;
  final Duration Function() _now;

  /// Son dokunuşta çarpan bir arttıysa true (kısa vurgu için).
  bool lastTapLeveledUp = false;
  int _lastMultiplier = 1;

  Duration now() => _now();

  /// Kazılan m³ (iş aktif değilse 0, kombo da ilerlemez).
  double tap(GameActions actions, Job job) {
    if (job.status != JobStatus.active) return 0;
    final multiplier = combo.onTap(_now());
    lastTapLeveledUp = multiplier > _lastMultiplier;
    _lastMultiplier = multiplier;
    final dug = actions.tapDig(job.id, multiplier);
    if (lastTapLeveledUp) actions.recordCombo(multiplier);
    notifyListeners();
    return dug;
  }
}

extension on Stopwatch {
  Duration Function() get elapsedFunc =>
      () => elapsed;
}
