// Ajan 6 — Aşama 1-2 için sahte reklam (Ajan 0 tohumu). Gerçek AdMob Aşama 3'te.
import '../../core/core.dart';

class MockAdService implements AdService {
  MockAdService(this.balance);

  final BalanceConfig balance;

  @override
  Future<void> init() async {}

  @override
  bool get rewardedReady => true;

  @override
  Future<bool> showRewarded(RewardedPlacement placement) async {
    await Future<void>.delayed(
      Duration(milliseconds: balance.ads.i('mockAdDurationMs')),
    );
    return true;
  }

  @override
  Future<void> maybeShowInterstitial() async {}
}
