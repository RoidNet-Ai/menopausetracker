# menopausetracker

Menopause and perimenopause symptom tracker with the NICE guidance explained, HRT basics, and a symptom record for the doctor.

- Package: `com.roidnet.menopausetracker`
- Name: Menopause &amp; Perimenopause Log / سجل سن اليأس وانقطاع الطمث
- Content: 79 guide entries in English and Arabic, 15 sections, 8 programme weeks, 5 log fields.
- Languages: English and Arabic, full RTL, Latin digits.
- Storage: on device only (shared_preferences). No account, no network calls, no analytics, no ads.

## Checks

```
flutter pub get
flutter analyze
flutter test
```

`test/owner_rules_guard_test.dart` is the fleet guard. `test/content_test.dart` fails when a section or entry is thin, when Arabic is missing, or when the sources and disclaimer are not there.

## Sources

- NICE NG23: Menopause, identification and management: https://www.nice.org.uk/guidance/ng23
- NHS: Menopause: https://www.nhs.uk/conditions/menopause/
- NHS: HRT: https://www.nhs.uk/conditions/hormone-replacement-therapy-hrt/
- NHS: Osteoporosis: https://www.nhs.uk/conditions/osteoporosis/

## The appointment summary

`lib/features/report/visit_summary.dart` turns four weeks of diary into what a
clinician asks for: for each symptom, the average, the worst day, how many days
carry a number, and which way it moved between the older and newer halves of
the window. A day with no entry is never counted as a good day, and a symptom
logged in only one half says "not enough to compare" instead of drawing a flat
line. The questions on the report screen are questions, not advice, and the
clipboard copy carries both the numbers and the questions.

## Status

Built, analysed and tested locally. Not uploaded to Google Play or the App Store, not signed with his keys, not published. Store copy is in `docs/store-copy.md`.
