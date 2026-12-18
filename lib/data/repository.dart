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

  Future<void> _commit(DiaryData next) async {
    final sorted = [...next.attacks]..sort((a, b) => b.start.compareTo(a.start));
    final value = next.copyWith(attacks: sorted);
    await _store.write(value.encode());
    state = AsyncData(value);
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
