import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_diary/app.dart';
import 'package:migraine_diary/data/repository.dart';
import 'package:migraine_diary/data/store.dart';

/// Frames of the real screens, rendered with real data and the real font, so
/// every store screenshot can be looked at before it is used.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final now = DateTime.now();
  DateTime at(int daysAgo, int hour) {
    final d = now.subtract(Duration(days: daysAgo));
    return DateTime(d.year, d.month, d.day, hour);
  }

  Map<String, dynamic> attack(int daysAgo, int hour, int lengthHours, int severity,
          List<String> symptoms, List<String> triggers, List<Map<String, dynamic>> meds,
          String menstrual) =>
      {
        'id': 'a$daysAgo',
        'start': at(daysAgo, hour).toIso8601String(),
        'end': at(daysAgo, hour).add(Duration(hours: lengthHours)).toIso8601String(),
        'severity': severity,
        'symptoms': symptoms,
        'medicines': meds,
        'triggers': triggers,
        'menstrual': menstrual,
        'notes': '',
      };

  final seed = jsonEncode({
    'version': 1,
    'settings': {'arabic': true, 'trackMenstrual': true},
    'attacks': [
      attack(1, 9, 5, 8, ['nausea', 'photophobia', 'aura_visual'], ['poor_sleep', 'stress'],
          [{'termId': 'sumatriptan', 'customName': '', 'dose': '50 mg', 'prescribed': true}], 'before'),
      attack(4, 18, 4, 6, ['nausea'], ['weather'],
          [{'termId': 'ibuprofen', 'customName': '', 'dose': '400 mg', 'prescribed': false}], 'none'),
      attack(9, 8, 3, 5, ['photophobia', 'fatigue'], ['screens'], [], 'none'),
      attack(14, 20, 6, 7, ['nausea', 'dizziness'], ['skipped_meal'],
          [{'termId': 'paracetamol', 'customName': '', 'dose': '1 g', 'prescribed': false}], 'after'),
      attack(21, 7, 4, 6, ['photophobia'], ['poor_sleep'], [], 'none'),
    ],
  });

  Future<void> boot(WidgetTester tester) async {
    final loader = FontLoader('Almarai')
      ..addFont(rootBundle.load('assets/fonts/Almarai-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Almarai-Bold.ttf'));
    await loader.load();
    tester.view.physicalSize = const Size(1080, 2160);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [diaryStoreProvider.overrideWithValue(MemoryDiaryStore(seed))],
        child: const MigraineApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('home', (tester) async {
    await boot(tester);
    await expectLater(find.byType(MigraineApp), matchesGoldenFile('goldens/s1_home.png'));
  });

  testWidgets('entry', (tester) async {
    await boot(tester);
    await tester.tap(find.text('بدء نوبة'));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MigraineApp), matchesGoldenFile('goldens/s2_entry.png'));
  });

  testWidgets('calendar', (tester) async {
    await boot(tester);
    await tester.tap(find.text('التقويم').first);
    await tester.pumpAndSettle();
    await expectLater(find.byType(MigraineApp), matchesGoldenFile('goldens/s3_calendar.png'));
  });

  testWidgets('report', (tester) async {
    await boot(tester);
    await tester.tap(find.text('التقرير').first);
    await tester.pumpAndSettle();
    await expectLater(find.byType(MigraineApp), matchesGoldenFile('goldens/s4_report.png'));
  });

  testWidgets('red flags', (tester) async {
    await boot(tester);
    await tester.tap(find.byIcon(Icons.health_and_safety_outlined));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MigraineApp), matchesGoldenFile('goldens/s5_redflags.png'));
  });
}
