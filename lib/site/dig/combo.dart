// Ajan 3 — dokun-kaz kombosu (Bölüm 3.2). Saf durum makinesi: zamanı dışarıdan alır
// (test/site/combo_test.dart). Değerler balance.json "site" bölümünden.
import '../../core/core.dart';
import 'tap_dig.dart';

/// Kombonun denge değerleri.
class ComboRules {
  const ComboRules({
    required this.max,
    required this.tapsPerStep,
    required this.window,
    required this.decay,
  });

  factory ComboRules.fromBalance(BalanceConfig balance) {
    final s = balance.site;
    return ComboRules(
      max: s.i('comboMax'),
      tapsPerStep: s.i('comboTapsPerStep'),
      window: _sec(s.d('comboTapWindowSec')),
      decay: _sec(s.d('comboDecaySec')),
    );
  }

  /// En yüksek çarpan (x5).
  final int max;

  /// Bir sonraki çarpana geçmek için gereken ritimli dokunuş.
  final int tapsPerStep;

  /// İki dokunuş arası bundan kısaysa ritim sürer.
  final Duration window;

  /// Bu kadar dokunulmazsa kombo söner (x1).
  final Duration decay;

  static Duration _sec(double s) =>
      Duration(microseconds: (s * Duration.microsecondsPerSecond).round());
}

/// Ritimli dokunuş kombosu:
/// - iki dokunuş arası ≤ [ComboRules.window] → ritim sayacı artar; sayaç
///   [ComboRules.tapsPerStep]'e ulaşınca çarpan bir artar (en fazla [ComboRules.max]);
/// - pencere kaçtıysa ama [ComboRules.decay] dolmadıysa çarpan korunur, sayaç baştan;
/// - [ComboRules.decay] boyunca dokunulmazsa çarpan x1'e söner.
class RhythmCombo implements ComboCounter {
  RhythmCombo(this.rules);

  final ComboRules rules;

  int _level = 1;
  int _streak = 0;
  Duration? _last;

  Duration? get lastTapAt => _last;

  bool _decayed(Duration now) {
    final last = _last;
    return last == null || now - last > rules.decay;
  }

  @override
  int onTap(Duration now) {
    final last = _last;
    _last = now;
    if (last == null || now - last > rules.decay) {
      _level = 1;
      _streak = 1;
    } else if (now - last <= rules.window) {
      _streak++;
    } else {
      _streak = 1;
    }
    if (_level < rules.max && _streak >= rules.tapsPerStep) {
      _level++;
      _streak = 0;
    }
    return _level;
  }

  @override
  int current(Duration now) => _decayed(now) ? 1 : _level;

  /// Bir sonraki çarpana ilerleme (0..1). En üst çarpanda 1, sönmüşse 0.
  double stepProgress(Duration now) {
    if (_decayed(now)) return 0;
    if (_level >= rules.max) return 1;
    return (_streak / rules.tapsPerStep).clamp(0.0, 1.0);
  }

  /// Sönmeye kalan sürenin oranı (1 = az önce dokunuldu, 0 = söndü).
  double decayLeft(Duration now) {
    final last = _last;
    if (last == null || rules.decay <= Duration.zero) return 0;
    final left = 1 - (now - last).inMicroseconds / rules.decay.inMicroseconds;
    return left.clamp(0.0, 1.0);
  }

  @override
  void reset() {
    _level = 1;
    _streak = 0;
    _last = null;
  }
}
