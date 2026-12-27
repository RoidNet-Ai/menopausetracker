# Engineering decisions

| Date | Decision | Effect |
|---|---|---|
| 2026-12-18 | The app explains the guidance rather than selling a product, because this category is full of commercial claims. | No supplement recommendations; NICE wording with links. |
| 2026-12-18 | HRT gets a full section including the absolute risk numbers, because the fear of it is the main reason women go untreated. | HRT section with six items. |
| 2026-12-18 | Postmenopausal bleeding is the first red flag, not a symptom note. | Red flags screen and warning wording. |
| 2026-12-18 | Arabic and English, RTL, Latin digits. | Strings in data/app_spec.dart. |
| 2026-12-18 | Nothing is uploaded or signed here. | Store copy in docs/store-copy.md only. |
| 2026-12-19 | A diary the person has to read out loud is a diary that stays on the phone; the report is the numbers a clinician asks for, plus the questions worth asking. | `visit_summary.dart`, one test per rule, wording asserted. |
| 2026-12-19 | A day with no entry is not a good day, and a symptom logged in one half of the window has no trend. | Not counted in averages; "not enough to compare" instead of an arrow. |
| 2026-12-19 | The trend chart legend overflowed by 21 px at 320 dp. | A Wrap, not a Row. |
| 2026-12-19 | The language switch crashed the layout at 320 dp; the log dropdown overflowed at text scale 1.3; source citations were English inside Arabic pages. | Own full-width row; isExpanded; Source.labelAr with sourceLabel(). |

| 2026-12-27 | Muhammad: step-by-step wizard everywhere, rich content better than competitors, UI better than best competitor, images/programmatic art, simple explanations, colored blocks for long text. | 6-step onboarding, 11-step check-in (10 fields + review), report wizard, settings subflow pages; rich library 16 categories/96 topics/384 blocks + 40 doctor questions + 40 FAQs/myths + 12 checklists + 30 habits; hero/doctor generated images; TopicArt programmatic illustration. |
| 2026-12-27 | Competitor pricing best value, no weekly trap. | Monthly 4.99, yearly 29.99, lifetime 59.99, discount yearly 19.99, discount lifetime 44.99 USD tiers; paywall once after onboarding, close shows discount, close goes home. |
| 2026-12-27 | All 5 ad formats actually shown, policy-safe. | Banner above slim bottom bar collapsing unfilled, interstitial natural break, app-open warm resume only, native labelled with MediaView factory Android+iOS, rewarded unlock 7 days; Pro removes all; non-personalised, no ATT. |
| 2026-12-27 | Contact by market. | Arabic WhatsApp development message, number never shown; English support email info@roidnet.com first, WhatsApp secondary support only. |
