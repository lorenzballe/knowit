"""The challenges' games from the server (remote/games.json): which are on,
in what order, what each is called, how many rounds a game of bets deals,
and the cards a game plays on a given day.

    {"order": ["crossword", "sixty", "in-order"],
     "off": ["bets-range"],
     "games": {
       "sixty": {"title": {"en": "One minute", "it": "Un minuto"},
                 "skill": {"en": "Speed"}, "asks": {"en": "Eight claims, sixty seconds."},
                 "audience": {"minDays": 2},
                 "picks": [{"date": "2026-12-24", "ids": ["…8 true-or-false cards…"]}]},
       "bets-bigger": {"limit": 4}}}

The games are kQuickGames (lib/explore/blocks/core/quick_games_block.dart),
read from there. A game left out of `order` keeps its place after the named
ones; one in `off`, or aimed at somebody else, has no tile. A section of
Explore that names its own `games` keeps its order, without those switched
off here. `picks` are for Sixty seconds (eight true-or-false cards of the
bank, none about a place); on a day without one, the day's own deal.
Layouts by audience as everywhere.
"""
from __future__ import annotations

from parts import kit
from parts.app import _day, check_audience
from parts.explore import bank

KEYS = ("order", "off", "games")
GAME_KEYS = ("title", "skill", "asks", "audience", "limit", "picks")
LIMITS = {"title": 32, "skill": 32, "asks": 90}

# The games that take the day's cards from the server, and how many.
PICKS = {"sixty": (8, "trueOrFalse")}


def _picks(value, where: str, game: str) -> list[str]:
    if game not in PICKS:
        return [f"{where}: only {kit.listed(PICKS)} plays cards the server picks"]
    count, fmt = PICKS[game]
    if not isinstance(value, list) or not value:
        return [f"{where}: is a list of days, {{\"date\": \"2026-12-24\", \"ids\": [...]}}"]
    problems, days = [], set()
    cards = bank()
    for i, p in enumerate(value):
        w = f"{where}[{i}]"
        if not isinstance(p, dict) or set(p) - {"date", "ids"}:
            problems.append(f"{w}: is {{\"date\", \"ids\"}}")
            continue
        if _day(p.get("date")) is None:
            problems.append(f"{w}.date: is a date, like \"2026-12-24\"")
        elif p["date"] in days:
            problems.append(f"{w}.date: {p['date']} is picked twice")
        else:
            days.add(p["date"])
        ids = p.get("ids")
        if not isinstance(ids, list) or len(ids) != count:
            problems.append(f"{w}.ids: is {count} cards' ids")
            continue
        if len(set(map(str, ids))) != len(ids):
            problems.append(f"{w}.ids: names a card twice")
        for cid in ids:
            c = cards.get(cid)
            if c is None:
                problems.append(f"{w}.ids: {cid!r} is not in tool/cards/bank")
            elif c["disabled"] or c["place"]:
                problems.append(f"{w}.ids: {cid!r} is retired or about a place")
            elif fmt not in c["formats"]:
                problems.append(f"{w}.ids: {cid!r} is not a true-or-false card, which is all {game} plays")
    return problems


def _layout(layout: dict, where: str) -> list[str]:
    games = kit.quick_games()
    problems = [f"{kit.at(where, k)}: is not a key of the games' part ({', '.join(KEYS)})" for k in layout if k not in KEYS]
    if "order" in layout:
        problems += kit.name_list(layout["order"], kit.at(where, "order"), games)
    if "off" in layout:
        problems += kit.name_list(layout["off"], kit.at(where, "off"), games)
        if isinstance(layout["off"], list) and set(layout["off"]) >= set(games):
            problems.append(f"{kit.at(where, 'off')}: switches every game off; take the challenges off Explore instead (remote/explore.json)")
    each = layout.get("games")
    if each is not None:
        if not isinstance(each, dict):
            problems.append(f"{kit.at(where, 'games')}: is an object, a game to what is said of it")
            each = {}
        for game, said in each.items():
            w = f"{kit.at(where, 'games')}.{game}"
            if game not in games:
                problems.append(f"{w}: {game!r} is not a game the app has ({kit.listed(games)})")
                continue
            if not isinstance(said, dict):
                problems.append(f"{w}: is an object ({', '.join(GAME_KEYS)})")
                continue
            problems += [f"{w}: {k!r} is not a key of a game ({', '.join(GAME_KEYS)})" for k in said if k not in GAME_KEYS]
            for k, limit in LIMITS.items():
                if k in said:
                    problems += kit.words(said[k], f"{w}.{k}", limit)
            if "audience" in said:
                problems += check_audience(said["audience"], f"{w}.audience")
            if "limit" in said:
                n = said["limit"]
                if game not in kit.bet_games():
                    problems.append(f"{w}.limit: only the games of bets ({kit.listed(kit.bet_games())}) take a number of rounds")
                elif not isinstance(n, int) or isinstance(n, bool) or not 1 <= n <= 12:
                    problems.append(f"{w}.limit: is how many rounds, 1 to 12")
            if "picks" in said:
                problems += _picks(said["picks"], f"{w}.picks", game)
    return problems


def check(doc) -> list[str]:
    return kit.layouts(doc, "games", _layout)
