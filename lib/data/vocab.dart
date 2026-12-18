/// Fixed vocabulary for symptoms, triggers and medicines.
///
/// These are content, not UI chrome: every entry is stored in the record by its
/// stable [id], and the Arabic and English labels are the clinical words a
/// patient would use, not machine translations. A record keeps the id, so
/// changing a label later never rewrites the past.
library;

class Term {
  const Term(this.id, this.ar, this.en);
  final String id;
  final String ar;
  final String en;

  String label(bool arabic) => arabic ? ar : en;
}

const List<Term> kSymptoms = [
  Term('nausea', 'غثيان', 'Nausea'),
  Term('vomiting', 'قيء', 'Vomiting'),
  Term('photophobia', 'حساسية للضوء', 'Light sensitivity'),
  Term('phonophobia', 'حساسية للصوت', 'Sound sensitivity'),
  Term('osmophobia', 'حساسية للروائح', 'Smell sensitivity'),
  Term('dizziness', 'دوار', 'Dizziness'),
  Term('blurred_vision', 'تشوش الرؤية', 'Blurred vision'),
  Term('aura_visual', 'هالة بصرية', 'Visual aura'),
  Term('aura_sensory', 'تنميل أو خدر', 'Numbness or tingling'),
  Term('weakness', 'ضعف في جانب من الجسم', 'Weakness on one side'),
  Term('speech', 'صعوبة في الكلام', 'Trouble speaking'),
  Term('neck_pain', 'ألم أو تيبس في الرقبة', 'Neck pain or stiffness'),
  Term('sinus', 'احتقان في الأنف أو الوجه', 'Sinus or facial congestion'),
  Term('tearing', 'دمع في العين', 'Watering eye'),
  Term('palpitations', 'خفقان', 'Palpitations'),
  Term('fatigue', 'تعب شديد', 'Severe fatigue'),
  Term('concentration', 'صعوبة في التركيز', 'Poor concentration'),
  Term('mood', 'تغيّر في المزاج', 'Mood change'),
];

const List<Term> kTriggers = [
  Term('stress', 'توتر', 'Stress'),
  Term('after_stress', 'بعد انتهاء التوتر', 'After stress'),
  Term('poor_sleep', 'قلة النوم', 'Poor sleep'),
  Term('sleep_change', 'تغيّر في مواعيد النوم', 'Change in sleep'),
  Term('skipped_meal', 'تخطي وجبة', 'Skipped meal'),
  Term('dehydration', 'قلة شرب الماء', 'Dehydration'),
  Term('caffeine', 'كافيين', 'Caffeine'),
  Term('caffeine_withdrawal', 'التوقف عن الكافيين', 'Caffeine withdrawal'),
  Term('alcohol', 'كحول', 'Alcohol'),
  Term('weather', 'تغيّر الطقس', 'Weather change'),
  Term('pressure', 'انخفاض ضغط الجو', 'Low air pressure'),
  Term('bright_light', 'ضوء ساطع', 'Bright light'),
  Term('screens', 'شاشات', 'Screen time'),
  Term('strong_smells', 'روائح قوية', 'Strong smells'),
  Term('noise', 'ضجيج', 'Loud noise'),
  Term('exertion', 'مجهود بدني', 'Physical exertion'),
  Term('period', 'الدورة الشهرية', 'Period'),
  Term('food', 'أطعمة معينة', 'A certain food'),
  Term('cheese', 'أجبان', 'Cheese'),
  Term('chocolate', 'شوكولاتة', 'Chocolate'),
  Term('nitrates', 'نترات في اللحوم المصنعة', 'Nitrates in processed meat'),
  Term('smoking', 'تدخين', 'Smoking'),
  Term('travel', 'سفر', 'Travel'),
];

const List<Term> kMedicines = [
  Term('paracetamol', 'باراسيتامول', 'Paracetamol'),
  Term('ibuprofen', 'إيبوبروفين', 'Ibuprofen'),
  Term('aspirin', 'أسبرين', 'Aspirin'),
  Term('naproxen', 'نابروكسين', 'Naproxen'),
  Term('diclofenac', 'ديكلوفيناك', 'Diclofenac'),
  Term('caffeine_analgesic', 'مسكن مع كافيين', 'Analgesic with caffeine'),
  Term('triptan', 'تريبتان', 'Triptan'),
  Term('sumatriptan', 'سوماتريبتان', 'Sumatriptan'),
  Term('rizatriptan', 'ريزاتريبتان', 'Rizatriptan'),
  Term('ergotamine', 'إرغوتامين', 'Ergotamine'),
  Term('antiemetic', 'مضاد للقيء', 'Antiemetic'),
  Term('metoclopramide', 'ميتوكلوبراميد', 'Metoclopramide'),
  Term('opioid', 'مسكن أفيوني', 'Opioid'),
  Term('other', 'دواء آخر', 'Another medicine'),
];

Term? termById(List<Term> list, String id) {
  for (final t in list) {
    if (t.id == id) return t;
  }
  return null;
}
