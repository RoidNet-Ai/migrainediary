import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_diary/data/models.dart';

void main() {
  test('attack survives a JSON round trip', () {
    final a = Attack(
      id: 'a1',
      start: DateTime(2026, 12, 18, 9, 30),
      end: DateTime(2026, 12, 18, 13, 15),
      severity: 7,
      symptoms: const ['nausea', 'photophobia'],
      medicines: const [
        MedicineDose(termId: 'sumatriptan', dose: '50 mg', prescribed: true),
      ],
      triggers: const ['poor_sleep'],
      menstrual: MenstrualLink.before,
      notes: 'وخز في اليد',
    );
    final data = DiaryData(attacks: [a]);
    final back = DiaryData.decode(data.encode());
    expect(back.attacks, hasLength(1));
    final b = back.attacks.single;
    expect(b.id, 'a1');
    expect(b.severity, 7);
    expect(b.symptoms, ['nausea', 'photophobia']);
    expect(b.medicines.single.dose, '50 mg');
    expect(b.medicines.single.prescribed, isTrue);
    expect(b.menstrual, MenstrualLink.before);
    expect(b.notes, 'وخز في اليد');
    expect(b.end, DateTime(2026, 12, 18, 13, 15));
  });

  test('empty document decodes to an empty diary', () {
    expect(DiaryData.decode('').attacks, isEmpty);
    expect(DiaryData.decode('').settings.arabic, isTrue);
  });

  test('settings survive a round trip', () {
    final data = DiaryData(settings: const DiarySettings(arabic: false, trackMenstrual: false));
    final back = DiaryData.decode(data.encode());
    expect(back.settings.arabic, isFalse);
    expect(back.settings.trackMenstrual, isFalse);
  });
}
