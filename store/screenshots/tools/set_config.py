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
    "captures_commit": "7bad204",
}

# One entry per frame. capture/offset/bottom take either one value or a dict
# keyed by store, and any of them can be a (en, ar) pair for the two languages.
FRAMES = [
    # The dashboard: the fortnight calendar, the CTA and the two counters.
    dict(
        capture="home",
        # The crop opens under the app bar (which prints the app name a second
        # time) and closes in the paper under the last card. Arabic runs taller,
        # so its window is its own measurement, not the English one.
        offset={"apple": (159, 165), "play": (178, 178)},
        bottom={"apple": (1952, 1879), "play": (1918, 1918)},
        cap_en="A fortnight of entries on one calendar",
        cap_ar="أسبوعان من التسجيل في تقويم واحد",
    ),
    # The daily check-in, step 1 of 11: the hot-flush count, its stepper and its
    # chips. The wizard replaced the inline form, so this is the page the app
    # draws when a person starts a check-in.
    dict(
        capture="checkin",
        offset={"apple": (152, 154), "play": (152, 154)},
        bottom={"apple": (2153, 2096), "play": (1393, 1589)},
        cap_en="One question at a time, about a minute",
        cap_ar="سؤال واحد في كل صفحة، نحو دقيقة",
    ),
    # The review page: every answer on one page before it is saved.
    dict(
        capture="review",
        offset={"apple": (152, 154), "play": (152, 154)},
        bottom={"apple": (2141, 2222), "play": (1499, 1580)},
        cap_en="Every answer on one page before it is saved",
        cap_ar="كل إجابة في صفحة واحدة قبل الحفظ",
    ),
    # History: sixteen logged days with their numbers and Edit/Delete. The log
    # page's rows sit 24 rows apart, so the window opens under the heatmap and
    # closes on the paper past the last entry - never through the list.
    dict(
        capture="log_b",
        offset={"apple": (146, 148), "play": (146, 148)},
        bottom={"apple": (2222, 2085), "play": (1410, 1421)},
        cap_en="Every entry kept, so the pattern is there to read",
        cap_ar="كل ما سجّلتيه محفوظ، والنمط واضح للقراءة",
    ),
    # The fortnight chart and the days it calls out.
    dict(
        capture="trends",
        offset={"apple": (169, 166), "play": (198, 178)},
        bottom={"apple": (2415, 2351), "play": (1918, 1918)},
        cap_en="The fortnight on one chart, and the days that were worst",
        cap_ar="الأسبوعان في رسم واحد، وأصعب الأيام مسمّاة",
    ),
    # The guide's sections, each opening into what the guidance says. App Store
    # only: the Play card is too short to hold the section list and its items.
    dict(
        capture="guide",
        stores=("apple",),
        offset={"apple": (152, 160)},
        bottom={"apple": (1918, 1932)},
        cap_en="What the guidance actually says, section by section",
        cap_ar="ما تقوله الإرشادات فعلاً، قسماً بقسم",
    ),
    # A library section opened: the guidance itself, not a list of titles.
    dict(
        capture="section",
        offset={"apple": (400, 400), "play": (253, 279)},
        bottom={"apple": (2400, 2400), "play": (1770, 1751)},
        cap_en="Open a topic and read what the guidance says",
        cap_ar="افتحي موضوعاً واقرئي ما تقوله الإرشادات",
    ),
    # The program, week by week, with the first nine steps ticked off.
    dict(
        capture="program",
        stores=("apple",),
        offset={"apple": (165, 171)},
        bottom={"apple": (1958, 1904)},
        cap_en="A week-by-week program, each step ticked as it is done",
        cap_ar="برنامج أسبوعاً بأسبوع، وكل خطوة تُعلَّم عند إنجازها",
    ),
    # What the app is, and what it is not.
    dict(
        capture="about",
        stores=("apple",),
        offset={"apple": (158, 166)},
        bottom={"apple": (2216, 2195)},
        cap_en="What the app is, and what it is not",
        cap_ar="ما هو التطبيق، وما ليس هو",
    ),
    # Settings: the appointment sheet, language, export and privacy rows.
    dict(
        capture="settings",
        offset={"apple": (165, 168), "play": (165, 168)},
        bottom={"apple": (2060, 2424), "play": (1838, 1730)},
        cap_en="Language, export, privacy, and the appointment sheet",
        cap_ar="اللغة والتصدير والخصوصية وورقة الموعد",
    ),
    # The report: the four symptoms averaged over four weeks, the worst day for
    # each, and the questions to take into the appointment. Play only: at App
    # Store card height the metric cards and the questions list have no pair of
    # clean bands to cut between, which is why the phone set carries the library
    # section instead.
    dict(
        capture="report",
        stores=("play",),
        offset={"play": (169, 166)},
        bottom={"play": (1804, 1640)},
        cap_en="Your own numbers, ready for the appointment",
        cap_ar="أرقامك أنت، جاهزة لدخول الموعد",
    ),
]

# The tablet set: the same ten screens the iPhone set carries, on the 3:4 card.
# Every offset and bottom below was measured on this app's own 2064 x 2752
# tablet captures - the tablet layout puts the same content at different rows,
# and the card is a different height. Each cut sits in a blank band of at least
# 13 rows, the same rule the phone crops use.
#
# Until 29 December this list held seven frames, because five tablet pages drew
# their content in the top quarter of the surface and left the rest empty. The
# pages were given a tablet layout, so all ten screens now fill the surface.
IPAD_FRAMES = [
    dict(
        capture="home",
        offset=(105, 109),
        bottom=(2468, 2442),
        cap_en="A fortnight of entries on one calendar",
        cap_ar="أسبوعان من التسجيل في تقويم واحد",
    ),
    dict(
        capture="checkin",
        offset=(101, 102),
        bottom=(2593, 2593),
        cap_en="One question at a time, about a minute",
        cap_ar="سؤال واحد في كل صفحة، نحو دقيقة",
    ),
    dict(
        capture="review",
        offset=(101, 102),
        bottom=(2557, 2557),
        cap_en="Every answer on one page before it is saved",
        cap_ar="كل إجابة في صفحة واحدة قبل الحفظ",
    ),
    dict(
        capture="log",
        offset=(122, 122),
        bottom=(2748, 2748),
        cap_en="Every entry kept, so the pattern is there to read",
        cap_ar="كل ما سجّلتيه محفوظ، والنمط واضح للقراءة",
    ),
    dict(
        capture="trends",
        offset=(112, 111),
        bottom=(2463, 2660),
        cap_en="The fortnight on one chart, and the days that were worst",
        cap_ar="الأسبوعان في رسم واحد، وأصعب الأيام مسمّاة",
    ),
    dict(
        capture="report",
        offset=(112, 111),
        bottom=(2735, 2735),
        cap_en="Your own numbers, ready for the appointment",
        cap_ar="أرقامك أنت، جاهزة لدخول الموعد",
    ),
    dict(
        capture="guide",
        offset=(106, 106),
        bottom=(2732, 2732),
        cap_en="What the guidance actually says, section by section",
        cap_ar="ما تقوله الإرشادات فعلاً، قسماً بقسم",
    ),
    dict(
        capture="program",
        offset=(109, 113),
        bottom=(2637, 2637),
        cap_en="A week-by-week program, each step ticked as it is done",
        cap_ar="برنامج أسبوعاً بأسبوع، وكل خطوة تُعلَّم عند إنجازها",
    ),
    dict(
        capture="about",
        offset=(105, 110),
        bottom=(2687, 2598),
        cap_en="What the app is, and what it is not",
        cap_ar="ما هو التطبيق، وما ليس هو",
    ),
    dict(
        capture="settings",
        offset=(109, 112),
        bottom=(2661, 2548),
        cap_en="Language, export, privacy, and the appointment sheet",
        cap_ar="اللغة والتصدير والخصوصية وورقة الموعد",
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
