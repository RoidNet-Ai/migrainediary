import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_diary/app.dart';
import 'package:migraine_diary/data/repository.dart';
import 'package:migraine_diary/data/store.dart';
import 'package:migraine_diary/monetization/purchases.dart';
import 'package:migraine_diary/l10n/app_localizations.dart';
import 'package:migraine_diary/ui/clock.dart';
import 'package:migraine_diary/ui/widgets.dart';

/// Raw store captures for the designer (Omar, musa #29): the real screens
/// 1-10 in the brief's order, English and Arabic, phone and iPad sizes,
/// seeded with a filled six-month diary. Run only through
/// .github/workflows/capture_screens.yml with --update-goldens; the PNGs
/// land in store/raw-captures/2026-12-21/. CI excludes this file.
///
/// The supporter flag is set in the test only, so the analysis is open and
/// no ad or rewarded card can appear in a capture. Shipped behaviour is
/// unchanged: nothing here runs in the app.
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
  if (_iconFontPath() == null) return;

  final now = DateTime(2026, 12, 18, 10, 30);
  DateTime at(int daysAgo, int hour) {
    final d = now.subtract(Duration(days: daysAgo));
    return DateTime(d.year, d.month, d.day, hour);
  }

  // daysAgo, hour, lengthHours, severity. December has two entries on the
  // 14th so the calendar day sheet is filled; the six months rise
  // 3, 4, 4, 5, 6, 6 headache days for the analysis pattern.
  const plan = <List<int>>[
    [1, 9, 5, 8], [4, 8, 3, 6], [4, 18, 4, 7], [6, 10, 4, 6],
    [9, 8, 3, 5], [13, 14, 6, 7], [16, 9, 4, 6],
    [23, 11, 5, 7], [27, 9, 4, 6], [31, 16, 3, 5], [36, 8, 6, 8],
    [41, 13, 4, 6], [46, 10, 5, 7],
    [52, 9, 4, 6], [57, 15, 3, 5], [63, 8, 5, 7], [69, 12, 4, 6],
    [75, 10, 6, 8],
    [82, 9, 4, 6], [88, 14, 3, 5], [95, 8, 5, 7], [102, 11, 4, 6],
    [110, 10, 4, 6], [118, 9, 5, 7], [126, 15, 3, 5], [134, 8, 4, 6],
    [142, 12, 5, 7], [150, 9, 4, 6], [158, 10, 3, 5],
  ];
  const symptomSets = [
    ['nausea', 'photophobia', 'aura_visual'],
    ['nausea', 'dizziness'],
    ['photophobia', 'fatigue'],
    ['nausea', 'phonophobia'],
    ['blurred_vision', 'nausea'],
  ];
  const triggerSets = [
    ['poor_sleep', 'stress'],
    ['weather'],
    ['screens', 'bright_light'],
    ['skipped_meal', 'dehydration'],
    ['stress'],
  ];

  String seed(bool arabic, {bool onboarded = true}) => jsonEncode({
        'version': 1,
        'settings': {
          'arabic': arabic,
          'trackMenstrual': false,
          'localeChosen': true,
          'onboarded': onboarded,
        },
        'midas': [
          {
            'id': 'm1',
            'date': at(100, 9).toIso8601String(),
            'days': [2, 3, 3, 2, 2],
            'headacheDays': 11,
            'intensity': 6,
          },
          {
            'id': 'm2',
            'date': at(60, 9).toIso8601String(),
            'days': [3, 3, 4, 3, 2],
            'headacheDays': 13,
            'intensity': 7,
          },
          {
            'id': 'm3',
            'date': at(5, 9).toIso8601String(),
            'days': [3, 4, 5, 4, 2],
            'headacheDays': 14,
            'intensity': 7,
          },
        ],
        'attacks': [
          for (var i = 0; i < plan.length; i++)
            {
              'id': 'a$i',
              'start': at(plan[i][0], plan[i][1]).toIso8601String(),
              'end': at(plan[i][0], plan[i][1])
                  .add(Duration(hours: plan[i][2]))
                  .toIso8601String(),
              'severity': plan[i][3],
              'symptoms': symptomSets[i % symptomSets.length],
              'medicines': i % 3 == 2
                  ? <Map<String, dynamic>>[]
                  : [
                      {
                        'termId': i % 3 == 0 ? 'sumatriptan' : 'ibuprofen',
                        'customName': '',
                        'dose': i % 3 == 0 ? '50 mg' : '400 mg',
                        'prescribed': i % 3 == 0,
                      }
                    ],
              'triggers': triggerSets[i % triggerSets.length],
              'menstrual': i % 5 == 0 ? 'before' : 'none',
              'notes': i == 0
                  ? (arabic
                      ? 'بدأت بعد نوم قصير، وخفّت بعد الدواء والراحة في غرفة مظلمة.'
                      : 'Started after a short night. Eased after the medicine and rest in a dark room.')
                  : '',
            },
        ],
      });

  Future<void> boot(WidgetTester tester, bool arabic, Size physical,
      double dpr,
      {bool onboarded = true}) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    AppClock.freeze(now);
    addTearDown(AppClock.reset);
    PurchasesService.paid.value = true;
    PurchasesService.supporter.value = true;
    addTearDown(() {
      PurchasesService.paid.value = false;
      PurchasesService.supporter.value = false;
    });
    final almarai = FontLoader('Almarai')
      ..addFont(rootBundle.load('assets/fonts/Almarai-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Almarai-Bold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Almarai-ExtraBold.ttf'));
    await almarai.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(
          File(_iconFontPath()!).readAsBytesSync())));
    await icons.load();
    tester.view.physicalSize = physical;
    tester.view.devicePixelRatio = dpr;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          diaryStoreProvider.overrideWithValue(
              MemoryDiaryStore(seed(arabic, onboarded: onboarded)))
        ],
        child: const MigraineApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Map<String, String> labels(bool arabic) => arabic
      ? {
          'calendar': 'التقويم',
          'report': 'التقرير',
          'recent': 'أحدث الإدخالات',
          'analysis': 'التحليل',
          'medicines': 'الأدوية المتناولة',
          'next': 'التالي',
        }
      : {
          'calendar': 'Calendar',
          'report': 'Report',
          'recent': 'Recent entries',
          'analysis': 'Analysis',
          'medicines': 'Medicines taken',
          'next': 'Next',
        };

  Future<void> openEntry(WidgetTester t, Map<String, String> l) async {
    await t.scrollUntilVisible(find.text(l['recent']!), 300,
        scrollable: find.byType(Scrollable).first);
    await t.pumpAndSettle();
    await t.tap(find.byType(ListTile).first);
    await t.pumpAndSettle();
  }

  Future<void> go(WidgetTester t, int screen, Map<String, String> l) async {
    switch (screen) {
      case 1:
        break;
      case 2:
        await openEntry(t, l);
      case 3:
        await t.tap(find.text(l['calendar']!).first);
        await t.pumpAndSettle();
      case 4:
        await t.tap(find.text(l['calendar']!).first);
        await t.pumpAndSettle();
        await t.tap(find.descendant(
            of: find.byType(GridView), matching: find.text('14')));
        await t.pumpAndSettle();
      case 5:
        await t.tap(find.text(l['report']!).first);
        await t.pumpAndSettle();
      case 6:
        await t.tap(find.byIcon(Icons.health_and_safety_outlined));
        await t.pumpAndSettle();
      case 7:
        await t.tap(find.text(l['report']!).first);
        await t.pumpAndSettle();
        await t.ensureVisible(find.text(l['analysis']!).first);
        await t.pumpAndSettle();
        await t.tap(find.text(l['analysis']!).first);
        await t.pumpAndSettle();
      case 8:
        await t.tap(find.text(l['report']!).first);
        await t.pumpAndSettle();
        await t.tap(find.byIcon(Icons.assignment_outlined));
        await t.pumpAndSettle();
        // Answer every question: 3, 4, 5, 4, 2, then A 14, B 7. Each
        // plus is found inside its own question card: the lazy list
        // unbuilds cards above the fold, so a plain index finder breaks.
        const answers = [3, 4, 5, 4, 2, 14, 7];
        final loc = lookupAppLocalizations(
            Locale(l['next'] == 'Next' ? 'en' : 'ar'));
        final questions = [
          loc.midasQ1, loc.midasQ2, loc.midasQ3, loc.midasQ4, loc.midasQ5,
          loc.midasQA, loc.midasQB,
        ];
        for (var q = 0; q < answers.length; q++) {
          await t.scrollUntilVisible(find.text(questions[q]), 300,
              scrollable: find.byType(Scrollable).first);
          await t.pumpAndSettle();
          final plus = find.descendant(
            of: find.ancestor(
                of: find.text(questions[q]),
                matching: find.byType(SectionCard)),
            matching: find.byIcon(Icons.add),
          );
          await t.ensureVisible(plus);
          await t.pumpAndSettle();
          for (var n = 0; n < answers[q]; n++) {
            await t.tap(plus);
            await t.pump();
          }
          await t.pumpAndSettle();
        }
        // Back to the top so the filled answers are what the frame shows.
        await t.drag(find.byType(ListView).first, const Offset(0, 4000));
        await t.pumpAndSettle();
      case 9:
        await openEntry(t, l);
        // Anchor on the medicines card so medicine, triggers and notes
        // all fit the frame with nothing cropped at the top.
        await t.scrollUntilVisible(find.text(l['medicines']!), 300,
            scrollable: find.byType(Scrollable).first);
        await t.pumpAndSettle();
        await t.ensureVisible(find.text(l['medicines']!));
        await t.pumpAndSettle();
        await t.drag(find.byType(ListView).first, const Offset(0, -30));
        await t.pumpAndSettle();
      case 10:
        await t.tap(find.text(l['next']!));
        await t.pumpAndSettle();
        await t.tap(find.text(l['next']!));
        await t.pumpAndSettle();
    }
  }

  const names = {
    1: '01-home',
    2: '02-entry',
    3: '03-calendar',
    4: '04-day',
    5: '05-report',
    6: '06-urgent-signs',
    7: '07-analysis',
    8: '08-midas',
    9: '09-triggers-medicine-notes',
    10: '10-privacy',
  };

  for (final device in ['phone', 'ipad']) {
    final physical =
        device == 'phone' ? const Size(1290, 2796) : const Size(2048, 2732);
    final dpr = device == 'phone' ? 3.0 : 2.0;
    for (final arabic in [false, true]) {
      final lang = arabic ? 'ar' : 'en';
      for (var screen = 1; screen <= 10; screen++) {
        testWidgets('capture $device $lang $screen', (tester) async {
          await boot(tester, arabic, physical, dpr,
              onboarded: screen != 10);
          await go(tester, screen, labels(arabic));
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(MigraineApp),
            matchesGoldenFile(
                '../store/raw-captures/2026-12-21/$device/$lang/${names[screen]}.png'),
          );
        });
      }
    }
  }
}
