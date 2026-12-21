import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// The purchases this app sells: one lifetime unlock, and the same unlock
/// at a discount price shown only after the first paywall is closed.
///
/// Not a subscription. The app has no server and keeps everything on the
/// phone, so a recurring charge would be a promise it cannot keep. The
/// unlock removes ads for good and opens the analysis (the MIDAS grade on
/// the report and the monthly pattern view). The log, the attack entry, the
/// red-flag screen and the eight-week PDF a doctor asked for stay free
/// forever. A rewarded ad opens the same analysis for 24 hours.
///
/// Fail-closed: if RevenueCat cannot start, paid content stays locked and
/// free content stays open. A cached entitlement still unlocks.
class PurchasesService {
  PurchasesService._();

  /// Matches the entitlement configured in RevenueCat.
  static const String entitlementId = 'pro';

  /// Product ids. Play uses the short id; Apple uses the bundle-prefixed
  /// id. Both unlock the same entitlement.
  static const String lifetimeId = 'pro_lifetime';
  static const String lifetimeDiscountId = 'pro_lifetime_discount';
  static const String appleLifetimeId =
      'com.roidnet.migrainediary.pro_lifetime';
  static const String appleLifetimeDiscountId =
      'com.roidnet.migrainediary.pro_lifetime_discount';

  /// RevenueCat public SDK keys, pinned in code like the rest of the fleet.
  /// A dart-define can still override them in CI.
  static const String _androidKey = String.fromEnvironment(
    'RC_ANDROID_KEY',
    defaultValue: 'goog_OydptinrorQZyHxhnnmFTrlQlBD',
  );
  static const String _iosKey = String.fromEnvironment(
    'RC_IOS_KEY',
    defaultValue: 'appl_xCOwVvjksVOCEImofsZRAhNqYEp',
  );

  static String get _key =>
      defaultTargetPlatform == TargetPlatform.iOS ? _iosKey : _androidKey;

  /// True when the person owns the unlock (paid), or a rewarded unlock is
  /// still running. Ads check this; paid screens check this.
  static final ValueNotifier<bool> supporter = ValueNotifier<bool>(false);

  /// True only for a real purchase, never for a rewarded unlock.
  static final ValueNotifier<bool> paid = ValueNotifier<bool>(false);
  static final ValueNotifier<bool> ready = ValueNotifier<bool>(false);

  static bool get available => _key.isNotEmpty;

  static String? lastError;
  static Offerings? _offerings;
  static DateTime? _rewardedUntil;

  static const String logTag = 'Purchases';

  static bool get rewardedActive =>
      _rewardedUntil != null && DateTime.now().isBefore(_rewardedUntil!);

  static void _syncSupporter() {
    supporter.value = paid.value || rewardedActive;
  }

  static Future<File?> _rewardFile() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      return File('${dir.path}/rewarded_unlock.txt');
    } catch (_) {
      return null;
    }
  }

  static Future<void> _loadRewarded() async {
    try {
      final file = await _rewardFile();
      if (file == null || !await file.exists()) return;
      final raw = (await file.readAsString()).trim();
      final ms = int.tryParse(raw);
      if (ms != null) {
        _rewardedUntil = DateTime.fromMillisecondsSinceEpoch(ms);
      }
    } catch (_) {
      // A broken reward file never unlocks anything.
    }
    _syncSupporter();
  }

  /// Called after a rewarded ad is watched to the end. Opens the analysis
  /// (and removes ads) for 24 hours, on this phone only.
  static Future<void> grantRewardedUnlock() async {
    _rewardedUntil = DateTime.now().add(const Duration(hours: 24));
    _syncSupporter();
    try {
      final file = await _rewardFile();
      await file?.writeAsString(
        '${_rewardedUntil!.millisecondsSinceEpoch}',
      );
    } catch (_) {
      // The in-memory unlock still counts for this session.
    }
    debugPrint('$logTag: rewarded unlock until $_rewardedUntil');
  }

  static Future<void> start() async {
    await _loadRewarded();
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
      paid.value = info.entitlements.active.containsKey(entitlementId);
      _syncSupporter();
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

  static Package? _packageFor(String shortId, String appleId) {
    final current = _offerings?.current;
    if (current == null) return null;
    for (final p in current.availablePackages) {
      final id = p.storeProduct.identifier;
      if (id == shortId || id == appleId) return p;
    }
    return null;
  }

  static Package? get _lifetimePackage =>
      _packageFor(lifetimeId, appleLifetimeId);
  static Package? get _discountPackage =>
      _packageFor(lifetimeDiscountId, appleLifetimeDiscountId);

  /// The price to show, straight from the store, so a Saudi or Turkish user
  /// sees their own currency and their own tax treatment.
  static String? get priceLabel => _lifetimePackage?.storeProduct.priceString;
  static String? get discountPriceLabel =>
      _discountPackage?.storeProduct.priceString;

  /// Returns true when the purchase went through and the entitlement is
  /// live. [discount] buys the discount product instead of the full price.
  static Future<bool> buy({bool discount = false}) async {
    final package = discount ? _discountPackage : _lifetimePackage;
    if (package == null) {
      lastError = 'no offering';
      return false;
    }
    try {
      final result =
          await Purchases.purchase(PurchaseParams.package(package));
      paid.value =
          result.customerInfo.entitlements.active.containsKey(entitlementId);
      _syncSupporter();
      return paid.value;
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
      paid.value = info.entitlements.active.containsKey(entitlementId);
      _syncSupporter();
      return paid.value;
    } catch (e) {
      lastError = '$e';
      debugPrint('$logTag: restore failed $e');
      return false;
    }
  }
}
