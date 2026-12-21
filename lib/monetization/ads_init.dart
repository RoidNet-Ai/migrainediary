import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';
import 'ad_slots.dart';

/// How far the ads path got. The app asks for an ad only in [AdsState.ready].
enum AdsState { unconfigured, consentFailed, consentDenied, initFailed, ready }

/// Consent first, then the ads SDK, awaited and handled.
///
/// A health app may not fire an ad request at someone who has not been asked,
/// and it may not crash or nag when consent cannot be collected. Nothing here
/// throws: an unconfigured, refused or failing build simply runs with ads off.
class AdsInit {
  AdsInit._();

  static final ValueNotifier<bool> adsReady = ValueNotifier<bool>(false);
  static final Completer<void> _ready = Completer<void>();

  static AdsState state = AdsState.unconfigured;
  static String? error;

  static const String logTag = 'AdsInit';

  static String get logLine =>
      error == null ? '$logTag: ${state.name}' : '$logTag: ${state.name} $error';

  static Future<void> whenReady() =>
      adsReady.value ? Future<void>.value() : _ready.future;

  /// True when the person must be able to change their consent choice
  /// (EEA/UK). The settings page shows its privacy-options row only then.
  static Future<bool> privacyOptionsRequired() async {
    if (!AdConfig.isConfigured) return false;
    try {
      final status = await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus();
      return status == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  /// Reopens the consent form so the choice can be changed.
  static Future<void> showPrivacyOptions() async {
    try {
      await ConsentForm.showPrivacyOptionsForm((FormError? e) {
        if (e != null) debugPrint('$logTag: privacy options ${e.message}');
      });
    } catch (e) {
      debugPrint('$logTag: privacy options failed $e');
    }
  }

  static Future<AdsState> start() async {
    adsReady.value = false;
    error = null;
    if (kIsWeb || !AdConfig.isConfigured) {
      state = AdsState.unconfigured;
      debugPrint(logLine);
      _finish();
      return state;
    }
    try {
      final consent = Completer<void>();
      // requestConsentInfoUpdate is void; a missing/failed channel reports
      // through the zone, so guard it or widget tests see an unhandled error.
      runZonedGuarded(
        () {
          ConsentInformation.instance.requestConsentInfoUpdate(
            ConsentRequestParameters(),
            () {
              if (!consent.isCompleted) consent.complete();
            },
            (FormError e) {
              error = e.message;
              if (!consent.isCompleted) consent.complete();
            },
          );
        },
        (Object e, StackTrace st) {
          error = '$e';
          if (!consent.isCompleted) consent.complete();
        },
      );
      await consent.future;

      if (await ConsentInformation.instance.isConsentFormAvailable()) {
        await ConsentForm.loadAndShowConsentFormIfRequired((FormError? e) {
          if (e != null) error = e.message;
        });
      }

      if (!await ConsentInformation.instance.canRequestAds()) {
        // A refusal is a refusal: no ad request is made at all, not a less
        // personal one.
        state = AdsState.consentDenied;
        debugPrint(logLine);
        _finish();
        return state;
      }

      final init = Completer<void>();
      MobileAds.instance.initialize().then((_) {
        if (!init.isCompleted) init.complete();
      }).catchError((Object e) {
        error = '$e';
        if (!init.isCompleted) init.complete();
      });
      await init.future;

      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(
          maxAdContentRating: MaxAdContentRating.pg,
          tagForChildDirectedTreatment:
              TagForChildDirectedTreatment.unspecified,
          tagForUnderAgeOfConsent: TagForUnderAgeOfConsent.unspecified,
        ),
      );
      state = AdsState.ready;
      adsReady.value = true;
      FullscreenAds.preload();
      RewardedAds.preload();
      AppOpenAds.preload();
    } catch (e) {
      error = '$e';
      state = AdsState.initFailed;
      adsReady.value = false;
    }
    debugPrint(logLine);
    _finish();
    return state;
  }

  static void _finish() {
    if (!_ready.isCompleted) _ready.complete();
  }
}
