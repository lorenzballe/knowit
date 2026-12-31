"""The steps of the paths that are not cards (remote/steps.json): one told a
screen at a time, something short to read, and things to do with the hands;
and the questions the chapters end on.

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

    story   `screens`, 2 to 40, in order, a notch each at the top of the page,
            and anything on each (_screen, below): a `picture`, a `figure`, a
            `title` and `text`, somebody's words (`quote`, `by`), how a whole
            divides (`parts`), what to keep (`points`), a `card` of the
            bank's, a question (`ask`). Builds that cannot tell one leave it
            out: a chapter has it in its `walk`, not in its `steps`
            (parts/paths.py)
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

`asks` is what the chapters end on, by the chapter's id, the same for every
path that has it: from 3 to 30 questions, each with its answers, the right one
and why. The app takes as many as `path.questions` says, others each time;
a chapter without any is asked from its cards.

    "asks": {"prices": [{"question": "…", "answers": ["…", "…", "…"],
                         "right": 1, "why": "…", "source": "…"}, …]}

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

KINDS = ("story", "read", "match", "order", "sort", "guess", "side", "spot", "talk", "page")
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
    "story.guess": 30, "story.said": 40, "story.answers": 30, "story.score": 20, "story.keep": 30, "story.next": 26, "story.more": 34,
    "check.kicker": 30, "check.again": 40,
}
PLACES = {"guess.said": "{n}", "guess.away": "{n}", "guess.closer": "{n}", "side.share": "{n}",
          "story.said": "{answer}", "story.next": "{step}"}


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


# What a page of a read may have.
PAGE = {"title", "text", "figure", "quote", "by", "art", "more", "picture", "light", "own", "kicker", "yes", "no", "coloured"}


def _read(step: dict, where: str) -> list[str]:
    """A short read: its pages, each a screen; what it asks, each question
    `before` the page that tells; and what there is to keep of it."""
    pages = step.get("pages")
    out = _many(pages, f"{where}.pages", 3, 7, "pages")
    if out:
        return out
    for i, page in enumerate(pages):
        at = f"{where}.pages[{i}]"
        if not isinstance(page, dict) or set(page) - PAGE:
            out.append(f"{at}: is a title and a text; a figure and what it is; or a quote and who said it")
            continue
        out += kit.words(page.get("title"), f"{at}.title", 62, required=False)
        out += kit.words(page.get("figure"), f"{at}.figure", 9, required=False)
        out += kit.words(page.get("quote"), f"{at}.quote", 170, required=False)
        out += kit.words(page.get("by"), f"{at}.by", 60, required=False)
        for key in ("kicker", "yes", "no"):
            out += kit.words(page.get(key), f"{at}.{key}", SCREEN[key], required=False)
        for key in ("picture", "light"):
            if key in page:
                out += _light(page[key], f"{at}.{key}")
        for key in ("own", "coloured"):
            if key in page and not isinstance(page[key], bool):
                out.append(f"{at}.{key}: is true or false")
        if sum(k in page for k in ("picture", "art", "figure")) > 1:
            out.append(f"{at}: shows one thing, a picture, a drawing or a figure")
        # A page with something to look at has less room for words.
        most = 170 if {"figure", "quote", "art", "picture"} & set(page) else 240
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
    if "points" in step:
        out += _lines(step["points"], f"{where}.points", 130, 5)
    asks = step.get("asks", [])
    many = _many(asks, f"{where}.asks", 1, 6, "questions, each `before` the page that tells") if "asks" in step else []
    told = []
    for i, ask in enumerate([] if many else asks):
        at = f"{where}.asks[{i}]"
        before = ask.get("before") if isinstance(ask, dict) else None
        if not isinstance(before, int) or isinstance(before, bool) or not 1 <= before <= len(pages):
            many.append(f"{at}.before: is the page that tells, 1 to {len(pages)}")
            continue
        many += _ask({k: v for k, v in ask.items() if k != "before"}, at)
        if "why" not in ask:
            told.append(before)
    many += [f"{where}.asks: page {n} is asked for twice, and tells one of them" for n in sorted({n for n in told if told.count(n) > 1})]
    return out + many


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


# The pictures of the screens: only light, coloured by the app, or in their own.
STORY = re.compile(r"(?:[a-z0-9-]+/)+[a-z0-9-]+-([0-9a-f]{8})\.webp\Z")
# What a screen may have, and the most letters of its words.
SCREEN = {"kicker": 40, "title": 72, "yes": 60, "no": 60, "figure": 9, "quote": 260, "by": 90, "source": 170, "go": 30}
ASKED = {"question": 200, "then": 150, "why": 330, "source": 170}


def _ask(ask, where: str, *, why: bool = False) -> list[str]:
    """A question and its answers; [why], one that says why itself."""
    if not isinstance(ask, dict) or set(ask) - {*ASKED, "answers", "right"}:
        return [f"{where}: is a question, its answers, the right one, and why"]
    out = kit.words(ask.get("question"), f"{where}.question", ASKED["question"])
    for key in ("then", "why", "source"):
        out += kit.words(ask.get(key), f"{where}.{key}", ASKED[key], required=why and key == "why")
    answers = ask.get("answers")
    bad = _many(answers, f"{where}.answers", 2, 4, "answers")
    if bad:
        return out + bad
    for i, a in enumerate(answers):
        out += kit.words(a, f"{where}.answers[{i}]", 80)
    if not out:
        out += _twice(answers, f"{where}.answers", "only one of them is the right one")
    right = ask.get("right")
    if not isinstance(right, int) or isinstance(right, bool) or not 0 <= right < len(answers):
        out.append(f"{where}.right: is which answer it is, 0 to {len(answers) - 1}")
    return out


def _light(ref, where: str) -> list[str]:
    from parts import paths

    named = STORY.match(ref) if isinstance(ref, str) else None
    if named is None:
        return [f"{where}: a picture, steps/<name>-<the first 8 of its SHA-256>.webp"]
    return paths.picture(ref, where, named[1], (0.3, 3.2), 640)


def _lines(value, where: str, most: int, many: int) -> list[str]:
    """One paragraph or several."""
    if not isinstance(value, list):
        return kit.words(value, where, most)
    out = _many(value, where, 1, many, "paragraphs")
    for i, one in enumerate([] if out else value):
        out += kit.words(one, f"{where}[{i}]", most)
    return out


def _screen(screen, where: str) -> list[str]:
    known = {*SCREEN, "text", "points", "parts", "picture", "light", "own", "art", "card", "ask", "coloured"}
    if not isinstance(screen, dict) or not screen or set(screen) - known:
        extra = kit.listed(sorted(set(screen) - known)) if isinstance(screen, dict) else ""
        return [f"{where}: is what is on it, some of {kit.listed(sorted(known))}" + (f" ({extra} is not)" if extra else "")]
    out = []
    for key, most in SCREEN.items():
        out += kit.words(screen.get(key), f"{where}.{key}", most, required=False)
    if "text" in screen:
        out += _lines(screen["text"], f"{where}.text", 420, 4)
    if "points" in screen:
        out += _lines(screen["points"], f"{where}.points", 130, 5)
    if "ask" in screen:
        out += _ask(screen["ask"], f"{where}.ask")
        if set(screen) - {"ask", "kicker"}:
            out.append(f"{where}: a question stands alone on its screen; what it needs is asked in it")
    if "card" in screen:
        out += _cards([screen["card"]], f"{where}.card")
        if set(screen) != {"card"}:
            out.append(f"{where}: a card stands alone on its screen")
    for key in ("picture", "light"):
        if key in screen:
            out += _light(screen[key], f"{where}.{key}")
    out += _art(screen.get("art"), f"{where}.art")
    if sum(k in screen for k in ("picture", "art", "figure")) > 1:
        out.append(f"{where}: shows one thing, a picture, a drawing or a figure")
    if "parts" in screen:
        parts = screen["parts"]
        bad = _many(parts, f"{where}.parts", 2, 5, "parts of a whole: [what, what is said of it, of 100, whether it is the one]")
        out += bad
        for i, p in enumerate([] if bad else parts):
            at = f"{where}.parts[{i}]"
            if not isinstance(p, list) or not 3 <= len(p) <= 4 or isinstance(p[2], bool) or not isinstance(p[2], (int, float)) or not 0 <= p[2] <= 100:
                out.append(f"{at}: is [what, what is said of it, of 100, whether it is the one]")
                continue
            out += kit.words(p[0], f"{at}[0]", 44) + kit.words(p[1], f"{at}[1]", 14)
    if "quote" in screen and "by" not in screen:
        out.append(f"{where}: whose words these are goes in `by`")
    for key in ("own", "coloured"):
        if key in screen and not isinstance(screen[key], bool):
            out.append(f"{where}.{key}: is true or false")
    return out


def _story(step: dict, where: str) -> list[str]:
    screens = step.get("screens")
    out = _many(screens, f"{where}.screens", 2, 40, "screens")
    if out:
        return out
    for i, screen in enumerate(screens):
        out += _screen(screen, f"{where}.screens[{i}]")
    if out:
        return out
    for i, screen in enumerate(screens):
        tells = "yes" in screen or "no" in screen
        asked = i > 0 and "ask" in screens[i - 1] and "why" not in screens[i - 1]["ask"]
        if tells and not asked:
            out.append(f"{where}.screens[{i}]: `yes` and `no` are said after a question that does not say why itself")
        if tells and not ("yes" in screen and "no" in screen):
            out.append(f"{where}.screens[{i}]: has both `yes` and `no`, for who had it right and for who had not")
    if "ask" in screens[-1] and "why" not in screens[-1]["ask"]:
        out.append(f"{where}: ends on a question nobody answers")
    return out


def _asks(asks) -> list[str]:
    """What the chapters end on."""
    if not isinstance(asks, dict):
        return ["asks: is an object, a list of questions under each chapter's id"]
    known = _chapters()
    out = []
    for chapter, all_ in asks.items():
        where = f"asks.{chapter}"
        if chapter not in known:
            out.append(f"{where}: no path has a chapter called that (remote/paths.json)")
        bad = _many(all_, where, 3, 30, "questions")
        out += bad
        for i, one in enumerate([] if bad else all_):
            out += _ask(one, f"{where}[{i}]", why=True)
        if not bad and not out:
            out += _twice([a["question"] + str(kit.word_in(a.get("then"), "en") or "") if isinstance(a["question"], str) else a["question"] for a in all_], where, "each is asked once")
    return out


@lru_cache(maxsize=1)
def _chapters() -> frozenset[str]:
    import json

    path = kit.ROOT / "remote" / "paths.json"
    doc = json.loads(path.read_text(encoding="utf-8")) if path.is_file() else {}
    return frozenset(
        c["id"] for group in ("subjects", "skills") for p in (doc.get(group) or {}).values()
        for c in p.get("chapters") or () if isinstance(c, dict) and "id" in c)


FIELDS = {
    "story": {"screens"},
    "page": {"page", "count", "minutes", "says", "sign", "scored"},
    "read": {"pages", "source", "asks", "points"}, "match": {"pairs"}, "order": {"items", "from", "to", "why"}, "sort": {"sides", "items"},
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
    own = {"story": _story, "read": _read, "match": _match, "order": _order, "sort": _sort, "spot": _spot, "talk": _talk, "page": _page}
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
    if not isinstance(doc, dict) or set(doc) - {"_", "words", "steps", "asks"}:
        return ["is {\"words\", \"steps\", \"asks\"}"]
    out = _asks(doc["asks"]) if "asks" in doc else []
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
