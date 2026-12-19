import 'package:flutter/foundation.dart';

/// The AdMob identifiers this app is wired to.
///
/// Nothing is hardcoded. Every id arrives at build time as a `--dart-define`
/// value (see `.github/workflows/apk.yml`), using the same variable names the
/// rest of the fleet uses. An id that is missing or malformed turns that
/// format off, rather than shipping a build that looks wired and earns
/// nothing. Each format is judged on its own: one missing unit never disables
/// the others.
///
/// Two fleet-wide switches ride along:
///  * [captureMode] keeps ads off entirely, so a store screenshot can never
///    carry one.
///  * [proofMode] accepts Google's test publisher id, so a proof build can be
///    seen working without a real AdMob record. A store build never sets it.
class AdConfig {
  AdConfig._();

  /// Google's test publisher. Real ids never start with this.
  static const String testPublisher = 'ca-app-pub-3940256099942544';

  /// Test unit ids, used only when [proofMode] is on.
  static const String _testBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testInterstitial =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _testNative = 'ca-app-pub-3940256099942544/2247696110';
  static const String _testRewarded = 'ca-app-pub-3940256099942544/5224354917';
  static const String _testAppOpen = 'ca-app-pub-3940256099942544/9257395921';

  static const bool proofMode =
      bool.fromEnvironment('ADMOB_PROOF') && !kReleaseMode;

  /// Capture builds run with ads off: a store screenshot may not carry an ad.
  static const bool captureMode =
      bool.fromEnvironment('CAPTURE_MODE') && !kReleaseMode;

  static const String _androidAppId = String.fromEnvironment(
    'ADMOB_APP_ID_ANDROID',
  );
  static const String _iosAppId = String.fromEnvironment('ADMOB_APP_ID_IOS');

  static const String _androidBanner = String.fromEnvironment(
    'ADMOB_BANNER_ANDROID',
  );
  static const String _iosBanner = String.fromEnvironment('ADMOB_BANNER_IOS');

  static const String _androidInterstitial = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_ANDROID',
  );
  static const String _iosInterstitial = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_IOS',
  );

  static const String _androidNative = String.fromEnvironment(
    'ADMOB_NATIVE_ANDROID',
  );
  static const String _iosNative = String.fromEnvironment('ADMOB_NATIVE_IOS');

  static const String _androidRewarded = String.fromEnvironment(
    'ADMOB_REWARDED_ANDROID',
  );
  static const String _iosRewarded = String.fromEnvironment(
    'ADMOB_REWARDED_IOS',
  );

  // App-open is spelled two ways across the fleet. Both are read, canonical
  // first, so a value set under either name is never silently ignored.
  static const String _androidAppOpenCanonical = String.fromEnvironment(
    'ADMOB_APP_OPEN_ANDROID',
  );
  static const String _androidAppOpenLegacy = String.fromEnvironment(
    'ADMOB_APPOPEN_ANDROID',
  );
  static const String _iosAppOpenCanonical = String.fromEnvironment(
    'ADMOB_APP_OPEN_IOS',
  );
  static const String _iosAppOpenLegacy = String.fromEnvironment(
    'ADMOB_APPOPEN_IOS',
  );

  static bool get isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static String get appId => _appId(isIos ? _iosAppId : _androidAppId);

  static String get bannerUnitId =>
      _unit(isIos ? _iosBanner : _androidBanner, _testBanner);

  static String get interstitialUnitId =>
      _unit(isIos ? _iosInterstitial : _androidInterstitial, _testInterstitial);

  static String get nativeUnitId =>
      _unit(isIos ? _iosNative : _androidNative, _testNative);

  static String get rewardedUnitId =>
      _unit(isIos ? _iosRewarded : _androidRewarded, _testRewarded);

  static String get appOpenUnitId => _unit(
    isIos
        ? (_iosAppOpenCanonical.isNotEmpty
              ? _iosAppOpenCanonical
              : _iosAppOpenLegacy)
        : (_androidAppOpenCanonical.isNotEmpty
              ? _androidAppOpenCanonical
              : _androidAppOpenLegacy),
    _testAppOpen,
  );

  /// True when the app id and at least one unit id are usable.
  static bool get isConfigured =>
      !captureMode && appId.isNotEmpty && _anyUnitConfigured;

  static bool get _anyUnitConfigured =>
      bannerUnitId.isNotEmpty ||
      interstitialUnitId.isNotEmpty ||
      nativeUnitId.isNotEmpty ||
      rewardedUnitId.isNotEmpty ||
      appOpenUnitId.isNotEmpty;

  /// A unit id, or Google's test id in proof mode, or empty for off.
  static String _unit(String value, String testValue) {
    if (proofMode) return testValue;
    if (value.isEmpty) return '';
    if (!value.startsWith('$testPublisher/')) return '';
    if (value.startsWith(testPublisher)) return '';
    return value;
  }

  /// An app id, or empty. The test publisher is only accepted in proof mode,
  /// and even then it is Google's own test app id.
  static String _appId(String value) {
    if (captureMode) return '';
    if (proofMode) return '$testPublisher~3347511713';
    if (value.isEmpty) return '';
    if (!value.startsWith('ca-app-pub-')) return '';
    if (value.startsWith(testPublisher)) return '';
    return value;
  }
}
