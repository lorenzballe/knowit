"""Checks for the top slot: the `slot` field of the `three` section, which
plays the box at the top of Explore (Today's challenge) and at the top of
each subject's page (Today's three) per subject and per day
(lib/explore/blocks/bets/daily_slot.dart, docs/explore/daily.md).

The app reads a slot defensively: a format, a height or an `opens` it does
not know, a card it cannot find or that is not of the page's subject, are
passed over and the build's own day shown. That is exactly why each is
refused here: what the app would quietly pass over is what the person
writing the slot did not mean.

This module draws no block (it has no BLOCKS); bets.py calls `check` for the
`three` section's `slot`.
"""
from __future__ import annotations

import datetime
import json
import re
from functools import lru_cache
from pathlib import Path

from . import bets

ROOT = Path(__file__).resolve().parents[4]
BANK = ROOT / "tool" / "cards" / "bank"
VIDEO = ROOT / "lib" / "data" / "video_cards.dart"
MIX = ROOT / "lib" / "screens" / "mix_screen.dart"

FORMATS = ("quiz", "card", "story", "video", "link")
HEIGHTS = ("compact", "standard", "tall", "hero")
OPENS = ("card", "story", "video", "link")
LINKS = ("course", "book", "subject", "courses")
TEXTS = ("title", "subtitle", "line", "button")
KINDS = ("trueOrFalse", "pickOne", "number", "estimate")
DIFFICULTY = ("easy", "medium", "hard")
MOST = 8

SLOT_KEYS = {"picks", "height", *TEXTS}
PICK_KEYS = {
    "subject", "date", "from", "until", "weekdays", "format", "ids", "cards",
    "count", "filter", "height", "opens", "link", *TEXTS,
}
FILTER_KEYS = {"kinds", "difficulty", "subjects"}


@lru_cache(maxsize=1)
def cards() -> dict[str, tuple[str, dict]]:
    """Every card of the bank by id: its subject (its folder) and itself."""
    out: dict[str, tuple[str, dict]] = {}
    for path in sorted(BANK.glob("*/*.json")):
        card = json.loads(path.read_text(encoding="utf-8"))
        if isinstance(card, dict) and isinstance(card.get("id"), str):
            out[card["id"]] = (path.parent.name, card)
    return out


@lru_cache(maxsize=1)
def videos() -> dict[str, str]:
    """The video cards, by id: their subject (video_cards.dart)."""
    text = VIDEO.read_text(encoding="utf-8")
    return dict(re.findall(r"id:\s*'([^']+)',\s*subject:\s*'([^']+)'", text))


@lru_cache(maxsize=1)
def subjects() -> set[str]:
    return {p.name for p in BANK.iterdir() if p.is_dir()} | set(videos().values())


@lru_cache(maxsize=1)
def book_ids() -> set[str]:
    out = set()
    for _, card in cards().values():
        book = card.get("book")
        if isinstance(book, dict) and isinstance(book.get("id"), str):
            out.add(book["id"])
    return out


@lru_cache(maxsize=1)
def course_ids() -> set[str]:
    out = set()
    for path in (ROOT / "tool" / "courses" / "src").glob("*.json"):
        try:
            doc = json.loads(path.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            continue
        if isinstance(doc, dict) and isinstance(doc.get("id"), str):
            out.add(doc["id"])
    return out


@lru_cache(maxsize=1)
def mix_subjects() -> set[str]:
    if not MIX.exists():
        return set()
    return set(re.findall(r"MixSubject\(\s*'([^']+)'", MIX.read_text(encoding="utf-8")))


def _day(raw, where: str) -> list[str]:
    if not isinstance(raw, str):
        return [f"{where} is not a day as yyyy-mm-dd"]
    try:
        datetime.date.fromisoformat(raw)
    except ValueError:
        return [f"{where} {raw!r} is not a day as yyyy-mm-dd"]
    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", raw):
        return [f"{where} {raw!r} is not a day as yyyy-mm-dd"]
    return []


def _subject_of(cid: str) -> str | None:
    if cid in cards():
        return cards()[cid][0]
    return videos().get(cid)


def _check_card(cid, where: str, fmt: str, page: str | None) -> list[str]:
    """A card a pick names: found, live, of the page's subject on a
    subject's page, and one the format can play."""
    if not isinstance(cid, str) or not cid:
        return [f"{where}: {cid!r} is not a card id"]
    if cid in videos():
        if fmt != "video" and fmt != "card":
            return [f"{where}: {cid!r} is a video card, which a {fmt} slot cannot play"]
    elif cid not in cards():
        return [f"{where}: no card {cid!r} in the bank"]
    else:
        card = cards()[cid][1]
        if card.get("disabled"):
            return [f"{where}: card {cid!r} is retired"]
        if fmt == "video":
            return [f"{where}: card {cid!r} is no video card"]
        if fmt == "quiz" and bets.daily_kind(card) is None:
            return [f"{where}: card {cid!r} is not one a quiz plays: it takes {bets.FITS['three'][1]}"]
    subject = _subject_of(cid)
    if page not in (None, "all") and subject != page:
        return [f"{where}: card {cid!r} is of {subject}, never shown on {page}'s page"]
    return []


def _pages(raw) -> tuple[list[str], list[str]]:
    """The pages a pick is for, and what is wrong with how they are said."""
    def one(s) -> list[str]:
        if s in ("*", "all"):
            return []
        if not isinstance(s, str) or s not in subjects():
            return [f"subject {s!r} is not a subject ({', '.join(sorted(subjects()))}), '*' or 'all'"]
        return []

    if raw is None:
        return ["*"], []
    if isinstance(raw, list):
        if not raw:
            return [], ["subject is an empty list"]
        problems = [p for s in raw for p in one(s)]
        return [s for s in raw if isinstance(s, str)], problems
    return [raw] if isinstance(raw, str) else [], one(raw)


def check_pick(pick, where: str) -> list[str]:
    if not isinstance(pick, dict):
        return [f"{where} is not an object"]
    problems: list[str] = []
    for key in pick:
        if key.startswith("_"):
            continue
        if key not in PICK_KEYS:
            problems.append(f"{where}: {key!r} is not a field a pick reads ({', '.join(sorted(PICK_KEYS))})")
    pages, bad = _pages(pick.get("subject"))
    problems += [f"{where}: {p}" for p in bad]
    for key in ("date",):
        if key in pick:
            raw = pick[key]
            for i, d in enumerate(raw if isinstance(raw, list) else [raw]):
                problems += _day(d, f"{where}: date" + (f"[{i}]" if isinstance(raw, list) else ""))
    for key in ("from", "until"):
        if key in pick:
            problems += _day(pick[key], f"{where}: {key}")
    if isinstance(pick.get("from"), str) and isinstance(pick.get("until"), str) and pick["from"] > pick["until"]:
        problems.append(f"{where}: from {pick['from']} is after until {pick['until']}: it is never shown")
    if "weekdays" in pick:
        w = pick["weekdays"]
        if not isinstance(w, list) or not w or not all(bets._is_int(d) and 1 <= d <= 7 for d in w):
            problems.append(f"{where}: weekdays is not a list of days 1 (Monday) to 7 (Sunday)")
    fmt = pick.get("format", "quiz")
    if fmt not in FORMATS:
        problems.append(f"{where}: format {fmt!r} is not one the app plays ({', '.join(FORMATS)}); "
                        "the app would show its own day")
        fmt = "quiz"
    if "height" in pick and pick["height"] not in HEIGHTS:
        problems.append(f"{where}: height {pick['height']!r} is not one of {', '.join(HEIGHTS)}")
    if "opens" in pick and pick["opens"] not in OPENS:
        problems.append(f"{where}: opens {pick['opens']!r} is not one of {', '.join(OPENS)}")
    if "count" in pick and (not bets._is_int(pick["count"]) or not 1 <= pick["count"] <= MOST):
        problems.append(f"{where}: count is not a whole number from 1 to {MOST}")
    named: list[str] = []
    if "ids" in pick:
        ids = pick["ids"]
        if not isinstance(ids, list) or not ids:
            problems.append(f"{where}: ids is not a list of card ids")
        else:
            named += ids
    if "cards" in pick:
        cs = pick["cards"]
        if not isinstance(cs, list) or not cs:
            problems.append(f"{where}: cards is not a list of {{\"id\": ..., \"opens\": ...}}")
        else:
            for i, c in enumerate(cs):
                if not isinstance(c, dict) or set(c) - {"id", "opens"}:
                    problems.append(f"{where}: cards[{i}] is not {{\"id\": ..., \"opens\": ...}}")
                    continue
                if "opens" in c and c["opens"] not in OPENS:
                    problems.append(f"{where}: cards[{i}].opens {c['opens']!r} is not one of {', '.join(OPENS)}")
                named.append(c.get("id"))
    for page in pages:
        for cid in named:
            problems += _check_card(cid, f"{where}: ids", fmt, None if page == "*" else page)
    if len({str(c) for c in named}) != len(named):
        problems.append(f"{where}: names a card twice")
    if named and "filter" in pick:
        problems.append(f"{where}: names cards and a filter; the app reads the cards only")
    if "filter" in pick:
        f = pick["filter"]
        if not isinstance(f, dict):
            problems.append(f"{where}: filter is not an object")
        else:
            for key in f:
                if key not in FILTER_KEYS:
                    problems.append(f"{where}: filter.{key} is not one the app reads ({', '.join(sorted(FILTER_KEYS))})")
            if "kinds" in f and (not isinstance(f["kinds"], list) or not f["kinds"]
                                 or any(k not in KINDS for k in f["kinds"])):
                problems.append(f"{where}: filter.kinds is not a list of {', '.join(KINDS)}")
            d = f.get("difficulty")
            if d is not None and not (d in DIFFICULTY or (isinstance(d, list) and d and all(x in DIFFICULTY for x in d))):
                problems.append(f"{where}: filter.difficulty is not {', '.join(DIFFICULTY)} or a list of them")
            if "subjects" in f:
                s = f["subjects"]
                if not isinstance(s, list) or not all(x in subjects() for x in s):
                    problems.append(f"{where}: filter.subjects is not a list of subjects")
                elif any(p != "all" for p in pages):
                    problems.append(f"{where}: filter.subjects is read on Explore for every subject ('all') only")
    if fmt == "video" and not named:
        problems.append(f"{where}: a video slot names its video card (ids)")
    if fmt == "link":
        link = pick.get("link")
        if not isinstance(link, dict) or len(link) != 1 or next(iter(link)) not in LINKS:
            problems.append(f"{where}: link is not one of {{\"course\": id}}, {{\"book\": id}}, "
                            "{\"subject\": key}, {\"courses\": subject or 'all'}")
        else:
            kind, target = next(iter(link.items()))
            known = {
                "course": course_ids(),
                "book": book_ids(),
                "subject": subjects(),
                "courses": mix_subjects() | {"all"},
            }[kind]
            if known and target not in known:
                problems.append(f"{where}: link.{kind} {target!r} is none the app has")
    elif "link" in pick and pick.get("opens") != "link" and not any(
            isinstance(c, dict) and c.get("opens") == "link" for c in pick.get("cards") or []):
        problems.append(f"{where}: link is read only by format link, or a card that opens: link")
    for field in TEXTS:
        if field in pick:
            problems += [f"{where}: {p}" for p in bets._check_text(field, pick[field])]
    return problems


def check(section: dict) -> list[str]:
    slot = section.get("slot")
    if not isinstance(slot, dict):
        return ["slot is not an object"]
    problems: list[str] = []
    for key in slot:
        if key.startswith("_"):
            continue
        if key not in SLOT_KEYS:
            problems.append(f"slot.{key} is not a field the slot reads ({', '.join(sorted(SLOT_KEYS))})")
    if "height" in slot and slot["height"] not in HEIGHTS:
        problems.append(f"slot.height {slot['height']!r} is not one of {', '.join(HEIGHTS)}")
    for field in TEXTS:
        if field in slot:
            problems += [f"slot.{p}" for p in bets._check_text(field, slot[field])]
    if "picks" in slot:
        picks = slot["picks"]
        if not isinstance(picks, list):
            problems.append("slot.picks is not a list")
        else:
            for i, pick in enumerate(picks):
                problems += check_pick(pick, f"slot.picks[{i}]")
    return problems
