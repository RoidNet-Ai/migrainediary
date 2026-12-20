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
