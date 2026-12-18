import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/models.dart';
import '../data/vocab.dart';
import 'arabic.dart';
import 'report_data.dart';

class PdfLabels {
  const PdfLabels({
    required this.title,
    required this.period,
    required this.frequency,
    required this.averageSeverity,
    required this.averageDuration,
    required this.totalAttacks,
    required this.medicineDays,
    required this.symptoms,
    required this.triggers,
    required this.medicines,
    required this.menstrual,
    required this.footer,
    required this.notDiagnosis,
    required this.overuse,
    required this.midasLabel,
    this.midasValue,
  });

  final String title;
  final String period;
  final String frequency;
  final String averageSeverity;
  final String averageDuration;
  final String totalAttacks;
  final String medicineDays;
  final String symptoms;
  final String triggers;
  final String medicines;
  final String menstrual;
  final String footer;
  final String notDiagnosis;
  final String overuse;

  /// The MIDAS line. Null when no questionnaire has been filled in, so the
  /// report never shows an empty score a doctor would have to interpret.
  final String midasLabel;
  final String? midasValue;
}

String _duration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h == 0) return '$m min';
  if (m == 0) return '$h h';
  return '$h h $m min';
}

String _date(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

Future<Uint8List> buildReportPdf({
  required ReportBundle bundle,
  required PdfLabels labels,
  required DateTime generatedAt,
}) async {
  final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/Almarai-Regular.ttf'));
  final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/Almarai-Bold.ttf'));
  final arabic = bundle.arabic;

  // The PDF widget applies bidirectional reordering itself when the direction
  // is right-to-left, so the text handed to it is shaped but still logical.
  String t(String logical) => arabic ? shapeLogical(logical) : logical;
  final dir = arabic ? pw.TextDirection.rtl : pw.TextDirection.ltr;

  pw.Widget heading(String text) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 14, bottom: 4),
        child: pw.Text(
          t(text),
          textDirection: dir,
          style: pw.TextStyle(font: bold, fontSize: 12, color: PdfColors.blueGrey800),
        ),
      );

  pw.Widget row(String label, String value) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(t(label), textDirection: dir, style: pw.TextStyle(font: regular, fontSize: 10)),
            pw.Text(value, style: pw.TextStyle(font: bold, fontSize: 10)),
          ],
        ),
      );

  final stats = bundle.stats;
  final doc = pw.Document();
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      theme: pw.ThemeData.withFont(base: regular, bold: bold),
      header: (context) => pw.Container(
        alignment: arabic ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
        child: pw.Text(
          t(labels.title),
          textDirection: dir,
          style: pw.TextStyle(font: bold, fontSize: 20, color: PdfColors.blueGrey900),
        ),
      ),
      footer: (context) => pw.Container(
        alignment: pw.Alignment.center,
        child: pw.Text(
          t('${labels.footer}  ${_date(generatedAt)}'),
          textDirection: dir,
          style: pw.TextStyle(font: regular, fontSize: 8, color: PdfColors.grey600),
        ),
      ),
      build: (context) => [
        // Dates go through row(), which lays the value out left to right, so
        // bidirectional reordering cannot flip the range.
        row(labels.period, '${_date(bundle.from)} - ${_date(bundle.to)}'),
        heading(labels.frequency),
        row(labels.totalAttacks, '${stats.count}'),
        row(labels.frequency, '${stats.perWeek.toStringAsFixed(1)} / wk'),
        row(labels.averageSeverity, '${stats.averageSeverity.toStringAsFixed(1)} / 10'),
        row(labels.averageDuration, _duration(stats.averageDuration)),
        row(labels.medicineDays, '${stats.medicineDays}'),
        if (labels.midasValue != null)
          row(labels.midasLabel, labels.midasValue!),
        if (bundle.medicineOveruse)
          pw.Container(
            margin: const pw.EdgeInsets.only(top: 6),
            padding: const pw.EdgeInsets.all(6),
            decoration: pw.BoxDecoration(
              color: PdfColors.amber100,
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Text(
              t(labels.overuse),
              textDirection: dir,
              style: pw.TextStyle(font: regular, fontSize: 9),
            ),
          ),
        heading(labels.symptoms),
        if (bundle.symptoms.isEmpty)
          pw.Text(t('—'), textDirection: dir)
        else
          for (final s in bundle.symptoms)
            row(bundle.label(s.$1, kSymptoms), '${s.$2}'),
        heading(labels.triggers),
        if (bundle.triggers.isEmpty)
          pw.Text(t('—'), textDirection: dir)
        else
          for (final s in bundle.triggers)
            row(bundle.label(s.$1, kTriggers), '${s.$2}'),
        heading(labels.medicines),
        ..._medicineLines(bundle, t, dir, regular, bold),
        heading(labels.menstrual),
        if (bundle.menstrual.isEmpty)
          pw.Text(t('—'), textDirection: dir)
        else
          for (final e in bundle.menstrual.entries)
            row(_menstrualName(e.key, arabic), '${e.value}'),
        pw.SizedBox(height: 18),
        pw.Text(
          t(labels.notDiagnosis),
          textDirection: dir,
          style: pw.TextStyle(font: regular, fontSize: 8, color: PdfColors.grey700),
        ),
      ],
    ),
  );
  return doc.save();
}

List<pw.Widget> _medicineLines(
  ReportBundle bundle,
  String Function(String) t,
  pw.TextDirection dir,
  pw.Font regular,
  pw.Font bold,
) {
  final counts = <String, int>{};
  final prescribed = <String, bool>{};
  for (final a in bundle.stats.attacks) {
    for (final m in a.medicines) {
      final term = termById(kMedicines, m.termId);
      final name = term?.id == 'other' && m.customName.isNotEmpty
          ? m.customName
          : (term?.label(bundle.arabic) ?? m.customName);
      if (name.isEmpty) continue;
      counts[name] = (counts[name] ?? 0) + 1;
      prescribed[name] = prescribed[name] ?? m.prescribed;
    }
  }
  if (counts.isEmpty) return [pw.Text(t('—'), textDirection: dir)];
  return [
    for (final e in counts.entries)
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              bundle.arabic ? shapeLogical(e.key) : e.key,
              textDirection: dir,
              style: pw.TextStyle(font: regular, fontSize: 10),
            ),
            pw.Text('${e.value}', style: pw.TextStyle(font: bold, fontSize: 10)),
          ],
        ),
      ),
  ];
}

String _menstrualName(MenstrualLink link, bool arabic) => switch (link) {
      MenstrualLink.none => arabic ? 'لا علاقة' : 'Not related',
      MenstrualLink.before => arabic ? 'قبل الدورة' : 'Before',
      MenstrualLink.during => arabic ? 'أثناء الدورة' : 'During',
      MenstrualLink.after => arabic ? 'بعد الدورة' : 'After',
      MenstrualLink.unsure => arabic ? 'غير متأكدة' : 'Not sure',
    };
