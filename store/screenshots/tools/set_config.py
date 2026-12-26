# -*- coding: utf-8 -*-
"""The Menopause & Perimenopause Log store set, frame by frame.

Every frame is a real capture from store/captures, written by the app's own
widget test (test/store_shots_test.dart) at the head named in captures_commit.
Nothing here draws an app screen: a missing capture stops the build.

`offset` and `bottom` are rows of the capture itself: the frame opens at
`offset` and stops at `bottom`, cropped with PIL before the card is built.
Both are per store and per language, and every number was measured on this
app's own captures rather than copied from another app:

  - A cut only lands where the nearest ink is at least 13 rows away, measured
    up and down from the cut row, on both edges. The test that produces those
    numbers is written up in MEASUREMENTS.md.
  - That rule is why this app's history list is framed from the paper under the
    form to the paper past the last entry: its rows sit 24 rows apart, so no
    cut between two of them can be 13 rows clear on both sides.
  - The App Store card is taller than the Play one, so a screen can be
    frameable in one store and not the other. The report screen is the case
    here: its four metric cards and the questions list that follows them have
    no pair of clean bands 1717 rows apart, which is the shortest App Store
    card, so it ships in the Play set and the program screen takes its place
    in the App Store set.

The captures are seeded by the harness: sixteen days of entries with the flush
count rising through the middle and settling after, sleep and mood moving
against it, and a note on the two worst days.
"""

APP = {
    "name_en": "Menopause & Perimenopause Log",
    "name_ar": "سجل سن اليأس وانقطاع الطمث",
    "palette": dict(primary="#8A5A44", paper="#F7F8FA", accent="#C08A6E", ink="#1C1913"),
    "motif": "chart",
    "captures_dir": "store/captures",
    "captures_commit": "348289b",
}

# One entry per frame. capture/offset/bottom take either one value or a dict
# keyed by store, and any of them can be a (en, ar) pair for the two languages.
FRAMES = [
    # The flush calendar with sixteen days filled in, the red flag card under it,
    # the week card and the progress bar. Opens under the app bar, which prints
    # the app name a second time, and closes in the paper above the quick
    # actions: the label there is the next block and stays out of the crop.
    dict(
        capture="home",
        # Play/English: the card bleeds 31 frame px past the canvas's bottom edge
        # (canvas2's cap is H - phone_top + a 30*W/1290 bleed), so a crop that ends
        # 18 rows under the CTA's fill still showed the bleed cutting the button's
        # bottom edge - the frame that shipped as sliced. The crop now opens 24 rows
        # lower (row 157, in the blank band 114-218) and closes at 1897, which leaves
        # 42 rows of paper under the fill, more than the 31 the bleed eats. Crop
        # height 1740 maps to a card of exactly the cap 1756, so nothing overflows.
        offset={"apple": (133, 138), "play": (157, 138)},
        bottom={"apple": (2280, 2393), "play": (1897, 1825)},
        # The caption is ONE line already: shortening its words was tried on
        # 23 December against both taller crops and gained 0 px, because the
        # block is lines*sub_size*1.38 + sub_gap and one line is one line. The
        # 54 px the Play crop needs and the 61 px the App Store crop needs can
        # only come from phone_w or from sub_gap, not from shorter copy.
        cap_en="A fortnight of entries on one calendar",
        cap_ar="أسبوعان من التسجيل في تقويم واحد",
    ),
    # The entry form filled in the way a person fills it - seven flushes, the
    # sliders moved, the trigger written down - and the history under it. App
    # Store only: the form is taller than a Play card, and below it the history
    # rows sit 24 rows apart, so there is no Play crop that opens under the form
    # and closes on paper without slicing a row.
    dict(
        capture="log",
        stores=("apple",),
        offset={"apple": (133, 138)},
        bottom={"apple": (2215, 2215)},
        cap_en="Every entry kept, so the pattern is there to read",
        cap_ar="كل ما سجّلتيه محفوظ، والنمط واضح للقراءة",
    ),
    # Play instead carries the home screen scrolled to its lower half: the
    # progress bar with the program button and the quick actions under it.
    dict(
        capture="home_b",
        stores=("play",),
        offset={"play": (132, 138)},
        bottom={"play": (1570, 1860)},
        cap_en="The program, the guide and the report, one tap from the diary",
        cap_ar="البرنامج والدليل والتقرير، على بعد لمسة من السجل",
    ),
    # The fortnight chart and the days it calls out. The App Store crop stops
    # above the day table, because a table showing one row reads as cut; the
    # Play crop carries the table whole.
    dict(
        capture="trends",
        offset={"apple": (132, 138), "play": (1027, 1051)},
        bottom={"apple": (2120, 2224), "play": (2500, 2490)},
        cap_en="The fortnight on one chart, and the days that were worst",
        cap_ar="الأسبوعان في رسم واحد، وأصعب الأيام مسمّاة",
    ),
    # The guide's sections, each opening into what the guidance actually says.
    dict(
        capture="guide",
        offset={"apple": (119, 138), "play": (119, 138)},
        bottom={"apple": (1864, 1864), "play": (1759, 1778)},
        cap_en="What the guidance actually says, section by section",
        cap_ar="ما تقوله الإرشادات فعلاً، قسماً بقسم",
    ),
    # The program, week by week, with the first nine steps ticked off. No Play
    # crop: its week cards sit 24 rows apart, like the history rows.
    dict(
        capture="program",
        stores=("apple",),
        offset={"apple": (133, 148)},
        bottom={"apple": (1940, 1885)},
        cap_en="A week-by-week program, each step ticked as it is done",
        cap_ar="برنامج أسبوعاً بأسبوع، وكل خطوة تُعلَّم عند إنجازها",
    ),
    # The report: the four symptoms averaged over the four weeks, the worst day
    # for each, and the questions to take into the appointment. Play only: at
    # App Store card height the metric cards and the questions list that follows
    # them have no pair of clean bands to cut between.
    dict(
        capture="report",
        stores=("play",),
        offset={"play": (133, 138)},
        bottom={"play": (1750, 1618)},
        cap_en="Your own numbers, ready for the appointment",
        cap_ar="أرقامك أنت، جاهزة لدخول الموعد",
    ),
]

# The tablet set: the same screens as the App Store set, on the 3:4 card. Every
# offset and bottom below was measured on this app's own 3096 x 4128 tablet
# captures, not carried over from the phone crops - the tablet layout puts the
# same content at different rows, and the card is a different height. Each cut
# sits in a blank band of at least 13 rows, the same rule the phone crops use.
# The tablet set, cut from the tablet captures the app's harness writes at
# 2064 x 2752. The report screen is not here: on the tablet card its metric
# cards and the questions list have no pair of clean bands to cut on, which is
# the same reason it ships on Play only. The gap is named rather than left to be
# noticed - if the report card's layout changes, re-measure it before adding a
# frame.
IPAD_FRAMES = [
    dict(
        capture="home",
        offset=(112, 117),
        bottom=(2739, 2739),
        cap_en="A fortnight of entries on one calendar",
        cap_ar="أسبوعان من التسجيل في تقويم واحد",
    ),
    dict(
        capture="log",
        offset=(107, 109),
        bottom=(2597, 2597),
        cap_en="Every entry kept, so the pattern is there to read",
        cap_ar="كل ما سجّلتيه محفوظ، والنمط واضح للقراءة",
    ),
    dict(
        capture="trends",
        offset=(110, 109),
        bottom=(2389, 2497),
        cap_en="The fortnight on one chart, and the days that were worst",
        cap_ar="الأسبوعان في رسم واحد، وأصعب الأيام مسمّاة",
    ),
    dict(
        capture="guide",
        offset=(98, 105),
        bottom=(2663, 2663),
        cap_en="What the guidance actually says, section by section",
        cap_ar="ما تقوله الإرشادات فعلاً، قسماً بقسم",
    ),
]


SEARCH = {
    # The graphic's phone is 1926 canvas rows tall and phone_top 870 puts its
    # bottom exactly on the canvas edge, so the visible window is the crop
    # itself: 1946 rows, opening in the paper under the app bar and closing in
    # the paper past the last entry. At the default 900 the window is 26 rows
    # shorter than the crop and the edge lands inside the form instead.
    "capture": "log",
    "offset": (145, 145),
    "bottom": 2091,
    "claim_en": "One record of every day",
    "claim_ar": "سجل واحد لكل يوم",
    "phone_top": 870,
    "headline_size": 104,
    # Apple's search-ad creative is its own size: 1290x2796, while the
    # app-store frames are drawn at whatever canvas the profile names. Taking the
    # search ad's size from the profile made it follow the renderer instead of the
    # store, so a canvas change would have moved it silently.
    "size": (1320, 2868),
}
FEATURE = {
    "device": False,
    "capture": "home",
    "offset": 133,
    "bottom": 2400,
    "promise_en": "Name the symptoms, see the pattern, ask for the right help",
    "promise_ar": "سجّلي الأعراض واعرفي النمط واطلبي المساعدة الصحيحة",
    "sub_en": "A fortnight of entries, the days that were worst, and the questions to ask",
    "sub_ar": "أسبوعان من التسجيل، وأصعب الأيام، والأسئلة التي تسألينها",
}

# The unit every offset above is measured in. Two apps, two units, one name:
#
#   capture_row  the frame crops the capture with PIL, so the number is a row of
#                the capture as it was written (2064 rows wide on a tablet), and
#                it is used as measured.
#   logical_px   the card shifts the screen in CSS inside a scaled layout, so the
#                number is a logical pixel of the profile's screen width and is
#                half a capture row at ratio 2.0.
#
# This is not a style question. kneerehab's offsets were written as logical px
# from the ibsdiary habit, and a tablet frame opened 45 rows above its band, so
# the crop sliced the app bar in one language and sat in the gap in the other.
# render.py applies the offset the way this says; checks/shot_units.py in
# roidnet-workflows fails an app whose declaration and mechanism disagree.
OFFSET_UNIT = "capture_row"
