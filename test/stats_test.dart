import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_diary/data/models.dart';
import 'package:migraine_diary/data/stats.dart';

Attack at(DateTime start, {DateTime? end, int severity = 5, List<String> symptoms = const [], List<MedicineDose> medicines = const []}) =>
    Attack(
      id: start.microsecondsSinceEpoch.toString(),
      start: start,
      end: end,
      severity: severity,
      symptoms: symptoms,
      medicines: medicines,
    );

void main() {
  test('frequency and severity over a week', () {
    final now = DateTime(2026, 12, 18, 12);
    final attacks = [
      at(DateTime(2026, 12, 17, 9), end: DateTime(2026, 12, 17, 13), severity: 6),
      at(DateTime(2026, 12, 15, 20), end: DateTime(2026, 12, 15, 23), severity: 8),
      at(DateTime(2026, 11, 1, 9), severity: 3),
    ];
    final stats = statsFor(attacks, DateTime(2026, 12, 12), now, 7);
    expect(stats.count, 2);
    expect(stats.perWeek, closeTo(2, 0.001));
    expect(stats.averageSeverity, closeTo(7, 0.001));
    expect(stats.averageDuration, const Duration(hours: 3, minutes: 30));
    expect(stats.headacheDays, 2);
  });

  test('medicine days count distinct days', () {
    final attacks = [
      at(DateTime(2026, 12, 17, 9), medicines: const [MedicineDose(termId: 'ibuprofen')]),
      at(DateTime(2026, 12, 17, 18), medicines: const [MedicineDose(termId: 'paracetamol')]),
      at(DateTime(2026, 12, 16, 8), medicines: const [MedicineDose(termId: 'ibuprofen')]),
    ];
    final stats = statsFor(attacks, DateTime(2026, 12, 1), DateTime(2027, 1, 1), 30);
    expect(stats.medicineDays, 2);
  });

  test('eight-week progress reaches complete after 56 days', () {
    final start = DateTime(2026, 10, 1, 10);
    final attacks = [at(start)];
    final early = EightWeekProgress.of(attacks, DateTime(2026, 10, 20));
    expect(early.complete, isFalse);
    expect(early.daysToGo, greaterThan(0));
    final done = EightWeekProgress.of(attacks, DateTime(2026, 11, 30));
    expect(done.complete, isTrue);
    expect(done.percent, greaterThan(0));
  });

  test('empty diary reports zero rather than throwing', () {
    final stats = statsFor(const [], DateTime(2026, 1, 1), DateTime(2026, 2, 1), 30);
    expect(stats.count, 0);
    expect(stats.averageSeverity, 0);
    expect(stats.averageDuration, Duration.zero);
    expect(EightWeekProgress.of(const [], DateTime(2026, 1, 1)).percent, 0);
  });

  test('symptom tally is ordered by count', () {
    final attacks = [
      at(DateTime(2026, 12, 1), symptoms: const ['nausea', 'photophobia']),
      at(DateTime(2026, 12, 2), symptoms: const ['nausea']),
    ];
    final stats = statsFor(attacks, DateTime(2026, 11, 1), DateTime(2027, 1, 1), 60);
    expect(stats.topSymptoms().first.key, 'nausea');
    expect(stats.topSymptoms().first.value, 2);
  });
}
