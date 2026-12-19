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
          debugPrint('Ads: banner failed ${error.message}');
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
        onAdLoaded: (ad) => _interstitial = ad,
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
