import 'dart:math' as math;

import 'models.dart';

/// The eight-week window NICE CG150 1.1.4 asks for.
const int kEightWeeksDays = 56;

class PeriodStats {
  const PeriodStats({
    required this.attacks,
    required this.from,
    required this.to,
    required this.weekCount,
  });

  final List<Attack> attacks;
  final DateTime from;
  final DateTime to;
  final int weekCount;

  int get count => attacks.length;

  double get perWeek => weekCount == 0 ? 0 : count / weekCount;

  double get perMonth => weekCount == 0 ? 0 : count * 30 / (weekCount * 7);

  double get averageSeverity => attacks.isEmpty
      ? 0
      : attacks.map((a) => a.severity).reduce((a, b) => a + b) / count;

  Duration get averageDuration {
    final ended = attacks.where((a) => a.end != null).toList();
    if (ended.isEmpty) return Duration.zero;
    final total = ended.fold<int>(
        0, (sum, a) => sum + a.end!.difference(a.start).inMinutes);
    return Duration(minutes: total ~/ ended.length);
  }

  /// Distinct calendar days on which any medicine was taken.
  int get medicineDays {
    final days = <String>{};
    for (final a in attacks) {
      if (a.medicines.isEmpty) continue;
      days.add(_dayKey(a.start));
    }
    return days.length;
  }

  /// Days with at least one headache entry.
  int get headacheDays {
    final days = <String>{};
    for (final a in attacks) {
      days.add(_dayKey(a.start));
      final end = a.end;
      if (end != null && _dayKey(end) != _dayKey(a.start)) {
        days.add(_dayKey(end));
      }
    }
    return days.length;
  }

  List<MapEntry<String, int>> topSymptoms([int limit = 6]) =>
      _tally((a) => a.symptoms, limit);

  List<MapEntry<String, int>> topTriggers([int limit = 6]) =>
      _tally((a) => a.triggers, limit);

  Map<MenstrualLink, int> get menstrualCounts {
    final counts = <MenstrualLink, int>{};
    for (final a in attacks) {
      if (a.menstrual == MenstrualLink.none) continue;
      counts[a.menstrual] = (counts[a.menstrual] ?? 0) + 1;
    }
    return counts;
  }

  List<MapEntry<String, int>> _tally(
      List<String> Function(Attack) pick, int limit) {
    final counts = <String, int>{};
    for (final a in attacks) {
      for (final id in pick(a)) {
        counts[id] = (counts[id] ?? 0) + 1;
      }
    }
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(limit).toList();
  }

  static String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

PeriodStats statsFor(List<Attack> all, DateTime from, DateTime to, int days) {
  final attacks = all
      .where((a) => !a.start.isBefore(from) && a.start.isBefore(to))
      .toList();
  return PeriodStats(
    attacks: attacks,
    from: from,
    to: to,
    weekCount: math.max(1, (days / 7).round()),
  );
}

/// Progress toward the eight-week record: the window opens at the first entry
/// and runs 56 days from there.
class EightWeekProgress {
  const EightWeekProgress({
    required this.windowStart,
    required this.daysLogged,
    required this.percent,
    required this.daysToGo,
    required this.complete,
    required this.windowEnd,
  });

  final DateTime? windowStart;
  final int daysLogged;
  final double percent;
  final int daysToGo;
  final bool complete;
  final DateTime? windowEnd;

  static EightWeekProgress of(List<Attack> attacks, DateTime now) {
    if (attacks.isEmpty) {
      return const EightWeekProgress(
        windowStart: null,
        daysLogged: 0,
        percent: 0,
        daysToGo: kEightWeeksDays,
        complete: false,
        windowEnd: null,
      );
    }
    final sorted = [...attacks]..sort((a, b) => a.start.compareTo(b.start));
    final start = _dayStart(sorted.first.start);
    final end = start.add(const Duration(days: kEightWeeksDays));
    final logged = <String>{};
    for (final a in attacks) {
      logged.add(_key(a.start));
      if (a.end != null) logged.add(_key(a.end!));
    }
    final elapsed = now.isAfter(end) ? kEightWeeksDays : now.difference(start).inDays + 1;
    final covered = logged.length;
    final percent = (covered / kEightWeeksDays).clamp(0.0, 1.0);
    return EightWeekProgress(
      windowStart: start,
      daysLogged: covered,
      percent: percent,
      daysToGo: math.max(0, kEightWeeksDays - math.min(elapsed, kEightWeeksDays)),
      complete: elapsed >= kEightWeeksDays && covered > 0,
      windowEnd: end,
    );
  }

  static DateTime _dayStart(DateTime d) => DateTime(d.year, d.month, d.day);
  static String _key(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
