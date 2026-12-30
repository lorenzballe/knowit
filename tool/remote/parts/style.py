"""How the whole app is dressed (remote/style.json): its colours by day and by
night, the subjects' colours, marks and order, the size of its letters, its
gaps, margins and corners, how fast it moves; for the whole app and screen by
screen.

    {"colours": {"dark": {"raised": "#17171B"}},
     "subjects": {"art": {"colour": "#FF2D9B"}},
     "order": ["thinking", "economics"],
     "letters": {"display": {"34": 32}, "body": {"*": 1.04}},
     "gaps": {"24": 20}, "margins": {"24": 22}, "corners": {"22": 18},
     "pace": 110,
     "screens": {"saved": {"letters": {"27": 32}, "gaps": {"14": 20},
                           "dark": {"surface": "#0A0A0C"}}}}

Every size is said against the build's: `{"34": 32}` sets at 32 whatever is
set at 34. `python3 tool/remote/look.py <screen>` lists what a screen is set
in. The app reads it in lib/remote/style.dart and passes over what it cannot
read; this is stricter: a name nobody has, a size nothing is set in, words
that could no longer be read are stopped here.
"""
from __future__ import annotations

import re
from functools import lru_cache

import look
from parts import kit
from parts.explore import subjects

KEYS = ("_", "colours", "subjects", "order", "letters", "gaps", "margins", "corners", "pace", "screens")
SCREEN_KEYS = ("letters", "gaps", "margins", "light", "dark", "page")
VOICES = ("display", "body", "label")
# The palette's colours, by the names the document calls them, and as
# lib/theme.dart does.
COLOURS = {
    "surface": "surface", "raised": "surfaceRaised", "ink": "ink", "muted": "inkMuted", "faint": "inkFaint",
    "line": "line", "lineStrong": "lineStrong", "inverse": "inverse", "onInverse": "onInverse",
    "link": "link", "alert": "alert",
}
# What has to be read on what, and how well (WCAG's ratio).
READ = (
    ("ink", "surface", 7.0), ("ink", "raised", 7.0),
    ("muted", "surface", 4.5), ("muted", "raised", 4.5),
    ("faint", "surface", 3.0), ("faint", "raised", 3.0),
    ("link", "surface", 4.5), ("alert", "surface", 3.0),
    ("onInverse", "inverse", 7.0),
)
_HEX = re.compile(r"^#[0-9a-fA-F]{6}$")
_PATH = re.compile(r"^[MmLlHhVvCcSsQqTtAaZz0-9 ,.+\-eE]+$")
LEAST_LETTER = 12
LEAST, MOST = 0.4, 2.0


@lru_cache(maxsize=1)
def palettes() -> dict[str, dict[str, str]]:
    """The build's own colours, by day and by night, read from its code."""
    text = (kit.ROOT / "lib" / "theme.dart").read_text(encoding="utf-8")
    out = {}
    for mode in ("light", "dark"):
        m = re.search(rf"static const _{mode} = Palette\((.*?)\);", text, re.S)
        said = dict(re.findall(r"(\w+): Color\(0xFF([0-9A-Fa-f]{6})\)", m.group(1)))
        out[mode] = {name: "#" + said[field] for name, field in COLOURS.items()}
    return out


def _light(colour: str) -> float:
    def one(c: float) -> float:
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4

    r, g, b = (one(int(colour[i:i + 2], 16) / 255) for i in (1, 3, 5))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def contrast(a: str, b: str) -> float:
    x, y = sorted((_light(a), _light(b)), reverse=True)
    return (x + 0.05) / (y + 0.05)


def _colours(raw, where: str) -> tuple[dict[str, str], list[str]]:
    if not isinstance(raw, dict):
        return {}, [f"{where}: is colours by name, {{\"surface\": \"#101014\"}} ({kit.listed(COLOURS)})"]
    said, problems = {}, []
    for name, colour in raw.items():
        if name not in COLOURS:
            problems.append(f"{where}: {name!r} is not a colour of the app ({kit.listed(COLOURS)})")
        elif not isinstance(colour, str) or not _HEX.match(colour):
            problems.append(f"{where}.{name}: is a colour, like \"#1A2B3C\"")
        else:
            said[name] = colour
    return said, problems


def _readable(mode: str, said: dict[str, str], where: str) -> list[str]:
    """Whether the words can be read with [said] over the build's own. Only
    what was changed is asked about."""
    whole = {**palettes()[mode], **said}
    return [
        f"{where}: `{a}` on `{b}` has a contrast of {contrast(whole[a], whole[b]):.1f}, and needs {least}"
        for a, b, least in READ
        if (a in said or b in said) and contrast(whole[a], whole[b]) < least
    ]


def _sizes(raw, where: str, there: frozenset[float], *, letters: bool = False, share: bool = True) -> list[str]:
    if isinstance(raw, (int, float)) and not isinstance(raw, bool) and share:
        raw = {"*": raw}
    if not isinstance(raw, dict):
        return [f"{where}: is sizes by the size they take the place of, {{\"24\": 20}}"
                + (", or one number, a share of all" if share else "")]
    problems = []
    for key, to in raw.items():
        at = f"{where}.{key}"
        if not isinstance(to, (int, float)) or isinstance(to, bool) or to < 0:
            problems.append(f"{at}: is a size, 0 or more")
            continue
        if key == "*":
            if not share:
                problems.append(f"{at}: a margin is told by its size, never all by a share (some of them are the phone's own bars)")
            elif not 0.7 <= to <= 1.4:
                problems.append(f"{at}: is a share of all, 0.7 to 1.4")
            continue
        try:
            size = float(key)
        except (TypeError, ValueError):
            problems.append(f"{where}: {key!r} is not a size, or \"*\" for all the others")
            continue
        if size not in there:
            near = sorted(there, key=lambda n: abs(n - size))[:4]
            problems.append(f"{at}: nothing is set at {key} (near it: {kit.listed(look._plain(n) for n in sorted(near))})")
        if to == 0 and not letters:
            continue
        if not size * LEAST <= to <= size * MOST:
            problems.append(f"{at}: goes from {look._plain(size * LEAST)} to {look._plain(size * MOST)}")
        elif letters and to < min(size, LEAST_LETTER):
            problems.append(f"{at}: letters are never set under {LEAST_LETTER}")
    return problems


def _letters(raw, where: str) -> list[str]:
    there = look.everywhere()
    if not isinstance(raw, dict):
        return [f"{where}: is sizes by voice ({kit.listed(VOICES)})"]
    problems = [f"{where}: {k!r} is not one of the app's voices ({kit.listed(VOICES)})" for k in raw if k not in VOICES]
    for voice in VOICES:
        if voice in raw:
            problems += _sizes(raw[voice], f"{where}.{voice}", there[voice], letters=True)
    return problems


def _subject(raw, where: str) -> list[str]:
    if not isinstance(raw, dict) or set(raw) - {"colour", "ink", "mark"}:
        return [f"{where}: is {{\"colour\": \"#…\", \"ink\": \"#…\", \"mark\": \"…\"}}, any of the three"]
    problems = [f"{where}.{k}: is a colour, like \"#1A2B3C\"" for k in ("colour", "ink")
                if k in raw and (not isinstance(raw[k], str) or not _HEX.match(raw[k]))]
    if problems:
        return problems
    if "ink" in raw and "colour" not in raw:
        problems.append(f"{where}: says the ink and not the colour it goes on")
    if "ink" in raw and "colour" in raw and contrast(raw["ink"], raw["colour"]) < 3:
        problems.append(f"{where}: its ink on its colour has a contrast of {contrast(raw['ink'], raw['colour']):.1f}, and needs 3")
    mark = raw.get("mark")
    if mark is not None and (not isinstance(mark, str) or not _PATH.match(mark) or len(mark) > 1200):
        problems.append(f"{where}.mark: is SVG path data on a grid of 24, up to 1,200 letters")
    return problems


@lru_cache(maxsize=1)
def never() -> frozenset[str]:
    """The screens nothing takes the place of (kNeverStoodIn)."""
    return frozenset(kit.dart_strings(str(kit.ROOT / "lib" / "screens" / "remote_page_screen.dart"), "kNeverStoodIn"))


def _screen(name: str, raw, where: str, app: dict) -> list[str]:
    if name not in look.screens():
        return [f"{where}: no screen is called that (python3 tool/remote/look.py lists them)"]
    if not isinstance(raw, dict):
        return [f"{where}: is an object ({kit.listed(SCREEN_KEYS)})"]
    problems = [f"{where}: {k!r} is not a key of a screen ({kit.listed(SCREEN_KEYS)})" for k in raw if k not in SCREEN_KEYS]
    there = look.everywhere()
    if "letters" in raw:
        letters = there["display"] | there["body"] | there["label"]
        problems += _sizes(raw["letters"], f"{where}.letters", letters, letters=True)
    if "gaps" in raw:
        problems += _sizes(raw["gaps"], f"{where}.gaps", there["gaps"])
    if "margins" in raw:
        problems += _sizes(raw["margins"], f"{where}.margins", there["margins"], share=False)
    for mode in ("light", "dark"):
        if mode in raw:
            said, wrong = _colours(raw[mode], f"{where}.{mode}")
            problems += wrong + _readable(mode, {**app.get(mode, {}), **said}, f"{where}.{mode}")
    if "page" in raw:
        from parts import pages

        page = raw["page"]
        if page not in pages.ids():
            problems.append(f"{where}.page: {page!r} is not one of remote/pages/ ({kit.listed(pages.ids()) or 'there are none'})")
        if name in never():
            problems.append(f"{where}.page: nothing takes this screen's place: what is bought, and what is the reader's own, stay the app's")
        elif name.startswith(("sheet ", "onboarding ")) or name in ("app", "today", "explore", "profile", "intro", "comeback", "update gate", "pause"):
            problems.append(f"{where}.page: only a page that opens over the others can have one in its place")
    return problems


def check(doc) -> list[str]:
    if doc is None:
        return []
    if not isinstance(doc, dict):
        return ["is an object, or null for the app as built"]
    problems = [f"{k!r} is not a part of the look ({kit.listed(k for k in KEYS if k != '_')})" for k in doc if k not in KEYS]
    there = look.everywhere()
    app: dict[str, dict[str, str]] = {}
    if "colours" in doc:
        colours = doc["colours"]
        if not isinstance(colours, dict) or set(colours) - {"light", "dark"}:
            problems.append("colours: is {\"light\": {…}, \"dark\": {…}}")
        else:
            for mode, raw in colours.items():
                app[mode], wrong = _colours(raw, f"colours.{mode}")
                problems += wrong + _readable(mode, app[mode], f"colours.{mode}")
    if "subjects" in doc:
        if not isinstance(doc["subjects"], dict):
            problems.append("subjects: is an object by subject")
        else:
            for key, raw in doc["subjects"].items():
                problems += ([f"subjects: {key!r} is not a subject ({kit.listed(sorted(subjects()))})"]
                             if key not in subjects() else _subject(raw, f"subjects.{key}"))
    if "order" in doc:
        problems += kit.name_list(doc["order"], "order", sorted(subjects()), empty_ok=False)
    if "letters" in doc:
        problems += _letters(doc["letters"], "letters")
    for what in ("gaps", "margins", "corners"):
        if what in doc:
            problems += _sizes(doc[what], what, there[what], share=what != "margins")
    if "pace" in doc:
        pace = doc["pace"]
        if not isinstance(pace, int) or isinstance(pace, bool) or not 60 <= pace <= 160:
            problems.append("pace: is a whole number, 60 to 160 (100 as built, 120 a fifth faster)")
    if "screens" in doc:
        if not isinstance(doc["screens"], dict):
            problems.append("screens: is an object by screen")
        else:
            for name, raw in doc["screens"].items():
                problems += _screen(name, raw, f"screens.{name}", app)
    return problems
