"""The shelves of Explore: which, in what order, at what size, for whom and
when (remote/explore.json). Null keeps the build's own Explore.

The document is {"sections": [...]}. Every section has an id and a block;
the block must be one the app can draw, which is one some family in
explore_blocks/ lists, and that family's own check reads the rest of it.

What every section may say whatever its block is checked here, so a family
only checks its own fields: the words (`title`, `subtitle`: one string, or
one per language with English among them), `limit`, `gap`, `size`, `style`,
the `audience`, and where its cards come from (`source`), against the bank
in tool/cards/bank/.
"""
from __future__ import annotations

import ast
import importlib
import json
import pkgutil
import re
from functools import lru_cache
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent.parent
BANK = ROOT / "tool" / "cards" / "bank"

AUDIENCE_KEYS = {
    "platforms", "minBuild", "maxBuild", "languages", "plus", "trial", "minDays", "maxDays",
    "from", "until", "weekdays", "hours", "rollout", "salt", "all", "any", "not",
}

# The languages the app is shown in (lib/l10n/).
LANGUAGES = {"en", "it", "de", "es", "fr", "ja", "ko", "nl", "pl", "pt", "ru", "tr", "zh"}

# What every section may say, whatever its block (lib/explore/explore_block.dart,
# and `gap`, read by the engine). A key starting with "_" is a note for whoever
# reads the document, and the app passes over it.
COMMON = {"id", "block", "title", "subtitle", "source", "size", "style", "limit", "audience", "gap", "subjectGap", "subjectPages", "replacedBy"}

# Where a section's cards can come from (ExploreHost.cardsFor).
SHELVES = {"today", "asking", "topWeek", "topMonth", "loved", "mine", "forYou", "local"}
MINE = {"saved", "liked", "due", "forYou"}
QUERY_KEYS = {"subjects", "genres", "principles", "formats", "difficulty", "unread", "perSubject", "limit", "seed"}
SEEDS = {"day", "week", "fixed"}
DIFFICULTY = {"easy", "medium", "hard"}
KINDS = {"read", "pickOne", "number", "estimate", "debate", "trueOrFalse", "diagram"}

# The most cards a section may ask for: past this a shelf is a list nobody
# reaches the end of, and the phone deals more than it shows.
MOST_CARDS = 60


def blocks() -> dict:
    out = {}
    for info in pkgutil.iter_modules([str(HERE / "explore_blocks")]):
        module = importlib.import_module(f"parts.explore_blocks.{info.name}")
        for name, fn in getattr(module, "BLOCKS", {}).items():
            out[name] = fn
    return out


@lru_cache(maxsize=1)
def bank() -> dict:
    """Every card in tool/cards/bank/, by id: its subject, kind, scene, and
    whether it is retired or about a place."""
    out = {}
    for path in sorted(BANK.glob("*/*.json")):
        card = json.loads(path.read_text(encoding="utf-8"))
        scene = card.get("scene")
        options = [str(o).lower() for o in card.get("options") or []]
        kinds = {card.get("kind")}
        if isinstance(scene, dict):
            kinds.add(scene.get("type"))
        if card.get("kind") == "pickOne" and len(options) == 2 and set(options) == {"true", "false"}:
            kinds.add("trueOrFalse")
        if card.get("diagram"):
            kinds.add("diagram")
        out[card["id"]] = {
            "topic": card.get("topic"),
            "difficulty": card.get("difficulty"),
            "formats": kinds,
            "disabled": bool(card.get("disabled")),
            "place": bool(card.get("place")),
            "question": card.get("question", ""),
            "genre": card.get("genre"),
            "principle": card.get("principle") or "none",
        }
    return out


@lru_cache(maxsize=1)
def subjects() -> set[str]:
    """The subjects of the bank, by key: its folders."""
    return {p.name for p in BANK.iterdir() if p.is_dir()}


@lru_cache(maxsize=1)
def scene_kinds() -> set[str]:
    """The kinds of scene a card can carry, as tool/cards/scenes.py lists them."""
    tree = ast.parse((ROOT / "tool" / "cards" / "scenes.py").read_text(encoding="utf-8"))
    for node in tree.body:
        if isinstance(node, ast.Assign) and any(getattr(t, "id", None) == "KINDS" for t in node.targets):
            return set(ast.literal_eval(node.value))
    return set()


def genres() -> set[str]:
    """The genres the bank's cards are filed under (lib/data/genres.dart ids)."""
    return {c["genre"] for c in bank().values() if c.get("genre")}


def principles() -> set[str]:
    """The reasoning moves the bank's cards train, by the names the app reads."""
    return {c["principle"] for c in bank().values() if c.get("principle") not in (None, "none")}


def formats() -> set[str]:
    """What `formats` in a query may name (isFormat in lib/explore/blocks/core/shelves.dart)."""
    return KINDS | scene_kinds()


def check_words(value, where: str, field: str, required: bool = False) -> list[str]:
    """Words a section gives: one non-empty string for every language, or one
    per language, with English, which every other language falls back on."""
    if value is None:
        return [f"{where}: needs `{field}`"] if required else []
    if isinstance(value, str):
        return [] if value.strip() else [f"{where}: `{field}` is empty"]
    if not isinstance(value, dict):
        return [f"{where}: `{field}` is neither a string nor one per language"]
    problems = []
    if "en" not in value:
        problems.append(f"{where}: `{field}` has no English, which every other language falls back on")
    for lang, text in value.items():
        if lang not in LANGUAGES:
            problems.append(f"{where}: `{field}` has {lang!r}, which is not a language of the app ({', '.join(sorted(LANGUAGES))})")
        elif not isinstance(text, str) or not text.strip():
            problems.append(f"{where}: `{field}` in {lang!r} is empty")
    return problems


def check_source(source, where: str) -> list[str]:
    """Where a section's cards come from, and that it resolves: a shelf of
    the server's Explore, cards by id that are in the bank and dealt, a
    query of the bank, or the reader's own."""
    if not isinstance(source, dict):
        return [f"{where}: `source` is not an object"]
    keys = [k for k in ("shelf", "ids", "query", "mine") if k in source]
    if len(keys) != 1 or len(source) != 1:
        return [f"{where}: `source` names one of shelf, ids, query or mine, and nothing else"]
    kind = keys[0]
    value = source[kind]
    if kind == "shelf":
        if value not in SHELVES:
            return [f"{where}: shelf {value!r} is not one of the server's Explore ({', '.join(sorted(SHELVES))})"]
        return []
    if kind == "mine":
        if value not in MINE:
            return [f"{where}: mine {value!r} is not one of {', '.join(sorted(MINE))}"]
        return []
    if kind == "ids":
        if not isinstance(value, list) or not value:
            return [f"{where}: ids is not a list of card ids"]
        problems = []
        cards = bank()
        seen = set()
        for cid in value:
            if not isinstance(cid, str):
                problems.append(f"{where}: ids has {cid!r}, which is not a card id")
                continue
            if cid in seen:
                problems.append(f"{where}: card {cid} is named twice")
            seen.add(cid)
            card = cards.get(cid)
            if card is None:
                problems.append(f"{where}: card {cid} is not in tool/cards/bank/")
            elif card["disabled"]:
                problems.append(f"{where}: card {cid} is retired, and no phone deals it")
            elif card["place"]:
                problems.append(f"{where}: card {cid} is about a place: only the shelf of where the reader lives shows one")
        return problems
    # A query of the bank.
    if not isinstance(value, dict):
        return [f"{where}: query is not an object"]
    problems = [f"{where}: query key {k!r} is not one the app reads ({', '.join(sorted(QUERY_KEYS))})" for k in value if k not in QUERY_KEYS]

    def names(key, known, label):
        raw = value.get(key)
        if raw is None:
            return []
        if not isinstance(raw, list) or not raw or not all(isinstance(x, str) for x in raw):
            return [f"{where}: query `{key}` is not a list of names"]
        return [f"{where}: query `{key}` has {x!r}, which is not {label}" for x in raw if x not in known]

    problems += names("subjects", subjects(), "a subject of the bank")
    problems += names("genres", genres(), "a genre of the bank (lib/data/genres.dart)")
    problems += names("principles", principles(), "a move the bank's cards train")
    problems += names("formats", formats(), "a kind of card or of scene")
    problems += names("difficulty", DIFFICULTY, "easy, medium or hard")
    if "unread" in value and not isinstance(value["unread"], bool):
        problems.append(f"{where}: query `unread` is true or false")
    for key in ("limit", "perSubject"):
        n = value.get(key)
        if n is not None and (not isinstance(n, int) or isinstance(n, bool) or not 1 <= n <= MOST_CARDS):
            problems.append(f"{where}: query `{key}` is a whole number from 1 to {MOST_CARDS}")
    if "seed" in value and value["seed"] not in SEEDS:
        problems.append(f"{where}: query `seed` is day, week or fixed")
    if not problems and not query_cards(value):
        problems.append(f"{where}: the query finds no card in the bank")
    return problems


# The themed rows (lib/explore/theme_rules.dart kThemedBlocks): what
# `themes` and `rota` may name, and the blocks whose `source` picks cards
# for a row the app would otherwise deal itself.
THEMED = {
    "stories", "debates", "did-you-know", "origins", "true-false", "practical",
    "sharpest", "what-if", "series", "unmask", "how-sure", "sixty", "surprise", "numbers",
}
# The themed rows whose cards a `source` can pick: a series is a set the app
# makes, so it takes words and a size but not cards.
THEMED_SOURCED = THEMED - {"series"}
# The most themed rows a day (kMostPerDay).
MOST_PER_DAY = 6
# What a shelf the engine sizes may be (kShelfSizes in
# lib/widgets/explore/section_look.dart).
SHELF_SIZES = ("s", "m", "l")
# The art an event's banner may carry (kEventArts).
EVENT_ARTS = {"snow", "stars", "lights", "none"}
HEX = __import__("re").compile(r"^#?[0-9a-fA-F]{6}$")


def check_themed_source(source, where: str) -> list[str]:
    """A themed row's `source`: cards by `ids`, a `query` that narrows the
    theme's own cards, or both (the ids first). Checked as any source is."""
    if not isinstance(source, dict):
        return [f"{where}: `source` is not an object"]
    keys = set(source)
    if not keys or not keys <= {"ids", "query"}:
        return [f"{where}: a themed row's `source` names ids, a query or both, and nothing else"]
    problems = []
    for key in ("ids", "query"):
        if key in source:
            problems += check_source({key: source[key]}, where)
    return problems


def check_colour(value, where: str, field: str) -> list[str]:
    if value is None:
        return []
    if not isinstance(value, str) or not HEX.match(value):
        return [f"{where}: `{field}` is a colour written #RRGGBB"]
    return []


def check_date(value, where: str, field: str) -> list[str]:
    if value is None:
        return []
    import datetime
    try:
        datetime.date.fromisoformat(value)
        if len(value) == 10:
            return []
    except (TypeError, ValueError):
        pass
    return [f"{where}: `{field}` is a day written YYYY-MM-DD"]


def check_theme_fields(block: str, fields: dict, where: str) -> list[str]:
    """A theme's fields (or one span of its `dates`), checked as the block's
    own section would be."""
    problems = []
    if "off" in fields and not isinstance(fields["off"], bool):
        problems.append(f"{where}: `off` is true or false")
    section = {k: v for k, v in fields.items() if k not in ("off", "dates", "from", "until")}
    section.update({"id": f"theme-{block}", "block": block})
    problems += [p.replace(f"section 'theme-{block}'", where) for p in _check_section(section, f"section 'theme-{block}'")]
    return problems


def check_themes(themes, rota) -> list[str]:
    """`themes`: per themed block, its words, cards, size, colours and `off`,
    with `dates` laying more over them on some days; `rota`: the day's
    order and how many a day."""
    problems: list[str] = []
    if themes is not None:
        if not isinstance(themes, dict):
            problems.append("themes: is not an object, one entry per themed block")
        else:
            for block, rule in themes.items():
                if block.startswith("_"):
                    continue
                where = f"themes.{block}"
                if block not in THEMED:
                    problems.append(f"{where}: is not a themed row ({', '.join(sorted(THEMED))})")
                    continue
                if not isinstance(rule, dict):
                    problems.append(f"{where}: is not an object")
                    continue
                problems += check_theme_fields(block, rule, where)
                dates = rule.get("dates")
                if dates is not None:
                    if not isinstance(dates, list):
                        problems.append(f"{where}: `dates` is a list of spans, each with from and until")
                    else:
                        for i, span in enumerate(dates):
                            w = f"{where}.dates[{i}]"
                            if not isinstance(span, dict):
                                problems.append(f"{w}: is not an object")
                                continue
                            if "from" not in span and "until" not in span:
                                problems.append(f"{w}: names no day (`from`, `until`)")
                            problems += check_date(span.get("from"), w, "from")
                            problems += check_date(span.get("until"), w, "until")
                            if isinstance(span.get("from"), str) and isinstance(span.get("until"), str) and span["from"] > span["until"]:
                                problems.append(f"{w}: ends before it starts")
                            problems += check_theme_fields(block, span, w)
    if rota is not None:
        if not isinstance(rota, dict):
            problems.append("rota: is not an object")
        else:
            for k in rota:
                if k not in ("order", "perDay", "after") and not k.startswith("_"):
                    problems.append(f"rota: `{k}` is not read (order, perDay, after)")
            if "after" in rota and not isinstance(rota["after"], str):
                problems.append("rota: `after` is the id of the section the day's rows come after")
            order = rota.get("order")
            if order is not None:
                if not isinstance(order, list) or not order:
                    problems.append("rota: `order` is a list of themed rows")
                else:
                    for name in order:
                        if name not in THEMED:
                            problems.append(f"rota: `order` has {name!r}, which is not a themed row")
                    if len(set(map(str, order))) != len(order):
                        problems.append("rota: `order` names a row twice")
            n = rota.get("perDay")
            if n is not None and (not isinstance(n, int) or isinstance(n, bool) or not 0 <= n <= MOST_PER_DAY):
                problems.append(f"rota: `perDay` is a whole number from 0 to {MOST_PER_DAY}")
    return problems


EVENT_KEYS = {"id", "audience", "accent", "tint", "banner", "after", "sections", "themes"}


def check_events(events, page_ids: set[str]) -> list[str]:
    """`events`: special themes on their days — a banner, a tint, their own
    sections and themes."""
    if events is None:
        return []
    if not isinstance(events, list):
        return ["events: is not a list"]
    problems: list[str] = []
    seen: set[str] = set()
    for i, event in enumerate(events):
        if not isinstance(event, dict):
            problems.append(f"events[{i}]: is not an object")
            continue
        eid = event.get("id")
        if not isinstance(eid, str) or not eid:
            problems.append(f"events[{i}]: has no id")
            continue
        where = f"event {eid!r}"
        if eid in seen:
            problems.append(f"{where}: the id is used twice")
        seen.add(eid)
        for k in event:
            if k not in EVENT_KEYS and not k.startswith("_"):
                problems.append(f"{where}: `{k}` is not read ({', '.join(sorted(EVENT_KEYS))})")
        audience = event.get("audience")
        problems += check_audience(audience, where)
        if not isinstance(audience, dict) or ("from" not in audience and "until" not in audience):
            problems.append(f"{where}: its `audience` names its days (from, until), or it never ends")
        problems += check_colour(event.get("accent"), where, "accent")
        problems += check_colour(event.get("tint"), where, "tint")
        banner = event.get("banner")
        if banner is not None and banner is not False:
            if not isinstance(banner, dict):
                problems.append(f"{where}: `banner` is an object, or false for none")
            else:
                section = {"id": f"event-{eid}", "block": "event", **banner}
                problems += [p.replace(f"section 'event-{eid}'", f"{where}.banner") for p in _check_section(section, f"section 'event-{eid}'")]
        own = event.get("sections", [])
        ids = set(page_ids)
        if not isinstance(own, list):
            problems.append(f"{where}: `sections` is a list of sections")
        else:
            for j, section in enumerate(own):
                if not isinstance(section, dict) or not isinstance(section.get("id"), str):
                    problems.append(f"{where}.sections[{j}]: is not a section with an id")
                    continue
                if section["id"] in ids:
                    problems.append(f"{where}: section {section['id']!r} has an id the page uses already")
                ids.add(section["id"])
                problems += [f"{where}: {p}" for p in _check_section(section, f"section {section['id']!r}")]
        after = event.get("after")
        if after is not None and after not in page_ids:
            problems.append(f"{where}: `after` names {after!r}, which is no section of the page")
        problems += [f"{where}: {p}" for p in check_themes(event.get("themes"), None)]
    return problems


def query_cards(query: dict) -> list[str]:
    """The ids a query can find in the bank, read or not."""
    subj = set(query.get("subjects") or []) or None
    gens = set(query.get("genres") or []) or None
    moves = set(query.get("principles") or []) or None
    fmts = set(query.get("formats") or []) or None
    diff = set(query.get("difficulty") or []) or None
    return [
        cid
        for cid, card in bank().items()
        if not card["disabled"]
        and not card["place"]
        and (subj is None or card["topic"] in subj)
        and (gens is None or card.get("genre") in gens)
        and (moves is None or card.get("principle") in moves)
        and (fmts is None or card["formats"] & fmts)
        and (diff is None or card.get("difficulty") in diff)
    ]


def check_common(section: dict, where: str) -> list[str]:
    """The fields every section may have, whatever its block."""
    problems = check_audience(section.get("audience"), where)
    problems += check_words(section.get("title"), where, "title")
    problems += check_words(section.get("subtitle"), where, "subtitle")
    if "source" in section:
        if section.get("block") in THEMED_SOURCED:
            problems += check_themed_source(section["source"], where)
        else:
            problems += check_source(section["source"], where)
    if "limit" in section:
        n = section["limit"]
        if not isinstance(n, int) or isinstance(n, bool) or not 1 <= n <= MOST_CARDS:
            problems.append(f"{where}: `limit` is a whole number from 1 to {MOST_CARDS}")
    for key, place in (("gap", ""), ("subjectGap", " on a subject's page")):
        g = section.get(key, 0)
        if not isinstance(g, (int, float)) or isinstance(g, bool) or not 0 <= g <= 120:
            problems.append(f"{where}: `{key}` is the room above the section{place}, 0 to 120 points")
    if "replacedBy" in section:
        problems += check_replaced(section["replacedBy"], where)
    if "subjectPages" in section and not isinstance(section["subjectPages"], bool):
        problems.append(f"{where}: `subjectPages` is true or false: whether the section is drawn on a subject's page too")
    if "size" in section and not isinstance(section["size"], str):
        problems.append(f"{where}: `size` is a name, like m or xl")
    if "style" in section:
        style = section["style"]
        if not isinstance(style, dict):
            problems.append(f"{where}: `style` is an object")
        else:
            problems += check_colour(style.get("accent"), where, "style.accent")
            problems += check_colour(style.get("tint"), where, "style.tint")
    return problems


# Where a block takes a section's place: on Explore for every subject, or on
# a subject's page alone (ExploreSection.replacedBy).
PLACES = {"all", "subject"}


def check_replaced(by, where: str) -> list[str]:
    """`replacedBy`: a block the app draws, everywhere or in one of the two
    places. One it does not draw would leave the section on every phone."""
    if isinstance(by, dict):
        odd = [k for k in by if k not in PLACES]
        if not by or odd:
            return [f"{where}: `replacedBy` is a block's name, or {{\"all\": …}} and {{\"subject\": …}} for one place alone"]
        names = list(by.values())
    else:
        names = [by]
    known = blocks()
    return [
        f"{where}: `replacedBy` names {n!r}, which is no block the app can draw"
        for n in names
        if not isinstance(n, str) or n not in known
    ]


PAGE_KEYS = {"id", "title", "icon", "audience", "sections", "find"}
PAGE_ICONS = {"book", "course"}


def check_pages(pages, page_ids: set[str]) -> list[str]:
    """`pages`: pages of Explore of its own, each a chip that stays lit
    (Books & courses), with sections read as the page's own."""
    if pages is None:
        return []
    if not isinstance(pages, list):
        return ["pages: is not a list ([] for none)"]
    problems: list[str] = []
    seen: set[str] = set()
    ids = set(page_ids)
    for i, page in enumerate(pages):
        pid = page.get("id") if isinstance(page, dict) else None
        if not isinstance(pid, str) or not pid:
            problems.append(f"pages[{i}]: is not a page with an id")
            continue
        where = f"page {pid!r}"
        if pid in seen:
            problems.append(f"{where}: the id is used twice")
        seen.add(pid)
        problems += [
            f"{where}: `{k}` is not read ({', '.join(sorted(PAGE_KEYS))})"
            for k in page
            if k not in PAGE_KEYS and not k.startswith("_")
        ]
        if "title" not in page:
            problems.append(f"{where}: needs a `title`, what its chip says")
        problems += check_words(page.get("title"), where, "title")
        problems += check_audience(page.get("audience"), where)
        if "find" in page:
            from parts import kit  # which reads parts.app, which reads this

            problems += kit.lookups(page["find"], f"{where}: `find`")
        if page.get("icon") not in PAGE_ICONS:
            problems.append(f"{where}: `icon` is one of {', '.join(sorted(PAGE_ICONS))}")
        own = page.get("sections")
        if not isinstance(own, list) or not own:
            problems.append(f"{where}: `sections` is a list of sections, one at least")
            continue
        for j, section in enumerate(own):
            if not isinstance(section, dict) or not isinstance(section.get("id"), str) or not section["id"]:
                problems.append(f"{where}.sections[{j}]: is not a section with an id")
                continue
            if section["id"] in ids:
                problems.append(f"{where}: section {section['id']!r} has an id Explore uses already")
            ids.add(section["id"])
            problems += [f"{where}: {p}" for p in _check_section(section, f"section {section['id']!r}")]
        problems += [f"{where}: {p}" for p in check_endless(own)]
    return problems


# The blocks that go on for as long as the reader scrolls (EndlessBlock).
ENDLESS = {"feed": "the feed goes on without an end", "library": "every book follows"}


def check_endless(sections: list) -> list[str]:
    """What goes on to the foot of the page stands last: a section after it
    would never be reached, and it would be cut to its first rows."""
    listed = [s for s in sections if isinstance(s, dict)]
    return [
        f"section {s.get('id')!r}: {ENDLESS[s['block']]}, so it stands last; "
        f"{listed[i + 1].get('id')!r} after it would never be reached"
        for i, s in enumerate(listed[:-1])
        if s.get("block") in ENDLESS
    ]


def check_audience(rule, where: str) -> list[str]:
    if rule is None:
        return []
    if not isinstance(rule, dict):
        return [f"{where}: audience is not an object"]
    problems = [f"{where}: audience key {k!r} is not one the app knows" for k in rule if k not in AUDIENCE_KEYS]
    for key in ("all", "any"):
        for i, sub in enumerate(rule.get(key) or []):
            problems += check_audience(sub, f"{where}.{key}[{i}]")
    if "not" in rule:
        problems += check_audience(rule["not"], f"{where}.not")
    return problems


def _check_section(section: dict, where: str) -> list[str]:
    """One section whose id is read already: its block, the fields every
    section shares and its block's own."""
    known = blocks()
    block = section.get("block")
    if block not in known:
        return [f"{where}: block {block!r} is not one the app can draw"]
    return check_common(section, where) + [f"{where}: {p}" for p in known[block](section)]


# The lines of the day (lib/data/day_lines.dart), and what a line is about.
DAY_LINES = ROOT / "lib" / "data" / "day_lines.dart"
LINE_KEYS = {"text", "author", "work", "year", "translator", "theme", "url", "on", "off"}
LINE_THEMES = ("thinking", "science", "life", "decisions", "people", "money")
MOST_LINES = 200
LINE_CHARS = 400


@lru_cache(maxsize=1)
def built_lines() -> set[str]:
    """The words of every line the build carries."""
    source = DAY_LINES.read_text(encoding="utf-8")
    return {ast.literal_eval(m) for m in re.findall(r"DayLine\(\s*text:\s*('(?:[^'\\\\]|\\\\.)*')", source)}


def check_lines(lines) -> list[str]:
    """`lines`: the lines of the day the server adds to the build's, writes
    for one day (`on`), or takes away (`off`)."""
    if lines is None:
        return []
    if not isinstance(lines, list) or not lines or len(lines) > MOST_LINES:
        return [f"`lines` is a list of one to {MOST_LINES} lines of the day"]
    problems: list[str] = []
    said: set[str] = set()
    days: set[str] = set()
    for i, line in enumerate(lines):
        where = f"lines[{i}]"
        if not isinstance(line, dict):
            problems.append(f"{where}: is a line: {{\"text\": …, \"author\": …, \"work\": …, \"year\": …, \"theme\": …, \"url\": …}}")
            continue
        problems += [f"{where}: {k!r} is not a key of a line ({', '.join(sorted(LINE_KEYS))})"
                     for k in line if k not in LINE_KEYS and not k.startswith("_")]
        text = line.get("text")
        if not isinstance(text, str) or not text.strip() or len(text) > LINE_CHARS:
            problems.append(f"{where}.text: is the words, up to {LINE_CHARS} characters")
            continue
        if text in said:
            problems.append(f"{where}: the same words stand twice")
        said.add(text)
        if "off" in line:
            if line["off"] is not True:
                problems.append(f"{where}.off: is true, for a line of the build's to take away")
            elif text not in built_lines():
                problems.append(f"{where}: no line of the build says {text!r}; one to take away is written word for word")
            continue
        if text.strip() != text or text[-1] not in ".?!…":
            problems.append(f"{where}.text: ends as a sentence does, with no space round it")
        if "'" in text or '"' in text:
            problems.append(f"{where}.text: has a straight quote mark; write ’ “ ”")
        for key, what in (("author", "who wrote it"), ("work", "where it was first written: a book, a letter, a talk"),
                          ("year", "when, like \"1859\" or \"c. 340 BC\"")):
            value = line.get(key)
            if not isinstance(value, str) or not value.strip() or len(value) > 120:
                problems.append(f"{where}.{key}: says {what}")
        translator = line.get("translator")
        if translator is not None and (not isinstance(translator, str) or not translator.strip() or len(translator) > 80):
            problems.append(f"{where}.translator: is who put it into English, for a line first written in another language")
        if line.get("theme") not in LINE_THEMES:
            problems.append(f"{where}.theme: is one of {', '.join(LINE_THEMES)}")
        url = line.get("url")
        if not isinstance(url, str) or not re.fullmatch(r"https://[^\s/]+\.[^\s]+", url):
            problems.append(f"{where}.url: is the page where anyone can read it as it was written, https://…; a line nobody can check is not published")
        day = line.get("on")
        if day is not None:
            wrong = check_date(day, where, "on")
            problems += wrong
            if not wrong and day in days:
                problems.append(f"{where}.on: {day} has a line already")
            elif not wrong:
                days.add(day)
    return problems


def check(doc) -> list[str]:
    """The problems with this part, each a line a person can act on."""
    if doc is None:
        return []
    if not isinstance(doc, dict) or not isinstance(doc.get("sections"), list):
        return ['is not {"sections": [...]}']
    problems: list[str] = []
    seen: set[str] = set()
    for i, section in enumerate(doc["sections"]):
        where = f"sections[{i}]"
        if not isinstance(section, dict):
            problems.append(f"{where}: is not an object")
            continue
        sid, block = section.get("id"), section.get("block")
        if not isinstance(sid, str) or not sid:
            problems.append(f"{where}: has no id")
            continue
        where = f"section {sid!r}"
        if sid in seen:
            problems.append(f"{where}: the id is used twice")
        seen.add(sid)
        problems += _check_section(section, where)
    page_ids = {s.get("id") for s in doc["sections"] if isinstance(s, dict)}
    problems += check_themes(doc.get("themes"), doc.get("rota"))
    problems += check_events(doc.get("events"), page_ids)
    problems += check_lines(doc.get("lines"))
    for key in ("daily", "dailyThemes"):
        if key in doc and not isinstance(doc[key], bool):
            problems.append(f"`{key}` is true or false")
    problems += check_endless(doc["sections"])
    problems += check_pages(doc.get("pages"), page_ids)
    known_pages = {p.get("id") for p in doc.get("pages") or [] if isinstance(p, dict)}
    for section in doc["sections"]:
        if isinstance(section, dict) and "page" in section and "pages" in doc and section["page"] not in known_pages:
            problems.append(f"section {section.get('id')!r}: `page` names {section['page']!r}, which is none of `pages`")
    return problems
