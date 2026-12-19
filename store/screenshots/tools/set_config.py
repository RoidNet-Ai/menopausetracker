# -*- coding: utf-8 -*-
"""The Menopause Symptom Tracker store set, frame by frame.

Every frame is a real capture from store/captures, written by the app's own
widget test (test/store_shots_test.dart) on main 20a7caf. Nothing here draws an
app screen: if a capture is missing the frame cannot be built.

`offset` moves the capture up inside the card, in capture pixels (the captures
are 1170 wide, three device pixels to the point). Each number below was measured
on this app's own captures, never copied from another app: the card bands come
from the rows that are pure white across the width (#FFFFFF cards on a #F7F8FA
scaffold), and the rows that carry text come from dark pixels inside a band, so
a frame ends in a real blank band and not on the top of the next card or on a
heading that sits between two cards.
"""

APP = {
    "name_en": "Menopause Symptom Tracker",
    "name_ar": "سجل أعراض سن اليأس",
    # spec.seedColor is 0xFF8A5A44; the paper is the app's own scaffold.
    "palette": dict(primary="#8A5A44", paper="#F7F8FA", accent="#A8452F", ink="#1F1B19"),
    "motif": "chart",
    "captures_dir": "store/captures",
    "captures_commit": "20a7caf",
}

# capture, offset (en, ar), caption en, caption ar, card height (en, ar)
APPLE = [
    # The app bar is cropped: its English title truncates to "Menopause Symptom
    # Trac..." in the app, so the frame starts below it and the tagline is the
    # first thing in the card.
    ("home", (180, 180), "The month at a glance, and when to get help",
                         "الشهر في لمحة، ومتى تطلب المساعدة", (1425, 1420)),
    ("trends", (190, 190), "The fortnight in bars, and what set the flushes off",
                           "الأسبوعان في أعمدة، وما أشعل الهبات", (1890, 1795)),
    ("report", (190, 190), "The numbers a clinician asks for",
                           "الأرقام التي يسألها الطبيب", (1445, 1420)),
    ("program", (180, 180), "Eight weeks, three changes at a time",
                            "ثمانية أسابيع، ثلاثة تغييرات في كل مرة", (1930, 1920)),
    ("guide", (175, 175), "The questions worth asking, answered",
                          "الأسئلة التي تستحق أن تُطرح، مع أجوبتها", (2054, 2082)),
]

# The Play canvas is smaller, so the card is shorter and the same offsets do not
# land between cards. Each Play frame carries its own offset and height, fitted
# to the Play profile the same way. The log is not in either set: every row
# prints an ISO date and a Delete button, and both are defects to report rather
# than to photograph.
PLAY = [
    ("report", (190, 190), "The numbers a clinician asks for",
                           "الأرقام التي يسألها الطبيب", (1228, 1186)),
    ("guide", (175, 175), "The questions worth asking, answered",
                          "الأسئلة التي تستحق أن تُطرح، مع أجوبتها", (1251, 1285)),
]

SEARCH = {
    "capture": "trends",
    "claim_en": "Four weeks of symptoms, added up",
    "claim_ar": "أربعة أسابيع من الأعراض، مجموعة في مكان واحد",
    "phone_top": 1080,
    "headline_size": 124,
}

FEATURE = {
    "capture": "report",
    "promise_en": "The hot flushes, the sleep, the mood and the joints, added up the way a clinician asks for them.",
    "promise_ar": "الهبات والنوم والمزاج والمفاصل، مجموعة كما يسألها الطبيب.",
}
