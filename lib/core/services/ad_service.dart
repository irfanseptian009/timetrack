import 'package:google_mobile_ads/google_mobile_ads.dart';

enum AdTrigger { checkout, reports }

class AdService {
  static const String _bannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _interstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';

  InterstitialAd? _interstitialAd;
  DateTime? _lastShownAt;
  int _shownCount = 0;

  Future<void> initialize() async {
    await MobileAds.instance.initialize();
    _loadInterstitial();
  }

  BannerAd createDashboardBanner({required void Function() onLoaded}) {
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
    if (!_canShowInterstitial()) return;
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
