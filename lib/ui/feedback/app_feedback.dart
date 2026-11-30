// Ajan 5 — ses ve titreşim (GameFeedback). Giriş noktası sabit: AppFeedback(Ref).
// Aşama 1: ses dosyası/paket yok; sayaç tiki ve düğme sesi sistem tıkıyla verilir.
// Gerçek ses dosyaları Aşama 4'te bu sınıfın içinde bağlanır, çağıranlar değişmez.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/core.dart';

class AppFeedback implements GameFeedback {
  AppFeedback(this.ref);

  final Ref ref;

  GameSettings get _settings => ref.read(gameStateProvider).settings;

  void _haptic(Future<void> Function() effect) {
    if (_settings.hapticsOn) effect();
  }

  void _click() {
    if (_settings.soundOn) SystemSound.play(SystemSoundType.click);
  }

  @override
  void dig() => _haptic(HapticFeedback.selectionClick);

  @override
  void coin() {
    _haptic(HapticFeedback.lightImpact);
    _click();
  }

  @override
  void tenderWon() {
    _haptic(HapticFeedback.heavyImpact);
    _click();
  }

  @override
  void countdownTick() {
    _click();
    _haptic(HapticFeedback.selectionClick);
  }

  @override
  void buttonTap() {
    _click();
    _haptic(HapticFeedback.lightImpact);
  }
}
