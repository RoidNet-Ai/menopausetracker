# Frame reads

One line per committed frame: path, who read it, the date, a one-word verdict, and the reason
where the verdict is not clean. A frame with no line here is UNREAD, not passed.

Verdicts: **clean** (both bands whole: the card's first row of text is whole and its last row is
whole with the surface closing), **continuing** (both bands whole, the surface running past the
bottom edge - a legitimate end, rule 15), **sliced** (a row, glyph or control with its bottom or
top taken off - a defect), **unread**.

Coverage: the two bands named in the `read` column, cut from the committed png and shown as a crop
scaled to 860px wide (0.65x for a phone frame, 0.42x for iPad) - enough to see a glyph or a control
with its edge taken off, not a 1:1 pixel read. The band between them was not read frame by frame;
it is app content between the composer's headline and the card's last row, and the gate measures
its size. A frame is clean *of the bands read*, which is what the column is for, so a later reader
can audit the claim rather than trust it.

Read against the committed files at 8edf3cb (main, 26 Dec 08:55).

| frame | reader | date | read | verdict | note |
|---|---|---|---|---|---|
| app-store/ar/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | 'البرنامج' pill whole, card closes, canvas to the edge |
| app-store/ar/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | card closes above the edge, canvas under it |
| app-store/ar/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | card closes above the edge, canvas under it |
| app-store/ar/04.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, no cut row |
| app-store/ar/05.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, no cut row |
| app-store/en/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | 'Your progress / 9 / 24 steps' and the bar whole, card closes |
| app-store/en/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | 'History' row whole, card closes |
| app-store/en/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, no cut row |
| app-store/en/04.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, no cut row |
| app-store/en/05.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, no cut row |
| google-play/ar/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | 'حددي تاريخ البداية' pill whole, card closes |
| google-play/ar/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | 'ما الذي يحدث فعلاً / 6 عناصر' whole, card closes |
| google-play/ar/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, no cut row |
| google-play/ar/04.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | '6 عناصر' row whole, card closes |
| google-play/ar/05.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, no cut row |
| google-play/en/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 420px | clean | re-shot: the card now opens at capture row 157 and closes at 1897, so the 'Set the start date' button's rounded bottom is whole with paper under it (last row median 255,255,255) |
| google-play/en/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, no cut row |
| google-play/en/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, no cut row |
| google-play/en/04.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | '6 items' row whole, card closes |
| google-play/en/05.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | 'Questions for this appointment' whole, card closes |
| ipad/ar/01.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | clean | card closes above the edge, canvas under it |
| ipad/ar/02.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | clean | entry card closes above the edge, canvas under it |
| ipad/ar/03.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | clean | card closes above the edge, canvas under it |
| ipad/ar/04.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | continuing | two rows whole, card continues past the edge |
| ipad/en/01.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | continuing | two rows whole, card continues past the edge |
| ipad/en/02.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | continuing | entry row whole, card continues past the edge |
| ipad/en/03.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | clean | card closes above the edge, canvas under it |
| ipad/en/04.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | continuing | two rows whole, card continues past the edge |

Counts: 28 frames, 28 read, 24 clean, 4 continuing, 0 sliced, 0 unread.

## The frame that was sliced, and what closed it

`google-play/en/01.png` used to end with the "Set the start date" button's bottom below the frame
edge: the last row's median colour was the button's fill (255,219,204) with 167 of 450 sampled
pixels deviating, so a control reached the last row. Rule 15 makes that a defect rather than a
legitimate continuation.

The cause was the card's cap, not a crop: canvas2 sets the cap to `H - phone_top + 30*W/1290`, a
31px bleed past the canvas's bottom edge, so a card sized to the cap always loses its last 31px off
frame. The crop ended 18 rows under the button's fill, which is less than the bleed eats, so the
bleed landed on the control.

Closed in the composer's own numbers rather than by hand: the crop now opens at capture row 157 -
inside the blank band 114-218, 44 rows clear of the ink above and 62 below - and closes at 1897,
which leaves 42 rows of paper under the button's fill. The crop's 1740 rows map to a card of exactly
the cap, 1756, so nothing overflows and the bleed falls inside the paper. Re-read after the re-shoot:
top band shows the card opening in blank paper under the headline; bottom band shows the button's
rounded bottom whole with 14px of paper to the frame edge.

The App Store cousin, app-store/en/01, was already clean and is untouched.
