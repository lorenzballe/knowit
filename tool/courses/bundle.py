#!/usr/bin/env python3
"""Turns the courses into what the app and the server read.

    python3 tool/courses/bundle.py           # check, then write every copy
    python3 tool/courses/bundle.py --check   # fail if a course is wrong or a copy stale

A course is one JSON file in `tool/courses/src/`, named by its id
(`tool/courses/src/<id>.json`); docs/COURSES.md says how to write one. Every
course is checked here first (`check_course`), then the questions of all of
them together (`check_answers`), and nothing is written while any of them
fails.

The courses travel the remote document's road (tool/remote/bundle.py): one
document, written from the same bytes to

* `web/courses/courses.json`, which the deploy copies to the site
  (astutetheapp.com/courses/courses.json), beside `web/courses/version.json`
  naming it: every phone asks the note, and downloads the document only when
  it names one the phone does not hold (lib/courses/course_catalog.dart);
* `lib/data/embedded_courses.dart`, the copy built into the app, so a phone
  that has never been online has the courses the build shipped with;
* `functions/data/courses.json`, the copy the functions are deployed with:
  the server reads a lesson aloud only from its own copy, never from words a
  phone sends, and asks the site's note too (functions/src/voice.ts), so a
  course published after the deploy is read aloud as well.

A document is named by the hash of what it holds, so the same courses are
the same document, and a check needs no clock. A course with `"draft": true`
is checked but left out: it can be written in the repository, and reviewed,
long before it is published.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(ROOT / "tool" / "cards"))

SOURCES = HERE / "src"
PUBLISHED = ROOT / "web" / "courses" / "courses.json"
VERSION = ROOT / "web" / "courses" / "version.json"
EMBEDDED = ROOT / "lib" / "data" / "embedded_courses.dart"
SERVER = ROOT / "functions" / "data" / "courses.json"
SUBJECTS_DART = ROOT / "lib" / "screens" / "mix_screen.dart"

SCHEMA = 1

COURSE_ID = re.compile(r"^[a-z0-9][a-z0-9-]{1,60}$")
LESSON_ID = re.compile(r"^[a-z0-9][a-z0-9-]{1,120}$")
KINDS = ("read", "listen", "watch")

#: What the voice reads at most in one clip (MOST_CLIP in functions/src/voice.ts):
#: a lesson whose title and paragraphs are longer would be cut short.
MOST_SCRIPT = 9000

#: Words that only a stand-in says: a course that still has them is not ready.
PLACEHOLDER = re.compile(
    r"lorem ipsum|sample lesson|real text will be written|placeholder|\bTODO\b|\bTBD\b|\bXXX\b",
    re.IGNORECASE,
)

COURSE_KEYS = {
    "id", "subject", "title", "line", "themes", "order", "draft", "parts", "end",
    "front", "head", "cover", "flat", "color",
}
PART_KEYS = {"title", "lessons"}
LESSON_KEYS = {"id", "title", "hook", "kind", "minutes", "paragraphs", "sources", "heads", "ask", "rule", "art", "stops"}
ASK_KEYS = {"after", "q", "options", "answer", "why"}

#: The largest a lesson's scene may be, in characters of SVG.
MOST_ART = 36000
SOURCE_KEYS = {"title", "url"}

#: The longest line that stands under a lesson's name on the card before it.
MOST_HOOK = 90

#: How many questions there must be before their answers are weighed
#: together: fewer say nothing of a habit.
LEAST_ASKS = 8

#: What can stand between a lesson's paragraphs (lib/courses/lesson_stops.dart):
#: what each kind must have, and what it may.
STOPS = {
    "ask": ({"q", "options", "answer", "why"}, set()),
    "guess": ({"q", "min", "max", "answer", "why"}, {"step", "unit"}),
    "art": ({"art"}, {"shape", "line"}),
    "figure": ({"big", "line"}, set()),
    "quote": ({"text"}, {"by"}),
    "card": ({"card"}, set()),
}
#: Where a picture named by its path is published (web/cards/courses/). It is
#: named by its own bytes, so a changed one has another name and no phone goes
#: on showing the old one (tool/courses/pictures.py puts them there).
PICTURES = ROOT / "web" / "cards"
PICTURE = re.compile(r"^courses/[a-z0-9-]+-([0-9a-f]{8})\.webp$")
MOST_PICTURE = 400_000
#: A lesson's scene, its width to its height: the head of its page is 390 by 430.
SCENE_SHAPE = (0.86, 0.95)

#: The picture a course's cover is printed with, and the one of its own page.
COVER = re.compile(r"^courses/covers/[a-z0-9-]+-([0-9a-f]{8})\.webp$")
#: Their width to their height, the least and the most: one of another shape
#: would be cut where its drawing is (lib/courses/cover_print.dart).
COVER_SHAPE = {"front": (0.64, 0.70), "head": (0.92, 1.0)}
LEAST_ACROSS = 700  # Pixels: the app shows every one of them as wide as the phone.
CARDS = ROOT / "tool" / "cards" / "bank"


def subjects() -> list[str]:
    """The subjects the app has, in its own order (kMixSubjects)."""
    text = SUBJECTS_DART.read_text(encoding="utf-8")
    return re.findall(r"MixSubject\('([a-z_]+)'", text)


def themes() -> set[str]:
    """Every theme a mini-course can be about (the genres' ids)."""
    try:
        import genres  # tool/cards/genres.py

        return set(genres.genres_by_id())
    except Exception:  # noqa: BLE001 - no genres to hand: any id is taken
        return set()


def _text(value: object) -> bool:
    return isinstance(value, str) and value.strip() != "" and value == value.strip()


def check_course(doc: object, name: str, known_subjects: list[str], known_themes: set[str]) -> list[str]:
    """Everything wrong with one course file, as lines to print."""
    out: list[str] = []

    def bad(msg: str) -> None:
        out.append(f"{name}: {msg}")

    if not isinstance(doc, dict):
        return [f"{name}: a course is a JSON object"]
    for key in sorted(set(doc) - COURSE_KEYS):
        bad(f"unknown key {key!r} (a course has {', '.join(sorted(COURSE_KEYS))})")
    cid = doc.get("id")
    if not isinstance(cid, str) or not COURSE_ID.match(cid):
        bad("id: lowercase letters, digits and dashes, like economics-how-money-works")
    elif cid != name:
        bad(f"id {cid!r} is not the file's name ({name}.json)")
    if doc.get("subject") not in known_subjects:
        bad(f"subject {doc.get('subject')!r} is not one of {', '.join(known_subjects)}")
    for key in ("title", "line"):
        if not _text(doc.get(key)):
            bad(f"{key}: a line of text, no spaces at either end")
    th = doc.get("themes", [])
    if not isinstance(th, list) or not all(isinstance(t, str) for t in th):
        bad("themes: a list of mini-course themes (genre ids, like economics.money_and_banks)")
    elif known_themes:
        for t in th:
            if t not in known_themes:
                bad(f"themes: {t!r} is not a theme the cards have")
    if "order" in doc and (not isinstance(doc["order"], int) or isinstance(doc["order"], bool)):
        bad("order: a whole number")
    if "draft" in doc and not isinstance(doc["draft"], bool):
        bad("draft: true or false")
    if "end" in doc and not _text(doc["end"]):
        bad("end: what the reader can do now, in a line")
    if "cover" in doc:
        out.extend(f"{name}: {m}" for m in check_art(doc["cover"], "cover"))
    for key in COVER_SHAPE:
        if key in doc:
            out.extend(f"{name}: {m}" for m in check_cover(doc[key], key))
    if "head" in doc and "front" not in doc:
        bad("head: a course's page is printed only where its cover is: give it a front")
    if "flat" in doc and not isinstance(doc["flat"], bool):
        bad("flat: true or false")
    if "color" in doc and not (isinstance(doc["color"], str) and re.match(r"^#[0-9A-Fa-f]{6}$", doc["color"])):
        bad("color: like #3A0CA3")
    parts = doc.get("parts")
    if not isinstance(parts, list) or not parts:
        bad("parts: at least one part")
        return out
    for pi, part in enumerate(parts, 1):
        where = f"part {pi}"
        if not isinstance(part, dict):
            bad(f"{where}: a part is an object with a title and lessons")
            continue
        for key in sorted(set(part) - PART_KEYS):
            bad(f"{where}: unknown key {key!r}")
        if not _text(part.get("title")):
            bad(f"{where}: title")
        lessons = part.get("lessons")
        if not isinstance(lessons, list) or not lessons:
            bad(f"{where}: at least one lesson")
            continue
        for li, lesson in enumerate(lessons, 1):
            first = pi == 1 and li == 1
            out.extend(f"{name}: {where}, lesson {li}: {m}" for m in check_lesson(lesson, first))
    return out


def only_asks(lesson: dict) -> bool:
    """Whether a lesson only asks about the ones before it: a paragraph, then
    its questions (`Lesson.check`, lib/courses/courses.dart)."""
    paras, stops = lesson.get("paragraphs"), lesson.get("stops")
    if not isinstance(paras, list) or len(paras) != 1 or not isinstance(stops, list):
        return False
    asks = [s for s in stops if isinstance(s, dict) and s.get("kind") == "ask"]
    return len(asks) + ("ask" in lesson) > 1


def check_lesson(lesson: object, first: bool = True) -> list[str]:
    """Everything wrong with one lesson; [first] when none comes before it."""
    out: list[str] = []
    if not isinstance(lesson, dict):
        return ["a lesson is an object"]
    for key in sorted(set(lesson) - LESSON_KEYS):
        out.append(f"unknown key {key!r} (a lesson has {', '.join(sorted(LESSON_KEYS))})")
    lid = lesson.get("id")
    if not isinstance(lid, str) or not LESSON_ID.match(lid):
        out.append("id: lowercase letters, digits and dashes, never changed once published")
    if not _text(lesson.get("title")):
        out.append("title")
    if lesson.get("kind") not in KINDS:
        out.append(f"kind: one of {', '.join(KINDS)}")
    minutes = lesson.get("minutes")
    if not isinstance(minutes, int) or isinstance(minutes, bool) or not 1 <= minutes <= 60:
        out.append("minutes: a whole number from 1 to 60")
    paras = lesson.get("paragraphs")
    if not isinstance(paras, list) or not paras or not all(_text(p) for p in paras):
        out.append("paragraphs: a list of paragraphs, none empty")
        paras = []
    sources = lesson.get("sources")
    if sources is None and only_asks(lesson) and not first:
        pass  # What it asks about, the lessons before it have sourced.
    elif not isinstance(sources, list) or not sources:
        out.append("sources: at least one, where what the lesson says can be checked")
    else:
        for si, s in enumerate(sources, 1):
            if not isinstance(s, dict) or not _text(s.get("title")):
                out.append(f"source {si}: an object with a title (and a url)")
                continue
            for key in sorted(set(s) - SOURCE_KEYS):
                out.append(f"source {si}: unknown key {key!r}")
            url = s.get("url")
            if url is not None and (not isinstance(url, str) or not url.startswith("https://")):
                out.append(f"source {si}: url starts with https://")
    out.extend(check_page(lesson, len(paras)))
    title = lesson.get("title") if isinstance(lesson.get("title"), str) else ""
    script = "\n\n".join([title, *[p for p in paras if isinstance(p, str)]])
    if len(script) > MOST_SCRIPT:
        out.append(f"{len(script)} characters, more than the voice reads in one go ({MOST_SCRIPT}): split it")
    if PLACEHOLDER.search(script):
        out.append("still has stand-in words (sample, placeholder, TODO): write the real lesson")
    return out


def check_page(lesson: dict, paras: int) -> list[str]:
    """What a lesson's page has beside its words: headings, a question, the
    rule it leaves and its scene."""
    out: list[str] = []
    heads = lesson.get("heads", {})
    if not isinstance(heads, dict) or not all(_text(v) for v in heads.values()):
        out.append("heads: headings by the paragraph each stands over, like {\"2\": \"Why it works\"}")
    elif not all(k.isdigit() and 0 < int(k) < paras for k in heads):
        out.append("heads: each is over a paragraph there is, and not over the first")
    if "rule" in lesson and not _text(lesson["rule"]):
        out.append("rule: a line")
    if "hook" in lesson:
        hook = lesson["hook"]
        if not _text(hook) or "\n" in hook:
            out.append("hook: a line")
        elif len(hook) > MOST_HOOK:
            out.append(f"hook: {len(hook)} characters, more than {MOST_HOOK}")
    if (ask := lesson.get("ask")) is not None:
        if not isinstance(ask, dict) or set(ask) != ASK_KEYS:
            out.append(f"ask: an object with {', '.join(sorted(ASK_KEYS))}")
        else:
            out.extend(check_ask(ask, "ask"))
            if not isinstance(ask["after"], int) or not 1 <= ask["after"] <= paras:
                out.append("ask: after is how many paragraphs stand before it")
    if "art" in lesson:
        out.extend(check_art(lesson["art"], "art", SCENE_SHAPE))
    stops = lesson.get("stops", [])
    if not isinstance(stops, list):
        return out + ["stops: a list"]
    for si, stop in enumerate(stops, 1):
        out.extend(check_stop(stop, f"stop {si}", paras))
    return out


def check_ask(ask: dict, where: str) -> list[str]:
    out: list[str] = []
    options = ask["options"]
    if not isinstance(options, list) or not 2 <= len(options) <= 4 or not all(_text(o) for o in options):
        out.append(f"{where}: two to four options")
    elif not _whole(ask["answer"]) or not 0 <= ask["answer"] < len(options):
        out.append(f"{where}: answer is the right option's place, from 0")
    if not _text(ask["q"]) or not _text(ask["why"]):
        out.append(f"{where}: q and why are lines of text")
    return out


def _whole(value: object) -> bool:
    return isinstance(value, int) and not isinstance(value, bool)


def check_art(art: object, where: str, shape: tuple[float, float] | None = None) -> list[str]:
    """A drawing: an SVG as text, or the path of a picture published with
    the cards."""
    if isinstance(art, str) and art.startswith("courses/"):
        named = PICTURE.match(art)
        if named is None:
            return [f"{where}: a picture, courses/<name>-<the first 8 of its SHA-256>.webp (tool/courses/pictures.py names it)"]
        return check_picture(art, where, named[1], shape)
    if not isinstance(art, str) or not art.startswith("<svg ") or not art.endswith("</svg>"):
        return [f"{where}: an SVG, as text, or a picture, courses/<name>.webp"]
    if len(art) > MOST_ART:
        return [f"{where}: {len(art)} characters, more than {MOST_ART}"]
    if re.search(r"<script|<image|<foreignObject|href|url\((?!#[a-z0-9]+\))|'{3}", art):
        return [f"{where}: plain shapes only"]
    return []


def webp_size(data: bytes) -> tuple[int, int] | None:
    """How wide and tall a WebP is, in pixels, from its first bytes."""
    if len(data) < 30 or data[:4] != b"RIFF" or data[8:12] != b"WEBP":
        return None
    kind = data[12:16]
    if kind == b"VP8 " and data[23:26] == b"\x9d\x01\x2a":
        return (int.from_bytes(data[26:28], "little") & 0x3FFF, int.from_bytes(data[28:30], "little") & 0x3FFF)
    if kind == b"VP8L" and data[20] == 0x2F:
        bits = int.from_bytes(data[21:25], "little")
        return ((bits & 0x3FFF) + 1, (bits >> 14 & 0x3FFF) + 1)
    if kind == b"VP8X":
        return (int.from_bytes(data[24:27], "little") + 1, int.from_bytes(data[27:30], "little") + 1)
    return None


def check_picture(ref: str, where: str, name: str, shape: tuple[float, float] | None) -> list[str]:
    """A published picture: there, the one its [name] says, no heavier and no
    smaller than a phone wants, and of its [shape] (the least and the most)."""
    path = PICTURES / ref
    if not path.exists():
        return [f"{where}: web/cards/{ref} is not there"]
    data = path.read_bytes()
    out: list[str] = []
    if hashlib.sha256(data).hexdigest()[:8] != name:
        out.append(f"{where}: web/cards/{ref} is not the picture it is named after: a changed one takes a new name (tool/courses/pictures.py)")
    if len(data) > MOST_PICTURE:
        out.append(f"{where}: web/cards/{ref} is larger than {MOST_PICTURE} bytes")
    size = webp_size(data)
    if size is None:
        return out + [f"{where}: web/cards/{ref} is not a WebP"]
    if shape and not shape[0] <= size[0] / size[1] <= shape[1]:
        out.append(f"{where}: {size[0]} by {size[1]}: its width to its height is from {shape[0]} to {shape[1]}")
    if size[0] < LEAST_ACROSS:
        out.append(f"{where}: {size[0]} pixels across, fewer than {LEAST_ACROSS}")
    return out


def check_cover(ref: object, where: str) -> list[str]:
    """The picture of a course's cover (`front`) or page (`head`)."""
    named = COVER.match(ref) if isinstance(ref, str) else None
    if named is None:
        return [f"{where}: a picture, courses/covers/<name>-<the first 8 of its SHA-256>.webp (tool/courses/pictures.py names it)"]
    return check_picture(ref, where, named[1], COVER_SHAPE[where])


def check_stop(stop: object, where: str, paras: int) -> list[str]:
    if not isinstance(stop, dict) or stop.get("kind") not in STOPS:
        return [f"{where}: an object whose kind is one of {', '.join(STOPS)}"]
    kind = stop["kind"]
    must, may = STOPS[kind]
    given = set(stop) - {"kind", "after"}
    if must - given or given - must - may:
        return [f"{where} ({kind}): it has {', '.join(sorted(must))}" + (f", and may have {', '.join(sorted(may))}" if may else "")]
    out: list[str] = []
    if not _whole(stop.get("after")) or not 0 <= stop["after"] <= paras:
        out.append(f"{where}: after is how many paragraphs stand before it, from 0 to {paras}")
    if kind == "ask":
        out.extend(check_ask(stop, where))
    elif kind == "guess":
        if not _text(stop["q"]) or not _text(stop["why"]):
            out.append(f"{where}: q and why are lines of text")
        numbers = [stop["min"], stop["answer"], stop["max"], stop.get("step", 1)]
        if not all(_whole(n) for n in numbers):
            out.append(f"{where}: min, max, answer and step are whole numbers")
        elif not (stop["min"] < stop["max"] and stop["min"] <= stop["answer"] <= stop["max"] and numbers[3] >= 1):
            out.append(f"{where}: the answer is between min and max")
        elif (stop["answer"] - stop["min"]) % numbers[3]:
            out.append(f"{where}: a step that lands on the answer")
        elif right_untouched(stop["min"], stop["max"], numbers[3], stop["answer"]):
            out.append(f"{where}: the line starts half way, where the answer is already right: move min or max")
        if "unit" in stop and (not _text(stop["unit"]) or "{n}" not in stop["unit"]):
            out.append(f"{where}: unit says where the number goes, like €{{n}}")
    elif kind == "art":
        shape = stop.get("shape", 1)
        if not isinstance(shape, (int, float)) or isinstance(shape, bool) or not 0.4 <= shape <= 4:
            out.append(f"{where}: shape is its width to its height, from 0.4 to 4")
            shape = None
        out.extend(check_art(stop["art"], where, shape and (round(shape * 0.98, 3), round(shape * 1.02, 3))))
        if "line" in stop and not _text(stop["line"]):
            out.append(f"{where}: line")
    elif kind == "card":
        card = stop["card"]
        found = list(CARDS.glob(f"*/{card}.json")) if isinstance(card, str) and re.match(r"^[a-z0-9_-]+$", card) else []
        if not found:
            out.append(f"{where}: there is no card {card!r}")
        elif json.loads(found[0].read_text(encoding="utf-8")).get("disabled"):
            out.append(f"{where}: card {card!r} is retired")
    else:
        for key in sorted(given):
            if not _text(stop[key]):
                out.append(f"{where}: {key} is a line of text")
    return out


def right_untouched(least: int, most: int, step: int, answer: int) -> bool:
    """Whether a number to guess is right before the reader has moved it: the
    line starts half way, and within a tenth of its length counts as right
    (GuessStop, lib/courses/lesson_stops.dart)."""
    start = least + (most - least + step) // (2 * step) * step
    return abs(start - answer) * 10 <= most - least


def questions(course: dict) -> list[dict]:
    """Every question a course asks, half way and between its paragraphs."""
    out: list[dict] = []
    for part in course["parts"]:
        for lesson in part["lessons"]:
            if "ask" in lesson:
                out.append(lesson["ask"])
            out.extend(s for s in lesson.get("stops", []) if s["kind"] == "ask")
    return out


def check_answers(courses: list[dict]) -> list[str]:
    """What gives the right answers away without reading: most of them in the
    same place, or most of them the longest option."""
    asks = [a for c in courses for a in questions(c)]
    if len(asks) < LEAST_ASKS:
        return []
    out: list[str] = []
    places = [a["answer"] for a in asks]
    for place in sorted(set(places)):
        if places.count(place) * 2 > len(asks):
            out.append(
                f"questions: the right answer is option {place + 1} in {places.count(place)} of {len(asks)}, "
                "more than half: move some"
            )
    longest = 0
    for a in asks:
        sizes = [len(o) for o in a["options"]]
        right = sizes.pop(a["answer"])
        longest += right > max(sizes)
    if longest * 2 > len(asks):
        out.append(
            f"questions: the right answer is the longest in {longest} of {len(asks)}, "
            "more than half: shorten some"
        )
    return out


def load() -> tuple[list[dict], list[str]]:
    """Every course file, checked: the courses to publish, in the app's
    order, and what is wrong."""
    known_subjects = subjects()
    known_themes = themes()
    problems: list[str] = []
    courses: list[dict] = []
    lesson_ids: dict[str, str] = {}
    for path in sorted(SOURCES.glob("*.json")) if SOURCES.exists() else []:
        try:
            doc = json.loads(path.read_text(encoding="utf-8"))
        except json.JSONDecodeError as e:
            problems.append(f"{path.stem}: not JSON ({e})")
            continue
        found = check_course(doc, path.stem, known_subjects, known_themes)
        problems.extend(found)
        if found:
            continue
        for part in doc["parts"]:
            for lesson in part["lessons"]:
                other = lesson_ids.get(lesson["id"])
                if other:
                    problems.append(f"{path.stem}: lesson id {lesson['id']!r} is already {other}'s")
                lesson_ids[lesson["id"]] = path.stem
        if not doc.get("draft"):
            courses.append(doc)
    if not problems:
        problems.extend(check_answers(courses))
    courses.sort(key=lambda c: (known_subjects.index(c["subject"]), c.get("order", 0), c["id"]))
    return [published(c) for c in courses], problems


def published(c: dict) -> dict:
    """A course as the app and the server read it."""
    return {
        "id": c["id"],
        "subject": c["subject"],
        "title": c["title"],
        "line": c["line"],
        **{k: c[k] for k in ("end", "front", "head", "cover", "flat", "color") if k in c},
        "themes": list(c.get("themes", [])),
        "parts": [
            {
                "title": p["title"],
                "lessons": [
                    {
                        "id": l["id"],
                        "title": l["title"],
                        "kind": l["kind"],
                        "minutes": l["minutes"],
                        "paragraphs": list(l["paragraphs"]),
                        "sources": [
                            {k: s[k] for k in ("title", "url") if k in s} for s in l.get("sources", [])
                        ],
                        **{k: l[k] for k in ("hook", "heads", "ask", "rule", "art", "stops") if k in l},
                    }
                    for l in p["lessons"]
                ],
            }
            for p in c["parts"]
        ],
    }


def build(courses: list[dict]) -> dict:
    body = {"schema": SCHEMA, "courses": courses}
    canonical = json.dumps(body, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    digest = hashlib.sha256(canonical.encode("utf-8")).hexdigest()[:16]
    return {"schema": SCHEMA, "hash": digest, "courses": courses}


def version_note(doc: dict) -> str:
    return json.dumps({"schema": doc["schema"], "hash": doc["hash"]}) + "\n"


def render_dart(text: str) -> str:
    return (
        "// GENERATED by tool/courses/bundle.py from tool/courses/src/. Do not\n"
        "// edit: change the courses and run the bundler. CI checks this is current.\n"
        "\n"
        "/// The courses the app ships with, as the JSON the site also serves.\n"
        "/// Parsed once, by CourseCatalog.embedded.\n"
        "const String kEmbeddedCourses = r'''\n" + text + "''';\n"
    )


def read_embedded() -> str | None:
    if not EMBEDDED.exists():
        return None
    text = EMBEDDED.read_text(encoding="utf-8")
    start, end = text.find("r'''\n"), text.rfind("''';")
    if start < 0 or end < 0:
        return None
    return text[start + 5:end]


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true", help="only report whether the copies are current")
    args = ap.parse_args(argv)

    courses, problems = load()
    if problems:
        for p in problems:
            print(p)
        print("the courses do not pass; nothing written")
        return 1

    doc = build(courses)
    text = json.dumps(doc, ensure_ascii=False, indent=1) + "\n"
    if "'''" in text:
        print("a course holds ''' somewhere, which the Dart copy cannot carry")
        return 1

    copies = {
        "lib/data/embedded_courses.dart": read_embedded() == text,
        "web/courses/courses.json": PUBLISHED.exists() and PUBLISHED.read_text(encoding="utf-8") == text,
        "web/courses/version.json": VERSION.exists() and VERSION.read_text(encoding="utf-8") == version_note(doc),
        "functions/data/courses.json": SERVER.exists() and SERVER.read_text(encoding="utf-8") == text,
    }
    lessons = sum(len(p["lessons"]) for c in courses for p in c["parts"])
    said = f"courses {doc['hash']} ({len(courses)} courses, {lessons} lessons)"
    if all(copies.values()):
        print(f"{said}: every copy current")
        return 0
    if args.check:
        print("stale: " + " ".join(k for k, ok in copies.items() if not ok))
        print("run python3 tool/courses/bundle.py")
        return 1
    for path in (EMBEDDED, PUBLISHED, SERVER):
        path.parent.mkdir(parents=True, exist_ok=True)
    EMBEDDED.write_text(render_dart(text), encoding="utf-8")
    PUBLISHED.write_text(text, encoding="utf-8")
    VERSION.write_text(version_note(doc), encoding="utf-8")
    SERVER.write_text(text, encoding="utf-8")
    print(f"wrote {said}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
