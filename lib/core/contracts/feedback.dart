// Ajan 0 — dondurulmuş sözleşme. Uygulayan: Ajan 5 (ses + titreşim).

/// Ses ve titreşim tetikleyicileri. Ayarlardaki soundOn/hapticsOn'a uygulayan bakar.
abstract interface class GameFeedback {
  void dig();
  void coin();
  void tenderWon();
  void countdownTick();
  void buttonTap();
}

class SilentFeedback implements GameFeedback {
  const SilentFeedback();
  @override
  void dig() {}
  @override
  void coin() {}
  @override
  void tenderWon() {}
  @override
  void countdownTick() {}
  @override
  void buttonTap() {}
}
