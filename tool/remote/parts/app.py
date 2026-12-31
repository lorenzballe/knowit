"""The update gate, the switches, the numbers the app tunes by and its
experiments (remote/app.json).

    {
     "gate": {"minBuild": {"ios": 7, "android": 7}, "blocked": [5, 6],
              "suggestBuild": {"ios": 8},
              "pause": {"on": true, "audience": {"platforms": ["android"]}},
              "message": {"pause": {"it": "…", "en": "…"}}},
     "flags": {"review.ask": {"on": false, "audience": {"maxBuild": 9}}},
     "tunables": {"push.askGapDays": 5},
     "experiments": {"push.firstAsk": {"variants": ["cameBack", "firstDay"],
                                        "weights": [1, 1]}}
    }

Every switch, number and experiment must be one the app reads: they are
listed in app_knobs.json beside this file, with the build's own value and
the range it takes, and test/remote_knobs_test.dart holds that list to the
declarations in the app's code. A knob a newer build stops reading stays
there, marked `"retired": true`, for as long as older builds still read it.
docs/REMOTE.md says what each one does.

The server reads the same document for knobs of its own (functions/src/
knobs.ts): the questions to Claude, cards heard and parts of books each plan
may take in a day, what the AI and the voice may spend, the gifts one
network address may open in a month, and App Check's switch. They are listed
in server_knobs.json, which the functions' tests hold to the server's code;
the phones skip them. A server switch is on or off and nothing else: the
server has no phone to aim an audience at.
"""
from __future__ import annotations

import datetime
import json
import re
from pathlib import Path
from urllib.parse import urlparse

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent.parent
KNOBS = HERE / "app_knobs.json"
SERVER_KNOBS = HERE / "server_knobs.json"
# What a build may have that the ones before it did not, by name, for an
# audience's `has`: `kBuildHas` of lib/remote/remote.dart, told in a line.
HAS = HERE / "app_has.json"
LANGUAGES = sorted(p.stem[len("app_"):] for p in (ROOT / "lib" / "l10n").glob("app_*.arb"))

PARTS = ("gate", "flags", "tunables", "experiments")
GATE_KEYS = (
    "minBuild", "blocked", "suggestBuild", "again", "times", "pause", "title", "message", "news", "picture",
)
PAUSE_KEYS = ("on", "audience")
FLAG_KEYS = ("on", "audience")
EXPERIMENT_KEYS = ("variants", "weights", "audience")
SCREENS = ("hard", "soft", "pause")

# Where a build can be sent to update: a store. The web app is always the
# newest one there is.
STORE_PLATFORMS = ("ios", "android")
PLATFORMS = ("ios", "android", "web")

# Long enough for two or three sentences under a title; past that, the
# screen should be a different screen.
MESSAGE_MAX = 300

# The window's title, and what the new version brings: three lines, each a
# few strong words and a quieter line on them (lib/remote/gate.dart).
TITLE_MAX = 60
NEWS_MAX = 3
NEWS_TITLE_MAX = 60
NEWS_LINE_MAX = 120
# And the picture at its head, in bytes.
PICTURE_MOST = 400_000

AUDIENCE_KEYS = (
    "platforms", "minBuild", "maxBuild", "languages", "plus", "trial", "minDays", "maxDays",
    "from", "until", "weekdays", "hours", "rollout", "salt", "all", "any", "not",
    "gift", "lapsed", "doneToday", "freeLeft", "doneDays", "streak", "read",
    "joinedFrom", "joinedBefore", "has",
)
# What the app counts of its reader, and the most each can be: at least so
# many, `3`, or from so many to so many, `[3, 7]`.
COUNTED = {"freeLeft": 90, "doneDays": 30, "streak": 3650, "read": 10000}

_TIME = re.compile(r"^(\d{2}):(\d{2})$")


def knobs() -> dict:
    """What the app reads: the switches, numbers and experiments, by name."""
    return json.loads(KNOBS.read_text(encoding="utf-8"))


def builds_have() -> dict:
    """What a build may have, by name: what an audience's `has` can ask."""
    return json.loads(HAS.read_text(encoding="utf-8"))


def server_knobs() -> dict:
    """What the server reads: its switches and numbers, by name."""
    return json.loads(SERVER_KNOBS.read_text(encoding="utf-8"))


def all_knobs() -> dict:
    """The app's knobs and the server's together, as a document may set
    them: each server knob marked `"server": true`."""
    app, server = knobs(), server_knobs()
    out = {kind: dict(app.get(kind, {})) for kind in ("flags", "tunables", "experiments")}
    for kind in ("flags", "tunables"):
        for name, spec in server.get(kind, {}).items():
            out[kind][name] = {**spec, "server": True}
    return out


def _whole(value) -> bool:
    return isinstance(value, int) and not isinstance(value, bool)


def _number(value) -> bool:
    return isinstance(value, (int, float)) and not isinstance(value, bool)


def _listed(names) -> str:
    return ", ".join(sorted(names))


def _minute(at) -> int | None:
    if not isinstance(at, str):
        return None
    m = _TIME.match(at)
    if not m:
        return None
    h, mins = int(m.group(1)), int(m.group(2))
    return h * 60 + mins if h < 24 and mins < 60 else None


def _day(value) -> datetime.date | None:
    if not isinstance(value, str) or not re.match(r"^\d{4}-\d{2}-\d{2}$", value):
        return None
    try:
        return datetime.date.fromisoformat(value)
    except ValueError:
        return None


def our_picture(value, where: str) -> list[str]:
    """The problems with a picture a window shows at its head: one of our own
    site's, that is there, and small enough to come before the window does
    (four seconds at the most, PictureScene.ready). The deploy puts web/ and
    site/ at the site's root (.github/workflows/deploy.yml)."""
    u = urlparse(value) if isinstance(value, str) else None
    if u is None or u.scheme != "https" or u.netloc not in ("astutetheapp.com", "www.astutetheapp.com"):
        return [f"{where}: is a picture of our own site, https://astutetheapp.com/…"]
    path = u.path.lstrip("/")
    found = [f for f in (ROOT / "web" / path, ROOT / "site" / path) if path and ".." not in path and f.is_file()]
    if not found:
        return [f"{where}: /{path} is not on the site; put it in web/remote/pictures/, "
                "and name it https://astutetheapp.com/remote/pictures/…"]
    if found[0].stat().st_size > PICTURE_MOST:
        return [f"{where}: /{path} weighs {found[0].stat().st_size // 1000} KB, {PICTURE_MOST // 1000} at the most"]
    return []


def check_audience(rule, where: str) -> list[str]:
    """The problems with an audience: keys the app knows (Audience.allows in
    lib/remote/remote.dart), each holding what it asks for."""
    if rule is None:
        return []
    if not isinstance(rule, dict):
        return [f"{where}: an audience is an object, like {{\"platforms\": [\"ios\"]}}"]
    problems: list[str] = []
    for key, value in rule.items():
        at = f"{where}.{key}"
        if key not in AUDIENCE_KEYS:
            problems.append(f"{where}: {key!r} is not an audience key the app knows ({_listed(AUDIENCE_KEYS)})")
        elif key == "platforms":
            if not isinstance(value, list) or not value or any(v not in PLATFORMS for v in value):
                problems.append(f"{at}: is a list of {_listed(PLATFORMS)}")
        elif key == "languages":
            if not isinstance(value, list) or not value or any(v not in LANGUAGES for v in value):
                problems.append(f"{at}: is a list of the app's languages ({_listed(LANGUAGES)})")
        elif key in ("minBuild", "maxBuild", "minDays", "maxDays"):
            if not _whole(value) or value < 0:
                problems.append(f"{at}: is a whole number, 0 or more")
        elif key == "plus":
            if not isinstance(value, bool):
                problems.append(f"{at}: is true (Astute+ only) or false (the free plan only)")
        elif key == "trial":
            if not isinstance(value, bool):
                problems.append(f"{at}: is true (Astute+ on a trial or a gift) or false (everybody else)")
        elif key in ("gift", "lapsed", "doneToday"):
            if not isinstance(value, bool):
                problems.append(f"{at}: is true or false")
        elif key in COUNTED:
            ends = value if isinstance(value, list) else [value]
            if not 1 <= len(ends) <= 2 or any(not _whole(n) or not 0 <= n <= COUNTED[key] for n in ends) or ends != sorted(ends):
                problems.append(f"{at}: is the least there are, or [the least, the most], 0 to {COUNTED[key]}")
        elif key in ("from", "until", "joinedFrom", "joinedBefore"):
            if _day(value) is None:
                problems.append(f"{at}: is a date, like \"2026-10-20\"")
        elif key == "has":
            if not isinstance(value, list) or not value or any(v not in builds_have() for v in value):
                problems.append(f"{at}: is a list of what a build may have, by the names of app_has.json ({_listed(builds_have())})")
        elif key == "weekdays":
            if not isinstance(value, list) or not value or any(not _whole(d) or not 1 <= d <= 7 for d in value):
                problems.append(f"{at}: is a list of weekdays, Monday 1 to Sunday 7")
        elif key == "hours":
            if (not isinstance(value, list) or len(value) != 2
                    or any(not _whole(h) or not 0 <= h <= 24 for h in value) or value[0] == value[1]):
                problems.append(f"{at}: is [from, to], two different hours 0 to 24; [22, 3] runs across midnight")
        elif key == "rollout":
            if not _number(value) or not 0 <= value <= 100:
                problems.append(f"{at}: is a share of phones, 0 to 100")
        elif key == "salt":
            if not isinstance(value, str) or not value:
                problems.append(f"{at}: is a word that names the split")
        elif key in ("all", "any"):
            if not isinstance(value, list) or not value:
                problems.append(f"{at}: is a list of audiences")
            else:
                for i, sub in enumerate(value):
                    problems += check_audience(sub, f"{at}[{i}]")
        elif key == "not":
            if not isinstance(value, dict):
                problems.append(f"{at}: is one audience")
            else:
                problems += check_audience(value, at)
    for low, high in (("minBuild", "maxBuild"), ("minDays", "maxDays")):
        a, b = rule.get(low), rule.get(high)
        if _whole(a) and _whole(b) and a > b:
            problems.append(f"{where}: {low} {a} is above {high} {b}, so nobody is in it")
    start, end = _day(rule.get("from")), _day(rule.get("until"))
    if start and end and start > end:
        problems.append(f"{where}: from {rule['from']} is after until {rule['until']}, so nobody is in it")
    first, before = _day(rule.get("joinedFrom")), _day(rule.get("joinedBefore"))
    if first and before and first >= before:
        problems.append(f"{where}: joinedFrom {rule['joinedFrom']} is not before joinedBefore {rule['joinedBefore']}, so nobody is in it")
    return problems


def _builds(value, where: str, problems: list[str]) -> dict[str, int]:
    """A build number per store platform, `{"ios": 7, "android": 7}`."""
    if value is None:
        return {}
    if not isinstance(value, dict):
        problems.append(f"{where}: is a build per platform, like {{\"ios\": 7, \"android\": 7}}")
        return {}
    out = {}
    for platform, build in value.items():
        if platform not in STORE_PLATFORMS:
            problems.append(f"{where}.{platform}: only {_listed(STORE_PLATFORMS)} have a store to update from")
        elif not _whole(build) or build < 1:
            problems.append(f"{where}.{platform}: is a build number, 1 or more")
        else:
            out[platform] = build
    return out


def _build_list(value, where: str, problems: list[str]) -> None:
    if not isinstance(value, list) or not value:
        problems.append(f"{where}: is a list of build numbers")
        return
    bad = [b for b in value if not _whole(b) or b < 1]
    if bad:
        problems.append(f"{where}: {bad} are not build numbers")
    if len(set(map(repr, value))) != len(value):
        problems.append(f"{where}: names a build twice")


def check_gate(gate) -> list[str]:
    if gate is None:
        return []
    if not isinstance(gate, dict):
        return ["gate: is an object, or null for none"]
    problems = [f"gate: {k!r} is not part of the gate ({_listed(GATE_KEYS)})" for k in gate if k not in GATE_KEYS]
    mins = _builds(gate.get("minBuild"), "gate.minBuild", problems)
    suggested = _builds(gate.get("suggestBuild"), "gate.suggestBuild", problems)
    for platform, build in suggested.items():
        if platform in mins and build <= mins[platform]:
            problems.append(
                f"gate.suggestBuild.{platform}: {build} is not above gate.minBuild.{platform} "
                f"({mins[platform]}), so no reader would ever be shown it"
            )
    if "blocked" in gate:
        blocked = gate["blocked"]
        if isinstance(blocked, dict):
            for platform, builds in blocked.items():
                if platform not in STORE_PLATFORMS:
                    problems.append(f"gate.blocked.{platform}: only {_listed(STORE_PLATFORMS)} have a store to update from")
                else:
                    _build_list(builds, f"gate.blocked.{platform}", problems)
        else:
            _build_list(blocked, "gate.blocked", problems)
    if "pause" in gate:
        pause = gate["pause"]
        if not isinstance(pause, dict):
            problems.append("gate.pause: is {\"on\": true, \"audience\": {…}}")
        else:
            problems += [f"gate.pause: {k!r} is not part of a pause ({_listed(PAUSE_KEYS)})" for k in pause if k not in PAUSE_KEYS]
            if not isinstance(pause.get("on"), bool):
                problems.append("gate.pause.on: is true or false")
            problems += check_audience(pause.get("audience"), "gate.pause.audience")
    for key, most in (("title", TITLE_MAX), ("message", MESSAGE_MAX)):
        if key not in gate:
            continue
        said = gate[key]
        if not isinstance(said, dict):
            problems.append(f"gate.{key}: is the words per screen and language, like {{\"pause\": {{\"en\": \"…\"}}}}")
            continue
        for screen, words in said.items():
            where = f"gate.{key}.{screen}"
            if screen not in SCREENS:
                problems.append(f"{where}: is not one of the gate's screens ({_listed(SCREENS)})")
                continue
            _by_language(words, where, most, problems)
    for key, least, most in (("again", 1, 90), ("times", 1, 20)):
        if key in gate and (not _whole(gate[key]) or not least <= gate[key] <= most):
            problems.append(f"gate.{key}: is a whole number from {least} to {most}")
    if "news" in gate:
        news = gate["news"]
        if not isinstance(news, list) or not news:
            problems.append("gate.news: is a list of lines, like [{\"title\": {\"en\": \"…\"}, \"line\": {\"en\": \"…\"}}]")
        else:
            if len(news) > NEWS_MAX:
                problems.append(f"gate.news: has {len(news)} lines; the window holds {NEWS_MAX}")
            for i, point in enumerate(news):
                where = f"gate.news[{i}]"
                if not isinstance(point, dict) or "title" not in point:
                    problems.append(f"{where}: is {{\"title\": {{\"en\": \"…\"}}}}, with a \"line\" where there is one")
                    continue
                problems += [f"{where}: {k!r} is not part of a line (title, line)" for k in point if k not in ("title", "line")]
                _by_language(point["title"], f"{where}.title", NEWS_TITLE_MAX, problems, english=True)
                if "line" in point:
                    _by_language(point["line"], f"{where}.line", NEWS_LINE_MAX, problems, english=True)
    if "picture" in gate:
        problems += our_picture(gate["picture"], "gate.picture")
    return problems


def _by_language(words, where: str, most: int, problems: list[str], english: bool = False) -> None:
    """Words the gate says as they are written, one text for each language."""
    if not isinstance(words, dict):
        problems.append(f"{where}: is the words by language, like {{\"en\": \"…\"}}")
        return
    if english and "en" not in words:
        problems.append(f"{where}: needs English, which every language left out falls back to")
    for language, text in words.items():
        at = f"{where}.{language}"
        if language not in LANGUAGES:
            problems.append(f"{at}: is not one of the app's languages ({_listed(LANGUAGES)})")
        elif not isinstance(text, str) or not text.strip():
            problems.append(f"{at}: is empty")
        elif len(text) > most:
            problems.append(f"{at}: is {len(text)} characters; it takes {most} at most")
        elif "{" in text or "}" in text:
            problems.append(f"{at}: is said as it is written, so a brace would show")


def check_flags(flags, known: dict) -> list[str]:
    if flags is None:
        return []
    if not isinstance(flags, dict):
        return ["flags: is an object of switches by name"]
    problems: list[str] = []
    for name, flag in flags.items():
        where = f"flags.{name}"
        if name not in known:
            problems.append(f"{where}: is not a switch the app has ({_listed(known)})")
            continue
        if isinstance(flag, bool):
            continue
        if known[name].get("server"):
            # The server has no phone to aim at: its switches are on or off.
            if not isinstance(flag, dict) or set(flag) != {"on"} or not isinstance(flag["on"], bool):
                problems.append(f"{where}: is the server's switch, true or false, with no audience")
            continue
        if not isinstance(flag, dict):
            problems.append(f"{where}: is true, false, or {{\"on\": …, \"audience\": {{…}}}}")
            continue
        problems += [f"{where}: {k!r} is not part of a switch ({_listed(FLAG_KEYS)})" for k in flag if k not in FLAG_KEYS]
        if not isinstance(flag.get("on"), bool):
            problems.append(f"{where}.on: is true or false")
        problems += check_audience(flag.get("audience"), f"{where}.audience")
    return problems


def _times_problem(value, spec: dict) -> str | None:
    windows = spec["windows"]
    if not isinstance(value, list) or len(value) != len(windows):
        return f"is {len(windows)} times of day, like {json.dumps(spec['default'])}"
    for i, (at, (start, end)) in enumerate(zip(value, windows)):
        minute = _minute(at)
        if minute is None:
            return f"{at!r} is not a time of day, \"HH:mm\""
        if not _minute(start) <= minute < _minute(end):
            return f"{at} is not between {start} and {end}, where time {i + 1} of {len(windows)} must be"
    return None


def _names_problem(value, spec: dict) -> str | None:
    of = spec["of"]
    if not isinstance(value, list) or any(not isinstance(v, str) for v in value):
        return f"is a list of names ({_listed(of)})"
    strangers = [v for v in value if v not in of]
    if strangers:
        return f"{_listed(strangers)}: not one of {_listed(of)}"
    if len(set(value)) != len(value):
        return "names one twice"
    return None


def _parts_problem(value, spec: dict) -> str | None:
    """The parts of a screen, in the order they stand (RemoteParts): the ones
    there are, none of them twice unless they repeat, never an empty list,
    which the app would take for no list at all, and none of the parts the
    screen cannot do without left out."""
    of = spec.get("of", spec["default"])
    if not isinstance(value, list) or not value or any(not isinstance(v, str) for v in value):
        return f"is a list of the parts to show, in order ({', '.join(of)}); leave the key out for the build's own"
    strangers = [v for v in value if v not in of]
    if strangers:
        return f"{_listed(strangers)}: not one of {', '.join(of)}"
    if not spec.get("repeats") and len(set(value)) != len(value):
        return "names one twice"
    missing = [v for v in spec.get("always", []) if v not in value]
    if missing:
        return f"leaves out {', '.join(missing)}, which the screen cannot do without"
    return None


CARD_ID = re.compile(r"^[a-z_]+-[a-z0-9-]+$")


def _cards_problem(value) -> str | None:
    if not isinstance(value, list) or any(not isinstance(v, str) for v in value):
        return "is a list of cards by id"
    strangers = [v for v in value if not CARD_ID.match(v)]
    if strangers:
        return f"{_listed(strangers)}: not a card's id"
    if len(set(value)) != len(value):
        return "names one twice"
    return None


def _photos_problem(value, spec: dict) -> str | None:
    """What a subject's news stands under without a photograph of its own:
    by subject, titles of English Wikipedia's articles, tried in order."""
    if not isinstance(value, dict):
        return 'is lists of Wikipedia titles by subject, like {"nature": ["Snow", "Glacier"]}'
    for topic, titles in value.items():
        if topic not in spec["default"]:
            return f"{topic!r} is not a subject ({_listed(spec['default'])})"
        if not isinstance(titles, list) or not 1 <= len(titles) <= 8:
            return f"{topic} is a list of one to eight titles"
        if any(not isinstance(t, str) or not t.strip() or len(t) > 120 for t in titles):
            return f"{topic}: a title is the name of an English Wikipedia article"
        if len(set(titles)) != len(titles):
            return f"{topic} names one twice"
    return None


def check_tunables(tunables, known: dict) -> list[str]:
    if tunables is None:
        return []
    if not isinstance(tunables, dict):
        return ["tunables: is an object of numbers by name"]
    problems: list[str] = []
    for name, value in tunables.items():
        where = f"tunables.{name}"
        spec = known.get(name)
        if spec is None:
            problems.append(f"{where}: is not a number the app tunes by ({_listed(known)})")
            continue
        kind = spec["type"]
        if kind == "count":
            if not _whole(value):
                problems.append(f"{where}: is a whole number, {spec['min']} to {spec['max']}")
            elif not spec["min"] <= value <= spec["max"]:
                problems.append(f"{where}: {value} is out of its range, {spec['min']} to {spec['max']}")
        elif kind == "times":
            said = _times_problem(value, spec)
            if said:
                problems.append(f"{where}: {said}")
        elif kind == "names":
            said = _names_problem(value, spec)
            if said:
                problems.append(f"{where}: {said}")
        elif kind == "parts":
            said = _parts_problem(value, spec)
            if said:
                problems.append(f"{where}: {said}")
        elif kind == "cards":
            said = _cards_problem(value)
            if said:
                problems.append(f"{where}: {said}")
        elif kind == "photos":
            said = _photos_problem(value, spec)
            if said:
                problems.append(f"{where}: {said}")
        else:
            problems.append(f"{where}: app_knobs.json gives it the type {kind!r}, which this checker does not know")
    # A number that must come after another, each as the document sets it
    # or as built.
    for name, spec in known.items():
        other = spec.get("after")
        if not other or (name not in tunables and other not in tunables):
            continue
        mine = tunables.get(name, spec["default"])
        theirs = tunables.get(other, known[other]["default"])
        if _whole(mine) and _whole(theirs) and mine <= theirs:
            problems.append(f"tunables.{name}: {mine} must be after {other} ({theirs})")
    return problems


def check_experiments(experiments, known: dict) -> list[str]:
    if experiments is None:
        return []
    if not isinstance(experiments, dict):
        return ["experiments: is an object of experiments by name"]
    problems: list[str] = []
    for name, experiment in experiments.items():
        where = f"experiments.{name}"
        spec = known.get(name)
        if spec is None:
            problems.append(f"{where}: is not an experiment the app can run ({_listed(known)})")
            continue
        if not isinstance(experiment, dict):
            problems.append(f"{where}: is {{\"variants\": […], \"weights\": […], \"audience\": {{…}}}}")
            continue
        problems += [
            f"{where}: {k!r} is not part of an experiment ({_listed(EXPERIMENT_KEYS)})"
            for k in experiment if k not in EXPERIMENT_KEYS
        ]
        variants = experiment.get("variants")
        if not isinstance(variants, list) or not variants or any(not isinstance(v, str) or not v for v in variants):
            problems.append(f"{where}.variants: is a list of the variants to give, from {_listed(spec['variants'])}")
            variants = None
        else:
            unknown = [v for v in variants if v not in spec["variants"]]
            if unknown:
                problems.append(f"{where}.variants: {unknown} the app cannot show; it knows {_listed(spec['variants'])}")
            if len(set(variants)) != len(variants):
                problems.append(f"{where}.variants: names a variant twice")
        if "weights" in experiment:
            weights = experiment["weights"]
            if not isinstance(weights, list) or any(not _number(w) or w < 0 for w in weights):
                problems.append(f"{where}.weights: is a list of numbers, 0 or more")
            elif variants is not None and len(weights) != len(variants):
                problems.append(f"{where}.weights: has {len(weights)} weights for {len(variants)} variants")
            elif sum(weights) <= 0:
                problems.append(f"{where}.weights: add up to nothing, so nobody would be in it")
        problems += check_audience(experiment.get("audience"), f"{where}.audience")
    return problems


def check(doc) -> list[str]:
    """The problems with this part, each a line a person can act on."""
    if doc is None:
        return []
    if not isinstance(doc, dict):
        return ["is an object: the gate, the flags, the tunables and the experiments"]
    spec = all_knobs()
    problems = [f"{k!r} is not part of app ({_listed(PARTS)})" for k in doc if k not in PARTS]
    problems += check_gate(doc.get("gate"))
    problems += check_flags(doc.get("flags"), spec["flags"])
    problems += check_tunables(doc.get("tunables"), spec["tunables"])
    problems += check_experiments(doc.get("experiments"), spec["experiments"])
    return problems
