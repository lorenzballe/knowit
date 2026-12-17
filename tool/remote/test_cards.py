"""Cards published from the server: the checker of remote/cards/
(tool/remote/parts/cards.py) and what the bundler publishes of them."""
from __future__ import annotations

import hashlib
import json
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from parts import cards  # noqa: E402

ROOT = HERE.parent.parent
EXAMPLE = ROOT / "remote" / "examples" / "cards-first-light"
CARD = "space-sunlight-eight-minutes"


def _bank_card() -> tuple[str, dict, str]:
    """A card of the bank with a page, its JSON and its page."""
    path = ROOT / "tool" / "cards" / "bank" / "nature" / "nature-mosquito-deadly-year.json"
    return path.stem, json.loads(path.read_text()), path.with_suffix(".html").read_text()


class RemoteCardsTest(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        self.root = self.tmp / "cards"
        shutil.copytree(EXAMPLE, self.root)
        self.folder = self.root / CARD

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def card(self) -> dict:
        return json.loads((self.folder / "card.json").read_text())

    def write_card(self, card: dict) -> None:
        (self.folder / "card.json").write_text(json.dumps(card))

    def page(self) -> str:
        return (self.folder / "page.html").read_text()

    def write_page(self, html: str) -> None:
        (self.folder / "page.html").write_text(html)

    def problems(self) -> list[str]:
        return cards.check(cards.load(self.root))

    def assertProblem(self, words: str):
        found = self.problems()
        self.assertTrue(any(words in p for p in found), f"{words!r} not in {found}")

    # ------------------------------------------------------------------

    def test_nothing_published_is_nothing(self):
        self.assertEqual(cards.check(None), [])
        empty = self.tmp / "empty"
        empty.mkdir()
        self.assertIsNone(cards.load(empty))
        self.assertIsNone(cards.load(self.tmp / "nowhere"))

    def test_the_example_passes(self):
        self.assertEqual(self.problems(), [])

    def test_the_source_passes(self):
        self.assertEqual(cards.check(cards.load()), [])

    def test_the_page_is_named_by_its_hash_and_carries_its_assets(self):
        doc = cards.load(self.root)
        entry = doc["cards"][0]
        html = entry["_html"]
        self.assertNotIn("assets/sun.svg", html)
        self.assertIn("data:image/svg+xml;base64,", html)
        digest = hashlib.sha256(html.encode()).hexdigest()[:12]
        self.assertEqual(entry["web"]["page"], f"remote/{CARD}.html?v={digest}")
        self.assertEqual(entry["web"]["bytes"], len(html.encode()))
        published = cards.published(doc)["cards"][0]
        self.assertFalse(any(k.startswith("_") for k in published))
        thumbs = self.folder / "thumbs"
        self.assertEqual(cards.pages_of(doc), {
            f"{CARD}.html": html,
            f"{CARD}-front.webp": (thumbs / "front.webp").read_bytes(),
            f"{CARD}-back.webp": (thumbs / "back.webp").read_bytes(),
        })
        self.assertEqual(entry["web"]["thumbs"], {
            "front": f"remote/{CARD}-front.webp?v={digest}",
            "back": f"remote/{CARD}-back.webp?v={digest}",
        })

    def test_pictures_of_another_page_are_refused(self):
        self.write_page(self.page().replace("</style>", "</style><!-- changed -->"))
        self.assertProblem("thumbs/ were taken from another page")
        shutil.rmtree(self.folder / "thumbs")
        doc = cards.load(self.root)
        self.assertEqual(cards.check(doc), [])
        self.assertNotIn("thumbs", doc["cards"][0]["web"])
        self.assertEqual(list(cards.pages_of(doc)), [f"{CARD}.html"])

    def test_pictures_are_taken_not_written(self):
        card = self.card()
        card["web"]["thumbs"] = {"front": "x.webp"}
        self.write_card(card)
        self.assertProblem("web.thumbs")

    def test_left_out_tags_take_the_neutral_word(self):
        card = self.card()
        for key in ("era", "region", "mood", "abstraction"):
            card.pop(key)
        self.write_card(card)
        self.assertEqual(self.problems(), [])
        entry = cards.load(self.root)["cards"][0]
        self.assertEqual(entry["era"], "timeless")
        self.assertEqual(entry["region"], "none")

    def test_a_page_plays_through(self):
        self.write_page(self.page().replace("Kit.play.card = async", "const later = async"))
        self.assertProblem("Kit.play")

    def test_a_page_reaches_no_host_but_ours(self):
        self.write_page(self.page().replace("</style>", "</style><a href=\"https://example.com/x\">x</a>"))
        self.assertProblem("names example.com")
        self.write_page(self.page().replace("<a href=\"https://example.com/x\">x</a>", "<script>fetch('https://astutetheapp.com/a')</script>"))
        self.assertProblem("asks the network")

    def test_no_script_from_elsewhere(self):
        self.write_page(self.page().replace("</style>", "</style><script src=\"https://evil.example/x.js\"></script>"))
        self.assertProblem("loads the script")

    def test_our_own_links_are_fine(self):
        self.write_page(self.page().replace("WHAT TO KEEP</b>", "WHAT TO KEEP</b><a href=\"https://astutetheapp.com/q/x\"></a>"))
        self.assertFalse(any("names" in p for p in self.problems()))

    def test_an_asset_must_be_there_and_small(self):
        self.write_page(self.page().replace("assets/sun.svg", "assets/moon.svg"))
        self.assertProblem("assets/moon.svg, which is not in its assets/ folder")
        self.write_page(self.page().replace("assets/moon.svg", "assets/big.png"))
        (self.folder / "assets" / "big.png").write_bytes(b"\0" * (cards.ASSET_MAX + 1))
        self.assertProblem("assets/big.png is")

    def test_the_folder_holds_the_card_and_nothing_else(self):
        (self.folder / "notes.txt").write_text("x")
        self.assertProblem("notes.txt")

    def test_the_folder_is_named_for_the_card(self):
        self.folder.rename(self.root / "another-name")
        self.assertProblem("the folder is named for the card")

    def test_an_id_is_plain(self):
        card = self.card()
        card["id"] = "Space Light"
        self.write_card(card)
        self.assertProblem("id is lower-case words")

    def test_a_later_kit_is_refused(self):
        card = self.card()
        card["web"]["kit"] = 99
        self.write_card(card)
        self.assertProblem("web.kit")

    def test_words_have_limits(self):
        card = self.card()
        card["question"] = "Why " + "very " * 50 + "long?"
        self.write_card(card)
        self.assertProblem("question: is")

    def test_the_question_is_the_pages(self):
        self.write_page(self.page().replace("How old is the sunlight", "How young is the sunlight"))
        self.assertProblem("the same words")

    def test_the_banks_gate_holds(self):
        card = self.card()
        card["strand"] = "space.nowhere.at_all"
        self.write_card(card)
        self.assertProblem("no strand is called")
        card = self.card()
        card.pop("keywords")
        self.write_card(card)
        self.assertProblem("keywords")

    def test_a_card_of_the_bank_is_replaced_only_when_said(self):
        cid, card, page = _bank_card()
        folder = self.root / cid
        folder.mkdir()
        (folder / "card.json").write_text(json.dumps(card))
        (folder / "page.html").write_text(page)
        self.assertProblem(f"{cid} is a card of the bank already")
        card["override"] = True
        (folder / "card.json").write_text(json.dumps(card))
        self.assertEqual(self.problems(), [])

    def test_override_names_a_card_of_the_bank(self):
        card = self.card()
        card["override"] = True
        self.write_card(card)
        self.assertProblem("there is none called")

    def test_no_more_than_the_most(self):
        doc = cards.load(self.root)
        doc["cards"] = doc["cards"] * (cards.MOST + 1)
        found = cards.check(doc)
        self.assertTrue(any("at most" in p and "at once" in p for p in found), found)
        self.assertTrue(any("published twice" in p for p in found))

    def test_a_page_too_heavy_is_refused(self):
        self.write_page(self.page().replace("</style>", "</style><!--" + "x" * cards.PAGE_MAX + "-->"))
        self.assertProblem("page.html is")

    def test_the_bundler_publishes_the_pages_and_takes_away_the_old(self):
        import bundle
        was = bundle.PAGES
        bundle.PAGES = self.tmp / "published"
        try:
            pages = cards.pages_of(cards.load(self.root))
            self.assertFalse(bundle.pages_current(pages))
            bundle.PAGES.mkdir()
            (bundle.PAGES / "gone.html").write_text("old")
            bundle.write_pages(pages)
            self.assertTrue(bundle.pages_current(pages))
            self.assertEqual(sorted(p.name for p in bundle.PAGES.iterdir()), [f"{CARD}-back.webp", f"{CARD}-front.webp", f"{CARD}.html"])
            doc = bundle.build({"cards": cards.load(self.root)})
            self.assertNotIn("_html", json.dumps(doc))
            self.assertEqual(doc["cards"]["cards"][0]["id"], CARD)
        finally:
            bundle.PAGES = was


if __name__ == "__main__":
    unittest.main()
