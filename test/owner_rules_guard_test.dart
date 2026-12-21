import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String read(String path) => File(path).readAsStringSync();

void main() {
  test('ads: real ids pinned, non-personalized, no ATT', () {
    final config = read('lib/monetization/ad_config.dart');
    expect(config, contains('ca-app-pub-1953373847953177~7416196139'));
    expect(config, contains('ca-app-pub-1953373847953177~6176779424'));
    final slots = read('lib/monetization/ad_slots.dart');
    expect('nonPersonalizedAds: true'.allMatches(slots).length,
        greaterThanOrEqualTo(5));
    final all = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => f.readAsStringSync())
        .join();
    expect(all, isNot(contains('requestTrackingAuthorization')));
    expect(all, isNot(contains('AppTrackingTransparency')));
  });

  test('ios privacy: 9 types, no tracking, no usage description', () {
    final manifest = read('ios/Runner/PrivacyInfo.xcprivacy');
    expect('<key>NSPrivacyCollectedDataType</key>'.allMatches(manifest).length,
        greaterThanOrEqualTo(9));
    expect(manifest, contains('<key>NSPrivacyTracking</key>'));
    final plist = read('ios/Runner/Info.plist');
    expect(plist, isNot(contains('NSUserTrackingUsageDescription')));
    for (final loc in ['en', 'ar']) {
      final strings = read('ios/Runner/$loc.lproj/InfoPlist.strings');
      expect(strings, isNot(contains('NSUserTrackingUsageDescription')));
    }
  });

  test('latin digits only in l10n, no turkish number in lib', () {
    for (final arb in ['lib/l10n/app_en.arb', 'lib/l10n/app_ar.arb']) {
      final text = read(arb);
      expect(RegExp(r'[٠-٩]').hasMatch(text), isFalse, reason: arb);
    }
    final all = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => f.readAsStringSync())
        .join();
    expect(all, isNot(contains('905510185488')));
    expect(all, isNot(contains('+90')));
  });

  test('products: lifetime + discount, pro entitlement', () {
    final purchases = read('lib/monetization/purchases.dart');
    expect(purchases, contains("entitlementId = 'pro'"));
    expect(purchases, contains('pro_lifetime'));
    expect(purchases, contains('pro_lifetime_discount'));
  });
}
