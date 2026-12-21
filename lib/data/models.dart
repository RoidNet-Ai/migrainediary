import 'dart:convert';

/// How the headache related to the menstrual cycle. Stored per entry because
/// NICE CG150 1.1.4 asks for the relationship, not a global setting.
enum MenstrualLink { none, before, during, after, unsure }

MenstrualLink menstrualFromName(String? name) => MenstrualLink.values.firstWhere(
      (m) => m.name == name,
      orElse: () => MenstrualLink.none,
    );

class MedicineDose {
  const MedicineDose({
    required this.termId,
    this.customName = '',
    this.dose = '',
    this.prescribed = false,
  });

  /// Id in [kMedicines], or `other` when [customName] carries the name.
  final String termId;
  final String customName;
  final String dose;
  final bool prescribed;

  Map<String, dynamic> toJson() => {
        'termId': termId,
        'customName': customName,
        'dose': dose,
        'prescribed': prescribed,
      };

  static MedicineDose fromJson(Map<String, dynamic> j) => MedicineDose(
        termId: j['termId'] as String? ?? 'other',
        customName: j['customName'] as String? ?? '',
        dose: j['dose'] as String? ?? '',
        prescribed: j['prescribed'] as bool? ?? false,
      );
}

class Attack {
  const Attack({
    required this.id,
    required this.start,
    this.end,
    required this.severity,
    this.symptoms = const [],
    this.medicines = const [],
    this.triggers = const [],
    this.menstrual = MenstrualLink.none,
    this.notes = '',
  });

  final String id;
  final DateTime start;
  final DateTime? end;

  /// 1 to 10.
  final int severity;
  final List<String> symptoms;
  final List<MedicineDose> medicines;
  final List<String> triggers;
  final MenstrualLink menstrual;
  final String notes;

  bool get ongoing => end == null;

  Duration durationUntil(DateTime now) =>
      (end ?? now).difference(start);

  Attack copyWith({
    DateTime? start,
    DateTime? end,
    bool clearEnd = false,
    int? severity,
    List<String>? symptoms,
    List<MedicineDose>? medicines,
    List<String>? triggers,
    MenstrualLink? menstrual,
    String? notes,
  }) =>
      Attack(
        id: id,
        start: start ?? this.start,
        end: clearEnd ? null : (end ?? this.end),
        severity: severity ?? this.severity,
        symptoms: symptoms ?? this.symptoms,
        medicines: medicines ?? this.medicines,
        triggers: triggers ?? this.triggers,
        menstrual: menstrual ?? this.menstrual,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'start': start.toIso8601String(),
        'end': end?.toIso8601String(),
        'severity': severity,
        'symptoms': symptoms,
        'medicines': medicines.map((m) => m.toJson()).toList(),
        'triggers': triggers,
        'menstrual': menstrual.name,
        'notes': notes,
      };

  static Attack fromJson(Map<String, dynamic> j) => Attack(
        id: j['id'] as String,
        start: DateTime.parse(j['start'] as String),
        end: j['end'] == null ? null : DateTime.parse(j['end'] as String),
        severity: (j['severity'] as num?)?.toInt() ?? 5,
        symptoms: (j['symptoms'] as List?)?.cast<String>() ?? const [],
        medicines: (j['medicines'] as List?)
                ?.map((e) => MedicineDose.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        triggers: (j['triggers'] as List?)?.cast<String>() ?? const [],
        menstrual: menstrualFromName(j['menstrual'] as String?),
        notes: j['notes'] as String? ?? '',
      );
}

class DiarySettings {
  const DiarySettings({
    this.arabic = true,
    this.trackMenstrual = true,
    this.localeChosen = false,
    this.onboarded = false,
    this.reminderEnabled = false,
    this.reminderMinutes = defaultReminderMinutes,
  });

  /// Eight in the evening: late enough that the day is over, early enough that
  /// it is not the last thing before sleep.
  static const int defaultReminderMinutes = 20 * 60;

  final bool arabic;
  final bool trackMenstrual;

  /// Whether the person has actually picked a language. Until they do, the app
  /// follows the phone's own language instead of forcing Arabic on a phone set
  /// to something else.
  final bool localeChosen;

  /// The language the UI is actually showing: the chosen one, or the
  /// phone's until a choice is made. Settings must show THIS as selected,
  /// otherwise Arabic looks already picked on an English phone and tapping
  /// it fires no change.
  bool effectiveArabic(String phoneLanguageCode) =>
      localeChosen ? arabic : phoneLanguageCode == 'ar';

  /// Whether the three intro pages have been seen.
  final bool onboarded;

  /// The daily reminder. Off until the person turns it on, and off by default
  /// even for someone who has used the app for weeks.
  final bool reminderEnabled;

  /// Minutes after midnight for the reminder, so the time survives a restart
  /// and does not depend on the phone's time zone being re-read.
  final int reminderMinutes;

  DiarySettings copyWith({
    bool? arabic,
    bool? trackMenstrual,
    bool? localeChosen,
    bool? onboarded,
    bool? reminderEnabled,
    int? reminderMinutes,
  }) =>
      DiarySettings(
        arabic: arabic ?? this.arabic,
        trackMenstrual: trackMenstrual ?? this.trackMenstrual,
        localeChosen: localeChosen ?? this.localeChosen,
        onboarded: onboarded ?? this.onboarded,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      );

  Map<String, dynamic> toJson() => {
        'arabic': arabic,
        'trackMenstrual': trackMenstrual,
        'localeChosen': localeChosen,
        'onboarded': onboarded,
        'reminderEnabled': reminderEnabled,
        'reminderMinutes': reminderMinutes,
      };

  /// A stored file with no flags belongs to someone who has already used the
  /// app: keep their language and do not show them the intro again.
  static DiarySettings fromJson(Map<String, dynamic> j) => DiarySettings(
        arabic: j['arabic'] as bool? ?? true,
        trackMenstrual: j['trackMenstrual'] as bool? ?? true,
        localeChosen: j['localeChosen'] as bool? ?? true,
        onboarded: j['onboarded'] as bool? ?? true,
        reminderEnabled: j['reminderEnabled'] as bool? ?? false,
        reminderMinutes: (j['reminderMinutes'] as num?)?.toInt() ??
            DiarySettings.defaultReminderMinutes,
      );
}

/// One MIDAS questionnaire, answered for the last three months.
///
/// Five scored questions count days of lost or half-lost activity; two more
/// carry the headache-day count and the average pain, which the doctor reads
/// but the score ignores. The wording is the published instrument (Stewart et
/// al., Neurology 2001); the app only adds up the days.
class MidasEntry {
  const MidasEntry({
    required this.id,
    required this.date,
    required this.days,
    required this.headacheDays,
    required this.intensity,
  });

  final String id;
  final DateTime date;

  /// Answers to questions 1 to 5, in order.
  final List<int> days;

  /// Question A: days with headache. Not scored.
  final int headacheDays;

  /// Question B: average pain, 0 to 10. Not scored.
  final int intensity;

  int get score => days.fold(0, (sum, d) => sum + d);

  MidasEntry copyWith({
    List<int>? days,
    int? headacheDays,
    int? intensity,
    DateTime? date,
  }) =>
      MidasEntry(
        id: id,
        date: date ?? this.date,
        days: days ?? this.days,
        headacheDays: headacheDays ?? this.headacheDays,
        intensity: intensity ?? this.intensity,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'days': days,
        'headacheDays': headacheDays,
        'intensity': intensity,
      };

  static MidasEntry fromJson(Map<String, dynamic> j) => MidasEntry(
        id: j['id'] as String,
        date: DateTime.parse(j['date'] as String),
        days: ((j['days'] as List?) ?? const [])
            .map((e) => (e as num).toInt())
            .toList(),
        headacheDays: (j['headacheDays'] as num?)?.toInt() ?? 0,
        intensity: (j['intensity'] as num?)?.toInt() ?? 0,
      );
}

/// The version of the document this build writes and can read.
const int kSchemaVersion = 2;

/// The file on the phone was written by a newer version of the app.
///
/// It is refused rather than half-read: a partial read followed by a save
/// writes the missing fields away with no error and no way back.
class DiaryVersionException implements Exception {
  const DiaryVersionException(this.found);

  final int found;

  @override
  String toString() => 'DiaryVersionException(found: $found)';
}

class DiaryData {
  const DiaryData({
    this.attacks = const [],
    this.settings = const DiarySettings(),
    this.midas = const [],
  });

  final List<Attack> attacks;
  final DiarySettings settings;
  final List<MidasEntry> midas;

  DiaryData copyWith({
    List<Attack>? attacks,
    DiarySettings? settings,
    List<MidasEntry>? midas,
  }) =>
      DiaryData(
        attacks: attacks ?? this.attacks,
        settings: settings ?? this.settings,
        midas: midas ?? this.midas,
      );

  String encode() => jsonEncode({
        'version': kSchemaVersion,
        'settings': settings.toJson(),
        'attacks': attacks.map((a) => a.toJson()).toList(),
        'midas': midas.map((m) => m.toJson()).toList(),
      });

  static DiaryData decode(String raw) {
    if (raw.trim().isEmpty) return const DiaryData();
    final j = jsonDecode(raw) as Map<String, dynamic>;
    // A document written by a newer version is refused whole. Half-reading it
    // would fill the fields this version knows and drop the rest, and the next
    // save would write that loss back to the file without anyone seeing an
    // error.
    final version = (j['version'] as num?)?.toInt() ?? kSchemaVersion;
    if (version > kSchemaVersion) throw DiaryVersionException(version);
    return DiaryData(
      attacks: (j['attacks'] as List?)
              ?.map((e) => Attack.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      settings: j['settings'] == null
          ? const DiarySettings()
          : DiarySettings.fromJson(j['settings'] as Map<String, dynamic>),
      midas: (j['midas'] as List?)
              ?.map((e) => MidasEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
