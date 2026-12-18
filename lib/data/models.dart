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
  });

  final bool arabic;
  final bool trackMenstrual;

  /// Whether the person has actually picked a language. Until they do, the app
  /// follows the phone's own language instead of forcing Arabic on a phone set
  /// to something else.
  final bool localeChosen;

  /// Whether the three intro pages have been seen.
  final bool onboarded;

  DiarySettings copyWith({
    bool? arabic,
    bool? trackMenstrual,
    bool? localeChosen,
    bool? onboarded,
  }) =>
      DiarySettings(
        arabic: arabic ?? this.arabic,
        trackMenstrual: trackMenstrual ?? this.trackMenstrual,
        localeChosen: localeChosen ?? this.localeChosen,
        onboarded: onboarded ?? this.onboarded,
      );

  Map<String, dynamic> toJson() => {
        'arabic': arabic,
        'trackMenstrual': trackMenstrual,
        'localeChosen': localeChosen,
        'onboarded': onboarded,
      };

  /// A stored file with no flags belongs to someone who has already used the
  /// app: keep their language and do not show them the intro again.
  static DiarySettings fromJson(Map<String, dynamic> j) => DiarySettings(
        arabic: j['arabic'] as bool? ?? true,
        trackMenstrual: j['trackMenstrual'] as bool? ?? true,
        localeChosen: j['localeChosen'] as bool? ?? true,
        onboarded: j['onboarded'] as bool? ?? true,
      );
}

class DiaryData {
  const DiaryData({this.attacks = const [], this.settings = const DiarySettings()});

  final List<Attack> attacks;
  final DiarySettings settings;

  DiaryData copyWith({List<Attack>? attacks, DiarySettings? settings}) => DiaryData(
        attacks: attacks ?? this.attacks,
        settings: settings ?? this.settings,
      );

  String encode() => jsonEncode({
        'version': 1,
        'settings': settings.toJson(),
        'attacks': attacks.map((a) => a.toJson()).toList(),
      });

  static DiaryData decode(String raw) {
    if (raw.trim().isEmpty) return const DiaryData();
    final j = jsonDecode(raw) as Map<String, dynamic>;
    return DiaryData(
      attacks: (j['attacks'] as List?)
              ?.map((e) => Attack.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      settings: j['settings'] == null
          ? const DiarySettings()
          : DiarySettings.fromJson(j['settings'] as Map<String, dynamic>),
    );
  }
}
