"""Today, played by hand from the server (remote/today.json): for a date,
and for the readers an audience and their subjects let in, which cards the
day's deck holds, in what order, and how each is shown.

    {"days": [
      {"date": "2026-12-24",
       "name": "christmas-eve",
       "audience": {"languages": ["it", "en"]},
       "subjects": ["history", "science"],
       "cards": [
         {"id": "video-eratosthenes", "present": "video"},
         {"dealt": true},
         {"id": "economics-corruption-2", "present": "story"},
         {"dealt": true, "present": "full",
          "cover": {"title": {"en": "…", "it": "…"}, "button": {"en": "Begin"}}},
         {"dealt": true}]}]}

A slot is a card of the bank by id (or a string, the id alone), or
`{"dealt": true}`: the next card of the reader's own deal. `present` is
`card` (the default), `full`, `story` or `video`; `video` plays the card's
own film (a video card's id) or the one `film` names — a video card's id,
or a film on the site, `{"file", "languages", "seconds", "ground",
"posterAt"}`, whose files are in web/cards/video/. The app is in
lib/remote/today_plan.dart; docs/REMOTE.md, "`today`", says it all in words.

The app takes what it can and passes over the rest, a slot at a time; this
is stricter, so a typo is caught here rather than shown as a plain day.
"""
from __future__ import annotations

import re
from functools import lru_cache
from pathlib import Path

from parts.app import LANGUAGES, _day, check_audience
from parts.explore import bank, subjects

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent.parent
VIDEO_CARDS = ROOT / "lib" / "data" / "video_cards.dart"
FILMS = ROOT / "web" / "cards" / "video"

# The fewest and the most cards a day played by hand holds (kPlanLeast,
# kPlanMost in lib/remote/today_plan.dart): much of the app counts the day
# as five, so a day is never longer.
LEAST, MOST = 3, 5
MODES = ("card", "full", "story", "video")
DAY_KEYS = ("date", "dates", "name", "audience", "subjects", "cards")
SLOT_KEYS = ("id", "dealt", "present", "film", "cover")
COVER_KEYS = ("title", "kicker", "button")
FILM_KEYS = ("file", "languages", "seconds", "ground", "posterAt", "subject", "title")
# How long each of the cover's words may be, in characters: the title is
# set large on the card, the kicker is a chip, the button one word or two.
COVER_MAX = {"title": 140, "kicker": 28, "button": 18}


@lru_cache(maxsize=1)
def video_cards() -> set[str]:
    """The ids of the video cards the build has (kVideoCards)."""
    text = VIDEO_CARDS.read_text(encoding="utf-8")
    return set(re.findall(r"id:\s*'(video-[a-z0-9-]+)'", text))


def _words(value, where: str, limit: int) -> list[str]:
    if not isinstance(value, dict) or not value:
        return [f"{where}: is words by language, like {{\"en\": \"…\", \"it\": \"…\"}}"]
    problems = []
    for lang, text in value.items():
        if lang not in LANGUAGES:
            problems.append(f"{where}: {lang!r} is not one of the app's languages ({', '.join(LANGUAGES)})")
        elif not isinstance(text, str) or not text.strip():
            problems.append(f"{where}.{lang}: is the words, not empty")
        elif len(text) > limit:
            problems.append(f"{where}.{lang}: is {len(text)} characters; at most {limit}")
    if "en" not in value:
        problems.append(f"{where}: has no \"en\", which every language without its own falls back to")
    return problems


def check_film(film, where: str) -> list[str]:
    """A film a `video` slot plays: a video card's id, or one on the site."""
    if isinstance(film, str):
        if film not in video_cards():
            return [f"{where}: {film!r} is not a video card the app has ({', '.join(sorted(video_cards()))})"]
        return []
    if not isinstance(film, dict):
        return [f"{where}: is a video card's id, or {{\"file\", \"languages\", \"seconds\", \"ground\"}}"]
    problems = [f"{where}: {k!r} is not a key of a film ({', '.join(FILM_KEYS)})" for k in film if k not in FILM_KEYS]
    file, languages, seconds = film.get("file"), film.get("languages"), film.get("seconds")
    if not isinstance(file, str) or not re.match(r"^[a-z0-9-]{1,60}$", file):
        problems.append(f"{where}.file: is the film's name before its language, like \"eratosthenes\"")
        file = None
    if not isinstance(languages, list) or not languages or any(l not in LANGUAGES for l in languages):
        problems.append(f"{where}.languages: is a list of the languages it is told in, the fallback first")
    elif file:
        for lang in languages:
            if not (FILMS / f"{file}-{lang}.mp4").exists():
                problems.append(f"{where}: web/cards/video/{file}-{lang}.mp4 is not there; the phones would find no film")
    if not isinstance(seconds, (int, float)) or isinstance(seconds, bool) or not 0 < seconds <= 600:
        problems.append(f"{where}.seconds: is how long it runs, in seconds, up to 600")
    ground = film.get("ground")
    if ground is not None and (not isinstance(ground, str) or not re.match(r"^#[0-9a-fA-F]{6}$", ground)):
        problems.append(f"{where}.ground: is a colour, like \"#ffb000\"")
    at = film.get("posterAt")
    if at is not None and (not isinstance(at, (int, float)) or isinstance(at, bool) or at < 0
                           or (isinstance(seconds, (int, float)) and at >= seconds)):
        problems.append(f"{where}.posterAt: is a moment of the film, in seconds")
    if "title" in film:
        problems += _words(film["title"], f"{where}.title", COVER_MAX["title"])
    return problems


def check_slot(slot, where: str) -> tuple[list[str], str | None]:
    """The problems with one slot, and the card it names, if it names one."""
    if isinstance(slot, str):
        slot = {"id": slot}
    if not isinstance(slot, dict):
        return [f"{where}: is a card's id, {{\"id\": …, \"present\": …}} or {{\"dealt\": true}}"], None
    problems = [f"{where}: {k!r} is not a key of a slot ({', '.join(SLOT_KEYS)})" for k in slot if k not in SLOT_KEYS]
    cid = slot.get("id")
    dealt = slot.get("dealt")
    if cid is not None and dealt is not None:
        problems.append(f"{where}: is either a card's id or {{\"dealt\": true}}, not both")
    if cid is None and dealt is not True:
        problems.append(f"{where}: names a card (\"id\") or is {{\"dealt\": true}}")
    named = None
    if cid is not None:
        if not isinstance(cid, str) or not cid:
            problems.append(f"{where}.id: is a card's id")
        elif cid in video_cards():
            named = cid
        else:
            card = bank().get(cid)
            if card is None:
                problems.append(f"{where}: card {cid} is not in tool/cards/bank/")
            elif card["disabled"]:
                problems.append(f"{where}: card {cid} is retired, and no phone has it to show")
            else:
                named = cid
                if card["place"]:
                    problems.append(f"{where}: card {cid} is about a place; a reader who lives elsewhere gets a dealt card in its slot. Aim the day at them with an audience instead")
    present = slot.get("present", "card")
    if present not in MODES:
        problems.append(f"{where}.present: {present!r} is not one of {', '.join(MODES)}")
    if present == "video":
        if "film" in slot:
            problems += check_film(slot["film"], f"{where}.film")
        elif cid is not None and cid not in video_cards():
            problems.append(f"{where}: a video needs a film: a video card's id, or \"film\"; without one it is shown full screen")
        elif dealt is True:
            problems.append(f"{where}: a dealt card has no film; name the card, or use \"full\"")
    elif "film" in slot:
        problems.append(f"{where}.film: only a \"video\" plays a film")
    cover = slot.get("cover")
    if cover is not None:
        if not isinstance(cover, dict) or not cover:
            problems.append(f"{where}.cover: is {{\"title\", \"kicker\", \"button\"}}, each words by language")
        else:
            for k, v in cover.items():
                if k not in COVER_KEYS:
                    problems.append(f"{where}.cover: {k!r} is not a key of a cover ({', '.join(COVER_KEYS)})")
                else:
                    problems += _words(v, f"{where}.cover.{k}", COVER_MAX[k])
            if present == "card":
                problems.append(f"{where}.cover: a card shown as a card has no cover; give it a \"present\"")
    return problems, named


def check_day(day, where: str) -> list[str]:
    if not isinstance(day, dict):
        return [f"{where}: is {{\"date\": …, \"cards\": […]}}"]
    problems = [f"{where}: {k!r} is not a key of a day ({', '.join(DAY_KEYS)})" for k in day if k not in DAY_KEYS]
    if ("date" in day) == ("dates" in day):
        problems.append(f"{where}: has a \"date\", or a list of \"dates\", and not both")
    if "date" in day and _day(day["date"]) is None:
        problems.append(f"{where}.date: is a date, like \"2026-12-24\"")
    if "dates" in day:
        dates = day["dates"]
        if not isinstance(dates, list) or not dates or any(_day(d) is None for d in dates):
            problems.append(f"{where}.dates: is a list of dates, like [\"2026-12-24\", \"2026-12-25\"]")
    if "name" in day and (not isinstance(day["name"], str) or not re.match(r"^[a-z0-9-]{1,40}$", day["name"])):
        problems.append(f"{where}.name: is a short name in lower case, like \"christmas-eve\"")
    problems += check_audience(day.get("audience"), f"{where}.audience")
    if "subjects" in day:
        subs = day["subjects"]
        if not isinstance(subs, list) or not subs or any(s not in subjects() for s in subs):
            problems.append(f"{where}.subjects: is a list of the bank's subjects ({', '.join(sorted(subjects()))})")
    cards = day.get("cards")
    if not isinstance(cards, list):
        problems.append(f"{where}.cards: is the day's cards, a list of {LEAST} to {MOST} slots")
        return problems
    if not LEAST <= len(cards) <= MOST:
        problems.append(f"{where}.cards: holds {len(cards)}; a day is {LEAST} to {MOST} cards (more are cut, fewer filled from the deal)")
    seen: set[str] = set()
    for i, slot in enumerate(cards):
        p, named = check_slot(slot, f"{where}.cards[{i}]")
        problems += p
        if named:
            if named in seen:
                problems.append(f"{where}.cards[{i}]: card {named} is in the day twice")
            seen.add(named)
    return problems


def check(doc) -> list[str]:
    if doc is None:
        return []
    if not isinstance(doc, dict):
        return ["is {\"days\": […]}, or null for the reader's own day every day"]
    problems = [f"{k!r} is not a key of today (days)" for k in doc if k != "days"]
    days = doc.get("days")
    if not isinstance(days, list):
        return problems + ["days: is a list of days played by hand"]
    open_dates: dict[str, int] = {}
    for i, day in enumerate(days):
        where = f"days[{i}]"
        problems += check_day(day, where)
        if not isinstance(day, dict):
            continue
        dates = [day.get("date")] + (day["dates"] if isinstance(day.get("dates"), list) else [])
        for d in dates:
            if isinstance(d, str) and d in open_dates:
                problems.append(f"{where}: {d} is played for everybody by days[{open_dates[d]}], which comes first, so this is never reached")
        if "audience" not in day and "subjects" not in day:
            for d in dates:
                if isinstance(d, str):
                    open_dates.setdefault(d, i)
    return problems
