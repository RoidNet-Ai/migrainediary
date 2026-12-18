import '../data/vocab.dart';
import 'report_data.dart';

String _q(String value) {
  final needs = value.contains(',') || value.contains('"') || value.contains('\n');
  final escaped = value.replaceAll('"', '""');
  return needs ? '"$escaped"' : escaped;
}

String _date(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String _time(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// One row per attack, in the order NICE CG150 1.1.4 asks for the fields.
String buildCsv(ReportBundle bundle) {
  final arabic = bundle.arabic;
  String term(String id, List<Term> vocab) =>
      termById(vocab, id)?.label(arabic) ?? id;
  final header = [
    'id',
    'start_date',
    'start_time',
    'end_date',
    'end_time',
    'duration_minutes',
    'severity_1_10',
    'symptoms',
    'medicines',
    'prescribed',
    'triggers',
    'menstrual',
    'notes',
  ];
  final rows = <List<String>>[header];
  for (final a in bundle.stats.attacks) {
    rows.add([
      a.id,
      _date(a.start),
      _time(a.start),
      a.end == null ? '' : _date(a.end!),
      a.end == null ? '' : _time(a.end!),
      a.end == null ? '' : '${a.end!.difference(a.start).inMinutes}',
      '${a.severity}',
      a.symptoms.map((s) => term(s, kSymptoms)).join('; '),
      a.medicines
          .map((m) => termById(kMedicines, m.termId)?.id == 'other' &&
                  m.customName.isNotEmpty
              ? m.customName
              : term(m.termId, kMedicines))
          .join('; '),
      a.medicines.map((m) => m.prescribed ? 'yes' : 'no').join('; '),
      a.triggers.map((s) => term(s, kTriggers)).join('; '),
      a.menstrual.name,
      a.notes,
    ]);
  }
  return rows.map((r) => r.map(_q).join(',')).join('\r\n');
}

String csvFileName(DateTime now) =>
    'migraine-diary-${_date(now)}.csv';

String pdfFileName(DateTime now) =>
    'migraine-report-${_date(now)}.pdf';
