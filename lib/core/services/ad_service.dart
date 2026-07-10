import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

enum AdTrigger { checkout, reports, photoExport }

/// Wraps AdMob plus Google's User Messaging Platform (UMP) consent flow.
///
/// Google requires apps monetizing with AdMob to gather consent (GDPR in the
/// EEA/UK, and US state privacy laws) *before* any ad request. [initialize]
/// runs that flow first; the Mobile Ads SDK is only initialized — and ads are
/// only ever requested — once [ConsentInformation.canRequestAds] confirms
/// it's allowed. On a slow/offline connection (this app is offline-first),
/// the flow degrades gracefully: ads simply stay off for that session
/// instead of blocking app startup.
class AdService {
  /// Ads are OFF for the first Play Store submission — the IDs below are
  /// still Google's public sample/test IDs, not this app's real AdMob
  /// account. Flip to `true` and replace `_bannerAdUnitId` /
  /// `_interstitialAdUnitId` (and the AdMob App ID in
  /// android/app/src/main/AndroidManifest.xml + ios/Runner/Info.plist) with
  /// real values from your AdMob console before re-enabling.
  static const bool adsEnabled = false;

  static const String _bannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111'; // TODO: real banner unit ID
  static const String _interstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712'; // TODO: real interstitial unit ID

  InterstitialAd? _interstitialAd;
  DateTime? _lastShownAt;
  int _shownCount = 0;
  bool _adsReady = false;

  Future<void> initialize() async {
    if (!adsEnabled) return;
    final completer = Completer<void>();
    void finish() {
      if (!completer.isCompleted) completer.complete();
    }

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () {
        ConsentForm.loadAndShowConsentFormIfRequired((_) async {
          await _finishInitialize();
          finish();
        });
      },
      (_) async {
        // Consent info couldn't be fetched (e.g. offline) — proceed without
        // ads this session rather than blocking the app on startup.
        await _finishInitialize();
        finish();
      },
    );

    return completer.future;
  }

  Future<void> _finishInitialize() async {
    _adsReady = await ConsentInformation.instance.canRequestAds();
    if (!_adsReady) return;
    await MobileAds.instance.initialize();
    _loadInterstitial();
  }

  /// Whether Google requires a persistent "privacy options" entry point right
  /// now (shown as a Settings row wired to [showPrivacyOptionsForm]).
  Future<bool> get privacyOptionsRequired async {
    if (!adsEnabled) return false;
    final status =
        await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
    return status == PrivacyOptionsRequirementStatus.required;
  }

  /// Re-opens the consent form so the user can change their ad-privacy
  /// choice at any time — required by Google once consent has been gathered.
  Future<void> showPrivacyOptionsForm() {
    if (!adsEnabled) return Future.value();
    final completer = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((_) {
      if (!completer.isCompleted) completer.complete();
    });
    return completer.future;
  }

  BannerAd? createDashboardBanner({required void Function() onLoaded}) {
    if (!_adsReady) return null;
    final ad = BannerAd(
      size: AdSize.banner,
      adUnitId: _bannerAdUnitId,
      listener: BannerAdListener(
        onAdLoaded: (_) => onLoaded(),
        onAdFailedToLoad: (ad, _) => ad.dispose(),
      ),
      request: const AdRequest(),
    );

    ad.load();
    return ad;
  }

  Future<void> tryShowInterstitial(AdTrigger trigger) async {
    if (!_adsReady || !_canShowInterstitial()) return;
    final ad = _interstitialAd;
    if (ad == null) {
      _loadInterstitial();
      return;
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _loadInterstitial();
      },
    );

    ad.show();
    _shownCount += 1;
    _lastShownAt = DateTime.now();
    _interstitialAd = null;
  }

  bool _canShowInterstitial() {
    if (_shownCount >= 5) return false;
    if (_lastShownAt == null) return true;
    return DateTime.now().difference(_lastShownAt!) >
        const Duration(minutes: 2);
  }

  void _loadInterstitial() {
    if (!_adsReady) return;
    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (_) => _interstitialAd = null,
      ),
    );
  }
}
