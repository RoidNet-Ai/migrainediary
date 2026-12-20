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
