import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models.dart';
import 'store.dart';

final diaryStoreProvider = Provider<DiaryStore>((ref) => FileDiaryStore());

class DiaryNotifier extends AsyncNotifier<DiaryData> {
  DiaryStore get _store => ref.read(diaryStoreProvider);

  @override
  Future<DiaryData> build() async {
    final raw = await _store.read();
    final data = DiaryData.decode(raw ?? '');
    final sorted = [...data.attacks]..sort((a, b) => b.start.compareTo(a.start));
    return data.copyWith(attacks: sorted);
  }

  /// Writes are chained so they land in order, but the state moves first.
  /// A language switch or a saved attack must never wait on the filesystem:
  /// the screen changes on the next frame and the file catches up.
  Future<void> _writes = Future<void>.value();

  Future<void> _commit(DiaryData next) async {
    final sorted = [...next.attacks]..sort((a, b) => b.start.compareTo(a.start));
    final value = next.copyWith(attacks: sorted);
    state = AsyncData(value);
    _writes = _writes
        .then((_) => _store.write(value.encode()))
        .catchError((Object e) => debugPrint('store write failed: $e'));
    await _writes;
  }

  Future<DiaryData> _current() async {
    final existing = state.value;
    if (existing != null) return existing;
    final raw = await _store.read();
    return DiaryData.decode(raw ?? '');
  }

  Future<void> saveAttack(Attack attack) async {
    final data = await _current();
    final list = [...data.attacks];
    final i = list.indexWhere((a) => a.id == attack.id);
    if (i >= 0) {
      list[i] = attack;
    } else {
      list.add(attack);
    }
    await _commit(data.copyWith(attacks: list));
  }

  Future<void> deleteAttack(String id) async {
    final data = await _current();
    await _commit(data.copyWith(
      attacks: data.attacks.where((a) => a.id != id).toList(),
    ));
  }

  Future<void> saveMidas(MidasEntry entry) async {
    final data = await _current();
    final list = [...data.midas];
    final i = list.indexWhere((m) => m.id == entry.id);
    if (i >= 0) {
      list[i] = entry;
    } else {
      list.add(entry);
    }
    await _commit(data.copyWith(midas: list));
  }

  Future<void> clearAll() async {
    final data = await _current();
    await _commit(data.copyWith(attacks: const []));
  }

  Future<void> updateSettings(DiarySettings settings) async {
    final data = await _current();
    await _commit(data.copyWith(settings: settings));
  }
}

final diaryProvider =
    AsyncNotifierProvider<DiaryNotifier, DiaryData>(DiaryNotifier.new);

final settingsProvider = Provider<DiarySettings>((ref) {
  final data = ref.watch(diaryProvider).value;
  return data?.settings ?? const DiarySettings();
});
