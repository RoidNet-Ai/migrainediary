import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../ui/theme.dart';
import 'ad_config.dart';
import 'ads_init.dart';
import 'purchases.dart';

/// Where an ad may and may not go in a health app.
///
/// Rules this file enforces:
///  * never beside a symptom entry, a severity dial, a red-flag warning or the
///    doctor report: an ad next to "call an ambulance" is obscene;
///  * never for a supporter;
///  * never in a capture build, so a store screenshot carries no ad;
///  * never before consent, and never after a refusal;
///  * never in a loop, and never more than one full-screen ad per session.

/// A banner that takes no space at all until it has a loaded ad to show.
class BannerAdBar extends StatefulWidget {
  const BannerAdBar({super.key, this.margin = EdgeInsets.zero});

  final EdgeInsets margin;

  @override
  State<BannerAdBar> createState() => _BannerAdBarState();
}

class _BannerAdBarState extends State<BannerAdBar> {
  BannerAd? _ad;
  bool _loaded = false;

  /// Configured and not a supporter: this is where consent is asked for, on
  /// the first screen that could carry an ad, not on a cold launch.
  bool get _configured =>
      AdConfig.isConfigured && !PurchasesService.supporter.value;

  bool get _wanted => _configured && AdsInit.adsReady.value;

  @override
  void initState() {
    super.initState();
    AdsInit.adsReady.addListener(_onAdsState);
    PurchasesService.supporter.addListener(_onAdsState);
    if (_configured && !AdsInit.adsReady.value) {
      unawaited(AdsInit.start());
    }
    if (_wanted) _load();
  }

  void _onAdsState() {
    if (!mounted) return;
    if (_wanted && _ad == null) {
      _load();
    } else if (!_wanted && _ad != null) {
      _ad!.dispose();
      _ad = null;
      setState(() => _loaded = false);
    }
  }

  void _load() {
    final unitId = AdConfig.bannerUnitId;
    if (unitId.isEmpty) return;
    final ad = BannerAd(
      adUnitId: unitId,
      size: AdSize.banner,
      request: const AdRequest(nonPersonalizedAds: true),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          debugPrint('Ads: banner loaded');
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _ad = ad as BannerAd;
            _loaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Ads: banner failed ${error.code} ${error.message}');
          ad.dispose();
        },
      ),
    );
    ad.load();
  }

  @override
  void dispose() {
    AdsInit.adsReady.removeListener(_onAdsState);
    PurchasesService.supporter.removeListener(_onAdsState);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _ad == null) return const SizedBox.shrink();
    return Padding(
      padding: widget.margin,
      child: Center(
        child: SizedBox(
          width: _ad!.size.width.toDouble(),
          height: _ad!.size.height.toDouble(),
          child: AdWidget(ad: _ad!),
        ),
      ),
    );
  }
}

/// One full-screen ad, at a deliberate moment, never twice in a row.
class FullscreenAds {
  FullscreenAds._();

  static InterstitialAd? _interstitial;
  static DateTime? _lastShown;
  static bool _shownThisSession = false;

  static const Duration _cooldown = Duration(minutes: 10);

  static bool get _allowed =>
      AdConfig.isConfigured &&
      AdsInit.adsReady.value &&
      !PurchasesService.supporter.value &&
      !_shownThisSession &&
      (_lastShown == null || DateTime.now().difference(_lastShown!) > _cooldown);

  /// Warms one up. Called when a screen settles, so the ad is ready without
  /// making anyone wait.
  static void preload() {
    if (!_allowed || _interstitial != null) return;
    final unitId = AdConfig.interstitialUnitId;
    if (unitId.isEmpty) return;
    InterstitialAd.load(
      adUnitId: unitId,
      request: const AdRequest(nonPersonalizedAds: true),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) { debugPrint('Ads: interstitial loaded'); _interstitial = ad; },
        onAdFailedToLoad: (error) =>
            debugPrint('Ads: interstitial failed ${error.message}'),
      ),
    );
  }

  /// Shows the warmed ad if everything still allows it. Returns whether it
  /// was shown, so the caller can decide to continue either way.
  static Future<bool> maybeShow() async {
    if (!_allowed) return false;
    final ad = _interstitial;
    if (ad == null) {
      preload();
      return false;
    }
    _interstitial = null;
    final shown = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) =>
          debugPrint('Ads: interstitial shown'),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!shown.isCompleted) shown.complete(true);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        debugPrint('Ads: interstitial show failed ${error.message}');
        if (!shown.isCompleted) shown.complete(false);
      },
    );
    _shownThisSession = true;
    _lastShown = DateTime.now();
    await ad.show();
    return shown.future;
  }
}

/// A quiet strip at the bottom of a page that carries the banner, with the
/// page's own background behind it so it never looks bolted on.
class AdFooter extends StatelessWidget {
  const AdFooter({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AdConfig.isConfigured) return const SizedBox.shrink();
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.only(bottom: Gap.xs, top: Gap.xs),
      child: const BannerAdBar(),
    );
  }
}

/// A native ad inside a list, labelled "Ad" by the platform factory
/// (Android Kotlin / iOS Swift, both with a real MediaView). Collapses to
/// nothing while loading, on no-fill, and for supporters.
class NativeAdCard extends StatefulWidget {
  const NativeAdCard({super.key});

  @override
  State<NativeAdCard> createState() => _NativeAdCardState();
}

class _NativeAdCardState extends State<NativeAdCard> {
  NativeAd? _ad;
  bool _loaded = false;

  bool get _wanted =>
      AdConfig.isConfigured &&
      AdsInit.adsReady.value &&
      !PurchasesService.supporter.value;

  @override
  void initState() {
    super.initState();
    AdsInit.adsReady.addListener(_onState);
    PurchasesService.supporter.addListener(_onState);
    if (_wanted) _load();
  }

  void _onState() {
    if (!mounted) return;
    if (_wanted && _ad == null) {
      _load();
    } else if (!_wanted && _ad != null) {
      _ad!.dispose();
      _ad = null;
      setState(() => _loaded = false);
    }
  }

  void _load() {
    final unitId = AdConfig.nativeUnitId;
    if (unitId.isEmpty) return;
    final ad = NativeAd(
      adUnitId: unitId,
      factoryId: 'listTile',
      request: const AdRequest(nonPersonalizedAds: true),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          debugPrint('Ads: native loaded');
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _ad = ad as NativeAd;
            _loaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Ads: native failed ${error.code} ${error.message}');
          ad.dispose();
        },
        onAdImpression: (ad) => debugPrint('Ads: native shown'),
      ),
    );
    ad.load();
  }

  @override
  void dispose() {
    AdsInit.adsReady.removeListener(_onState);
    PurchasesService.supporter.removeListener(_onState);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _ad == null) return const SizedBox.shrink();
    return Card(
      margin: EdgeInsets.zero,
      child: SizedBox(height: 320, child: AdWidget(ad: _ad!)),
    );
  }
}

/// Rewarded: the person chooses to watch, and the reward is real — the
/// analysis opens for 24 hours. Never forced, never fake.
class RewardedAds {
  RewardedAds._();

  static RewardedAd? _ad;
  static bool _loading = false;

  static bool get _allowed =>
      AdConfig.isConfigured &&
      AdsInit.adsReady.value &&
      !PurchasesService.paid.value;

  static void preload() {
    if (!_allowed || _ad != null || _loading) return;
    final unitId = AdConfig.rewardedUnitId;
    if (unitId.isEmpty) return;
    _loading = true;
    RewardedAd.load(
      adUnitId: unitId,
      request: const AdRequest(nonPersonalizedAds: true),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint('Ads: rewarded loaded');
          _loading = false;
          _ad = ad;
        },
        onAdFailedToLoad: (error) {
          debugPrint('Ads: rewarded failed ${error.code} ${error.message}');
          _loading = false;
        },
      ),
    );
  }

  /// Shows the rewarded ad. Returns true only when the reward was earned.
  static Future<bool> show() async {
    if (!_allowed) return false;
    final ad = _ad;
    if (ad == null) {
      preload();
      return false;
    }
    _ad = null;
    var earned = false;
    final done = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) =>
          debugPrint('Ads: rewarded shown'),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        preload();
        if (!done.isCompleted) done.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        debugPrint('Ads: rewarded show failed ${error.message}');
        if (!done.isCompleted) done.complete(false);
      },
    );
    await ad.show(
      onUserEarnedReward: (ad, reward) {
        earned = true;
        debugPrint('Ads: rewarded earned ${reward.amount} ${reward.type}');
        unawaited(PurchasesService.grantRewardedUnlock());
      },
    );
    return done.future;
  }
}

/// App-open: only on return from background, never on cold launch, never
/// for supporters, with a cooldown and the 4-hour expiry Google requires.
class AppOpenAds {
  AppOpenAds._();

  static AppOpenAd? _ad;
  static DateTime? _loadedAt;
  static DateTime? _lastShown;
  static bool _loading = false;
  static bool _showing = false;

  static bool get _allowed =>
      AdConfig.isConfigured &&
      AdsInit.adsReady.value &&
      !PurchasesService.supporter.value &&
      !_showing &&
      (_lastShown == null ||
          DateTime.now().difference(_lastShown!) >
              const Duration(minutes: 5));

  static void preload() {
    if (!_allowed || _ad != null || _loading) return;
    final unitId = AdConfig.appOpenUnitId;
    if (unitId.isEmpty) return;
    _loading = true;
    AppOpenAd.load(
      adUnitId: unitId,
      request: const AdRequest(nonPersonalizedAds: true),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint('Ads: appopen loaded');
          _loading = false;
          _ad = ad;
          _loadedAt = DateTime.now();
        },
        onAdFailedToLoad: (error) {
          debugPrint('Ads: appopen failed ${error.code} ${error.message}');
          _loading = false;
        },
      ),
    );
  }

  static void onResumed() {
    if (!_allowed) return;
    final ad = _ad;
    if (ad == null) {
      preload();
      return;
    }
    if (_loadedAt != null &&
        DateTime.now().difference(_loadedAt!) > const Duration(hours: 4)) {
      ad.dispose();
      _ad = null;
      preload();
      return;
    }
    _ad = null;
    _showing = true;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) =>
          debugPrint('Ads: appopen shown'),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _showing = false;
        _lastShown = DateTime.now();
        preload();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _showing = false;
        debugPrint('Ads: appopen show failed ${error.message}');
        preload();
      },
    );
    unawaited(ad.show());
  }
}
