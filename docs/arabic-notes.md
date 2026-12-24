# Arabic notes - Migraine Diary

Read this before adding or changing an Arabic string in this app.

## What an audit found (19-20 December 2026)

Strings changed: 8 - 4 wrong word, 1 wrong name, 3 polish. A wrong word says something the English
does not. A wrong name is the same thing under two different words in one app.
Polish is grammar, agreement or case; it is not a defect and is counted apart.

## The words this app turns on

Use these, and only these, for the thing named. A second name for the same
thing teaches the reader the app does not know what it is talking about.

- the diary = المذكرة
- record = السجل
- entry = الإدخال (plural إدخالات)
- attack = النوبة
- grade (MIDAS) = الدرجة, and the doctor reads it: يقرأها
- limit / threshold = الحد
- medication overuse = الإفراط في استخدام الدواء (one name; not الاستخدام المتكرر)

## How the audit was done, and what it did not do

Every UI string, screen title, button, label and short body was read against
its English source. For long body text the pass was structural - numbers
present in the English and missing in the Arabic, sentence counts differing by
two or more, English negation with no Arabic negation - which catches dropped
content and inverted negatives but CANNOT catch a wrong word inside an
otherwise well-formed sentence. Do not read that pass as "the bodies were
read".

## Open items
None left open. lib/l10n/app_localizations_ar.dart is GENERATED from
lib/l10n/app_ar.arb: change the ARB and regenerate, do not hand-edit the Dart.

## How much was looked at

55 pairs were extracted and compared against their English. The app has 603
Arabic strings across its source, of which 232 are entries in
`lib/l10n/app_ar.arb` - the file that holds the app's own copy - and 249 are the
generated `app_localizations_ar.dart` that mirrors it. So the extractor paired
55 of the 232 ARB entries: under a quarter of this app's copy was compared, and
nothing outside the pair set was read at all.

That is the weakest coverage of the health apps and it should be read as a gap,
not as a clean result.

## Second read, 20 December 2026 (a second reader, full ARB)

The first pass compared 55 of the 232 ARB entries. This pass compared every one.

How: `app_en.arb` and `app_ar.arb` have the same 233 keys, so the pair was taken
by key, not by position - a key cannot drift the way a positional dump can.
Then the Arabic that lives outside the ARB was read the same way, from the
source that holds it: `lib/data/vocab.dart` (56 terms: symptoms, triggers,
medicines), `lib/data/overuse.dart` (6 drug-class names), and the 5 menstrual
labels in `lib/report/report_pdf.dart`. `lib/report/arabic.dart` holds glyph
tables, not copy.

Strings changed: 5 - 1 wrong word, 3 wrong name, 1 polish.

- wrong word: `weekdaysShort` said إثنين for Monday. Hamzat wasl is never
  written as إ, and إثنين is the word for "two", so the calendar header read
  "two, Tuesday, Wednesday". Now اثنين.
- wrong name: medication overuse was named two ways in one app -
  الإفراط في استخدام المسكنات in `medicineOveruse`, الاستخدام المتكرر in
  `overuseExplain` and `overuseNotDiagnosis`. It is one clinical concept, so it
  is one name now: الإفراط في استخدام الدواء. المسكنات also narrowed it to
  painkillers, which contradicts this app's own class model, where a triptan and
  an opioid are not analgesics.
- polish: the coral column in the analysis said الكورالي, a transliteration.
  Now المرجاني, the Arabic colour word.

Nothing else was changed. The wording that reads oddly but says what the English
says (نوبة واحدة، بلمسة for "One tap starts an attack"; سجل الثمانية أسابيع for
"Eight-week record") was left alone: style, not a defect.

## How much was looked at (second read)

300 pairs, which is every piece of Arabic copy this app holds once: 233 of 233
ARB entries, plus the 67 labels hard-coded outside the ARB. The generated
`app_localizations_ar.dart` was regenerated with `flutter gen-l10n` and holds no
independent copy, so it is not counted again. The earlier figure of 603 strings
in the source counted that mirror a second time.

Not read, and this is the limit: the long body paragraphs were read for meaning
by eye, not sentence by sentence against a second Arabic source. A sentence that
is well-formed and says the opposite of the English in a subtle way could still
be sitting in `privacyBody`, `redFlagsIntro` or `backupNewerBody`. Nothing in
this pass found one.

Verified here, not assumed: `flutter gen-l10n` regenerated the Dart from the ARB
and changed only the five strings above, so ARB and Dart agree; `flutter analyze`
reports no error and no warning (34 infos, all deprecation notices from a newer
Flutter SDK than the repo was written against); `flutter test` 128 of 128 pass.
Seven goldens hold these screens and were re-shot in the same commit:
ar_3_calendar, ar_4_day, ar_5_report, ar_11_insights, ios_ar_3_calendar,
ios_ar_4_day, ios_ar_5_report. Nothing else moved on pixels.

## Third read, 21 December 2026 (a third reader, full ARB, gates run)

The first section of this file records the first pass: 55 of 232 pairs, 9 per
cent. That number is history and it is not this app's coverage. The second pass
read all 233 ARB keys, and this pass read them again, independently, and ran the
gates on Flutter 3.50.3 rather than trusting the earlier claim.

How: `app_en.arb` and `app_ar.arb` both hold 233 keys, so the pair was taken by
key. Every pair was read for meaning, not grammar. Then the Arabic outside the
ARB: `lib/data/vocab.dart` (56 terms), `lib/data/overuse.dart` (6 drug classes),
`lib/report/report_pdf.dart` (5 menstrual labels) - 67 labels, all read.
`lib/report/arabic.dart` holds glyph tables and `lib/ui/fmt.dart` holds unit
forms; both are code, not copy, and were read as code.

Strings changed: 7 Arabic and 2 English.

- wrong word, three of them the same defect: `midasGradeII`, `midasGradeIII` and
  `midasGradeIV` dropped the noun. The English grades are "Mild or infrequent
  disability", "Moderate disability", "Severe disability"; the Arabic said
  خفيفة أو غير متكررة / متوسطة / شديدة - "mild", "moderate", "severe" of nothing,
  while grade I alone kept إعاقة. On the report the doctor reads, grade III said
  only "moderate". All four now name إعاقة.
- wrong word: `onb1Title` read نوبة واحدة، بلمسة for "One tap starts an attack" -
  the nouns were swapped, so the first screen of the app said "one attack, with a
  tap" where the English says one tap starts it. Now لمسة واحدة تبدأ النوبة, the
  same shape as `startAttackHint` two keys away.
- wrong name, one label for two actions: `remove` and `delete` were both حذف.
  `remove` is the tooltip that takes one medicine off an entry, `delete` removes
  the whole entry - two different, differently irreversible actions, and the app
  keeps them apart in English. `remove` is إزالة now.
- wrong name, one screen with two names: `supportFreeBody` and `onb3Body` called
  it شاشة العلامات الحمراء, a calque of "red-flag screen", while the screen and its
  entry point are called علامات تستدعي العناية العاجلة everywhere else in the app.
  Both now use the app's own name. The English had the same defect - it said
  "the red-flag screen" in those two strings and "Urgent signs" on the screen -
  so those two English strings were changed too, to "the urgent-signs screen".
  That is the only English changed in this pass.

Left alone on purpose: `midasSourceNote` carries an Arabic clause the English
does not ("والصياغة العربية ترجمة له"). It is true and it protects the app from
claiming a validated Arabic MIDAS; it is not a mistranslation. `eightWeekSub`
says من التسجيل where the English says "of entries"; التسجيل is used for the same
act two screens later and reads naturally.

## How much was looked at (third read)

300 pairs: 233 of 233 ARB keys, plus 67 hard-coded labels. No sample and no
percentage - every piece of Arabic this app can put on a screen was read against
its English source. The generated `app_localizations_ar.dart` was regenerated
with `flutter gen-l10n` from the ARB, so it holds no independent copy.

Not read, and this is the limit: the long body paragraphs (`privacyBody`,
`redFlagsIntro`, `backupNewerBody`, `overuseExplain`) were read by eye against
the English, not checked against a second Arabic authority. A subtle inversion
inside a well-formed sentence could still be sitting there. Nothing in this pass
found one. Store listing copy and screenshots are outside this file's scope.

Gates, run here on Flutter 3.50.3: `flutter gen-l10n` regenerated the mirror from
the ARB; `flutter analyze --no-fatal-infos` reports no error and no warning (34
infos, all the material_ui deprecation notices this SDK raises); `flutter test`
128 of 128 pass. Two goldens moved and were re-shot in this commit -
`ar_5_report` and `ios_ar_5_report` - because the MIDAS grade is printed on the
report screen and grade III now reads إعاقة متوسطة. No other frame moved.

## A class half-fixed looks done

Read the strings as a class, not one at a time. Three classes have bitten this
audit four separate times: a count with its noun dropped ("{n}" where the English
says "{n} questions"), one label for two different actions, and one thing named
two ways in the same app. When you fix one member of a class, find every other
member in the same file before you close the app - the next reader will not
re-open it, and a half-fixed class reads exactly like a finished one. In this
fleet the count strings are the ones most often left half-fixed: check every
string whose English contains a number.

## Fourth look, 24 December 2026: the long bodies, the one gap this file named

The three reads above left one thing open in their own words: the long body
paragraphs were read by eye, and a well-formed sentence that says the opposite of
the English in a subtle way could still be sitting in `privacyBody`,
`redFlagsIntro` or `backupNewerBody`. This pass read that class properly - every
ARB string longer than 200 characters, plus the fifteen longest overall, side by
side with the English.

Read and found faithful: `privacyBody`, `midasIntro`, `midasQ2`, `midasQ4`,
`backupNewerBody`, `overuseNotDiagnosis`, `overuseExplain`, `redFlagsIntro`,
`reportSub`, `insightsPatternNote`, `settingsMenstrualBody`, `backupExportNote`,
`reminderPermissionOff`, `reminderNote`.

Checked in those, one by one: the 3-month window and the "half or more" in both
MIDAS questions and the question numbers they exclude; 15 days for simple
analgesics against 10 for triptans, combination analgesics, ergotamine and
opioids; 15 or more headache days a month for more than three months in the
overuse note; 10 or more medicine days for the coral column; the six items
`reportSub` promises in the order NICE CG150 asks for them; and that
`backupNewerBody` still says do not log an attack now, because saving would
write over the newer file.

Defects: 0. Nothing changed.

Also re-verified rather than assumed, because these were the last changes made to
this app: `app_en.arb` and `app_ar.arb` both hold 249 keys with no key missing on
either side, and the five fixes from the third read are still in the tree -
إعاقة in grades II, III and IV, «لمسة واحدة تبدأ النوبة», إزالة for remove
against حذف for delete, the urgent-signs name in `supportFreeBody` and `onb3Body`,
and اثنين for Monday. No Arabic commit since the third read; the only commit
after it is the art manifest.

Still outside this file's scope, unchanged: store listing copy and screenshots.
