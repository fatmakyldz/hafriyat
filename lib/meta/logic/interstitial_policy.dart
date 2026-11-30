// Ajan 6 — geçiş reklamı kuralları (Bölüm 5), eklentiden bağımsız saf mantık.
import '../../core/core.dart';

/// Her [everyJobs] tamamlanan işte en fazla 1, ilk [graceSec] saniye hiç,
/// "Reklamları Kaldır" alındıysa asla. (İhale ve şantiye sırasında zaten çağrılmaz.)
class InterstitialPolicy {
  const InterstitialPolicy({required this.everyJobs, required this.graceSec});

  factory InterstitialPolicy.fromBalance(BalanceConfig balance) =>
      InterstitialPolicy(
        everyJobs: balance.ads.i('interstitialEveryJobs'),
        graceSec: balance.ads.d('interstitialGraceSec'),
      );

  final int everyJobs;
  final double graceSec;

  bool shouldShow({
    required int jobsSinceInterstitial,
    required double playTimeSec,
    required bool removeAds,
  }) =>
      !removeAds &&
      playTimeSec >= graceSec &&
      jobsSinceInterstitial >= everyJobs;

  bool shouldShowFor(GameState state) => shouldShow(
    jobsSinceInterstitial: state.jobsSinceInterstitial,
    playTimeSec: state.playTimeSec,
    removeAds: state.company.removeAds,
  );
}
