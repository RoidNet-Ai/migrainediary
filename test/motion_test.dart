import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_diary/app.dart';
import 'package:migraine_diary/data/repository.dart';
import 'package:migraine_diary/data/store.dart';
import 'package:migraine_diary/ui/art.dart';
import 'package:migraine_diary/ui/clock.dart';
import 'package:migraine_diary/ui/motion.dart';
import 'package:migraine_diary/ui/widgets.dart';

/// Motion is proved here, not described.
///
/// Each test asserts a value that only holds while an animation is running, and
/// then asserts the same value is neutral at rest. Delete the animation and the
/// first expectation fails; break reduce-motion and the last one fails. That is
/// the only kind of motion test worth keeping.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const seed = '{"version":1,"settings":{"arabic":true,"trackMenstrual":true,'
      '"localeChosen":true,"onboarded":true},"attacks":['
      '{"id":"a1","start":"2026-12-18T09:00:00.000","end":"2026-12-18T13:24:00.000",'
      '"severity":7,"symptoms":["nausea"],"medicines":[],"triggers":[],'
      '"menstrual":"","notes":""}]}';

  void setReduceMotion(bool on) {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: on);
  }

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearAccessibilityFeaturesTestValue();
  });

  Widget app() => ProviderScope(
        overrides: [diaryStoreProvider.overrideWithValue(MemoryDiaryStore(seed))],
        child: const MigraineApp(),
      );

  Widget wrap(Widget child) =>
      MaterialApp(home: Scaffold(body: Center(child: child)));

  group('the primary control reacts to touch', () {
    testWidgets('it shrinks while the finger is down, then returns to rest',
        (tester) async {
      setReduceMotion(false);
      await tester.pumpWidget(wrap(
        PressableScale(
          child: FilledButton(onPressed: () {}, child: const Text('start')),
        ),
      ));

      final gesture =
          await tester.startGesture(tester.getCenter(find.byType(FilledButton)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 45));

      final ours = find.descendant(
        of: find.byType(PressableScale),
        matching: find.byType(ScaleTransition),
      );
      // The button carries a ScaleTransition of its own, so the assertion is
      // on the smallest scale under the wrapper: the press must register
      // somewhere, and only ours can take it below 1.
      final pressed = tester
          .widgetList<ScaleTransition>(ours)
          .map((s) => s.scale.value)
          .reduce((a, b) => a < b ? a : b);
      expect(pressed, lessThan(0.99),
          reason: 'a pressed control must shrink, or the tap has no weight');

      await gesture.up();
      await tester.pumpAndSettle();
      for (final s in tester.widgetList<ScaleTransition>(ours)) {
        expect(s.scale.value, 1.0, reason: 'every animation ends at rest');
      }
    });

    testWidgets('under reduce-motion it does not move at all', (tester) async {
      setReduceMotion(true);
      await tester.pumpWidget(wrap(
        PressableScale(
          child: FilledButton(onPressed: () {}, child: const Text('start')),
        ),
      ));
      final gesture =
          await tester.startGesture(tester.getCenter(find.byType(FilledButton)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 45));
      expect(
        find.descendant(
          of: find.byType(PressableScale),
          matching: find.byType(ScaleTransition),
        ),
        findsNothing,
      );
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  group('a card settles into place', () {
    testWidgets('it fades in rather than appearing', (tester) async {
      setReduceMotion(false);
      await tester.pumpWidget(wrap(const SectionCard(child: Text('body'))));
      await tester.pump(const Duration(milliseconds: 60));

      final card = find
          .descendant(
            of: find.byType(SectionCard),
            matching: find.byType(Opacity),
          )
          .first;
      final opacity = tester.widget<Opacity>(card).opacity;
      expect(opacity, lessThan(1.0),
          reason: 'a card that is already opaque at 60ms never animated');
      expect(opacity, greaterThan(0.0));

      await tester.pump(const Duration(milliseconds: 400));
      expect(
        tester
            .widget<Opacity>(find
                .descendant(
                  of: find.byType(SectionCard),
                  matching: find.byType(Opacity),
                )
                .first)
            .opacity,
        1.0,
      );
    });

    testWidgets('under reduce-motion it is simply there', (tester) async {
      setReduceMotion(true);
      await tester.pumpWidget(wrap(const SectionCard(child: Text('body'))));
      expect(
        find.descendant(
          of: find.byType(SectionCard),
          matching: find.byType(Opacity),
        ),
        findsNothing,
      );
    });
  });

  group('the month sweeps in', () {
    testWidgets('day cells are mid-fade when the month opens', (tester) async {
      setReduceMotion(false);
      await tester.pumpWidget(app());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('التقويم').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));

      final cells = find.descendant(
        of: find.byType(GridView),
        matching: find.byType(Opacity),
      );
      expect(cells, findsWidgets, reason: 'the grid must animate in');
      final fading = tester
          .widgetList<Opacity>(cells)
          .where((f) => f.opacity < 1.0)
          .length;
      expect(fading, greaterThan(0),
          reason: 'at 120ms some cells are still arriving');
    });

    testWidgets('under reduce-motion the grid is there at once', (tester) async {
      setReduceMotion(true);
      await tester.pumpWidget(app());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('التقويم').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.descendant(
          of: find.byType(GridView),
          matching: find.byType(Opacity),
        ),
        findsNothing,
      );
    });
  });

  group('the severity dial springs', () {
    testWidgets('the number overshoots then lands', (tester) async {
      setReduceMotion(false);
      int value = 5;
      await tester.pumpWidget(wrap(StatefulBuilder(
        builder: (context, setState) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SeverityDial(
              value: value,
              onChanged: (v) => setState(() => value = v),
              label: 'severity',
              caption: 'caption',
            ),
            TextButton(
              onPressed: () => setState(() => value = 9),
              child: const Text('bump'),
            ),
          ],
        ),
      )));

      await tester.tap(find.text('bump'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));

      final scales = tester
          .widgetList<Transform>(find.byType(Transform))
          .map((t) => t.transform.entry(0, 0))
          .where((s) => s > 1.001)
          .toList();
      expect(scales, isNotEmpty,
          reason: 'the number must scale with the change, not swap silently');

      await tester.pumpAndSettle();
      final settled = tester
          .widgetList<Transform>(find.byType(Transform))
          .map((t) => t.transform.entry(0, 0))
          .where((s) => s > 1.001)
          .toList();
      expect(settled, isEmpty, reason: 'it ends at rest');
    });

    testWidgets('under reduce-motion nothing scales', (tester) async {
      setReduceMotion(true);
      int value = 5;
      await tester.pumpWidget(wrap(StatefulBuilder(
        builder: (context, setState) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SeverityDial(
              value: value,
              onChanged: (v) => setState(() => value = v),
              label: 'severity',
              caption: 'caption',
            ),
            TextButton(
              onPressed: () => setState(() => value = 9),
              child: const Text('bump'),
            ),
          ],
        ),
      )));
      await tester.tap(find.text('bump'));
      await tester.pump();
      final scales = tester
          .widgetList<Transform>(find.byType(Transform))
          .map((t) => t.transform.entry(0, 0))
          .where((s) => s > 1.001)
          .toList();
      expect(scales, isEmpty);
    });
  });

  group('a route moves rather than cuts', () {
    testWidgets('the new page rises and fades in', (tester) async {
      setReduceMotion(false);
      await tester.pumpWidget(app());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 90));

      final slides = tester.widgetList<SlideTransition>(
        find.byType(SlideTransition),
      );
      expect(slides, isNotEmpty, reason: 'a route change must move');
      final rising = slides.where((s) => s.position.value.dy.abs() > 0.001);
      expect(rising, isNotEmpty,
          reason: 'the page starts displaced and settles to zero');

      await tester.pump(const Duration(milliseconds: 600));
      for (final s in tester.widgetList<SlideTransition>(
        find.byType(SlideTransition),
      )) {
        expect(s.position.value.dy.abs(), lessThan(0.001),
            reason: 'every route ends at rest');
      }
    });

    testWidgets('under reduce-motion the route is a cut', (tester) async {
      setReduceMotion(true);
      await tester.pumpWidget(app());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 90));
      final rising = tester
          .widgetList<SlideTransition>(find.byType(SlideTransition))
          .where((s) => s.position.value.dy.abs() > 0.001);
      expect(rising, isEmpty);
      await tester.pump(const Duration(milliseconds: 500));
    });
  });

  group('nothing animates where nobody can see it', () {
    testWidgets('the breathing ring stops when the app is backgrounded',
        (tester) async {
      setReduceMotion(false);
      await tester.pumpWidget(wrap(
        const BreathingRings(child: SizedBox(width: 80, height: 80)),
      ));
      await tester.pump(const Duration(milliseconds: 300));

      // The ring is a Transform driven by a controller, so the proof is that
      // the value stops changing when the app is not on screen and starts
      // again when it is.
      double ringScale() => tester
          .widget<Transform>(find
              .descendant(
                of: find.byType(BreathingRings),
                matching: find.byType(Transform),
              )
              .first)
          .transform
          .entry(0, 0);

      final before = ringScale();
      await tester.pump(const Duration(milliseconds: 400));
      expect((ringScale() - before).abs(), greaterThan(0.0005),
          reason: 'it breathes while the app is on screen');

      // The framework only accepts legal transitions: resumed, inactive,
      // paused and back the same way.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      final atPause = ringScale();
      await tester.pump(const Duration(milliseconds: 600));
      expect((ringScale() - atPause).abs(), lessThan(0.0005),
          reason: 'a loop that keeps running in the background is a battery '
              'leak nobody can see');

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      final atResume = ringScale();
      await tester.pump(const Duration(milliseconds: 400));
      expect((ringScale() - atResume).abs(), greaterThan(0.0005));
    });
  });
}
