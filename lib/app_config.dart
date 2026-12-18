/// Every external value the app uses, in one place.
class AppConfig {
  static const String packageName = 'com.roidnet.migrainediary';
  static const String version = '1.0.0';
  static const String niceUrl =
      'https://www.nice.org.uk/guidance/cg150/chapter/Recommendations';
  static const int eightWeekDays = 56;

  /// Medication-overuse flag: NICE CG150 1.1.5 asks about using acute
  /// treatment on more than 10 days a month for triptans, or 15 for simple
  /// analgesics. The app warns above the lower bound rather than diagnosing.
  static const int medicineDaysWarning = 10;
}
