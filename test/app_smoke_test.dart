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
    final store = MemoryDiaryStore();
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

  testWidgets('english UI renders after the setting changes', (tester) async {
    final store = MemoryDiaryStore(
      '{"version":1,"settings":{"arabic":false,"trackMenstrual":true},"attacks":[]}',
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
