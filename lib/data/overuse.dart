import 'models.dart';

/// The medication-overuse counter, by drug class.
///
/// ICHD-3 8.2 (medication-overuse headache) does not use one number: overuse is
/// 15 or more days a month for simple analgesics, and 10 or more for triptans,
/// ergots, combination analgesics and opioids. A single flat threshold is either
/// too strict for one person or too lenient for another, so this counts days per
/// class and applies the class's own number.
///
/// The app never says someone has medication-overuse headache. It says the days
/// reached the level the classification names, and points at the doctor. The
/// diagnosis needs a headache on 15 or more days a month for more than three
/// months alongside the overuse, and that is a doctor's call.
enum DrugClass { simpleAnalgesic, combination, triptan, ergot, opioid, other }

/// The days-a-month at which ICHD-3 8.2 calls this class overused.
int thresholdFor(DrugClass c) => switch (c) {
      DrugClass.simpleAnalgesic => 15,
      DrugClass.triptan => 10,
      DrugClass.combination => 10,
      DrugClass.ergot => 10,
      DrugClass.opioid => 10,
      DrugClass.other => 0,
    };

DrugClass classOf(String termId) => switch (termId) {
      'paracetamol' || 'ibuprofen' || 'aspirin' || 'naproxen' || 'diclofenac' =>
        DrugClass.simpleAnalgesic,
      'caffeine_analgesic' => DrugClass.combination,
      'triptan' || 'sumatriptan' || 'rizatriptan' => DrugClass.triptan,
      'ergotamine' => DrugClass.ergot,
      'opioid' => DrugClass.opioid,
      _ => DrugClass.other,
    };

/// One class's month.
class ClassCount {
  const ClassCount({
    required this.drugClass,
    required this.days,
    required this.threshold,
  });

  final DrugClass drugClass;
  final int days;
  final int threshold;

  /// True when the days reach the number ICHD-3 names for this class.
  bool get reached => threshold > 0 && days >= threshold;

  /// How close it is, for the bar. A class with no threshold never fills.
  double get fraction =>
      threshold == 0 ? 0 : (days / threshold).clamp(0.0, 1.0);
}

/// The overuse picture for a window of days ending now.
class OveruseReport {
  const OveruseReport({
    required this.counts,
    required this.windowDays,
    required this.anyMedicineDays,
  });

  final List<ClassCount> counts;
  final int windowDays;

  /// Days with any medicine at all, whichever class. This is the number the
  /// report has always shown; it is not itself a threshold.
  final int anyMedicineDays;

  /// Classes that reached their own threshold, worst first.
  List<ClassCount> get reached =>
      counts.where((c) => c.reached).toList()
        ..sort((a, b) => b.days.compareTo(a.days));

  bool get anyReached => reached.isNotEmpty;
}

/// Counts medicine days per class over the last [windowDays] days.
OveruseReport overuseReport(
  List<Attack> attacks, {
  required DateTime now,
  int windowDays = 30,
}) {
  final start = DateTime(now.year, now.month, now.day)
      .subtract(Duration(days: windowDays - 1));
  final perClass = <DrugClass, Set<String>>{};
  final anyDays = <String>{};

  for (final a in attacks) {
    final day = DateTime(a.start.year, a.start.month, a.start.day);
    if (day.isBefore(start)) continue;
    if (a.medicines.isEmpty) continue;
    final key =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    anyDays.add(key);
    for (final m in a.medicines) {
      final c = classOf(m.termId);
      perClass.putIfAbsent(c, () => <String>{}).add(key);
    }
  }

  final counts = <ClassCount>[
    for (final c in DrugClass.values)
      if (c != DrugClass.other && perClass.containsKey(c))
        ClassCount(
          drugClass: c,
          days: perClass[c]!.length,
          threshold: thresholdFor(c),
        ),
  ]..sort((a, b) => b.fraction.compareTo(a.fraction));

  return OveruseReport(
    counts: counts,
    windowDays: windowDays,
    anyMedicineDays: anyDays.length,
  );
}

/// The Arabic and English names of a class, supplied by the caller so this file
/// stays free of localisation.
String classLabel(DrugClass c, {required bool arabic}) => switch (c) {
      DrugClass.simpleAnalgesic => arabic ? 'مسكن بسيط' : 'Simple analgesic',
      DrugClass.combination => arabic ? 'مسكن مركّب' : 'Combination analgesic',
      DrugClass.triptan => arabic ? 'تريبتان' : 'Triptan',
      DrugClass.ergot => arabic ? 'إرغوتامين' : 'Ergotamine',
      DrugClass.opioid => arabic ? 'مسكن أفيوني' : 'Opioid',
      DrugClass.other => arabic ? 'أخرى' : 'Other',
    };
