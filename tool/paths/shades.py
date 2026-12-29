"""The shade each chapter's cards wear on their subject's path.

    python3 tool/paths/shades.py            # what each chapter would wear
    python3 tool/paths/shades.py --write    # said in remote/paths.json

The cards of a path keep their subject's colour, and each chapter after the
first a shade of it (the owner, 29 December 2026: "carte della stessa materia
ma leggermente sfumate, hanno la sfumatura proprio di un corso"). The first
chapter is the subject's colour itself, and says nothing.

A subject written in white goes a little deeper with each chapter, as evening
does: its words read the better for it. One written in black turns a little to
one side of its colour and to the other, as full as it is: made deeper, a
yellow is mustard and a lime is olive. Thinking, which has no colour, is on
papers of different makes.

What the document says is what the app draws: a shade picked by hand there
stands until this is run again with --write. The document's checker
(tool/remote/parts/paths.py) reads the same colours, and refuses a shade its
ink does not read on, or that has left its subject.
"""
from __future__ import annotations

import colorsys
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DOCUMENT = ROOT / "remote" / "paths.json"
sys.path.insert(0, str(ROOT / "tool" / "remote"))

from parts import paths  # noqa: E402

# How far each chapter after the first turns, in degrees of hue, and how much
# of its light and of its colour it gives up: the subjects written in black.
TURNS = {
    "economics": [(-5, 0), (3, 0, 0.16), (-1, 0, 0.36)],
    "sport": [(-8, 0), (9, 0)],
    "nature": [(-9, 0), (9, 0), (-14, 0.05)],
    "science": [(-8, 0), (8, 0), (-3, 0.09)],
    "language": [(-8, 0), (8, 0)],
    "technology": [(-7, 0), (7, 0), (-2, 0.1)],
    "food": [(-6, 0), (6, 0)],
    "history": [(-6, 0), (-1, 0.07)],
    "life": [(-7, 0), (7, 0), (-13, 0), (13, 0)],
}
PAPERS = ["#e2ebf4", "#f5e8d3", "#e0ecdb", "#f4e2e7"]
# And those written in white: how far each chapter goes from the one before
# it, for who looks (hundredths of Oklab), and the last from the first.
STEP, WAY = 3.6, 11.5


def deeper(own: str, far: float) -> str:
    """[own] with less light, until it is [far] from what it was."""
    h, s, v = colorsys.rgb_to_hsv(*(int(own[i : i + 2], 16) / 255 for i in (1, 3, 5)))
    low, high = 0.0, 0.6
    for _ in range(24):
        by = (low + high) / 2
        there = colorsys.hsv_to_rgb((h - by / 18) % 1, min(1, s + 0.6 * by), v - v * by)
        worn = "#%02x%02x%02x" % tuple(round(255 * c) for c in there)
        low, high = (by, high) if paths.apart(worn, own) < far else (low, by)
    return worn


def shade(subject: str, chapter: int, of: int) -> str | None:
    """The shade of a subject's chapter, counted from nought, on a path of
    [of]; None for the first, which is the subject's own colour."""
    if chapter == 0:
        return None
    if subject == "thinking":
        return PAPERS[(chapter - 1) % len(PAPERS)]
    own = paths._colours()[subject][0]
    if subject not in TURNS:
        return deeper(own, chapter * min(STEP, WAY / (of - 1)))
    h, s, v = colorsys.rgb_to_hsv(*(int(own[i : i + 2], 16) / 255 for i in (1, 3, 5)))
    turn, dim, pale = (*TURNS[subject][(chapter - 1) % len(TURNS[subject])], 0)[:3]
    there = colorsys.hsv_to_rgb((h + turn / 360) % 1, s - pale, v - dim)
    return "#%02x%02x%02x" % tuple(round(255 * c) for c in there)


def told(text: str) -> str:
    """The document with every chapter's shade, after its title."""
    out = []
    count = {name: len(path["chapters"]) for name, path in json.loads(text)["subjects"].items()}
    subject, chapter, inside = None, -1, False
    for line in text.splitlines(keepends=True):
        if m := re.match(r'  "(\w+)": ', line):
            inside = m[1] == "subjects"
        elif inside and (m := re.match(r'    "(\w+)": \{', line)):
            subject, chapter = m[1], -1
        elif inside and re.match(r'          "shade": ', line):
            continue
        out.append(line)
        if inside and re.match(r'          "id": ', line):
            chapter += 1
        elif inside and re.match(r'          "title": ', line) and (worn := shade(subject, chapter, count[subject])):
            out.append(f'          "shade": "{worn}",\n')
    return "".join(out)


def main() -> None:
    text = DOCUMENT.read_text(encoding="utf-8")
    for subject, path in json.loads(text)["subjects"].items():
        own, ink = paths._colours()[subject]
        of = len(path["chapters"])
        worn = [shade(subject, i, of) or own.lower() for i in range(of)]
        print(f"{subject:12}", " ".join(f"{c} {paths.contrast(c, ink):4.1f} {paths.apart(c, own):4.1f}" for c in worn))
    if "--write" in sys.argv[1:]:
        DOCUMENT.write_text(told(text), encoding="utf-8")


if __name__ == "__main__":
    main()
