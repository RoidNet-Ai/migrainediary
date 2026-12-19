/// Every external value the app uses, in one place.
class AppConfig {
  static const String packageName = 'com.roidnet.migrainediary';
  static const String version = '1.0.0';
  static const String niceUrl =
      'https://www.nice.org.uk/guidance/cg150/chapter/Recommendations';
  static const int eightWeekDays = 56;

  /// The published MIDAS questionnaire: Stewart, Lipton, Dowson and Sawyer,
  /// Neurology 2001;56(suppl 1):S20-S28.
  static const String midasUrl =
      'https://doi.org/10.1212/WNL.56.suppl_1.S20';

  /// ICHD-3 section 8.2, medication-overuse headache: the class-by-class
  /// day thresholds the counter uses.
  static const String ichdUrl =
      'https://ichd-3.org/8-headache-attributed-to-a-substance-or-its-withdrawal/8-2-medication-overuse-headache-moh/';

  /// The published privacy policy and terms, one per language. The Arabic
  /// build opens the Arabic page: a policy in a language the reader did not
  /// choose is a policy they cannot check.
  static const String privacyAr =
      'https://roidnet-ai.github.io/roidnet-dashboard/legal/apps/privacy/ar/';
  static const String privacyEn =
      'https://roidnet-ai.github.io/roidnet-dashboard/legal/apps/privacy/en/';
  static const String termsAr =
      'https://roidnet-ai.github.io/roidnet-dashboard/legal/apps/terms/ar/';
  static const String termsEn =
      'https://roidnet-ai.github.io/roidnet-dashboard/legal/apps/terms/en/';

  static String privacy(bool arabic) => arabic ? privacyAr : privacyEn;
  static String terms(bool arabic) => arabic ? termsAr : termsEn;

  /// Medication-overuse flag: NICE CG150 1.1.5 asks about using acute
  /// treatment on more than 10 days a month for triptans, or 15 for simple
  /// analgesics. The app warns above the lower bound rather than diagnosing.
  static const int medicineDaysWarning = 10;
}
