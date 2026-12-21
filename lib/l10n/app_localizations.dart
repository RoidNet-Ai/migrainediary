import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Migraine Diary'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'A headache log with a report your doctor can read'**
  String get appTagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Diary'**
  String get navHome;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get navReport;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @startAttack.
  ///
  /// In en, this message translates to:
  /// **'Start an attack'**
  String get startAttack;

  /// No description provided for @startAttackHint.
  ///
  /// In en, this message translates to:
  /// **'One tap saves the start time. Add the details when you can.'**
  String get startAttackHint;

  /// No description provided for @ongoingAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack in progress'**
  String get ongoingAttack;

  /// No description provided for @ongoingSince.
  ///
  /// In en, this message translates to:
  /// **'Since {time}'**
  String ongoingSince(String time);

  /// No description provided for @endAttack.
  ///
  /// In en, this message translates to:
  /// **'End attack'**
  String get endAttack;

  /// No description provided for @openEntry.
  ///
  /// In en, this message translates to:
  /// **'Add details'**
  String get openEntry;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get last7Days;

  /// No description provided for @attacksCount.
  ///
  /// In en, this message translates to:
  /// **'Attacks'**
  String get attacksCount;

  /// No description provided for @daysWithHeadache.
  ///
  /// In en, this message translates to:
  /// **'Days with headache'**
  String get daysWithHeadache;

  /// No description provided for @eightWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Eight-week record'**
  String get eightWeekTitle;

  /// No description provided for @eightWeekSub.
  ///
  /// In en, this message translates to:
  /// **'NICE CG150 asks for at least eight weeks of entries before a diary is used to aid diagnosis.'**
  String get eightWeekSub;

  /// No description provided for @completion.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get completion;

  /// No description provided for @daysLogged.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} days logged'**
  String daysLogged(int done, int total);

  /// No description provided for @readyForDoctor.
  ///
  /// In en, this message translates to:
  /// **'Your record is ready to take to a doctor'**
  String get readyForDoctor;

  /// No description provided for @readyBody.
  ///
  /// In en, this message translates to:
  /// **'You have eight weeks of entries. Open the report and save the PDF.'**
  String get readyBody;

  /// No description provided for @daysToGo.
  ///
  /// In en, this message translates to:
  /// **'{n} days left in the eight weeks'**
  String daysToGo(int n);

  /// No description provided for @recentEntries.
  ///
  /// In en, this message translates to:
  /// **'Recent entries'**
  String get recentEntries;

  /// No description provided for @noEntries.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get noEntries;

  /// No description provided for @noEntriesBody.
  ///
  /// In en, this message translates to:
  /// **'Start an attack, or log one you remember, and it appears here.'**
  String get noEntriesBody;

  /// No description provided for @logPastAttack.
  ///
  /// In en, this message translates to:
  /// **'Log a past attack'**
  String get logPastAttack;

  /// No description provided for @viewCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get viewCalendar;

  /// No description provided for @viewReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get viewReport;

  /// No description provided for @redFlags.
  ///
  /// In en, this message translates to:
  /// **'Urgent signs'**
  String get redFlags;

  /// No description provided for @sources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get sources;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @newEntry.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get newEntry;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @severity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get severity;

  /// No description provided for @severityHint.
  ///
  /// In en, this message translates to:
  /// **'1 is mild, 10 is the worst you have had'**
  String get severityHint;

  /// No description provided for @severityMild.
  ///
  /// In en, this message translates to:
  /// **'Mild'**
  String get severityMild;

  /// No description provided for @severityModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get severityModerate;

  /// No description provided for @severitySevere.
  ///
  /// In en, this message translates to:
  /// **'Severe'**
  String get severitySevere;

  /// No description provided for @startTime.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get endTime;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @stillOngoing.
  ///
  /// In en, this message translates to:
  /// **'Still ongoing'**
  String get stillOngoing;

  /// No description provided for @notEnded.
  ///
  /// In en, this message translates to:
  /// **'Not ended'**
  String get notEnded;

  /// No description provided for @symptoms.
  ///
  /// In en, this message translates to:
  /// **'Associated symptoms'**
  String get symptoms;

  /// No description provided for @symptomsHint.
  ///
  /// In en, this message translates to:
  /// **'Pick every one that applied'**
  String get symptomsHint;

  /// No description provided for @medicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines taken'**
  String get medicines;

  /// No description provided for @medicinesHint.
  ///
  /// In en, this message translates to:
  /// **'Include anything you bought without a prescription'**
  String get medicinesHint;

  /// No description provided for @addMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add a medicine'**
  String get addMedicine;

  /// No description provided for @medicineName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get medicineName;

  /// No description provided for @dose.
  ///
  /// In en, this message translates to:
  /// **'Dose'**
  String get dose;

  /// No description provided for @prescribed.
  ///
  /// In en, this message translates to:
  /// **'Prescribed'**
  String get prescribed;

  /// No description provided for @overTheCounter.
  ///
  /// In en, this message translates to:
  /// **'Over the counter'**
  String get overTheCounter;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @triggers.
  ///
  /// In en, this message translates to:
  /// **'Possible triggers'**
  String get triggers;

  /// No description provided for @triggersHint.
  ///
  /// In en, this message translates to:
  /// **'What was different in the hours before'**
  String get triggersHint;

  /// No description provided for @menstrual.
  ///
  /// In en, this message translates to:
  /// **'Relation to your period'**
  String get menstrual;

  /// No description provided for @menstrualNone.
  ///
  /// In en, this message translates to:
  /// **'Not related'**
  String get menstrualNone;

  /// No description provided for @menstrualBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get menstrualBefore;

  /// No description provided for @menstrualDuring.
  ///
  /// In en, this message translates to:
  /// **'During'**
  String get menstrualDuring;

  /// No description provided for @menstrualAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get menstrualAfter;

  /// No description provided for @menstrualUnsure.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get menstrualUnsure;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Anything else worth remembering'**
  String get notesHint;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get deleteEntryTitle;

  /// No description provided for @deleteEntryBody.
  ///
  /// In en, this message translates to:
  /// **'It is removed from this phone and cannot be restored.'**
  String get deleteEntryBody;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @requiredSeverity.
  ///
  /// In en, this message translates to:
  /// **'Choose a severity to save'**
  String get requiredSeverity;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Doctor report'**
  String get reportTitle;

  /// No description provided for @reportSub.
  ///
  /// In en, this message translates to:
  /// **'Built in the order NICE CG150 asks for: frequency, duration and severity, associated symptoms, every medicine, precipitants, and the menstrual link.'**
  String get reportSub;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get period;

  /// No description provided for @last8Weeks.
  ///
  /// In en, this message translates to:
  /// **'8 weeks'**
  String get last8Weeks;

  /// No description provided for @last3Months.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get last3Months;

  /// No description provided for @allTime.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allTime;

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @perWeek.
  ///
  /// In en, this message translates to:
  /// **'{n} per week'**
  String perWeek(String n);

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'{n} per month'**
  String perMonth(String n);

  /// No description provided for @averageSeverity.
  ///
  /// In en, this message translates to:
  /// **'Average severity'**
  String get averageSeverity;

  /// No description provided for @averageDuration.
  ///
  /// In en, this message translates to:
  /// **'Average duration'**
  String get averageDuration;

  /// No description provided for @totalAttacks.
  ///
  /// In en, this message translates to:
  /// **'Attacks in period'**
  String get totalAttacks;

  /// No description provided for @medicineDays.
  ///
  /// In en, this message translates to:
  /// **'Days with medicine'**
  String get medicineDays;

  /// No description provided for @medicineOveruse.
  ///
  /// In en, this message translates to:
  /// **'Medicine use is high: {n} days in the last month. Ask a doctor about medication overuse.'**
  String medicineOveruse(int n);

  /// No description provided for @topSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Most reported symptoms'**
  String get topSymptoms;

  /// No description provided for @topTriggers.
  ///
  /// In en, this message translates to:
  /// **'Most reported triggers'**
  String get topTriggers;

  /// No description provided for @menstrualPattern.
  ///
  /// In en, this message translates to:
  /// **'Menstrual pattern'**
  String get menstrualPattern;

  /// No description provided for @notEnoughData.
  ///
  /// In en, this message translates to:
  /// **'Not enough entries in this period'**
  String get notEnoughData;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Save PDF'**
  String get exportPdf;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the file'**
  String get exportFailed;

  /// No description provided for @reportFooter.
  ///
  /// In en, this message translates to:
  /// **'Recorded with Migraine Diary. This is a patient-kept log, not a diagnosis.'**
  String get reportFooter;

  /// No description provided for @redFlagsTitle.
  ///
  /// In en, this message translates to:
  /// **'When a headache needs urgent assessment'**
  String get redFlagsTitle;

  /// No description provided for @redFlagsIntro.
  ///
  /// In en, this message translates to:
  /// **'NICE CG150 recommendation 1.1.1 lists features that need assessment rather than a diary entry. If any of these apply to you now, get medical help urgently.'**
  String get redFlagsIntro;

  /// No description provided for @redFlag1.
  ///
  /// In en, this message translates to:
  /// **'Worsening headache with fever'**
  String get redFlag1;

  /// No description provided for @redFlag2.
  ///
  /// In en, this message translates to:
  /// **'Sudden headache that reaches maximum intensity within 5 minutes'**
  String get redFlag2;

  /// No description provided for @redFlag3.
  ///
  /// In en, this message translates to:
  /// **'New-onset neurological deficit'**
  String get redFlag3;

  /// No description provided for @redFlag4.
  ///
  /// In en, this message translates to:
  /// **'New-onset cognitive dysfunction'**
  String get redFlag4;

  /// No description provided for @redFlag5.
  ///
  /// In en, this message translates to:
  /// **'Change in personality'**
  String get redFlag5;

  /// No description provided for @redFlag6.
  ///
  /// In en, this message translates to:
  /// **'Impaired level of consciousness'**
  String get redFlag6;

  /// No description provided for @redFlag7.
  ///
  /// In en, this message translates to:
  /// **'Recent head trauma, typically within the past 3 months'**
  String get redFlag7;

  /// No description provided for @redFlag8.
  ///
  /// In en, this message translates to:
  /// **'Headache triggered by cough, straining or sneeze'**
  String get redFlag8;

  /// No description provided for @redFlag9.
  ///
  /// In en, this message translates to:
  /// **'Headache triggered by exercise'**
  String get redFlag9;

  /// No description provided for @redFlag10.
  ///
  /// In en, this message translates to:
  /// **'Headache that changes with posture'**
  String get redFlag10;

  /// No description provided for @redFlag11.
  ///
  /// In en, this message translates to:
  /// **'Symptoms suggesting giant cell arteritis'**
  String get redFlag11;

  /// No description provided for @redFlag12.
  ///
  /// In en, this message translates to:
  /// **'Symptoms and signs of acute narrow angle glaucoma'**
  String get redFlag12;

  /// No description provided for @redFlag13.
  ///
  /// In en, this message translates to:
  /// **'A substantial change in the characteristics of your headache'**
  String get redFlag13;

  /// No description provided for @redFlagQuote.
  ///
  /// In en, this message translates to:
  /// **'Quote: NICE CG150, recommendation 1.1.1, last updated 3 June 2025.'**
  String get redFlagQuote;

  /// No description provided for @redFlagsAction.
  ///
  /// In en, this message translates to:
  /// **'Contact your doctor or emergency services now. Do not wait for the diary to fill.'**
  String get redFlagsAction;

  /// No description provided for @notDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'This app does not diagnose anything. It only keeps your record.'**
  String get notDiagnosis;

  /// No description provided for @sourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get sourcesTitle;

  /// No description provided for @sourceNice.
  ///
  /// In en, this message translates to:
  /// **'NICE CG150, Headaches in over 12s: diagnosis and management. Recommendations 1.1.1 and 1.1.4. Last updated 3 June 2025.'**
  String get sourceNice;

  /// No description provided for @sourcePlay.
  ///
  /// In en, this message translates to:
  /// **'Google Play Health Content and Services policy: health apps declare their function and publish a privacy policy.'**
  String get sourcePlay;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get privacyTitle;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'Everything you enter stays on this phone. No account, no cloud, no analytics. Nothing leaves the device unless you export it yourself. Ads are only requested after you consent, and supporting the app removes them for good.'**
  String get privacyBody;

  /// No description provided for @privacyPolicyPending.
  ///
  /// In en, this message translates to:
  /// **'A privacy policy link for the store listing is still to be provided.'**
  String get privacyPolicyPending;

  /// No description provided for @notMedicalDevice.
  ///
  /// In en, this message translates to:
  /// **'This app is not a medical device and does not diagnose, treat, cure or prevent any condition.'**
  String get notMedicalDevice;

  /// No description provided for @consultDoctor.
  ///
  /// In en, this message translates to:
  /// **'Talk to a healthcare professional about your headaches.'**
  String get consultDoctor;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get settingsArabic;

  /// No description provided for @settingsEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsEnglish;

  /// No description provided for @settingsMenstrual.
  ///
  /// In en, this message translates to:
  /// **'Track the link to my period'**
  String get settingsMenstrual;

  /// No description provided for @settingsMenstrualBody.
  ///
  /// In en, this message translates to:
  /// **'When this is on, each attack entry asks how it relates to your period. The doctor report then shows the pattern. Your data stays on your phone.'**
  String get settingsMenstrualBody;

  /// No description provided for @menstrualHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the closest one. You can change it later when you edit the entry.'**
  String get menstrualHint;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all entries'**
  String get deleteAll;

  /// No description provided for @deleteAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete every entry?'**
  String get deleteAllTitle;

  /// No description provided for @deleteAllBody.
  ///
  /// In en, this message translates to:
  /// **'All entries are removed from this phone and cannot be restored.'**
  String get deleteAllBody;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {v}'**
  String version(String v);

  /// No description provided for @calendarLegend.
  ///
  /// In en, this message translates to:
  /// **'Colour: how severe that day\'s attack was. The shaded band is the current eight-week window.'**
  String get calendarLegend;

  /// No description provided for @weekdaysShort.
  ///
  /// In en, this message translates to:
  /// **'Mon Tue Wed Thu Fri Sat Sun'**
  String get weekdaysShort;

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String durationMinutes(int n);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{n} h'**
  String durationHours(int n);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{h} h {m} min'**
  String durationHoursMinutes(int h, int m);

  /// No description provided for @entriesOnDay.
  ///
  /// In en, this message translates to:
  /// **'Entries on {date}'**
  String entriesOnDay(String date);

  /// No description provided for @noEntriesOnDay.
  ///
  /// In en, this message translates to:
  /// **'No entries on this day'**
  String get noEntriesOnDay;

  /// No description provided for @addOnDay.
  ///
  /// In en, this message translates to:
  /// **'Add an entry for this day'**
  String get addOnDay;

  /// No description provided for @symptomsCount.
  ///
  /// In en, this message translates to:
  /// **'{n} symptoms'**
  String symptomsCount(int n);

  /// No description provided for @medicineSummary.
  ///
  /// In en, this message translates to:
  /// **'{n} medicines'**
  String medicineSummary(int n);

  /// No description provided for @noMedicine.
  ///
  /// In en, this message translates to:
  /// **'No medicine'**
  String get noMedicine;

  /// No description provided for @perWeekShort.
  ///
  /// In en, this message translates to:
  /// **'per week'**
  String get perWeekShort;

  /// No description provided for @weeklyCaption.
  ///
  /// In en, this message translates to:
  /// **'One column per week, oldest first'**
  String get weeklyCaption;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support the app'**
  String get supportTitle;

  /// No description provided for @supportLead.
  ///
  /// In en, this message translates to:
  /// **'The app is free and stays free. Supporting it removes the ads and opens the analysis.'**
  String get supportLead;

  /// No description provided for @supportOneTime.
  ///
  /// In en, this message translates to:
  /// **'One payment, no subscription.'**
  String get supportOneTime;

  /// No description provided for @supportPerksTitle.
  ///
  /// In en, this message translates to:
  /// **'What supporting opens'**
  String get supportPerksTitle;

  /// No description provided for @supportPerk1.
  ///
  /// In en, this message translates to:
  /// **'Ads gone for good'**
  String get supportPerk1;

  /// No description provided for @supportPerk2.
  ///
  /// In en, this message translates to:
  /// **'A MIDAS grade on the report'**
  String get supportPerk2;

  /// No description provided for @supportPerk3.
  ///
  /// In en, this message translates to:
  /// **'The monthly pattern view'**
  String get supportPerk3;

  /// No description provided for @supportFreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Free forever'**
  String get supportFreeTitle;

  /// No description provided for @supportFreeBody.
  ///
  /// In en, this message translates to:
  /// **'The diary, the attack entry, the urgent-signs screen and the PDF your doctor reads.'**
  String get supportFreeBody;

  /// No description provided for @supportBuy.
  ///
  /// In en, this message translates to:
  /// **'Support for {price}'**
  String supportBuy(Object price);

  /// No description provided for @supportRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchase'**
  String get supportRestore;

  /// No description provided for @supportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you. The ads are gone.'**
  String get supportThanks;

  /// No description provided for @supportFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not go through.'**
  String get supportFailed;

  /// No description provided for @supportUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The store is not available right now. You can support later.'**
  String get supportUnavailable;

  /// No description provided for @settingsSupport.
  ///
  /// In en, this message translates to:
  /// **'Support and ads'**
  String get settingsSupport;

  /// No description provided for @settingsRemoveAds.
  ///
  /// In en, this message translates to:
  /// **'Remove ads and support the app'**
  String get settingsRemoveAds;

  /// No description provided for @settingsPrivacyOptions.
  ///
  /// In en, this message translates to:
  /// **'Privacy options'**
  String get settingsPrivacyOptions;

  /// No description provided for @onb1Title.
  ///
  /// In en, this message translates to:
  /// **'One tap starts an attack'**
  String get onb1Title;

  /// No description provided for @onb1Body.
  ///
  /// In en, this message translates to:
  /// **'Tap when it starts, add the details when you can. The full entry takes under twenty seconds.'**
  String get onb1Body;

  /// No description provided for @onb2Title.
  ///
  /// In en, this message translates to:
  /// **'Eight weeks, then a report'**
  String get onb2Title;

  /// No description provided for @onb2Body.
  ///
  /// In en, this message translates to:
  /// **'NICE CG150 asks for eight weeks of recording. After that, a free PDF your doctor can read.'**
  String get onb2Body;

  /// No description provided for @onb3Title.
  ///
  /// In en, this message translates to:
  /// **'No account, nothing leaves your phone'**
  String get onb3Title;

  /// No description provided for @onb3Body.
  ///
  /// In en, this message translates to:
  /// **'Everything you record stays on your phone. The urgent-signs screen quotes the guideline; it does not diagnose.'**
  String get onb3Body;

  /// No description provided for @onbNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onbNext;

  /// No description provided for @onbStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get onbStart;

  /// No description provided for @onbSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onbSkip;

  /// No description provided for @midasTitle.
  ///
  /// In en, this message translates to:
  /// **'MIDAS grade'**
  String get midasTitle;

  /// No description provided for @midasIntro.
  ///
  /// In en, this message translates to:
  /// **'Five questions about the last 3 months, then two more your doctor reads and the score ignores. The grade is the doctor\'s to read; the app only adds up the days.'**
  String get midasIntro;

  /// No description provided for @midasQ1.
  ///
  /// In en, this message translates to:
  /// **'On how many days in the last 3 months did you miss work or school because of your headaches?'**
  String get midasQ1;

  /// No description provided for @midasQ2.
  ///
  /// In en, this message translates to:
  /// **'How many days in the last 3 months was your productivity at work or school reduced by half or more because of your headaches? (Do not count days you counted in question 1)'**
  String get midasQ2;

  /// No description provided for @midasQ3.
  ///
  /// In en, this message translates to:
  /// **'On how many days in the last 3 months did you not do household work because of your headaches?'**
  String get midasQ3;

  /// No description provided for @midasQ4.
  ///
  /// In en, this message translates to:
  /// **'How many days in the last 3 months was your productivity in household work reduced by half or more because of your headaches? (Do not count days you counted in question 3)'**
  String get midasQ4;

  /// No description provided for @midasQ5.
  ///
  /// In en, this message translates to:
  /// **'On how many days in the last 3 months did you miss family, social or leisure activities because of your headaches?'**
  String get midasQ5;

  /// No description provided for @midasQA.
  ///
  /// In en, this message translates to:
  /// **'On how many days in the last 3 months did you have a headache? (If a headache lasted more than a day, count each day)'**
  String get midasQA;

  /// No description provided for @midasQB.
  ///
  /// In en, this message translates to:
  /// **'On a scale of 0 to 10, on average how painful were these headaches?'**
  String get midasQB;

  /// No description provided for @midasNotScored.
  ///
  /// In en, this message translates to:
  /// **'Not scored'**
  String get midasNotScored;

  /// No description provided for @midasScore.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get midasScore;

  /// No description provided for @midasGrade.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get midasGrade;

  /// No description provided for @midasGradeI.
  ///
  /// In en, this message translates to:
  /// **'Minimal or infrequent disability'**
  String get midasGradeI;

  /// No description provided for @midasGradeII.
  ///
  /// In en, this message translates to:
  /// **'Mild or infrequent disability'**
  String get midasGradeII;

  /// No description provided for @midasGradeIII.
  ///
  /// In en, this message translates to:
  /// **'Moderate disability'**
  String get midasGradeIII;

  /// No description provided for @midasGradeIV.
  ///
  /// In en, this message translates to:
  /// **'Severe disability'**
  String get midasGradeIV;

  /// No description provided for @midasSave.
  ///
  /// In en, this message translates to:
  /// **'Save the grade'**
  String get midasSave;

  /// No description provided for @midasSaved.
  ///
  /// In en, this message translates to:
  /// **'Grade saved'**
  String get midasSaved;

  /// No description provided for @midasNone.
  ///
  /// In en, this message translates to:
  /// **'No MIDAS grade yet'**
  String get midasNone;

  /// No description provided for @midasAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a MIDAS grade'**
  String get midasAdd;

  /// No description provided for @midasLast.
  ///
  /// In en, this message translates to:
  /// **'Last grade'**
  String get midasLast;

  /// No description provided for @midasSourceNote.
  ///
  /// In en, this message translates to:
  /// **'The questions are the published MIDAS questionnaire (Stewart et al., Neurology 2001).'**
  String get midasSourceNote;

  /// No description provided for @midasDay.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get midasDay;

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get insightsTitle;

  /// No description provided for @insightsLead.
  ///
  /// In en, this message translates to:
  /// **'Your record from another angle: the monthly pattern, and the MIDAS grade over months. No diagnosis, no prediction.'**
  String get insightsLead;

  /// No description provided for @insightsPattern.
  ///
  /// In en, this message translates to:
  /// **'Headache days per month'**
  String get insightsPattern;

  /// No description provided for @insightsPatternNote.
  ///
  /// In en, this message translates to:
  /// **'Each column is the number of days you recorded a headache. A coral column is a month with 10 or more medicine days, a level worth a doctor reading.'**
  String get insightsPatternNote;

  /// No description provided for @insightsMidasTrend.
  ///
  /// In en, this message translates to:
  /// **'MIDAS grade over months'**
  String get insightsMidasTrend;

  /// No description provided for @insightsMidasNote.
  ///
  /// In en, this message translates to:
  /// **'The app adds up the grade from your answers; your doctor reads it. How it changes over months is the point.'**
  String get insightsMidasNote;

  /// No description provided for @insightsLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'The analysis is part of supporting the app'**
  String get insightsLockedTitle;

  /// No description provided for @insightsLockedBody.
  ///
  /// In en, this message translates to:
  /// **'The diary, the report and the PDF are always free. The analysis over months opens with the ads removed.'**
  String get insightsLockedBody;

  /// No description provided for @overuseTitle.
  ///
  /// In en, this message translates to:
  /// **'Medicine counter'**
  String get overuseTitle;

  /// No description provided for @overuseExplain.
  ///
  /// In en, this message translates to:
  /// **'ICHD-3 names overuse by drug class: 15 days a month for simple analgesics, and 10 days for triptans, combination analgesics, ergotamine and opioids.'**
  String get overuseExplain;

  /// No description provided for @overuseNone.
  ///
  /// In en, this message translates to:
  /// **'No medicine reached its limit in the last 30 days.'**
  String get overuseNone;

  /// No description provided for @overuseClassLine.
  ///
  /// In en, this message translates to:
  /// **'{name}: {days} days, limit {threshold}'**
  String overuseClassLine(String name, int days, int threshold);

  /// No description provided for @overuseReached.
  ///
  /// In en, this message translates to:
  /// **'At the limit'**
  String get overuseReached;

  /// No description provided for @overuseNotDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'This is not a diagnosis. Medication-overuse headache also needs a headache on 15 or more days a month for more than three months, and a doctor decides that.'**
  String get overuseNotDiagnosis;

  /// No description provided for @overuseSourceNote.
  ///
  /// In en, this message translates to:
  /// **'Thresholds from the International Classification of Headache Disorders, 3rd edition, section 8.2.'**
  String get overuseSourceNote;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Save a copy of the diary'**
  String get backupExport;

  /// No description provided for @backupExportNote.
  ///
  /// In en, this message translates to:
  /// **'One file with everything you have logged. It leaves the app for wherever you send it, and keeping it safe after that is yours.'**
  String get backupExportNote;

  /// No description provided for @backupImport.
  ///
  /// In en, this message translates to:
  /// **'Restore from a copy'**
  String get backupImport;

  /// No description provided for @backupImportNote.
  ///
  /// In en, this message translates to:
  /// **'The file is read first and you see what is in it before anything changes. Nothing in your diary is deleted.'**
  String get backupImportNote;

  /// No description provided for @backupFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'What this file holds'**
  String get backupFoundTitle;

  /// No description provided for @backupFoundAttacks.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 attack} other{{n} attacks}}'**
  String backupFoundAttacks(int n);

  /// No description provided for @backupFoundMedicines.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 medicine entry} other{{n} medicine entries}}'**
  String backupFoundMedicines(int n);

  /// No description provided for @backupFoundMidas.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 MIDAS questionnaire} other{{n} MIDAS questionnaires}}'**
  String backupFoundMidas(int n);

  /// No description provided for @backupFoundRange.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String backupFoundRange(String from, String to);

  /// No description provided for @backupAdds.
  ///
  /// In en, this message translates to:
  /// **'{attacks} and {midas} will be added. What you already have stays as it is; nothing is overwritten.'**
  String backupAdds(String attacks, String midas);

  /// No description provided for @backupNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Everything in the file is already in your diary, so nothing will change.'**
  String get backupNothingNew;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Add to the diary'**
  String get backupRestore;

  /// No description provided for @backupDone.
  ///
  /// In en, this message translates to:
  /// **'Added to the diary'**
  String get backupDone;

  /// No description provided for @backupBadFile.
  ///
  /// In en, this message translates to:
  /// **'That is not a backup file from this app'**
  String get backupBadFile;

  /// No description provided for @backupNewerTitle.
  ///
  /// In en, this message translates to:
  /// **'The diary on this phone is newer than this app'**
  String get backupNewerTitle;

  /// No description provided for @backupNewerBody.
  ///
  /// In en, this message translates to:
  /// **'A newer version of the app wrote it. Nothing was read and nothing was changed. Update the app to open it. Do not log an attack now: saving would write over it.'**
  String get backupNewerBody;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsOfUse;

  /// No description provided for @reminderSection.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get reminderSection;

  /// No description provided for @reminderSwitch.
  ///
  /// In en, this message translates to:
  /// **'Remind me once a day'**
  String get reminderSwitch;

  /// No description provided for @reminderNote.
  ///
  /// In en, this message translates to:
  /// **'One notification at a time you choose. Off until you turn it on, and the notification permission is asked at that moment.'**
  String get reminderNote;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Migraine diary'**
  String get reminderTitle;

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'Log your day: an attack or not, and any medicine you took.'**
  String get reminderBody;

  /// No description provided for @reminderPermissionOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are not allowed, so the reminder will not appear. You can allow them in the phone\'s settings and turn it on here.'**
  String get reminderPermissionOff;

  String get rewardedTitle;

  String get rewardedBody;

  String get rewardedButton;

  String get rewardedFailed;

  String get rewardedThanks;

  String get discountTitle;

  String get discountLead;

  String discountBuy(Object price);

  String get contactTitle;

  String get contactEmail;

  String get contactWhatsapp;

  String get rateApp;

  String get adLabel;

  String get homeTab;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
