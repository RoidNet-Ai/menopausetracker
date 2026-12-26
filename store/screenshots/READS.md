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
| google-play/en/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 420px | sliced | the 'Set the start date' button's bottom edge is below the frame: its fill covers the last row (measured: the last row's median colour is the button's 255,219,204). Label whole, control cut |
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

Counts: 28 frames, 28 read, 23 clean, 4 continuing, 1 sliced, 0 unread.

## The one defect

`google-play/en/01.png` ends with the "Set the start date" button's bottom below the frame edge.
Measured, not judged by eye alone: the frame's last row has the button's fill as its median colour
(255,219,204) with 167 of 450 sampled pixels deviating from it, so the control reaches the last row.
The label itself is whole; what is missing is the control's bottom edge.

Rule 15 lists a control with its bottom taken off as a defect, so it is recorded as sliced rather
than continuing. It is the only frame in the set where anything but a surface runs past the edge:
the app-store cousin, app-store/en/01, ends in the dark canvas with 0 deviating pixels in its last
row. It is blocked on the composer port this repo has not had, not on a crop: the button's position comes
from the composer, and hand-cutting the frame would move the cut somewhere else rather than close
it. Left as sliced and named as blocked rather than re-cut.
