// Ajan 5 — ses ve titreşim. Ajan 0 tohumu (yalnızca titreşim).
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/core.dart';

class AppFeedback implements GameFeedback {
  AppFeedback(this.ref);

  final Ref ref;

  bool get _haptics => ref.read(gameStateProvider).settings.hapticsOn;

  @override
  void dig() {
    if (_haptics) HapticFeedback.selectionClick();
  }

  @override
  void coin() {
    if (_haptics) HapticFeedback.lightImpact();
  }

  @override
  void tenderWon() {
    if (_haptics) HapticFeedback.heavyImpact();
  }

  @override
  void countdownTick() {}

  @override
  void buttonTap() {
    if (_haptics) HapticFeedback.selectionClick();
  }
}
