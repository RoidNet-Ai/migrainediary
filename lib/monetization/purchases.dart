import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// The one purchase this app sells: a one-time supporter unlock.
///
/// Not a subscription. The app has no server and keeps everything on the
/// phone, so a recurring charge would be a promise it cannot keep. The unlock
/// removes ads for good and adds the analysis (the MIDAS grade on the report
/// and the monthly pattern view). The log, the attack entry, the red-flag
/// screen and the eight-week PDF a doctor asked for stay free forever.
class PurchasesService {
  PurchasesService._();

  /// Matches the entitlement configured in RevenueCat.
  static const String entitlementId = 'supporter';

  /// The non-consumable product id in both stores.
  static const String productId = 'migraine_supporter';

  /// The key arrives from CI as the same `RC_ANDROID_KEY` / `RC_IOS_KEY`
  /// dart-defines the rest of the fleet builds with. Empty means the store
  /// path is off and the app behaves as if nothing were for sale.
  static const String _androidKey = String.fromEnvironment('RC_ANDROID_KEY');
  static const String _iosKey = String.fromEnvironment('RC_IOS_KEY');

  static String get _key =>
      defaultTargetPlatform == TargetPlatform.iOS ? _iosKey : _androidKey;

  static final ValueNotifier<bool> supporter = ValueNotifier<bool>(false);
  static final ValueNotifier<bool> ready = ValueNotifier<bool>(false);

  static bool get available => _key.isNotEmpty;

  static String? lastError;
  static Offerings? _offerings;

  static const String logTag = 'Purchases';

  static Future<void> start() async {
    if (!available) {
      debugPrint('$logTag: no key, store path off');
      return;
    }
    try {
      await Purchases.setLogLevel(
        kDebugMode ? LogLevel.debug : LogLevel.warn,
      );
      await Purchases.configure(PurchasesConfiguration(_key));
      ready.value = true;
      await refresh();
      unawaited(_loadOfferings());
    } catch (e) {
      lastError = '$e';
      debugPrint('$logTag: configure failed $e');
    }
  }

  /// Reads the cached customer info. Works offline from RevenueCat's cache,
  /// so a supporter stays a supporter on a plane.
  static Future<void> refresh() async {
    if (!ready.value) return;
    try {
      final info = await Purchases.getCustomerInfo();
      supporter.value = info.entitlements.active.containsKey(entitlementId);
    } catch (e) {
      debugPrint('$logTag: customer info failed $e');
    }
  }

  static Future<void> _loadOfferings() async {
    try {
      _offerings = await Purchases.getOfferings();
    } catch (e) {
      debugPrint('$logTag: offerings failed $e');
    }
  }

  /// The price to show, straight from the store, so a Saudi or Turkish user
  /// sees their own currency and their own tax treatment.
  static String? get priceLabel {
    final package = _package;
    if (package == null) return null;
    return package.storeProduct.priceString;
  }

  static Package? get _package {
    final current = _offerings?.current;
    if (current == null) return null;
    for (final p in current.availablePackages) {
      if (p.storeProduct.identifier == productId) return p;
    }
    return current.availablePackages.isEmpty
        ? null
        : current.availablePackages.first;
  }

  /// Returns true when the purchase went through and the entitlement is live.
  static Future<bool> buy() async {
    final package = _package;
    if (package == null) {
      lastError = 'no offering';
      return false;
    }
    try {
      final result =
          await Purchases.purchase(PurchaseParams.package(package));
      supporter.value =
          result.customerInfo.entitlements.active.containsKey(entitlementId);
      return supporter.value;
    } on PlatformException catch (e) {
      // A cancel is not an error worth showing.
      lastError = e.code == '1' ? null : e.message;
      debugPrint('$logTag: purchase failed ${e.code} ${e.message}');
      return false;
    } catch (e) {
      lastError = '$e';
      debugPrint('$logTag: purchase failed $e');
      return false;
    }
  }

  static Future<bool> restore() async {
    if (!ready.value) return false;
    try {
      final info = await Purchases.restorePurchases();
      supporter.value = info.entitlements.active.containsKey(entitlementId);
      return supporter.value;
    } catch (e) {
      lastError = '$e';
      debugPrint('$logTag: restore failed $e');
      return false;
    }
  }
}
