# How the cuts in this set were measured

Every frame in this set is a crop of a real capture, taken at the commit named in
`set_config.py` (`captures_commit`). Nothing is drawn into a screen.

## The rule a cut has to pass

A cut is a row of the capture. It is allowed only where the nearest ink is at
least **13 rows away, above and below**. Ink means any pixel in the row that
differs from that row's dominant colour by more than 18 across RGB, in more than
0.2% of the row's width.

Thirteen, not twelve: a row of ink 12 rows from the cut edge is "ink within 12
rows", which the rule rejects. So the test needs a blank band of at least 25 rows
to have any cut at all, and 26 to have one with room on both sides.

Arabic needs this test as much as English, and for a reason that does not show up
in English: an Arabic line's ink has blank rows *inside* it, between the dots and
the letter bodies above and below the baseline. A band finder that only asks "is
this row blank" will happily report a gap in the middle of a line of Arabic, and
a cut placed there slices the line. Measuring the distance to real ink, in both
directions, is what stops that.

## Where the numbers came from

For each capture, every row was classified blank or ink, and the blank runs of 26
rows or more were listed. A frame's `offset` and `bottom` were then chosen as two
rows inside those runs, with the distance to the nearest ink checked on both
sides. The capture is 1170 px wide; the App Store card shows 1158 px of it and
the Play card 984 px, so a crop of `h` rows becomes a card of `h * 0.99` (App
Store) or `h * 0.841` (Play) canvas rows.

Two canvas limits decide whether a crop is usable at all:

| store | card floor | card cap | tallest crop that does not clip |
| ----- | ---------- | -------- | ------------------------------- |
| App Store 1290x2796 | 1700 | 2166 | 2158 rows (phone top 660) |
| Play 1080x1920 | 980 | 1405 | 1641 rows (phone top 540) |

A crop taller than that last column runs past the bottom of the canvas, and the
part that gets clipped is the bottom cut: the frame then shows a row the cut was
supposed to keep out. The Play cards in this set were checked against 1640 rows
for that reason.

## What the screens forced

- **The history rows sit 24 rows apart.** No cut between two of them can be 13
  rows clear on both sides, so the log screen is framed from the paper under the
  form to the paper past the last entry, and not through the list.
- **The report screen has no App Store crop.** Its four metric cards and the
  questions list that follows run 344 to 2748 with only 24-row gaps between the
  cards; the one band wide enough to cut, at 1608-1687, is 1691 rows from the
  paper at the bottom, which is 26 rows short of the shortest App Store card. It
  ships in the Play set, where the same screen crops cleanly at 1617 rows, and
  the program screen takes its place in the App Store set.
- **The program screen has no Play crop** for the same reason as the history
  rows: its week cards are 24 rows apart.
- **The home screen's lower half** (progress, program button, quick actions)
  carries the Play set's fifth frame, since the log screen's form is taller than
  a Play card.

## Frame by frame

Rows are capture rows; `(en, ar)` where the two languages differ.

| # | store | capture | offset | bottom | rows | nearest ink at the cuts |
| - | ----- | ------- | ------ | ------ | ---- | ----------------------- |
| 1 | both  | home    | 133 / 138 | 2280 / 2245 (apple), 1770 / 1726 (play) | 2147 / 2107, 1637 / 1588 | 14-15 above, 15-24 below |
| 2 | apple | log     | 133 / 138 | 2215 / 2215 | 2082 / 2077 | 15 above, 14 below |
| 2 | play  | home_b  | 132 / 138 | 1570 / 1750 | 1438 / 1612 | 23 / 13 above, 16 / 23 below |
| 3 | both  | trends  | 132 / 138 (apple), 1027 / 1051 (play) | 2120 / 2224 (apple), 2500 / 2490 (play) | 1988 / 2086, 1473 / 1439 | 13-14 above, 14-15 below |
| 4 | both  | guide   | 119 / 138 | 1864 / 1864 (apple), 1759 / 1778 (play) | 1745 / 1726, 1640 / 1640 | 14 above, 14-38 below |
| 5 | apple | program | 133 / 148 | 1940 / 1885 | 1807 / 1737 | 14-15 above, 25-26 below |
| 5 | play  | report  | 133 / 138 | 1750 / 1618 | 1617 / 1480 | 14 above, 14 below |

Every one of the twenty frames was opened and looked at after it was built, in
both languages, and the Arabic ones were read right to left for the caption,
the app bar and the order of the rows.
