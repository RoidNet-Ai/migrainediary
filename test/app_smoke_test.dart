import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' show FakeAccessibilityFeatures;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_diary/app.dart';
import 'package:migraine_diary/data/repository.dart';
import 'package:migraine_diary/data/store.dart';

void main() {
  // Reduced motion, so a breathing animation cannot keep pumpAndSettle waiting.
  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
  });
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearAccessibilityFeaturesTestValue();
  });

  testWidgets('home screen renders in Arabic and starts an attack', (tester) async {
    final store = MemoryDiaryStore(
      '{"version":1,"settings":{"arabic":true,"trackMenstrual":true,"localeChosen":true,"onboarded":true},"attacks":[]}',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [diaryStoreProvider.overrideWithValue(store)],
        child: const MigraineApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Arabic first: the default locale is Arabic.
    expect(find.text('مذكرة الصداع النصفي'), findsOneWidget);
    expect(find.text('بدء نوبة'), findsOneWidget);

    await tester.tap(find.text('بدء نوبة'));
    await tester.pumpAndSettle();

    // The entry screen opens with the severity control, and saving is one
    // scroll away rather than buried in a wizard.
    expect(find.text('شدة الألم'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -4000));
    await tester.pumpAndSettle();
    expect(find.text('حفظ'), findsWidgets);
  });

  testWidgets('a fresh install on an Arabic phone opens the intro in Arabic',
      (tester) async {
    // No language has been chosen yet, so the phone decides. This is the case
    // that was broken elsewhere: the language a country expects never showed.
    TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
        const Locale('ar');
    addTearDown(() => TestWidgetsFlutterBinding
        .instance.platformDispatcher.clearLocaleTestValue());
    final store = MemoryDiaryStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [diaryStoreProvider.overrideWithValue(store)],
        child: const MigraineApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Page one: the gesture, then the duration, then privacy.
    expect(find.text('لمسة واحدة تبدأ النوبة'), findsOneWidget);
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('ثمانية أسابيع، ثم تقرير'), findsOneWidget);
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('لا حساب، ولا شيء يخرج من هاتفك'), findsOneWidget);

    // The last button ends the intro and the diary is there.
    await tester.tap(find.text('ابدأ'));
    await tester.pumpAndSettle();
    expect(find.text('مذكرة الصداع النصفي'), findsOneWidget);
  });

  testWidgets('a fresh install on a non-Arabic phone opens in English',
      (tester) async {
    TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
        const Locale('tr', 'TR');
    addTearDown(() => TestWidgetsFlutterBinding
        .instance.platformDispatcher.clearLocaleTestValue());
    final store = MemoryDiaryStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [diaryStoreProvider.overrideWithValue(store)],
        child: const MigraineApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('One tap starts an attack'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('english UI renders after the setting changes', (tester) async {
    final store = MemoryDiaryStore(
      '{"version":1,"settings":{"arabic":false,"trackMenstrual":true,"localeChosen":true,"onboarded":true},"attacks":[]}',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [diaryStoreProvider.overrideWithValue(store)],
        child: const MigraineApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Migraine Diary'), findsOneWidget);
    expect(find.text('Start an attack'), findsOneWidget);
  });
}
