// Ajan 5 — ses ve titreşim (GameFeedback). Giriş noktası sabit: AppFeedback(Ref).
// Sesler assets/sounds/ (tool/art/make_sounds.py) ve audioplayers ile çalınır:
// her ses için önceden yüklenmiş küçük bir oynatıcı havuzu (AudioPool) → düşük gecikme.
// Ses yalnızca iOS/Android'de çalınır (testlerde ve masaüstünde eklenti yok); her
// hata sessizce yutulur — ses hiçbir zaman oyunu durdurmaz.
import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/core.dart';
import 'feedback_tokens.dart';

class AppFeedback implements GameFeedback {
  AppFeedback(this.ref) {
    if (_settings.soundOn) _bank.preload();
  }

  final Ref ref;

  GameSettings get _settings => ref.read(gameStateProvider).settings;

  void _haptic(Future<void> Function() effect) {
    if (_settings.hapticsOn) effect();
  }

  void _sound(_Sfx sfx) {
    if (_settings.soundOn) _bank.play(sfx);
  }

  @override
  void dig() {
    _haptic(HapticFeedback.selectionClick);
    _sound(_Sfx.dig);
  }

  @override
  void coin() {
    _haptic(HapticFeedback.lightImpact);
    _sound(_Sfx.coin);
  }

  @override
  void tenderWon() {
    _haptic(HapticFeedback.heavyImpact);
    _sound(_Sfx.win);
  }

  @override
  void countdownTick() {
    _sound(_Sfx.tick);
    _haptic(HapticFeedback.selectionClick);
  }

  @override
  void buttonTap() {
    _sound(_Sfx.tap);
    _haptic(HapticFeedback.lightImpact);
  }
}

enum _Sfx {
  dig(SoundFiles.dig, SoundTokens.digPlayers, SoundTokens.digVolume),
  coin(SoundFiles.coin, SoundTokens.coinPlayers, SoundTokens.coinVolume),
  win(SoundFiles.win, SoundTokens.winPlayers, SoundTokens.winVolume),
  tick(SoundFiles.tick, SoundTokens.tickPlayers, SoundTokens.tickVolume),
  tap(SoundFiles.tap, SoundTokens.tapPlayers, SoundTokens.tapVolume);

  const _Sfx(this.file, this.players, this.volume);

  final String file;
  final int players;
  final double volume;
}

/// Uygulama boyunca tek ses bankası (AppFeedback provider'ı yeniden kurulsa da havuzlar kalır).
final _bank = _SoundBank();

class _SoundBank {
  final Map<_Sfx, AudioPool> _pools = {};
  bool _loading = false;
  DateTime _lastDig = DateTime.fromMillisecondsSinceEpoch(0);

  static bool get _supported {
    if (kIsWeb) return false;
    try {
      return defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android;
    } on Object {
      return false;
    }
  }

  void preload() {
    if (_loading || !_supported) return;
    _loading = true;
    unawaited(_load().catchError((Object _) {}));
  }

  Future<void> _load() async {
    try {
      // Oyuncunun müziğini kesmez; iOS sessiz anahtarına uyar.
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(
          focus: AudioContextConfigFocus.mixWithOthers,
          respectSilence: true,
        ).build(),
      );
    } on Object {
      // bağlam ayarlanamazsa varsayılanla devam
    }
    for (final sfx in _Sfx.values) {
      try {
        _pools[sfx] = await AudioPool.create(
          source: AssetSource(sfx.file),
          maxPlayers: sfx.players,
        );
      } on Object {
        // bu ses yok sayılır
      }
    }
  }

  void play(_Sfx sfx) {
    final pool = _pools[sfx];
    if (pool == null) {
      preload(); // ilk çağrıda yükleme başlar; o ses atlanır
      return;
    }
    if (sfx == _Sfx.dig) {
      final now = DateTime.now();
      if (now.difference(_lastDig) < SoundTokens.digMinGap) return;
      _lastDig = now;
    }
    unawaited(
      pool.start(volume: sfx.volume).then<void>((_) {}, onError: (Object _) {}),
    );
  }
}
