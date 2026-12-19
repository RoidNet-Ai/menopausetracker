# Store screenshots: Menopause Symptom Tracker

Every frame here is the app's own widget tree at phone size, captured by
`test/store_shots_test.dart` from four weeks of seeded diary entries, and placed
inside a frame with a caption. Nothing is drawn into the image: if a capture is
missing the build stops and names the file.

The captures come from **main `2a50e03`** (`menopausetracker: the diary becomes
the numbers a clinician asks for, and the questions worth asking`). If main
moves, the captures are stale and the frames have to be shot again; the sha is
in `set_config.py` under `APP["captures_commit"]` and printed by `render.py`.

## The font rule

Read the theme's `fontFamily` and `fontFamilyFallback` first, then load the real
faces under those exact names.

This app ships no font assets. `lib/core/theme/app_theme.dart` asks for no Latin
family, so Latin falls to Roboto, and it applies `fontFamilyFallback: ['Noto
Sans Arabic', 'Noto Naskh Arabic']` for Arabic. The capture test therefore loads
Roboto, Noto Sans Arabic, Noto Naskh Arabic and MaterialIcons under those names
through `File` and `FontLoader`, from `store/fonts`. Loading a face under its own
name instead is silently useless: Flutter keeps the family the theme asked for
and every glyph comes out as a box.

A capture taken without the right faces invents defects. An overflow measured
with box glyphs is not evidence of an overflow in the app, and must not be filed
as one.

The seeded notes are language-specific on purpose. A note is free text the
person typed, so the app does not translate it; an Arabic frame seeded with
English notes would put Latin words on an Arabic screen, which is the defect
these frames exist to catch.

## Build

```
flutter test test/store_shots_test.dart          # captures into store/captures
cd store/screenshots/tools && python3 render.py --out "$PWD/.."
```

`--out ../..` writes nowhere useful; use `--out "$PWD/.."`, which lands in
`store/screenshots/`.

## What a frame must show

- Both languages, every frame looked at before it ships. Arabic is where the
  defects are: direction, chevrons, progress bars, and Latin words that should
  not be on the screen.
- Nothing painted. No price, no "free", no invented rating or badge.
- A frame starts and ends in a blank band, never inside a card and never with a
  half word at the edge. Find the band from the screen itself: the app's cards
  are `#FFFFFF` against a `#F7F8FA` scaffold, so scan a capture for the rows
  that are pure white across the width to get the card bands, and for dark
  pixels to find where a heading sits inside a band. Then choose a row inside a
  real blank band and write it down. That is a description of the screen, not a
  heuristic about gaps, and the next person can check it by eye.
- `fit.py` is only a first guess at the same thing. On a row-card screen its
  bands include white space inside a card, and it cannot see a heading that sits
  in the space between two cards, so a height fitted to its gaps slices the
  heading or leaves it dangling with nothing under it. `canvas2.py` holds the
  card floor (`PROFILES[...]['floor']`): a height below it is raised, which
  moves where the frame ends, so lower the floor before trusting a small number.
- The set shows what the app does better than the alternatives: the numbers a
  clinician asks for and the fortnight they come from, rather than an empty form
  or a settings list.

## The set

| # | Capture | Why it is in the set |
|---|---------|----------------------|
| 01 | `home` | The month of flushes in one calendar, and the red-flag card that tells you when to stop reading and get help. |
| 02 | `trends` | The fortnight as bars, then the notes ranked by how much worse the days they were written on were. |
| 03 | `log` | Every day as it was written down, with the note that explains the numbers, and nothing deleted by accident: Delete sits behind the row menu. |
| 04 | `report` | The four numbers a clinician asks for, each with its trend, over four weeks. |
| 05 | `guide` | The questions worth asking, and what helps each symptom. |

`program` is out of the set for now. On `2a50e03` the week section labels were
removed, and they were carrying the spacing between the week cards: the cards
now sit a few pixels apart and there is no blank band anywhere in the capture to
end a frame in. The app owner has it as a regression from the label fix, and the
frame comes back when the separation does.

Play carries two frames, `report` and `guide`, in both languages. Play takes a
minimum of two, and the trend screen does not fit the 9:16 card: its ranking
cards need more height than the card has, and the only fits either stop on the
"What you noted on your worse days" heading with nothing under it or drop below
the card floor.

Skipped on purpose: the settings screen and the empty start-date prompt.

## Files

| File | What it is |
|------|------------|
| `tools/render.py` | Entry point. Builds every frame and the two graphics. |
| `tools/set_config.py` | The set: app name, palette, and one line per frame: capture, scroll offset per language, caption per language, and the card height per language. Offsets are measured on this app's captures (1170 wide, three device pixels to the point), never copied from another app. |
| `tools/canvas2.py` | The frame: gradient, brand line, caption, phone card, both store profiles. Every layout number lives in `PROFILES`. |
| `tools/framelib.py` | Palette maths, the motif set, and the Arabic font faces. |
| `tools/fit.py` | Reads a capture and prints the blank bands between cards. A first guess, not the decision. |
| `store/fonts/` | The faces the frame chrome and the capture test use. |
