# -*- coding: utf-8 -*-
"""The Menopause Symptom Tracker store set, frame by frame.

Every frame is a real capture from store/captures, written by the app's own
widget test (test/store_shots_test.dart) on main 2a50e03. Nothing here draws an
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
    "captures_commit": "2a50e03",
}

# capture, offset (en, ar), caption en, caption ar, card height (en, ar)
APPLE = [
    # The app bar is cropped: the frame prints the app's name itself, and the
    # tagline is the first thing worth reading in the card.
    ("home", (180, 180), "The month at a glance, and when to get help",
                         "الشهر في لمحة، ومتى تطلب المساعدة", (1425, 1420)),
    ("trends", (190, 190), "The fortnight in bars, and what set the flushes off",
                           "الأسبوعان في أعمدة، وما أشعل الهبات", (1890, 1795)),
    # The log is cropped below the blank form: the form is a form, the history
    # is what the app is for.
    ("log", (290, 190), "Every day you logged, in the words you wrote it in",
                        "كل يوم سجّلته، بالكلمات التي كتبتها", (2039, 2133)),
    ("report", (190, 190), "The numbers a clinician asks for",
                           "الأرقام التي يسألها الطبيب", (1445, 1420)),
    ("guide", (175, 175), "The questions worth asking, answered",
                          "الأسئلة التي تستحق أن تُطرح، مع أجوبتها", (2054, 2082)),
]

# `program` is not in the set. On 2a50e03 the week section labels are gone and
# they were carrying the spacing between the week cards, so the cards now sit a
# few pixels apart with no blank band anywhere to end a frame in. The app owner
# has it as a regression from the label fix; the frame comes back when the
# separation does.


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
