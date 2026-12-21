import 'package:flutter/foundation.dart';

/// The AdMob identifiers this app is wired to.
///
/// The real ids of this app's own AdMob records (Android and iOS, verified
/// live 2026-12-21, five units each) are pinned as defaults. A
/// `--dart-define` with the fleet variable names can still override them.
/// An id that is missing or malformed turns that format off, rather than
/// shipping a build that looks wired and earns nothing. Each format is
/// judged on its own: one missing unit never disables the others.
///
/// Two fleet-wide switches ride along:
///  * [captureMode] keeps ads off entirely, so a store screenshot can never
///    carry one.
///  * [proofMode] accepts Google's test publisher id, so a proof build can
///    be seen working. It is compiled out of release builds
///    (`!kReleaseMode`), so a store build never uses a test id.
class AdConfig {
  AdConfig._();

  /// Google's test publisher. Real ids never start with this.
  static const String testPublisher = 'ca-app-pub-3940256099942544';

  /// Test unit ids, used only when [proofMode] is on (never in release).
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
    defaultValue: 'ca-app-pub-1953373847953177~7416196139',
  );
  static const String _iosAppId = String.fromEnvironment(
    'ADMOB_APP_ID_IOS',
    defaultValue: 'ca-app-pub-1953373847953177~6176779424',
  );

  static const String _androidBanner = String.fromEnvironment(
    'ADMOB_BANNER_ANDROID',
    defaultValue: 'ca-app-pub-1953373847953177/6368351114',
  );
  static const String _iosBanner = String.fromEnvironment(
    'ADMOB_BANNER_IOS',
    defaultValue: 'ca-app-pub-1953373847953177/2495041944',
  );

  static const String _androidInterstitial = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_ANDROID',
    defaultValue: 'ca-app-pub-1953373847953177/6424191432',
  );
  static const String _iosInterstitial = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_IOS',
    defaultValue: 'ca-app-pub-1953373847953177/8611371078',
  );

  static const String _androidNative = String.fromEnvironment(
    'ADMOB_NATIVE_ANDROID',
    defaultValue: 'ca-app-pub-1953373847953177/6288460060',
  );
  static const String _iosNative = String.fromEnvironment(
    'ADMOB_NATIVE_IOS',
    defaultValue: 'ca-app-pub-1953373847953177/5985207735',
  );

  static const String _androidRewarded = String.fromEnvironment(
    'ADMOB_REWARDED_ANDROID',
    defaultValue: 'ca-app-pub-1953373847953177/3742187771',
  );
  static const String _iosRewarded = String.fromEnvironment(
    'ADMOB_REWARDED_IOS',
    defaultValue: 'ca-app-pub-1953373847953177/9980293060',
  );

  static const String _androidAppOpen = String.fromEnvironment(
    'ADMOB_APP_OPEN_ANDROID',
    defaultValue: 'ca-app-pub-1953373847953177/5111109762',
  );
  static const String _iosAppOpen = String.fromEnvironment(
    'ADMOB_APP_OPEN_IOS',
    defaultValue: 'ca-app-pub-1953373847953177/6505925794',
  );

  static bool get isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static String get appId => _appId(isIos ? _iosAppId : _androidAppId);

  static String get bannerUnitId =>
      _unit(isIos ? _iosBanner : _androidBanner, _testBanner);

  static String get interstitialUnitId => _unit(
        isIos ? _iosInterstitial : _androidInterstitial,
        _testInterstitial,
      );

  static String get nativeUnitId =>
      _unit(isIos ? _iosNative : _androidNative, _testNative);

  static String get rewardedUnitId =>
      _unit(isIos ? _iosRewarded : _androidRewarded, _testRewarded);

  static String get appOpenUnitId =>
      _unit(isIos ? _iosAppOpen : _androidAppOpen, _testAppOpen);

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
  /// A real unit id must be a publisher id and never the test publisher.
  static String _unit(String value, String testValue) {
    if (proofMode) return testValue;
    if (value.isEmpty) return '';
    if (!value.startsWith('ca-app-pub-')) return '';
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
