// Ajan 6 — Game Center (Aşama 5, CONTRACTS §14.3). lib/app/real_services_io.dart bağlar:
//   gameCenterProvider.overrideWith(GamesServicesGameCenter.new)
// Açılışta sessiz giriş denenir (ayrı giriş ekranı yok); hata, iptal ya da eklenti yokluğu
// (flutter test, web, Game Center kapalı) oyunu etkilemez: servis Noop gibi davranır.
// App Store Connect'te tanımlanacak kimlikler balance.json'dadır: liderlik tabloları
// gameCenter.leaderboardTotalDug / leaderboardReputation; başarımlar
// gameCenter.achievementPrefix + achievements.list[].id (ör. "hafriyat.first_tender").
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:games_services/games_services.dart';

import '../../core/core.dart';
import '../logic/achievements.dart';
import '../meta_tokens.dart';

class GamesServicesGameCenter implements GameCenterService {
  GamesServicesGameCenter(this.ref);

  final Ref ref;

  Future<void>? _initFuture;
  bool _signedIn = false;
  String? _alias;
  StreamSubscription<PlayerData?>? _playerSub;

  /// Gönderilen en yüksek skorlar (aynı değeri tekrar göndermemek için).
  final Map<Leaderboard, int> _sent = {};

  /// Bu oturumda raporlanan başarımlar.
  final Set<String> _reported = {};

  /// Yalnızca Apple platformlarında Game Center vardır.
  static bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  @override
  Future<void> init() => _initFuture ??= _init();

  Future<void> _init() async {
    if (!_supported) return;
    try {
      // Önce giriş: eklenti yoksa burada MissingPluginException ile çıkılır
      // (oyuncu akışına abone olmadan).
      await GameAuth.signIn().timeout(MetaTokens.gameCenterTimeout);
      _signedIn = true;
    } catch (e) {
      debugPrint('Game Center sign-in skipped: $e');
      return;
    }
    try {
      _alias = await Player.getPlayerName().timeout(
        MetaTokens.gameCenterTimeout,
      );
    } catch (e) {
      debugPrint('Game Center alias: $e');
    }
    try {
      _playerSub = GameAuth.player.listen(
        (p) {
          _signedIn = p != null;
          _alias = p?.displayName;
        },
        onError: (Object e) {
          _signedIn = false;
          _alias = null;
        },
      );
      ref.onDispose(() => _playerSub?.cancel());
    } catch (e) {
      debugPrint('Game Center player stream: $e');
    }
  }

  @override
  bool get signedIn => _signedIn;

  @override
  String? get playerAlias => _signedIn ? _alias : null;

  String _boardId(Leaderboard board) {
    final gc = ref.read(balanceProvider).gameCenter;
    return switch (board) {
      Leaderboard.totalDug => gc.s('leaderboardTotalDug'),
      Leaderboard.reputation => gc.s('leaderboardReputation'),
    };
  }

  @override
  Future<void> submitScore(Leaderboard board, int value) async {
    if (!_signedIn || value <= 0) return;
    if ((_sent[board] ?? 0) >= value) return;
    try {
      await Leaderboards.submitScore(
        score: Score(iOSLeaderboardID: _boardId(board), value: value),
      ).timeout(MetaTokens.gameCenterTimeout);
      _sent[board] = value;
    } catch (e) {
      debugPrint('Game Center score: $e');
    }
  }

  @override
  Future<void> reportAchievement(String id) async {
    if (!_signedIn || _reported.contains(id)) return;
    try {
      await Achievements.unlock(
        achievement: Achievement(
          iOSID: gameCenterAchievementId(ref.read(balanceProvider), id),
          // Oyun kendi "Başarım açıldı" bildirimini gösterir.
          showsCompletionBanner: false,
        ),
      ).timeout(MetaTokens.gameCenterTimeout);
      _reported.add(id);
    } catch (e) {
      debugPrint('Game Center achievement: $e');
    }
  }

  @override
  Future<void> showLeaderboards() async {
    if (!_signedIn) return;
    try {
      await Leaderboards.showLeaderboards();
    } catch (e) {
      debugPrint('Game Center leaderboards: $e');
    }
  }

  @override
  Future<void> showAchievements() async {
    if (!_signedIn) return;
    try {
      await Achievements.showAchievements();
    } catch (e) {
      debugPrint('Game Center achievements: $e');
    }
  }
}
