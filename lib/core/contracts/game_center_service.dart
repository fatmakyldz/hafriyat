// Ajan 0 — dondurulmuş sözleşme (Aşama 5 eki). Uygulayan: Ajan 6 (games_services).

/// Game Center liderlik tablosu kimlikleri balance.json → gameCenter'dadır.
enum Leaderboard { totalDug, reputation }

abstract interface class GameCenterService {
  /// Sessiz giriş dener; başarısızlık oyunu etkilemez.
  Future<void> init();

  bool get signedIn;

  /// Game Center takma adı (yoksa null).
  String? get playerAlias;

  Future<void> submitScore(Leaderboard board, int value);

  /// [id]: oyun içi başarım kimliği; Game Center kimliğine eşleme Ajan 6'dadır.
  Future<void> reportAchievement(String id);

  Future<void> showLeaderboards();

  Future<void> showAchievements();
}

class NoopGameCenterService implements GameCenterService {
  const NoopGameCenterService();
  @override
  Future<void> init() async {}
  @override
  bool get signedIn => false;
  @override
  String? get playerAlias => null;
  @override
  Future<void> submitScore(Leaderboard board, int value) async {}
  @override
  Future<void> reportAchievement(String id) async {}
  @override
  Future<void> showLeaderboards() async {}
  @override
  Future<void> showAchievements() async {}
}
