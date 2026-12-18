import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_diary/app.dart';
import 'package:migraine_diary/data/repository.dart';
import 'package:migraine_diary/data/store.dart';

/// Renders the home screen with real data and the real font, so the frame can
/// be looked at rather than assumed.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final now = DateTime.now();
  String day(int back) {
    final d = now.subtract(Duration(days: back));
    return DateTime(d.year, d.month, d.day, 9, 30).toIso8601String();
  }

  final seed = jsonEncode({
    'version': 1,
    'settings': {'arabic': true, 'trackMenstrual': true},
    'attacks': [
      {
        'id': 'a1',
        'start': day(1),
        'end': DateTime(now.year, now.month, now.day - 1, 14, 0).toIso8601String(),
        'severity': 8,
        'symptoms': ['nausea', 'photophobia', 'aura_visual'],
        'medicines': [
          {'termId': 'sumatriptan', 'customName': '', 'dose': '50 mg', 'prescribed': true}
        ],
        'triggers': ['poor_sleep', 'stress'],
        'menstrual': 'before',
        'notes': '',
      },
      {
        'id': 'a2',
        'start': day(4),
        'end': DateTime(now.year, now.month, now.day - 4, 13, 0).toIso8601String(),
        'severity': 6,
        'symptoms': ['nausea'],
        'medicines': [
          {'termId': 'ibuprofen', 'customName': '', 'dose': '400 mg', 'prescribed': false}
        ],
        'triggers': ['weather'],
        'menstrual': 'none',
        'notes': '',
      },
      {
        'id': 'a3',
        'start': day(9),
        'end': DateTime(now.year, now.month, now.day - 9, 18, 0).toIso8601String(),
        'severity': 5,
        'symptoms': ['photophobia'],
        'medicines': [],
        'triggers': ['screens'],
        'menstrual': 'none',
        'notes': '',
      },
    ],
  });

  testWidgets('home screen frame in Arabic', (tester) async {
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
    await expectLater(
      find.byType(MigraineApp),
      matchesGoldenFile('goldens/home_ar.png'),
    );
  });
}
