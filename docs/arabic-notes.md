# Arabic notes - Menopause &amp; Perimenopause Log

Read this before adding or changing an Arabic string in this app.

## The words this app turns on

- HRT = العلاج الهرموني (never الهرمونات البديلة - that was the second name)
- CBT = العلاج المعرفي السلوكي on first use, العلاج المعرفي after that
- perimenopause = ما قبل انقطاع الطمث. Never سن اليأس المبكر, which is EARLY
  menopause and is discussed separately, under 45.
- progestogen = بروجستوجين, one spelling (it appeared as بروجستين on one screen)
- a hot flush = الهبّات; the app mixes الهبات and الهبّات, typography rather than
  meaning - pick one when you next touch those strings
- the record = السجل; an entry = مدخل

## What the audit found (20 December 2026)

Strings changed: 8. 2 wrong word, 2 wrong name, plus chrome.

Wrong word, and the worst of them: the app's opening sentence, "Perimenopause is
a diagnosis of symptoms, not a blood test", was "سن اليأس المبكر تشخيص بالأعراض"
- early menopause, not perimenopause. The same app has a section two screens
later about early menopause under 45, so the first line named the app's subject
as the thing it treats as a different diagnosis. Now ما قبل انقطاع الطمث.

Also: the breast-lump red flag said "افحصيه" ("examine it yourself") for "Get it
examined"; it now says اطلب فحصه, the phrase the fleet uses for a red flag.

Wrong name: HRT had two names (الهرمونات البديلة twice, العلاج الهرموني eight
times), CBT had two, progestogen had two spellings.

Chrome: the sample-entry line said مدخلات where the app says تسجيلات for the same
thing; fixed and delivered to every app carrying it.

## How the audit was done, and what it did not do

The chrome, the opening sections, the HRT detail, the vaginal and urinary
sections, the eight-week plan and the red flags were read against the English.
The symptom-by-symptom middle section was read in part. Roughly 70 of 314 pairs
were read in full - do not read this note as "the app was read".

## Open items

None outstanding. The one open question was whether a seven-week block or a
seven-day cycle carried the recovery day; that belonged to pelvicfloortrainer,
not here.

## How much was looked at

314 pairs were extracted into the review set, out of 466 Arabic strings
in this repo - about 67%. The pair set was checked by rule - garbled words,
Latin letters inside Arabic, the same thing called two names - and every string
that failed a check was read against its English before it changed; those are
the ones in the sections above. The rest of the pair set, and every string
outside it, was not read by a reader.

## Second pass, 21 December 2026: all 314 pairs read side by side

The first pass read about 70 pairs. This pass read every named En/Ar pair in
`app_spec.dart` (314) as two tellings of one thing.

Strings changed: 9. 8 defects, 1 polish. All in the Arabic; the English was
sound and its numbers were checked against the guidance figures already in it.

By shape:
- the app's own second name for a thing: 3, all HRT written as الهرمونات where
  the glossary says العلاج الهرموني (body 8, the calf-swelling red flag, the
  risk-numbers body)
- a dropped word that leaves the sentence incomplete: 2 - «حيث لا يناسب
  الهرموني» for "where HRT is unsuitable", and «الإرشاد نفسه قبل انقطاع الطمث»
  for "the same guideline as before", which reads as the guidance that applies
  before menopause rather than the one that does not change after it
- grammar: 3 - a missing في in «الاستيقاظ الثالثة فجراً» ("waking at three"),
  «والإرشاد صريح» against the plural used everywhere else, and «السجل كاملاً»
- polish: 1

Not read: the shared chrome table and the inline screen strings of this app
were not read in this pass - only `app_spec.dart`. The Trends title «اتجاه
الأسبوعين» was left as it is: اتجاه is the right word for a trend in a chart,
even though the ibsdiary tile labelled "Trends" was a bare «الاتجاه» and was
changed there.
