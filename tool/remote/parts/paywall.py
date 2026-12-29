"""The paywall from the server (remote/paywall.json): its look, the plan it
opens on, the RevenueCat offering it sells from, what its first screen shows
and names, and its headline by door.

    {"look": "c", "plan": "year", "offering": "winter",
     "points": ["ask", "books"],
     "cards": ["nature-2"], "courses": ["body-sleep"], "books": ["quiet"],
     "below": ["compare", "features", "science", "faq"],
     "reviews": [{"stars": 5, "quote": {"it": "…", "en": "…"}, "name": "…",
                  "store": "google", "original": "it"}],
     "headlines": {"*": {"title": {"en": "Know more by spring"},
                         "mark": {"en": "spring"},
                         "line": {"en": "Every card, every day."}},
                   "journey": {...}}}

Never a price, a free trial, a period or a discount: those are the store's,
through RevenueCat, and words that disagree with the store are refused. The
renewal terms under the button (Apple's 3.1.2) are the build's own words
and have no key here. `look` is one of the four the build carries
(PaywallRemote.looks); a door is the `source` the paywall is opened with
(`*` for every door a headline does not name). `points` are the things named
under the headline (PaywallRemote.things), in order; `cards`, `courses` and
`books` are what the hand over it is dealt from, one of each a day, in place
of the build's own lists: a card stands at the middle and is read whole, so
its question is short. `below` is what stands under the first screen
(PaywallRemote.under), in order; what must always be there (the plans, the
price and its terms, restoring a purchase, the way out) has no name here.
Layouts by audience as everywhere.

`reviews` are readers' own, left on a store under their name, and nothing
else ever: quoted as written, or translated with the language they were
written in (`original`). Invented or touched-up ones are against both
stores' rules and the law. Each shows on the phones of its own store.
"""
from __future__ import annotations

import re

from parts import kit
from parts.explore import bank
from parts.messages import books, courses

KEYS = ("look", "plan", "offering", "points", "cards", "courses", "books", "below", "reviews", "headlines")
REVIEW_KEYS = ("stars", "quote", "name", "store", "original")
# The most of a review the card it stands on holds, of a name, and the most
# reviews the row takes.
REVIEW = 240
NAME = 40
REVIEWS = 12
# The most a card at the middle of the hand can ask and still be read there,
# in its five short lines, and the most ids a list takes.
QUESTION = 60
MOST = 40
HEAD_KEYS = ("title", "mark", "line")
LIMITS = {"title": 80, "mark": 40, "line": 220}

# A door: the `source` the paywall is opened with, as the code passes it
# ("journey", "sixth card", "archive", "paths", "manage plan", "gift",
# "explore end", "book audio", "listen", …), or "*" for every door.
_DOOR = re.compile(r"^(\*|[a-z][a-z0-9 -]{0,40})$")

# Words that promise what only the store can: a price, a currency, free
# days, a discount. The store says them, in the reader's currency, with the
# terms Apple and Google require beside them.
_MONEY = re.compile(
    r"[$€£¥₹]|\d+\s*%|\b\d+[.,]\d{2}\b|\bfree\b|\bgratis\b|\bgratuit\w*|\bkostenlos\w*|\btrial\b"
    r"|\bdiscount\w*|\bsconto\b|\boff\b|\bprice\w*|\bprezz\w*|\bcents?\b|\beuro\w*|\bdollar\w*",
    re.I,
)


def _ids(value, where: str, known, what: str) -> list[str]:
    """A list of ids, each one of [known], none twice."""
    if not isinstance(value, list) or not value or not all(isinstance(v, str) for v in value):
        return [f"{where}: is a list of ids, at least one"]
    problems = [f"{where}: {v!r} is not {what} the app has" for v in value if v not in known]
    if len(set(value)) != len(value):
        problems.append(f"{where}: names one twice")
    if len(value) > MOST:
        problems.append(f"{where}: names {len(value)}; {MOST} is the most")
    return problems


def _hand(layout: dict, where: str) -> list[str]:
    """What the first screen shows and names."""
    problems = []
    if "points" in layout:
        problems += kit.name_list(layout["points"], kit.at(where, "points"), kit.screens("things"), empty_ok=False)
    if "cards" in layout:
        w = kit.at(where, "cards")
        cards = bank()
        problems += _ids(layout["cards"], w, cards, "a card")
        for cid in layout["cards"] if isinstance(layout["cards"], list) else []:
            card = cards.get(cid) if isinstance(cid, str) else None
            if card is None:
                continue
            if card["disabled"]:
                problems.append(f"{w}: {cid!r} is retired")
            if card["place"]:
                problems.append(f"{w}: {cid!r} is about a place, for the readers near it only")
            if len(card["question"]) > QUESTION:
                problems.append(f"{w}: {cid!r} asks {len(card['question'])} characters; the card in the hand reads {QUESTION}")
    if "courses" in layout:
        problems += _ids(layout["courses"], kit.at(where, "courses"), courses(), "a course")
    if "books" in layout:
        problems += _ids(layout["books"], kit.at(where, "books"), books(), "a book")
    return problems


def _reviews(value, where: str) -> list[str]:
    """Readers' reviews: each with its stars, its words, its name and its
    store, and the language it was written in once it is shown in others."""
    if not isinstance(value, list) or not value:
        return [f"{where}: is a list of real reviews; leave the key out while there are none"]
    problems = []
    if len(value) > REVIEWS:
        problems.append(f"{where}: holds {len(value)}; {REVIEWS} is the most")
    for i, review in enumerate(value):
        w = f"{where}[{i}]"
        if not isinstance(review, dict):
            problems.append(f"{w}: is {{\"stars\", \"quote\", \"name\", \"store\"}}")
            continue
        problems += [f"{w}: {k!r} is not a key of a review ({', '.join(REVIEW_KEYS)})" for k in review if k not in REVIEW_KEYS]
        stars = review.get("stars")
        if not isinstance(stars, int) or isinstance(stars, bool) or not 1 <= stars <= 5:
            problems.append(f"{w}.stars: is the stars it was given, 1 to 5")
        problems += kit.words(review.get("quote"), f"{w}.quote", REVIEW)
        name = review.get("name")
        if not isinstance(name, str) or not name.strip() or len(name) > NAME:
            problems.append(f"{w}.name: is the name it was left under, {NAME} characters at most")
        if review.get("store") not in kit.screens("reviewStores"):
            problems.append(f"{w}.store: is the store it was left on, {kit.listed(kit.screens('reviewStores'))}")
        original = review.get("original")
        if original is not None and (not isinstance(original, str) or not re.match(r"^[a-z]{2}$", original)):
            problems.append(f"{w}.original: is the language it was written in, like \"it\"")
        quote = review.get("quote")
        if original is None and isinstance(quote, dict) and len(quote) > 1:
            problems.append(f"{w}: is in {len(quote)} languages and does not say which it was written in (`original`)")
        for lang, text in kit.each_word(quote):
            if "placeholder" in text.lower():
                problems.append(f"{w}.quote.{lang}: is a stand-in, not a review")
    return problems


def _layout(layout: dict, where: str) -> list[str]:
    problems = [f"{kit.at(where, k)}: is not a key of the paywall's part ({', '.join(KEYS)}): prices, trials and terms are the store's" for k in layout if k not in KEYS]
    look = layout.get("look")
    if look is not None and look not in kit.screens("looks"):
        problems.append(f"{kit.at(where, 'look')}: is one of the paywall's looks, {kit.listed(kit.screens('looks'))}")
    plan = layout.get("plan")
    if plan is not None and plan not in ("year", "month"):
        problems.append(f"{kit.at(where, 'plan')}: is \"year\" or \"month\"")
    offering = layout.get("offering")
    if offering is not None and (not isinstance(offering, str) or not re.match(r"^[A-Za-z0-9_.\-]{1,64}$", offering)):
        problems.append(f"{kit.at(where, 'offering')}: is a RevenueCat offering's identifier, like \"winter\"")
    problems += _hand(layout, where)
    if "below" in layout:
        problems += kit.name_list(layout["below"], kit.at(where, "below"), kit.screens("under"), empty_ok=False)
    if "reviews" in layout:
        problems += _reviews(layout["reviews"], kit.at(where, "reviews"))
    heads = layout.get("headlines")
    if heads is not None:
        if not isinstance(heads, dict) or not heads:
            problems.append(f"{kit.at(where, 'headlines')}: is an object, a door (or \"*\") to its headline")
            heads = {}
        for door, head in heads.items():
            w = f"{kit.at(where, 'headlines')}.{door}"
            if not isinstance(door, str) or not _DOOR.match(door):
                problems.append(f"{w}: {door!r} is not a door: a paywall's source in lower case, like \"journey\" or \"sixth card\", or \"*\"")
            if not isinstance(head, dict):
                problems.append(f"{w}: is {{\"title\", \"mark\", \"line\"}}")
                continue
            problems += [f"{w}: {k!r} is not a key of a headline ({', '.join(HEAD_KEYS)})" for k in head if k not in HEAD_KEYS]
            problems += kit.words(head.get("title"), f"{w}.title", LIMITS["title"])
            for k in ("mark", "line"):
                if k in head:
                    problems += kit.words(head[k], f"{w}.{k}", LIMITS[k])
            for k in HEAD_KEYS:
                for lang, text in kit.each_word(head.get(k)):
                    if _MONEY.search(text):
                        problems.append(f"{w}.{k}.{lang}: says a price, free days or a discount ({_MONEY.search(text).group(0)!r}); only the store says those, beside its terms")
            mark = head.get("mark")
            for lang, text in kit.each_word(mark):
                title = kit.word_in(head.get("title"), "en" if lang == "*" else lang)
                if isinstance(title, str) and text not in title:
                    problems.append(f"{w}.mark.{lang}: {text!r} is not in the title {title!r}; the painted word is a word of the title")
    return problems


def check(doc) -> list[str]:
    return kit.layouts(doc, "paywall", _layout)
