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

A step is ten cards of a theme (`pricing_tricks`, the theme's first ten;
`pricing_tricks/2`, the ten after them; in a skill the theme comes with its
subject, `economics.pricing_tricks`), a course (`course:<id>`), or cards
named one by one with a title of their own:

    {"id": "spot-a-lie", "title": {"en": "Can you spot a lie?"}, "cards": ["thinking-airport-tells", …]}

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
choose by hand. After them, and in a step not named here, the app goes from
the easiest, the best and the drawn first (`partsOf`, lib/explore/blocks/core/
paths_block.dart).

    "first": {"science.chemistry_at_home": ["science-cleaning-1", "science-cleaning-2"]}
"""
from __future__ import annotations

import importlib.util
import json
import re
import sys
from collections import Counter
from functools import lru_cache

from parts import kit
from parts.explore import bank, subjects
from parts.messages import books, courses

COLOUR = re.compile(r"#[0-9a-f]{6}\Z")
THEME = re.compile(r"([a-z0-9_]+\.[a-z0-9_]+)(?:/([1-3]))?\Z")
SKILLS = kit.ROOT / "lib" / "data" / "skills.dart"

# As lib/explore/blocks/core/paths_block.dart counts them.
STEP = 10
PARTS = 3

LINE, TITLE, NAME = 90, 60, 60

# A path's picture: its name, and its width to its height, the least and the
# most (lib/paths/path_road.dart sets the chapters on what is drawn in it).
ART = re.compile(r"paths/[a-z0-9-]+-([0-9a-f]{8})\.webp\Z")
ART_SHAPE = (0.60, 0.63)
# The points a road is told by.
ROAD = 8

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
        return [f"{where}: is a theme, a course or named cards"], None
    if step.startswith("course:"):
        known = step[7:] in courses()
        return ([] if known else [f"{where}: {step[7:]!r} is no course (tool/courses/src/)"]), step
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


def _tone(tone, where: str) -> list[str]:
    """The colours of a path's picture, from its top to its foot."""
    if isinstance(tone, list) and len(tone) == 6 and all(isinstance(c, str) and COLOUR.match(c) for c in tone):
        return []
    return [f"{where}: is the picture's 6 colours from its top to its foot, #rrggbb (tool/paths/pictures.py --tones reads them)"]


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
    keys = {"art", "tone", "line", "chapters"}
    if not isinstance(path, dict) or set(path) - keys or not isinstance(path.get("chapters"), list):
        return [f"{where}: is {{\"art\", \"tone\", \"line\", \"chapters\": […]}}"]
    out = kit.words(path.get("line"), f"{where}.line", LINE, required=False)
    if "art" in path:
        out += _art(path["art"], f"{where}.art")
    if "tone" in path:
        out += _tone(path["tone"], f"{where}.tone")
    chapters = path["chapters"]
    if not 1 <= len(chapters) <= 12:
        out.append(f"{where}.chapters: is 1 to 12 chapters")
    ids, steps = set(), set()
    for i, c in enumerate(chapters):
        w = f"{where}.chapters[{i}]"
        if not isinstance(c, dict) or set(c) - {"id", "title", "steps", "books"} or not kit.is_id(c.get("id")):
            out.append(f"{w}: is an id, a title, steps and books")
            continue
        w = f"{where}.{c['id']}"
        if c["id"] in ids or c["id"] == "deeper":
            out.append(f"{w}: the id is taken")
        ids.add(c["id"])
        out += kit.words(c.get("title"), f"{w}.title", TITLE)
        if not isinstance(c.get("steps"), list) or not 1 <= len(c["steps"]) <= 8:
            out.append(f"{w}.steps: is a list of 1 to 8 steps")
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
                for step in c.get("steps") or ():
                    if isinstance(step, dict):
                        out.add(f"thinking.{step.get('id')}")
                    elif isinstance(step, str):
                        theme = step.split("/")[0]
                        out.add(theme if "." in theme or step.startswith("course:") else f"{name}.{theme}")
    return out


def _find(find, doc) -> list[str]:
    if not isinstance(find, dict):
        return ["find: is an object, words by language under each path, chapter, theme or course"]
    out, known = [], _targets(doc)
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
