import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_diary/app.dart';
import 'package:migraine_diary/data/repository.dart';
import 'package:migraine_diary/data/store.dart';
import 'package:migraine_diary/reminders/reminders.dart';
import 'package:migraine_diary/ui/clock.dart';

/// A reminder surface that records what the app asked it to do, so the test can
/// check the order: permission first, then the schedule, and nothing at all
/// until the person turns it on.
class RecordingReminders implements Reminders {
  RecordingReminders({this.grant = true});

  final bool grant;
  int asked = 0;
  int scheduled = 0;
  int cancelled = 0;
  int? lastMinutes;

  @override
  Future<bool> askPermission() async {
    asked++;
    return grant;
  }

  @override
  Future<void> scheduleDaily({
    required int minutes,
    required String title,
    required String body,
  }) async {
    scheduled++;
    lastMinutes = minutes;
  }

  @override
  Future<void> cancel() async => cancelled++;
}

String seed({bool reminder = false, int minutes = 20 * 60}) => jsonEncode({
      'version': 2,
      'settings': {
        'arabic': true,
        'trackMenstrual': true,
        'localeChosen': true,
        'onboarded': true,
        'reminderEnabled': reminder,
        'reminderMinutes': minutes,
      },
      'attacks': [],
      'midas': [],
    });

Future<void> boot(
  WidgetTester tester,
  RecordingReminders reminders, {
  bool reminder = false,
}) async {
  AppClock.freeze(DateTime(2026, 12, 19, 10));
  addTearDown(AppClock.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      diaryStoreProvider.overrideWithValue(MemoryDiaryStore(seed(reminder: reminder))),
      remindersProvider.overrideWithValue(reminders),
    ],
    child: const MigraineApp(),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('nothing is asked and nothing is scheduled until he turns it on',
      (tester) async {
    final reminders = RecordingReminders();
    await boot(tester, reminders);
    expect(reminders.asked, 0);
    expect(reminders.scheduled, 0);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('ذكّرني مرة في اليوم'), findsOneWidget);
    expect(find.text('20:00'), findsNothing);
  });

  testWidgets('turning it on asks for the permission, then schedules',
      (tester) async {
    final reminders = RecordingReminders();
    await boot(tester, reminders);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byType(Switch).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(reminders.asked, 1);
    expect(reminders.scheduled, 1);
    expect(reminders.lastMinutes, 20 * 60);
    expect(find.text('20:00'), findsOneWidget);
  });

  testWidgets('a refused permission leaves the reminder off and says why',
      (tester) async {
    final reminders = RecordingReminders(grant: false);
    await boot(tester, reminders);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byType(Switch).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(reminders.asked, 1);
    expect(reminders.scheduled, 0);
    expect(find.textContaining('لم يُسمح بالإشعارات'), findsOneWidget);
    expect(find.text('20:00'), findsNothing);
  });

  testWidgets('turning it off cancels the schedule', (tester) async {
    final reminders = RecordingReminders();
    await boot(tester, reminders, reminder: true);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byType(Switch).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(reminders.cancelled, 1);
    expect(find.text('20:00'), findsNothing);
  });

  testWidgets('a reminder that was on is scheduled again at boot',
      (tester) async {
    final reminders = RecordingReminders();
    await boot(tester, reminders, reminder: true);
    expect(reminders.scheduled, 1);
    expect(reminders.lastMinutes, 20 * 60);
    expect(reminders.asked, 0);
  });
}
