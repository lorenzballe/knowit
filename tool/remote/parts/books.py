"""Books from the server (remote/books/): a new cover for a book of the bank,
its title or areas changed, the book hidden — or a whole new book, cards,
cover, summary and voice — on every phone, without a release.

    remote/books/<id>/book.json          the book: what it is, and where it goes
    remote/books/<id>/cover.jpg          its cover (or .png, .webp), 2:3
    remote/books/<id>/cards/1.json ...   a new book's ideas, one card each, in order
    remote/books/<id>/summary.json       its summary, read and heard (optional)
    remote/books/<id>/audio/part-1.mp3   each part of the summary read aloud (optional)

A folder named for a book of the bank says `"override": true`, and may only
change how the book is shown: its cover, title (by language), author's line,
badge, areas, place on the shelf, audience, or hide it. A folder named for
no book of the bank is a new book: its title, author, year, subject and four
to eight cards are all required, each card held to the bank's own gate
(tool/cards/check.py) and its summary to the summaries' (tool/cards/
summaries.py).

Every cover carries `cover.source`: where the picture comes from and on what
terms (drawn for Astute; or the publisher, the licence and the link). The
bundler refuses a cover without one: a cover with no recorded source is a
legal risk the app does not take again.

The bundler publishes each file under web/cards/remote/books/, named in the
document by the hash of its bytes, and copies each cover and summary into
the build too (assets/books/), so a book the build ships with shows on a
phone that has never been online:

    "cover":   {"file": "remote/books/<id>-cover.jpg?v=<hash>", "bytes": …,
                "width": …, "height": …, "source": "…"}
    "summary": {"file": "remote/books/summaries/<id>.json?v=<hash>", …}
    "audio":   [{"file": "remote/books/audio/<id>-1.mp3?v=<hash>", "bytes": …}]

The app reads the part in lib/remote/remote_books.dart; docs/REMOTE.md,
"`books`", tells the owner how to change a cover and how to add a book, in
plain steps.
"""
from __future__ import annotations

import copy
import hashlib
import io
import json
import re
from functools import lru_cache
from pathlib import Path

from . import cards as cards_part
from .app import check_audience, LANGUAGES

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent.parent
SOURCES = ROOT / "remote" / "books"
BANK = ROOT / "tool" / "cards" / "bank"

# Where the bundler publishes the files (served at
# https://astutetheapp.com/cards/remote/books/), the name the app fetches
# them by, and where it copies what the build carries.
PUBLISHED = ROOT / "web" / "cards" / "remote" / "books"
FILE_DIR = "remote/books"
ASSETS = ROOT / "assets" / "books"

# How many books the server may publish at once, and what each may weigh.
MOST = 80
COVER_MAX = 400_000
COVER_MIN = 2_000
COVER_WIDTH = (360, 1600)
# Two by three, as every cover in the app is drawn.
COVER_RATIO = 1.5
COVER_RATIO_SLACK = 0.03
COVER_TYPES = {"jpg": "JPEG", "jpeg": "JPEG", "png": "PNG", "webp": "WEBP"}
SOURCE_CHARS = (12, 400)
AUDIO_MAX = 8_000_000
AUDIO_MIN = 4_000
CARDS = (4, 8)
POSITION = (1, 60)
TITLE_CHARS = 80
ID = cards_part.ID
ID_CHARS = 60
# What a book of the bank may have changed from the server.
OVERRIDE_KEYS = {"id", "override", "hidden", "title", "titles", "author", "badge", "areas",
                 "position", "audience", "cover"}
NEW_KEYS = OVERRIDE_KEYS | {"year", "subject", "isbn"}
AREAS = ("money", "business", "people", "news", "health", "decide")
COVER_KEYS = {"source", "credit"}
FOLDER_FILES = {"book.json", "cover.jpg", "cover.jpeg", "cover.png", "cover.webp", "cards", "summary.json", "audio"}
CARD_FILE = re.compile(r"^([1-8])\.json$")
AUDIO_FILE = re.compile(r"^part-([1-8])\.mp3$")


# --------------------------------------------------------------------------
# The bank's books

@lru_cache(maxsize=1)
def bank_books() -> dict:
    """The books of the bank, by id, as their first card names them, with the
    subject of their cards and every card id the bank has."""
    out: dict[str, dict] = {}
    for path in sorted(BANK.glob("*/*.json")):
        card = json.loads(path.read_text(encoding="utf-8"))
        b = card.get("book")
        if isinstance(b, dict) and isinstance(b.get("id"), str) and not card.get("disabled"):
            known = out.get(b["id"])
            if known is None or b.get("part", 99) < known["book"].get("part", 99):
                out[b["id"]] = {"book": b, "topic": card.get("topic")}
    return out


@lru_cache(maxsize=1)
def bank_card_ids() -> set[str]:
    return {json.loads(p.read_text(encoding="utf-8")).get("id") for p in BANK.glob("*/*.json")}


@lru_cache(maxsize=1)
def subjects() -> set[str]:
    return {p.name for p in BANK.iterdir() if p.is_dir()}


def _summaries_tool():
    gate = cards_part._gate()  # puts tool/cards on the path
    import summaries  # noqa: E402  (tool/cards/summaries.py)
    del gate
    return summaries


# --------------------------------------------------------------------------
# Files and their names

def short_hash(data: bytes) -> str:
    """The hash a file is named by (the app checks it: RemoteBooks)."""
    return hashlib.sha256(data).hexdigest()[:12]


def file_ref(name: str, data: bytes) -> str:
    return f"{FILE_DIR}/{name}?v={short_hash(data)}"


def image_info(data: bytes):
    """(format, width, height) of a picture, or None when it is not one
    Pillow can open whole."""
    try:
        from PIL import Image
    except ImportError:  # pragma: no cover - the deploy installs it
        return None
    try:
        with Image.open(io.BytesIO(data)) as im:
            fmt, size = im.format, im.size
            im.load()
        return fmt, size[0], size[1]
    except Exception:
        return None


def is_mp3(data: bytes) -> bool:
    """An MP3: an ID3 tag, or a frame's sync word, at the start."""
    return data[:3] == b"ID3" or (len(data) > 2 and data[0] == 0xFF and (data[1] & 0xE0) == 0xE0)


# --------------------------------------------------------------------------
# Reading remote/books/

def _json(path: Path, problems: list[str], what: str):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        problems.append(f"{what} is not JSON: {e}")
        return None


def load_book(folder: Path) -> dict:
    """One book's folder, as the document carries it, with what the checker
    and the bundler need beside it under keys that start with `_`."""
    entry: dict = {"_folder": folder.name, "_problems": [], "_files": {}, "_assets": {}}
    problems = entry["_problems"]
    path = folder / "book.json"
    if not path.is_file():
        problems.append("has no book.json")
        return entry
    book = _json(path, problems, "book.json")
    if not isinstance(book, dict):
        if book is not None:
            problems.append("book.json is one object: the book")
        return entry
    for p in sorted(folder.iterdir()):
        if p.name not in FOLDER_FILES and not p.name.startswith("."):
            problems.append(f"{p.name}: a book's folder holds book.json, cover.jpg (or .png, .webp), cards/, summary.json and audio/, nothing else")
    entry.update(book)
    bid = str(book.get("id", folder.name))

    covers = [p for p in folder.iterdir() if p.name.startswith("cover.") and p.is_file()]
    if len(covers) > 1:
        problems.append("has more than one cover: keep one of cover.jpg, cover.png, cover.webp")
    if covers:
        cover = covers[0]
        data = cover.read_bytes()
        ext = cover.suffix[1:].lower()
        entry["_cover"] = {"ext": ext, "data": data, "info": image_info(data)}
        info = entry["_cover"]["info"]
        name = f"{bid}-cover.{'jpg' if ext == 'jpeg' else ext}"
        meta = book.get("cover") if isinstance(book.get("cover"), dict) else {}
        entry["cover"] = {**meta, "file": file_ref(name, data), "bytes": len(data)}
        if info:
            entry["cover"]["width"], entry["cover"]["height"] = info[1], info[2]
        entry["_files"][name] = data
        entry["_assets"][f"covers/{bid}.{'jpg' if ext == 'jpeg' else ext}"] = data

    cards_dir = folder / "cards"
    if cards_dir.is_dir():
        found: list[tuple[int, dict]] = []
        for p in sorted(cards_dir.iterdir()):
            m = CARD_FILE.match(p.name)
            if not m:
                problems.append(f"cards/{p.name}: the cards are 1.json, 2.json … in the book's order")
                continue
            card = _json(p, problems, f"cards/{p.name}")
            if not isinstance(card, dict):
                if card is not None:
                    problems.append(f"cards/{p.name}: is one card")
                continue
            found.append((int(m.group(1)), card))
        found.sort(key=lambda t: t[0])
        entry["_parts"] = [n for n, _ in found]
        cards_out = []
        for n, card in found:
            card = copy.deepcopy(card)
            for key, value in cards_part.DEFAULTS.items():
                card.setdefault(key, value)
            card.setdefault("kind", "read")
            card.setdefault("difficulty", "easy" if card["kind"] == "read" else "medium")
            card.setdefault("topic", book.get("subject"))
            card.setdefault("source_kind", "book")
            own = card.get("book") if isinstance(card.get("book"), dict) else {}
            card["book"] = {
                "id": bid, "title": book.get("title"), "author": book.get("author"),
                "year": book.get("year"), "part": n,
                **({"isbn": book["isbn"]} if isinstance(book.get("isbn"), str) else {}),
                **({"badge": book["badge"]} if isinstance(book.get("badge"), str) else {}),
            }
            if own:
                entry.setdefault("_card_books", []).append((n, own))
            cards_out.append(card)
        entry["cards"] = cards_out

    summary_path = folder / "summary.json"
    if summary_path.is_file():
        summary = _json(summary_path, problems, "summary.json")
        if isinstance(summary, dict):
            tool = _summaries_tool()
            entry["_summary"] = summary
            text = tool.published_text(summary) if isinstance(summary.get("parts"), list) else ""
            data = text.encode("utf-8")
            name = f"summaries/{bid}.json"
            entry["summary"] = {
                "file": file_ref(name, data), "bytes": len(data),
                "minutes": _safe(lambda: tool.minutes(summary), 1),
                "parts": len(summary.get("parts") or []),
                "words": _safe(lambda: tool.word_count(summary), 0),
            }
            entry["_files"][name] = data
            entry["_assets"][f"summaries/{bid}.json"] = data

    audio_dir = folder / "audio"
    if audio_dir.is_dir():
        clips: list[tuple[int, bytes]] = []
        for p in sorted(audio_dir.iterdir()):
            m = AUDIO_FILE.match(p.name)
            if not m:
                problems.append(f"audio/{p.name}: the parts read aloud are part-1.mp3, part-2.mp3 … one for each part of the summary")
                continue
            clips.append((int(m.group(1)), p.read_bytes()))
        clips.sort(key=lambda t: t[0])
        entry["_audio"] = clips
        entry["audio"] = []
        for n, data in clips:
            name = f"audio/{bid}-{n}.mp3"
            entry["audio"].append({"file": file_ref(name, data), "bytes": len(data)})
            entry["_files"][name] = data
    return entry


def _safe(fn, default):
    try:
        return fn()
    except Exception:
        return default


def load(root: Path = SOURCES) -> dict | None:
    """remote/books/ as the document's part: {"books": [...]}, or None when
    there is nothing to publish."""
    if not root.is_dir():
        return None
    folders = sorted(p for p in root.iterdir() if p.is_dir() and not p.name.startswith("."))
    if not folders:
        return None
    return {"books": [load_book(f) for f in folders]}


def published(doc) -> dict:
    """The part as the document carries it: the books without the checker's
    keys. None stays None."""
    if not isinstance(doc, dict):
        return doc
    return {**doc, "books": [{k: v for k, v in b.items() if not k.startswith("_")}
                             for b in doc.get("books") or [] if isinstance(b, dict)]}


def files_of(doc) -> dict[str, bytes]:
    """The files to publish, by name under web/cards/remote/books/."""
    out: dict[str, bytes] = {}
    if isinstance(doc, dict):
        for b in doc.get("books") or []:
            if isinstance(b, dict):
                out.update(b.get("_files") or {})
    return out


def assets_of(doc) -> dict[str, bytes]:
    """The files the build carries, by name under assets/books/: each cover
    and summary, so the books the build ships with open offline."""
    out: dict[str, bytes] = {}
    if isinstance(doc, dict):
        for b in doc.get("books") or []:
            if isinstance(b, dict):
                out.update(b.get("_assets") or {})
    return out


# --------------------------------------------------------------------------
# The check

def check_cover(entry: dict, where: str) -> list[str]:
    problems: list[str] = []
    meta = entry.get("cover")
    raw = entry.get("_cover")
    if raw is None:
        if isinstance(meta, dict) and ("source" in meta or "credit" in meta):
            problems.append(f"{where}: book.json describes a cover, but there is no cover.jpg (or .png, .webp) beside it")
        elif meta is not None:
            problems.append(f"{where}.cover: is {{\"source\": …}}, beside a cover.jpg")
        return problems
    if not isinstance(meta, dict):
        return [f"{where}.cover: is {{\"source\": …}}"]
    for key in meta:
        if key not in COVER_KEYS | {"file", "bytes", "width", "height"}:
            problems.append(f"{where}.cover: {key!r} is not a key of a cover ({', '.join(sorted(COVER_KEYS))})")
    source = meta.get("source")
    if not isinstance(source, str) or not SOURCE_CHARS[0] <= len(source.strip()) <= SOURCE_CHARS[1]:
        problems.append(f"{where}.cover.source: says where the picture comes from and on what terms, "
                        f"{SOURCE_CHARS[0]} to {SOURCE_CHARS[1]} characters: \"Drawn for Astute (tool/books/covers)\", "
                        "or the publisher, the licence and the link. A cover with no source is not published")
    credit = meta.get("credit")
    if credit is not None and (not isinstance(credit, str) or not credit.strip() or len(credit) > 120):
        problems.append(f"{where}.cover.credit: is the line that names who made it, up to 120 characters")
    data, ext, info = raw["data"], raw["ext"], raw["info"]
    if ext not in COVER_TYPES:
        problems.append(f"{where}: cover.{ext}: a cover is a JPEG, PNG or WebP")
        return problems
    if len(data) > COVER_MAX:
        problems.append(f"{where}: the cover is {len(data) // 1000} KB; at most {COVER_MAX // 1000} (a JPEG at 600 x 900 is about 80)")
    if len(data) < COVER_MIN:
        problems.append(f"{where}: the cover is {len(data)} bytes, too few to be a picture")
    if info is None:
        problems.append(f"{where}: cover.{ext} cannot be opened as a picture")
        return problems
    fmt, w, h = info
    if fmt != COVER_TYPES[ext]:
        problems.append(f"{where}: cover.{ext} is really a {fmt}: name it for what it is")
    if not COVER_WIDTH[0] <= w <= COVER_WIDTH[1]:
        problems.append(f"{where}: the cover is {w} pixels wide; {COVER_WIDTH[0]} to {COVER_WIDTH[1]} (600 is right)")
    if w and abs(h / w - COVER_RATIO) > COVER_RATIO_SLACK:
        problems.append(f"{where}: the cover is {w} x {h}; a cover is two by three, like 600 x 900")
    return problems


def check_titles(value, where: str) -> list[str]:
    if value is None:
        return []
    if not isinstance(value, dict) or not value:
        return [f"{where}.titles: is the title by language, like {{\"it\": \"…\"}}"]
    problems = []
    for lang, title in value.items():
        if lang not in LANGUAGES:
            problems.append(f"{where}.titles: {lang!r} is not one of the app's languages ({', '.join(LANGUAGES)})")
        if not isinstance(title, str) or not title.strip() or len(title) > TITLE_CHARS:
            problems.append(f"{where}.titles.{lang}: is the title in that language, up to {TITLE_CHARS} characters")
    return problems


def check_book(entry: dict, where: str) -> list[str]:
    problems = [f"{where}: {p}" for p in entry.get("_problems", [])]
    bid = entry.get("id")
    folder = entry.get("_folder")
    if not isinstance(bid, str) or not ID.match(bid) or len(bid) > ID_CHARS:
        return problems + [f"{where}: id is lower-case words joined by hyphens, like \"the-art-of-war\", up to {ID_CHARS} characters"]
    if folder is not None and folder != bid:
        problems.append(f"{where}: the folder is {folder!r} but the book is {bid!r}: the folder is named for the book")
    known = bank_books().get(bid)
    override = entry.get("override")
    if override is not None and not isinstance(override, bool):
        problems.append(f"{where}.override: is true or false")
    hidden = entry.get("hidden")
    if hidden is not None and not isinstance(hidden, bool):
        problems.append(f"{where}.hidden: is true (not shown anywhere) or false")
    if known is not None and override is not True:
        problems.append(f"{where}: {bid} is a book of the bank already; to change it on every phone, say \"override\": true")
    if known is None and override is True:
        problems.append(f"{where}: \"override\" changes a book of the bank, and there is none called {bid}")
    allowed = OVERRIDE_KEYS if override is True else NEW_KEYS
    for key in entry:
        if key.startswith("_") or key in ("cards", "summary", "audio"):
            continue
        if key not in allowed:
            problems.append(f"{where}: {key!r} is not a key of {'a book of the bank changed' if override else 'a new book'} ({', '.join(sorted(allowed))})")
    for key in ("title", "author", "badge"):
        value = entry.get(key)
        if value is not None and (not isinstance(value, str) or not value.strip() or len(value) > (70 if key == "badge" else TITLE_CHARS)):
            problems.append(f"{where}.{key}: is words, up to {70 if key == 'badge' else TITLE_CHARS} characters")
    problems += check_titles(entry.get("titles"), where)
    areas = entry.get("areas")
    if areas is not None and (not isinstance(areas, list) or any(a not in AREAS for a in areas) or len(set(areas)) != len(areas)):
        problems.append(f"{where}.areas: is a list of areas, the closest first: {', '.join(AREAS)} (none: general knowledge)")
    position = entry.get("position")
    if position is not None and (not isinstance(position, int) or isinstance(position, bool) or not POSITION[0] <= position <= POSITION[1]):
        problems.append(f"{where}.position: is where the book stands on the shelf, {POSITION[0]} (right after the week's book) to {POSITION[1]}")
    problems += check_audience(entry.get("audience"), f"{where}.audience")
    problems += check_cover(entry, where)

    if override is True:
        for key in ("cards", "summary", "audio"):
            if key in entry:
                problems.append(f"{where}: a book of the bank keeps its own {key}; publish its new cards in remote/cards/ with \"override\": true")
        return problems

    # A new book: everything a book needs.
    title, author, year, subject = entry.get("title"), entry.get("author"), entry.get("year"), entry.get("subject")
    if not isinstance(title, str) or not title.strip():
        problems.append(f"{where}.title: a new book has its title")
    if not isinstance(author, str) or not author.strip():
        problems.append(f"{where}.author: a new book has its author")
    if not isinstance(year, int) or isinstance(year, bool) or not 1500 <= year <= 2100:
        problems.append(f"{where}.year: the year it was first published, 1500 to 2100")
    if subject not in subjects():
        problems.append(f"{where}.subject: is one of the app's subjects ({', '.join(sorted(subjects()))})")
    isbn = entry.get("isbn")
    if isbn is not None and (not isinstance(isbn, str) or not re.fullmatch(r"97[89]\d{10}", isbn)):
        problems.append(f"{where}.isbn: the edition read, as 13 digits")
    if "_cover" not in entry:
        problems.append(f"{where}: a new book has its cover, cover.jpg beside book.json (tool/books/covers draws one)")
    cards = entry.get("cards")
    if not isinstance(cards, list) or not CARDS[0] <= len(cards) <= CARDS[1]:
        problems.append(f"{where}: a new book has {CARDS[0]} to {CARDS[1]} cards, cards/1.json, cards/2.json … in its order")
        cards = cards if isinstance(cards, list) else []
    parts = entry.get("_parts") or []
    if parts and parts != list(range(1, len(parts) + 1)):
        problems.append(f"{where}: the cards are numbered 1 to {len(parts)} with no gap; found {parts}")
    for n, own in entry.get("_card_books", []):
        for key in ("id", "title", "author", "year"):
            if key in own and own[key] != {"id": bid, "title": title, "author": author, "year": year}[key]:
                problems.append(f"{where}: cards/{n}.json says book.{key} {own[key]!r}, where book.json says {entry.get(key if key != 'id' else 'id')!r} (leave book out of a card: the bundler writes it)")
    seen: set[str] = set()
    taken = bank_card_ids()
    for i, card in enumerate(cards, 1):
        at = f"{where}/cards/{i}.json"
        cid = card.get("id")
        if not isinstance(cid, str) or not ID.match(cid):
            problems.append(f"{at}: id is lower-case words joined by hyphens, like \"{subject}-book-{bid}-{i}\"")
            continue
        if cid in seen:
            problems.append(f"{at}: {cid} is used by another card of the book")
        if cid in taken:
            problems.append(f"{at}: {cid} is a card of the bank already; a new book's cards are new")
        seen.add(cid)
        if card.get("topic") != subject:
            problems.append(f"{at}: topic is {card.get('topic')!r}, where the book's subject is {subject!r}")
        if "web" in card:
            problems.append(f"{at}: a book's card is read in the app's own type; it has no page (web)")
        try:
            found = cards_part._gate().check_card(card, schema=cards_part._schema(), banned=cards_part._banned())
        except (KeyError, TypeError, AttributeError) as e:
            found = [f"the card is missing what the bank's gate reads ({e})"]
        problems += [f"{at}: {p}" for p in found]

    summary = entry.get("_summary")
    if summary is not None:
        tool = _summaries_tool()
        books = {bid: {"title": title, "author": author, "year": year, **({"isbn": isbn} if isbn else {})}}
        problems += [f"{where}/summary.json: {p}" for p in tool.check(summary, books)]
    audio = entry.get("_audio")
    if audio is not None:
        if summary is None:
            problems.append(f"{where}/audio/: a book is heard part by part of its summary; there is no summary.json")
        else:
            count = len(summary.get("parts") or [])
            numbers = [n for n, _ in audio]
            if numbers != list(range(1, count + 1)):
                problems.append(f"{where}/audio/: one file a part, part-1.mp3 to part-{count}.mp3; found {', '.join(f'part-{n}.mp3' for n in numbers) or 'none'}")
        for n, data in audio:
            if not is_mp3(data):
                problems.append(f"{where}/audio/part-{n}.mp3: is not an MP3")
            if len(data) > AUDIO_MAX:
                problems.append(f"{where}/audio/part-{n}.mp3 is {len(data) // 1_000_000} MB; at most {AUDIO_MAX // 1_000_000} (64 kbps mono is plenty for a voice)")
            if len(data) < AUDIO_MIN:
                problems.append(f"{where}/audio/part-{n}.mp3 is {len(data)} bytes, too short to be a part read aloud")
    return problems


def check(doc) -> list[str]:
    if doc is None:
        return []
    if not isinstance(doc, dict):
        return ["is {\"books\": […]}, or nothing at all"]
    problems = [f"{k!r} is not a key of books (books)" for k in doc if k != "books"]
    books = doc.get("books")
    if not isinstance(books, list):
        return problems + ["books: is a list of books"]
    if len(books) > MOST:
        problems.append(f"books: {len(books)} books; at most {MOST} at once (move the oldest into the bank)")
    seen: set[str] = set()
    card_ids: dict[str, str] = {}
    for i, entry in enumerate(books):
        if not isinstance(entry, dict):
            problems.append(f"books[{i}]: is a book")
            continue
        where = f"books/{entry.get('_folder') or entry.get('id') or i}"
        bid = entry.get("id")
        if isinstance(bid, str):
            if bid in seen:
                problems.append(f"{where}: {bid} is published twice")
            seen.add(bid)
        for card in entry.get("cards") or []:
            cid = card.get("id") if isinstance(card, dict) else None
            if isinstance(cid, str):
                if cid in card_ids and card_ids[cid] != bid:
                    problems.append(f"{where}: card {cid} is also a card of {card_ids[cid]}")
                card_ids[cid] = bid
        problems += check_book(entry, where)
    return problems
