import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_diary/app.dart';
import 'package:migraine_diary/data/backup.dart';
import 'package:migraine_diary/data/models.dart';
import 'package:migraine_diary/data/repository.dart';
import 'package:migraine_diary/data/store.dart';
import 'package:migraine_diary/ui/clock.dart';

Attack attack(String id, int day, {List<MedicineDose> meds = const []}) => Attack(
      id: id,
      start: DateTime(2026, 12, day, 9),
      end: DateTime(2026, 12, day, 14),
      severity: 7,
      medicines: meds,
    );

void main() {
  final fixture = File('test/fixtures/diary_v1.json').readAsStringSync();

  group('a document written by version 1', () {
    test('still opens, with its values where they were', () {
      final diary = DiaryData.decode(fixture);
      expect(diary.attacks, hasLength(2));
      final first = diary.attacks.first;
      expect(first.severity, 8);
      expect(first.medicines.single.termId, 'sumatriptan');
      expect(first.medicines.single.dose, '50 mg');
      expect(first.notes, 'started at work');
      expect(diary.midas.single.days, [3, 4, 5, 4, 2]);
      expect(diary.midas.single.headacheDays, 14);
      expect(diary.settings.arabic, isTrue);
    });

    test('survives a save and a read back', () {
      final once = DiaryData.decode(fixture);
      final twice = DiaryData.decode(once.encode());
      expect(twice.encode(), once.encode());
    });
  });

  test('a document from a newer version is refused whole', () {
    final newer =
        fixture.replaceFirst('"version": 1', '"version": ${kSchemaVersion + 1}');
    expect(() => DiaryData.decode(newer), throwsA(isA<DiaryVersionException>()));
  });

  test('an empty or absent document is not an error', () {
    expect(DiaryData.decode('').attacks, isEmpty);
  });

  group('preview', () {
    test('counts what the file holds and what the diary lacks', () {
      final current = DiaryData(attacks: [attack('a1700000000000000', 14)]);
      final p = previewBackup(fixture, current: current);
      expect(p.attacks, 2);
      expect(p.medicineEntries, 2);
      expect(p.midas, 1);
      expect(p.newAttacks, 1);
      expect(p.newMidas, 1);
      expect(p.from, DateTime(2026, 12, 11, 18));
      expect(p.to, DateTime(2026, 12, 14, 9));
    });

    test('says so when the file adds nothing', () {
      final current = DiaryData.decode(fixture);
      final p = previewBackup(fixture, current: current);
      expect(p.addsNothing, isTrue);
    });

    test('a file that is not a diary throws instead of merging', () {
      expect(() => previewBackup('{"hello": true}', current: const DiaryData()),
          throwsA(anything));
    });
  });

  group('merge', () {
    test('adds what is new and leaves what is there', () {
      final current = DiaryData(attacks: [attack('a1700000000000000', 14)]);
      final merged = mergeBackup(current: current, raw: fixture);
      expect(merged.attacks, hasLength(2));
      expect(merged.midas, hasLength(1));
      // The entry already on the phone is the edited one and is kept as it is.
      expect(merged.attacks.firstWhere((a) => a.id == 'a1700000000000000').severity,
          7);
    });

    test('never deletes anything', () {
      final current = DiaryData(attacks: [
        attack('local-1', 2),
        attack('local-2', 3),
      ]);
      final merged = mergeBackup(current: current, raw: fixture);
      expect(merged.attacks.map((a) => a.id),
          containsAll(['local-1', 'local-2', 'a1700000000000000']));
    });

    test('settings stay as the phone has them', () {
      const mine = DiarySettings(arabic: false, trackMenstrual: false);
      final merged = mergeBackup(
          current: const DiaryData(settings: mine), raw: fixture);
      expect(merged.settings.arabic, isFalse);
      expect(merged.settings.trackMenstrual, isFalse);
    });
  });

  test('the file name carries the day and sorts by it', () {
    expect(backupFileName(DateTime(2026, 12, 9)), 'migraine-diary-2026-12-09.json');
  });

  testWidgets('a newer document opens a refusal, not a diary', (tester) async {
    AppClock.freeze(DateTime(2026, 12, 19, 10));
    addTearDown(AppClock.reset);
    final newer =
        fixture.replaceFirst('"version": 1', '"version": ${kSchemaVersion + 1}');
    await tester.pumpWidget(ProviderScope(
      overrides: [
        diaryStoreProvider.overrideWithValue(MemoryDiaryStore(newer)),
      ],
      child: const MigraineApp(),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // The refusal is the whole screen, and the language falls back to the
    // phone's because the settings that carry the person's choice live inside
    // the document being refused.
    expect(find.text('The diary on this phone is newer than this app'),
        findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
