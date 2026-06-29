import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService extends ChangeNotifier {
  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;
  RewardedInterstitialAd? _rewardedInterstitialAd;
  AppOpenAd? _appOpenAd;

  bool _isBannerAdReady = false;
  bool _isInterstitialAdReady = false;
  bool _isRewardedInterstitialAdReady = false;
  bool _isAppOpenAdReady = false;

  // Reklam yüklenirken loading gösterimi için
  bool _isRewardedInterstitialLoading = false;

  int _questionCount = 0;
  DateTime? _appOpenLoadTime;

  // ── Production Ad Unit IDs ─────────────────────────────────────────────
  static const String _androidBannerAdUnitId =
      'ca-app-pub-8239080327367611/6507483779';
  static const String _androidInterstitialAdUnitId =
      'ca-app-pub-8239080327367611/4719759386';
  static const String _androidRewardedInterstitialAdUnitId =
      'ca-app-pub-8239080327367611/6979289270';
  static const String _androidAppOpenAdUnitId =
      'ca-app-pub-8239080327367611/8721398745';

  static const String _iosBannerAdUnitId =
      'ca-app-pub-8239080327367611/5124102265';
  static const String _iosInterstitialAdUnitId =
      'ca-app-pub-8239080327367611/7416147122';
  static const String _iosRewardedInterstitialAdUnitId =
      'ca-app-pub-8239080327367611/4789983783';
  static const String _iosAppOpenAdUnitId =
      'ca-app-pub-8239080327367611/1073176617';

  // ── Google resmi test ID'leri (debug modda otomatik kullanılır) ─────────
  static const String _testBannerAdUnitId =
      'ca-app-pub-3940256099942544/2934735716';
  static const String _testInterstitialAdUnitId =
      'ca-app-pub-3940256099942544/4411468910';
  static const String _testRewardedInterstitialAdUnitId =
      'ca-app-pub-3940256099942544/5354046379';
  static const String _testAppOpenAdUnitId =
      'ca-app-pub-3940256099942544/9257395921';

  // ── debug → test ID, release → gerçek ID ──────────────────────────────
  String get _bannerAdUnitId {
    if (kDebugMode) return _testBannerAdUnitId;
    return Platform.isIOS ? _iosBannerAdUnitId : _androidBannerAdUnitId;
  }

  String get _interstitialAdUnitId {
    if (kDebugMode) return _testInterstitialAdUnitId;
    return Platform.isIOS
        ? _iosInterstitialAdUnitId
        : _androidInterstitialAdUnitId;
  }

  String get _rewardedInterstitialAdUnitId {
    if (kDebugMode) return _testRewardedInterstitialAdUnitId;
    return Platform.isIOS
        ? _iosRewardedInterstitialAdUnitId
        : _androidRewardedInterstitialAdUnitId;
  }

  String get _appOpenAdUnitId {
    if (kDebugMode) return _testAppOpenAdUnitId;
    return Platform.isIOS ? _iosAppOpenAdUnitId : _androidAppOpenAdUnitId;
  }

  // ── Getters ────────────────────────────────────────────────────────────
  BannerAd? get bannerAd => _bannerAd;
  bool get isBannerAdReady => _isBannerAdReady;
  bool get isInterstitialAdReady => _isInterstitialAdReady;
  bool get isRewardedInterstitialAdReady => _isRewardedInterstitialAdReady;
  bool get isAppOpenAdReady => _isAppOpenAdReady;
  bool get isRewardedInterstitialLoading => _isRewardedInterstitialLoading;

  /// Hint ve bonus puan butonları bu getter'ı kullanır.
  bool get isRewardedAdReady => _isRewardedInterstitialAdReady;

  // ── Banner: her ekran kendi instance'ını oluşturur ────────────────────
  BannerAd createScreenBannerAd({
    required void Function(BannerAd ad) onLoaded,
    void Function(BannerAd ad, LoadAdError error)? onFailed,
  }) {
    final ad = BannerAd(
      adUnitId: _bannerAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (Ad loadedAd) => onLoaded(loadedAd as BannerAd),
        onAdFailedToLoad: (Ad failedAd, LoadAdError error) {
          failedAd.dispose();
          onFailed?.call(failedAd as BannerAd, error);
          if (kDebugMode) print('Screen banner failed: ${error.message}');
        },
      ),
    );
    ad.load();
    return ad;
  }

  void loadBannerAd() {
    try {
      _bannerAd?.dispose();
      _isBannerAdReady = false;
      _bannerAd = BannerAd(
        adUnitId: _bannerAdUnitId,
        request: const AdRequest(),
        size: AdSize.banner,
        listener: BannerAdListener(
          onAdLoaded: (_) {
            _isBannerAdReady = true;
            notifyListeners();
          },
          onAdFailedToLoad: (ad, err) {
            _isBannerAdReady = false;
            ad.dispose();
            if (kDebugMode) print('Banner failed: ${err.message}');
          },
        ),
      );
      _bannerAd!.load();
    } catch (e) {
      _isBannerAdReady = false;
      if (kDebugMode) print('Banner error: $e');
    }
  }

  void loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialAdReady = true;
          _setInterstitialAdListener();
        },
        onAdFailedToLoad: (error) {
          _isInterstitialAdReady = false;
          if (kDebugMode) print('Interstitial failed: $error');
        },
      ),
    );
  }

  /// Rewarded Interstitial yükleme.
  /// [onLoadFailed]: yükleme başarısız olursa çağrılır — ekranlar bu
  ///   callback ile kullanıcıyı reklamlsız devam ettirebilir.
  void loadRewardedInterstitialAd({VoidCallback? onLoadFailed}) {
    _isRewardedInterstitialLoading = true;
    notifyListeners();

    RewardedInterstitialAd.load(
      adUnitId: _rewardedInterstitialAdUnitId,
      request: const AdRequest(),
      rewardedInterstitialAdLoadCallback: RewardedInterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedInterstitialAd = ad;
          _isRewardedInterstitialAdReady = true;
          _isRewardedInterstitialLoading = false;
          _setRewardedInterstitialAdListener();
          notifyListeners();
          if (kDebugMode) print('RewardedInterstitial loaded');
        },
        onAdFailedToLoad: (error) {
          _isRewardedInterstitialAdReady = false;
          _isRewardedInterstitialLoading = false;
          notifyListeners();
          if (kDebugMode) print('RewardedInterstitial failed: $error');
          onLoadFailed?.call();
        },
      ),
    );
  }

  void loadAppOpenAd() {
    AppOpenAd.load(
      adUnitId: _appOpenAdUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenAd = ad;
          _isAppOpenAdReady = true;
          _appOpenLoadTime = DateTime.now();
          _setAppOpenAdListener();
          if (kDebugMode) print('AppOpen loaded');
        },
        onAdFailedToLoad: (error) {
          _isAppOpenAdReady = false;
          if (kDebugMode) print('AppOpen failed: $error');
        },
      ),
    );
  }

  void _setInterstitialAdListener() {
    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _isInterstitialAdReady = false;
        loadInterstitialAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _isInterstitialAdReady = false;
        loadInterstitialAd();
        if (kDebugMode) print('Interstitial show failed: $error');
      },
    );
  }

  void _setRewardedInterstitialAdListener() {
    _rewardedInterstitialAd!.fullScreenContentCallback =
        FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _isRewardedInterstitialAdReady = false;
        loadRewardedInterstitialAd(); // sessiz retry — bir sonraki tap için hazırla
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _isRewardedInterstitialAdReady = false;
        loadRewardedInterstitialAd();
        if (kDebugMode) print('RewardedInterstitial show failed: $error');
      },
    );
  }

  void _setAppOpenAdListener() {
    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _isAppOpenAdReady = false;
        loadAppOpenAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _isAppOpenAdReady = false;
        loadAppOpenAd();
      },
    );
  }

  void showInterstitialAd() {
    _questionCount++;
    if (_questionCount % 3 == 0 &&
        _isInterstitialAdReady &&
        _interstitialAd != null) {
      _interstitialAd!.show();
    }
  }

  /// Hint için kullanılır. Reklam hazır değilse [false] döner;
  /// çağıran ekran bu durumda hint'i reklamlsız verebilir.
  Future<bool> showRewardedAd({
    required VoidCallback onRewardEarned,
    VoidCallback? onAdClosed,
  }) {
    return showRewardedInterstitialAd(
      onRewardEarned: onRewardEarned,
      onAdClosed: onAdClosed,
    );
  }

  Future<bool> showRewardedInterstitialAd({
    required VoidCallback onRewardEarned,
    VoidCallback? onAdClosed,
  }) async {
    if (!_isRewardedInterstitialAdReady || _rewardedInterstitialAd == null) {
      if (kDebugMode) print('RewardedInterstitial not ready');
      return false;
    }

    bool rewardEarned = false;
    await _rewardedInterstitialAd!.show(
      onUserEarnedReward: (_, reward) {
        rewardEarned = true;
        onRewardEarned();
        if (kDebugMode) {
          print('Reward earned: ${reward.amount} ${reward.type}');
        }
      },
    );
    onAdClosed?.call();
    return rewardEarned;
  }

  void showAppOpenAd() {
    if (_isAppOpenAdReady &&
        _appOpenAd != null &&
        _wasLoadTimeLessThanNHoursAgo(4)) {
      _appOpenAd!.show();
    }
  }

  bool _wasLoadTimeLessThanNHoursAgo(int numHours) {
    final now = DateTime.now();
    final loadTime = _appOpenLoadTime ?? now;
    return now.difference(loadTime).inHours < numHours;
  }

  void resetQuestionCount() => _questionCount = 0;

  void initializeAds() {
    loadBannerAd();
    loadInterstitialAd();
    loadRewardedInterstitialAd();
    loadAppOpenAd();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
    _rewardedInterstitialAd?.dispose();
    _appOpenAd?.dispose();
    super.dispose();
  }
}
