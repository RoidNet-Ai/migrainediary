import 'dart:convert';
import 'dart:io';


import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_diary/app.dart';
import 'package:migraine_diary/data/repository.dart';
import 'package:migraine_diary/data/store.dart';
import 'package:migraine_diary/ui/clock.dart';

/// Store frames of the real screens, rendered with real data, the real Arabic
/// font and the real icon font, so nothing in a listing is a mock-up.
/// The Material icon font ships inside the SDK, not in the app. Without it a
/// frame shows empty boxes, so the frame suite runs only where the SDK is
/// present and is skipped on a machine that has no Flutter checkout.
String? _iconFontPath() {
  final root = Platform.environment['FLUTTER_ROOT'] ??
      Platform.environment['FLUTTER_SDK'] ??
      '/tmp/flutter';
  final path =
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  return File(path).existsSync() ? path : null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final iconFont = _iconFontPath();
  if (iconFont == null) return;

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
        'settings': {
          'arabic': arabic,
          'trackMenstrual': true,
          'localeChosen': true,
          'onboarded': true,
        },
        'midas': [
          {
            'id': 'm1',
            'date': at(5, 9).toIso8601String(),
            'days': [3, 4, 5, 4, 2],
            'headacheDays': 14,
            'intensity': 7,
          }
        ],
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

  Future<void> boot(WidgetTester tester, bool arabic,
      {Size physical = const Size(1080, 2160),
      bool empty = false,
      bool motion = false}) async {
    // Frames are captured with motion off unless the frame is about motion:
    // a looping animation never settles, and a still cannot show it anyway.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: !motion);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    // Frozen per test, and reset after it, so no test inherits another's clock.
    AppClock.freeze(now);
    addTearDown(AppClock.reset);
    final almarai = FontLoader('Almarai')
      ..addFont(rootBundle.load('assets/fonts/Almarai-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Almarai-Bold.ttf'));
    await almarai.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(
          File(_iconFontPath()!).readAsBytesSync())));
    await icons.load();

    tester.view.physicalSize = physical;
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    if (empty) {
      // Decode the asset into the image cache first: a golden captures what is
      // already painted, and an asset image decodes through real async I/O that
      // the fake-async test clock never runs.
      // Image.asset decodes through real async I/O, which a fake-async widget
      // test does not run: without this the picture is a white box.
      await tester.runAsync(() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              diaryStoreProvider.overrideWithValue(MemoryDiaryStore(jsonEncode({
                'version': 1,
                'settings': {
          'arabic': arabic,
          'trackMenstrual': true,
          'localeChosen': true,
          'onboarded': true,
        },
                'attacks': [],
              })))
            ],
            child: const MigraineApp(),
          ),
        );
      });
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await precacheImage(
          const AssetImage('assets/illustrations/empty_diary.jpg'),
          tester.element(find.byType(MigraineApp)),
        );
      });
      await tester.pumpAndSettle();
      return;
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          diaryStoreProvider.overrideWithValue(MemoryDiaryStore(empty
              ? jsonEncode({
                  'version': 1,
                  'settings': {
          'arabic': arabic,
          'trackMenstrual': true,
          'localeChosen': true,
          'onboarded': true,
        },
                  'attacks': [],
                })
              : seed(arabic)))
        ],
        child: const MigraineApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Boots with motion on, so a frame can be taken mid-animation. Nothing here
  /// may call pumpAndSettle: the breath never settles.
  Future<void> bootMoving(WidgetTester tester, bool arabic) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: false);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    AppClock.freeze(now);
    addTearDown(AppClock.reset);
    final almarai = FontLoader('Almarai')
      ..addFont(rootBundle.load('assets/fonts/Almarai-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Almarai-Bold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Almarai-ExtraBold.ttf'));
    await almarai.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(
          File(_iconFontPath()!).readAsBytesSync())));
    await icons.load();
    tester.view.physicalSize = const Size(1080, 2160);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          diaryStoreProvider.overrideWithValue(MemoryDiaryStore(seed(arabic)))
        ],
        child: const MigraineApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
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
    Size physical = const Size(1080, 2160),
    String prefix = '',
    bool empty = false,
  }) async {
    await boot(tester, arabic, physical: physical, empty: empty);
    await go(tester, labels[arabic]!);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MigraineApp),
      matchesGoldenFile('goldens/$prefix${arabic ? 'ar' : 'en'}_$name.png'),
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

    // Internal frame, not a store screenshot: the MIDAS screen as a person
    // meets it, with the questions answered.
    testWidgets('$tag 10 midas', (tester) => shot(tester,
        arabic: arabic,
        name: '10_midas',
        go: (t, l) async {
          await t.tap(find.text(l['report']!).first);
          await t.pumpAndSettle();
          await t.tap(find.byIcon(Icons.assignment_outlined));
        }));

    testWidgets('$tag 11 insights', (tester) => shot(tester,
        arabic: arabic,
        name: '11_insights',
        go: (t, l) async {
          await t.tap(find.text(l['report']!).first);
          await t.pumpAndSettle();
          await t.tap(find.text(arabic ? 'التحليل' : 'Analysis').first);
        }));

    testWidgets('$tag 9 empty', (tester) => shot(tester,
        arabic: arabic,
        name: '9_empty',
        empty: true,
        go: (t, l) async {}));

    testWidgets('$tag 8 sources', (tester) => shot(tester,
        arabic: arabic,
        name: '8_sources',
        go: (t, l) async {
          await t.tap(find.byIcon(Icons.settings_outlined));
          await t.pumpAndSettle();
          // The Data card sits below the reminder card now, so the list has to
          // be scrolled before the row is on screen to tap.
          await t.drag(find.byType(Scrollable).first, const Offset(0, -320));
          await t.pumpAndSettle();
          for (var i = 0; i < 6 && find.text(l['sources']!).evaluate().isEmpty; i++) {
            await t.drag(find.byType(ListView).last, const Offset(0, -500));
            await t.pumpAndSettle();
          }
          await t.ensureVisible(find.text(l['sources']!).first);
          await t.pumpAndSettle();
          await t.tap(find.text(l['sources']!).first);
        }));
  }

  // The App Store wants 1290x2796 for a 6.7 inch phone; Play takes the
  // 1080x2160 set above. Same screens, same data, its own frame size.
  const iosSize = Size(1290, 2796);
  for (final arabic in [true, false]) {
    final tag = arabic ? 'ar' : 'en';

    testWidgets('$tag ios 1 home', (tester) => shot(tester,
        arabic: arabic,
        name: '1_home',
        physical: iosSize,
        prefix: 'ios_',
        go: (t, l) async {}));

    testWidgets('$tag ios 2 entry', (tester) => shot(tester,
        arabic: arabic,
        name: '2_entry',
        physical: iosSize,
        prefix: 'ios_',
        go: (t, l) async => t.tap(find.text(l['start']!))));

    testWidgets('$tag ios 3 calendar', (tester) => shot(tester,
        arabic: arabic,
        name: '3_calendar',
        physical: iosSize,
        prefix: 'ios_',
        go: (t, l) async => t.tap(find.text(l['calendar']!).first)));

    testWidgets('$tag ios 4 day', (tester) => shot(tester,
        arabic: arabic,
        name: '4_day',
        physical: iosSize,
        prefix: 'ios_',
        go: (t, l) async {
          await t.tap(find.text(l['calendar']!).first);
          await t.pumpAndSettle();
          final day = now.subtract(const Duration(days: 4)).day.toString();
          await t.tap(find.descendant(
              of: find.byType(GridView), matching: find.text(day)));
        }));

    testWidgets('$tag ios 5 report', (tester) => shot(tester,
        arabic: arabic,
        name: '5_report',
        physical: iosSize,
        prefix: 'ios_',
        go: (t, l) async => t.tap(find.text(l['report']!).first)));

    testWidgets('$tag ios 6 redflags', (tester) => shot(tester,
        arabic: arabic,
        name: '6_redflags',
        physical: iosSize,
        prefix: 'ios_',
        go: (t, l) async => t.tap(find.byIcon(Icons.health_and_safety_outlined))));

    testWidgets('$tag ios 7 settings', (tester) => shot(tester,
        arabic: arabic,
        name: '7_settings',
        physical: iosSize,
        prefix: 'ios_',
        go: (t, l) async => t.tap(find.byIcon(Icons.settings_outlined))));

    testWidgets('$tag ios 8 sources', (tester) => shot(tester,
        arabic: arabic,
        name: '8_sources',
        physical: iosSize,
        prefix: 'ios_',
        go: (t, l) async {
          await t.tap(find.byIcon(Icons.settings_outlined));
          await t.pumpAndSettle();
          for (var i = 0; i < 6 && find.text(l['sources']!).evaluate().isEmpty; i++) {
            await t.drag(find.byType(ListView).last, const Offset(0, -500));
            await t.pumpAndSettle();
          }
          await t.ensureVisible(find.text(l['sources']!).first);
          await t.pumpAndSettle();
          await t.tap(find.text(l['sources']!).first);
        }));
  }

  // Two frames of motion, taken mid-way, because a still of a finished state
  // says nothing about how it moves.
  testWidgets('ar motion: the ring mid-breath', (tester) async {
    await bootMoving(tester, true);
    // 2.5 s into a 5 s breath: the widest point of the inhale.
    await tester.pump(const Duration(milliseconds: 1250));
    await expectLater(find.byType(MigraineApp),
        matchesGoldenFile('goldens/motion_breath_ar.png'));
  });

  testWidgets('ar motion: the check on save, 260 ms in', (tester) async {
    await bootMoving(tester, true);
    await tester.tap(find.text('بدء نوبة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.drag(find.byType(ListView).first, const Offset(0, -4000));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('حفظ').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));
    await expectLater(find.byType(MigraineApp),
        matchesGoldenFile('goldens/motion_saved_ar.png'));
  });
}
