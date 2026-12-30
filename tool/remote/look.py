#!/usr/bin/env python3
"""The screens the server can dress, and what there is on each to change.

    python3 tool/remote/look.py              # every screen, by its name
    python3 tool/remote/look.py saved        # what the screen `saved` is set in
    python3 tool/remote/look.py --json       # the names alone, as JSON

A name is what the app's own code says the screen is called: a page's
`screenName`, a `ScreenView`'s `name`, a sheet's `dressed('sheet …', …)`. It
is what `style.screens` in remote/style.json is written by (parts/style.py
holds the document to this list; lib/remote/style.dart reads it).

For one screen it lists the sizes its file sets things in: the letters by
voice (`AppText.display`, `.body`, `.label`), the gaps (`Gap`), the margins
(`Pad`, `margins`), the corners (`rounded`). Each is a key the document can
give another number to: `"letters": {"34": 30}`.
"""
from __future__ import annotations

import json
import re
import sys
from collections import Counter
from functools import lru_cache
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
LIB = ROOT / "lib"
# Generated, and holds no screen: skipped for speed.
SKIP = ("embedded_", "app_localizations", "remote_localizations")

_WORD = re.compile(r"'((?:[^'\\]|\\.)*)'")
_NAMED = (
    # The words after each, up to the end of the expression.
    re.compile(r"String get screenName\s*=>\s*(.*?);", re.S),
    re.compile(r"\bScreenView\(\s*(?:key:[^\n]*\n\s*)?name:\s*(.*?),\n", re.S),
    re.compile(r"\bDressed\(\s*(?:key:[^\n]*\n\s*)?name:\s*(.*?),", re.S),
    re.compile(r"\bdressed\(\s*('(?:[^'\\]|\\.)*')", re.S),
    # The first run's stages, the tabs, and a page told its name as it opens.
    re.compile(r"\b_Stage\.\w+ =>\s*('(?:[^'\\]|\\.)*')"),
    re.compile(r"\b_tabNames = \[(.*?)\]", re.S),
    re.compile(r"\bscreenName(?:: | = )('(?:[^'\\]|\\.)*')"),
)
_NUM = r"(\d+(?:\.\d+)?)"

# The files a name is drawn in besides the one that says it: the tabs and the
# first run, which the app's shell names, and what stands in more than one.
ALSO = {
    "today": ("screens/today_screen.dart", "screens/today_done_view.dart", "screens/today_done_looks.dart"),
    "explore": ("screens/explore_screen.dart", "explore/blocks/core/", "widgets/explore/parts.dart"),
    "profile": ("screens/profile_screen.dart", "widgets/profile_top.dart", "screens/journey_preview.dart"),
    "intro": ("screens/intro_screen.dart", "screens/intro_more_scenes.dart"),
    "onboarding personalize": ("screens/personalize_screen.dart",),
    "onboarding loves": ("screens/mix_screen.dart",),
    "onboarding skips": ("screens/mix_screen.dart",),
    "onboarding skills": ("widgets/skills_sheet.dart",),
    "onboarding crafting": ("screens/crafting_screen.dart",),
    "path act": ("paths/play/",),
    "every path": ("paths/path_view.dart", "paths/path_road.dart"),
    "goal run": ("goals/goal_run.dart",),
    "stance": ("explore/blocks/core/daily_card_line.dart",),
}


@lru_cache(maxsize=1)
def _files() -> tuple[tuple[Path, str], ...]:
    return tuple((p, p.read_text(encoding="utf-8")) for p in sorted(LIB.rglob("*.dart"))
                 if not p.name.startswith(SKIP))


@lru_cache(maxsize=1)
def screens() -> dict[str, tuple[Path, ...]]:
    """Every screen's name, and the files that give it."""
    out: dict[str, list[Path]] = {}
    for path, text in _files():
        if not any(w in text for w in ("screenName", "ScreenView(", "ressed(")):
            continue
        for named in _NAMED:
            for said in named.findall(text):
                for name in _WORD.findall(said):
                    # A name made of parts (`page ${page.id}`) is no one name.
                    if name and "$" not in name:
                        out.setdefault(name, [])
                        if path not in out[name]:
                            out[name].append(path)
    return {k: tuple(v) for k, v in sorted(out.items())}


def drawn_in(name: str) -> tuple[Path, ...]:
    """The files the screen [name] is drawn in."""
    out = [p for p in screens()[name] if p.name != "main.dart"]
    for more in ALSO.get(name, ()):
        at = LIB / more
        out += [p for p in (sorted(at.glob("*.dart")) if at.is_dir() else [at]) if p.exists() and p not in out]
    return tuple(out) or screens()[name]


def _count(pattern: str, text: str) -> list[tuple[float, int]]:
    found: Counter = Counter()
    for m in re.finditer(pattern, text, re.S):
        for g in m.groups():
            if g is not None:
                found[float(g)] += 1
    return sorted(found.items())


def _expression(text: str, start: int) -> str:
    """[text] from [start] to the comma, or the bracket, that ends what is
    there."""
    depth = 0
    for i in range(start, min(len(text), start + 400)):
        c = text[i]
        if c in "([{":
            depth += 1
        elif c in ")]}":
            if depth == 0:
                return text[start:i]
            depth -= 1
        elif c == "," and depth == 0:
            return text[start:i]
    return ""


def _voice(voice: str, text: str) -> list[tuple[float, int]]:
    """The sizes `AppText.<voice>` is given, the ones chosen among included
    (`size: short ? 31 : 38`)."""
    found: Counter = Counter()
    for m in re.finditer(rf"AppText\.{voice}\(\s*size:\s*", text):
        for n in re.findall(rf"(?<![\w.]){_NUM}(?![\w.])", _expression(text, m.end())):
            # What is compared with a screen's height is not a letter's size.
            if 9 <= float(n) <= 200:
                found[float(n)] += 1
    return sorted(found.items())


def _sides(text: str) -> list[tuple[float, int]]:
    """The sizes written as sides: inside `Pad(` and `margins(`."""
    found: Counter = Counter()
    for m in re.finditer(r"(?:\bPad\(|\bmargins\(\s*\w+,)(.{0,220}?)(?:\n\s*\),|\)\),|\)\)|child:)", text, re.S):
        if "EdgeInsets" not in m.group(1):
            continue
        for n in re.findall(rf"(?<![\w.]){_NUM}(?![\w.])", m.group(1)):
            if float(n):
                found[float(n)] += 1
    return sorted(found.items())


def _sizes(text: str) -> dict[str, list[tuple[float, int]]]:
    return {
        "display": _voice("display", text),
        "body": _voice("body", text),
        "label": _voice("label", text),
        "gaps": _count(rf"\bGap(?:\.across)?\(\s*{_NUM}\s*\)", text),
        "margins": _sides(text),
        "corners": _count(rf"\brounded\(\s*{_NUM}\s*\)", text),
    }


def sizes(name: str) -> dict[str, list[tuple[float, int]]]:
    """What the screen [name] is set in, each size with how often."""
    return _sizes("\n".join(p.read_text(encoding="utf-8") for p in drawn_in(name)))


@lru_cache(maxsize=1)
def everywhere() -> dict[str, frozenset[float]]:
    """The same for the whole app: every size there is to say another for."""
    found: dict[str, set[float]] = {}
    for _, text in _files():
        for what, seen in _sizes(text).items():
            found.setdefault(what, set()).update(n for n, _ in seen)
    return {k: frozenset(v) for k, v in found.items()}


def _plain(n: float) -> str:
    return f"{n:.4g}"


def main(argv: list[str]) -> int:
    known = screens()
    if argv == ["--json"]:
        print(json.dumps(list(known), ensure_ascii=False))
        return 0
    if not argv:
        for name, files in known.items():
            print(f"{name:28} {', '.join(str(f.relative_to(ROOT)) for f in files)}")
        print(f"\n{len(known)} screens; one by name says what it is set in")
        return 0
    name = " ".join(argv)
    if name not in known:
        print(f"no screen is called {name!r}; python3 tool/remote/look.py lists them")
        return 1
    print(f"{name}: {', '.join(str(f.relative_to(ROOT)) for f in drawn_in(name))}")
    for what, found in sizes(name).items():
        if found:
            print(f"  {what:9}" + "  ".join(_plain(n) + (f" (x{c})" if c > 1 else "") for n, c in found))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
