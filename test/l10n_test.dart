import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> load(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  final en = load('lib/l10n/app_en.arb');
  final ar = load('lib/l10n/app_ar.arb');

  test('every English key exists in Arabic', () {
    final missing = en.keys
        .where((k) => !k.startsWith('@'))
        .where((k) => !ar.containsKey(k))
        .toList();
    expect(missing, isEmpty, reason: 'missing Arabic keys: $missing');
  });

  test('every Arabic key exists in English', () {
    final missing = ar.keys
        .where((k) => !k.startsWith('@'))
        .where((k) => !en.containsKey(k))
        .toList();
    expect(missing, isEmpty, reason: 'missing English keys: $missing');
  });

  test('Arabic copy carries no Arabic-Indic digits', () {
    final bad = <String>[];
    for (final entry in ar.entries) {
      if (entry.key.startsWith('@')) continue;
      final value = entry.value.toString();
      if (RegExp(r'[\u0660-\u0669\u06F0-\u06F9]').hasMatch(value)) {
        bad.add(entry.key);
      }
    }
    expect(bad, isEmpty, reason: 'Arabic-Indic digits in: $bad');
  });

  test('Arabic copy is not left in English', () {
    // Placeholder-only values and the language names are allowed to be Latin.
    const allowed = {'settingsEnglish', 'perWeekShort'};
    final suspicious = <String>[];
    for (final entry in ar.entries) {
      if (entry.key.startsWith('@') || allowed.contains(entry.key)) continue;
      final value = entry.value.toString();
      if (RegExp(r'[A-Za-z]{4,}').hasMatch(value) &&
          !RegExp(r'[\u0600-\u06FF]').hasMatch(value)) {
        suspicious.add(entry.key);
      }
    }
    expect(suspicious, isEmpty, reason: 'English-only Arabic strings: $suspicious');
  });
}
