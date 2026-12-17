"""Cards published from the server (remote/cards/): new cards, and new
versions of the bank's own, that reach every phone with the remote document,
without a release.

    remote/cards/<id>/card.json     the card: the bank's own fields
    remote/cards/<id>/page.html     its face, a page made with the card kit
    remote/cards/<id>/assets/...    pictures and sounds the page shows
    remote/cards/<id>/thumbs/       its pictures, front and back, taken by
                                    tool/remote/card_thumbs.py (optional)

A card here is held to the bank's own gate (tool/cards/check.py and
tool/cards/pages.py: its words, tags, source, and a page that links the kit
and nothing else, in the kit's single-card mode, with Kit.play), and to a few
rules of its own: its folder is its id; a card that takes the place of one
of the bank's says so (`"override": true`) and a new one does not; a page
names no host but ours; nothing weighs more than it may.

The bundler puts each page's assets inside it as data (`assets/sun.webp`
becomes `data:image/webp;base64,…`), so the page needs nothing from anywhere,
publishes it as web/cards/remote/<id>.html, and puts the card in the remote
document with the page named by the hash of what is in it:

    "web": {"page": "remote/<id>.html?v=<hash>", "bytes": …, "kit": 2, …}

The app reads the part in lib/remote/remote_cards.dart; docs/REMOTE.md,
"`cards`", tells the owner how to publish one in plain steps.
"""
from __future__ import annotations

import base64
import contextlib
import copy
import hashlib
import importlib.util
import json
import re
import sys
from functools import lru_cache
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent.parent
CARDS_TOOL = ROOT / "tool" / "cards"
SOURCES = ROOT / "remote" / "cards"

# Where the bundler publishes the pages, and the name the app reads them by
# (lib/data/card_pages.dart resolves it against https://astutetheapp.com/cards/).
PUBLISHED = ROOT / "web" / "cards" / "remote"
PAGE_DIR = "remote"

# How many cards the server may publish at once: each is in the document
# every phone downloads, and each page is fetched ahead by every phone.
MOST = 60
# The page as written, and once its assets are inside it.
PAGE_MAX = 200_000
ASSEMBLED_MAX = 450_000
ASSET_MAX = 150_000
# What the card as the document carries it may weigh, page aside.
CARD_JSON_MAX = 12_000
QUESTION_CHARS = 200
ANSWER_CHARS = 420

ID = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")
ID_CHARS = 60
# The keys a remote card has beyond the bank's.
EXTRA_KEYS = ("override", "deal")
ASSET_TYPES = {
    "png": "image/png", "jpg": "image/jpeg", "jpeg": "image/jpeg", "webp": "image/webp",
    "gif": "image/gif", "svg": "image/svg+xml", "mp3": "audio/mpeg", "m4a": "audio/mp4",
}
ASSET_NAME = re.compile(r"^[A-Za-z0-9_-]+(?:\.[A-Za-z0-9_-]+)*\.[A-Za-z0-9]+$")
ASSET_REF = re.compile(r"(?<![\w/.-])assets/([A-Za-z0-9_.-]+)")
# The hosts a page may name at all: ours, the SVG namespace, and the kit's
# own CDN copies, which the app replaces with the kit's files (and which
# tool/cards/pages.py checks are the kit's). The app shuts the network out
# of every page regardless (kPagePolicy in lib/widgets/web/card_kit.dart).
HOSTS = {
    "astutetheapp.com", "www.astutetheapp.com", "www.w3.org", "w3.org",
    "cdn.jsdelivr.net", "unpkg.com", "cdnjs.cloudflare.com",
    "fonts.googleapis.com", "fonts.gstatic.com",
}
URL = re.compile(r"(?:https?:)?//([A-Za-z0-9.-]+\.[A-Za-z]{2,})(?=[/:\"'\s)>?#]|$)")
COMMENT = re.compile(r"<!--[\s\S]*?-->")
# What a card left out of card.json is taken to be: the bank's tags, set to
# the most neutral word each has. Written out in card.json, they are its own.
DEFAULTS = {
    "principle": "none", "era": "timeless", "region": "none", "hook": "story",
    "mood": "wonder", "numeracy": 0, "abstraction": "concrete",
    "shelf_life": "evergreen", "mature": False, "language": "en",
}


# --------------------------------------------------------------------------
# The bank's own gate, borrowed

@lru_cache(maxsize=1)
def _gate():
    """tool/cards/check.py, loaded under a name of its own: this folder has a
    check.py too."""
    # Last on the path: its check.py and bundle.py must not stand in for
    # this folder's own.
    if str(CARDS_TOOL) not in sys.path:
        sys.path.append(str(CARDS_TOOL))
    spec = importlib.util.spec_from_file_location("cards_gate", CARDS_TOOL / "check.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


@lru_cache(maxsize=1)
def _schema():
    return _gate().load_schema()


@lru_cache(maxsize=1)
def _banned():
    return _gate().load_banned()


@lru_cache(maxsize=1)
def bank() -> dict:
    """The bank's cards by id: whether each is retired, and its face."""
    out = {}
    for path in sorted((CARDS_TOOL / "bank").glob("*/*.json")):
        card = json.loads(path.read_text(encoding="utf-8"))
        out[card["id"]] = {"disabled": bool(card.get("disabled")), "place": bool(card.get("place"))}
    return out


@contextlib.contextmanager
def _page_limit(limit: int):
    pages = _gate().pages
    was = pages.MAX_BYTES
    pages.MAX_BYTES = limit
    try:
        yield
    finally:
        pages.MAX_BYTES = was


# --------------------------------------------------------------------------
# Reading remote/cards/

def page_hash(html: str) -> str:
    """The hash a page is named by (CardPages.matches)."""
    return hashlib.sha256(html.encode("utf-8")).hexdigest()[:12]


def page_ref(card_id: str, html: str) -> str:
    """The name the app fetches a page by: its file, and the hash of what is
    in it."""
    return f"{PAGE_DIR}/{card_id}.html?v={page_hash(html)}"


THUMB_MAX = 200_000


def thumbs_of(folder: Path, html: str | None) -> dict[str, bytes] | None:
    """The card's two pictures, when they were taken from the page as it is
    now ([html]); None when there are none, or they are of another page."""
    t = folder / "thumbs"
    try:
        taken = json.loads((t / "page.json").read_text(encoding="utf-8")).get("v")
    except (OSError, ValueError, AttributeError):
        return None
    if html is None or taken != page_hash(html):
        return None
    out = {}
    for side in ("front", "back"):
        path = t / f"{side}.webp"
        if not path.is_file():
            return None
        out[side] = path.read_bytes()
    return out


def inline_assets(html: str, folder: Path) -> tuple[str, list[str]]:
    """The page with every `assets/<name>` it names put inside it as data,
    and the problems: a name with no file, a file too big or of a kind a
    card cannot show."""
    problems: list[str] = []
    cache: dict[str, str] = {}

    def swap(m: re.Match) -> str:
        name = m.group(1)
        if name in cache:
            return cache[name]
        path = folder / "assets" / name
        kind = ASSET_TYPES.get(name.rsplit(".", 1)[-1].lower())
        if not path.is_file():
            problems.append(f"the page shows assets/{name}, which is not in its assets/ folder")
            cache[name] = m.group(0)
            return m.group(0)
        if kind is None:
            problems.append(f"assets/{name}: a card shows pictures and sounds ({', '.join(sorted(ASSET_TYPES))})")
            cache[name] = m.group(0)
            return m.group(0)
        data = path.read_bytes()
        if len(data) > ASSET_MAX:
            problems.append(f"assets/{name} is {len(data) // 1000} KB; at most {ASSET_MAX // 1000} each")
        cache[name] = f"data:{kind};base64,{base64.b64encode(data).decode('ascii')}"
        return cache[name]

    return ASSET_REF.sub(swap, html), problems


def load_card(folder: Path) -> dict:
    """One card's folder, as the document carries it, with what the checker
    needs beside it under keys that start with `_` (never published)."""
    entry: dict = {"_folder": folder.name, "_problems": []}
    card_path, page_path = folder / "card.json", folder / "page.html"
    if not card_path.is_file():
        entry["_problems"].append("has no card.json")
        return entry
    try:
        card = json.loads(card_path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        entry["_problems"].append(f"card.json is not JSON: {e}")
        return entry
    if not isinstance(card, dict):
        entry["_problems"].append("card.json is one object: the card")
        return entry
    for name in sorted(p.name for p in folder.iterdir()):
        if name not in ("card.json", "page.html", "assets", "thumbs") and not name.startswith("."):
            entry["_problems"].append(f"{name}: a card's folder holds card.json, page.html, assets/ and thumbs/, nothing else")
    if isinstance(card.get("web"), dict) and "thumbs" in card["web"]:
        entry["_problems"].append("web.thumbs: the pictures are taken (python3 tool/remote/card_thumbs.py), not written")
        card["web"] = {k: v for k, v in card["web"].items() if k != "thumbs"}
    for key, value in DEFAULTS.items():
        card.setdefault(key, value)
    if "difficulty" not in card:
        card["difficulty"] = "easy" if card.get("kind", "read") == "read" else "medium"
    card.setdefault("kind", "read")
    entry.update(card)
    assets = folder / "assets"
    if assets.is_dir():
        for path in sorted(assets.iterdir()):
            if path.is_dir() or not ASSET_NAME.match(path.name):
                entry["_problems"].append(f"assets/{path.name}: a plain file name, like sun-rise.webp")
    if page_path.is_file():
        raw = page_path.read_text(encoding="utf-8")
        entry["_raw"] = raw
        html, problems = inline_assets(raw, folder)
        entry["_problems"] += problems
        entry["_html"] = html
        cid = str(card.get("id", folder.name))
        if isinstance(entry.get("web"), dict):
            entry["web"] = {**entry["web"], "page": page_ref(cid, html),
                            "bytes": len(html.encode("utf-8"))}
            pictures = thumbs_of(folder, html)
            if pictures is not None:
                v = page_hash(html)
                entry["web"]["thumbs"] = {side: f"{PAGE_DIR}/{cid}-{side}.webp?v={v}" for side in pictures}
                entry["_thumbs"] = pictures
                for side, data in pictures.items():
                    if len(data) > THUMB_MAX:
                        entry["_problems"].append(f"thumbs/{side}.webp is {len(data) // 1000} KB; at most {THUMB_MAX // 1000}")
            elif (folder / "thumbs").exists():
                entry["_problems"].append(f"thumbs/ were taken from another page: python3 tool/remote/card_thumbs.py {cid}")
    elif "web" in card:
        entry["_problems"].append("has a web face but no page.html beside it")
    return entry


def load(root: Path = SOURCES) -> dict | None:
    """remote/cards/ as the document's part: {"cards": [...]}, or None when
    there is no card to publish."""
    if not root.is_dir():
        return None
    folders = sorted(p for p in root.iterdir() if p.is_dir() and not p.name.startswith("."))
    if not folders:
        return None
    return {"cards": [load_card(f) for f in folders]}


def published(doc) -> dict:
    """The part as the document carries it: the cards without the checker's
    keys. None stays None."""
    if not isinstance(doc, dict):
        return doc
    return {**doc, "cards": [{k: v for k, v in c.items() if not k.startswith("_")}
                             for c in doc.get("cards") or [] if isinstance(c, dict)]}


def pages_of(doc) -> dict[str, str | bytes]:
    """The files to publish, by name under web/cards/remote/: each page, and
    its pictures when it has them."""
    out: dict[str, str | bytes] = {}
    if not isinstance(doc, dict):
        return out
    for c in doc.get("cards") or []:
        if isinstance(c, dict) and "_html" in c and isinstance(c.get("id"), str):
            out[f"{c['id']}.html"] = c["_html"]
            for side, data in (c.get("_thumbs") or {}).items():
                out[f"{c['id']}-{side}.webp"] = data
    return out


# --------------------------------------------------------------------------
# The check

def hosts_named(html: str) -> list[str]:
    """Every host the page names that is not ours, the SVG namespace or the
    kit's: once each, in order."""
    out: list[str] = []
    for host in URL.findall(COMMENT.sub("", html)):
        host = host.lower()
        if host not in HOSTS and host not in out:
            out.append(host)
    return out


def check_card(entry: dict, where: str) -> list[str]:
    problems = [f"{where}: {p}" for p in entry.get("_problems", [])]
    cid = entry.get("id")
    folder = entry.get("_folder")
    if not isinstance(cid, str) or not ID.match(cid) or len(cid) > ID_CHARS:
        return problems + [f"{where}: id is lower-case words joined by hyphens, like \"space-first-light\", up to {ID_CHARS} characters"]
    if folder is not None and folder != cid:
        problems.append(f"{where}: the folder is {folder!r} but the card is {cid!r}: the folder is named for the card")
    for key in EXTRA_KEYS:
        if key in entry and not isinstance(entry[key], bool):
            problems.append(f"{where}.{key}: is true or false")
    known = bank().get(cid)
    if known is not None:
        if entry.get("override") is not True:
            problems.append(f"{where}: {cid} is a card of the bank already; to replace it on every phone, say \"override\": true")
        if known["disabled"]:
            problems.append(f"{where}: {cid} is retired in the bank; publish a new card instead")
    elif entry.get("override") is True:
        problems.append(f"{where}: \"override\" replaces a card of the bank, and there is none called {cid}")
    if entry.get("deal") is True and entry.get("place"):
        problems.append(f"{where}: a card about a place is dealt only where it is; it cannot be dealt to everybody")

    card = {k: v for k, v in entry.items() if not k.startswith("_") and k not in EXTRA_KEYS}
    web = card.get("web")
    if not isinstance(web, dict):
        problems.append(f"{where}: a card from the server has a page (web), made with the card kit")
    else:
        if "html" in web:
            problems.append(f"{where}.web.html: the page is page.html beside card.json")
        kit = web.get("kit")
        gate_kit = _gate().pages.KIT_VERSION
        if not isinstance(kit, int) or isinstance(kit, bool) or not 1 <= kit <= gate_kit:
            problems.append(f"{where}.web.kit: is the version of the kit the page is made with, 1 to {gate_kit}")
    question = card.get("question")
    if isinstance(question, str) and len(question) > QUESTION_CHARS:
        problems.append(f"{where}.question: is {len(question)} characters; at most {QUESTION_CHARS}, to sit on a cover and a poster")
    answer = card.get("answer")
    if isinstance(answer, str) and len(answer) > ANSWER_CHARS:
        problems.append(f"{where}.answer: is {len(answer)} characters; at most {ANSWER_CHARS}")
    size = len(json.dumps(card, ensure_ascii=False).encode("utf-8"))
    if size > CARD_JSON_MAX:
        problems.append(f"{where}: card.json is {size // 1000} KB; at most {CARD_JSON_MAX // 1000}")

    raw, html = entry.get("_raw"), entry.get("_html")
    if raw is not None and len(raw.encode("utf-8")) > PAGE_MAX:
        problems.append(f"{where}: page.html is {len(raw.encode('utf-8')) // 1000} KB; at most {PAGE_MAX // 1000} (pictures go in assets/)")
    if html is not None:
        for host in hosts_named(html):
            problems.append(f"{where}: the page names {host}; a card reaches nothing outside it, and links only astutetheapp.com")
        if "Kit.play" not in html:
            problems.append(f"{where}: the page registers Kit.play.card, so it can be played through and photographed")

    # The bank's gate: shape, words, tags, source, and the page's own rules.
    gated = copy.deepcopy(card)
    if isinstance(gated.get("web"), dict):
        # The bank's cards keep their page beside them; the name and size
        # are the bundler's, as they are for the bank.
        gated["web"] = {k: v for k, v in gated["web"].items() if k not in ("page", "bytes", "thumbs")}
    if html is not None:
        gated["_html"] = html
    try:
        with _page_limit(ASSEMBLED_MAX):
            found = _gate().check_card(gated, schema=_schema(), banned=_banned())
    except (KeyError, TypeError, AttributeError) as e:
        found = [f"the card is missing what the bank's gate reads ({e})"]
    problems += [f"{where}: {p}" for p in found]
    return problems


def check(doc) -> list[str]:
    if doc is None:
        return []
    if not isinstance(doc, dict):
        return ["is {\"cards\": […]}, or nothing at all"]
    problems = [f"{k!r} is not a key of cards (cards)" for k in doc if k != "cards"]
    cards = doc.get("cards")
    if not isinstance(cards, list):
        return problems + ["cards: is a list of cards"]
    if len(cards) > MOST:
        problems.append(f"cards: {len(cards)} cards; at most {MOST} at once (retire the oldest into the bank)")
    seen: set[str] = set()
    for i, entry in enumerate(cards):
        where = f"cards[{i}]" if not isinstance(entry, dict) else f"cards/{entry.get('_folder') or entry.get('id') or i}"
        if not isinstance(entry, dict):
            problems.append(f"{where}: is a card")
            continue
        cid = entry.get("id")
        if isinstance(cid, str):
            if cid in seen:
                problems.append(f"{where}: {cid} is published twice")
            seen.add(cid)
        problems += check_card(entry, where)
    return problems
