# Migraine Diary (com.roidnet.migrainediary)

Arabic-first headache and migraine log with a doctor-ready report. Offline, no
account, no cloud.

Clinical backbone: NICE CG150 (Headaches in over 12s), recommendations 1.1.1
(red flags) and 1.1.4 (the eight-week diary record).

- `lib/data` record model, on-device JSON store, eight-week progress
- `lib/pages` home, entry, calendar, report, red flags, sources, settings
- `lib/report` NICE-ordered PDF, CSV, Arabic shaping for the PDF

Gates: `flutter analyze` clean, `flutter test` green.

## Before a store submission

The store listing needs a privacy policy URL, and this app does not have one.
That URL is Muhammad's to supply: it is not written here, not borrowed from the
fleet's general page (which describes a different app and claims it collects
name, email, phone, IP and location), and the listing must not be published
until a policy that describes this app exists. Everything the app itself says
about data is on the sources screen.
