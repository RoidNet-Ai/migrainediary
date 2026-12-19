import '../data/models.dart';
import '../data/overuse.dart';
import '../data/stats.dart';
import '../data/vocab.dart';

/// Everything the report screen and the PDF need, computed once.
class ReportBundle {
  const ReportBundle({
    required this.stats,
    required this.symptoms,
    required this.triggers,
    required this.menstrual,
    required this.medicineOveruse,
    required this.medicineDaysLastMonth,
    required this.overuse,
    required this.arabic,
    required this.from,
    required this.to,
  });

  final PeriodStats stats;
  final List<(String, int)> symptoms;
  final List<(String, int)> triggers;
  final Map<MenstrualLink, int> menstrual;
  final bool medicineOveruse;
  final int medicineDaysLastMonth;

  /// The class-by-class count that decides [medicineOveruse].
  final OveruseReport overuse;
  final bool arabic;
  final DateTime from;
  final DateTime to;

  String label(String id, List<Term> vocab) {
    final t = termById(vocab, id);
    return t?.label(arabic) ?? id;
  }
}

ReportBundle buildBundle({
  required List<Attack> attacks,
  required DateTime from,
  required DateTime to,
  required int days,
  required bool arabic,
  required DateTime now,
}) {
  final stats = statsFor(attacks, from, to, days);
  final monthStart = DateTime(now.year, now.month, 1);
  final monthStats = statsFor(attacks, monthStart, now.add(const Duration(days: 1)), 30);
  final overuse = overuseReport(attacks, now: now);
  return ReportBundle(
    stats: stats,
    symptoms: [for (final e in stats.topSymptoms()) (e.key, e.value)],
    triggers: [for (final e in stats.topTriggers()) (e.key, e.value)],
    menstrual: stats.menstrualCounts,
    medicineOveruse: overuse.anyReached,
    medicineDaysLastMonth: monthStats.medicineDays,
    overuse: overuse,
    arabic: arabic,
    from: from,
    to: to,
  );
}
