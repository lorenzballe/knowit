"""Courses with a goal (remote/goals.json): what a reader will be able to do,
and the steps that make it up, each one rule to use in real life.

    {"goals": [{"id": "prices", "topic": "economics", "color": "#FFE600",
       "title": {"en": "Never fall for a price trick"},
       "can": {"en": "You can tell a real deal from a staged one."},
       "done": {"en": "You see through prices now."}, "doneLine": {"en": "…"},
       "art": {"w": 200, "h": 150, "tilt": -12,
               "paths": [{"d": "M0 0H10…", "fill": "ink"}]},
       "steps": [{"title": {…}, "line": {…}, "rule": {…}, "use": {…},
                  "open": ASK, "cards": ["…"], "try": ASK,
                  "prove": [ASK, ASK], "later": ASK, "art": {…}}]}]}

    ASK: {"q": {"en": "…"}, "options": [{"en": "…"}, …], "answer": 0,
          "why": {"en": "…"}}

`themes`: the themes in ten cards Explore's Courses shelf offers after them,
best first; the page of all the courses has every theme.

The app (lib/goals/goals.dart) leaves out a course it cannot read whole. An
`art` path is filled with `ink`, `ground` (the course's colour) or a colour;
a step without its own shows the course's. The same rule is asked four times
or more, each in another case: before (`open`), at once (`try`), at the end
(`prove`, another each try) and a week later (`later`). Order here is the
shelf's.
"""
from __future__ import annotations

import re
from pathlib import Path

from parts import kit
from parts.explore import bank

GENRES = Path(__file__).resolve().parents[3] / "lib/data/genres.dart"
KEYS = {"id", "topic", "color", "title", "can", "done", "doneLine", "steps", "art", "off"}
WORDS = {"title": 44, "can": 90, "done": 44, "doneLine": 140}
COLOR = re.compile(r"#[0-9A-Fa-f]{6}\Z")
PATH = re.compile(r"[MmLlHhVvCcSsQqTtAaZz0-9eE.,\s+-]+\Z")
STEP = {"title": 30, "line": 44, "rule": 70, "use": 90}
ASK = {"q": 190, "why": 150}


def _cards(value, where: str, least: int) -> list[str]:
    if not isinstance(value, list) or len(value) < least:
        return [f"{where}: is a list of {least} cards or more"]
    problems = []
    for cid in value:
        c = bank().get(cid) if isinstance(cid, str) else None
        if c is None:
            problems.append(f"{where}: {cid!r} is not in tool/cards/bank")
        elif c["disabled"] or c["place"]:
            problems.append(f"{where}: {cid!r} is retired or about a place")
    return problems


def _ask(value, where: str) -> list[str]:
    if not isinstance(value, dict) or set(value) != {"q", "options", "answer", "why"}:
        return [f"{where}: is {{\"q\", \"options\", \"answer\", \"why\"}}"]
    problems = [p for k, limit in ASK.items() for p in kit.words(value[k], f"{where}.{k}", limit)]
    options = value["options"]
    if not isinstance(options, list) or not 2 <= len(options) <= 4:
        return problems + [f"{where}.options: is a list of 2 to 4 answers"]
    for i, o in enumerate(options):
        problems += kit.words(o, f"{where}.options[{i}]", 60)
    if type(value["answer"]) is not int or not 0 <= value["answer"] < len(options):
        problems.append(f"{where}.answer: is the place of the right option, from 0")
    return problems


def _art(art, where: str) -> list[str]:
    if not isinstance(art, dict) or set(art) - {"w", "h", "tilt", "paths"}:
        return [f"{where}: is {{\"w\", \"h\", \"tilt\", \"paths\"}}"]
    problems = [f"{where}.{k}: is a number from 20 to 400" for k in ("w", "h")
                if not isinstance(art.get(k), (int, float)) or not 20 <= art[k] <= 400]
    if not isinstance(art.get("tilt", 0), (int, float)) or abs(art.get("tilt", 0)) > 45:
        problems.append(f"{where}.tilt: is degrees, -45 to 45")
    paths = art.get("paths")
    if not isinstance(paths, list) or not 1 <= len(paths) <= 20:
        return problems + [f"{where}.paths: is a list of 1 to 20 shapes"]
    for i, p in enumerate(paths):
        if not isinstance(p, dict) or set(p) - {"d", "fill"} or not isinstance(p.get("d"), str) or not PATH.match(p["d"]):
            problems.append(f"{where}.paths[{i}]: is {{\"d\": an SVG path, \"fill\"}}")
        elif p.get("fill", "ink") not in ("ink", "ground") and not COLOR.match(str(p["fill"])):
            problems.append(f"{where}.paths[{i}].fill: is ink, ground or a colour like \"#FF3B30\"")
    return problems


def check(doc) -> list[str]:
    if doc is None:
        return []
    if not isinstance(doc, dict) or set(doc) - {"goals", "themes"} or not isinstance(doc.get("goals"), list):
        return ["is {\"goals\": [...]}"]
    problems, ids = [], set()
    themes = doc.get("themes", [])
    known = set(re.findall(r"Genre\(\s*'([a-z_.]+)'", GENRES.read_text()))
    if not isinstance(themes, list) or len(set(map(str, themes))) != len(themes):
        return ["themes: is a list of themes, each once"]
    problems += [f"themes: {t!r} is not a theme of lib/data/genres.dart" for t in themes if t not in known]
    topics = {c.split("-", 1)[0] for c in bank()}
    for i, g in enumerate(doc["goals"]):
        w = f"goals[{i}]"
        if not isinstance(g, dict):
            problems.append(f"{w}: is an object")
            continue
        problems += [f"{w}.{k}: is not a key of a goal ({kit.listed(sorted(KEYS))})" for k in g if k not in KEYS]
        if not kit.is_id(g.get("id")):
            problems.append(f"{w}.id: is lowercase letters, digits and dashes; never change it once published (progress is kept by it)")
        elif g["id"] in ids:
            problems.append(f"{w}.id: {g['id']} is there twice")
        ids.add(str(g.get("id")))
        if g.get("topic") not in topics:
            problems.append(f"{w}.topic: {g.get('topic')!r} is not a subject")
        if "color" in g and not COLOR.match(str(g["color"])):
            problems.append(f"{w}.color: is a colour like \"#FFE600\"")
        if not isinstance(g.get("off", False), bool):
            problems.append(f"{w}.off: is true or false")
        for k, limit in WORDS.items():
            problems += kit.words(g.get(k), f"{w}.{k}", limit)
        steps = g.get("steps")
        if not isinstance(steps, list) or not 2 <= len(steps) <= 6:
            problems.append(f"{w}.steps: is a list of 2 to 6 steps")
            steps = []
        used, asked = [], []
        for n, s in enumerate(steps):
            sw = f"{w}.steps[{n}]"
            needed = {*STEP, "open", "cards", "try", "prove", "later"}
            if not isinstance(s, dict) or not needed <= set(s) or set(s) - needed - {"art"}:
                problems.append(f"{sw}: is {kit.listed(sorted(needed))}, and art if it has its own")
                continue
            for k, limit in STEP.items():
                problems += kit.words(s[k], f"{sw}.{k}", limit)
            problems += _cards(s["cards"], f"{sw}.cards", 2)
            used += map(str, s["cards"]) if isinstance(s["cards"], list) else []
            prove = s["prove"] if isinstance(s["prove"], list) else []
            if len(prove) < 2:
                problems.append(f"{sw}.prove: is a list of 2 questions or more, so a second try is new")
            for k, a in [("open", s["open"]), ("try", s["try"]), ("later", s["later"]), *((f"prove[{i}]", a) for i, a in enumerate(prove))]:
                problems += _ask(a, f"{sw}.{k}")
                asked.append(str(a.get("q") if isinstance(a, dict) else a))
            if "art" in s:
                problems += _art(s["art"], f"{sw}.art")
        problems += [f"{w}: {c!r} is there twice" for c in sorted({c for c in used if used.count(c) > 1})]
        problems += [f"{w}: the question {q} is asked twice; each case must be new" for q in sorted({q for q in asked if asked.count(q) > 1})]
        if "art" in g:
            problems += _art(g["art"], f"{w}.art")
    return problems
