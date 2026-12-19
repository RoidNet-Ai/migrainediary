import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_diary/data/midas.dart';
import 'package:migraine_diary/data/models.dart';
import 'package:migraine_diary/data/repository.dart';
import 'package:migraine_diary/data/store.dart';

/// A store whose write only finishes when the test says so, which is how the
/// "state moves before the disk does" behaviour is proved.
class GatedStore implements DiaryStore {
  GatedStore(this.initial);

  final String initial;
  final List<String> writes = [];
  Completer<void>? gate;

  @override
  Future<String?> read() async => initial;

  @override
  Future<void> write(String data) async {
    writes.add(data);
    final g = gate;
    if (g != null) await g.future;
  }
}

MidasEntry entry(int id, DateTime date, List<int> days,
        {int headacheDays = 0, int intensity = 0}) =>
    MidasEntry(
      id: 'm$id',
      date: date,
      days: days,
      headacheDays: headacheDays,
      intensity: intensity,
    );

void main() {
  group('MIDAS scoring', () {
    test('the score is the five day counts and nothing else', () {
      final e = entry(1, DateTime(2026, 12, 1), [3, 4, 5, 4, 2],
          headacheDays: 40, intensity: 9);
      expect(e.score, 18);
    });

    test('the published bands hold at every boundary', () {
      expect(gradeForScore(0), MidasGrade.i);
      expect(gradeForScore(5), MidasGrade.i);
      expect(gradeForScore(6), MidasGrade.ii);
      expect(gradeForScore(10), MidasGrade.ii);
      expect(gradeForScore(11), MidasGrade.iii);
      expect(gradeForScore(20), MidasGrade.iii);
      expect(gradeForScore(21), MidasGrade.iv);
      expect(gradeForScore(92), MidasGrade.iv);
    });

    test('the bands are named in roman numerals', () {
      expect(romanForGrade(MidasGrade.i), 'I');
      expect(romanForGrade(MidasGrade.iv), 'IV');
    });

    test('the newest entry is the one the report shows', () {
      final older = entry(1, DateTime(2026, 10, 1), [1, 1, 1, 1, 1]);
      final newer = entry(2, DateTime(2026, 12, 1), [2, 2, 2, 2, 2]);
      expect(latestMidas([older, newer])?.id, 'm2');
      expect(latestMidas([]), isNull);
    });

    test('the trend reads oldest first', () {
      final older = entry(1, DateTime(2026, 10, 1), [1, 0, 0, 0, 0]);
      final newer = entry(2, DateTime(2026, 12, 1), [2, 0, 0, 0, 0]);
      expect(midasTrend([newer, older]).map((e) => e.id).toList(), ['m1', 'm2']);
    });

    test('an entry survives a JSON round trip, including the two that are not '
        'scored', () {
      final e = entry(7, DateTime(2026, 12, 12, 9, 30), [3, 0, 2, 1, 4],
          headacheDays: 14, intensity: 7);
      final back = MidasEntry.fromJson(e.toJson());
      expect(back.id, e.id);
      expect(back.date, e.date);
      expect(back.days, e.days);
      expect(back.headacheDays, 14);
      expect(back.intensity, 7);
      expect(back.score, 10);
    });
  });

  group('the diary document', () {
    test('carries MIDAS entries through encode and decode', () {
      final data = DiaryData(
        attacks: const [],
        midas: [entry(1, DateTime(2026, 12, 1), [1, 2, 3, 0, 0])],
      );
      final back = DiaryData.decode(data.encode());
      expect(back.midas, hasLength(1));
      expect(back.midas.first.score, 6);
    });

    test('a document written before MIDAS existed still opens', () {
      final back = DiaryData.decode(
        '{"version":1,"settings":{"arabic":true,"trackMenstrual":true},'
        '"attacks":[]}',
      );
      expect(back.midas, isEmpty);
      // An existing install has already chosen a language and seen the intro,
      // so it must not be flipped to the phone's language or shown the intro.
      expect(back.settings.localeChosen, isTrue);
      expect(back.settings.onboarded, isTrue);
    });

    test('a fresh install has chosen nothing yet', () {
      const fresh = DiarySettings();
      expect(fresh.localeChosen, isFalse);
      expect(fresh.onboarded, isFalse);
    });
  });

  group('saving never waits on the disk', () {
    test('the state moves before the write finishes', () async {
      final store = GatedStore(
        '{"version":1,"settings":{"arabic":true,"trackMenstrual":true,'
        '"localeChosen":true,"onboarded":true},"attacks":[]}',
      );
      final container = ProviderContainer(
        overrides: [diaryStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);

      await container.read(diaryProvider.future);

      // Hold the write open, then change the language.
      store.gate = Completer<void>();
      final saving = container
          .read(diaryProvider.notifier)
          .updateSettings(const DiarySettings(arabic: false, localeChosen: true));

      // Let the notifier reach its commit, which is where the state moves.
      await Future<void>.delayed(Duration.zero);

      // The screen must already show the new language while the file is still
      // being written; a language switch that waits on the disk feels broken.
      expect(container.read(settingsProvider).arabic, isFalse);
      expect(store.writes, hasLength(1));

      store.gate!.complete();
      await saving;
      expect(store.writes, hasLength(1));
    });

    test('two quick changes land in order, the last one winning', () async {
      final store = GatedStore(
        '{"version":1,"settings":{"arabic":true,"trackMenstrual":true,'
        '"localeChosen":true,"onboarded":true},"attacks":[]}',
      );
      final container = ProviderContainer(
        overrides: [diaryStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      await container.read(diaryProvider.future);

      store.gate = Completer<void>();
      final notifier = container.read(diaryProvider.notifier);
      final first =
          notifier.updateSettings(const DiarySettings(arabic: false, localeChosen: true));
      final second = notifier.updateSettings(
        const DiarySettings(arabic: false, trackMenstrual: false, localeChosen: true),
      );
      await Future<void>.delayed(Duration.zero);
      // Writes are serialised: the second one is queued behind the first, so
      // only one has reached the store while the disk is holding.
      expect(store.writes, hasLength(1));
      expect(container.read(settingsProvider).trackMenstrual, isFalse,
          reason: 'the screen already shows the second change');

      store.gate!.complete();
      await Future.wait([first, second]);
      expect(store.writes, hasLength(2));

      final last = DiaryData.decode(store.writes.last);
      expect(last.settings.arabic, isFalse);
      expect(last.settings.trackMenstrual, isFalse);
    });
  });
}
