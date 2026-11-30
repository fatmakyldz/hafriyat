// Ajan 6 — gerçek AdMob reklam servisi (Aşama 3). lib/app/overrides.dart bağlar:
//   adServiceProvider.overrideWith(AdMobAdService.new)
// Sıra: UMP onayı → (iOS) ATT izni → MobileAds.initialize → ön yükleme.
// Eklenti yoksa (flutter test) ya da her türlü hatada oyun bozulmaz: ödüllü reklam
// false döner, geçiş reklamı sessizce atlanır.
import 'dart:async';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../core/core.dart';
import '../logic/interstitial_policy.dart';
import '../meta_config.dart';
import '../meta_tokens.dart';

class AdMobAdService implements AdService {
  AdMobAdService(this.ref);

  final Ref ref;

  Future<void>? _initFuture;
  bool _ready = false;
  bool _showing = false;

  RewardedAd? _rewarded;
  bool _rewardedLoading = false;
  InterstitialAd? _interstitial;
  bool _interstitialLoading = false;

  InterstitialPolicy get _policy =>
      InterstitialPolicy.fromBalance(ref.read(balanceProvider));

  @override
  Future<void> init() => _initFuture ??= _init();

  Future<void> _init() async {
    try {
      await _gatherConsent();
      final status = await AppTrackingTransparency.trackingAuthorizationStatus;
      if (status == TrackingStatus.notDetermined) {
        await AppTrackingTransparency.requestTrackingAuthorization();
      }
      if (!await ConsentInformation.instance.canRequestAds()) return;
      await MobileAds.instance.initialize();
      _ready = true;
      _loadRewarded();
      _loadInterstitial();
    } catch (e) {
      // Eklenti yok (test) ya da ağ/SDK hatası: reklamsız devam.
      debugPrint('AdMob init skipped: $e');
    }
  }

  /// UMP: onay bilgisini günceller, gerekiyorsa formu gösterir.
  Future<void> _gatherConsent() {
    final done = Completer<void>();
    // requestConsentInfoUpdate yalnızca PlatformException yakalar; eklenti yoksa
    // (MissingPluginException) hata bölgeye düşer — burada yakalanır.
    runZonedGuarded(() => _requestConsent(done), (e, _) {
      debugPrint('UMP unavailable: $e');
      if (!done.isCompleted) done.completeError(e);
    });
    return done.future;
  }

  void _requestConsent(Completer<void> done) {
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        try {
          await ConsentForm.loadAndShowConsentFormIfRequired((error) {
            if (error != null) debugPrint('UMP form: ${error.message}');
          });
        } catch (e) {
          debugPrint('UMP form failed: $e');
        }
        if (!done.isCompleted) done.complete();
      },
      (error) {
        debugPrint('UMP update: ${error.message}');
        if (!done.isCompleted) done.complete();
      },
    );
  }

  /// Ayarlarda "Gizlilik seçenekleri" düğmesi gerekiyor mu (UMP).
  Future<bool> privacyOptionsRequired() async {
    try {
      return await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  Future<void> showPrivacyOptions() async {
    try {
      await ConsentForm.showPrivacyOptionsForm((error) {
        if (error != null) debugPrint('UMP privacy: ${error.message}');
      });
    } catch (e) {
      debugPrint('UMP privacy failed: $e');
    }
  }

  // ── Ödüllü ─────────────────────────────────────────────────────

  void _loadRewarded() {
    if (!_ready || _rewarded != null || _rewardedLoading) return;
    _rewardedLoading = true;
    try {
      RewardedAd.load(
        adUnitId: MetaConfig.rewardedAdUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            _rewardedLoading = false;
            _rewarded = ad;
          },
          onAdFailedToLoad: (error) {
            _rewardedLoading = false;
            debugPrint('Rewarded load failed: ${error.message}');
            Timer(MetaTokens.adRetryDelay, _loadRewarded);
          },
        ),
      );
    } catch (e) {
      _rewardedLoading = false;
      debugPrint('Rewarded load error: $e');
    }
  }

  @override
  bool get rewardedReady => _rewarded != null && !_showing;

  @override
  Future<bool> showRewarded(RewardedPlacement placement) async {
    final ad = _rewarded;
    if (ad == null || _showing) {
      _loadRewarded();
      return false;
    }
    _rewarded = null;
    _showing = true;
    var earned = false;
    final closed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!closed.isCompleted) closed.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Rewarded show failed: ${error.message}');
        ad.dispose();
        if (!closed.isCompleted) closed.complete();
      },
    );
    try {
      await ad.show(onUserEarnedReward: (_, _) => earned = true);
      await closed.future.timeout(MetaTokens.adShowTimeout, onTimeout: () {});
    } catch (e) {
      debugPrint('Rewarded show error: $e');
    } finally {
      _showing = false;
      _loadRewarded();
    }
    return earned;
  }

  // ── Geçiş ──────────────────────────────────────────────────────

  void _loadInterstitial() {
    if (!_ready || _interstitial != null || _interstitialLoading) return;
    if (ref.read(gameStateProvider).company.removeAds) return;
    _interstitialLoading = true;
    try {
      InterstitialAd.load(
        adUnitId: MetaConfig.interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitialLoading = false;
            _interstitial = ad;
          },
          onAdFailedToLoad: (error) {
            _interstitialLoading = false;
            debugPrint('Interstitial load failed: ${error.message}');
            Timer(MetaTokens.adRetryDelay, _loadInterstitial);
          },
        ),
      );
    } catch (e) {
      _interstitialLoading = false;
      debugPrint('Interstitial load error: $e');
    }
  }

  @override
  Future<void> maybeShowInterstitial() async {
    final state = ref.read(gameStateProvider);
    if (!_policy.shouldShowFor(state) || _showing) return;
    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return;
    }
    _interstitial = null;
    _showing = true;
    final closed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) =>
          ref.read(gameActionsProvider).resetInterstitialCounter(),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!closed.isCompleted) closed.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Interstitial show failed: ${error.message}');
        ad.dispose();
        if (!closed.isCompleted) closed.complete();
      },
    );
    try {
      await ad.show();
      await closed.future.timeout(MetaTokens.adShowTimeout, onTimeout: () {});
    } catch (e) {
      debugPrint('Interstitial show error: $e');
    } finally {
      _showing = false;
      _loadInterstitial();
    }
  }
}
