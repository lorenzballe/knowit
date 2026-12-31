"""The paths (remote/paths.json): one for every subject and one for every
skill, a chapter at a time.

    {"subjects": {"economics": {
       "art": "paths/economics-1a2b3c4d.webp",
       "tone": ["#241006", "#6b3a0f", "#d9972b", "#5f9440", "#17502f", "#0b2a20"],
       "line": {"en": "See through prices, money and the news.", "it": "…"},
       "chapters": [
         {"id": "prices", "title": {"en": "Never overpay", "it": "…"},
          "steps": ["pricing_tricks", "everyday_costs/2", "course:economics-price-tricks"],
          "books": ["nudge"]}]}},
     "skills": {"money": {"chapters": [
         {"id": "prices", "title": {"en": "Never overpay"}, "steps": ["economics.pricing_tricks"]}]}}}

A chapter of a subject may say its `shade`, `"#ffd100"`: the colour its cards
wear in place of the subject's own. It is a shade of it, which its ink reads on
(tool/paths/shades.py writes them all).

`sign` is what a path, or a chapter of it, goes by: a thing of its own, lit
from above, in a picture that is only light (`signs/<name>-<8 of its
SHA-256>.webp`; tool/paths/signs/ makes them and names them). The app gives it
the path's colour and stands it at the head of the chapter's page. A chapter
without one goes by its path's.

`walk` is what a chapter is walked by on the builds that can tell a step
(remote/steps.json, `story`): the same kinds of step as `steps`, which the
builds before them go on reading, and which this one falls back on where it
can take none of `walk`. What is in `steps` and not in `walk` goes in "Go
deeper" by itself. `beside` is the courses that go with a chapter, for who
likes, each after one of its steps: they leave its line to the side.

    "sign": "signs/economics-prices-1a2b3c4d.webp",
    "walk": ["step:prices-first-number", "step:prices-tricks-told"],
    "beside": [{"course": "economics-price-tricks", "after": 2}]

A step is ten cards of a theme (`pricing_tricks`, the theme's first ten;
`pricing_tricks/2`, the ten after them; in a skill the theme comes with its
subject, `economics.pricing_tricks`), a course (`course:<id>`), something to
read or to do with the hands (`step:<name>`, written in remote/steps.json,
parts/steps.py), or cards named one by one with a title of their own:

    {"id": "spot-a-lie", "title": {"en": "Can you spot a lie?"}, "cards": ["thinking-airport-tells", …]}

The first step of every path is one of these: it is read whole on the free
plan, and holds the best of its subject. Its cards come last in the themes'
own tens on that path.

The app (lib/paths/) passes over what it cannot find, and what a path does
not name goes in "Go deeper", after its last chapter, by itself. A subject
or a skill left out has the path the build makes of its themes.

`art` is the path's picture, a road going up to its own sun: 800 by 1300 or
near it, named after its bytes (tool/paths/pictures.py puts it there and names
it). `tone` is its colours, six from its top to its foot, which the app shows
until the picture is there; the same tool reads them. `road`, over the paths, is where the road is in every one of them, from
the foot of the picture up: its middle, how far down, half its width, each a
share of the picture. The app sets the chapters on it. A path without a
picture, or a document without a road, is shown in words.

    "road": [[0.43, 0.99, 0.1], …, [0.48, 0.42, 0.02]]

`find` is what else Explore's search finds them by: the words people type, by
language, under the path (`space`, `skill.persuade`), the chapter
(`skill.money/mo-invest`), the theme (`psychology.sleep_and_dreams`) or the
course (`course:body-sleep`) they lead to:

    "find": {"skill.persuade": {"en": ["negotiate", "sales"], "it": ["negoziare"]}}

A reader is answered by the words of their language and by the English ones:
a "chef" is a cook in English and the boss in German.

`small` is what a search passes over, by language: the words people wrap a
thing in when they ask for help with it ("get *better* at chess"). Typed
alone, or with nothing else, they are looked for like any other. Where a
script sets no space between the words, they are taken out of what was typed.

    "small": {"en": ["better", "learn"], "it": ["meglio", "imparare"]}

`first` is what a step of ten opens on, by the step (`science.chemistry_at_home`,
`science.chemistry_at_home/2`): up to ten of the theme's own cards, in order.
The first two are what the free plan reads of a step, so they are the ones to
choose by hand. After them, and in a step not named here, the app takes the
cards judged good, then the ones that ask or are drawn, and goes from easy to
hard (`partsOf`, lib/explore/blocks/core/paths_block.dart).

    "first": {"science.chemistry_at_home": ["science-cleaning-1", "science-cleaning-2"]}
"""
from __future__ import annotations

import importlib.util
import json
import math
import re
import sys
from collections import Counter
from functools import lru_cache

from parts import kit
from parts.explore import bank, subjects
from parts.messages import books, courses
from parts.steps import names as acts

COLOUR = re.compile(r"#[0-9a-f]{6}\Z")
THEME = re.compile(r"([a-z0-9_]+\.[a-z0-9_]+)(?:/([1-3]))?\Z")
SKILLS = kit.ROOT / "lib" / "data" / "skills.dart"

# As lib/explore/blocks/core/paths_block.dart counts them.
STEP = 10
PARTS = 3

# The most steps a chapter has: its sheet shows them all on one screen
# (lib/paths/path_chapter.dart).
CHAPTER = 9

# On its own page (lib/paths/chapter_page.dart) it may have more.
WALK = 12

LINE, TITLE, NAME = 90, 60, 60

# A sign: its name, its width to its height, and its longer side at the least.
SIGN = re.compile(r"signs/[a-z0-9-]+-([0-9a-f]{8})\.webp\Z")
SIGN_SHAPE = (0.4, 2.2)
SIGN_SIDE = 640

# A path's picture: its name, and its width to its height, the least and the
# most (lib/paths/path_road.dart sets the chapters on what is drawn in it).
ART = re.compile(r"paths/[a-z0-9-]+-([0-9a-f]{8})\.webp\Z")
ART_SHAPE = (0.60, 0.63)
# The points a road is told by.
ROAD = 8

# A subject as the cards' kit has it: `art: ['Art', '#FF00A8', '#ffffff', …`.
SUBJECT = re.compile(r"^    (\w+): \['[^']+', '(#[0-9A-Fa-f]{6})', '(#[0-9A-Fa-f]{6})',", re.M)
# A chapter's shade: the least its ink stands off it, which is what the palest
# subject written in white has, and how far from its subject's colour it may go.
READS = 3.3
KIN = 12

# The words a search passes over, for one language.
SMALL = 120


@lru_cache(maxsize=1)
def _pictures():
    """How the courses' own checker looks at a published picture
    (tool/courses/bundle.py). By its path: `bundle` is this folder's name for
    another, and what that one adds to the search path is taken out again."""
    before = list(sys.path)
    spec = importlib.util.spec_from_file_location("courses_bundle", kit.ROOT / "tool" / "courses" / "bundle.py")
    module = importlib.util.module_from_spec(spec)
    try:
        spec.loader.exec_module(module)
    finally:
        sys.path[:] = before
    return module


@lru_cache(maxsize=1)
def skills() -> tuple[str, ...]:
    text = SKILLS.read_text(encoding="utf-8")
    body = text[text.index("enum Skill"):]
    return tuple(re.findall(r"\n  ([a-z]+)\(", body))


@lru_cache(maxsize=1)
def _ideas() -> set[str]:
    """The cards that are a book's ideas, read in the book and not in a path."""
    return {json.loads(p.read_text(encoding="utf-8")).get("id")
            for p in (kit.ROOT / "tool" / "cards" / "bank").glob("*/*.json")
            if '"book":' in p.read_text(encoding="utf-8")}


@lru_cache(maxsize=1)
def themes() -> dict[str, int]:
    """How many steps of ten each theme has, by its id: "economics.pricing_tricks"."""
    count = Counter(c["genre"] for i, c in bank().items()
                    if c.get("genre") and not c["disabled"] and not c["place"] and i not in _ideas())
    return {k: min(n // STEP, PARTS) for k, n in count.items()}


def _step(step, where: str, subject: str | None) -> tuple[list[str], str | None]:
    """The problems of one step, and the name it is counted by."""
    if isinstance(step, dict):
        if set(step) != {"id", "title", "cards"} or not kit.is_id(step.get("id")):
            return [f"{where}: is {{\"id\", \"title\", \"cards\"}}"], None
        out = kit.words(step["title"], f"{where}.title", NAME)
        cards = step["cards"]
        if not isinstance(cards, list) or not 3 <= len(cards) <= 20:
            return out + [f"{where}.cards: is a list of 3 to 20 cards"], step["id"]
        for c in cards:
            known = bank().get(c) if isinstance(c, str) else None
            if known is None:
                out.append(f"{where}.cards: {c!r} is not in tool/cards/bank/")
            elif known["disabled"]:
                out.append(f"{where}.cards: {c} is retired")
        if len(set(map(str, cards))) != len(cards):
            out.append(f"{where}.cards: names one twice")
        return out, step["id"]
    if not isinstance(step, str):
        return [f"{where}: is a theme, a course, a step of remote/steps.json or named cards"], None
    if step.startswith("course:"):
        known = step[7:] in courses()
        return ([] if known else [f"{where}: {step[7:]!r} is no course (tool/courses/src/)"]), step
    if step.startswith("step:"):
        return ([] if step[5:] in acts() else [f"{where}: {step[5:]!r} is no step (remote/steps.json)"]), step
    # A subject's path names its own themes short: `pricing_tricks`.
    m = THEME.match(step if subject is None or "." in step else f"{subject}.{step}")
    if not m or m[1] not in themes():
        return [f"{where}: {step!r} is no theme with cards (lib/data/genres.dart)"], None
    part, has = int(m[2] or 1), themes()[m[1]]
    if part > has:
        return [f"{where}: {step!r}: the theme has cards for {has} step(s) of ten"], None
    return [], f"{m[1]}/{part}"


def _art(ref, where: str) -> list[str]:
    named = ART.match(ref) if isinstance(ref, str) else None
    if named is None:
        return [f"{where}: a picture, paths/<name>-<the first 8 of its SHA-256>.webp (tool/paths/pictures.py names it)"]
    return _pictures().check_picture(ref, where, named[1], ART_SHAPE)


def _sign(ref, where: str) -> list[str]:
    named = SIGN.match(ref) if isinstance(ref, str) else None
    if named is None:
        return [f"{where}: a sign, signs/<name>-<the first 8 of its SHA-256>.webp (tool/paths/signs/make.py names it)"]
    return picture(ref, where, named[1], SIGN_SHAPE, SIGN_SIDE)


def picture(ref: str, where: str, name: str, shape: tuple[float, float], side: int) -> list[str]:
    """A picture that is only light: as any other, but for how small it may be
    across, since what is in it is cut to its edges."""
    path = kit.ROOT / "web" / "cards" / ref
    if not path.exists():
        return [f"{where}: web/cards/{ref} is not there"]
    size = _pictures().webp_size(path.read_bytes())
    out = [p for p in _pictures().check_picture(ref, where, name, shape) if "pixels across" not in p]
    if size and max(size) < side:
        out.append(f"{where}: {size[0]} by {size[1]}: its longer side is {side} pixels or more")
    return out


def _beside(beside, where: str, steps: int) -> list[str]:
    if not isinstance(beside, list) or not 1 <= len(beside) <= 3:
        return [f"{where}: is a list of 1 to 3 courses, {{\"course\": …, \"after\": how many steps stand before it}}"]
    out = []
    for i, b in enumerate(beside):
        w = f"{where}[{i}]"
        if not isinstance(b, dict) or set(b) - {"course", "after"} or b.get("course") not in courses():
            out.append(f"{w}: is {{\"course\": one of tool/courses/src/, \"after\": how many steps stand before it}}")
        elif "after" in b and (isinstance(b["after"], bool) or not isinstance(b["after"], int) or not 1 <= b["after"] <= steps):
            out.append(f"{w}.after: is how many steps stand before it, 1 to {steps}")
    return out


def _tone(tone, where: str) -> list[str]:
    """The colours of a path's picture, from its top to its foot."""
    if isinstance(tone, list) and len(tone) == 6 and all(isinstance(c, str) and COLOUR.match(c) for c in tone):
        return []
    return [f"{where}: is the picture's 6 colours from its top to its foot, #rrggbb (tool/paths/pictures.py --tones reads them)"]


@lru_cache
def _colours() -> dict[str, tuple[str, str]]:
    """Every subject's colour and the ink on it, as the cards' kit has them
    (a test of the app's keeps it in step with lib/data/topics.dart)."""
    said = (kit.ROOT / "docs/cards/kit/astute-card.js").read_text(encoding="utf-8")
    return {m[1]: (m[2], m[3]) for m in SUBJECT.finditer(said)}


def _light(colour: str) -> list[float]:
    parts = [int(colour[i : i + 2], 16) / 255 for i in (1, 3, 5)]
    return [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in parts]


def _lab(colour: str) -> tuple[float, float, float]:
    r, g, b = _light(colour)
    l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ** (1 / 3)
    m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ** (1 / 3)
    s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ** (1 / 3)
    return (
        0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s,
        1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s,
        0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s,
    )


def contrast(a: str, b: str) -> float:
    one, two = (0.2126 * r + 0.7152 * g + 0.0722 * b for r, g, b in (_light(a), _light(b)))
    return (max(one, two) + 0.05) / (min(one, two) + 0.05)


def apart(a: str, b: str) -> float:
    """How far two colours are for who looks, in hundredths of Oklab."""
    return 100 * math.dist(_lab(a), _lab(b))


def _shade(shade, where: str, subject: str | None) -> list[str]:
    if subject is None:
        return [f"{where}: is for a subject's path; a skill's cards are of many subjects, each in its own colour"]
    if not isinstance(shade, str) or not COLOUR.match(shade):
        return [f"{where}: is a colour, #rrggbb"]
    if subject not in _colours():
        return []
    own, ink = _colours()[subject]
    out = []
    if contrast(shade, ink) < READS:
        out.append(f"{where}: {ink} does not read on it ({contrast(shade, ink):.1f}, {READS} at the least)")
    if apart(shade, own) > KIN:
        out.append(f"{where}: is no shade of {subject}'s {own} ({apart(shade, own):.0f} from it, {KIN} at the most)")
    return out


def _road(road) -> list[str]:
    """Where the road is in the pictures, from their foot up."""
    share = lambda v: isinstance(v, (int, float)) and not isinstance(v, bool) and 0 <= v <= 1
    if not isinstance(road, list) or len(road) < ROAD:
        return [f"road: is a list of {ROAD} points or more: [across, down, half its width], shares of the picture"]
    if not all(isinstance(p, list) and len(p) == 3 and all(map(share, p)) for p in road):
        return ["road: a point is [across, down, half its width], each from 0 to 1"]
    if any(a[1] <= b[1] for a, b in zip(road, road[1:])):
        return ["road: goes from the foot of the picture up, each point over the one before"]
    return []


def _path(path, where: str, subject: str | None) -> list[str]:
    keys = {"art", "tone", "sign", "line", "chapters"}
    if not isinstance(path, dict) or set(path) - keys or not isinstance(path.get("chapters"), list):
        return [f"{where}: is {{\"art\", \"tone\", \"sign\", \"line\", \"chapters\": […]}}"]
    out = kit.words(path.get("line"), f"{where}.line", LINE, required=False)
    if "art" in path:
        out += _art(path["art"], f"{where}.art")
    if "tone" in path:
        out += _tone(path["tone"], f"{where}.tone")
    if "sign" in path:
        out += _sign(path["sign"], f"{where}.sign")
    chapters = path["chapters"]
    if not 1 <= len(chapters) <= 12:
        out.append(f"{where}.chapters: is 1 to 12 chapters")
    ids, steps, walked = set(), set(), set()
    for i, c in enumerate(chapters):
        w = f"{where}.chapters[{i}]"
        if not isinstance(c, dict) or set(c) - {"id", "title", "sign", "shade", "steps", "walk", "beside", "books"} or not kit.is_id(c.get("id")):
            out.append(f"{w}: is an id, a title, a sign, a shade, steps, a walk, what is beside it and books")
            continue
        w = f"{where}.{c['id']}"
        if c["id"] in ids or c["id"] == "deeper":
            out.append(f"{w}: the id is taken")
        ids.add(c["id"])
        out += kit.words(c.get("title"), f"{w}.title", TITLE)
        if "shade" in c:
            out += _shade(c["shade"], f"{w}.shade", subject)
        if "sign" in c:
            out += _sign(c["sign"], f"{w}.sign")
        # What this build walks it by: its walk, or its steps.
        walk = c.get("walk", c.get("steps"))
        if "walk" in c and (not isinstance(walk, list) or not 1 <= len(walk) <= WALK):
            out.append(f"{w}.walk: is a list of 1 to {WALK} steps")
        elif isinstance(walk, list):
            for n, step in enumerate(walk):
                bad, name = _step(step, f"{w}.walk[{n}]", subject)
                if "walk" in c:
                    out += bad
                if name and name in walked:
                    out.append(f"{w}.walk[{n}]: {name} is in the path twice")
                walked.add(name)
            if "beside" in c:
                out += _beside(c["beside"], f"{w}.beside", len(walk))
        if not isinstance(c.get("steps"), list) or not 1 <= len(c["steps"]) <= CHAPTER:
            out.append(f"{w}.steps: is a list of 1 to {CHAPTER} steps")
        elif not any(isinstance(s, dict) or not str(s).startswith("step:") for s in c["steps"]):
            out.append(f"{w}.steps: some of them are cards or a course, or a build older than the others finds none")
        else:
            for n, step in enumerate(c["steps"]):
                bad, name = _step(step, f"{w}.steps[{n}]", subject)
                out += bad
                if name and name in steps:
                    out.append(f"{w}.steps[{n}]: {name} is in the path twice")
                steps.add(name)
        named = c.get("books", [])
        if not isinstance(named, list) or len(named) > 4:
            out.append(f"{w}.books: is a list of 4 books at the most")
        else:
            out += [f"{w}.books: {b!r} is no book the app has" for b in named if b not in books()]
    return out


def _targets(doc) -> set[str]:
    """What a search can lead to: the paths, their chapters, their themes and courses."""
    out = set()
    for key, prefix in (("subjects", ""), ("skills", "skill.")):
        group = doc.get(key)
        for name, path in group.items() if isinstance(group, dict) else ():
            out.add(prefix + name)
            for c in (path.get("chapters") if isinstance(path, dict) else None) or ():
                if not isinstance(c, dict):
                    continue
                out.add(f"{prefix}{name}/{c.get('id')}")
                for step in [*(c.get("steps") or ()), *(c.get("walk") or ())]:
                    if isinstance(step, dict):
                        out.add(f"thinking.{step.get('id')}")
                    elif isinstance(step, str) and not step.startswith("step:"):
                        theme = step.split("/")[0]
                        out.add(theme if "." in theme or step.startswith("course:") else f"{name}.{theme}")
    return out


def _find(find, doc) -> list[str]:
    if not isinstance(find, dict):
        return ["find: is an object, words by language under each path, chapter, theme or course"]
    # A course stands by the paths, and a search leads to it all the same.
    out, known = [], _targets(doc) | {f"course:{c}" for c in courses()}
    for target, by in find.items():
        if target not in known:
            out.append(f"find: {target!r} is no path, chapter, theme or course of these paths")
        out += kit.lookups(by, f"find.{target}")
    return out


def _small(small) -> list[str]:
    out = kit.lookups(small, "small", most=SMALL)
    if not out:
        out = [
            f"small.{lang}: {w!r} is more than a word, and a search passes over words"
            for lang, said in small.items() for w in said if " " in w.strip()
        ]
    return out


def _first(first) -> list[str]:
    if not isinstance(first, dict):
        return ["first: is an object, the cards each step of ten opens on"]
    out, used = [], {}
    for step, cards in first.items():
        where = f"first.{step}"
        m = THEME.match(step)
        if not m or m[2] == "1":
            out.append(f"{where}: is a theme with its subject, and /2 or /3 for the tens after the first")
            continue
        out += _step(step, where, None)[0]
        if not isinstance(cards, list) or not 1 <= len(cards) <= STEP:
            out.append(f"{where}: is a list of 1 to {STEP} cards")
            continue
        for c in cards:
            known = bank().get(c) if isinstance(c, str) else None
            if known is None:
                out.append(f"{where}: {c!r} is not in tool/cards/bank/")
            elif known["disabled"]:
                out.append(f"{where}: {c} is retired")
            elif known.get("genre") != m[1] or known["place"] or c in _ideas():
                out.append(f"{where}: {c} is not one of the theme's cards")
            elif c in used:
                out.append(f"{where}: {c} already opens {used[c]}")
            else:
                used[c] = step
    return out


def check(doc) -> list[str]:
    if doc is None:
        return []
    if not isinstance(doc, dict) or set(doc) - {"_", "road", "subjects", "skills", "find", "small", "first"}:
        return ["is {\"road\", \"subjects\", \"skills\", \"find\", \"small\", \"first\"}"]
    out = _find(doc.get("find", {}), doc)
    if "road" in doc:
        out += _road(doc["road"])
    if "small" in doc:
        out += _small(doc["small"])
    if "first" in doc:
        out += _first(doc["first"])
    for key, known in (("subjects", subjects()), ("skills", skills())):
        group = doc.get(key, {})
        if not isinstance(group, dict):
            out.append(f"{key}: is an object, a path under each name")
            continue
        for name, path in group.items():
            if name not in known:
                out.append(f"{key}: {name!r} is not one of {kit.listed(sorted(known))}")
                continue
            out += _path(path, f"{key}.{name}", name if key == "subjects" else None)
    return out
