// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'مذكرة الصداع النصفي';

  @override
  String get appTagline => 'سجل للنوبات، مع تقرير يقرأه الطبيب';

  @override
  String get navHome => 'المذكرة';

  @override
  String get navCalendar => 'التقويم';

  @override
  String get navReport => 'التقرير';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get startAttack => 'بدء نوبة';

  @override
  String get startAttackHint =>
      'لمسة واحدة تحفظ وقت البداية، وتضيف التفاصيل عندما تستطيع.';

  @override
  String get ongoingAttack => 'نوبة جارية';

  @override
  String ongoingSince(String time) {
    return 'منذ $time';
  }

  @override
  String get endAttack => 'إنهاء النوبة';

  @override
  String get openEntry => 'إضافة التفاصيل';

  @override
  String get today => 'اليوم';

  @override
  String get last7Days => 'آخر 7 أيام';

  @override
  String get attacksCount => 'النوبات';

  @override
  String get daysWithHeadache => 'أيام الصداع';

  @override
  String get eightWeekTitle => 'سجل الثمانية أسابيع';

  @override
  String get eightWeekSub =>
      'تطلب NICE CG150 ثمانية أسابيع على الأقل من التسجيل قبل استخدام المذكرة للمساعدة في التشخيص.';

  @override
  String get completion => 'نسبة الإكمال';

  @override
  String daysLogged(int done, int total) {
    return 'سجّلت $done من $total يوماً';
  }

  @override
  String get readyForDoctor => 'سجلك جاهز لعرضه على الطبيب';

  @override
  String get readyBody =>
      'لديك ثمانية أسابيع من الإدخالات. افتح التقرير واحفظ ملف PDF.';

  @override
  String daysToGo(int n) {
    return 'بقي $n يوماً على نهاية الأسابيع الثمانية';
  }

  @override
  String get recentEntries => 'أحدث الإدخالات';

  @override
  String get noEntries => 'لا إدخالات بعد';

  @override
  String get noEntriesBody => 'ابدأ نوبة، أو سجّل نوبة تتذكرها، وستظهر هنا.';

  @override
  String get logPastAttack => 'تسجيل نوبة سابقة';

  @override
  String get viewCalendar => 'التقويم';

  @override
  String get viewReport => 'التقرير';

  @override
  String get redFlags => 'علامات تستدعي العناية العاجلة';

  @override
  String get sources => 'المصادر';

  @override
  String get settings => 'الإعدادات';

  @override
  String get newEntry => 'إدخال جديد';

  @override
  String get editEntry => 'تعديل الإدخال';

  @override
  String get severity => 'شدة الألم';

  @override
  String get severityHint => '1 خفيف، و10 أشد ما مررت به';

  @override
  String get severityMild => 'خفيف';

  @override
  String get severityModerate => 'متوسط';

  @override
  String get severitySevere => 'شديد';

  @override
  String get startTime => 'البداية';

  @override
  String get endTime => 'النهاية';

  @override
  String get duration => 'المدة';

  @override
  String get stillOngoing => 'لا تزال مستمرة';

  @override
  String get notEnded => 'لم تنته';

  @override
  String get symptoms => 'الأعراض المصاحبة';

  @override
  String get symptomsHint => 'اختر كل ما انطبق عليك';

  @override
  String get medicines => 'الأدوية المتناولة';

  @override
  String get medicinesHint => 'اذكر كل ما تناولته، حتى ما اشتريته دون وصفة';

  @override
  String get addMedicine => 'إضافة دواء';

  @override
  String get medicineName => 'الاسم';

  @override
  String get dose => 'الجرعة';

  @override
  String get prescribed => 'بوصفة طبية';

  @override
  String get overTheCounter => 'دون وصفة';

  @override
  String get remove => 'إزالة';

  @override
  String get triggers => 'المحفزات المحتملة';

  @override
  String get triggersHint => 'ما اختلف في الساعات التي سبقت النوبة';

  @override
  String get menstrual => 'العلاقة بالدورة الشهرية';

  @override
  String get menstrualNone => 'لا علاقة';

  @override
  String get menstrualBefore => 'قبلها';

  @override
  String get menstrualDuring => 'أثناءها';

  @override
  String get menstrualAfter => 'بعدها';

  @override
  String get menstrualUnsure => 'غير متأكد';

  @override
  String get notes => 'ملاحظات';

  @override
  String get notesHint => 'أي شيء آخر يستحق التذكر';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get deleteEntryTitle => 'حذف هذا الإدخال؟';

  @override
  String get deleteEntryBody => 'سيُحذف من هذا الهاتف ولا يمكن استرجاعه.';

  @override
  String get saved => 'تم الحفظ';

  @override
  String get requiredSeverity => 'اختر شدة الألم للحفظ';

  @override
  String get reportTitle => 'تقرير للطبيب';

  @override
  String get reportSub =>
      'مرتّب بالترتيب الذي تطلبه NICE CG150: التكرار والمدة والشدة، والأعراض المصاحبة، وكل دواء تناولته، والمحفزات، والعلاقة بالدورة الشهرية.';

  @override
  String get period => 'الفترة';

  @override
  String get last8Weeks => '8 أسابيع';

  @override
  String get last3Months => '3 أشهر';

  @override
  String get allTime => 'الكل';

  @override
  String get frequency => 'التكرار';

  @override
  String perWeek(String n) {
    return '$n في الأسبوع';
  }

  @override
  String perMonth(String n) {
    return '$n في الشهر';
  }

  @override
  String get averageSeverity => 'متوسط الشدة';

  @override
  String get averageDuration => 'متوسط المدة';

  @override
  String get totalAttacks => 'النوبات في الفترة';

  @override
  String get medicineDays => 'أيام تناول الدواء';

  @override
  String medicineOveruse(int n) {
    return 'تناول الدواء مرتفع: $n يوماً في الشهر الأخير. اسأل الطبيب عن الإفراط في استخدام الدواء.';
  }

  @override
  String get topSymptoms => 'الأعراض الأكثر تسجيلاً';

  @override
  String get topTriggers => 'المحفزات الأكثر تسجيلاً';

  @override
  String get menstrualPattern => 'نمط العلاقة بالدورة';

  @override
  String get notEnoughData => 'لا توجد إدخالات كافية في هذه الفترة';

  @override
  String get exportPdf => 'حفظ PDF';

  @override
  String get exportCsv => 'تصدير CSV';

  @override
  String get exportFailed => 'تعذّر إنشاء الملف';

  @override
  String get reportFooter =>
      'سُجّل بمذكرة الصداع النصفي. هذا سجل يحتفظ به المريض، وليس تشخيصاً.';

  @override
  String get redFlagsTitle => 'متى يحتاج الصداع إلى تقييم عاجل';

  @override
  String get redFlagsIntro =>
      'تسرد توصية NICE CG150 رقم 1.1.1 علامات تستدعي التقييم الطبي بدل الاكتفاء بالمذكرة. إذا انطبق عليك أي منها الآن، اطلب المساعدة الطبية فوراً.';

  @override
  String get redFlag1 => 'صداع يزداد سوءاً مع الحمى';

  @override
  String get redFlag2 => 'صداع مفاجئ يبلغ أقصى شدته خلال 5 دقائق';

  @override
  String get redFlag3 => 'عجز عصبي جديد الظهور';

  @override
  String get redFlag4 => 'خلل معرفي جديد الظهور';

  @override
  String get redFlag5 => 'تغيّر في الشخصية';

  @override
  String get redFlag6 => 'تراجع في مستوى الوعي';

  @override
  String get redFlag7 =>
      'رضّة حديثة على الرأس، عادة خلال الأشهر الثلاثة الماضية';

  @override
  String get redFlag8 => 'صداع يبدأ مع الكحة أو الحزق أو العطاس';

  @override
  String get redFlag9 => 'صداع يبدأ مع المجهود البدني';

  @override
  String get redFlag10 => 'صداع يتغيّر مع تغيّر وضع الجسم';

  @override
  String get redFlag11 => 'أعراض توحي بالتهاب الشريان ذي الخلايا العملاقة';

  @override
  String get redFlag12 => 'أعراض وعلامات الزرق الحاد ضيق الزاوية';

  @override
  String get redFlag13 => 'تغيّر جوهري في صفات الصداع المعتاد';

  @override
  String get redFlagQuote =>
      'الاقتباس: NICE CG150، التوصية 1.1.1، آخر تحديث 3 يونيو 2025.';

  @override
  String get redFlagsAction =>
      'اتصل بطبيبك أو بخدمات الطوارئ الآن، ولا تنتظر اكتمال المذكرة.';

  @override
  String get notDiagnosis => 'هذا التطبيق لا يشخّص أي حالة، بل يحفظ سجلك فقط.';

  @override
  String get sourcesTitle => 'المصادر';

  @override
  String get sourceNice =>
      'NICE CG150، الصداع لمن هم فوق 12 عاماً: التشخيص والتدبير. التوصيتان 1.1.1 و1.1.4. آخر تحديث 3 يونيو 2025.';

  @override
  String get sourcePlay =>
      'تطبيقات الصحة تُعلن وظيفتها وتنشر سياسة خصوصية.';

  @override
  String get privacyTitle => 'بياناتك';

  @override
  String get privacyBody =>
      'كل إدخال يبقى على هذا الهاتف. لا حساب، ولا سحابة، ولا تحليلات. لا شيء يخرج من الجهاز إلا إذا صدّرته بنفسك. الإعلانات لا تُطلب إلا بعد موافقتك، ويمكن إزالتها نهائياً بالدعم.';

  @override
  String get privacyPolicyPending =>
      'سياسة الخصوصية منشورة على موقعنا.';

  @override
  String get notMedicalDevice =>
      'هذا التطبيق ليس جهازاً طبياً، ولا يشخّص أي حالة أو يعالجها أو يشفيها أو يمنعها.';

  @override
  String get consultDoctor => 'راجع مختصاً في الرعاية الصحية بشأن صداعك.';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsArabic => 'العربية';

  @override
  String get settingsEnglish => 'English';

  @override
  String get settingsMenstrual => 'تتبّع العلاقة بالدورة الشهرية';

  @override
  String get settingsMenstrualBody =>
      'عندما يكون هذا الخيار يعمل، يسألك كل إدخال نوبة عن علاقتها بالدورة الشهرية. ثم يعرض تقرير الطبيب النمط. بياناتك تبقى على هاتفك.';

  @override
  String get menstrualHint =>
      'اختر الأقرب. يمكنك تغييره لاحقًا عند تعديل الإدخال.';

  @override
  String get settingsData => 'البيانات';

  @override
  String get deleteAll => 'حذف كل الإدخالات';

  @override
  String get deleteAllTitle => 'حذف كل الإدخالات؟';

  @override
  String get deleteAllBody =>
      'ستُحذف كل الإدخالات من هذا الهاتف ولا يمكن استرجاعها.';

  @override
  String get about => 'عن التطبيق';

  @override
  String version(String v) {
    return 'الإصدار $v';
  }

  @override
  String get calendarLegend =>
      'اللون: شدة نوبة ذلك اليوم. النطاق المظلل هو نافذة الثمانية أسابيع الحالية.';

  @override
  String get weekdaysShort => 'اثنين ثلاثاء أربعاء خميس جمعة سبت أحد';

  @override
  String durationMinutes(int n) {
    return '$n دقيقة';
  }

  @override
  String durationHours(int n) {
    return '$n ساعة';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h ساعة و$m دقيقة';
  }

  @override
  String entriesOnDay(String date) {
    return 'إدخالات يوم $date';
  }

  @override
  String get noEntriesOnDay => 'لا إدخالات في هذا اليوم';

  @override
  String get addOnDay => 'أضف إدخالاً لهذا اليوم';

  @override
  String symptomsCount(int n) {
    return '$n أعراض';
  }

  @override
  String medicineSummary(int n) {
    return '$n أدوية';
  }

  @override
  String get noMedicine => 'لا دواء';

  @override
  String get perWeekShort => 'في الأسبوع';

  @override
  String get weeklyCaption => 'كل عمود أسبوع، الأقدم أولاً';

  @override
  String get previousMonth => 'الشهر السابق';

  @override
  String get nextMonth => 'الشهر التالي';

  @override
  String get supportTitle => 'دعم التطبيق';

  @override
  String get supportLead =>
      'التطبيق مجاني، وسيبقى مجانياً. الدعم يزيل الإعلانات ويفتح التحليل.';

  @override
  String get supportOneTime => 'دفعة واحدة، بلا اشتراك.';

  @override
  String get supportPerksTitle => 'ما يفتحه الدعم';

  @override
  String get supportPerk1 => 'إزالة الإعلانات نهائياً';

  @override
  String get supportPerk2 => 'درجة MIDAS على التقرير';

  @override
  String get supportPerk3 => 'عرض النمط الشهري';

  @override
  String get supportFreeTitle => 'يبقى مجاناً دائماً';

  @override
  String get supportFreeBody =>
      'المذكرة، تسجيل النوبة، شاشة العلامات التي تستدعي العناية العاجلة، وملف PDF الذي يقرأه الطبيب.';

  @override
  String supportBuy(Object price) {
    return 'الدعم بمبلغ $price';
  }

  @override
  String get supportRestore => 'استعادة الشراء';

  @override
  String get supportThanks => 'شكراً لك. أُزيلت الإعلانات.';

  @override
  String get supportFailed => 'لم تكتمل العملية.';

  @override
  String get supportUnavailable => 'المتجر غير متاح الآن. يمكنك الدعم لاحقاً.';

  @override
  String get settingsSupport => 'الدعم والإعلانات';

  @override
  String get settingsRemoveAds => 'إزالة الإعلانات ودعم التطبيق';

  @override
  String get settingsPrivacyOptions => 'خيارات الخصوصية';

  @override
  String get onb1Title => 'لمسة واحدة تبدأ النوبة';

  @override
  String get onb1Body =>
      'اضغط عند البداية، وأضف التفاصيل عندما تستطيع. الإدخال الكامل في أقل من عشرين ثانية.';

  @override
  String get onb2Title => 'ثمانية أسابيع، ثم تقرير';

  @override
  String get onb2Body =>
      'تطلب NICE CG150 ثمانية أسابيع من التسجيل. بعدها ملف PDF مجاني جاهز للطبيب.';

  @override
  String get onb3Title => 'لا حساب، ولا شيء يخرج من هاتفك';

  @override
  String get onb3Body =>
      'كل ما تسجله يبقى على هاتفك. وشاشة العلامات التي تستدعي العناية العاجلة تنقل كلام الدليل، ولا تشخّص.';

  @override
  String get onbNext => 'التالي';

  @override
  String get onbStart => 'ابدأ';

  @override
  String get onbSkip => 'تخطي';

  @override
  String get midasTitle => 'درجة MIDAS';

  @override
  String get midasIntro =>
      'خمسة أسئلة عن آخر 3 أشهر، ثم سؤالان يقرأهما الطبيب ولا يدخلان في الحساب. الدرجة يقرأها الطبيب؛ التطبيق يجمع الأيام فقط.';

  @override
  String get midasQ1 =>
      'في كم يوماً خلال آخر 3 أشهر تغيّبت عن العمل أو الدراسة بسبب الصداع؟';

  @override
  String get midasQ2 =>
      'في كم يوماً خلال آخر 3 أشهر انخفضت إنتاجيتك في العمل أو الدراسة إلى النصف أو أكثر بسبب الصداع؟ (لا تحسب الأيام التي حسبتها في السؤال 1)';

  @override
  String get midasQ3 =>
      'في كم يوماً خلال آخر 3 أشهر لم تقم بأعمال المنزل بسبب الصداع؟';

  @override
  String get midasQ4 =>
      'في كم يوماً خلال آخر 3 أشهر انخفضت إنتاجيتك في أعمال المنزل إلى النصف أو أكثر بسبب الصداع؟ (لا تحسب الأيام التي حسبتها في السؤال 3)';

  @override
  String get midasQ5 =>
      'في كم يوماً خلال آخر 3 أشهر فاتتك أنشطة عائلية أو اجتماعية أو ترفيهية بسبب الصداع؟';

  @override
  String get midasQA =>
      'في كم يوماً خلال آخر 3 أشهر كان لديك صداع؟ (إذا استمر الصداع أكثر من يوم، احسب كل يوم)';

  @override
  String get midasQB => 'على مقياس من 0 إلى 10، ما متوسط شدة هذا الصداع؟';

  @override
  String get midasNotScored => 'لا يدخل في الحساب';

  @override
  String get midasScore => 'المجموع';

  @override
  String get midasGrade => 'الدرجة';

  @override
  String get midasGradeI => 'إعاقة قليلة أو نادرة';

  @override
  String get midasGradeII => 'إعاقة خفيفة أو غير متكررة';

  @override
  String get midasGradeIII => 'إعاقة متوسطة';

  @override
  String get midasGradeIV => 'إعاقة شديدة';

  @override
  String get midasSave => 'حفظ الدرجة';

  @override
  String get midasSaved => 'حُفظت الدرجة';

  @override
  String get midasNone => 'لم تُسجّل درجة MIDAS بعد';

  @override
  String get midasAdd => 'أضف درجة MIDAS';

  @override
  String get midasLast => 'آخر درجة';

  @override
  String get midasSourceNote =>
      'الأسئلة من استبيان MIDAS المنشور (Stewart وآخرون، Neurology 2001)، والصياغة العربية ترجمة له.';

  @override
  String get midasDay => 'يوم';

  @override
  String get insightsTitle => 'التحليل';

  @override
  String get insightsLead =>
      'سجلك من زاوية أخرى: النمط الشهري، ودرجة MIDAS عبر الأشهر. لا تشخيص ولا توقع.';

  @override
  String get insightsPattern => 'أيام الصداع في الشهر';

  @override
  String get insightsPatternNote =>
      'العمود هو عدد الأيام التي سجّلت فيها صداعاً. العمود المرجاني شهر بلغت فيه أيام الدواء 10 أو أكثر، وهو حد يستحق أن يقرأه الطبيب.';

  @override
  String get insightsMidasTrend => 'درجة MIDAS عبر الأشهر';

  @override
  String get insightsMidasNote =>
      'الدرجة يجمعها التطبيق من أسئلتك، ويقرأها الطبيب. تغيّرها عبر الأشهر هو ما يهم.';

  @override
  String get insightsLockedTitle => 'التحليل جزء من الدعم';

  @override
  String get insightsLockedBody =>
      'المذكرة والتقرير وملف PDF مجانية دائماً. التحليل عبر الأشهر يُفتح مع إزالة الإعلانات.';

  @override
  String get overuseTitle => 'عدّاد الدواء';

  @override
  String get overuseExplain =>
      'التصنيف الدولي ICHD-3 يحدد الإفراط في الاستخدام بحسب فئة الدواء: 15 يوماً في الشهر للمسكنات البسيطة، و10 أيام للتريبتان والمسكنات المركّبة والإرغوتامين والأفيونيات.';

  @override
  String get overuseNone => 'لم يبلغ أي دواء حده في آخر 30 يوماً.';

  @override
  String overuseClassLine(String name, int days, int threshold) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      many: '$days يوماً',
      few: '$days أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$name: $_temp0 والحد $threshold';
  }

  @override
  String get overuseReached => 'بلغ الحد';

  @override
  String get overuseNotDiagnosis =>
      'هذا ليس تشخيصاً. صداع الإفراط في استخدام الدواء يحتاج أيضاً إلى صداع في 15 يوماً أو أكثر شهرياً لأكثر من ثلاثة أشهر، والطبيب هو من يقرّره.';

  @override
  String get overuseSourceNote =>
      'الحدود من التصنيف الدولي لاضطرابات الصداع، الإصدار الثالث، البند 8.2.';

  @override
  String get backupExport => 'احفظ نسخة من المذكرة';

  @override
  String get backupExportNote =>
      'ملف واحد يحمل كل ما سجّلته. يخرج من التطبيق إلى المكان الذي تختاره أنت، وحفظه بعد ذلك مسؤوليتك.';

  @override
  String get backupImport => 'استعد من نسخة';

  @override
  String get backupImportNote =>
      'يُقرأ الملف أولاً ويُعرض ما فيه قبل أي تغيير. لا يُحذف شيء من مذكرتك.';

  @override
  String get backupFoundTitle => 'ما يحتويه هذا الملف';

  @override
  String backupFoundAttacks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n نوبة',
      many: '$n نوبة',
      few: '$n نوبات',
      two: 'نوبتان',
      one: 'نوبة واحدة',
    );
    return '$_temp0';
  }

  @override
  String backupFoundMedicines(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n سجل دواء',
      many: '$n سجل دواء',
      few: '$n سجلات دواء',
      two: 'سجلّا دواء',
      one: 'سجل دواء واحد',
    );
    return '$_temp0';
  }

  @override
  String backupFoundMidas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n استبيان MIDAS',
      many: '$n استبيان MIDAS',
      few: '$n استبيانات MIDAS',
      two: 'استبيانا MIDAS',
      one: 'استبيان MIDAS واحد',
    );
    return '$_temp0';
  }

  @override
  String backupFoundRange(String from, String to) {
    return 'من $from إلى $to';
  }

  @override
  String backupAdds(String attacks, String midas) {
    return 'سيُضاف $attacks و$midas. ما عندك يبقى كما هو، ولا يُستبدل شيء.';
  }

  @override
  String get backupNothingNew =>
      'كل ما في الملف موجود عندك بالفعل، ولن يتغيّر شيء.';

  @override
  String get backupRestore => 'أضف إلى المذكرة';

  @override
  String get backupDone => 'أُضيفت إلى المذكرة';

  @override
  String get backupBadFile => 'هذا ليس ملف نسخة من هذا التطبيق';

  @override
  String get backupNewerTitle => 'المذكرة على هذا الهاتف أحدث من التطبيق';

  @override
  String get backupNewerBody =>
      'كتبها إصدار أحدث من التطبيق، ولم يُقرأ منها شيء ولم يُغيَّر فيها شيء. حدّث التطبيق ليفتحها. لا تسجّل نوبة الآن: الحفظ سيكتب فوقها.';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get termsOfUse => 'شروط الاستخدام';

  @override
  String get reminderSection => 'التذكير اليومي';

  @override
  String get reminderSwitch => 'ذكّرني مرة في اليوم';

  @override
  String get reminderNote =>
      'إشعار واحد في الوقت الذي تختاره. مطفأ حتى تشغّله، ويُطلب إذن الإشعارات في اللحظة التي تشغّله فيها.';

  @override
  String get reminderTime => 'وقت التذكير';

  @override
  String get reminderTitle => 'مذكرة الصداع النصفي';

  @override
  String get reminderBody => 'سجّل يومك: نوبة أو لا، والدواء إن تناولته.';

  @override
  String get reminderPermissionOff =>
      'لم يُسمح بالإشعارات، فالتذكير لن يظهر. يمكنك السماح بها من إعدادات الهاتف ثم تشغيله هنا.';

  @override
  String get rewardedTitle => 'افتح التحليل لمدة 24 ساعة';

  @override
  String get rewardedBody => 'شاهد إعلانًا قصيرًا ويُفتح التحليل الشهري ليوم كامل. بلا دفع.';

  @override
  String get rewardedButton => 'شاهد إعلانًا وافتح 24 ساعة';

  @override
  String get rewardedFailed => 'الإعلان غير جاهز بعد. حاول بعد قليل.';

  @override
  String get rewardedThanks => 'تم. التحليل مفتوح لمدة 24 ساعة.';

  @override
  String get discountTitle => 'سعر أقل، مرة واحدة فقط';

  @override
  String get discountLead => 'نفس الفتح، بسعر الخصم. دفعة واحدة، بلا اشتراك.';

  @override
  String discountBuy(Object price) {
    return 'افتح بمبلغ $price';
  }

  @override
  String get contactTitle => 'تواصل معنا';

  @override
  String get contactEmail => 'الدعم بالبريد';

  @override
  String get contactWhatsapp => 'واتساب';

  @override
  String get rateApp => 'قيّم التطبيق';

  @override
  String get adLabel => 'إعلان';

  @override
  String get homeTab => 'الرئيسية';
}
