"""Messages from the server (remote/messages.json): a banner, a card or a
sheet, placed on Today's finished day, Explore, Profile or the library; or,
as the app opens and is at rest (`open`), a sheet, a window with a picture and
up to three lines, or a whole page of ours (remote/pages/).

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
link goes to our own site only (https://astutetheapp.com/…). The words can
name what the app knows of the reader, `{until}`, `{left}`, `{streak}`,
`{read}`, `{days}`, `{month}`, `{year}` (kMessageValues). The app passes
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
        "audience", "subjects", "times", "everyDays", "priority", "dismissible", "name",
        "later", "points", "picture", "page")
LIMITS = {"kicker": 28, "title": 90, "body": 240, "button": 24, "later": 24}
# A window's: the title large, a line or two, and at most three things to say.
WINDOW = {"title": 60, "body": 170}
POINT = {"title": 60, "line": 120}
# What only a window has, and only a page.
ONLY = {"later": "window", "points": "window", "picture": "window", "page": "page"}
# The parts of an audience a build before these cannot read, and so lets
# nobody in by: what keeps such a build from showing the braces themselves.
SINCE = ("gift", "lapsed", "freeLeft", "doneToday", "doneDays", "streak", "read")
_NAMED = re.compile(r"\{([^{}]*)\}")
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


@lru_cache(maxsize=1)
def paths() -> frozenset[str]:
    """The paths there are, by the ids an action names them by: a subject's
    key, and `skill.<its key>` (pathById in lib/paths/paths.dart)."""
    doc = json.loads((kit.ROOT / "remote" / "paths.json").read_text(encoding="utf-8"))
    return frozenset(subjects()) | {f"skill.{k}" for k in (doc.get("skills") or {})}


@lru_cache(maxsize=1)
def lessons() -> set[str]:
    """Every lesson's id, as the courses' own sources have them."""
    out = set()
    for p in (kit.ROOT / "tool" / "courses" / "src").glob("*.json"):
        for part in json.loads(p.read_text(encoding="utf-8")).get("parts", []):
            out |= {lesson["id"] for lesson in part.get("lessons", [])}
    return out


@lru_cache(maxsize=1)
def founders() -> set[str]:
    """The people whose books the app has: the build's, and the server's."""
    from parts import people

    doc = json.loads((kit.ROOT / "remote" / "people.json").read_text(encoding="utf-8")) or {}
    added = doc.get("people") if isinstance(doc, dict) else None
    return people._built() | {p["id"] for p in added or [] if isinstance(p, dict) and "id" in p}


@lru_cache(maxsize=None)
def chapters(path: str) -> tuple[str, ...]:
    """The chapters of [path], by its action's id."""
    doc = json.loads((kit.ROOT / "remote" / "paths.json").read_text(encoding="utf-8"))
    kind, key = ("skills", path[6:]) if path.startswith("skill.") else ("subjects", path)
    return tuple(c["id"] for c in ((doc.get(kind) or {}).get(key) or {}).get("chapters", []))


@lru_cache(maxsize=1)
def tabs() -> tuple[str, ...]:
    return kit.dart_strings(str(kit.ROOT / "lib" / "widgets" / "remote_action.dart"), "names")


# The actions that open one thing, and so name it.
def acts(path: str) -> tuple[str, ...]:
    """The things to read and to do on [path], by their names in
    remote/steps.json."""
    doc = json.loads((kit.ROOT / "remote" / "paths.json").read_text(encoding="utf-8"))
    kind, key = ("skills", path[6:]) if path.startswith("skill.") else ("subjects", path)
    chapters = ((doc.get(kind) or {}).get(key) or {}).get("chapters", [])
    return tuple(s[5:] for c in chapters for s in c.get("steps", []) if isinstance(s, str) and s.startswith("step:"))


NAMED = ("card", "cards", "book", "course", "lesson", "subject", "path", "step", "person", "page", "tab")


def action(action, where: str) -> list[str]:
    """What a button, a section or a page opens."""
    actions = kit.messages("kMessageActions")
    if not isinstance(action, dict):
        return [f"{where}: is {{\"open\": …}}, one of {kit.listed(actions)}"]
    open_ = action.get("open")
    keys = ("open", "id", "url") + (("at", "title") if open_ == "cards" else ())
    problems = [f"{where}: {k!r} is not a key of an action ({', '.join(keys)})" for k in action if k not in keys]
    if open_ not in actions:
        return problems + [f"{where}.open: is one of {kit.listed(actions)}"]
    cid = action.get("id")
    if open_ in NAMED and not isinstance(cid, str):
        return problems + [f"{where}.id: names the {open_} to open"]
    if open_ in ("card", "cards"):
        deck = [i.strip() for i in cid.split(",")] if open_ == "cards" else [cid]
        for one in deck:
            c = bank().get(one)
            if c is None:
                problems.append(f"{where}.id: {one!r} is not in tool/cards/bank")
            elif c["disabled"]:
                problems.append(f"{where}.id: {one!r} is retired")
        at, title = action.get("at", 0), action.get("title")
        if isinstance(at, bool) or not isinstance(at, int) or not 0 <= at < len(deck):
            problems.append(f"{where}.at: is the card it opens on, from 0 to {len(deck) - 1}")
        if title is not None and (not isinstance(title, str) or not 0 < len(title) <= 40):
            problems.append(f"{where}.title: is what stands over the cards, up to 40 letters")
    elif open_ == "book" and cid not in books():
        problems.append(f"{where}.id: {cid!r} is not a book the app has")
    elif open_ == "course" and cid not in courses():
        problems.append(f"{where}.id: {cid!r} is not a course the app has")
    elif open_ in ("subject", "courses") and cid is not None and cid not in subjects():
        problems.append(f"{where}.id: {cid!r} is not a subject ({kit.listed(sorted(subjects()))})")
    elif open_ == "lesson" and cid not in lessons():
        problems.append(f"{where}.id: {cid!r} is not a lesson of a course the app has")
    elif open_ == "person" and cid not in founders():
        problems.append(f"{where}.id: {cid!r} is not one of the founders ({kit.listed(founders())})")
    elif open_ in ("path", "step"):
        path, _, inside = cid.partition("/")
        if path not in paths():
            problems.append(f"{where}.id: {path!r} is not a path (a subject's key, or skill.<its key>)")
        elif open_ == "path" and inside and inside not in chapters(path):
            problems.append(f"{where}.id: {inside!r} is not a chapter of {path} ({kit.listed(chapters(path))})")
        elif open_ == "step" and not inside:
            problems.append(f"{where}.id: names a step after its path, {path}/<the step's id>")
        elif open_ == "step" and not re.search(r"[./]", inside) and inside.removeprefix("step:") not in acts(path):
            problems.append(f"{where}.id: {inside!r} is not a step of {path} ({kit.listed(acts(path)) or 'it has none to read or to do'})")
    elif open_ == "tab" and cid not in tabs():
        problems.append(f"{where}.id: {cid!r} is not a tab ({kit.listed(tabs())})")
    elif open_ == "page":
        problems += _page(cid, f"{where}.id")
    if open_ == "url":
        url = action.get("url")
        u = urlparse(url) if isinstance(url, str) else None
        if u is None or u.scheme != "https" or u.netloc not in (HOST, f"www.{HOST}"):
            problems.append(f"{where}.url: is a page of our own site, https://{HOST}/…; a message never sends a reader anywhere else")
    return problems


def _page(page, where: str) -> list[str]:
    from parts import pages

    if page in pages.ids():
        return []
    return [f"{where}: {page!r} is not one of remote/pages/ ({kit.listed(pages.ids()) or 'there are none'})"]


def _values(m: dict, w: str) -> list[str]:
    """The names in braces: ones the app fills in, and never before a build
    that would write the braces out."""
    values = kit.messages("kMessageValues")
    said = [text for k in ("kicker", "title", "body", "button", "later") for _, text in kit.each_word(m.get(k))]
    points = m.get("points") if isinstance(m.get("points"), list) else []
    said += [text for p in points if isinstance(p, dict) for k in POINT for _, text in kit.each_word(p.get(k))]
    named = {n for text in said for n in _NAMED.findall(text)}
    problems = [f"{w}: {{{n}}} is not something the app fills in ({kit.listed(f'{{{v}}}' for v in values)})" for n in sorted(named - set(values))]
    audience = m.get("audience") if isinstance(m.get("audience"), dict) else {}
    new = m.get("place") == "open" or m.get("style") in ("window", "page") or any(k in audience for k in SINCE) or "minBuild" in audience
    if named and not new:
        problems.append(f"{w}: an older build would write the braces out: say who it is for by one of {kit.listed(SINCE)}, or by minBuild")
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
    rises = kit.messages("kMessageRises")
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
        if m.get("place") == "open" and style in styles and style not in rises:
            problems.append(f"{w}: as the app opens a message rises over it: {kit.listed(rises)}")
        if m.get("place") != "open" and style in ("window", "page"):
            problems.append(f"{w}: a {style} comes as the app opens: `place` is `open`")
        problems += kit.words(m.get("title"), f"{w}.title", LIMITS["title"])
        for k, whose in ONLY.items():
            if k in m and style != whose:
                problems.append(f"{w}.{k}: only a {whose} has one")
        for k in ("kicker", "body", "button", "later"):
            if k in m:
                problems += kit.words(m[k], f"{w}.{k}", LIMITS[k])
        for kind, room, instead in (("banner", BANNER, "make it a card"), ("window", WINDOW, "say the rest in its `points`")):
            for k, limit in room.items() if style == kind else ():
                for lang, text in kit.each_word(m.get(k)):
                    if len(text) > limit:
                        problems.append(f"{w}.{k}.{lang}: a {kind} holds {limit} characters here ({len(text)}); {instead}")
        if style == "page":
            problems += _page(m.get("page"), f"{w}.page")
        if "points" in m:
            points = m["points"]
            if not isinstance(points, list) or not 1 <= len(points) <= 3:
                problems.append(f"{w}.points: is one to three things to say, each a title and a line")
            else:
                for n, point in enumerate(points):
                    if not isinstance(point, dict) or set(point) - set(POINT):
                        problems.append(f"{w}.points[{n}]: is {{\"title\": …, \"line\": …}}")
                        continue
                    problems += kit.words(point.get("title"), f"{w}.points[{n}].title", POINT["title"])
                    problems += kit.words(point.get("line"), f"{w}.points[{n}].line", POINT["line"], required=False)
        if "picture" in m:
            u = urlparse(m["picture"]) if isinstance(m["picture"], str) else None
            if u is None or u.scheme != "https" or u.netloc not in (HOST, f"www.{HOST}"):
                problems.append(f"{w}.picture: is a picture of our own site, https://{HOST}/…")
        problems += _values(m, w)
        if "button" in m and "action" not in m:
            problems.append(f"{w}.button: a button needs an action to open")
        if "action" in m:
            problems += action(m["action"], f"{w}.action")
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
        if style in rises and m.get("dismissible") is False:
            problems.append(f"{w}: a {style} can always be closed; leave dismissible out")
        if m.get("place") == "open" and "audience" not in m and "times" not in m:
            problems.append(f"{w}: what rises over the app is for somebody, or for so many times: `audience` or `times`")
    return problems
