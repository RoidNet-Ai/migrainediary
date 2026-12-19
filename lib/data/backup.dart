import 'dart:convert';

import 'models.dart';

/// The whole diary as one file the person owns.
///
/// The diary lives on one phone and nowhere else, so a reinstall, a lost phone
/// or a new phone loses it. The backup is the way out: the same JSON document
/// the store writes, handed to the share sheet, and an import that reads a file
/// back and says what it found before it changes anything.
///
/// What a backup does not do: it does not carry the app's settings. Restoring
/// onto a new phone should not flip the language under the person reading the
/// screen, and settings are about this phone, not the record.

/// What an import found, shown before anything is written.
class BackupPreview {
  const BackupPreview({
    required this.attacks,
    required this.medicineEntries,
    required this.midas,
    required this.from,
    required this.to,
    required this.newAttacks,
    required this.newMidas,
  });

  final int attacks;
  final int medicineEntries;
  final int midas;
  final DateTime? from;
  final DateTime? to;

  /// Entries the diary does not already hold, by id.
  final int newAttacks;
  final int newMidas;

  bool get isEmpty => attacks == 0 && midas == 0;
  bool get addsNothing => newAttacks == 0 && newMidas == 0;
}

/// True when the file carries at least one of the keys a diary document has.
///
/// Without this, any JSON object at all decodes into an empty diary and an
/// import of the wrong file reports success and changes nothing.
bool looksLikeDiary(String raw) {
  if (raw.trim().isEmpty) return false;
  try {
    final j = jsonDecode(raw);
    if (j is! Map<String, dynamic>) return false;
    return j.containsKey('attacks') ||
        j.containsKey('midas') ||
        j.containsKey('settings') ||
        j.containsKey('version');
  } catch (_) {
    return false;
  }
}

/// Reads a backup file and counts what is in it.
///
/// Throws [DiaryVersionException] for a document written by a newer version of
/// the app, and [FormatException] for anything that is not a diary at all.
BackupPreview previewBackup(String raw, {required DiaryData current}) {
  if (!looksLikeDiary(raw)) {
    throw const FormatException('not a diary document');
  }
  final incoming = DiaryData.decode(raw);
  final haveAttacks = current.attacks.map((a) => a.id).toSet();
  final haveMidas = current.midas.map((m) => m.id).toSet();

  var medicines = 0;
  DateTime? from;
  DateTime? to;
  for (final a in incoming.attacks) {
    medicines += a.medicines.length;
    if (from == null || a.start.isBefore(from)) from = a.start;
    if (to == null || a.start.isAfter(to)) to = a.start;
  }

  return BackupPreview(
    attacks: incoming.attacks.length,
    medicineEntries: medicines,
    midas: incoming.midas.length,
    from: from,
    to: to,
    newAttacks: incoming.attacks.where((a) => !haveAttacks.contains(a.id)).length,
    newMidas: incoming.midas.where((m) => !haveMidas.contains(m.id)).length,
  );
}

/// Adds what the backup holds and the diary does not.
///
/// Nothing in the diary is deleted or overwritten: an entry with the same id is
/// left as it is, because the version on the phone may be the edited one.
DiaryData mergeBackup({required DiaryData current, required String raw}) {
  final incoming = DiaryData.decode(raw);
  final haveAttacks = current.attacks.map((a) => a.id).toSet();
  final haveMidas = current.midas.map((m) => m.id).toSet();
  return current.copyWith(
    attacks: [
      ...current.attacks,
      ...incoming.attacks.where((a) => !haveAttacks.contains(a.id)),
    ],
    midas: [
      ...current.midas,
      ...incoming.midas.where((m) => !haveMidas.contains(m.id)),
    ],
  );
}

/// `migraine-diary-2026-12-19.json`, so two backups from one phone never
/// collide and the date is readable without opening the file.
String backupFileName(DateTime now) {
  final m = now.month.toString().padLeft(2, '0');
  final d = now.day.toString().padLeft(2, '0');
  return 'migraine-diary-${now.year}-$m-$d.json';
}

/// The bytes of a backup: exactly what the store holds.
List<int> backupBytes(DiaryData data) => utf8.encode(data.encode());
