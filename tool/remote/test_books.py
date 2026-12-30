"""Books from the server: the checker of remote/books/
(tool/remote/parts/books.py) and what the bundler publishes of them — a
cover for a book of the bank, and a whole new book (the worked example,
remote/examples/books-new-book/)."""
from __future__ import annotations

import hashlib
import io
import json
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from parts import books  # noqa: E402
import bundle  # noqa: E402

ROOT = HERE.parent.parent
EXAMPLE = ROOT / "remote" / "examples" / "books-new-book"
NEW = "on-the-origin-of-species"
OLD = "rich-dad-poor-dad"


def picture(width: int = 600, height: int = 900, fmt: str = "JPEG") -> bytes:
    from PIL import Image
    out = io.BytesIO()
    # Noise, so the file has some weight, as a real cover does.
    im = Image.effect_noise((width, height), 60).convert("RGB")
    im.save(out, fmt, quality=80)
    return out.getvalue()


def mp3(size: int = 20_000) -> bytes:
    return b"ID3\x04\x00\x00\x00\x00\x00\x00" + bytes(size)


class RemoteBooksTest(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        self.root = self.tmp / "books"
        shutil.copytree(EXAMPLE, self.root)
        self.new = self.root / NEW
        self.old = self.root / OLD
        self.old.mkdir()
        self.write(self.old, {"id": OLD, "override": True,
                              "cover": {"source": "Drawn for Astute (tool/books/covers)"}})
        (self.old / "cover.jpg").write_bytes(picture())

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def book(self, folder: Path) -> dict:
        return json.loads((folder / "book.json").read_text())

    def write(self, folder: Path, book: dict) -> None:
        (folder / "book.json").write_text(json.dumps(book))

    def change(self, folder: Path, **keys) -> None:
        b = self.book(folder)
        for k, v in keys.items():
            if v is None:
                b.pop(k, None)
            else:
                b[k] = v
        self.write(folder, b)

    def problems(self) -> list[str]:
        return books.check(books.load(self.root))

    def assertProblem(self, words: str):
        found = self.problems()
        self.assertTrue(any(words in p for p in found), f"{words!r} not in {found}")

    # ------------------------------------------------------------------

    def test_nothing_published_is_nothing(self):
        self.assertEqual(books.check(None), [])
        empty = self.tmp / "empty"
        empty.mkdir()
        self.assertIsNone(books.load(empty))
        self.assertIsNone(books.load(self.tmp / "nowhere"))

    def test_the_example_and_a_cover_pass(self):
        self.assertEqual(self.problems(), [])

    def test_the_source_passes(self):
        self.assertEqual(books.check(books.load()), [])

    def test_every_book_without_a_cover_has_one_from_the_server(self):
        """The books whose covers the site never had (web/cards/covers/)
        have theirs from remote/books/, drawn for the app."""
        site = {p.stem for p in (ROOT / "web" / "cards" / "covers").glob("*.jpg")}
        served = {b["id"] for b in (books.load() or {"books": []})["books"] if "_cover" in b}
        missing = set(books.bank_books()) - site - served
        self.assertEqual(missing, set(), "books with no cover anywhere")

    # The cover ------------------------------------------------------------

    def test_a_cover_needs_its_source(self):
        self.change(self.old, cover=None)
        self.assertProblem("A cover with no source is not published")
        self.change(self.old, cover={"credit": "Somebody"})
        self.assertProblem("cover.source: says where the picture comes from")
        self.change(self.old, cover={"source": "web"})
        self.assertProblem("cover.source")

    def test_a_cover_is_two_by_three_and_the_right_size(self):
        (self.old / "cover.jpg").write_bytes(picture(600, 600))
        self.assertProblem("a cover is two by three")
        (self.old / "cover.jpg").write_bytes(picture(200, 300))
        self.assertProblem("pixels wide")
        (self.old / "cover.jpg").write_bytes(picture(1500, 2250))
        self.assertProblem("KB; at most")

    def test_a_cover_is_a_picture_of_the_kind_its_name_says(self):
        (self.old / "cover.jpg").write_bytes(b"not a picture at all" * 200)
        self.assertProblem("cannot be opened as a picture")
        (self.old / "cover.jpg").write_bytes(picture(fmt="PNG"))
        self.assertProblem("is really a PNG")
        (self.old / "cover.jpg").unlink()
        (self.old / "cover.gif").write_bytes(b"GIF89a" + bytes(4000))
        self.assertProblem("a cover is a JPEG, PNG or WebP")

    def test_a_cover_described_but_missing(self):
        (self.old / "cover.jpg").unlink()
        self.assertProblem("there is no cover.jpg")

    def test_two_covers_are_one_too_many(self):
        (self.old / "cover.png").write_bytes(picture(fmt="PNG"))
        self.assertProblem("more than one cover")

    # A book of the bank -----------------------------------------------------

    def test_a_book_of_the_bank_says_override(self):
        self.change(self.old, override=None)
        self.assertProblem("is a book of the bank already")

    def test_override_needs_a_book_of_the_bank(self):
        self.change(self.new, override=True)
        self.assertProblem("there is none called on-the-origin-of-species")

    def test_a_book_of_the_bank_keeps_its_cards(self):
        shutil.copytree(self.new / "cards", self.old / "cards")
        self.assertProblem("keeps its own cards")
        self.change(self.old, year=1990)
        self.assertProblem("'year' is not a key")

    def test_what_may_change(self):
        self.change(self.old, title="Padre ricco", titles={"it": "Padre ricco padre povero", "xx": "?"},
                    areas=["money", "wealth"], position=0, hidden="yes", audience={"plus": "yes"})
        found = self.problems()
        for words in ("'xx' is not one of the app's languages", ".areas:", ".position:", ".hidden:", "audience.plus"):
            self.assertTrue(any(words in p for p in found), f"{words!r} not in {found}")

    # A new book -------------------------------------------------------------

    def test_a_new_book_has_everything(self):
        for key in ("title", "author", "year", "subject"):
            self.change(self.new, **{key: None})
        found = self.problems()
        for words in (".title:", ".author:", ".year:", ".subject:"):
            self.assertTrue(any(words in p for p in found), f"{words!r} not in {found}")

    def test_a_new_book_has_a_cover(self):
        (self.new / "cover.jpg").unlink()
        self.change(self.new, cover=None)
        self.assertProblem("a new book has its cover")

    def test_a_new_book_has_four_to_eight_cards_in_order(self):
        for n in (4, 5):
            (self.new / "cards" / f"{n}.json").unlink()
        self.assertProblem("4 to 8 cards")
        shutil.copy(self.new / "cards" / "1.json", self.new / "cards" / "5.json")
        self.assertProblem("with no gap")

    def test_its_cards_pass_the_banks_gate(self):
        path = self.new / "cards" / "2.json"
        card = json.loads(path.read_text())
        card["question"] = "Short?"
        card["era"] = "victorian"
        path.write_text(json.dumps(card))
        self.assertProblem("cards/2.json: era")

    def test_its_cards_are_new_and_of_its_subject(self):
        path = self.new / "cards" / "3.json"
        card = json.loads(path.read_text())
        card["id"] = "nature-book-the-selfish-gene-1"
        card["topic"] = "space"
        path.write_text(json.dumps(card))
        found = self.problems()
        self.assertTrue(any("is a card of the bank already" in p for p in found), found)
        self.assertTrue(any("where the book's subject is 'nature'" in p for p in found), found)

    def test_the_bundler_writes_each_cards_book(self):
        entry = books.load(self.root)["books"][0]
        self.assertEqual(entry["id"], NEW)
        self.assertEqual([c["book"]["part"] for c in entry["cards"]], [1, 2, 3, 4, 5])
        first = entry["cards"][0]["book"]
        self.assertEqual((first["id"], first["title"], first["author"], first["year"]),
                         (NEW, "On the Origin of Species", "Charles Darwin", 1859))
        self.assertEqual(entry["cards"][0]["topic"], "nature")

    def test_its_summary_is_held_to_the_summaries_rules(self):
        path = self.new / "summary.json"
        summary = json.loads(path.read_text())
        summary["parts"] = summary["parts"][:3]
        path.write_text(json.dumps(summary))
        self.assertProblem("summary.json: parts: 5 to 8")

    def test_its_voice_is_one_mp3_a_part(self):
        audio = self.new / "audio"
        audio.mkdir()
        parts = len(json.loads((self.new / "summary.json").read_text())["parts"])
        for n in range(1, parts + 1):
            (audio / f"part-{n}.mp3").write_bytes(mp3())
        self.assertEqual(self.problems(), [])
        (audio / f"part-{parts}.mp3").unlink()
        self.assertProblem("one file a part")
        (audio / f"part-{parts}.mp3").write_bytes(b"RIFF" + bytes(20_000))
        self.assertProblem("is not an MP3")
        (audio / f"part-{parts}.mp3").write_bytes(mp3(9_000_000))
        self.assertProblem("MB; at most")
        (audio / "voice.wav").write_bytes(b"x")
        self.assertProblem("audio/voice.wav")

    def sharpen(self, folder: Path, doc) -> None:
        (folder / "sharpen.json").write_text(json.dumps(doc))

    def question(self, **keys) -> dict:
        return {"prompt": "A friend keeps every saving in cash. What do you ask first?", "options": [
            {"text": "What made cash feel safe.", "why": "Yes. The habit makes sense from inside a life.", "right": True},
            {"text": "Why they ignore the numbers.", "why": "Numbers rarely move a habit built on years."},
        ], **keys}

    def test_what_a_book_asks_may_change(self):
        parts = books.bank_summary_parts()[OLD]
        self.assertGreater(parts, 1)
        # Each part on its own, over the build's.
        self.sharpen(self.old, {"_": "a note", "exercise": {"title": "Name three assets", "steps": ["Write them down.", "Say what each one pays."]}})
        self.assertEqual(self.problems(), [])
        self.assertEqual(set(books.published(books.load(self.root))["books"][1]["sharpen"]), {"exercise"})
        self.sharpen(self.old, {"checks": [self.question()] * parts, "reviews": [self.question()] * 2,
                                "takeaways": ["Buy what pays you.", "Know what you own."]})
        self.assertEqual(self.problems(), [])
        # A new book asks after each part of its own summary.
        own = len(json.loads((self.new / "summary.json").read_text())["parts"])
        self.sharpen(self.new, {"checks": [self.question()] * own})
        self.assertEqual(self.problems(), [])

    def test_what_is_wrong_with_what_it_asks_is_said(self):
        parts = books.bank_summary_parts()[OLD]
        for doc, words in [
            ({}, "one or more of"),
            ({"quiz": []}, "'quiz' is not one of"),
            ({"checks": [self.question()] * (parts - 1)}, f"{parts} here, not {parts - 1}"),
            ({"reviews": [self.question()]}, "2 here, not 1"),
            ({"reviews": [self.question(prompt=""), self.question()]}, ".prompt: is the question"),
            ({"reviews": [self.question(options=[]), self.question()]}, "2 to 4 answers"),
            ({"reviews": [self.question(options=[{"text": "A", "why": "A reason said in full."}] * 2), self.question()]}, "one of them is right"),
            ({"reviews": [self.question(options=[{"text": "A", "why": "Right.", "right": True}, {"text": "B", "why": "A reason said in full."}]), self.question()]}, "never just"),
            ({"exercise": {"title": "One thing"}}, ".exercise: is"),
            ({"exercise": {"title": "One thing", "steps": []}}, "1 to 6 steps"),
            ({"takeaways": ["Only one"]}, "2 to 5 lines"),
        ]:
            with self.subTest(words):
                self.sharpen(self.old, doc)
                self.assertProblem(words)
        (self.old / "sharpen.json").write_text("[]")
        self.assertProblem("sharpen.json is one object")

    def test_a_question_needs_a_part_to_stand_after(self):
        (self.new / "summary.json").unlink()
        self.sharpen(self.new, {"checks": [self.question()]})
        self.assertProblem("the book has none")

    def test_a_folder_holds_nothing_else(self):
        (self.new / "notes.txt").write_text("x")
        self.assertProblem("notes.txt: a book's folder holds")

    def test_the_folder_is_named_for_the_book(self):
        self.change(self.new, id="the-origin")
        self.assertProblem("the folder is named for the book")

    # What is published ------------------------------------------------------

    def test_each_file_is_named_by_its_hash(self):
        doc = books.load(self.root)
        entry = next(b for b in doc["books"] if b["id"] == NEW)
        data = (self.new / "cover.jpg").read_bytes()
        digest = hashlib.sha256(data).hexdigest()[:12]
        self.assertEqual(entry["cover"]["file"], f"remote/books/{NEW}-cover.jpg?v={digest}")
        self.assertEqual((entry["cover"]["width"], entry["cover"]["height"]), (600, 900))
        files = books.files_of(doc)
        self.assertEqual(files[f"{NEW}-cover.jpg"], data)
        summary = files[f"summaries/{NEW}.json"]
        self.assertEqual(entry["summary"]["file"],
                         f"remote/books/summaries/{NEW}.json?v={hashlib.sha256(summary).hexdigest()[:12]}")
        self.assertEqual(json.loads(summary)["format"], 1)
        self.assertEqual(entry["summary"]["parts"], 6)
        # The build carries the cover and the summary too.
        self.assertEqual(set(books.assets_of(doc)),
                         {f"covers/{NEW}.jpg", f"summaries/{NEW}.json", f"covers/{OLD}.jpg"})

    def test_the_document_carries_no_bookkeeping(self):
        doc = books.published(books.load(self.root))
        text = json.dumps(doc)
        self.assertNotIn('"_', text)

    def test_the_bundler_keeps_the_published_files_current(self):
        out = self.tmp / "site"
        files = {"a/b.json": b"1", "c.jpg": b"2"}
        bundle.write_tree(out, files)
        self.assertTrue(bundle.tree_current(out, files))
        bundle.write_tree(out, {"c.jpg": b"3"})
        self.assertFalse((out / "a").exists())
        self.assertTrue(bundle.tree_current(out, {"c.jpg": b"3"}))
        self.assertFalse(bundle.tree_current(out, files))

    def test_the_published_copies_are_current(self):
        doc = books.load()
        self.assertTrue(bundle.tree_current(books.PUBLISHED, books.files_of(doc)),
                        "run python3 tool/remote/bundle.py")
        self.assertTrue(bundle.tree_current(books.ASSETS, books.assets_of(doc)),
                        "run python3 tool/remote/bundle.py")


class SiteCoversTest(unittest.TestCase):
    """The site's covers of the bank's books (web/cards/covers/), each with
    its source recorded in SOURCES.json."""

    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        self.dir = self.tmp / "covers"
        shutil.copytree(books.SITE_COVERS, self.dir)
        self.sources = self.dir / books.SITE_SOURCES

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def doc(self) -> dict:
        return json.loads(self.sources.read_text(encoding="utf-8"))

    def save(self, doc: dict) -> None:
        self.sources.write_text(json.dumps(doc), encoding="utf-8")

    def assertProblem(self, words: str):
        found = books.check_site_covers(self.dir)
        self.assertTrue(any(words in p for p in found), f"{words!r} not in {found}")

    def test_the_sites_covers_pass(self):
        self.assertEqual(books.check_site_covers(), [])

    def test_every_book_of_the_bank_has_its_real_cover_recorded(self):
        doc = json.loads((books.SITE_COVERS / books.SITE_SOURCES).read_text(encoding="utf-8"))
        self.assertEqual(set(books.bank_books()) - set(doc["covers"]), set())
        for bid, c in doc["covers"].items():
            self.assertIn("Open Library", c["source"], bid)
            self.assertIn("© the publisher", c["credit"], bid)

    def test_a_cover_needs_its_record(self):
        doc = self.doc()
        del doc["covers"]["sapiens"]
        self.save(doc)
        self.assertProblem("sapiens.jpg: has no record")

    def test_a_cover_needs_its_source(self):
        doc = self.doc()
        doc["covers"]["sapiens"]["source"] = "web"
        self.save(doc)
        self.assertProblem("sapiens.jpg: source says where the picture comes from")

    def test_a_changed_cover_is_caught(self):
        (self.dir / "sapiens.jpg").write_bytes(picture(360, 540))
        self.assertProblem("the cover changed since its record")

    def test_a_cover_is_two_by_three(self):
        (self.dir / "sapiens.jpg").write_bytes(picture(400, 400))
        doc = self.doc()
        doc["covers"]["sapiens"]["sha256"] = books.cover_hash((self.dir / "sapiens.jpg").read_bytes())
        self.save(doc)
        self.assertProblem("a cover is two by three")

    def test_the_document_carries_the_covers_version(self):
        """The bundler puts SOURCES.json's version in the document
        (books.coversVersion), so a cover changed on the site reaches the
        phones with the next document, without a release."""
        part = books.load()
        self.assertEqual(part["coversVersion"], books.site_covers_version())
        self.assertEqual(books.check(part), [])
        published = json.loads((ROOT / "web" / "remote" / "config.json").read_text(encoding="utf-8"))
        self.assertEqual(published["books"]["coversVersion"], books.site_covers_version(),
                         "run python3 tool/remote/bundle.py")
        # A cover changed without its version: the checker says so.
        (self.dir / "sapiens.jpg").write_bytes(picture(360, 540))
        doc = self.doc()
        doc["covers"]["sapiens"]["sha256"] = books.cover_hash((self.dir / "sapiens.jpg").read_bytes())
        self.save(doc)
        self.assertProblem("SOURCES.json.version")
        # Its new version, read into the part.
        hashes = {p.stem: books.cover_hash(p.read_bytes()) for p in self.dir.glob("*.jpg")}
        doc["version"] = books.covers_version(hashes)
        self.save(doc)
        self.assertEqual(books.check_site_covers(self.dir), [])
        self.assertEqual(books.load(covers=self.dir)["coversVersion"], doc["version"])
        self.assertNotEqual(doc["version"], books.site_covers_version())

    def test_a_covers_version_is_a_version(self):
        self.assertTrue(any("coversVersion" in p for p in books.check({"coversVersion": "x", "books": []})))

    def test_the_version_follows_the_covers(self):
        doc = self.doc()
        doc["version"] = "000000000000"
        self.save(doc)
        self.assertProblem("SOURCES.json.version")


if __name__ == "__main__":
    unittest.main()
