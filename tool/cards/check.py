#!/usr/bin/env python3
"""The gate: what a card has to be before it may go in the bank.

    python3 tool/cards/check.py                 # the whole bank
    python3 tool/cards/check.py --strict a.json # generated cards, held higher

Two levels. The bank is checked against the floor every card must clear:
shape, limits, the listicle, the tags and the strand they name, no two cards
asking the same thing, and a calendar that names real questions. A *generated* card is also checked
against the rules the model was given — the tighter word counts, a real
reference, the forbidden words — because those are the rules of the house
and the house was built after the first hundred and seventy.

Everything here is deterministic. Whether the answer is *true* is not a
thing a regex can know; that is the critic's job, in generate.py, and then
the reviewer's.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from html.parser import HTMLParser
from pathlib import Path

try:
    import jsonschema
except ImportError:  # pragma: no cover - the workflow installs it
    jsonschema = None

import genres
import pages
import sources
from diagrams import check_diagram
from scenes import check_scene

HERE = Path(__file__).resolve().parent
BANK = HERE / "bank"
SCHEMA = HERE / "schema.json"
BANNED = HERE / "banned.txt"
EDITIONS = HERE / "editions.json"
# The cards everybody meets on a day besides its question, frozen like it.
COMMONS = HERE / "commons.json"

GRADED = {"pickOne", "number", "estimate"}
ASKS = GRADED | {"debate"}

# The tags: what a card is *about* and *like*, beyond what it asks. Every
# value here is a lever the dealer can pull for one reader and not another,
# which is the whole reason they exist — a tag nothing reads is a tag nobody
# keeps accurate. The vocabularies are the schema's; this is the one place
# in Python that names them, so the generator's output types are built from
# here and cannot drift.
TAGS: dict[str, list[str]] = {
    key: list(value["enum"])
    for key, value in json.loads((HERE / "schema.json").read_text(encoding="utf-8"))["properties"].items()
    if key in ("era", "region", "hook", "mood", "abstraction", "shelf_life", "figure", "language")
}
NUMERACY_MAX = 3

# The skills of the skills hub a card can train (`skills`), by the ids
# remote/books/skills.json and tool/remote/parts/books.py SKILLS use, with
# the one line the tagger is shown for each.
SKILLS: dict[str, str] = {
    "critical": "telling a sound claim from a weak one",
    "decisions": "deciding under uncertainty",
    "money": "money, saving, investing",
    "numbers": "reading numbers and statistics",
    "talk": "language and how we speak",
    "persuade": "persuasion and influence",
    "people": "how people think and feel",
    "fakes": "spotting fakes, bad science and misinformation",
    "science": "how science finds things out",
    "focus": "attention, habits, deep work",
    "lead": "leading, building, managing",
    "culture": "art, history and culture",
}
# Lowercase words in any alphabet, with the punctuation a term can carry:
# "bodélé depression", "a/b tests", "carbon-14", "money's worth".
KEYWORD = re.compile(r"^[^\W_][\w '\-/&.]*$")

# The tags every card carries, in the order a file shows them.
TAG_KEYS = ("keywords", "era", "region", "hook", "mood", "numeracy", "abstraction", "shelf_life", "mature", "language")

# The order keys take in a file: what it is, what it asks, what it answers,
# what it is about, where it came from. Written this way by everything that
# writes a card, so two files read alike and a diff shows a change rather
# than a reordering.
KEY_ORDER = [
    "id", "topic", "genre", "strand", "also", "kind", "difficulty", "principle", "question",
    "options", "correct", "value", "unit", "tolerance", "withinFactor", "sides",
    "answer", "move", "ask", "end", "both", "trap", "hint", "steps", "simply", "counterpoint",
    "why", "views", "sure", "reacts", "book",
    *TAG_KEYS, "skills", "traits", "place", "builds_on", "figure", "diagram", "scene", "web",
    "source", "source_kind", "reference", "watch", "quote", "origin", "signal", "score",
    "written", "checked", "expires", "pick", "disabled",
]

# A card about a place (`place` in schema.json) goes only to the readers who
# live there: lib/models/place.dart is how the app tells, and docs/PLACES.md
# the whole design. The schema says the shape; the rest of what makes a
# place one the app can deal on is said here.
PLACE_DART = HERE.parent.parent / "lib" / "models" / "place.dart"

# Every country ISO 3166-1 assigns, under the part of the world a card set in
# it is tagged with (`region`). A country that spans two is under both: a
# card about Istanbul is European, one about Ankara the Middle East's, and
# the gate cannot tell which from the country alone.
_CONTINENTS = {
    "europe": "AD AL AM AT AX AZ BA BE BG BY CH CY CZ DE DK EE ES FI FO FR GB GE GG GI GR HR HU IE IM IS IT JE KZ"
              " LI LT LU LV MC MD ME MK MT NL NO PL PT RO RS RU SE SI SJ SK SM TR UA VA",
    "middle_east": "AE BH CY EG IL IQ IR JO KW LB OM PS QA SA SY TR YE",
    "africa": "AO BF BI BJ BW CD CF CG CI CM CV DJ DZ EG EH ER ET GA GH GM GN GQ GW KE KM LR LS LY MA MG ML MR MU"
              " MW MZ NA NE NG RE RW SC SD SH SL SN SO SS ST SZ TD TF TG TN TZ UG YT ZA ZM ZW",
    "americas": "AG AI AR AW BB BL BM BO BQ BR BS BZ CA CL CO CR CU CW DM DO EC FK GD GF GL GP GS GT GY HN HT JM KN"
                " KY LC MF MQ MS MX NI PA PE PM PR PY SR SV SX TC TT US UY VC VE VG VI",
    "asia": "AF AM AZ BD BN BT CC CN CX GE HK ID IN IO JP KG KH KP KR KZ LA LK MM MN MO MV MY NP PH PK RU SG TH TJ"
            " TL TM TW UZ VN",
    "oceania": "AS AU CK FJ FM GU HM KI MH MP NC NF NR NU NZ PF PG PN PW SB TK TO TV UM VU WF WS",
    # Antarctica and Bouvet Island belong to no continent the tags name.
    "world": "AQ BV",
}
CONTINENTS_OF: dict[str, frozenset[str]] = {}
for _continent, _codes in _CONTINENTS.items():
    for _code in _codes.split():
        CONTINENTS_OF[_code] = CONTINENTS_OF.get(_code, frozenset()) | {_continent}
COUNTRIES = frozenset(CONTINENTS_OF)

# The longest a quoted passage may run. Forty words is the rule; a few over
# is a sentence that would not break, not a page copied in.
QUOTE_WORDS = 60


def ordered(card: dict) -> dict:
    """The card with its keys in the house order; unknown keys go last."""
    rank = {k: i for i, k in enumerate(KEY_ORDER)}
    return {k: card[k] for k in sorted(public(card), key=lambda k: (rank.get(k, len(rank)), k))}

# A question of the day may not come round again within this many editions.
# Two months, whatever the pool: the calendar is frozen, so the window it was
# built with is what it is judged by, not the pool it happens to sit over.
EDITION_GAP = 60
# The claims still to be confirmed from a source.
UNVERIFIED = Path(__file__).resolve().parent / "UNVERIFIED.md"

# How many common cards an edition holds (the three a free day deals, and
# spares), and how many editions a common card stays out for afterwards.
COMMON_SPARES = 8
COMMON_GAP = 14

# Words that carry nothing, for telling two questions apart. The same list
# the app's own test uses, so the two never disagree about what a twin is.
NOISE = {
    "the", "a", "an", "is", "are", "was", "were", "do", "does", "did",
    "you", "your", "we", "it", "its", "of", "in", "on", "to", "for", "why",
    "how", "what", "when", "where", "which", "who", "and", "or", "but",
    "so", "that", "this", "than", "then", "from", "at", "by", "with", "as",
    "be", "can", "could", "would", "should", "have", "has", "not", "no",
    "if", "there", "their", "they", "one", "about", "up", "out", "get",
    "got", "make", "made", "much", "many", "more", "most", "actually",
    "really", "ever", "still", "own",
}

# Not banned material; banned *voice*. A generated card with one of these
# is sent back — the pool was written without them and reads better for it.
FORBIDDEN_STRICT = [
    "did you know",
    "interestingly",
    "fascinating",
    "surprisingly",
    "it's important to",
    "it is important to",
    "in conclusion",
    "remember that",
    "you might think",
    "you probably think",
    "fun fact",
    "mind-blowing",
    "mind blowing",
]


def words(text: str) -> int:
    text = text.strip()
    return len(re.split(r"\s+", text)) if text else 0


def content_words(question: str) -> set[str]:
    cleaned = re.sub(r"[^a-z0-9 ]", " ", question.lower())
    return {w for w in cleaned.split() if len(w) > 2 and w not in NOISE}


def load_banned(path: Path = BANNED) -> list[str]:
    out = []
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line and not line.startswith("#"):
            out.append(line.lower())
    return out


def load_schema(path: Path = SCHEMA) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def load_bank(root: Path = BANK) -> list[dict]:
    """Every card in the bank, in a stable order: by topic, then by id. A free
    card's page, kept beside it as <id>.html, comes with it as `_html`."""
    cards = []
    for path in sorted(root.glob("*/*.json")):
        card = json.loads(path.read_text(encoding="utf-8"))
        card["_path"] = str(path.relative_to(root.parent))
        page = path.with_suffix(".html")
        if page.exists():
            card["_html"] = page.read_text(encoding="utf-8")
        cards.append(card)
    cards.sort(key=lambda c: (c.get("topic", ""), natural(c.get("id", ""))))
    return cards


def natural(s: str) -> list:
    return [int(t) if t.isdigit() else t for t in re.split(r"(\d+)", s)]


def public(card: dict) -> dict:
    """The card without the bookkeeping keys this module adds."""
    return {k: v for k, v in card.items() if not k.startswith("_")}


# --------------------------------------------------------------------------
# One card

def check_card(card: dict, *, strict: bool = False, schema: dict | None = None,
               banned: list[str] | None = None) -> list[str]:
    """Everything wrong with one card, as short sentences. Empty means fine."""
    problems: list[str] = []
    page = card.get("_html")
    card = public(card)

    if schema is not None and jsonschema is not None:
        validator = jsonschema.Draft202012Validator(schema)
        for err in sorted(validator.iter_errors(card), key=lambda e: list(e.path)):
            where = "/".join(str(p) for p in err.path) or "card"
            problems.append(f"{where}: {err.message}")
        if problems:
            return problems  # the rest assumes the shape is right

    cid = card["id"]
    topic = card["topic"]
    kind = card["kind"]
    q = card["question"].strip()
    a = card.get("answer", "").strip()
    move = card["move"].strip()
    trap = card.get("trap", "").strip()
    steps = card.get("steps", [])
    principle = card["principle"]
    difficulty = card["difficulty"]

    # The question to carry: about the reader's own life, so it is a question
    # and it is short enough to remember.
    ask = card.get("ask")
    if ask is not None:
        if not isinstance(ask, str) or not ask.strip().endswith("?"):
            problems.append("ask is a question, and ends with a question mark")
        elif len(ask.split()) > 25:
            problems.append("ask runs past 25 words")
    # Go deeper (from November 2026): why it matters, short; the two views of
    # a contested question, each with a label; a debate keeps its own.
    why = (card.get("why") or "").strip()
    if why and len(why.split()) > 60:
        problems.append("why runs past 60 words")
    if why and why == a:
        problems.append("why says the answer again")
    views = card.get("views")
    if views is not None:
        if kind == "debate":
            problems.append("a debate has its counterpoint, not views")
        elif any(": " not in v or len(v.split()) > 45 for v in views):
            problems.append("each view is 'Label: one or two sentences', under 45 words")
    # Asked how sure only now and then (`sure`, from November 2026): a graded
    # card's, and its page hands on a missing number (Kit.sure's onPick gets
    # null). Asked what it did for the reader (`reacts`): a card with nothing
    # to mark, on a page that draws the three words (Kit.react, kit 2).
    web = card.get("web") or {}
    html = page or ""
    if "sure" in card and kind in ("read", "debate"):
        problems.append("sure is for a graded card: a read or a debate has nothing to be sure of")
    if "Kit.react(" in html and (card.get("reacts") is not True or web.get("kit", 1) < 2):
        problems.append("a page that calls Kit.react says reacts: true, and is made with kit 2")
    if card.get("reacts") is True and "Kit.react(" not in html:
        problems.append("reacts: true, but no page draws the words (Kit.react); a native card does not ask yet")
    # A news card is hidden after its day (`expires`), and only a news card
    # has one: an evergreen claim does not go off on a date.
    expires = card.get("expires")
    if expires is not None:
        if card.get("shelf_life") != "months":
            problems.append("expires is for a news card (shelf_life months) only")
        elif isinstance(expires, str) and isinstance(card.get("written"), str) and expires <= card["written"]:
            problems.append("expires is after the day the card was written")
    skills = card.get("skills")
    if isinstance(skills, list):
        for k in skills:
            if k not in SKILLS:
                problems.append(f"skills: {k!r} is not a skill of the hub ({', '.join(SKILLS)})")
    origin = card.get("origin")
    if isinstance(origin, dict) and "end_s" in origin and origin.get("end_s", 0) <= origin.get("start_s", -1):
        problems.append("origin.end_s comes after origin.start_s")
    # The box the back ends on: one, the stronger of the two for this card;
    # both only when the card truly needs them. Either way the question has
    # to be there to be shown.
    end = card.get("end")
    if end is not None and end not in ("keep", "ask"):
        problems.append("end is keep or ask")
    if (end == "ask" or card.get("both") is True) and not (ask or "").strip():
        problems.append("a back that ends on the question needs an ask")

    # The shape each kind has to have.
    if kind == "read":
        for key in ("options", "correct", "value", "unit", "sides", "steps", "hint", "counterpoint"):
            if key in card:
                problems.append(f"a read card has no {key}")
        if principle != "none":
            problems.append("a read card carries no principle; the principle is what a card *asks*")
        if difficulty != "easy":
            problems.append("a read card is easy: nothing to work out")
        if not q.endswith("?"):
            problems.append("a read card is a question")
    elif kind == "pickOne":
        if "options" not in card or "correct" not in card:
            problems.append("a pickOne card has options and a correct index")
        else:
            if not 0 <= card["correct"] < len(card["options"]):
                problems.append("correct is not one of the options")
            if len({o.strip().lower() for o in card["options"]}) != len(card["options"]):
                problems.append("two options are the same option")
            for o in card["options"]:
                if words(o) > 12:
                    problems.append(f"an option runs past twelve words: {o!r}")
        if not trap:
            problems.append("a pickOne card names its trap")
        if principle == "none":
            problems.append("a graded card carries a principle")
        for key in ("value", "unit", "sides"):
            if key in card:
                problems.append(f"a pickOne card has no {key}")
    elif kind in ("number", "estimate"):
        if "value" not in card:
            problems.append(f"a {kind} card has a value")
        if not steps:
            problems.append(f"a {kind} card shows its steps")
        if not card.get("hint", "").strip():
            problems.append(f"a {kind} card has a hint")
        if principle == "none":
            problems.append("a graded card carries a principle")
        if kind == "estimate" and card.get("value", 1) <= 0:
            problems.append("an estimate is of something positive")
        for key in ("options", "correct", "sides"):
            if key in card:
                problems.append(f"a {kind} card has no {key}")
    elif kind == "page":
        # Asked and marked on the card's own page (pages.py); everything a
        # native card says in its fields, the page says on its face.
        if "web" not in card:
            problems.append("a page card has a web face: its page asks, and marks the answer")
        graded = not isinstance(card.get("web"), dict) or card["web"].get("graded", True) is not False
        if graded and principle == "none":
            problems.append("a graded card carries a principle")
        if graded and difficulty == "easy":
            problems.append("a card that asks is at least medium")
        if not graded and principle != "none":
            problems.append("a page that marks nothing carries no principle")
        for key in ("options", "correct", "value", "unit", "sides", "steps", "counterpoint"):
            if key in card:
                problems.append(f"a page card has no {key}: the page asks")
        if not (q.endswith("?") or q.endswith(".")):
            problems.append("a question ends with ? or a full stop")
    elif kind == "debate":
        if "sides" not in card:
            problems.append("a debate has two sides")
        if not card.get("counterpoint", "").strip():
            problems.append("a debate carries the other side's strongest case")
        if principle != "none":
            problems.append("a debate is ungraded and carries no principle")
        for key in ("options", "correct", "value", "unit", "steps", "trap"):
            if key in card:
                problems.append(f"a debate has no {key}")

    if kind in ASKS and difficulty == "easy":
        problems.append("a card that asks is at least medium")
    if kind in ASKS and not (q.endswith("?") or q.endswith(".")):
        problems.append("a question ends with ? or a full stop")

    # The floor on words, which the first pool set.
    if not 3 <= words(q) <= 40:
        problems.append(f"question is {words(q)} words; 3 to 40")
    if not a and not steps:
        problems.append("neither an answer nor a worked solution")
    if a and not steps and words(a) > 60:
        problems.append(f"answer runs past sixty words ({words(a)})")
    if not 4 <= words(move) <= 24:
        problems.append(f"move is {words(move)} words; 4 to 24")
    if trap and words(trap) > 20:
        problems.append(f"trap runs past twenty words ({words(trap)})")
    if card.get("counterpoint") and words(card["counterpoint"]) > 70:
        problems.append("counterpoint runs past seventy words")
    if not card.get("source", "").strip():
        problems.append("no source")
    problems.extend(check_shown_source(card, page))

    # The listicle.
    hay = f"{q} {a}".lower()
    for phrase in banned or []:
        if phrase in hay:
            problems.append(f"built on banned material: {phrase!r}")

    problems.extend(check_tags(card))

    # Where the card belongs, for a card about a place.
    if "place" in card:
        problems.extend(check_place(card))

    # The picture, which the app refuses whole if it is malformed.
    if "diagram" in card:
        problems.extend(check_diagram(card["diagram"]))

    # Something to play with, which the app refuses whole if it is malformed.
    if "scene" in card:
        problems.extend(check_scene(card["scene"], card.get("written")))

    # A face that is a web page, which the app shows offline or not at all.
    if "web" in card:
        problems.extend(pages.check_page(card, page))
    elif page is not None:
        problems.append("a page sits beside a card that has no web face")

    if strict:
        problems.extend(check_strict(card))
    return problems


def check_tags(card: dict) -> list[str]:
    """The tags: present, in the vocabulary, and telling the truth about
    the kind of card they sit on. The schema has already checked the shape."""
    problems: list[str] = []
    topic = card["topic"]
    kind = card["kind"]
    genre = card.get("genre")
    strand = card.get("strand")
    if topic == "thinking":
        if genre or strand:
            problems.append("a thinking card has no genre: it is the principle in the open")
    else:
        if not genre or not strand:
            problems.append(f"a {topic} card names its genre and strand")
        else:
            known = genres.strands_by_id().get(strand)
            if known is None:
                problems.append(f"no strand is called {strand!r}")
            elif known.genre != genre:
                problems.append(f"strand {strand!r} is not under genre {genre!r}")
            elif known.topic != topic:
                problems.append(f"strand {strand!r} belongs to {known.topic}, not {topic}")
    for word in card.get("keywords", []):
        if word != word.lower() or not KEYWORD.match(word):
            problems.append(f"keyword {word!r} is not lowercase words")
        elif len(word.split()) > 4:
            problems.append(f"keyword {word!r} runs past four words")
    if kind in ("number", "estimate") and card.get("numeracy", 0) < 2:
        problems.append(f"a {kind} card works a number out: numeracy is at least 2")
    if card["id"] in card.get("builds_on", []):
        problems.append("a card does not build on itself")
    for other in card.get("also", []):
        known = genres.strands_by_id().get(other)
        if known is None:
            problems.append(f"also names {other!r}, which is not a strand")
        elif other == strand:
            problems.append("also repeats the card's own strand")
    quote = card.get("quote", "").strip()
    if quote and words(quote) > QUOTE_WORDS:
        problems.append(f"the quote runs to {words(quote)} words; a passage, not a page")
    if quote and topic == "thinking":
        problems.append("a thinking card is arithmetic; it quotes nobody")
    return problems


_known_regions: dict[Path, frozenset[str]] = {}


def known_regions(path: Path = PLACE_DART) -> frozenset[str]:
    """The ISO 3166-2 regions the app can place a reader in: the codes
    lib/models/place.dart names (Italy's twenty, for now). A phone names
    any other region with no code, so a card about one reaches nobody."""
    if path not in _known_regions:
        text = path.read_text(encoding="utf-8")
        codes = frozenset(re.findall(r"^\s*'([A-Z]{2}-[A-Z0-9]{1,3})':\s*\[", text, flags=re.MULTILINE))
        if not codes:
            raise ValueError(f"no region codes in {path}")
        _known_regions[path] = codes
    return _known_regions[path]


def is_place_card(card: dict) -> bool:
    """Whether a card is about a place, and so is dealt only to readers who live there."""
    return card.get("place") is not None


def check_place(card: dict) -> list[str]:
    """What makes a card's place one the app can deal on, beyond its shape:
    a real country written as the app writes it, a region inside it that a
    reader can be found in, a city with the point and the reach that find
    them, and the card's own part of the world agreeing with all of it."""
    place = card.get("place")
    if not isinstance(place, dict) or not isinstance(place.get("country"), str):
        return ["place is an object with a country"]
    problems: list[str] = []
    country = place["country"]
    if not re.fullmatch(r"[A-Z]{2}", country):
        problems.append(f"place.country {country!r} is ISO 3166-1 alpha-2 in capitals, like 'IT'")
    elif country not in COUNTRIES:
        problems.append(f"place.country {country!r} is not a country ISO 3166-1 assigns")
    region = place.get("region")
    if region is not None and not str(region).startswith(f"{country}-"):
        problems.append(f"place.region {region!r} is not in {country}: its code starts with {country + '-'!r}")
    point = [key for key in ("lat", "lon", "km") if key in place]
    if "city" in place:
        missing = [key for key in ("region", "lat", "lon", "km") if key not in place]
        if missing:
            problems.append(f"a city card has region, lat, lon and km: no {', '.join(missing)}")
    else:
        if point:
            problems.append(f"{', '.join(point)} belong to a city: a card about a region or a country reaches it whole")
        if region is not None and region not in known_regions():
            problems.append(f"place.region {region!r} is not one the app can place a reader in (lib/models/place.dart): the card would reach nobody")
    continents = CONTINENTS_OF.get(country)
    if continents is not None and card.get("region") not in continents:
        problems.append(f"a card about {country} is set in {' or '.join(sorted(continents))}, not {card.get('region')!r}")
    return problems


def check_strict(card: dict) -> list[str]:
    """The rules the model was given, held to the letter."""
    problems: list[str] = []
    kind = card["kind"]
    q = card["question"].strip()
    a = card.get("answer", "").strip()
    move = card["move"].strip()
    trap = card.get("trap", "").strip()
    steps = card.get("steps", [])

    if not card["id"].startswith(card["topic"] + "-"):
        problems.append(f"id {card['id']!r} does not start with its topic {card['topic']!r}")
    if not 6 <= words(q) <= 25:
        problems.append(f"question is {words(q)} words; the rule is 6 to 25")
    if kind in ("read", "pickOne", "debate") and not 30 <= words(a) <= 55:
        problems.append(f"answer is {words(a)} words; the rule is 30 to 55")
    if not 8 <= words(move) <= 15:
        problems.append(f"move is {words(move)} words; the rule is 8 to 15")
    if '"' in move or "“" in move:
        problems.append("the move carries no quotation marks")
    if trap and not 6 <= words(trap) <= 14:
        problems.append(f"trap is {words(trap)} words; the rule is 6 to 14")
    if kind == "pickOne":
        for o in card["options"]:
            if words(o) > 8:
                problems.append(f"option past eight words: {o!r}")
    if kind in ("number", "estimate") and not 2 <= len(steps) <= 5:
        problems.append(f"{len(steps)} steps; the rule is 2 to 5")
    if kind == "debate" and not 40 <= words(card.get("counterpoint", "")) <= 60:
        problems.append("counterpoint is outside 40 to 60 words")
    if kind == "debate" and not 40 <= words(a) <= 60:
        problems.append("the case is outside 40 to 60 words")
    ref = card.get("reference", "").strip()
    if not ref:
        problems.append("no reference: a generated card says where it can be checked")
    elif not (ref.startswith("http://") or ref.startswith("https://")
              or ref.lower().startswith("doi:") or ref.lower().startswith("isbn")
              or re.search(r"\b(19|20)\d{2}\b", ref)):
        problems.append("reference is not a URL, a DOI, an ISBN or a dated citation")
    if not card.get("written"):
        problems.append("no written date")
    if kind == "read" and card["principle"] != "none":
        problems.append("a read card has no principle")
    problems.extend(check_source(card))

    every_text = " ".join(
        str(v) for k, v in card.items()
        if isinstance(v, str) and k not in ("id", "topic", "kind", "reference", "written", "checked")
    )
    if "!" in every_text:
        problems.append("no exclamation marks")
    if any(ord(ch) > 0xFFFF for ch in every_text):
        problems.append("no emoji")
    low = every_text.lower()
    for phrase in FORBIDDEN_STRICT:
        if phrase in low:
            problems.append(f"forbidden phrase: {phrase!r}")
    return problems


def check_source(card: dict) -> list[str]:
    """The rules of the house on where a generated card's claim comes from:
    a named kind; and, when a passage was quoted, a page it was quoted from
    that a reader could open and that is not an encyclopaedia's retelling."""
    problems: list[str] = []
    if not card.get("source_kind"):
        problems.append("no source_kind: a generated card says what kind of thing its reference is")
    ref = card.get("reference", "").strip()
    quote = card.get("quote", "").strip()
    if quote and not sources.is_url(ref):
        problems.append("a quoted passage comes from a page: the reference is its URL")
    if sources.is_url(ref):
        domain = sources.domain_of(ref)
        for never in sources.never_a_reference():
            if sources.is_under(domain, never):
                problems.append(f"{domain} is never the reference: cite the page it points to")
        for blocked in sources.blocked():
            if sources.is_under(domain, blocked):
                problems.append(f"{domain} is blocked as a source")
    if card["topic"] == "thinking" and card.get("source_kind") not in (None, "", "arithmetic", "paper", "book", "reference_work"):
        problems.append("a thinking card's source is arithmetic, or the paper, book or reference work that names the result")
    return problems


# --------------------------------------------------------------------------
# The source as a card's back says it

# The most a card's source may say at the foot of its back: two lines of the
# foot's small type on the smallest phone's card (lib/widgets/reveal_body.dart,
# _Foot; on a drawn card the kit's deeperFoot). The sources that ran longer gave
# a video's whole title, a paper's, a journal's name in full or every study
# read: a back now says who and when, and the card's reference keeps the rest,
# with the link to the original.
SHOWN_SOURCE_MAX = 60

# A video cited as `Channel, “Title” (YouTube, 2012)`, which a card says as
# `Channel, YouTube, 2012` (lib/models/pill.dart, shortSource); on a drawn card
# the kit does the same to its foot, "Source · " before it and a full stop after
# kept (docs/cards/kit/astute-card.js, shortSources).
_VIDEO = re.compile(
    r"^(?P<lead>.*?·\s*)?(?P<channel>[^,“”·]+?),\s*“(?P<title>.*)”\s*"
    r"\(YouTube(?:,\s*(?P<year>\d{4}))?\)(?P<stop>\.?)\s*$"
)

class _Sources(HTMLParser):
    """Every source a page sets (an element of class `src`), its words whole
    whatever is nested in them, and whether it sits in a foot (`.foot`), the
    only place the kit makes it Go deeper's door and shortens a video."""

    VOID = {"area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "param", "source", "track", "wbr"}

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.open: list[tuple[str, bool]] = []
        self.found: list[tuple[bool, list[str]]] = []
        self.inside: int | None = None

    def handle_starttag(self, tag, attrs):
        if tag in self.VOID:
            return
        classes = (dict(attrs).get("class") or "").split()
        self.open.append((tag, "foot" in classes))
        if "src" in classes and self.inside is None:
            self.found.append((any(foot for _, foot in self.open), []))
            self.inside = len(self.open) - 1

    def handle_endtag(self, tag):
        for i in range(len(self.open) - 1, -1, -1):
            if self.open[i][0] == tag:
                if self.inside is not None and i <= self.inside:
                    self.inside = None
                del self.open[i:]
                return

    def handle_data(self, data):
        if self.inside is not None:
            self.found[-1][1].append(data)


def shown_source(source: str) -> str:
    """A card's source as its back says it: a video by its channel and year,
    anything else as it is."""
    m = _VIDEO.match(source)
    if not m:
        return source
    year = f", {m['year']}" if m["year"] else ""
    return f"{m['lead'] or ''}{m['channel'].strip()}, YouTube{year}{m['stop']}"


def page_sources(page: str) -> list[tuple[bool, str]]:
    """The words of a drawn card's sources as the kit shows them, and whether
    each is in a foot: there a video by its channel, without the "Source · "
    the page writes before it or the full stop after (deeperFoot); anywhere
    else as the page wrote it."""
    parser = _Sources()
    parser.feed(page)
    parser.close()
    out = []
    for foot, parts in parser.found:
        words = re.sub(r"\s+", " ", "".join(parts)).strip()
        if foot:
            words = re.sub(r"^Sources?\s*·\s*", "", shown_source(words))
            words = re.sub(r"\.\s*$", "", words).strip()
        if words:
            out.append((foot, words))
    return out


def check_shown_source(card: dict, page: str | None = None) -> list[str]:
    """The source a card's back shows, short enough for two lines at its
    foot: at most SHOWN_SOURCE_MAX characters, and a video named by its
    channel and year, never by a title that runs to a sentence."""
    source = card.get("source", "").strip()
    shown = [("source", shown_source(source))]
    problems = []
    if page is not None and "web" in card:
        for foot, words in page_sources(page):
            shown.append(("the page's source", words))
            if not foot:
                problems.append("the page's source is not in its foot (.foot), where the kit makes it Go deeper's door")
    video = _VIDEO.match(source)
    title = f"“{video['title'].strip()}”" if video else None
    for where, words in shown:
        if len(words) > SHOWN_SOURCE_MAX:
            problems.append(
                f"{where} runs to {len(words)} characters on the back, past {SHOWN_SOURCE_MAX}: "
                f"say who and when, as 'Kahneman, Science, 2011', and leave the rest to the reference ({words[:40]}…)"
            )
        if (re.search(r"[“”\"]", words) and re.search(r"\bYouTube\b", words)) or (title and title in words):
            problems.append(f"{where} names a video by its title: a video is cited by its channel and year, as 'Veritasium, YouTube, 2018'")
    return problems


# --------------------------------------------------------------------------
# The bank as a whole

def check_twins(cards: list[dict], against: list[dict] | None = None) -> list[str]:
    """Cards asking the same thing, by content words — the app's own test."""
    problems = []
    pool = against if against is not None else cards
    sets = {c["id"]: content_words(c["question"]) for c in pool}
    for c in cards:
        sets.setdefault(c["id"], content_words(c["question"]))
    ids = [c["id"] for c in cards]
    others = [c["id"] for c in pool]
    seen_pairs = set()
    for i in ids:
        a = sets[i]
        if len(a) < 4:
            continue
        for j in others:
            if i == j or (j, i) in seen_pairs:
                continue
            seen_pairs.add((i, j))
            b = sets[j]
            if len(b) < 4:
                continue
            overlap = len(a & b) / len(a | b)
            if overlap >= 0.5:
                problems.append(f"{i} and {j} are asking the same thing")
    moves = {}
    for c in pool + [c for c in cards if c not in pool]:
        key = re.sub(r"[^a-z0-9 ]", "", c["move"].lower()).strip()
        if key in moves and moves[key] != c["id"]:
            problems.append(f"{c['id']} repeats the move of {moves[key]}")
        moves.setdefault(key, c["id"])
    return problems


def check_links(cards: list[dict], against: list[dict] | None = None) -> list[str]:
    """Every `builds_on` names a card in the bank, and never a retired one."""
    pool = {c["id"]: c for c in (against if against is not None else cards)}
    for c in cards:
        pool.setdefault(c["id"], c)
    problems = []
    for c in cards:
        for other in c.get("builds_on", []):
            if other not in pool:
                problems.append(f"{c['id']} builds on {other}, which is not in the bank")
            elif pool[other].get("disabled"):
                problems.append(f"{c['id']} builds on {other}, which is retired")
    return problems


def check_sources(cards: list[dict], against: list[dict] | None = None) -> list[str]:
    """No two cards on one strand cite the same site. Variety of source is
    variety of card: a strand read entirely off one agency's pages is one
    page read five times."""
    pool = against if against is not None else cards
    problems = []
    for c in cards:
        ref = c.get("reference", "")
        if not c.get("strand") or not sources.is_url(ref):
            continue
        domain = sources.domain_of(ref)
        for other in pool:
            if other["id"] == c["id"] or other.get("disabled") or other.get("strand") != c["strand"]:
                continue
            if sources.is_url(other.get("reference", "")) and sources.domain_of(other["reference"]) == domain:
                problems.append(f"{c['id']} cites {domain}, as {other['id']} on the same strand already does")
                break
    return problems


def check_orphan_pages(root: Path = BANK) -> list[str]:
    """A page in the bank with no card beside it is a page nobody can be dealt."""
    return [f"{path.relative_to(root.parent)} has no card beside it" for path in sorted(root.glob("*/*.html"))
            if not path.with_suffix(".json").exists()]


def check_editions(editions: dict, cards: list[dict]) -> list[str]:
    problems = []
    by_id = {c["id"]: c for c in cards}
    keys = sorted(int(k) for k in editions)
    if keys and keys != list(range(1, keys[-1] + 1)):
        problems.append("editions are not consecutive from 1")
    last_seen: dict[str, int] = {}
    for e in keys:
        cid = editions[str(e)]
        card = by_id.get(cid)
        if card is None:
            problems.append(f"edition {e} names {cid}, which is not in the bank")
            continue
        if card["kind"] not in GRADED:
            problems.append(f"edition {e} is {cid}, which cannot be marked")
        if card.get("disabled"):
            problems.append(f"edition {e} is {cid}, which is retired")
        if is_place_card(card):
            problems.append(f"edition {e} is {cid}, which is about a place: a question for everybody never is")
        if cid in last_seen and e - last_seen[cid] < EDITION_GAP:
            problems.append(f"{cid} comes back at edition {e}, {e - last_seen[cid]} days after {last_seen[cid]}")
        last_seen[cid] = e
    return problems


def picked_unverified(cards: list[dict]) -> list[str]:
    """The live picked cards with a claim nobody has confirmed from a source
    (UNVERIFIED.md): the best cards make the first weeks, and what they say
    must be known to be true."""
    listed = set(re.findall(r"(?m)^- ([a-z_]+-[a-z0-9_-]+) \|", UNVERIFIED.read_text(encoding="utf-8")))
    return [c["id"] for c in cards if c["id"] in listed and c.get("pick") and not c.get("disabled")]


def check_commons(commons: dict, cards: list[dict]) -> list[str]:
    problems = []
    by_id = {c["id"]: c for c in cards}
    keys = sorted(int(k) for k in commons)
    if keys and keys != list(range(1, keys[-1] + 1)):
        problems.append("commons are not consecutive from 1")
    last_seen: dict[str, int] = {}
    for e in keys:
        ids = commons[str(e)]
        if not isinstance(ids, list) or len(ids) > COMMON_SPARES:
            problems.append(f"edition {e} holds {len(ids)} common cards; at most {COMMON_SPARES}")
            continue
        topics = set()
        for cid in ids:
            card = by_id.get(cid)
            if card is None:
                problems.append(f"edition {e}'s commons name {cid}, which is not in the bank")
                continue
            if card["kind"] != "read":
                problems.append(f"edition {e}'s common {cid} asks; a common card tells")
            if card.get("disabled"):
                problems.append(f"edition {e}'s common {cid} is retired")
            if is_place_card(card):
                problems.append(f"edition {e}'s common {cid} is about a place: a card for everybody never is")
            if card["topic"] in topics:
                problems.append(f"edition {e} holds two common cards of {card['topic']}")
            topics.add(card["topic"])
            if cid in last_seen and e - last_seen[cid] < COMMON_GAP:
                problems.append(f"common {cid} comes back at edition {e}, {e - last_seen[cid]} days after {last_seen[cid]}")
            last_seen[cid] = e
    return problems


def check_books(cards: list[dict], against: list[dict] | None = None) -> list[str]:
    """Books in pills (`book`): a book's cards agree on what it is, and its
    parts run from 1 with no gap, four to eight of them."""
    books: dict[str, list[dict]] = {}
    # A card checked against the bank it is already in counts once.
    unique = {c.get("id"): c for c in [*(against or []), *cards]}
    for c in unique.values():
        b = c.get("book")
        if isinstance(b, dict) and isinstance(b.get("id"), str):
            books.setdefault(b["id"], []).append(c)
    problems: list[str] = []
    for bid, its in sorted(books.items()):
        names = {(c["book"].get("title"), c["book"].get("author"), c["book"].get("year"),
                  c["book"].get("isbn"), c["book"].get("badge")) for c in its}
        if len(names) > 1:
            problems.append(f"book {bid}: its cards disagree on its title, author, year, isbn or badge")
        parts = sorted(c["book"].get("part") for c in its)
        if parts != list(range(1, len(parts) + 1)):
            problems.append(f"book {bid}: parts {parts}, not 1 to {len(parts)} once each")
        if not 4 <= len(parts) <= 8:
            problems.append(f"book {bid}: {len(parts)} cards, not four to eight")
    return problems


def check_bank(cards: list[dict], editions: dict | None = None, *, strict: bool = False, commons: dict | None = None) -> dict[str, list[str]]:
    """Every problem in the bank, keyed by card id (or '*' for the whole)."""
    schema = load_schema()
    banned = load_banned()
    out: dict[str, list[str]] = {}
    seen = set()
    for c in cards:
        problems = check_card(c, strict=strict, schema=schema, banned=banned)
        if c["id"] in seen:
            problems.append("id used twice")
        seen.add(c["id"])
        if problems:
            out[c["id"]] = problems
    whole = check_twins(cards) + check_links(cards) + check_orphan_pages() + check_books(cards)
    if editions is not None:
        whole += check_editions(editions, cards)
    if commons is not None:
        whole += check_commons(commons, cards)
    if whole:
        out["*"] = whole
    return out


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("files", nargs="*", help="card files to check against the bank; none means the bank itself")
    ap.add_argument("--strict", action="store_true", help="hold the cards to the generation rules")
    args = ap.parse_args(argv)

    bank = load_bank()
    if args.files:
        schema, banned = load_schema(), load_banned()
        bad = 0
        fresh = [json.loads(Path(f).read_text(encoding="utf-8")) for f in args.files]
        for path, card in zip(args.files, fresh):
            problems = check_card(card, strict=args.strict, schema=schema, banned=banned)
            for p in problems:
                print(f"{path}: {p}")
            bad += bool(problems)
        whole = check_twins(fresh, against=bank) + check_links(fresh, against=bank) + check_books(fresh, against=bank)
        if args.strict:
            whole += check_sources(fresh, against=bank)
        for p in whole:
            print(f"*: {p}")
            bad += 1
        print(f"{len(fresh) - bad} of {len(fresh)} pass" if bad else f"all {len(fresh)} pass")
        return 1 if bad else 0

    editions = json.loads(EDITIONS.read_text(encoding="utf-8")) if EDITIONS.exists() else None
    commons = json.loads(COMMONS.read_text(encoding="utf-8")) if COMMONS.exists() else None
    report = check_bank(bank, editions, strict=args.strict, commons=commons)
    for cid in picked_unverified(bank):
        report.setdefault(cid, []).append(
            "is picked (`pick`) with a claim still in UNVERIFIED.md: check the claim first, a picked card is dealt far more often"
        )
    for cid, problems in report.items():
        for p in problems:
            print(f"{cid}: {p}")
    if report:
        print(f"{len(report)} problem{'s' if len(report) != 1 else ''} in {len(bank)} cards")
        return 1
    print(f"{len(bank)} cards, {len(editions or {})} editions, {len(commons or {})} commons: all clear")
    return 0


if __name__ == "__main__":
    sys.exit(main())
