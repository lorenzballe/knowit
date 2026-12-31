"""Checks for the core blocks of Explore: The engine's own blocks: every shelf the app had before Explore came from the server, and the generic ones that show any cards at any size (carousels, grids, bento, hero, banner…), plus text, countdown, subjects, promo, spacer, divider and web; the feed; and the reader's own: their day, quick games, their subjects' levels and cards like the ones they saved.

The common fields of a section — its words, `limit`, `gap`, `audience` and
`source` — are checked in parts/explore.py for every block. This module
checks what each core block reads beyond them, and refuses a field it does
not read, so a misspelt one is caught here rather than passed over on every
phone. docs/explore/core.md is the catalogue.
"""
from __future__ import annotations

import datetime
import re
from typing import Callable

from parts import explore as common
from parts import kit

# The narrowest phone the app is drawn for, which is where a tile is smallest.
PHONE = 375
ACROSS = PHONE - 40

# What every section may carry, whatever its block.
BASE = {"id", "block", "audience", "gap", "subjectGap", "subjectPages", "replacedBy", "style", "quiet"}
WORDS = {"title", "subtitle"}


def _fields(section: dict, allowed: set[str]) -> list[str]:
    known = BASE | allowed
    return [
        f"`{k}` is not a field this block reads ({', '.join(sorted(known - BASE)) or 'none of its own'})"
        for k in section
        if k not in known and not k.startswith("_")
    ]


def _size(section: dict, sizes: tuple[str, ...]) -> list[str]:
    if "size" in section and section["size"] not in sizes:
        return [f"size {section['size']!r} is not one of {', '.join(sizes)}"]
    return []


def _needs_source(section: dict) -> list[str]:
    return [] if "source" in section else ["needs a `source` for its cards"]


def _words(section: dict, field: str, required: bool = False) -> list[str]:
    return [p.split(": ", 1)[1] for p in common.check_words(section.get(field), "x", field, required)]


def _choice(section: dict, field: str, choices: set, label: str) -> list[str]:
    if field in section and section[field] not in choices:
        return [f"`{field}` is {label}"]
    return []


def _number(section: dict, field: str, low: float, high: float, label: str, whole: bool = False) -> list[str]:
    if field not in section:
        return []
    v = section[field]
    ok = isinstance(v, (int, float)) and not isinstance(v, bool) and low <= v <= high
    if ok and whole:
        ok = isinstance(v, int)
    return [] if ok else [f"`{field}` is {label}"]


# ── Tiles: whether a box can hold a question ──────────────────────────────
#
# The app sets a question whole or not at all (lib/widgets/explore/card_tiles.dart):
# a box too small for a card's question takes the next card. A layout whose
# boxes are too small for most of the bank would come out nearly empty, so it
# is refused here. The box is worked out as TileLook.forBox works it out, and
# what it holds is reckoned from its area at the smallest size the tile sets
# a question in (a test in test/explore/ holds this reckoning to the real
# fonts).


def tile_look(width: float, height: float) -> dict:
    side = min(width, height)
    tiny = side < 100
    return {
        "padding": 7 if tiny else round(min(max(side * 0.085, 8), 24)),
        "icon": 11 if tiny else 12 if side < 110 else 14 if side < 170 else 15 if side < 260 else 18,
        "gap": 4 if tiny else round(min(max(side * 0.06, 5), 16)),
        "foot": height >= 200 and width >= 180,
        "min": 9.5 if side < 110 else 10 if side < 150 else 10.5 if side < 200 else 12 if side < 260 else 14,
    }


def question_box(width: float, height: float) -> tuple[float, float, float]:
    """The room a tile of [width] by [height] leaves its question, and the
    smallest size it sets one at."""
    look = tile_look(width, height)
    w = width - look["padding"] * 2
    h = height - look["padding"] * 2 - look["icon"] - look["gap"] * (2 if look["foot"] else 1) - (11 if look["foot"] else 0)
    return w, h, look["min"]


def holds(width: float, height: float) -> float:
    """About how many characters of a question a tile holds whole."""
    w, h, size = question_box(width, height)
    if w <= 0 or h <= 0:
        return 0
    return w * h / (0.638 * size * size)


def quarter_length() -> int:
    """A quarter of the bank's questions are this long or shorter."""
    lengths = sorted(len(c["question"]) for c in common.bank().values() if not c["disabled"] and not c["place"])
    return lengths[len(lengths) // 4] if lengths else 0


def _small(width: float, height: float, what: str, instead: str) -> list[str]:
    if holds(width, height) >= quarter_length():
        return []
    return [
        f"{what} is {width:.0f} by {height:.0f} points on a {PHONE}-wide phone, too small to set "
        f"a quarter of the bank's questions whole; {instead}"
    ]


GRID_SHAPES = {"square": 1.0, "portrait": 1.5, "landscape": 0.72}


def grid_tile(columns: int, shape: str) -> tuple[float, float]:
    gap = 10 if columns == 2 else 8
    width = (ACROSS - gap * (columns - 1)) / columns
    return width, width * GRID_SHAPES[shape]


BENTO_SPAN = re.compile(r"^([1-4])x([1-3])$")
BENTO_DEFAULTS = {
    2: ["2x1", "1x2", "1x1", "1x1"],
    3: ["2x2", "1x1", "1x1", "1x1", "2x1"],
    4: ["2x2", "2x1", "2x1", "4x1"],
}


def bento_box(columns: int, ratio: float, span: tuple[int, int]) -> tuple[float, float]:
    unit = (ACROSS - 8 * (columns - 1)) / columns
    c, r = span
    return unit * c + 8 * (c - 1), unit * ratio * r + 8 * (r - 1)


# ── The blocks ────────────────────────────────────────────────────────────


def shelf(*own: str, words: bool = True, source: bool = False, sized: bool = False) -> Callable[[dict], list[str]]:
    """A shelf Explore always had: its own name and line can be the
    section's, and it deals its own cards — unless it takes a `source`
    (the themed rows), which picks them. A shelf the engine sizes takes a
    `size`: s, m (the size it always had) or l."""
    allowed = set(own) | (WORDS if words else set()) | ({"source"} if source else set()) | ({"size"} if sized else set()) | {"seeAll"}

    def check(section: dict) -> list[str]:
        # A `source` it does not read is said below, in words of its own.
        problems = _fields(section, allowed | {"source"})
        if not isinstance(section.get("seeAll", True), bool):
            problems.append("`seeAll` is true or false: whether See all stands at the end of its name")
        if "source" in section and not source:
            problems.append("deals its own cards and reads no `source`: use a carousel, grid or list for cards of your choosing")
        if sized:
            problems += _size(section, common.SHELF_SIZES)
        return problems

    return check


def themed(*own: str, words: bool = True, source: bool = True) -> Callable[[dict], list[str]]:
    """A themed row: its words, its size, and the cards a `source` picks."""
    return shelf(*own, words=words, source=source, sized=True)


def feed(section: dict) -> list[str]:
    problems = shelf("chapter", "rule", "subjectSubtitle")(section) + _chapter(section)
    # Under its name on a subject's page, where `subtitle` may not be true.
    if "subjectSubtitle" in section:
        problems += _words(section, "subjectSubtitle")
    if section.get("chapter") is True and "title" not in section:
        problems.append("a chapter's head is its name: the feed needs a `title`")
    return problems


def library(section: dict) -> list[str]:
    """Every book, down the foot of the page."""
    return shelf("chapter", "rule")(section) + _chapter(section)


# What a reader can have begun (Started.kind).
KINDS = {"course", "goal", "path", "book"}


def going_row(section: dict) -> list[str]:
    out = _fields(section, WORDS | {"limit", "books", "paths"})
    if "paths" in section and not isinstance(section["paths"], bool):
        out.append("`paths` is true or false")
    return out + _number(section, "books", 0, 5, "0 to 5, how many books at most", whole=True)


def going_on(section: dict) -> list[str]:
    problems = shelf("limit", "kinds")(section)
    kinds = section.get("kinds", ["course"])
    if not isinstance(kinds, list) or not kinds or any(k not in KINDS for k in kinds):
        problems.append(f"`kinds` keeps it to some of what was begun: {', '.join(sorted(KINDS))}")
    return problems


def _with_page(*fields: str):
    """A shelf whose See all can light one of Explore's own pages."""

    def check(section: dict) -> list[str]:
        problems = shelf(*fields, "page")(section)
        if "page" in section and (not isinstance(section["page"], str) or not section["page"]):
            problems.append("`page` is the id of the page its See all lights (`pages`)")
        return problems

    return check


def learn(section: dict) -> list[str]:
    from parts import messages

    problems = _with_page("limit", "books", "first")(section)
    first = section.get("first", [])
    if not isinstance(first, list) or any(not isinstance(c, str) for c in first):
        problems.append("`first` is the courses to put before the others, by id: [\"space-how-we-know\"]")
    else:
        for unknown in sorted(set(first) - messages.courses()):
            problems.append(f"`first`: there is no course {unknown!r}")
        if len(set(first)) < len(first):
            problems.append("`first` names a course twice")
    return problems


def books(section: dict) -> list[str]:
    problems = _with_page("library", "givesWay", "lines", "only")(section)
    if section.get("only", "week") != "week":
        problems.append("`only` is week: the week's book alone, without the others")
    lines = section.get("lines", {})
    if not isinstance(lines, dict):
        problems.append("`lines` is what each book gives, by the book's id: {\"sapiens\": {\"en\": \"...\"}}")
    else:
        for book, words in lines.items():
            said = words.values() if isinstance(words, dict) else [words]
            if (isinstance(words, dict) and "en" not in words) or any(not isinstance(w, str) or not 1 <= len(w.strip()) <= 90 for w in said):
                problems.append(f"`lines`: {book}: words in English at least, 1 to 90 characters")
    days = section.get("givesWay", [])
    if not isinstance(days, list) or any(type(d) is not int or not 1 <= d <= 7 for d in days):
        problems.append("`givesWay` is a list of weekdays, 1 (Monday) to 7")
    return problems


def event(section: dict) -> list[str]:
    problems = _fields(section, {"title", "subtitle", "kicker", "accent", "art"})
    problems += _words(section, "title", required=True)
    problems += _words(section, "kicker")
    problems += [p.split(": ", 1)[1] for p in common.check_colour(section.get("accent"), "x", "accent")]
    if "art" in section and section["art"] not in common.EVENT_ARTS:
        problems.append(f"`art` is one of {', '.join(sorted(common.EVENT_ARTS))}")
    return problems


# The large card of the day (lib/explore/blocks/core/daily_card_block.dart).
# What a mark of a figure can be (kDailyShapes, daily_card_art.dart).
DAILY_SHAPES = {"person", "baby", "coin", "rocket", "food", "truck", "cake", "recycle", "bottle"}
DAILY_KINDS = ("person", "number", "side", "hard", "story", "estimate", "poll")
DAILY_WORDS = {"button", "take", "sourceWord", "photoWord", "slide", "place1", "place2", "place3", "place4", "place5",
               "agree", "disagree", "forWord", "againstWord", "askWord", "next", "both", "now", "moved",
               "lock", "said", "away", "exact", "share", "alone", "first", "closer",
               "many", "same", "got", "missed", "wrong", "wrongToo", "later", "soon", "back", "ask"}
# Where a number or a day goes in a word, without which it says nothing.
DAILY_PLACES = {"said": "{n}", "away": "{n}", "share": "{n}", "closer": "{n}", "many": "{n}", "same": "{n}",
                "wrong": "{n}", "wrongToo": "{n}", "later": "{day}"}
DAILY_ITEM = {
    "person": ({"name", "line", "image", "story"}, {"accent", "take", "source", "url", "credit", "card"}),
    "number": ({"card", "figure", "line"}, {"lit", "colour", "accent", "dots", "image", "story", "take", "source", "url"}),
    "side": ({"card", "question", "sides"}, {"ask", "left", "right"}),
    "hard": ({"card", "question"}, {"note", "colour", "image", "focus"}),
    "story": ({"card", "question"}, {"image", "colour", "focus"}),
    "estimate": ({"card", "question", "value", "line"}, {"low", "high", "step", "unit", "colour"}),
    "poll": ({"id", "question", "options"}, {"correct", "line", "colour", "art", "reveal"}),
}
_POLL_ID = re.compile(r"[a-z0-9][a-z0-9-]{0,63}")
# What a drawing written out may not hold: what runs, what is fetched, and
# letters, which a phone without the face would draw in another.
_ART_NOT = re.compile(r"<(script|image|text|style|foreignObject|use)\b|\b(href|onload)\b|url\(\s*['\"]?http", re.I)
# Each kind as a card, or in a shape of its own (daily_card_rows.dart).
DAILY_LOOKS = {"number": {"card", "open"}, "hard": {"card", "row"}, "story": {"card", "row"}}


def _daily_start(section: dict) -> list[str]:
    if "start" in section:
        try:
            datetime.date.fromisoformat(section["start"])
        except (TypeError, ValueError):
            return ["`start` is a day, as 2026-12-28"]
    return []


def _gives_way(section: dict) -> list[str]:
    """`givesWay`: the days a section leaves to another block, on a build
    that knows it."""
    to = section.get("givesWay")
    if to is None:
        return []
    days = to.get("weekdays") if isinstance(to, dict) else None
    if not isinstance(to, dict) or set(to) != {"to", "weekdays"} or not isinstance(to["to"], str) or not (
        isinstance(days, list) and days and all(isinstance(d, int) and not isinstance(d, bool) and 1 <= d <= 7 for d in days)
    ):
        return ['`givesWay` is the block that takes its place and on which days, {"to": "daily-drawn", "weekdays": [6]}']
    if to["to"] not in BLOCKS:
        return [f"`givesWay` names {to['to']!r}, which is not a block"]
    return []


# A row of drawn cards, large and whole, as a day's own thing
# (DailyDrawnBlock, lib/explore/blocks/core/daily_card_block.dart).
def daily_drawn(section: dict) -> list[str]:
    problems = _fields(section, WORDS | {"kind", "per", "start", "items"})
    problems += _words(section, "title", required=True)
    problems += _words(section, "subtitle")
    if section.get("kind") != "drawn":
        problems.append("`kind` is drawn")
    problems += _choice(section, "per", {"week", "turn"}, "`week` or `turn`: how often the next cards come")
    problems += _daily_start(section)
    items = section.get("items")
    if not isinstance(items, list) or not items:
        return problems + ["needs `items`, the cards it shows, a row after the other"]
    met = set()
    for i, item in enumerate(items):
        at = f"item {i + 1}"
        if not isinstance(item, dict) or set(item) != {"card"} or not isinstance(item["card"], str):
            problems.append(f'{at} is a card, {{"card": "<id>"}}')
            continue
        if item["card"] in met:
            problems.append(f"{at}: {item['card']} is there twice")
        met.add(item["card"])
        problems += common.check_source({"ids": [item["card"]]}, at)
        if not (common.ROOT / "web" / "cards" / "thumbs" / "poster" / f"{item['card']}-front.webp").is_file():
            problems.append(f"{at}: {item['card']} has no poster (node tool/cards/thumbs.cjs {item['card']})")
    return problems


def _poll(section: dict, item: dict, at: str) -> list[str]:
    """A question with a few answers (daily_card_poll.dart)."""
    problems = []
    if "id" in item and (not isinstance(item["id"], str) or not _POLL_ID.fullmatch(item["id"])):
        problems.append(f"{at}: `id` is the name its answers are counted under: small letters, digits and dashes")
    options = item.get("options")
    if not isinstance(options, list) or not 2 <= len(options) <= 5:
        return problems + [f"{at}: `options` is two to five answers"]
    for o in options:
        problems += common.check_words(o, at, "options")
    if "correct" in item:
        right = item["correct"]
        if not isinstance(right, int) or isinstance(right, bool) or not 0 <= right < len(options):
            problems.append(f"{at}: `correct` is which of the answers is right, 0 for the first")
        if "line" not in item:
            problems.append(f"{at}: says which answer is right and not why; needs `line`")
    if "reveal" in item:
        try:
            datetime.date.fromisoformat(item["reveal"])
        except (TypeError, ValueError):
            problems.append(f"{at}: `reveal` is the day its answer is told, as 2027-01-03")
    art = item.get("art")
    if art is not None and (not isinstance(art, str) or not art.startswith("<svg ") or not art.endswith("</svg>") or "viewBox=" not in art):
        problems.append(f"{at}: `art` is a drawing written out, <svg … viewBox=…>…</svg>")
    elif art is not None and (len(art) > 12000 or _ART_NOT.search(art)):
        problems.append(f"{at}: `art` is up to 12,000 letters, with no script, no picture fetched, no text (letters are drawn as paths)")
    return problems


def daily_card(section: dict) -> list[str]:
    poll = section.get("kind") == "poll"
    problems = _fields(section, WORDS | DAILY_WORDS | {"kind", "look", "per", "start", "items", "givesWay"} | ({"reveal"} if poll else set()))
    for field, place in DAILY_PLACES.items():
        if isinstance(section.get(field), dict):
            problems += [f"`{field}` in {lang} says {place} somewhere" for lang, text in section[field].items() if place not in str(text)]
    if poll and "reveal" in section and (
        section.get("per") != "week" or not isinstance(section["reveal"], int) or isinstance(section["reveal"], bool) or not 1 <= section["reveal"] <= 7
    ):
        problems.append("`reveal` is the weekday the answer is told, 1 to 7, on a section with `per` week; elsewhere each item says its day")
    problems += _gives_way(section)
    problems += _words(section, "title", required=True)
    for field in sorted(DAILY_WORDS | {"subtitle"}):
        problems += _words(section, field)
    kind, items = section.get("kind"), section.get("items")
    if kind not in DAILY_KINDS:
        return problems + [f"`kind` is one of {', '.join(DAILY_KINDS)}"]
    problems += _choice(section, "per", {"week", "turn"}, "`week` or `turn`: how often the next item comes")
    looks = DAILY_LOOKS.get(kind, {"card"})
    problems += _choice(section, "look", looks, f"{' or '.join(sorted(looks))}, on a {kind}")
    problems += _daily_start(section)
    if not isinstance(items, list) or not items:
        return problems + ["needs `items`, what it shows one after the other"]
    needs, may = DAILY_ITEM[kind]
    said = {"name", "line", "figure", "question", "note", "lit", "take", "source", "credit", "ask", "unit"}
    for i, item in enumerate(items):
        at = f"item {i + 1}"
        if not isinstance(item, dict):
            problems.append(f"{at} is not an object")
            continue
        problems += [f"{at} needs `{k}`" for k in sorted(needs - set(item))]
        problems += [f"{at}: `{k}` is not read on a {kind}" for k in sorted(set(item) - needs - may) if not k.startswith("_")]
        for k in sorted(said & set(item)):
            problems += common.check_words(item[k], at, k)
        for k in ("accent", "colour", "left", "right"):
            problems += common.check_colour(item.get(k), at, k)
        if "card" in item:
            problems += common.check_source({"ids": [item["card"]]}, at)
        image = item.get("image")
        if image is not None and not (
            isinstance(image, str) and image.startswith("daily/") and (common.ROOT / "web" / "cards" / image).is_file()
        ):
            problems.append(f"{at}: `image` {image!r} is not a picture in web/cards/daily/")
        if "url" in item and not str(item["url"]).startswith("https://"):
            problems.append(f"{at}: `url` starts with https://")
        story = item.get("story", [])
        if not isinstance(story, list):
            problems.append(f"{at}: `story` is a list of paragraphs")
        else:
            for p in story:
                problems += common.check_words(p, at, "story")
        dots = item.get("dots", {})
        shapes = {k: dots[k] for k in ("shape", "litShape") if k in dots} if isinstance(dots, dict) else {}
        if any(v not in DAILY_SHAPES for v in shapes.values()):
            problems.append(f"{at}: a shape is one of {', '.join(sorted(DAILY_SHAPES))}")
        if isinstance(dots, dict):
            dots = {k: v for k, v in dots.items() if k not in shapes}
        if not isinstance(dots, dict) or set(dots) - {"count", "lit", "pace"} or not all(
            isinstance(v, int) and not isinstance(v, bool) and 0 <= v <= 1500 for v in dots.values()
        ):
            problems.append(f"{at}: `dots` is count, lit and pace, whole numbers up to 1500")
        focus = item.get("focus", 0)
        if not isinstance(focus, int) or isinstance(focus, bool) or not -100 <= focus <= 100:
            problems.append(f"{at}: `focus` is a whole number, -100 (left) to 100 (right)")
        if kind == "estimate":
            low, high, value, step = (item.get(k, d) for k, d in (("low", 0), ("high", 100), ("value", None), ("step", 1)))
            if not all(isinstance(v, (int, float)) and not isinstance(v, bool) for v in (low, high, value, step)):
                problems.append(f"{at}: `low`, `high`, `value` and `step` are numbers")
            elif not low <= value <= high or low == high or step <= 0:
                problems.append(f"{at}: `value` is between `low` and `high`, and `step` is above 0")
        if kind == "poll":
            problems += _poll(section, item, at)
            if [other.get("id") for other in items if isinstance(other, dict)].count(item.get("id")) > 1:
                problems.append(f"{at}: {item.get('id')!r} is there twice, and its answers would be counted together")
        if kind == "side":
            both = item.get("sides")
            if not isinstance(both, list) or len(both) != 2 or not all(
                isinstance(s, dict) and set(s) == {"label", "title", "text"} for s in both
            ):
                problems.append(f"{at}: `sides` is two, each with label, title and text")
            else:
                for s in both:
                    for k, v in s.items():
                        problems += common.check_words(v, at, k)
    return problems


def true_false(section: dict) -> list[str]:
    problems = themed("spot")(section)
    if "spot" in section and not isinstance(section["spot"], bool):
        problems.append("`spot` is true or false: whether the game of spotting the false one sits under the row")
    return problems


# How the charts that mislead show their trick (UnmaskLook in
# lib/widgets/explore/unmask_chart.dart); a section that names none gets
# the first.
UNMASK_LOOKS = ("before-after", "in-place", "current")


def unmask(section: dict) -> list[str]:
    problems = themed("look")(section)
    if "look" in section and section["look"] not in UNMASK_LOOKS:
        problems.append(
            "`look` is how the charts show their trick: "
            + ", ".join(f'"{look}"' for look in UNMASK_LOOKS)
        )
    return problems


# How the latest news is laid out (NewsLook in
# lib/widgets/news/news_looks.dart); a section that names none gets the
# front page, the first.
NEWS_LOOKS = ("front", "lead", "pager", "row")


def news_today(section: dict) -> list[str]:
    problems = shelf("look", sized=True)(section)
    if "look" in section and section["look"] not in NEWS_LOOKS:
        problems.append(
            "`look` is how the news is laid out: "
            + ", ".join(f'"{look}"' for look in NEWS_LOOKS)
        )
    return problems


def carousel(section: dict) -> list[str]:
    return (
        _fields(section, WORDS | {"source", "size", "limit"})
        + _needs_source(section)
        + _size(section, ("xs", "s", "m", "l", "xl"))
    )


def cover(section: dict) -> list[str]:
    return _fields(section, WORDS | {"source"}) + _needs_source(section)


def grid(section: dict) -> list[str]:
    problems = _fields(section, WORDS | {"source", "columns", "shape", "limit"}) + _needs_source(section)
    columns = section.get("columns", 2)
    shape = section.get("shape", "portrait")
    if columns not in (2, 3, 4) or isinstance(columns, bool):
        problems.append("`columns` is 2, 3 or 4")
        return problems
    if shape not in GRID_SHAPES:
        problems.append("`shape` is square, portrait or landscape")
        return problems
    width, height = grid_tile(columns, shape)
    problems += _small(width, height, f"a tile of {columns} {shape} columns", "use portrait tiles, or fewer columns")
    return problems


def bento(section: dict) -> list[str]:
    problems = _fields(section, WORDS | {"source", "columns", "items", "ratio"}) + _needs_source(section)
    columns = section.get("columns", 3)
    if columns not in (2, 3, 4) or isinstance(columns, bool):
        return problems + ["`columns` is 2, 3 or 4"]
    problems += _number(section, "ratio", 0.5, 2, "how tall a row is for its width, 0.5 to 2")
    ratio = section.get("ratio", 1)
    if not isinstance(ratio, (int, float)) or isinstance(ratio, bool) or not 0.5 <= ratio <= 2:
        return problems
    items = section.get("items", BENTO_DEFAULTS[columns])
    if not isinstance(items, list) or not 1 <= len(items) <= 12:
        return problems + ["`items` is a list of one to twelve spans, like \"2x1\""]
    for i, item in enumerate(items):
        m = BENTO_SPAN.match(item) if isinstance(item, str) else None
        if m is None:
            problems.append(f"items[{i}] is {item!r}: a span is \"CxR\", C columns of 1 to 4 and R rows of 1 to 3")
            continue
        span = (int(m.group(1)), int(m.group(2)))
        if span[0] > columns:
            problems.append(f"items[{i}] spans {span[0]} columns of a mosaic of {columns}")
            continue
        width, height = bento_box(columns, ratio, span)
        problems += _small(width, height, f"items[{i}] ({item})", "give it more columns or rows, or the mosaic a taller ratio")
    return problems


def sized(*sizes: str, limit: bool = True, needs: bool = True) -> Callable[[dict], list[str]]:
    def check(section: dict) -> list[str]:
        allowed = WORDS | {"source", "size"} | ({"limit"} if limit else set())
        return _fields(section, allowed) + (_needs_source(section) if needs else []) + _size(section, sizes)

    return check


def banner(section: dict) -> list[str]:
    problems = sized("s", "m", "l")(section)
    if "limit" in section and isinstance(section["limit"], int) and section["limit"] > 3:
        problems.append("`limit` is at most 3 strips")
    return problems


def single(section: dict) -> list[str]:
    return _fields(section, WORDS | {"source"}) + _needs_source(section)


def text(section: dict) -> list[str]:
    problems = _fields(section, WORDS | {"text", "kind", "by", "subject", "style", "chapter", "rule", "line"})
    problems += _words(section, "text", required=True)
    problems += _chapter(section)
    if section.get("chapter") is True and section.get("kind") != "headline":
        problems.append("a chapter's head is a headline (`kind`): older builds read it as one")
    if "line" in section:
        problems += _words(section, "line")
        if section.get("chapter") is not True:
            problems.append("`line` stands under a chapter's head, and the text opens none (`chapter`: true)")
    problems += _choice(section, "kind", {"headline", "paragraph", "quote"}, "headline, paragraph or quote")
    if "by" in section:
        problems += _words(section, "by")
        if section.get("kind") != "quote":
            problems.append("`by` says who said a quote, and the text is not one (`kind`: quote)")
    problems += _subject(section)
    style = section.get("style", {})
    if isinstance(style, dict):
        problems += [f"style key {k!r} is not one this block reads (align)" for k in style if k != "align"]
        if "align" in style and style["align"] not in ("start", "center"):
            problems.append("style `align` is start or center")
    return problems


def _chapter(section: dict) -> list[str]:
    """`chapter`: the section's head is a chapter's (chapter_head.dart)."""
    problems = []
    if "chapter" in section and not isinstance(section["chapter"], bool):
        problems.append("`chapter` is true or false")
    if "rule" in section:
        if not isinstance(section["rule"], bool):
            problems.append("`rule` is true or false: the line over a chapter's head")
        elif section.get("chapter") is not True:
            problems.append("`rule` is the line over a chapter's head, and this opens none (`chapter`: true)")
    return problems


def _subject(section: dict) -> list[str]:
    if "subject" in section and section["subject"] not in common.subjects():
        return [f"`subject` {section['subject']!r} is not a subject of the bank"]
    return []


def countdown(section: dict) -> list[str]:
    problems = _fields(section, WORDS | {"to", "label", "today", "after", "subject", "source", "size", "limit"})
    to = section.get("to")
    try:
        if not isinstance(to, str) or not re.fullmatch(r"\d{4}-\d{2}-\d{2}", to):
            raise ValueError
        datetime.date.fromisoformat(to)
    except ValueError:
        problems.append("needs `to`, the day it counts to, like 2026-10-21")
    problems += _words(section, "label", required=True)
    problems += _words(section, "today") + _words(section, "after")
    problems += _subject(section)
    problems += _size(section, ("xs", "s", "m"))
    return problems


def subjects(section: dict) -> list[str]:
    problems = _fields(section, WORDS | {"subjects", "size"}) + _size(section, ("s", "m", "l"))
    offered = common.subjects() - {"thinking"}
    named = section.get("subjects")
    if named is not None:
        if not isinstance(named, list) or not named:
            problems.append("`subjects` is a list of subjects, by their keys")
        else:
            for key in named:
                if key not in offered:
                    problems.append(f"subjects has {key!r}, which is not a subject of the row at the top")
            if len(set(map(str, named))) != len(named):
                problems.append("subjects names one twice")
    return problems


def promo(section: dict) -> list[str]:
    problems = _fields(section, WORDS | {"kicker", "headline", "line", "button", "from", "plan"})
    for field in ("kicker", "headline", "line", "button"):
        problems += _words(section, field)
    problems += _choice(section, "plan", {"free", "all"}, "free (the default: not shown on Astute+) or all")
    if "from" in section and not (isinstance(section["from"], str) and re.fullmatch(r"[a-z][a-z0-9 -]{1,40}", section["from"])):
        problems.append("`from` names the door in the paywall's numbers, a few lower-case words")
    return problems


def spacer(section: dict) -> list[str]:
    return _fields(section, {"height"}) + _number(section, "height", 0, 240, "the room, 0 to 240 points")


def divider(section: dict) -> list[str]:
    return _fields(section, {"label"}) + _words(section, "label")


def web(section: dict) -> list[str]:
    problems = _fields(section, WORDS | {"html", "page", "height", "action", "label", "wide"})
    if ("html" in section) == ("page" in section):
        problems.append("holds a page written out, `html`, or names one of ours, `page` (remote/pages/<id>/)")
    problems += _words(section, "html")
    problems += _words(section, "label")
    if "page" in section:
        from parts import pages

        if section["page"] not in pages.ids():
            problems.append(f"`page` {section['page']!r} is not one of remote/pages/ ({kit.listed(pages.ids()) or 'there are none'})")
    if "wide" in section and not isinstance(section["wide"], bool):
        problems.append("`wide` is true or false: from side to side, or with the page's margins")
    if "action" in section:
        from parts import messages

        problems += messages.action(section["action"], "`action`")
        if "label" not in section and "title" not in section and "page" not in section:
            problems.append("the whole section is one button: `label` says to a screen reader what it opens")
    if "height" not in section:
        problems.append("needs `height`, how tall the page is shown, 40 to 1200 points")
    problems += _number(section, "height", 40, 1200, "how tall the page is shown, 40 to 1200 points")
    html = section.get("html")
    pages = html.values() if isinstance(html, dict) else [html] if isinstance(html, str) else []
    for page in pages:
        if isinstance(page, str) and len(page.encode("utf-8")) > 200_000:
            problems.append("a page is over 200 KB: the document reaches every phone, so keep a page to what it shows")
    return problems


# The games a tile of the challenges (the `quick-games` block) can open, by
# the names `games` gives them, read from the app's own list (kQuickGames in
# lib/explore/blocks/core/quick_games_block.dart, through parts/kit.py), and
# the games cut in December 2026, which older documents still name and the
# app passes over.
RETIRED_GAMES = (
    "spot-false", "true-false", "bets-closer", "bets-magnitude", "bets-stake",
    "bets-number", "what-year", "before-after",
)
QUICK_GAMES = tuple(kit.quick_games()) + RETIRED_GAMES


def quick_games(section: dict) -> list[str]:
    problems = shelf("games")(section)
    games = section.get("games")
    if games is None:
        return problems
    if not isinstance(games, list) or not 1 <= len(games) <= len(QUICK_GAMES):
        return problems + [f"`games` is a list of one or more of {', '.join(QUICK_GAMES)}"]
    for game in games:
        if game not in QUICK_GAMES:
            problems.append(f"games has {game!r}, which is not one of {', '.join(QUICK_GAMES)}")
    if len(set(map(str, games))) != len(games):
        problems.append("games names one twice")
    return problems


def subject_levels(section: dict) -> list[str]:
    problems = shelf("limit")(section)
    limit = section.get("limit")
    if isinstance(limit, int) and not isinstance(limit, bool) and limit > 20:
        problems.append("`limit` is at most 20, every subject of the row at the top")
    return problems


# block name -> check(section) returning a list of problems, each a line a
# person can act on. A block listed here is a block the app can draw.
BLOCKS: dict[str, Callable[[dict], list[str]]] = {
    # The shelves Explore always had, and two lines that are not shelves.
    "nothing-here": shelf(words=False),
    "offline": shelf(words=False),
    "today": shelf("limit"),
    "top": shelf(),
    "loved": shelf(),
    "asking": shelf("limit"),
    "mine": shelf(),
    "where-you-live": shelf(),
    "month": shelf(sized=True),
    "numbers": themed(),
    "debates": themed(),
    "sharpest": themed(),
    "origins": themed(),
    "stories": themed(),
    "true-false": true_false,
    "spot-false": shelf(words=False),
    "came-back": shelf(sized=True),
    "move-sampling": shelf(sized=True),
    "move-compared": shelf(sized=True),
    "work": shelf(sized=True),
    "unmask": unmask,
    "how-sure": themed(),
    "what-if": themed(),
    "series": themed(source=False),
    "sixty": themed(),
    "mood": shelf(words=False),
    "did-you-know": themed(),
    "surprise": themed(),
    "practical": themed(),
    # Any cards, at any size.
    "carousel": carousel,
    "grid": grid,
    "bento": bento,
    "hero": sized("m", "l", "xl", limit=False),
    "banner": banner,
    "pair": sized("s", "m", "l", limit=False),
    "list": sized("s", "m", "l"),
    "stack": sized("s", "m", "l"),
    "ticker": sized("xs", "s", "m"),
    "single": single,
    # Not cards.
    "text": text,
    "countdown": countdown,
    "subjects": subjects,
    "promo": promo,
    "spacer": spacer,
    "divider": divider,
    "web": web,
    # The top of the page: the day's cards in a mosaic, two large and four small.
    "cover": cover,
    # The whole bank in the day's order, for as long as the reader scrolls: it deals its own.
    "feed": feed,
    # The reader's own: their day, a minute's play, how far they have gone
    # in each subject, and more like what they saved. Each works out its
    # own and reads no `source`.
    "your-day": shelf(),
    # The reader's own five, once read: a small row that opens them again
    # at full size. Not drawn before.
    "your-five": shelf(),
    "quick-games": quick_games,
    "subject-levels": subject_levels,
    "like-saved": shelf("limit"),
    # Courses: long paths to read, listen to and watch; the app's own list.
    "courses": shelf(),
    # Ten cards on a theme, easy to hard, a row of them: Astute+.
    "paths": shelf("limit"),
    # Learn: mini-courses (the paths, renamed), courses and books, a row
    # each, each with how long it takes. `limit` is the mini-courses'.
    # `books: false` leaves the books to the Books shelf; `first` names the
    # courses that stand before the others.
    "learn": learn,
    # Books in pills: the week's book set apart, the others in a row. Works
    # out its own from the bank.
    # `givesWay`: weekdays (1, Monday, to 7) on which another row of the page
    # has the books (What founders read); a subject's page keeps its own.
    "books": books,
    # What founders read: the people who built the companies everyone
    # knows, each opening the books they recommended in public
    # (lib/data/founders.dart); on a subject's page, that subject's books
    # they recommended, in one list. Works out its own.
    "founders": _with_page(),
    # What the reader started and left: a path read partway, a book
    # stopped at an idea. Works out its own; none started, no section.
    # `kinds` keeps it to courses, books, themes or goals.
    "continue": going_on,
    # A subject's path, on its page only: its promise, where the reader is,
    # the next step, every chapter (remote/paths.json, lib/paths/).
    "path": shelf(words=False),
    # The reader's own paths, `limit` of them, a row each with the next step.
    "your-paths": shelf("limit"),
    # What to go on with, a row of pictures: a course, books, paths
    # (lib/explore/blocks/core/going_block.dart).
    "going": going_row,
    # One shelf of books and courses in turn; See all lights the page it
    # names in `pages`.
    "books-courses": _with_page("limit"),
    # Every book, with the library's chips and groups: it stands last.
    "library": library,
    # The problem of the day, on the Maths page only: it picks its own.
    "maths-daily": shelf(),
    # The latest news, reasoned: the morning's paper, laid out as a front
    # page, as one story leading two, or as a story to a card (`look`).
    "news-today": news_today,
    # One sentence worth keeping a day, checked where it was written
    # (lib/data/day_lines.dart): it picks its own.
    "line-of-day": shelf(),
    # The cards readers get wrong most, each under the share who had it
    # right (lib/explore/blocks/core/hard_block.dart): its own, from the
    # answers counted; none until enough readers answered.
    "hard": shelf(),
    "goal": shelf("withSkills"),
    # The themes inside the reader's subjects, a tile each
    # (lib/explore/blocks/core/inside_block.dart).
    "inside": shelf("limit", "everywhere"),
    # A subject's theme of the day: one theme's cards in a row, the next
    # theme tomorrow; on a subject's page only (same file).
    "theme-day": shelf("limit"),
    # The week's skill, in What to learn's look E the developer tools try
    # (lib/widgets/learn_looks.dart): cards that train it. Works out its
    # own; in every other look, no section.
    "focus": shelf(),
    # A shelf for one thing the reader wants to learn: cards that train it,
    # the books for its area and the mini-courses of its themes. The app
    # adds one or two a day itself (lib/explore/daily_rows.dart); a section
    # placed here shows the day's first, or with `index` 1 its second, or
    # the skill it names (`skill`, a key of lib/data/skills.dart) when the
    # reader picked it. No skill picked and no aim, no section.
    "learn-for": shelf("skill", "index"),
    # Every skill in one row, the reader's first, each to its own page.
    "skills": shelf(),
    # Cards that are short films (lib/data/video_cards.dart), opened to the
    # whole screen and played with a second tap: they are its own.
    "video-cards": shelf(),
    # The banner of a special theme (lib/explore/explore_event.dart): its
    # words, its colour and a little art of the app's own.
    "event": event,
    # One large card a day: a person, a number, a side to take, a hard
    # question, a true story (`kind`), from its own `items`.
    "daily-card": daily_card,
    # The best drawn cards, large, in a row: Saturday's and Sunday's.
    "daily-drawn": daily_drawn,
}
