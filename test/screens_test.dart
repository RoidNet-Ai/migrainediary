import 'dart:convert';
import 'dart:io';

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_diary/app.dart';
import 'package:migraine_diary/data/repository.dart';
import 'package:migraine_diary/data/store.dart';
import 'package:migraine_diary/ui/clock.dart';

/// Store frames of the real screens, rendered with real data, the real Arabic
/// font and the real icon font, so nothing in a listing is a mock-up.
final boundaryKey = GlobalKey();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // A frozen clock, so the same frame comes out on every run.
  final now = DateTime(2026, 12, 18, 10, 30);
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

  String seed(bool arabic) => jsonEncode({
        'version': 1,
        'settings': {'arabic': arabic, 'trackMenstrual': true},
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

  Future<void> boot(WidgetTester tester, bool arabic) async {
    // Frozen per test, and reset after it, so no test inherits another's clock.
    AppClock.freeze(now);
    addTearDown(AppClock.reset);
    final almarai = FontLoader('Almarai')
      ..addFont(rootBundle.load('assets/fonts/Almarai-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Almarai-Bold.ttf'));
    await almarai.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(
          File('/tmp/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')
              .readAsBytesSync())));
    await icons.load();

    tester.view.physicalSize = const Size(1080, 2160);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [diaryStoreProvider.overrideWithValue(MemoryDiaryStore(seed(arabic)))],
        child: const MigraineApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Writes the frame at exact phone pixels rather than the golden harness's
  /// own scaling, so Play gets a 1080x2160 image.
  Future<void> capture(WidgetTester tester, String path) async {
    final boundary =
        boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
  }

  const labels = {
    true: {
      'start': 'بدء نوبة',
      'calendar': 'التقويم',
      'report': 'التقرير',
      'sources': 'المصادر',
    },
    false: {
      'start': 'Start an attack',
      'calendar': 'Calendar',
      'report': 'Report',
      'sources': 'Sources',
    },
  };


  Future<void> shot(
    WidgetTester tester, {
    required bool arabic,
    required String name,
    required Future<void> Function(WidgetTester, Map<String, String>) go,
  }) async {
    await boot(tester, arabic);
    await go(tester, labels[arabic]!);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MigraineApp),
      matchesGoldenFile('goldens/${arabic ? 'ar' : 'en'}_$name.png'),
    );
  }

  for (final arabic in [true, false]) {
    final tag = arabic ? 'ar' : 'en';

    testWidgets('$tag 1 home', (tester) => shot(tester,
        arabic: arabic, name: '1_home', go: (t, l) async {}));

    testWidgets('$tag 2 entry', (tester) => shot(tester,
        arabic: arabic,
        name: '2_entry',
        go: (t, l) async => t.tap(find.text(l['start']!))));

    testWidgets('$tag 3 calendar', (tester) => shot(tester,
        arabic: arabic,
        name: '3_calendar',
        go: (t, l) async => t.tap(find.text(l['calendar']!).first)));

    testWidgets('$tag 4 day', (tester) => shot(tester,
        arabic: arabic,
        name: '4_day',
        go: (t, l) async {
          await t.tap(find.text(l['calendar']!).first);
          await t.pumpAndSettle();
          final day = now.subtract(const Duration(days: 4)).day.toString();
          await t.tap(find.descendant(
              of: find.byType(GridView), matching: find.text(day)));
        }));

    testWidgets('$tag 5 report', (tester) => shot(tester,
        arabic: arabic,
        name: '5_report',
        go: (t, l) async => t.tap(find.text(l['report']!).first)));

    testWidgets('$tag 6 redflags', (tester) => shot(tester,
        arabic: arabic,
        name: '6_redflags',
        go: (t, l) async => t.tap(find.byIcon(Icons.health_and_safety_outlined))));

    testWidgets('$tag 7 settings', (tester) => shot(tester,
        arabic: arabic,
        name: '7_settings',
        go: (t, l) async => t.tap(find.byIcon(Icons.settings_outlined))));

    testWidgets('$tag 8 sources', (tester) => shot(tester,
        arabic: arabic,
        name: '8_sources',
        go: (t, l) async {
          await t.tap(find.byIcon(Icons.settings_outlined));
          await t.pumpAndSettle();
          await t.tap(find.text(l['sources']!).first);
        }));
  }
}
