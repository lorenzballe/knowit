"""The whole path of every subject (remote/topics.json): its topics, each a
piece of the world it goes through, and the lessons of each.

    {"subjects": {"economics": {
       "whole": {"tall": 6690, "from": 560, "foot": "#0d0f1c",
                 "pictures": ["paths/whole/economics-1-1a2b3c4d.webp", …],
                 "tones": ["#2b3a66", …], "left": [365, …], "right": [456, …]},
       "topics": [
         {"id": "every-choice-costs",
          "title": {"en": "Every choice costs", "it": "Scegliere è rinunciare"},
          "at": [112, 6090],
          "light": {"lit": "#…", "mid": "#…", "deep": "#…", "dark": "#…", "glow": "#…"},
          "lessons": [{"id": "what-scarce-means",
                       "title": {"en": "What scarce means", "it": "Cosa vuol dire scarso"}}, …]}]}}}

A subject here has its path made of topics and lessons, in place of the
chapters of remote/paths.json; one left out keeps those (and so does every one
of them with the switch `path.topics` off).

`whole` is its landscape, from the sun at the top to the first topic at the
foot, on a grid 800 wide and `tall` high: `pictures`, its pieces from the top, a
thousand of the grid each and the last what is left, `tones` the colour each is
told by until it comes, `foot` the colour the page goes on with under it;
`left` and `right` are the road's two edges, every forty from `from` down, which
the words keep clear of. tool/paths/whole.py cuts and writes them.

A topic stands `at` its place on the road. `light` is its world's colours: what
is lit, the middle, the deep, the dark, and the glow its lessons are marked
with. A title is in English and in Italian at least; any other language says it
in English until it has its own.

A lesson is the words of a course's lesson (tool/courses/src/topics/, one file a
topic). One that has none yet opens all the same while `path.drafts` is on, and
says it is being written. Its id is kept by the reader's own progress: never
change one that was published.
"""
from __future__ import annotations

import hashlib
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
PICTURES = ROOT / "web" / "cards"
PICTURE = re.compile(r"^paths/whole/[a-z_]+-[0-9]+-([0-9a-f]{8})\.webp$")
COLOUR = re.compile(r"^#[0-9a-fA-F]{6}$")
ID = re.compile(r"^[a-z0-9][a-z0-9-]{1,60}$")
LIGHT = ("lit", "mid", "deep", "dark", "glow")
GRID = 800
PIECE = 1000
EVERY = 40
MOST_PICTURE = 560_000
#: The longest a topic's name and a lesson's may be: they stand beside the road.
MOST_TITLE = 46
MOST_LESSON = 52


def _whole(v: object) -> bool:
    return isinstance(v, int) and not isinstance(v, bool)


def _title(raw: object, most: int, where: str) -> list[str]:
    if not isinstance(raw, dict) or not {"en", "it"} <= set(raw):
        return [f"{where}: a title by language, English and Italian at least"]
    out = []
    for language, words in raw.items():
        if not isinstance(words, str) or not words.strip() or words != words.strip():
            out.append(f"{where}: {language}: a line of text")
        elif len(words) > most:
            out.append(f"{where}: {language}: {len(words)} characters, more than {most}")
    return out


def _landscape(raw: object, where: str) -> list[str]:
    if not isinstance(raw, dict):
        return [f"{where}: whole: its landscape"]
    out: list[str] = []
    tall = raw.get("tall")
    if not _whole(tall) or not 2000 <= tall <= 16000:
        return [f"{where}: tall: from 2000 to 16000"]
    pieces = -(-tall // PIECE)
    pictures = raw.get("pictures")
    if not isinstance(pictures, list) or len(pictures) != pieces:
        out.append(f"{where}: pictures: {pieces}, one every {PIECE}")
        pictures = []
    for ref in pictures:
        named = PICTURE.match(ref) if isinstance(ref, str) else None
        if named is None:
            out.append(f"{where}: {ref!r} is not a piece's name (tool/paths/whole.py)")
            continue
        path = PICTURES / ref
        if not path.exists():
            out.append(f"{where}: web/cards/{ref} is not there")
            continue
        data = path.read_bytes()
        if hashlib.sha256(data).hexdigest()[:8] != named[1]:
            out.append(f"{where}: web/cards/{ref} is not the picture it is named after")
        if len(data) > MOST_PICTURE:
            out.append(f"{where}: web/cards/{ref}: {len(data)} bytes, more than {MOST_PICTURE}")
    tones = raw.get("tones")
    if not isinstance(tones, list) or len(tones) != pieces or not all(isinstance(t, str) and COLOUR.match(t) for t in tones):
        out.append(f"{where}: tones: a colour for each piece")
    if not (isinstance(raw.get("foot"), str) and COLOUR.match(raw["foot"])):
        out.append(f"{where}: foot: a colour")
    first, left, right = raw.get("from"), raw.get("left"), raw.get("right")
    if not _whole(first) or first % EVERY or not 0 <= first < tall:
        out.append(f"{where}: from: where the road begins, a multiple of {EVERY}")
    elif not (isinstance(left, list) and isinstance(right, list) and len(left) == len(right)):
        out.append(f"{where}: left and right: the road's edges, as many of each")
    elif not all(_whole(a) and _whole(b) and -200 <= a < b <= GRID + 200 for a, b in zip(left, right)):
        out.append(f"{where}: left and right: whole numbers, the left one first")
    elif abs(first + len(left) * EVERY - tall) > EVERY * 2:
        out.append(f"{where}: left and right: every {EVERY} from {first} down to {tall}")
    return out


def check(doc) -> list[str]:
    if doc is None:
        return []
    if not isinstance(doc, dict) or not isinstance(doc.get("subjects"), dict):
        return ["topics.json: an object with subjects"]
    out = [f"topics.json: unknown key {k!r}" for k in sorted(set(doc) - {"_", "subjects"})]
    from . import paths  # its subjects

    for name, raw in doc["subjects"].items():
        where = f"topics.json: {name}"
        if name not in paths._colours() and name != "thinking":
            out.append(f"{where}: not a subject of the app")
            continue
        if not isinstance(raw, dict) or set(raw) != {"whole", "topics"}:
            out.append(f"{where}: a whole and its topics")
            continue
        out.extend(_landscape(raw["whole"], where))
        topics = raw["topics"]
        if not isinstance(topics, list) or not 3 <= len(topics) <= 9:
            out.append(f"{where}: topics: from three to nine")
            continue
        ids: set[str] = set()
        last = None
        for topic in topics:
            at = f"{where}: {topic.get('id') if isinstance(topic, dict) else topic!r}"
            if not isinstance(topic, dict) or set(topic) != {"id", "title", "at", "light", "lessons"}:
                out.append(f"{at}: an id, a title, at, a light and lessons")
                continue
            if not isinstance(topic["id"], str) or not ID.match(topic["id"]) or topic["id"] in ids:
                out.append(f"{at}: id: small letters, digits and dashes, its own")
            ids.add(topic["id"])
            out.extend(_title(topic["title"], MOST_TITLE, at))
            spot = topic["at"]
            if not (isinstance(spot, list) and len(spot) == 2 and all(_whole(v) for v in spot) and 0 < spot[0] < GRID):
                out.append(f"{at}: at: across and down, on the grid")
            elif last is not None and spot[1] >= last - 300:
                out.append(f"{at}: at: higher than the one before it, by three hundred")
            else:
                last = spot[1]
            light = topic["light"]
            if not isinstance(light, dict) or set(light) != set(LIGHT) or not all(isinstance(c, str) and COLOUR.match(c) for c in light.values()):
                out.append(f"{at}: light: {', '.join(LIGHT)}, each a colour")
            lessons = topic["lessons"]
            if not isinstance(lessons, list) or not 2 <= len(lessons) <= 8:
                out.append(f"{at}: lessons: from two to eight")
                continue
            mine: set[str] = set()
            for lesson in lessons:
                if not isinstance(lesson, dict) or not {"id", "title"} <= set(lesson) or set(lesson) - {"id", "title", "minutes", "art"}:
                    out.append(f"{at}: a lesson has an id and a title, and may have minutes and art")
                    continue
                lid = lesson["id"]
                if not isinstance(lid, str) or not ID.match(lid) or lid in mine:
                    out.append(f"{at}: lesson {lid!r}: small letters, digits and dashes, its own")
                mine.add(lid)
                out.extend(_title(lesson["title"], MOST_LESSON, f"{at}: {lid}"))
                if "minutes" in lesson and not (_whole(lesson["minutes"]) and 1 <= lesson["minutes"] <= 30):
                    out.append(f"{at}: {lid}: minutes: from 1 to 30")
                if "art" in lesson and not (isinstance(lesson["art"], str) and re.match(r"^(courses|paths)/[a-z0-9/_-]+\.webp$", lesson["art"]) and (PICTURES / lesson["art"]).exists()):
                    out.append(f"{at}: {lid}: art: a picture published under web/cards/")
    return out
