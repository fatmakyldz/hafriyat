// Ajan 0 — dondurulmuş sözleşme.

/// Duvar saati. Testte sahtesi verilir.
abstract interface class GameClock {
  int nowMs();
}

class SystemGameClock implements GameClock {
  const SystemGameClock();

  @override
  int nowMs() => DateTime.now().millisecondsSinceEpoch;
}
