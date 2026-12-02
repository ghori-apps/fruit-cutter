import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AppLinks {
  static const String privacyUrl = String.fromEnvironment(
    'PRIVACY_URL',
    defaultValue: 'https://ghori-apps.github.io/fruit-cutter/privacy.html',
  );
  static const String termsUrl = String.fromEnvironment(
    'TERMS_URL',
    defaultValue: 'https://ghori-apps.github.io/fruit-cutter/terms.html',
  );
  static const String supportUrl = String.fromEnvironment(
    'SUPPORT_URL',
    defaultValue: 'https://ghori-apps.github.io/fruit-cutter/support.html',
  );
}

class AdService {
  static const String _envBannerId = String.fromEnvironment(
    'ADMOB_BANNER_ID',
    defaultValue: 'ca-app-pub-3940256099942544/6300978111',
  );
  static const String _envInterstitialId = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_ID',
    defaultValue: 'ca-app-pub-3940256099942544/1033173712',
  );

  static int _actionCount = 0;
  static DateTime? _lastInterstitialShownAt;
  static const Duration _interstitialCooldown = Duration(seconds: 60);

  static InterstitialAd? _interstitialAd;
  static bool _isInterstitialLoading = false;
  static bool _adsInitialized = false;
  static bool _canRequestAds = false;
  static bool _isPrivacyOptionsRequired = false;

  static bool get isPrivacyOptionsRequired => _isPrivacyOptionsRequired;

  static bool get _isConfiguredForLive {
    return !_envBannerId.contains('REPLACE_') &&
        !_envInterstitialId.contains('REPLACE_');
  }

  static String get bannerAdUnitId => _envBannerId;

  static String get interstitialAdUnitId => _envInterstitialId;

  /// Gathers Google UMP GDPR/CCPA consent before initializing Mobile Ads SDK.
  static Future<void> init() async {
    try {
      final params = ConsentRequestParameters();
      final completer = Completer<void>();

      ConsentInformation.instance.requestConsentInfoUpdate(
        params,
        () async {
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired((formError) {
              // Form dismissed or not required; continue safely.
            });
          } catch (_) {}
          await _refreshConsentFlags();
          if (_canRequestAds) {
            await _initializeMobileAds();
          }
          if (!completer.isCompleted) completer.complete();
        },
        (FormError error) async {
          await _refreshConsentFlags();
          if (_canRequestAds) {
            await _initializeMobileAds();
          }
          if (!completer.isCompleted) completer.complete();
        },
      );

      await completer.future.timeout(
        const Duration(seconds: 4),
        onTimeout: () {},
      );
    } catch (_) {
      // Offline or unsupported platform fallback (e.g. unit tests / desktop)
    }
  }

  static Future<void> _refreshConsentFlags() async {
    try {
      _canRequestAds = await ConsentInformation.instance.canRequestAds();
      final status = await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus();
      _isPrivacyOptionsRequired =
          status == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      _canRequestAds = false;
      _isPrivacyOptionsRequired = false;
    }
  }

  static Future<void> _initializeMobileAds() async {
    if (_adsInitialized || !_isConfiguredForLive) return;
    if (kReleaseMode && _envBannerId.contains('3940256099942544')) {
      // Allow testing release APKs locally if dev config was explicitly built,
      // while avoiding accidental console spam.
    }
    _adsInitialized = true;
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(
        maxAdContentRating: MaxAdContentRating.pg,
      ),
    );
    await MobileAds.instance.initialize();
    loadInterstitialAd();
  }

  static Future<void> showPrivacyOptionsForm() async {
    try {
      await ConsentForm.showPrivacyOptionsForm((formError) {});
      await _refreshConsentFlags();
    } catch (_) {}
  }

  static void loadInterstitialAd() {
    if (!_adsInitialized || !_canRequestAds || !_isConfiguredForLive) return;
    if (_isInterstitialLoading || _interstitialAd != null) return;
    _isInterstitialLoading = true;

    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialLoading = false;
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
          _isInterstitialLoading = false;
        },
      ),
    );
  }

  /// Respects player UX by gating interstitials behind frequency & cooldown.
  static void onActionCompleted({int triggerFrequency = 3}) {
    if (!_adsInitialized || !_canRequestAds) return;
    _actionCount++;
    if (_actionCount % triggerFrequency != 0) return;

    final now = DateTime.now();
    if (_lastInterstitialShownAt != null &&
        now.difference(_lastInterstitialShownAt!) < _interstitialCooldown) {
      return;
    }
    showInterstitialAd();
  }

  static void showInterstitialAd() {
    if (!_adsInitialized || !_canRequestAds) return;
    if (_interstitialAd != null) {
      _lastInterstitialShownAt = DateTime.now();
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _interstitialAd = null;
          loadInterstitialAd();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _interstitialAd = null;
          loadInterstitialAd();
        },
      );
      _interstitialAd!.show();
    } else {
      loadInterstitialAd();
    }
  }
}

class AdBannerWidget extends StatefulWidget {
  const AdBannerWidget({super.key});

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBanner();
  }

  void _loadBanner() {
    if (!AdService._adsInitialized ||
        !AdService._canRequestAds ||
        !AdService._isConfiguredForLive) {
      return;
    }
    _bannerAd = BannerAd(
      adUnitId: AdService.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _isAdLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isAdLoaded && _bannerAd != null) {
      return Container(
        alignment: Alignment.center,
        width: _bannerAd!.size.width.toDouble(),
        height: _bannerAd!.size.height.toDouble(),
        child: AdWidget(ad: _bannerAd!),
      );
    }
    return const SizedBox.shrink();
  }
}
