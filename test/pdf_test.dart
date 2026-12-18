import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_diary/data/models.dart';
import 'package:migraine_diary/report/report_data.dart';
import 'package:migraine_diary/report/report_pdf.dart';

const labels = PdfLabels(
  title: 'تقرير للطبيب',
  period: 'الفترة',
  frequency: 'التكرار',
  averageSeverity: 'متوسط الشدة',
  averageDuration: 'متوسط المدة',
  totalAttacks: 'النوبات في الفترة',
  medicineDays: 'أيام تناول الدواء',
  symptoms: 'الأعراض المصاحبة',
  triggers: 'المحفزات المحتملة',
  medicines: 'الأدوية المتناولة',
  menstrual: 'نمط العلاقة بالدورة',
  footer: 'سُجّل بمذكرة الصداع النصفي.',
  notDiagnosis: 'هذا التطبيق لا يشخّص أي حالة.',
  overuse: 'تناول الدواء مرتفع: 12 يوماً في الشهر الأخير.',
  midasLabel: 'درجة MIDAS',
  midasValue: '24 · IV · 2026-12-12',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the Arabic PDF is generated and written out for inspection', () async {
    final now = DateTime(2026, 12, 18, 17, 0);
    final attacks = [
      Attack(
        id: 'a1',
        start: DateTime(2026, 12, 17, 9),
        end: DateTime(2026, 12, 17, 14),
        severity: 8,
        symptoms: const ['nausea', 'photophobia', 'aura_visual'],
        medicines: const [
          MedicineDose(termId: 'sumatriptan', dose: '50 mg', prescribed: true),
          MedicineDose(termId: 'ibuprofen', dose: '400 mg'),
        ],
        triggers: const ['poor_sleep', 'stress'],
        menstrual: MenstrualLink.before,
      ),
      Attack(
        id: 'a2',
        start: DateTime(2026, 12, 12, 18),
        end: DateTime(2026, 12, 12, 22),
        severity: 6,
        symptoms: const ['nausea'],
        medicines: const [MedicineDose(termId: 'paracetamol', dose: '1 g')],
        triggers: const ['weather'],
      ),
    ];
    final bundle = buildBundle(
      attacks: attacks,
      from: DateTime(2026, 10, 24),
      to: now,
      days: 56,
      arabic: true,
      now: now,
    );
    final bytes = await buildReportPdf(
      bundle: bundle,
      labels: labels,
      generatedAt: now,
    );
    expect(bytes.length, greaterThan(2000));
    final out = File('/tmp/migraine_report_ar.pdf');
    await out.writeAsBytes(bytes);
    expect(await out.length(), bytes.length);
  });
}
