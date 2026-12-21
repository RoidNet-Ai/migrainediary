import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_diary/app.dart';
import 'package:migraine_diary/data/repository.dart';
import 'package:migraine_diary/data/store.dart';
import 'package:migraine_diary/ui/theme.dart';

/// Regression tests for Muhammad's 2026-12-21 APK feedback: dark-mode hero
/// contrast, the one-tap language switch, and the menstrual-link flow.
void main() {
  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
  });
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearAccessibilityFeaturesTestValue();
  });

  Future<void> boot(WidgetTester tester, MemoryDiaryStore store) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [diaryStoreProvider.overrideWithValue(store)],
        child: const MigraineApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('dark hero card is deep enough for white text, light is unchanged', () {
    final light = ColorScheme.fromSeed(
        seedColor: const Color(0xFF2B4A73), brightness: Brightness.light);
    final dark = ColorScheme.fromSeed(
        seedColor: const Color(0xFF2B4A73), brightness: Brightness.dark);
    expect(heroCardColor(light), light.primary);
    expect(heroCardColor(dark), isNot(dark.primary));
    // WCAG contrast of white on the dark hero must clear 7:1.
    final l = heroCardColor(dark).computeLuminance();
    expect(1.05 / (l + 0.05), greaterThan(7));
    // And white on the old pale dark primary really was the defect.
    final old = dark.primary.computeLuminance();
    expect(1.05 / (old + 0.05), lessThan(3));
  });

  testWidgets(
      'one tap on Arabic switches from an English phone, one tap back',
      (tester) async {
    TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
        const Locale('en');
    addTearDown(() => TestWidgetsFlutterBinding
        .instance.platformDispatcher.clearLocaleTestValue());
    // Fresh settings: stored default arabic=true, but nothing chosen yet,
    // so the English phone decides and the UI is English.
    final store = MemoryDiaryStore(
      '{"version":1,"settings":{"arabic":true,"trackMenstrual":true,'
      '"localeChosen":false,"onboarded":true},"attacks":[]}',
    );
    await boot(tester, store);
    expect(find.text('Migraine Diary'), findsOneWidget);

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    // The radio shows the language on screen (English), not the default.
    final radios = tester
        .widgetList<RadioListTile<bool>>(find.byType(RadioListTile<bool>))
        .toList();
    expect(radios.map((r) => r.groupValue), everyElement(isFalse));

    // ONE tap on Arabic switches immediately.
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('الإعدادات'), findsWidgets);
    var saved = jsonDecode((await store.read())!) as Map<String, dynamic>;
    expect(saved['settings']['arabic'], isTrue);
    expect(saved['settings']['localeChosen'], isTrue);

    // ONE tap back to English.
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
    saved = jsonDecode((await store.read())!) as Map<String, dynamic>;
    expect(saved['settings']['arabic'], isFalse);
    expect(saved['settings']['localeChosen'], isTrue);
  });

  String seedWithAttack({required bool trackMenstrual}) {
    final now = DateTime.now();
    final start = now.subtract(const Duration(hours: 3));
    return jsonEncode({
      'version': 1,
      'settings': {
        'arabic': false,
        'trackMenstrual': trackMenstrual,
        'localeChosen': true,
        'onboarded': true,
      },
      'attacks': [
        {
          'id': 'a1',
          'start': start.toIso8601String(),
          'end': now.subtract(const Duration(hours: 1)).toIso8601String(),
          'severity': 5,
          'symptoms': <String>[],
          'medicines': <dynamic>[],
          'triggers': <String>[],
          'menstrual': 'none',
          'notes': '',
        }
      ],
    });
  }

  Future<void> openEntry(WidgetTester tester) async {
    await tester.scrollUntilVisible(find.text('Recent entries'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();
  }

  Future<void> saveEntry(WidgetTester tester) async {
    await tester.scrollUntilVisible(find.text('Save'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  testWidgets('menstrual link: choose, save, reopen, edit, report counts it',
      (tester) async {
    final store = MemoryDiaryStore(seedWithAttack(trackMenstrual: true));
    await boot(tester, store);
    await openEntry(tester);
    await tester.scrollUntilVisible(
        find.text('Relation to your period'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(
        find.text(
            'Pick the closest one. You can change it later when you edit the entry.'),
        findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'During'));
    await tester.pumpAndSettle();
    await saveEntry(tester);

    var saved = jsonDecode((await store.read())!) as Map<String, dynamic>;
    expect(saved['attacks'][0]['menstrual'], 'during');

    // Reopen: the choice is preserved and editable.
    await openEntry(tester);
    await tester.scrollUntilVisible(
        find.text('Relation to your period'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    final during = tester
        .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'During'));
    expect(during.selected, isTrue);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Before'));
    await tester.pumpAndSettle();
    await saveEntry(tester);
    saved = jsonDecode((await store.read())!) as Map<String, dynamic>;
    expect(saved['attacks'][0]['menstrual'], 'before');

    // The doctor report counts it.
    await tester.tap(find.text('Doctor report').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Menstrual pattern'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.text('Menstrual pattern'), findsOneWidget);
    expect(find.text('Before'), findsWidgets);
  });

  testWidgets('menstrual section is hidden when the setting is off',
      (tester) async {
    final store = MemoryDiaryStore(seedWithAttack(trackMenstrual: false));
    await boot(tester, store);
    await openEntry(tester);
    await tester.drag(find.byType(ListView).first, const Offset(0, -4000));
    await tester.pumpAndSettle();
    expect(find.text('Relation to your period'), findsNothing);
    expect(find.text('Notes'), findsWidgets);
  });
}
