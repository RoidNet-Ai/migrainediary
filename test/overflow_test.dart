import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_diary/app.dart';
import 'package:migraine_diary/data/repository.dart';
import 'package:migraine_diary/data/store.dart';
import 'package:migraine_diary/ui/clock.dart';

/// Every screen at the narrowest phone width, plus the dialogs that a golden
/// frame never opens.
///
/// This exists because a button with an infinite minimum width only fails
/// where its parent is unbounded: inside a Row, an Align, or a dialog action
/// row. A golden of the happy path never catches it, and on a phone it shows up
/// as a button that does nothing or a header that overflows. A RenderFlex
/// overflow throws in a widget test, so rendering at 320 wide is the assertion.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
  });
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearAccessibilityFeaturesTestValue();
  });

  final seed = '{"version":1,"settings":{"arabic":true,"trackMenstrual":true,'
      '"localeChosen":true,"onboarded":true},"attacks":['
      '{"id":"a1","start":"${AppClock.now().toIso8601String()}",'
      '"severity":8,"symptoms":["nausea"],"medicines":[],"triggers":[],'
      '"menstrual":"","notes":""}]}';

  Future<void> pumpAt(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          diaryStoreProvider.overrideWithValue(MemoryDiaryStore(seed)),
        ],
        child: const MigraineApp(),
      ),
    );
    await tester.pumpAndSettle();
  }


  /// Scrolls until the target exists, brings it fully into view, then taps.
  /// On a short screen a home shortcut or a settings row may not be built yet,
  /// and tapping a half-visible row misses it.
  Future<void> tapText(WidgetTester tester, String text) async {
    final matches = find.text(text);
    for (var i = 0; i < 12 && matches.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -240));
      await tester.pumpAndSettle();
    }
    final target = matches.first;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  const sizes = [Size(320, 568), Size(360, 640), Size(411, 891)];

  for (final size in sizes) {
    final w = size.width.toInt();

    testWidgets('home fits at $w', (tester) async {
      await pumpAt(tester, size);
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('entry fits at $w', (tester) async {
      await pumpAt(tester, size);
      await tester.tap(find.text('بدء نوبة'));
      await tester.pumpAndSettle();
      expect(find.text('شدة الألم'), findsOneWidget);
    });

    testWidgets('calendar and its day sheet fit at $w', (tester) async {
      await pumpAt(tester, size);
      await tapText(tester, 'التقويم');
      final day = AppClock.now().subtract(const Duration(days: 4)).day.toString();
      await tester.tap(find
          .descendant(of: find.byType(GridView), matching: find.text(day))
          .first);
      await tester.pumpAndSettle();
      // The sheet holds a full-width add button inside a Column: the other
      // place an infinite-width button shows up.
      expect(find.byType(BottomSheet), findsOneWidget);
    });

    testWidgets('report fits at $w', (tester) async {
      await pumpAt(tester, size);
      await tapText(tester, 'التقرير');
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('red flags fit at $w', (tester) async {
      await pumpAt(tester, size);
      await tester.tap(find.byIcon(Icons.health_and_safety_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('the delete dialog fits at $w', (tester) async {
      await pumpAt(tester, size);
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      await tapText(tester, 'حذف كل الإدخالات');
      // The dialog action row is exactly where an infinite-width button
      // overflows.
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
    });

    testWidgets('the paywall fits at $w', (tester) async {
      await pumpAt(tester, size);
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      await tapText(tester, 'إزالة الإعلانات ودعم التطبيق');
      expect(find.text('دعم التطبيق'), findsOneWidget);
    });
  }
}
