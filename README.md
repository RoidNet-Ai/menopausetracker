# menopausetracker

Menopause and perimenopause symptom tracker with the NICE guidance explained, HRT basics, and a symptom record for the doctor.

- Package: `com.roidnet.menopausetracker`
- Name: Menopause & Perimenopause Log / سجل سن اليأس وانقطاع الطمث
- Content: rich library 16 categories, 96 topics (384 colored blocks), 40 doctor questions, 40 FAQs/myths, 12 checklists, 30 habit cards, plus the original guide (14 sections, 78 items), 8 programme weeks, 10 log fields. Arabic and English.
- Languages: English and Arabic, full RTL, Latin digits.
- Storage: on device only (shared_preferences). No account, no analytics. Ads: all 5 formats, non-personalised, no ATT/tracking; Pro removes all. Products: pro_monthly 4.99, pro_yearly 29.99, pro_lifetime 59.99, discounts 19.99/44.99 USD tiers.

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

Version 1.1.0+2: step-by-step wizard everywhere (onboarding, daily check-in one question per page, report setup, settings subflows), rich library, colored blocks, generated hero/doctor images. Muhammad test gate before any store submission. Store copy is in `docs/store-copy.md`, competitor study in `docs/competitor-study.md`.
