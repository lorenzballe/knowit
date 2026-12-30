"""The steps of the paths that are not cards (remote/steps.json): something
short to read, and things to do with the hands.

    {"words": {"match.how": {"en": "Tap one on each side", "it": "…"}},
     "steps": {
       "prices-tricks": {
         "kind": "match",
         "title": {"en": "Tricks of the shop", "it": "…"},
         "ask": "Which trick is which?",
         "cards": ["economics-…"],
         "pairs": [["Decoy", "An option nobody is meant to buy", "Next to it…"], …]}}}

A chapter of a path (remote/paths.json) calls one by its name, `step:` before
it: `"steps": ["start-economics", "step:prices-tricks", "pricing_tricks"]`. The
same name in two paths is the same step: done in one, it is done in the other.

Every step says its `kind`, its `title` in the chapter, by language, the
question it opens on (`ask`), which the step before it ends on, and the
`cards` of the bank that what it says was taken from: a fact in a step is one
the bank has checked. What else it holds is its kind's own:

    read    `pages`, 3 to 7: {"title", "text"}, {"figure", "title", "text"},
            {"quote", "by"}, each with a drawing (`art`, an SVG) or without;
            `more`, a list of paragraphs, is said on the page read down only
    match   `pairs`, 4 to 6: [one, what goes with it, why]
    order   `items`, 4 to 6, in their right order: [what, its value], with
            `from` and `to`, what the top and the bottom are, and `why`
    sort    `sides`, two, and `items`, 5 to 8: [what, 0 or 1, why]
    guess   `items`, 2 to 4, as the day's estimates: {"id", "question",
            "value", "low", "high", "step", "unit", "line"}
    side    `items`, 1 to 3, as the day's claims: {"id", "question", "ask",
            "sides": [{"label", "title", "text"}, {…}]}
    spot    a text with something wrong in it: `look`, `from`, `head`, `lines`,
            and `marks`, 3 to 6: [the very words, why]
    talk    `who` and `turns`, 2 to 5: {"says", "replies": [[what, 0 or 1,
            what comes of it], …]}

Everything stands on one screen of the smallest phone, which is what the
lengths below are for. The app reads them in lib/paths/acts.dart; a kind a
build does not know, it leaves out of the chapter.
"""
from __future__ import annotations

import re
from functools import lru_cache

from parts import kit
from parts.explore import bank

NAME = re.compile(r"[a-z0-9]+(?:-[a-z0-9]+)*\Z")
COLOUR = re.compile(r"#[0-9a-fA-F]{6}\Z")
# What a drawing may not have in it: a script, something fetched, letters.
ART_NOT = re.compile(r"<script|<image|<text|<foreignObject|\bon\w+=|https?://(?!www\.w3\.org/2000/svg)|url\((?!#)", re.I)

TITLE, ASK = 34, 84

KINDS = ("read", "match", "order", "sort", "guess", "side", "spot", "talk", "page")
LOOKS = ("ad", "mail", "post", "news", "letter")

# The words the steps say of themselves, whatever is in them, and the most
# letters each may take. `{n}` is where a figure goes.
WORDS = {
    **{f"{k}.kind": 22 for k in KINDS},
    "match.how": 44, "order.how": 44, "sort.how": 44, "spot.how": 44, "talk.how": 44,
    "order.lock": 26, "spot.show": 30, "spot.miss": 44,
    "guess.slide": 44, "guess.lock": 26, "guess.said": 30, "guess.away": 30, "guess.exact": 24,
    "guess.closer": 44, "guess.first": 56, "guess.next": 30,
    "side.slide": 44, "side.place1": 40, "side.place2": 40, "side.place3": 40, "side.place4": 40, "side.place5": 40,
    "side.agree": 22, "side.disagree": 22, "side.forWord": 40, "side.againstWord": 40, "side.askWord": 26,
    "side.next": 30, "side.both": 30, "side.now": 50, "side.moved": 44, "side.lock": 26, "side.share": 40,
    "side.alone": 50, "side.first": 56,
}
PLACES = {"guess.said": "{n}", "guess.away": "{n}", "guess.closer": "{n}", "side.share": "{n}"}


def _many(value, where: str, least: int, most: int, what: str) -> list[str]:
    if not isinstance(value, list) or not least <= len(value) <= most:
        return [f"{where}: is a list of {least} to {most} {what}"]
    return []


def _art(art, where: str) -> list[str]:
    if art is None:
        return []
    if not isinstance(art, str) or not art.startswith("<svg ") or not art.endswith("</svg>") or "viewBox=" not in art:
        return [f"{where}: is a drawing written out, <svg … viewBox=…>…</svg>"]
    if len(art) > 12000 or ART_NOT.search(art):
        return [f"{where}: is up to 12,000 letters, with no script, no picture fetched and no text (letters are drawn as paths)"]
    return []


def _row(row, where: str, limits: tuple[int, ...], *, least: int | None = None) -> list[str]:
    """A list of words, each with the most letters it may take."""
    least = len(limits) if least is None else least
    if not isinstance(row, list) or not least <= len(row) <= len(limits):
        return [f"{where}: is a list of {least if least == len(limits) else f'{least} to {len(limits)}'} words"]
    out = []
    for i, (said, most) in enumerate(zip(row, limits)):
        out += kit.words(said, f"{where}[{i}]", most)
    return out


def _twice(values, where: str, what: str) -> list[str]:
    said = [kit.word_in(v, "en") for v in values]
    return [f"{where}: {v!r} is there twice, and {what}" for v in sorted({s for s in said if s and said.count(s) > 1})]


def _read(step: dict, where: str) -> list[str]:
    pages = step.get("pages")
    out = _many(pages, f"{where}.pages", 3, 7, "pages")
    if out:
        return out
    for i, page in enumerate(pages):
        at = f"{where}.pages[{i}]"
        if not isinstance(page, dict) or set(page) - {"title", "text", "figure", "quote", "by", "art", "more"}:
            out.append(f"{at}: is a title and a text; a figure and what it is; or a quote and who said it")
            continue
        out += kit.words(page.get("title"), f"{at}.title", 62, required=False)
        out += kit.words(page.get("figure"), f"{at}.figure", 9, required=False)
        out += kit.words(page.get("quote"), f"{at}.quote", 170, required=False)
        out += kit.words(page.get("by"), f"{at}.by", 60, required=False)
        # A page with a figure or a drawing on it has less room for words.
        most = 170 if "figure" in page or "quote" in page or "art" in page else 240
        out += kit.words(page.get("text"), f"{at}.text", most, required=False)
        out += _art(page.get("art"), f"{at}.art")
        # What the page read down goes on to say; the short pages leave it out.
        if "more" in page:
            more = page["more"]
            if not isinstance(more, list) or not 1 <= len(more) <= 4:
                out.append(f"{at}.more: is a list of 1 to 4 paragraphs")
            else:
                for n, said in enumerate(more):
                    out += kit.words(said, f"{at}.more[{n}]", 700)
        if "quote" in page:
            if "by" not in page:
                out.append(f"{at}: whose words these are goes in `by`")
            if "title" in page or "figure" in page:
                out.append(f"{at}: a quote stands alone, with a line of text under it at the most")
        elif "text" not in page:
            out.append(f"{at}: needs `text`")
        elif "title" not in page and "figure" not in page:
            out.append(f"{at}: needs a `title` or a `figure`")
    if isinstance(pages[0], dict) and "title" not in pages[0]:
        out.append(f"{where}.pages[0]: the first page has a title")
    return out


def _match(step: dict, where: str) -> list[str]:
    pairs = step.get("pairs")
    out = _many(pairs, f"{where}.pairs", 4, 6, "pairs")
    if out:
        return out
    for i, pair in enumerate(pairs):
        out += _row(pair, f"{where}.pairs[{i}]", (30, 58, 130))
    if not out:
        out += _twice([p[0] for p in pairs], where, "each has one place to go")
        out += _twice([p[1] for p in pairs], where, "each has one place to go")
    return out


def _order(step: dict, where: str) -> list[str]:
    items = step.get("items")
    out = kit.words(step.get("from"), f"{where}.from", 20) + kit.words(step.get("to"), f"{where}.to", 20)
    out += kit.words(step.get("why"), f"{where}.why", 190)
    many = _many(items, f"{where}.items", 4, 6, "things, in their right order")
    if many:
        return out + many
    for i, item in enumerate(items):
        out += _row(item, f"{where}.items[{i}]", (46, 14))
    if not out:
        out += _twice([i[0] for i in items], where, "each has one place")
        out += _twice([i[1] for i in items], where, "neither of the two comes first")
    return out


def _sort(step: dict, where: str) -> list[str]:
    sides, items = step.get("sides"), step.get("items")
    out = _row(sides, f"{where}.sides", (18, 18))
    many = _many(items, f"{where}.items", 5, 8, "things to throw to a side")
    if out or many:
        return out + many
    met = []
    for i, item in enumerate(items):
        at = f"{where}.items[{i}]"
        if not isinstance(item, list) or len(item) != 3 or item[1] not in (0, 1) or isinstance(item[1], bool):
            out.append(f"{at}: is [what, 0 or 1 for its side, why]")
            continue
        out += kit.words(item[0], f"{at}[0]", 110) + kit.words(item[2], f"{at}[2]", 150)
        met.append(item[1])
    if not out:
        if min(met.count(0), met.count(1)) * 4 < len(met):
            out.append(f"{where}.items: nearly all of them are of one side, and it is no question")
        if any(met[i : i + 4] == [met[i]] * 4 for i in range(len(met) - 3)):
            out.append(f"{where}.items: four in a row are of one side")
        out += _twice([i[0] for i in items], where, "each is asked once")
    return out


def _named(item, at: str, step: str, taken: dict) -> list[str]:
    """What is said on an item is kept, and counted, by its own name."""
    name = item.get("id")
    if not isinstance(name, str) or not NAME.match(name) or len(name) > 60:
        return [f"{at}: `id` is the name its answers are kept and counted by: small letters, digits and dashes"]
    if name in bank():
        return [f"{at}: `id` {name} is a card's, whose answers are its own"]
    if name in taken:
        return [f"{at}: `id` {name} is taken by {taken[name]}"]
    taken[name] = step
    return []


def _guess(step: dict, where: str, taken: dict) -> list[str]:
    items = step.get("items")
    out = _many(items, f"{where}.items", 2, 4, "numbers to guess")
    if out:
        return out
    needs, may = {"id", "question", "value", "low", "high", "line"}, {"step", "unit"}
    for i, item in enumerate(items):
        at = f"{where}.items[{i}]"
        if not isinstance(item, dict) or not needs <= set(item) or set(item) - needs - may:
            out.append(f"{at}: is {{{', '.join(sorted(needs))}}}, with a step and a unit if it has them")
            continue
        out += _named(item, at, where, taken)
        out += kit.words(item["question"], f"{at}.question", 96) + kit.words(item["line"], f"{at}.line", 130)
        out += kit.words(item.get("unit"), f"{at}.unit", 12, required=False)
        said = [item[k] for k in ("low", "value", "high")] + [item.get("step", 1)]
        if not all(isinstance(n, (int, float)) and not isinstance(n, bool) for n in said):
            out.append(f"{at}: `low`, `value`, `high` and `step` are numbers")
            continue
        low, value, high, by = said
        if not low <= value <= high or low >= high or by <= 0:
            out.append(f"{at}: `value` is between `low` and `high`, and `step` over nought")
            continue
        if not 8 <= (high - low) / by <= 1000:
            out.append(f"{at}: from `low` to `high` is {(high - low) / by:g} steps; 8 to 1,000 can be pulled to")
        if not 0.04 <= (value - low) / (high - low) <= 0.96:
            out.append(f"{at}: `value` is at the very end of the line, which gives it away")
    return out


def _side(step: dict, where: str, taken: dict) -> list[str]:
    items = step.get("items")
    out = _many(items, f"{where}.items", 1, 3, "claims")
    if out:
        return out
    for i, item in enumerate(items):
        at = f"{where}.items[{i}]"
        if not isinstance(item, dict) or not {"id", "question", "sides"} <= set(item) or set(item) - {"id", "question", "sides", "ask"}:
            out.append(f"{at}: is an id, a question, the two sides, and what to ask oneself after")
            continue
        out += _named(item, at, where, taken)
        out += kit.words(item["question"], f"{at}.question", 80) + kit.words(item.get("ask"), f"{at}.ask", 90, required=False)
        sides = item["sides"]
        if not isinstance(sides, list) or len(sides) != 2 or not all(isinstance(s, dict) and set(s) == {"label", "title", "text"} for s in sides):
            out.append(f"{at}.sides: is two of {{\"label\", \"title\", \"text\"}}, the one for it first")
            continue
        for n, side in enumerate(sides):
            out += kit.words(side["label"], f"{at}.sides[{n}].label", 22)
            out += kit.words(side["title"], f"{at}.sides[{n}].title", 46)
            out += kit.words(side["text"], f"{at}.sides[{n}].text", 230)
    return out


def _spot(step: dict, where: str) -> list[str]:
    out = []
    if step.get("look") not in LOOKS:
        out.append(f"{where}.look: is one of {', '.join(LOOKS)}")
    out += kit.words(step.get("from"), f"{where}.from", 32, required=False)
    out += kit.words(step.get("head"), f"{where}.head", 52, required=False)
    lines, marks = step.get("lines"), step.get("marks")
    many = _many(lines, f"{where}.lines", 2, 6, "lines") + _many(marks, f"{where}.marks", 3, 6, "things to find")
    if many:
        return out + many
    for i, line in enumerate(lines):
        out += kit.words(line, f"{where}.lines[{i}]", 150)
    for i, mark in enumerate(marks):
        out += _row(mark, f"{where}.marks[{i}]", (60, 130))
    if out:
        return out
    # In each language it is written in, the words to find are in the text,
    # once, in their order, and none over another.
    said = [step.get("head") or "", *lines]
    languages = {lang for v in said + [m[0] for m in marks] for lang, _ in kit.each_word(v)} - {"*"} or {"en"}
    for lang in sorted(languages):
        text = "\n".join(kit.word_in(v, lang) or "" for v in said)
        if len(text) > 400:
            out.append(f"{where}: is {len(text)} characters in {lang}; 400 stand on one screen")
        at = 0
        for i, mark in enumerate(marks):
            words = kit.word_in(mark[0], lang)
            if text.count(words) != 1:
                out.append(f"{where}.marks[{i}]: {words!r} is in the text {text.count(words)} times, and it is to be there once")
                continue
            found = text.index(words)
            if found < at:
                out.append(f"{where}.marks[{i}]: {words!r} comes before the one named ahead of it, or over it")
            at = found + len(words)
    return out


def _talk(step: dict, where: str) -> list[str]:
    out = kit.words(step.get("who"), f"{where}.who", 28)
    turns = step.get("turns")
    many = _many(turns, f"{where}.turns", 2, 5, "turns")
    if many:
        return out + many
    first = []
    for i, turn in enumerate(turns):
        at = f"{where}.turns[{i}]"
        if not isinstance(turn, dict) or set(turn) != {"says", "replies"}:
            out.append(f"{at}: is what they say, and the replies")
            continue
        out += kit.words(turn["says"], f"{at}.says", 130)
        replies = turn["replies"]
        many = _many(replies, f"{at}.replies", 2, 3, "replies")
        if many:
            out += many
            continue
        good = 0
        for n, reply in enumerate(replies):
            to = f"{at}.replies[{n}]"
            if not isinstance(reply, list) or len(reply) != 3 or reply[1] not in (0, 1) or isinstance(reply[1], bool):
                out.append(f"{to}: is [what to say, 1 for the best of them or 0, what comes of it]")
                continue
            out += kit.words(reply[0], f"{to}[0]", 92) + kit.words(reply[2], f"{to}[2]", 140)
            good += reply[1]
        if good != 1:
            out.append(f"{at}.replies: one of them is the best, and only one")
        else:
            first.append([r[1] for r in replies].index(1))
    if not out and len(first) > 2 and len(set(first)) == 1:
        out.append(f"{where}.turns: the best reply is always number {first[0] + 1}")
    return out


@lru_cache(maxsize=1)
def signs() -> tuple[str, ...]:
    """The small drawings a step can be told by (kStepSigns)."""
    text = (kit.ROOT / "lib" / "paths" / "act_icon.dart").read_text(encoding="utf-8")
    start = text.index("kStepSigns = {")
    return tuple(re.findall(r"^  '([a-z]+)':", text[start : text.index("\n};", start)], re.M))


def _page(step: dict, where: str) -> list[str]:
    """A page of ours that is the whole step (remote/pages/<id>/): it says how
    far the reader is, `Astute.at`, and that it is over, `Astute.done`."""
    from parts import pages

    out = []
    page = step.get("page")
    if page not in pages.ids():
        out.append(f"{where}.page: {page!r} is not one of remote/pages/ ({kit.listed(pages.ids()) or 'there are none'})")
    else:
        html = (pages.SOURCES / page / "page.html").read_text(encoding="utf-8")
        if "Astute.done(" not in html:
            out.append(f"{where}.page: {page} never says it is over (Astute.done), and a step waits for it")
        if step.get("count", 1) != 1 and "Astute.at(" not in html:
            out.append(f"{where}.count: {page} never says how far it is (Astute.at)")
        if step.get("scored") and not re.search(r"Astute\.done\([^)\s]", html):
            out.append(f"{where}.scored: {page} never says how many were right (Astute.done(right))")
    for key, low, high in (("count", 1, 12), ("minutes", 1, 15)):
        n = step.get(key, low)
        if not isinstance(n, int) or isinstance(n, bool) or not low <= n <= high:
            out.append(f"{where}.{key}: is a whole number, {low} to {high}")
    out += kit.words(step.get("says"), f"{where}.says", 22, required=False)
    if "sign" in step and step["sign"] not in signs():
        out.append(f"{where}.sign: is one of {kit.listed(signs())}")
    if "scored" in step and not isinstance(step["scored"], bool):
        out.append(f"{where}.scored: is true or false (whether it says how many were right)")
    return out


FIELDS = {
    "page": {"page", "count", "minutes", "says", "sign", "scored"},
    "read": {"pages", "source"}, "match": {"pairs"}, "order": {"items", "from", "to", "why"}, "sort": {"sides", "items"},
    "guess": {"items"}, "side": {"items"}, "spot": {"look", "from", "head", "lines", "marks"}, "talk": {"who", "turns"},
}


def _cards(cards, where: str) -> list[str]:
    """The cards its facts were taken from."""
    if not isinstance(cards, list) or not cards or len(set(map(str, cards))) != len(cards):
        return [f"{where}: is the cards of the bank that what it says was taken from, each once"]
    out = []
    for c in cards:
        if not isinstance(c, str) or c not in bank():
            out.append(f"{where}: {c!r} is not in tool/cards/bank/")
    return out


def _step(name: str, step, taken: dict) -> list[str]:
    where = f"steps.{name}"
    if not NAME.match(name) or len(name) > 48:
        return [f"{where}: its name is small letters, digits and dashes, 48 at the most"]
    if not isinstance(step, dict) or step.get("kind") not in KINDS:
        return [f"{where}: its `kind` is one of {', '.join(KINDS)}"]
    kind = step["kind"]
    out = [
        f"{where}: `{k}` is not read on a {kind}"
        for k in sorted(set(step) - {"kind", "title", "ask", "cards"} - FIELDS[kind]) if not k.startswith("_")
    ]
    out += kit.words(step.get("title"), f"{where}.title", TITLE) + kit.words(step.get("ask"), f"{where}.ask", ASK)
    # A page that shows a thing for itself takes it from nobody.
    if kind != "page" or "cards" in step:
        out += _cards(step.get("cards"), f"{where}.cards")
    out += kit.words(step.get("source"), f"{where}.source", 120, required=False)
    own = {"read": _read, "match": _match, "order": _order, "sort": _sort, "spot": _spot, "talk": _talk, "page": _page}
    if kind in own:
        return out + own[kind](step, where)
    return out + (_guess if kind == "guess" else _side)(step, where, taken)


@lru_cache(maxsize=1)
def names() -> frozenset[str]:
    """The steps a path can call by name."""
    import json

    path = kit.ROOT / "remote" / "steps.json"
    doc = json.loads(path.read_text(encoding="utf-8")) if path.is_file() else None
    all_ = (doc or {}).get("steps")
    return frozenset(all_) if isinstance(all_, dict) else frozenset()


def check(doc) -> list[str]:
    if doc is None:
        return []
    if not isinstance(doc, dict) or set(doc) - {"_", "words", "steps"}:
        return ["is {\"words\", \"steps\"}"]
    out = []
    words = doc.get("words", {})
    if not isinstance(words, dict):
        out.append("words: is an object, words by language under each name")
        words = {}
    for name, said in words.items():
        if name not in WORDS:
            out.append(f"words.{name}: is not one of {kit.listed(sorted(WORDS))}")
            continue
        out += kit.words(said, f"words.{name}", WORDS[name])
        if name in PLACES:
            out += [f"words.{name}: in {lang} says {PLACES[name]} somewhere" for lang, text in kit.each_word(said) if PLACES[name] not in text]
    steps = doc.get("steps", {})
    if not isinstance(steps, dict):
        return out + ["steps: is an object, a step under each name"]
    taken: dict = {}
    for name, step in steps.items():
        out += _step(name, step, taken)
    return out


def told(doc) -> list[str]:
    """The problems of the steps in [doc], written on their own to be looked
    at before they go in the document."""
    taken: dict = {}
    return [p for name, step in (doc.get("steps") or {}).items() for p in _step(name, step, taken)]
