// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Migraine Diary';

  @override
  String get appTagline => 'A headache log with a report your doctor can read';

  @override
  String get navHome => 'Diary';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navReport => 'Report';

  @override
  String get navSettings => 'Settings';

  @override
  String get startAttack => 'Start an attack';

  @override
  String get startAttackHint =>
      'One tap saves the start time. Add the details when you can.';

  @override
  String get ongoingAttack => 'Attack in progress';

  @override
  String ongoingSince(String time) {
    return 'Since $time';
  }

  @override
  String get endAttack => 'End attack';

  @override
  String get openEntry => 'Add details';

  @override
  String get today => 'Today';

  @override
  String get last7Days => 'Last 7 days';

  @override
  String get attacksCount => 'Attacks';

  @override
  String get daysWithHeadache => 'Days with headache';

  @override
  String get eightWeekTitle => 'Eight-week record';

  @override
  String get eightWeekSub =>
      'NICE CG150 asks for at least eight weeks of entries before a diary is used to aid diagnosis.';

  @override
  String get completion => 'Completion';

  @override
  String daysLogged(int done, int total) {
    return '$done of $total days logged';
  }

  @override
  String get readyForDoctor => 'Your record is ready to take to a doctor';

  @override
  String get readyBody =>
      'You have eight weeks of entries. Open the report and save the PDF.';

  @override
  String daysToGo(int n) {
    return '$n days left in the eight weeks';
  }

  @override
  String get recentEntries => 'Recent entries';

  @override
  String get noEntries => 'No entries yet';

  @override
  String get noEntriesBody =>
      'Start an attack, or log one you remember, and it appears here.';

  @override
  String get logPastAttack => 'Log a past attack';

  @override
  String get viewCalendar => 'Calendar';

  @override
  String get viewReport => 'Report';

  @override
  String get redFlags => 'Urgent signs';

  @override
  String get sources => 'Sources';

  @override
  String get settings => 'Settings';

  @override
  String get newEntry => 'New entry';

  @override
  String get editEntry => 'Edit entry';

  @override
  String get severity => 'Severity';

  @override
  String get severityHint => '1 is mild, 10 is the worst you have had';

  @override
  String get severityMild => 'Mild';

  @override
  String get severityModerate => 'Moderate';

  @override
  String get severitySevere => 'Severe';

  @override
  String get startTime => 'Started';

  @override
  String get endTime => 'Ended';

  @override
  String get duration => 'Duration';

  @override
  String get stillOngoing => 'Still ongoing';

  @override
  String get notEnded => 'Not ended';

  @override
  String get symptoms => 'Associated symptoms';

  @override
  String get symptomsHint => 'Pick every one that applied';

  @override
  String get medicines => 'Medicines taken';

  @override
  String get medicinesHint =>
      'Include anything you bought without a prescription';

  @override
  String get addMedicine => 'Add a medicine';

  @override
  String get medicineName => 'Name';

  @override
  String get dose => 'Dose';

  @override
  String get prescribed => 'Prescribed';

  @override
  String get overTheCounter => 'Over the counter';

  @override
  String get remove => 'Remove';

  @override
  String get triggers => 'Possible triggers';

  @override
  String get triggersHint => 'What was different in the hours before';

  @override
  String get menstrual => 'Relation to your period';

  @override
  String get menstrualNone => 'Not related';

  @override
  String get menstrualBefore => 'Before';

  @override
  String get menstrualDuring => 'During';

  @override
  String get menstrualAfter => 'After';

  @override
  String get menstrualUnsure => 'Not sure';

  @override
  String get notes => 'Notes';

  @override
  String get notesHint => 'Anything else worth remembering';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get deleteEntryTitle => 'Delete this entry?';

  @override
  String get deleteEntryBody =>
      'It is removed from this phone and cannot be restored.';

  @override
  String get saved => 'Saved';

  @override
  String get requiredSeverity => 'Choose a severity to save';

  @override
  String get reportTitle => 'Doctor report';

  @override
  String get reportSub =>
      'Built in the order NICE CG150 asks for: frequency, duration and severity, associated symptoms, every medicine, precipitants, and the menstrual link.';

  @override
  String get period => 'Period';

  @override
  String get last8Weeks => '8 weeks';

  @override
  String get last3Months => '3 months';

  @override
  String get allTime => 'All';

  @override
  String get frequency => 'Frequency';

  @override
  String perWeek(String n) {
    return '$n per week';
  }

  @override
  String perMonth(String n) {
    return '$n per month';
  }

  @override
  String get averageSeverity => 'Average severity';

  @override
  String get averageDuration => 'Average duration';

  @override
  String get totalAttacks => 'Attacks in period';

  @override
  String get medicineDays => 'Days with medicine';

  @override
  String medicineOveruse(int n) {
    return 'Medicine use is high: $n days in the last month. Ask a doctor about medication overuse.';
  }

  @override
  String get topSymptoms => 'Most reported symptoms';

  @override
  String get topTriggers => 'Most reported triggers';

  @override
  String get menstrualPattern => 'Menstrual pattern';

  @override
  String get notEnoughData => 'Not enough entries in this period';

  @override
  String get exportPdf => 'Save PDF';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get exportFailed => 'Could not create the file';

  @override
  String get reportFooter =>
      'Recorded with Migraine Diary. This is a patient-kept log, not a diagnosis.';

  @override
  String get redFlagsTitle => 'When a headache needs urgent assessment';

  @override
  String get redFlagsIntro =>
      'NICE CG150 recommendation 1.1.1 lists features that need assessment rather than a diary entry. If any of these apply to you now, get medical help urgently.';

  @override
  String get redFlag1 => 'Worsening headache with fever';

  @override
  String get redFlag2 =>
      'Sudden headache that reaches maximum intensity within 5 minutes';

  @override
  String get redFlag3 => 'New-onset neurological deficit';

  @override
  String get redFlag4 => 'New-onset cognitive dysfunction';

  @override
  String get redFlag5 => 'Change in personality';

  @override
  String get redFlag6 => 'Impaired level of consciousness';

  @override
  String get redFlag7 =>
      'Recent head trauma, typically within the past 3 months';

  @override
  String get redFlag8 => 'Headache triggered by cough, straining or sneeze';

  @override
  String get redFlag9 => 'Headache triggered by exercise';

  @override
  String get redFlag10 => 'Headache that changes with posture';

  @override
  String get redFlag11 => 'Symptoms suggesting giant cell arteritis';

  @override
  String get redFlag12 => 'Symptoms and signs of acute narrow angle glaucoma';

  @override
  String get redFlag13 =>
      'A substantial change in the characteristics of your headache';

  @override
  String get redFlagQuote =>
      'Quote: NICE CG150, recommendation 1.1.1, last updated 3 June 2025.';

  @override
  String get redFlagsAction =>
      'Contact your doctor or emergency services now. Do not wait for the diary to fill.';

  @override
  String get notDiagnosis =>
      'This app does not diagnose anything. It only keeps your record.';

  @override
  String get sourcesTitle => 'Sources';

  @override
  String get sourceNice =>
      'NICE CG150, Headaches in over 12s: diagnosis and management. Recommendations 1.1.1 and 1.1.4. Last updated 3 June 2025.';

  @override
  String get sourcePlay =>
      'Health apps declare their function and publish a privacy policy.';

  @override
  String get privacyTitle => 'Your data';

  @override
  String get privacyBody =>
      'Everything you enter stays on this phone. No account, no cloud, no analytics. Nothing leaves the device unless you export it yourself. Ads are only requested after you consent, and supporting the app removes them for good.';

  @override
  String get privacyPolicyPending =>
      'Privacy policy: roidnet.com/links/app-privacy.html';

  @override
  String get notMedicalDevice =>
      'This app is not a medical device and does not diagnose, treat, cure or prevent any condition.';

  @override
  String get consultDoctor =>
      'Talk to a healthcare professional about your headaches.';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsArabic => 'العربية';

  @override
  String get settingsEnglish => 'English';

  @override
  String get settingsMenstrual => 'Track the link to my period';

  @override
  String get settingsMenstrualBody =>
      'When this is on, each attack entry asks how it relates to your period. The doctor report then shows the pattern. Your data stays on your phone.';

  @override
  String get menstrualHint =>
      'Pick the closest one. You can change it later when you edit the entry.';

  @override
  String get settingsData => 'Data';

  @override
  String get deleteAll => 'Delete all entries';

  @override
  String get deleteAllTitle => 'Delete every entry?';

  @override
  String get deleteAllBody =>
      'All entries are removed from this phone and cannot be restored.';

  @override
  String get about => 'About';

  @override
  String version(String v) {
    return 'Version $v';
  }

  @override
  String get calendarLegend =>
      'Colour: how severe that day\'s attack was. The shaded band is the current eight-week window.';

  @override
  String get weekdaysShort => 'Mon Tue Wed Thu Fri Sat Sun';

  @override
  String durationMinutes(int n) {
    return '$n min';
  }

  @override
  String durationHours(int n) {
    return '$n h';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h h $m min';
  }

  @override
  String entriesOnDay(String date) {
    return 'Entries on $date';
  }

  @override
  String get noEntriesOnDay => 'No entries on this day';

  @override
  String get addOnDay => 'Add an entry for this day';

  @override
  String symptomsCount(int n) {
    return '$n symptoms';
  }

  @override
  String medicineSummary(int n) {
    return '$n medicines';
  }

  @override
  String get noMedicine => 'No medicine';

  @override
  String get perWeekShort => 'per week';

  @override
  String get weeklyCaption => 'One column per week, oldest first';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get supportTitle => 'Support the app';

  @override
  String get supportLead =>
      'The app is free and stays free. Supporting it removes the ads and opens the analysis.';

  @override
  String get supportOneTime => 'One payment, no subscription.';

  @override
  String get supportPerksTitle => 'What supporting opens';

  @override
  String get supportPerk1 => 'Ads gone for good';

  @override
  String get supportPerk2 => 'A MIDAS grade on the report';

  @override
  String get supportPerk3 => 'The monthly pattern view';

  @override
  String get supportFreeTitle => 'Free forever';

  @override
  String get supportFreeBody =>
      'The diary, the attack entry, the urgent-signs screen and the PDF your doctor reads.';

  @override
  String supportBuy(Object price) {
    return 'Support for $price';
  }

  @override
  String get supportRestore => 'Restore purchase';

  @override
  String get supportThanks => 'Thank you. The ads are gone.';

  @override
  String get supportFailed => 'That did not go through.';

  @override
  String get supportUnavailable =>
      'The store is not available right now. You can support later.';

  @override
  String get settingsSupport => 'Support and ads';

  @override
  String get settingsRemoveAds => 'Remove ads and support the app';

  @override
  String get settingsPrivacyOptions => 'Privacy options';

  @override
  String get onb1Title => 'One tap starts an attack';

  @override
  String get onb1Body =>
      'Tap when it starts, add the details when you can. The full entry takes under twenty seconds.';

  @override
  String get onb2Title => 'Eight weeks, then a report';

  @override
  String get onb2Body =>
      'NICE CG150 asks for eight weeks of recording. After that, a free PDF your doctor can read.';

  @override
  String get onb3Title => 'No account, nothing leaves your phone';

  @override
  String get onb3Body =>
      'Everything you record stays on your phone. The urgent-signs screen quotes the guideline; it does not diagnose.';

  @override
  String get onbNext => 'Next';

  @override
  String get onbStart => 'Start';

  @override
  String get onbSkip => 'Skip';

  @override
  String get midasTitle => 'MIDAS grade';

  @override
  String get midasIntro =>
      'Five questions about the last 3 months, then two more your doctor reads and the score ignores. The grade is the doctor\'s to read; the app only adds up the days.';

  @override
  String get midasQ1 =>
      'On how many days in the last 3 months did you miss work or school because of your headaches?';

  @override
  String get midasQ2 =>
      'How many days in the last 3 months was your productivity at work or school reduced by half or more because of your headaches? (Do not count days you counted in question 1)';

  @override
  String get midasQ3 =>
      'On how many days in the last 3 months did you not do household work because of your headaches?';

  @override
  String get midasQ4 =>
      'How many days in the last 3 months was your productivity in household work reduced by half or more because of your headaches? (Do not count days you counted in question 3)';

  @override
  String get midasQ5 =>
      'On how many days in the last 3 months did you miss family, social or leisure activities because of your headaches?';

  @override
  String get midasQA =>
      'On how many days in the last 3 months did you have a headache? (If a headache lasted more than a day, count each day)';

  @override
  String get midasQB =>
      'On a scale of 0 to 10, on average how painful were these headaches?';

  @override
  String get midasNotScored => 'Not scored';

  @override
  String get midasScore => 'Total';

  @override
  String get midasGrade => 'Grade';

  @override
  String get midasGradeI => 'Minimal or infrequent disability';

  @override
  String get midasGradeII => 'Mild or infrequent disability';

  @override
  String get midasGradeIII => 'Moderate disability';

  @override
  String get midasGradeIV => 'Severe disability';

  @override
  String get midasSave => 'Save the grade';

  @override
  String get midasSaved => 'Grade saved';

  @override
  String get midasNone => 'No MIDAS grade yet';

  @override
  String get midasAdd => 'Add a MIDAS grade';

  @override
  String get midasLast => 'Last grade';

  @override
  String get midasSourceNote =>
      'The questions are the published MIDAS questionnaire (Stewart et al., Neurology 2001).';

  @override
  String get midasDay => 'days';

  @override
  String get insightsTitle => 'Analysis';

  @override
  String get insightsLead =>
      'Your record from another angle: the monthly pattern, and the MIDAS grade over months. No diagnosis, no prediction.';

  @override
  String get insightsPattern => 'Headache days per month';

  @override
  String get insightsPatternNote =>
      'Each column is the number of days you recorded a headache. A coral column is a month with 10 or more medicine days, a level worth a doctor reading.';

  @override
  String get insightsMidasTrend => 'MIDAS grade over months';

  @override
  String get insightsMidasNote =>
      'The app adds up the grade from your answers; your doctor reads it. How it changes over months is the point.';

  @override
  String get insightsLockedTitle =>
      'The analysis is part of supporting the app';

  @override
  String get insightsLockedBody =>
      'The diary, the report and the PDF are always free. The analysis over months opens with the ads removed.';

  @override
  String get overuseTitle => 'Medicine counter';

  @override
  String get overuseExplain =>
      'ICHD-3 names overuse by drug class: 15 days a month for simple analgesics, and 10 days for triptans, combination analgesics, ergotamine and opioids.';

  @override
  String get overuseNone =>
      'No medicine reached its limit in the last 30 days.';

  @override
  String overuseClassLine(String name, int days, int threshold) {
    return '$name: $days days, limit $threshold';
  }

  @override
  String get overuseReached => 'At the limit';

  @override
  String get overuseNotDiagnosis =>
      'This is not a diagnosis. Medication-overuse headache also needs a headache on 15 or more days a month for more than three months, and a doctor decides that.';

  @override
  String get overuseSourceNote =>
      'Thresholds from the International Classification of Headache Disorders, 3rd edition, section 8.2.';

  @override
  String get backupExport => 'Save a copy of the diary';

  @override
  String get backupExportNote =>
      'One file with everything you have logged. It leaves the app for wherever you send it, and keeping it safe after that is yours.';

  @override
  String get backupImport => 'Restore from a copy';

  @override
  String get backupImportNote =>
      'The file is read first and you see what is in it before anything changes. Nothing in your diary is deleted.';

  @override
  String get backupFoundTitle => 'What this file holds';

  @override
  String backupFoundAttacks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n attacks',
      one: '1 attack',
    );
    return '$_temp0';
  }

  @override
  String backupFoundMedicines(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n medicine entries',
      one: '1 medicine entry',
    );
    return '$_temp0';
  }

  @override
  String backupFoundMidas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n MIDAS questionnaires',
      one: '1 MIDAS questionnaire',
    );
    return '$_temp0';
  }

  @override
  String backupFoundRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String backupAdds(String attacks, String midas) {
    return '$attacks and $midas will be added. What you already have stays as it is; nothing is overwritten.';
  }

  @override
  String get backupNothingNew =>
      'Everything in the file is already in your diary, so nothing will change.';

  @override
  String get backupRestore => 'Add to the diary';

  @override
  String get backupDone => 'Added to the diary';

  @override
  String get backupBadFile => 'That is not a backup file from this app';

  @override
  String get backupNewerTitle =>
      'The diary on this phone is newer than this app';

  @override
  String get backupNewerBody =>
      'A newer version of the app wrote it. Nothing was read and nothing was changed. Update the app to open it. Do not log an attack now: saving would write over it.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get termsOfUse => 'Terms of use';

  @override
  String get reminderSection => 'Daily reminder';

  @override
  String get reminderSwitch => 'Remind me once a day';

  @override
  String get reminderNote =>
      'One notification at a time you choose. Off until you turn it on, and the notification permission is asked at that moment.';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get reminderTitle => 'Migraine diary';

  @override
  String get reminderBody =>
      'Log your day: an attack or not, and any medicine you took.';

  @override
  String get reminderPermissionOff =>
      'Notifications are not allowed, so the reminder will not appear. You can allow them in the phone\'s settings and turn it on here.';

  @override
  String get rewardedTitle => 'Open the analysis for 24 hours';

  @override
  String get rewardedBody => 'Watch a short ad and the monthly analysis opens for a full day. No payment.';

  @override
  String get rewardedButton => 'Watch an ad, open for 24 hours';

  @override
  String get rewardedFailed => 'The ad is not ready yet. Try again in a moment.';

  @override
  String get rewardedThanks => 'Done. The analysis is open for 24 hours.';

  @override
  String get discountTitle => 'A lower price, one time only';

  @override
  String get discountLead => 'The same unlock, at the discount price. One payment, no subscription.';

  @override
  String discountBuy(Object price) {
    return 'Unlock for $price';
  }

  @override
  String get contactTitle => 'Contact us';

  @override
  String get contactEmail => 'Email support';

  @override
  String get contactWhatsapp => 'WhatsApp';

  @override
  String get rateApp => 'Rate the app';

  @override
  String get adLabel => 'Ad';

  @override
  String get homeTab => 'Home';
}
