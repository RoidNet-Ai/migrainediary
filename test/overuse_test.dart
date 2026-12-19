import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_diary/data/models.dart';
import 'package:migraine_diary/data/overuse.dart';

/// The counter is only useful if each class is measured against its own
/// ICHD-3 number. These are the boundaries that make the difference visible.
MedicineDose med(String termId) => MedicineDose(
      termId: termId,
      customName: '',
      dose: '',
      prescribed: true,
    );

Attack day(DateTime start, List<String> termIds) => Attack(
      id: 'a${start.microsecondsSinceEpoch}',
      start: start,
      severity: 6,
      symptoms: const [],
      medicines: termIds.map(med).toList(),
      triggers: const [],
      notes: '',
    );

List<Attack> daysOf(int n, String termId, DateTime now) => [
      for (var i = 0; i < n; i++)
        day(DateTime(now.year, now.month, now.day).subtract(Duration(days: i)),
            [termId]),
    ];

void main() {
  final now = DateTime(2026, 12, 19, 10);

  test('a simple analgesic is overused at 15 days, not at 14', () {
    final fourteen = overuseReport(daysOf(14, 'paracetamol', now), now: now);
    expect(fourteen.anyReached, isFalse);
    final fifteen = overuseReport(daysOf(15, 'paracetamol', now), now: now);
    expect(fifteen.anyReached, isTrue);
    expect(fifteen.reached.first.threshold, 15);
  });

  test('a triptan is overused at 10 days, not at 9', () {
    expect(overuseReport(daysOf(9, 'sumatriptan', now), now: now).anyReached,
        isFalse);
    final ten = overuseReport(daysOf(10, 'sumatriptan', now), now: now);
    expect(ten.anyReached, isTrue);
    expect(ten.reached.first.threshold, 10);
  });

  test('a combination analgesic follows the 10-day line', () {
    expect(
        overuseReport(daysOf(10, 'caffeine_analgesic', now), now: now)
            .anyReached,
        isTrue);
    expect(overuseReport(daysOf(9, 'caffeine_analgesic', now), now: now)
        .anyReached, isFalse);
  });

  test('two medicines on one day count as one day', () {
    final attacks = [
      for (var i = 0; i < 10; i++)
        day(
          DateTime(now.year, now.month, now.day).subtract(Duration(days: i)),
          ['paracetamol', 'sumatriptan'],
        ),
    ];
    final r = overuseReport(attacks, now: now);
    expect(r.anyMedicineDays, 10);
    // The triptan reached its 10-day line; the simple analgesic has not reached
    // its 15-day one, on the same ten days.
    expect(r.reached.map((c) => c.drugClass), [DrugClass.triptan]);
  });

  test('days older than the window are ignored', () {
    final attacks = [
      ...daysOf(10, 'sumatriptan', now),
      for (var i = 40; i < 50; i++)
        day(DateTime(now.year, now.month, now.day).subtract(Duration(days: i)),
            ['sumatriptan']),
    ];
    final r = overuseReport(attacks, now: now);
    expect(r.reached.first.days, 10);
  });

  test('a medicine with no threshold is not counted as overuse', () {
    final r = overuseReport(daysOf(20, 'metoclopramide', now), now: now);
    expect(r.counts, isEmpty);
    expect(r.anyReached, isFalse);
    expect(r.anyMedicineDays, 20);
  });

  test('classes are named in both languages', () {
    expect(classLabel(DrugClass.triptan, arabic: true), 'تريبتان');
    expect(classLabel(DrugClass.triptan, arabic: false), 'Triptan');
  });
}
