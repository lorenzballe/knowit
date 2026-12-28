"""What the screens' parts share (profile, paywall, onboarding, games,
notifications, messages, looks): words by language, a part's layouts aimed
by audience, and the names the app knows, read from the app's own code so
the checker and the app can never disagree about them.

The app reads these parts in lib/remote/remote_screens.dart and
lib/remote/remote_messages.dart; docs/REMOTE.md says it all in words.
"""
from __future__ import annotations

import re
from functools import lru_cache
from pathlib import Path

from parts.app import LANGUAGES, check_audience

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent.parent
SCREENS = ROOT / "lib" / "remote" / "remote_screens.dart"
MESSAGES = ROOT / "lib" / "remote" / "remote_messages.dart"
GAMES = ROOT / "lib" / "explore" / "blocks" / "core" / "quick_games_block.dart"

_ID = re.compile(r"^[a-z0-9][a-z0-9-]{0,59}$")


def listed(items) -> str:
    return ", ".join(str(i) for i in items)


@lru_cache(maxsize=None)
def dart_strings(path: str, name: str) -> tuple[str, ...]:
    """The words of the Dart constant [name] (a List or a Set of strings)
    in [path], in order."""
    text = Path(path).read_text(encoding="utf-8")
    m = re.search(rf"\b{re.escape(name)}\s*=\s*[\[{{](.*?)[\]}}];", text, re.S)
    if not m:
        raise LookupError(f"{name} is not declared in {path}")
    return tuple(re.findall(r"'([^']+)'", m.group(1)))


def screens(name: str) -> tuple[str, ...]:
    return dart_strings(str(SCREENS), name)


def messages(name: str) -> tuple[str, ...]:
    return dart_strings(str(MESSAGES), name)


@lru_cache(maxsize=1)
def quick_games() -> tuple[str, ...]:
    """The games the challenges hold, by key, in the build's order
    (kQuickGames)."""
    text = GAMES.read_text(encoding="utf-8")
    start = text.index("const List<QuickGame> kQuickGames")
    end = text.index("];", start)
    return tuple(re.findall(r"key:\s*'([a-z-]+)'", text[start:end]))


@lru_cache(maxsize=1)
def bet_games() -> tuple[str, ...]:
    """The games of bets among them: the ones that take a number of rounds."""
    return tuple(g for g in quick_games() if g.startswith("bets-"))


@lru_cache(maxsize=1)
def looks() -> dict[str, tuple[str, ...]]:
    """Each look the server can pick (LooksRemote.kinds), and its names."""
    text = SCREENS.read_text(encoding="utf-8")
    start = text.index("static const Map<String, List<String>> kinds")
    end = text.index("};", start)
    out = {}
    for key, names in re.findall(r"'(\w+)':\s*\[([^\]]*)\]", text[start:end]):
        out[key] = tuple(re.findall(r"'([^']+)'", names))
    return out


def words(value, where: str, limit: int, *, required: bool = True) -> list[str]:
    """Words for the reader: one string for every language, or one per
    language with `en`, which every other falls back on."""
    if value is None:
        return [f"{where}: is missing"] if required else []
    if isinstance(value, str):
        if not value.strip():
            return [f"{where}: is the words, not empty"]
        if len(value) > limit:
            return [f"{where}: is {len(value)} characters; at most {limit}"]
        return []
    if not isinstance(value, dict) or not value:
        return [f"{where}: is words, one string or one per language like {{\"en\": \"…\", \"it\": \"…\"}}"]
    problems = []
    for lang, text in value.items():
        if lang not in LANGUAGES:
            problems.append(f"{where}: {lang!r} is not one of the app's languages ({listed(LANGUAGES)})")
        elif not isinstance(text, str) or not text.strip():
            problems.append(f"{where}.{lang}: is the words, not empty")
        elif len(text) > limit:
            problems.append(f"{where}.{lang}: is {len(text)} characters; at most {limit}")
    if "en" not in value:
        problems.append(f"{where}: has no \"en\", which every language without its own falls back to")
    return problems


def each_word(value) -> list[tuple[str, str]]:
    """Every (language, words) in a value of words: `*` for one string."""
    if isinstance(value, str):
        return [("*", value)]
    if isinstance(value, dict):
        return [(k, v) for k, v in value.items() if isinstance(v, str)]
    return []


def word_in(value, lang: str):
    """The words of [value] for [lang], as the app picks them."""
    if isinstance(value, str):
        return value
    if isinstance(value, dict):
        return value.get(lang) if isinstance(value.get(lang), str) else value.get("en")
    return None


def is_id(value) -> bool:
    return isinstance(value, str) and bool(_ID.match(value))


def name_list(value, where: str, known, *, empty_ok: bool = True) -> list[str]:
    """A list of names, each one of [known], none twice."""
    if not isinstance(value, list):
        return [f"{where}: is a list of {listed(known)}"]
    problems = []
    if not value and not empty_ok:
        problems.append(f"{where}: names at least one of {listed(known)}")
    for v in value:
        if v not in known:
            problems.append(f"{where}: {v!r} is not one of {listed(known)}")
    if len(set(map(str, value))) != len(value):
        problems.append(f"{where}: names one twice")
    return problems


def layouts(doc, part: str, check_layout) -> list[str]:
    """A part that is one layout, or `{"layouts": [...]}` aimed by
    audience: each layout checked by [check_layout](layout, where), which
    returns its problems, and every audience checked."""
    if doc is None:
        return []
    if not isinstance(doc, dict):
        return [f"is an object (or null for the build's own {part})"]
    # A note for people, `_`, says what the part is for; the app never reads it.
    doc = {k: v for k, v in doc.items() if k != "_"}
    problems = []
    if "layouts" in doc:
        ls = doc["layouts"]
        if not isinstance(ls, list) or not ls:
            return ["layouts: is a list of layouts, each with its own audience; the first that lets a reader in is theirs"]
        for i, layout in enumerate(ls):
            where = f"layouts[{i}]"
            if not isinstance(layout, dict):
                problems.append(f"{where}: is an object")
                continue
            problems += check_audience(layout.get("audience"), f"{where}.audience")
            problems += check_layout({k: v for k, v in layout.items() if k not in ("audience", "_")}, where)
        rest = {k: v for k, v in doc.items() if k not in ("layouts", "audience")}
        if rest:
            problems += check_layout(rest, "(for everybody else)")
    else:
        problems += check_layout({k: v for k, v in doc.items() if k != "audience"}, "")
    problems += check_audience(doc.get("audience"), "audience")
    return problems


def lookups(by, where: str, most: int = 20) -> list[str]:
    """Words a search finds something by: lists of them by language, English
    among them, as every reader is answered by the English ones too."""
    if not isinstance(by, dict) or "en" not in by:
        return [f"{where}: is lists of words by language, English among them"]
    out = []
    for lang, said in by.items():
        here = f"{where}.{lang}"
        if lang not in LANGUAGES:
            out.append(f"{here}: is not one of the app's languages ({listed(LANGUAGES)})")
        if not isinstance(said, list) or not 1 <= len(said) <= most \
                or not all(isinstance(w, str) and 1 <= len(w.strip()) <= 40 for w in said):
            out.append(f"{here}: is a list of 1 to {most} words, of 40 letters at the most")
        elif len({w.strip().lower() for w in said}) != len(said):
            out.append(f"{here}: has a word twice")
    return out


def at(where: str, key: str) -> str:
    return f"{where}.{key}" if where else key
