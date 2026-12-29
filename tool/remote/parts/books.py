"""Books from the server (remote/books/): a new cover for a book of the bank,
its title or areas changed, the book hidden — or a whole new book, cards,
cover, summary and voice — on every phone, without a release.

    remote/books/<id>/book.json          the book: what it is, and where it goes
    remote/books/<id>/cover.jpg          its cover (or .png, .webp), 2:3
    remote/books/<id>/cards/1.json ...   a new book's ideas, one card each, in order
    remote/books/<id>/summary.json       its summary, read and heard (optional)
    remote/books/<id>/audio/part-1.mp3   each part of the summary read aloud (optional)
    remote/books/<id>/sharpen.json       what the book asks of its reader (optional)

A folder named for a book of the bank says `"override": true`, and may only
change how the book is shown: its cover, title (by language), author's line,
badge, areas, place on the shelf, audience, or hide it; and what it asks of
its reader (`sharpen.json`, check_sharpen below). A folder named for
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
FOLDER_FILES = {"book.json", "cover.jpg", "cover.jpeg", "cover.png", "cover.webp", "cards", "summary.json", "audio",
                "sharpen.json"}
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
            problems.append(f"{p.name}: a book's folder holds book.json, cover.jpg (or .png, .webp), cards/, summary.json, audio/ and sharpen.json, nothing else")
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

    sharpen_path = folder / "sharpen.json"
    if sharpen_path.is_file():
        sharpen = _json(sharpen_path, problems, "sharpen.json")
        if isinstance(sharpen, dict):
            # A key that starts with "_" is a note for whoever reads the file.
            entry["sharpen"] = {k: v for k, v in sharpen.items() if not k.startswith("_")}
        elif sharpen is not None:
            problems.append("sharpen.json is one object: what the book asks of its reader")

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


def site_covers_version(folder: Path | None = None) -> str | None:
    """The version web/cards/covers/SOURCES.json gives the site's covers, or
    None when there is none."""
    path = (folder or SITE_COVERS) / SITE_SOURCES
    try:
        v = json.loads(path.read_text(encoding="utf-8")).get("version")
    except (OSError, json.JSONDecodeError, AttributeError):
        return None
    return v if isinstance(v, str) and COVERS_VERSION.match(v) else None


def load(root: Path = SOURCES, covers: Path | None = None) -> dict | None:
    """remote/books/ as the document's part: {"coversVersion": …, "books":
    [...]}, or None when there is nothing to publish.

    `coversVersion` is the version of the site's covers of the bank's books
    (web/cards/covers/SOURCES.json): the app asks for each cover under it,
    so a cover changed on the site reaches every phone with the next
    document, without a release (kBookCoversVersion is only what a phone
    uses before it has any document). Read from the real site's covers only
    when [root] is the real remote/books/."""
    out: dict = {}
    version = site_covers_version(covers) if covers is not None or root == SOURCES else None
    if version:
        out["coversVersion"] = version
    folders = sorted(p for p in root.iterdir() if p.is_dir() and not p.name.startswith(".")) if root.is_dir() else []
    skills = root / "skills.json"
    if skills.is_file():
        # The books chosen for each skill, the first to start with: shown on
        # the skill's page (lib/screens/skills_hub_screen.dart).
        out["skills"] = json.loads(skills.read_text(encoding="utf-8"))
    if folders:
        out["books"] = [load_book(f) for f in folders]
    elif out:
        out["books"] = []
    return out or None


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


# What a book asks of its reader (lib/models/book_sharpen.dart): a question
# after each part of its summary, two that come back days after it is
# finished, one thing to do this week, the lines to take away.
SHARPEN_KEYS = ("checks", "reviews", "exercise", "takeaways")
REVIEWS = 2
OPTIONS = (2, 4)
STEPS = (1, 6)
TAKEAWAYS = (2, 5)
PROMPT_CHARS, OPTION_CHARS, WHY_CHARS, TITLE_LINE, STEP_CHARS, KEEP_CHARS = 200, 160, 400, 60, 240, 140


@lru_cache(maxsize=1)
def bank_summary_parts() -> dict[str, int]:
    """How many parts the summary of each book of the bank has."""
    return {str(s.get("book")): len(s.get("parts") or []) for s in _summaries_tool().load_all()}


def _said(value, most: int) -> bool:
    return isinstance(value, str) and bool(value.strip()) and len(value) <= most


def check_question(q, where: str) -> list[str]:
    if not isinstance(q, dict):
        return [f"{where}: is {{\"prompt\": …, \"options\": [{{\"text\": …, \"why\": …, \"right\": true}}, …]}}"]
    problems = [f"{where}: {k!r} is not a key of a question (prompt, options)" for k in q if k not in ("prompt", "options")]
    if not _said(q.get("prompt"), PROMPT_CHARS):
        problems.append(f"{where}.prompt: is the question, up to {PROMPT_CHARS} characters")
    options = q.get("options")
    if not isinstance(options, list) or not OPTIONS[0] <= len(options) <= OPTIONS[1]:
        return problems + [f"{where}.options: is {OPTIONS[0]} to {OPTIONS[1]} answers"]
    for i, o in enumerate(options, 1):
        at = f"{where}.options[{i}]"
        if not isinstance(o, dict):
            problems.append(f"{at}: is {{\"text\": …, \"why\": …}}, and \"right\": true on the right one")
            continue
        problems += [f"{at}: {k!r} is not a key of an answer (text, why, right)" for k in o if k not in ("text", "why", "right")]
        if not _said(o.get("text"), OPTION_CHARS):
            problems.append(f"{at}.text: is the answer, up to {OPTION_CHARS} characters")
        if not _said(o.get("why"), WHY_CHARS) or len(o["why"].split()) < 4:
            problems.append(f"{at}.why: is why it is right or not, a sentence, up to {WHY_CHARS} characters: never just \"right\"")
        if "right" in o and not isinstance(o["right"], bool):
            problems.append(f"{at}.right: is true or false")
    if sum(1 for o in options if isinstance(o, dict) and o.get("right") is True) != 1:
        problems.append(f"{where}.options: one of them is right, and only one (\"right\": true)")
    return problems


def check_sharpen(sharpen, parts: int, where: str) -> list[str]:
    """[sharpen] held to its shape; [parts] is how many the book's summary
    has, 0 when it has none. A key left out leaves that part as the build
    has it."""
    if sharpen is None:
        return []
    if not isinstance(sharpen, dict) or not sharpen:
        return [f"{where}: is an object with one or more of {', '.join(SHARPEN_KEYS)}"]
    problems = [f"{where}: {k!r} is not one of {', '.join(SHARPEN_KEYS)}" for k in sharpen if k not in SHARPEN_KEYS]
    for key, count, what in (("checks", parts, "one question for each part of the summary, in its order"),
                             ("reviews", REVIEWS, "the question that comes back three days after the book is finished, then the one two weeks after")):
        if key not in sharpen:
            continue
        if key == "checks" and not parts:
            problems.append(f"{where}.checks: a question stands after each part of the summary, and the book has none")
            continue
        value = sharpen[key]
        if not isinstance(value, list) or len(value) != count:
            problems.append(f"{where}.{key}: is {what}: {count} here, not {len(value) if isinstance(value, list) else 'a list'}")
            continue
        for i, q in enumerate(value, 1):
            problems += check_question(q, f"{where}.{key}[{i}]")
    if "exercise" in sharpen:
        ex = sharpen["exercise"]
        if not isinstance(ex, dict) or set(ex) != {"title", "steps"}:
            problems.append(f"{where}.exercise: is {{\"title\": …, \"steps\": [\"…\", …]}}")
        else:
            if not _said(ex["title"], TITLE_LINE):
                problems.append(f"{where}.exercise.title: is what to do this week, up to {TITLE_LINE} characters")
            steps = ex["steps"]
            if not isinstance(steps, list) or not STEPS[0] <= len(steps) <= STEPS[1] or not all(_said(s, STEP_CHARS) for s in steps):
                problems.append(f"{where}.exercise.steps: is {STEPS[0]} to {STEPS[1]} steps, each up to {STEP_CHARS} characters")
    if "takeaways" in sharpen:
        lines = sharpen["takeaways"]
        if not isinstance(lines, list) or not TAKEAWAYS[0] <= len(lines) <= TAKEAWAYS[1] or not all(_said(s, KEEP_CHARS) for s in lines) or len(set(lines)) != len(lines):
            problems.append(f"{where}.takeaways: is {TAKEAWAYS[0]} to {TAKEAWAYS[1]} lines a reader might keep, none twice, each up to {KEEP_CHARS} characters")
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
        if key.startswith("_") or key in ("cards", "summary", "audio", "sharpen"):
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
    own = entry.get("_summary")
    parts_of = len(own.get("parts") or []) if isinstance(own, dict) else bank_summary_parts().get(bid, 0) if known is not None else 0
    problems += check_sharpen(entry.get("sharpen"), parts_of, f"{where}/sharpen.json")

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
        problems.append(f"{where}: a new book has its cover, cover.jpg beside book.json (its real cover, from Open Library: docs/REMOTE.md, Changing a book's cover)")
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


# --------------------------------------------------------------------------
# The site's covers of the bank's books (web/cards/covers/)

SITE_COVERS = ROOT / "web" / "cards" / "covers"
SITE_SOURCES = "SOURCES.json"
COVERS_VERSION = re.compile(r"^[0-9a-f]{12}$")
SITE_COVER_KEYS = {"title", "isbn", "source", "credit", "open_library", "note", "sha256"}
OPEN_LIBRARY_KEYS = {"cover_id", "url", "original", "edition", "work"}


def cover_hash(data: bytes) -> str:
    """What SOURCES.json records of a cover's bytes."""
    return hashlib.sha256(data).hexdigest()[:12]


def covers_version(hashes: dict[str, str]) -> str:
    """One name for the whole set of covers: the hash of every cover's
    hash, in order of the books. The app asks for each cover under it
    (kBookCoversVersion), so a phone that kept an old cover fetches the new
    one."""
    joined = "\n".join(f"{k}={hashes[k]}" for k in sorted(hashes))
    return hashlib.sha256(joined.encode("utf-8")).hexdigest()[:12]


def check_site_covers(folder: Path = SITE_COVERS) -> list[str]:
    """The site's covers, each with its record in SOURCES.json: where the
    picture comes from and on what terms, its credit, the Open Library
    cover and edition it was taken from, and the hash of its bytes; and
    each a JPEG, two by three, 360 to 1600 pixels wide. A cover with no
    recorded source is not published (as for the server's covers)."""
    if not folder.is_dir():
        return []
    where = "web/cards/covers"
    path = folder / SITE_SOURCES
    if not path.is_file():
        return [f"{where}/{SITE_SOURCES}: is missing; every cover has its source recorded there"]
    try:
        doc = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        return [f"{where}/{SITE_SOURCES}: not JSON: {e}"]
    if not isinstance(doc, dict) or not isinstance(doc.get("covers"), dict):
        return [f"{where}/{SITE_SOURCES}: is {{\"credit\": …, \"version\": …, \"covers\": {{<book id>: {{…}}}}}}"]
    problems: list[str] = []
    credit = doc.get("credit")
    if not isinstance(credit, str) or not credit.strip():
        problems.append(f"{where}/{SITE_SOURCES}.credit: is the line the app shows for all the covers")
    entries: dict = doc["covers"]
    files = {p.stem: p for p in sorted(folder.iterdir()) if p.is_file() and p.name != SITE_SOURCES and not p.name.startswith(".")}
    for stem, p in files.items():
        if p.suffix != ".jpg":
            problems.append(f"{where}/{p.name}: the folder holds the books' covers, <book id>.jpg, and {SITE_SOURCES}")
    hashes: dict[str, str] = {}
    for bid in sorted(set(files) | set(entries)):
        at = f"{where}/{bid}.jpg"
        entry = entries.get(bid)
        p = files.get(bid)
        if p is None:
            problems.append(f"{at}: {SITE_SOURCES} records a cover the folder does not have")
            continue
        if not isinstance(entry, dict):
            problems.append(f"{at}: has no record in {SITE_SOURCES}: where the picture comes from, on what terms, and its credit")
            continue
        for key in entry:
            if key not in SITE_COVER_KEYS:
                problems.append(f"{at}: {key!r} is not a key of a cover's record ({', '.join(sorted(SITE_COVER_KEYS))})")
        source = entry.get("source")
        if not isinstance(source, str) or not SOURCE_CHARS[0] <= len(source.strip()) <= SOURCE_CHARS[1]:
            problems.append(f"{at}: source says where the picture comes from and on what terms, {SOURCE_CHARS[0]} to {SOURCE_CHARS[1]} characters")
        c = entry.get("credit")
        if not isinstance(c, str) or not c.strip() or len(c) > 120:
            problems.append(f"{at}: credit is the line that names whose cover it is, up to 120 characters")
        ol = entry.get("open_library")
        if ol is not None:
            if not isinstance(ol, dict) or not isinstance(ol.get("cover_id"), int) or not isinstance(ol.get("url"), str) \
                    or not (isinstance(ol.get("edition"), str) or isinstance(ol.get("work"), str)) or set(ol) - OPEN_LIBRARY_KEYS:
                problems.append(f"{at}: open_library is {{\"cover_id\": 123, \"url\": \"https://covers.openlibrary.org/b/id/123-L.jpg\", \"edition\": \"OL…M\"}}")
            elif not ol["url"].startswith(f"https://covers.openlibrary.org/b/id/{ol['cover_id']}"):
                problems.append(f"{at}: open_library.url is the cover {ol['cover_id']}'s own address")
        data = p.read_bytes()
        hashes[bid] = cover_hash(data)
        if entry.get("sha256") != hashes[bid]:
            problems.append(f"{at}: the cover changed since its record ({SITE_SOURCES} says {entry.get('sha256')!r}, the file is {hashes[bid]!r}): record its new source, then python3 tool/books/cover_sources.py --write")
        info = image_info(data)
        if info is None or info[0] != "JPEG":
            problems.append(f"{at}: is not a JPEG")
            continue
        _, w, h = info
        if not COVER_WIDTH[0] <= w <= COVER_WIDTH[1]:
            problems.append(f"{at}: is {w} pixels wide; {COVER_WIDTH[0]} to {COVER_WIDTH[1]}")
        if abs(h / w - COVER_RATIO) > COVER_RATIO_SLACK:
            problems.append(f"{at}: is {w} x {h}; a cover is two by three")
        if len(data) > COVER_MAX:
            problems.append(f"{at}: is {len(data) // 1000} KB; at most {COVER_MAX // 1000}")
    if not problems and doc.get("version") != covers_version(hashes):
        problems.append(f"{where}/{SITE_SOURCES}.version: is {covers_version(hashes)!r} for these covers (python3 tool/books/cover_sources.py --write, then python3 tool/remote/bundle.py)")
    return problems


SKILLS = ("critical", "decisions", "money", "numbers", "talk", "persuade",
          "people", "fakes", "science", "focus", "lead", "culture")


def check_skills(skills, books) -> list[str]:
    """remote/books/skills.json: for each skill, the books chosen for it,
    the one to start with first, each a book of the bank or one published
    here."""
    if skills is None:
        return []
    if not isinstance(skills, dict):
        return ["skills.json: is one object, a skill's key to its books"]
    known = set(bank_books()) | {b.get("id") for b in books or [] if isinstance(b, dict)}
    problems = []
    for key, ids in skills.items():
        if key not in SKILLS:
            problems.append(f"skills.json: {key!r} is not a skill ({', '.join(SKILLS)})")
            continue
        if not isinstance(ids, list) or not ids or len(ids) > 8 or len(set(map(str, ids))) != len(ids):
            problems.append(f"skills.json: {key}: is a list of one to eight books, none twice")
            continue
        for bid in ids:
            if bid not in known:
                problems.append(f"skills.json: {key}: {bid!r} is no book of the bank nor of remote/books/")
    return problems


def check(doc) -> list[str]:
    if doc is None:
        return []
    if not isinstance(doc, dict):
        return ["is {\"books\": […]}, or nothing at all"]
    problems = [f"{k!r} is not a key of books (books, coversVersion, skills)" for k in doc if k not in ("books", "coversVersion", "skills")]
    problems.extend(check_skills(doc.get("skills"), doc.get("books")))
    cv = doc.get("coversVersion")
    if cv is not None and (not isinstance(cv, str) or not COVERS_VERSION.match(cv)):
        problems.append("coversVersion: is the version of web/cards/covers/SOURCES.json, 12 hex digits (the bundler writes it)")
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
