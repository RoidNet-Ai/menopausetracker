# -*- coding: utf-8 -*-
"""Fit the card height of a frame to the gap between two cards in its capture.

Run from store/screenshots/tools. For each frame it reads the capture and the
rendered frame, finds the card rows, and moves phone_h so the frame's last row
falls inside a blank band of the capture instead of through a card.
"""
import os
import re
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
SHOTS = os.path.abspath(os.path.join(HERE, ".."))
CAPS = os.path.abspath(os.path.join(HERE, "..", "..", "captures"))
K = 396 * 2.9242 / 1170.0  # capture pixel -> frame pixel


def paper_runs(path):
    im = Image.open(path).convert("RGB")
    w, h = im.size
    px = im.load()
    out = []
    for y in range(h):
        cols = [px[x, y] for x in range(60, w - 60, 12)]
        paper = sum(1 for c in cols if 232 < c[0] < 252 and abs(c[0] - c[1]) < 7 and abs(c[1] - c[2]) < 9)
        out.append(paper > len(cols) * 0.85)
    runs, cur, st = [], out[0], 0
    for i, c in enumerate(out[1:], 1):
        if c != cur:
            runs.append((cur, st, i - 1))
            cur, st = c, i
    runs.append((cur, st, h - 1))
    return [(a, b) for p, a, b in runs if p and b - a >= 12]


def card_rows(path):
    im = Image.open(path).convert("RGB")
    w, h = im.size
    px = im.load()
    ys = []
    for y in range(0, h, 2):
        cols = [px[x, y] for x in range(80, w - 80, 16)]
        light = sum(1 for c in cols if c[0] > 200 and c[1] > 200 and c[2] > 200)
        if light > len(cols) * 0.75:
            ys.append(y)
    return (min(ys), max(ys)) if ys else (0, 0)


def fit(capture, lang, offset, want_after):
    """Rows: the capture's own gaps, then the height that lands the card there."""
    runs = paper_runs(os.path.join(CAPS, capture + ("_ar" if lang == "ar" else "") + ".png"))
    frame = os.path.join(SHOTS, "app-store", lang, "%02d.png" % 0)  # unused
    return runs


def gaps(capture, lang):
    return paper_runs(os.path.join(CAPS, capture + ("_ar" if lang == "ar" else "") + ".png"))


def rendered(path):
    t, b = card_rows(path)
    return t, b, b - t


if __name__ == "__main__":
    for cap in ("log", "patterns", "foods"):
        for lang in ("en", "ar"):
            g = gaps(cap, lang)
            print(cap, lang, "gaps:", g[:24])
