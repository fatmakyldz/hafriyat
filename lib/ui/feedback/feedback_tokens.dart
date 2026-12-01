// Ajan 5 — ses dosyası adları ve çalma ayarları (tool/art/make_sounds.py üretir).
// Yollar AudioCache önekine ('assets/') göredir: dosyalar assets/sounds/ altında.

abstract final class SoundFiles {
  static const dig = 'sounds/dig.wav';
  static const coin = 'sounds/coin.wav';
  static const win = 'sounds/win.wav';
  static const tick = 'sounds/tick.wav';
  static const tap = 'sounds/tap.wav';
}

/// Ses başına: (eşzamanlı oynatıcı sayısı, ses düzeyi 0..1).
/// Kazma çok sık çaldığı için havuzu en büyük ve en kısık olandır.
abstract final class SoundTokens {
  static const digPlayers = 4;
  static const digVolume = 0.45;
  static const coinPlayers = 3;
  static const coinVolume = 0.6;
  static const winPlayers = 1;
  static const winVolume = 0.7;
  static const tickPlayers = 2;
  static const tickVolume = 0.5;
  static const tapPlayers = 2;
  static const tapVolume = 0.5;

  /// Kazma sesi bundan sık çalmaz (hızlı dokunuşta ses yığılmasın).
  static const digMinGap = Duration(milliseconds: 70);
}
