# menopausetracker store images

App: Menopause & Perimenopause Log (`com.roidnet.menopausetracker`).
Shot from app version **1.1.3+5** (repo head `1c4dcf6`), which is newer than the 1.1.2+4 named in the request: the current build is the one with the step-by-step check-in, and every screen here is that build.
Every frame is a crop of a real capture of the running app, written by the app's own widget test at that head. Nothing is drawn, mocked or filled in by hand.

## Counts

| store / type | English | Arabic |
|---|---|---|
| Google Play phone screenshots | 8 | 8 |
| Google Play feature graphic (1024x500) | 1 | 1 |
| App Store iPhone screenshots (1320x2868) | 10 | 10 |
| App Store iPad screenshots (2064x2752) | **7** | **7** |
| App Store header (3840x1646) | 1 | 1 |
| App Store search image (3840x2560) | 1 | 1 |
| Icon (512 Play, 1024 App Store) | 2 | 2 (same files) |

Total images: 58 (50 frames + 6 graphics + 2 icons).

## The iPad set is seven frames, not ten, and here is why

The app's own tablet layout does not fill a tablet screen on every page. On a 1032 pt surface the check-in wizard, the appointment sheet, the report and the library section draw their content in the top quarter to third and leave the rest of the surface empty, because those pages have short content and their action button sits at the bottom of the screen.

We did not crop around that and we did not trim the empty area to make a card look full: a screenshot that implies a page ends where it does not is a claim the app cannot back. So the iPad set carries the seven tablet screens that genuinely fill the screen:

1. Dashboard: the fortnight calendar, the CTA, the two counters, the library row.
2. History: sixteen logged days with their numbers and Edit/Delete.
3. Patterns: the fortnight chart with the legend and the worst days, plus the day table.
4. Guidance: every section and its items, down the page.
5. About: what the app is, the medical disclaimer, privacy, the sources list.
6. Program: the week-by-week steps, ticked, down the page.
7. Settings: every row, down to the export and the privacy choice.

Not included on iPad, and the reason: the daily check-in wizard (content stops about a third down), the appointment sheet (top quarter), the doctor report (about 60%), the library section list (top third), and the log form. Those screens ship on iPhone and Play, where they fill the card.

This is a product finding, not a picture problem: if the app is to carry a full ten-frame iPad set, its tablet layout has to fill a tablet screen on those pages first.

## Files

    app-store/<lang>/01..10.png      iPhone frames
    google-play/<lang>/01..08.png    Play phone frames
    ipad/<lang>/01..07.png           iPad frames
    graphics/<lang>/feature.png      Play feature graphic 1024x500
    header/<lang>/header.png         Apple header 3840x1646
    search-ads/<lang>/search.png     Apple search image 3840x2560
    icons/play-512.png, icons/appstore-1024.png

This delivery carries the PNGs and the FILELIST only; the `.html` the composer wrote for each frame stays in the app repo's own set.

## What each iPhone frame shows, in order

1. Dashboard: the fortnight calendar, the CTA and the two counters.
2. Daily check-in, step 1 of 11: the hot-flush count, its chips and stepper.
3. The review page: every answer on one page before saving.
4. History: sixteen logged days with their numbers and Edit/Delete.
5. Patterns: the fortnight chart, the legend and the worst days.
6. Doctor report: the four symptoms averaged over four weeks, plus the questions for the appointment.
7. The guidance, section by section.
8. A week-by-week program, each step ticked.
9. What the app is and what it is not.
10. Settings: subscription, appointment sheet, language, export, privacy.

Play ships eight of those (dashboard, check-in step, review, history, patterns, report, the library list, settings). No screen appears twice in a set.

## Rules this set was built to

- Arabic set is Arabic throughout, English set is English throughout. No frame mixes the two.
- Latin digits only; no Arabic-Indic numerals anywhere.
- No price, no "free", no discount wording in any frame or caption.
- No phone number on any image.
- Every caption is a whole line, and every frame was read at both card edges at full size: no row, glyph or control is cut at the top or the bottom.
- The 56 rendered files (50 frames and 6 graphics) were rendered three times; all three runs are byte-identical. The two icons are the approved source files, copied unchanged.
