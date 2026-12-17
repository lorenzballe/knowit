"""Messages from the server (remote/messages.json): a banner, a card or a
sheet, placed on Today's finished day, Explore, Profile or the library.

    {"messages": [
      {"id": "winter-books", "place": "explore", "style": "card",
       "subject": "history",
       "kicker": {"en": "This week"},
       "title": {"en": "Three books for the long nights", "it": "…"},
       "body": {"en": "…"},
       "button": {"en": "Open the library"},
       "action": {"open": "library"},
       "audience": {"from": "2026-12-20", "until": "2027-01-06", "plus": false},
       "subjects": ["history", "art"],
       "times": 3, "everyDays": 2, "priority": 10, "dismissible": true}]}

Where (kMessagePlaces), how (kMessageStyles) and what a button opens
(kMessageActions) are read from lib/remote/remote_messages.dart. An action
that names a card, a book, a course or a subject is held to what there is:
the bank's cards, the books (the bank's and the server's), the subjects. A
link goes to our own site only (https://astutetheapp.com/…). The app passes
over a message it cannot show whole; this is stricter, so nothing is
written that a phone would quietly drop.
"""
from __future__ import annotations

import json
import re
from functools import lru_cache
from urllib.parse import urlparse

from parts import kit
from parts.app import check_audience
from parts.explore import bank, subjects

KEYS = ("id", "place", "style", "subject", "kicker", "title", "body", "button", "action",
        "audience", "subjects", "times", "everyDays", "priority", "dismissible", "name")
LIMITS = {"kicker": 28, "title": 90, "body": 240, "button": 24}
# A banner's room: a title and a line in two lines each.
BANNER = {"title": 70, "body": 120}
MOST = 40
HOST = "astutetheapp.com"


@lru_cache(maxsize=1)
def books() -> set[str]:
    """Every book's id: the bank's (a card's `book`) and the server's."""
    out = set()
    for path in sorted((kit.ROOT / "tool" / "cards" / "bank").glob("*/*.json")):
        book = json.loads(path.read_text(encoding="utf-8")).get("book")
        if isinstance(book, dict) and isinstance(book.get("id"), str):
            out.add(book["id"])
    remote = kit.ROOT / "remote" / "books"
    if remote.is_dir():
        out |= {p.name for p in remote.iterdir() if p.is_dir()}
    return out


@lru_cache(maxsize=1)
def courses() -> set[str]:
    """Every course's id, as the courses' own bundle has them
    (tool/courses/src/, bundled into lib/data/embedded_courses.dart)."""
    out = {p.stem for p in (kit.ROOT / "tool" / "courses" / "src").glob("*.json")}
    text = (kit.ROOT / "lib" / "data" / "embedded_courses.dart").read_text(encoding="utf-8")
    start, end = text.find("r\'\'\'\n"), text.rfind("\'\'\';")
    if start >= 0 and end > start:
        doc = json.loads(text[start + 5:end])
        out |= {c["id"] for c in doc.get("courses", []) if isinstance(c, dict) and "id" in c}
    return out


def _action(action, where: str) -> list[str]:
    actions = kit.messages("kMessageActions")
    if not isinstance(action, dict):
        return [f"{where}: is {{\"open\": …}}, one of {kit.listed(actions)}"]
    problems = [f"{where}: {k!r} is not a key of an action (open, id, url)" for k in action if k not in ("open", "id", "url")]
    open_ = action.get("open")
    if open_ not in actions:
        return problems + [f"{where}.open: is one of {kit.listed(actions)}"]
    cid = action.get("id")
    if open_ in ("card", "book", "course", "subject") and not isinstance(cid, str):
        return problems + [f"{where}.id: names the {open_} to open"]
    if open_ == "card":
        c = bank().get(cid)
        if c is None:
            problems.append(f"{where}.id: {cid!r} is not in tool/cards/bank")
        elif c["disabled"]:
            problems.append(f"{where}.id: {cid!r} is retired")
    elif open_ == "book" and cid not in books():
        problems.append(f"{where}.id: {cid!r} is not a book the app has")
    elif open_ == "course" and cid not in courses():
        problems.append(f"{where}.id: {cid!r} is not a course the app has")
    elif open_ in ("subject", "courses") and cid is not None and cid not in subjects():
        problems.append(f"{where}.id: {cid!r} is not a subject ({kit.listed(sorted(subjects()))})")
    if open_ == "url":
        url = action.get("url")
        u = urlparse(url) if isinstance(url, str) else None
        if u is None or u.scheme != "https" or u.netloc not in (HOST, f"www.{HOST}"):
            problems.append(f"{where}.url: is a page of our own site, https://{HOST}/…; a message never sends a reader anywhere else")
    return problems


def check(doc) -> list[str]:
    if doc is None:
        return []
    if not isinstance(doc, dict) or set(doc) - {"messages", "_"}:
        return ["is {\"messages\": [...]} (and a note in \"_\"), or null for none"]
    msgs = doc.get("messages", [])
    if not isinstance(msgs, list):
        return ["messages: is a list of messages"]
    if len(msgs) > MOST:
        return [f"messages: holds {len(msgs)}; at most {MOST} — take down the ones that are over"]
    places, styles = kit.messages("kMessagePlaces"), kit.messages("kMessageStyles")
    problems, ids = [], set()
    for i, m in enumerate(msgs):
        w = f"messages[{i}]"
        if not isinstance(m, dict):
            problems.append(f"{w}: is an object")
            continue
        if kit.is_id(m.get("id")):
            w = f"messages.{m['id']}"
            if m["id"] in ids:
                problems.append(f"{w}: the id is taken by another message")
            ids.add(m["id"])
        else:
            problems.append(f"{w}.id: is its own name, lower-case words joined by hyphens (it counts what a reader saw)")
        problems += [f"{w}: {k!r} is not a key of a message ({', '.join(KEYS)})" for k in m if k not in KEYS]
        if m.get("place") not in places:
            problems.append(f"{w}.place: is one of {kit.listed(places)}")
        style = m.get("style", "card")
        if style not in styles:
            problems.append(f"{w}.style: is one of {kit.listed(styles)}")
        problems += kit.words(m.get("title"), f"{w}.title", LIMITS["title"])
        for k in ("kicker", "body", "button"):
            if k in m:
                problems += kit.words(m[k], f"{w}.{k}", LIMITS[k])
        if style == "banner":
            for k, limit in BANNER.items():
                for lang, text in kit.each_word(m.get(k)):
                    if len(text) > limit:
                        problems.append(f"{w}.{k}.{lang}: a banner holds {limit} characters here ({len(text)}); make it a card")
        if "button" in m and "action" not in m:
            problems.append(f"{w}.button: a button needs an action to open")
        if "action" in m:
            problems += _action(m["action"], f"{w}.action")
        subject = m.get("subject")
        if subject is not None and subject not in subjects():
            problems.append(f"{w}.subject: {subject!r} is not a subject ({kit.listed(sorted(subjects()))})")
        if "subjects" in m:
            problems += kit.name_list(m["subjects"], f"{w}.subjects", sorted(subjects()), empty_ok=False)
        problems += check_audience(m.get("audience"), f"{w}.audience")
        for k, low, high in (("times", 1, 365), ("everyDays", 1, 365), ("priority", -100, 100)):
            if k in m and (not isinstance(m[k], int) or isinstance(m[k], bool) or not low <= m[k] <= high):
                problems.append(f"{w}.{k}: is a whole number, {low} to {high}")
        if "dismissible" in m and not isinstance(m["dismissible"], bool):
            problems.append(f"{w}.dismissible: is true or false")
        if style == "sheet" and m.get("dismissible") is False:
            problems.append(f"{w}: a sheet can always be closed; leave dismissible out")
    return problems
