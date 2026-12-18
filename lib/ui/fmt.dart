import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';

/// The fleet rule: every number in the Arabic UI is a Latin digit. `intl`'s
/// Arabic locale formats with Arabic-Indic digits, so every formatted string
/// passes through here before it reaches a widget.
const String _arabicIndic = '٠١٢٣٤٥٦٧٨٩';

String latinDigits(String input) {
  final buf = StringBuffer();
  for (final rune in input.runes) {
    final i = _arabicIndic.indexOf(String.fromCharCode(rune));
    buf.write(i >= 0 ? '$i' : String.fromCharCode(rune));
  }
  return buf.toString();
}

String num_(num value) {
  if (value is int || value == value.roundToDouble()) {
    return latinDigits(value.round().toString());
  }
  return latinDigits(NumberFormat('#0.0', 'en').format(value));
}

String dayMonth(BuildContext context, DateTime d) {
  final locale = Localizations.localeOf(context).languageCode;
  return latinDigits(DateFormat('d MMMM', locale).format(d));
}

String fullDate(BuildContext context, DateTime d) {
  final locale = Localizations.localeOf(context).languageCode;
  return latinDigits(DateFormat('d MMMM y', locale).format(d));
}

String weekdayShort(BuildContext context, DateTime d) {
  final locale = Localizations.localeOf(context).languageCode;
  return latinDigits(DateFormat('EEE', locale).format(d));
}

/// 24-hour clock with Latin digits, the same in both languages.
String clockTime(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

String durationLabel(
  Duration d, {
  required String Function(int) minutes,
  required String Function(int) hours,
  required String Function(int, int) hoursMinutes,
}) {
  final total = d.inMinutes;
  if (total < 60) return minutes(total);
  final h = total ~/ 60;
  final m = total % 60;
  if (m == 0) return hours(h);
  return hoursMinutes(h, m);
}

DateTime dayStart(DateTime d) => DateTime(d.year, d.month, d.day);

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Arabic counts a noun by how many: one, two, three to ten, then eleven and
/// over. A duration that says "4 ساعة" is wrong; it is "4 ساعات".
String _arUnit(int n, String one, String two, String few, String many) {
  if (n == 1) return one;
  if (n == 2) return two;
  final mod = n % 100;
  if (mod >= 3 && mod <= 10) return '$n $few';
  return '$n $many';
}

String _arHours(int n) =>
    _arUnit(n, 'ساعة واحدة', 'ساعتان', 'ساعات', 'ساعة');

String _arMinutes(int n) =>
    _arUnit(n, 'دقيقة واحدة', 'دقيقتان', 'دقائق', 'دقيقة');

/// A duration in the reader's own grammar.
String durationText(AppLocalizations l10n, Duration d) {
  if (!l10n.localeName.startsWith('ar')) {
    return durationLabel(
      d,
      minutes: l10n.durationMinutes,
      hours: l10n.durationHours,
      hoursMinutes: l10n.durationHoursMinutes,
    );
  }
  final total = d.inMinutes;
  if (total < 60) return _arMinutes(total);
  final h = total ~/ 60;
  final m = total % 60;
  return m == 0 ? _arHours(h) : '${_arHours(h)} و${_arMinutes(m)}';
}
