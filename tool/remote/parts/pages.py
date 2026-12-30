"""Whole screens of ours, from the server (remote/pages/<id>/).

A folder is a page: `page.html`, made with the card kit (docs/cards/kit/),
`page.json`, which says what the app needs to know of it, and `assets/`, its
pictures and sounds, put inside it as the bundle is made.

    remote/pages/winter-quiz/page.json
    {"title": {"en": "The winter quiz"}, "bar": true,
     "ground": {"light": "#F5F3EE", "dark": "#000000"}}

The bundler writes each to `web/cards/remote/screens/<id>.html`, and names it
in the document with the hash of what is in it. The app fetches every page as
the document arrives (lib/remote/remote_pages.dart), and shows it where
something leads to it: a message (`messages`, the style `page`), a section of
Explore (the block `web`), a step of a path (the kind `page`), or in the place
of one of the build's own screens (`style.screens.<name>.page`).

What a page may never be is what is bought, or who the reader is: nothing of
the paywall, of the account or of the first run is a page, and a page asks for
no purchase, no permission and no name. What it can say to the app, and what
it can ask it for (the reader's cards, the subjects, what others answered), is
in docs/cards/kit/astute-bridge.js. What it asks readers in front of everybody
is in page.json, each question with how many answers it has:

    "asks": {"square": 3}

and is said with `Astute.say('square', 2)`, which comes back with everybody
else's answers.
"""
from __future__ import annotations

import json
import re
from pathlib import Path

from parts import cards as cards_part
from parts import kit

ROOT = kit.ROOT
SOURCES = ROOT / "remote" / "pages"
PUBLISHED = ROOT / "web" / "cards" / "remote" / "screens"
# As the app reads it, against https://astutetheapp.com/cards/.
PAGE_DIR = "remote/screens"

# Each is fetched ahead by every phone that has the document.
MOST = 24
PAGE_MAX = 200_000
ASSEMBLED_MAX = 600_000

KEYS = ("title", "bar", "ground", "asks")
_ASK = re.compile(r"^[a-z0-9]{1,24}$")
_HEX = re.compile(r"^#[0-9a-fA-F]{6}$")
_SAYS = re.compile(r"\bAstute\.(close|go|at|done|keep)\b")
# What only the app may ask for: Apple's 3.1.1 and 5.1.1, and our own rule.
_NOT_HERE = (
    (re.compile(r"\bbuy now\b|\bsubscribe (?:now|for)\b|\bstart (?:your )?free trial\b|[€$£]\s?\d", re.I),
     "speaks of a price, or sells: what is bought is the app's own page"),
    (re.compile(r"\b(?:type|enter|your)\s+(?:e-?mail|password)\b|type=[\"'](?:email|password|tel)[\"']", re.I),
     "asks who the reader is: a page never does"),
    (re.compile(r"\bnavigator\.(?:geolocation|mediaDevices|contacts)\b|Notification\.requestPermission"),
     "asks the phone for a permission: a page never does"),
)


def load_page(folder: Path) -> dict:
    """One page's folder, as the document carries it, with what the checker
    needs beside it under keys that start with `_` (never published)."""
    entry: dict = {"_folder": folder.name, "_problems": []}
    told, page = folder / "page.json", folder / "page.html"
    if told.is_file():
        try:
            said = json.loads(told.read_text(encoding="utf-8"))
        except json.JSONDecodeError as e:
            entry["_problems"].append(f"page.json is not JSON: {e}")
            said = {}
        if isinstance(said, dict):
            entry.update(said)
        else:
            entry["_problems"].append("page.json is an object")
    else:
        entry["_problems"].append("has no page.json, which says its title")
    for name in sorted(p.name for p in folder.iterdir()):
        if name not in ("page.json", "page.html", "assets") and not name.startswith("."):
            entry["_problems"].append(f"{name}: a page's folder holds page.json, page.html and assets/, nothing else")
    if not page.is_file():
        entry["_problems"].append("has no page.html")
        return entry
    raw = page.read_text(encoding="utf-8")
    html, problems = cards_part.inline_assets(raw, folder)
    entry["_raw"], entry["_html"] = raw, html
    entry["_problems"] += problems
    entry["page"] = f"{PAGE_DIR}/{folder.name}.html?v={cards_part.page_hash(html)}"
    return entry


def load(root: Path = SOURCES) -> dict | None:
    """remote/pages/ as the document's part, by id; None when there is none."""
    if not root.is_dir():
        return None
    folders = sorted(p for p in root.iterdir() if p.is_dir() and not p.name.startswith("."))
    return {f.name: load_page(f) for f in folders} or None


def ids() -> tuple[str, ...]:
    """The pages there are, by id: what a message, a section, a step or a
    screen may name."""
    if not SOURCES.is_dir():
        return ()
    return tuple(sorted(p.name for p in SOURCES.iterdir() if (p / "page.html").is_file()))


def published(doc) -> dict | None:
    """The part as the document carries it."""
    if not isinstance(doc, dict):
        return doc
    return {k: {a: b for a, b in v.items() if not a.startswith("_")} for k, v in doc.items() if isinstance(v, dict)}


def files_of(doc) -> dict[str, bytes]:
    """The files to publish, by name under web/cards/remote/screens/."""
    if not isinstance(doc, dict):
        return {}
    return {f"{k}.html": v["_html"].encode("utf-8") for k, v in doc.items() if isinstance(v, dict) and "_html" in v}


def _gate():
    return cards_part._gate().pages


def check_page(name: str, entry: dict, where: str) -> list[str]:
    problems = [f"{where}: {p}" for p in entry.get("_problems", [])]
    if not kit.is_id(name):
        problems.append(f"{where}: the folder's name is the page's id: lower-case words joined by hyphens")
    problems += [f"{where}: {k!r} is not a key of a page ({kit.listed(KEYS)})"
                 for k in entry if k not in KEYS and k != "page" and not k.startswith("_")]
    problems += kit.words(entry.get("title"), f"{where}.title", 60)
    if "bar" in entry and not isinstance(entry["bar"], bool):
        problems.append(f"{where}.bar: is true or false (whether the app lays its own way out over it)")
    ground = entry.get("ground")
    if ground is not None:
        both = ground if isinstance(ground, dict) else {"light": ground, "dark": ground}
        if set(both) - {"light", "dark"} or not both or any(not isinstance(c, str) or not _HEX.match(c) for c in both.values()):
            problems.append(f"{where}.ground: is a colour, or {{\"light\": \"#…\", \"dark\": \"#…\"}}")
    asks = entry.get("asks", {})
    if not isinstance(asks, dict) or len(asks) > 12:
        problems.append(f"{where}.asks: is what the page asks, by name, with how many answers each has; twelve at the most")
        asks = {}
    for ask, many in asks.items():
        if not _ASK.match(ask) or len(f"page-{name}-{ask}") > 64:
            problems.append(f"{where}.asks: {ask!r} is a short name, small letters and digits (it is counted under page-{name}-{ask})")
        if not isinstance(many, int) or isinstance(many, bool) or not 2 <= many <= 20:
            problems.append(f"{where}.asks.{ask}: is how many answers it has, 2 to 20")
    raw, html = entry.get("_raw"), entry.get("_html")
    if raw is None or html is None:
        return problems
    if asks and "Astute.say(" not in raw:
        problems.append(f"{where}.asks: the page never says an answer (Astute.say), so nobody's would be there")
    for ask in re.findall(r"Astute\.say\(\s*['\"]([^'\"]+)['\"]", raw):
        if ask not in asks:
            problems.append(f"{where}.asks: the page says an answer to {ask!r}, which is not there: the server would count nothing")
    if len(raw.encode("utf-8")) > PAGE_MAX:
        problems.append(f"{where}: page.html is {len(raw.encode('utf-8')) // 1000} KB; at most {PAGE_MAX // 1000} (pictures go in assets/)")
    if len(html.encode("utf-8")) > ASSEMBLED_MAX:
        problems.append(f"{where}: with its assets it is {len(html.encode('utf-8')) // 1000} KB; at most {ASSEMBLED_MAX // 1000}")
    for host in cards_part.hosts_named(html):
        problems.append(f"{where}: names {host}; a page reaches nothing outside it")
    problems += [f"{where}: {p}" for p in borrowed(html)]
    for found, why in _NOT_HERE:
        m = found.search(cards_part.COMMENT.sub("", raw))
        if m:
            problems.append(f"{where}: {why} ({m.group(0)!r})")
    if "astute-bridge.js" in html:
        problems.append(f"{where}: loads the bridge itself; the app puts it in every page")
    if "Astute." not in html:
        problems.append(f"{where}: never speaks to the app; a page at least begins with Astute.ready() (docs/cards/kit/template-screen.html)")
    if entry.get("bar") is False and "Astute.close" not in html:
        problems.append(f"{where}: has no way out: with \"bar\": false the page draws one itself, and calls Astute.close()")
    return problems


def borrowed(html: str) -> list[str]:
    """What the bank asks of any page of the kit's: everything it loads is the
    kit's or is inside it, and it asks nothing of the network."""
    gate = _gate()
    files = gate.kit_files()
    out: list[str] = []
    for tag in gate.LINK.findall(html):
        rel = (gate._attr(tag, "rel") or "").lower().split()
        href = gate._attr(tag, "href") or ""
        if "stylesheet" in rel and gate.resolve(href, files) is None:
            out.append(f"links {href!r}, which is not in the kit")
    for attrs in gate.SCRIPT_SRC.findall(html):
        src = gate._attr(attrs, "src") or ""
        if gate.resolve(src, files) is None:
            out.append(f"loads the script {src!r}, which is not in the kit")
    for ref in gate.KIT_URL.findall(html):
        if gate.resolve(ref, files) is None:
            out.append(f"Kit.url names {ref!r}, which is not in the kit")
    for _, ref in gate.CSS_URL.findall(gate.CSS_DATA.sub("", html)):
        if not ref.startswith(("data:", "#")) and gate.resolve(ref, files) is None:
            out.append(f"a stylesheet points at {ref!r}: a picture goes in assets/, a font is the kit's")
    for _, ref in gate.MEDIA_SRC.findall(html):
        if not ref.startswith(("data:", "#")):
            out.append(f"shows {ref[:60]!r} from outside the page: put it in assets/")
    if m := gate.NETWORK.search(html):
        out.append(f"asks the network ({m.group(0).strip()}): a page has everything it needs inside it")
    if m := gate.ELSEWHERE.search(html):
        out.append(f"a <{m.group(1).lower()}> loads or sends something elsewhere")
    return out


def check(doc) -> list[str]:
    if doc is None:
        return []
    if not isinstance(doc, dict):
        return ["is the pages by id, or nothing at all"]
    problems = []
    if len(doc) > MOST:
        problems.append(f"{len(doc)} pages; at most {MOST}: every phone fetches each of them")
    for name, entry in doc.items():
        problems += check_page(name, entry, f"pages/{name}") if isinstance(entry, dict) else [f"pages/{name}: is a page"]
    return problems
