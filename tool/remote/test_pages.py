"""Whole screens of ours: the live ones and the example pass, and a page that
sells, asks who the reader is, reaches the network or cannot be left is named.

    cd tool/remote && python3 -m unittest -q test_pages
"""
import json
import shutil
import tempfile
import unittest
from pathlib import Path

from parts import kit, pages

EXAMPLES = sorted(p for p in (kit.ROOT / "remote" / "examples").glob("pages-*") if p.is_dir())
GOOD = """<!doctype html><html lang="en"><meta charset="utf-8"><link rel="stylesheet" href="kit/fonts.css">
<p id="ask">Which is longer?</p><button type="button" onclick="Astute.say('line', 0).then(() => Astute.done(1))">Left</button>
<script>Astute.ready();</script></html>"""


class PagesTest(unittest.TestCase):
    def setUp(self):
        self.root = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.root)

    def page(self, html=GOOD, name="a-page", **told):
        """What is said of a page made of [html] and [told]."""
        folder = self.root / name
        folder.mkdir(exist_ok=True)
        told = {"title": {"en": "A page"}, "asks": {"line": 2}, **told}
        (folder / "page.json").write_text(json.dumps({k: v for k, v in told.items() if v is not None}), encoding="utf-8")
        (folder / "page.html").write_text(html, encoding="utf-8")
        return " ".join(pages.check(pages.load(self.root)))

    def test_what_is_live_and_the_examples_pass(self):
        self.assertEqual(pages.check(None), [])
        self.assertEqual(pages.check(pages.load()), [])
        self.assertTrue(EXAMPLES)
        for folder in EXAMPLES:
            self.assertEqual(pages.check({folder.name[len("pages-"):]: pages.load_page(folder)}), [], folder.name)

    def test_a_good_one_and_what_the_phones_are_told(self):
        self.assertEqual(self.page(), "")
        doc = pages.load(self.root)
        told = pages.published(doc)["a-page"]
        self.assertEqual(set(told), {"title", "asks", "page"})
        self.assertRegex(told["page"], r"^remote/screens/a-page\.html\?v=[0-9a-f]{12}$")
        self.assertEqual(list(pages.files_of(doc)), ["a-page.html"])

    def test_a_changed_page_has_another_name(self):
        def ref():
            return pages.published(pages.load(self.root))["a-page"]["page"]

        self.page()
        before = ref()
        self.page(GOOD.replace("longer", "shorter"))
        self.assertNotEqual(before, ref())

    def test_it_sells_nothing_and_never_asks_who_the_reader_is(self):
        self.assertIn("what is bought is the app's own page", self.page(GOOD.replace("Left", "Buy now")))
        self.assertIn("what is bought is the app's own page", self.page(GOOD.replace("Left", "Only €9,99")))
        self.assertIn("asks who the reader is", self.page(GOOD.replace("<p id", "<input type=\"email\"><p id")))
        self.assertIn("asks the phone for a permission",
                      self.page(GOOD.replace("Astute.ready()", "navigator.geolocation.getCurrentPosition(() => Astute.ready())")))

    def test_it_reaches_nothing_outside_it(self):
        self.assertIn("asks the network", self.page(GOOD.replace("Astute.ready()", "fetch('/x').then(() => Astute.ready())")))
        self.assertIn("reaches nothing outside", self.page(GOOD.replace("<p id", "<img src=\"https://example.com/a.png\"><p id")))
        self.assertIn("not in the kit", self.page(GOOD.replace("<p id", "<script src=\"kit/none.js\"></script><p id")))

    def test_it_can_always_be_left(self):
        self.assertIn("has no way out", self.page(bar=False))
        self.assertEqual(self.page(GOOD.replace("Astute.ready();", "Astute.ready(); addEventListener('keydown', () => Astute.close());"),
                                   bar=False), "")

    def test_what_it_asks_in_front_of_everybody_is_written_down(self):
        self.assertIn("which is not there: the server would count nothing", self.page(asks={"square": 2}))
        self.assertIn("2 to 20", self.page(asks={"line": 1}))
        self.assertIn("is a short name", self.page(asks={"line": 2, "The line": 2}))
        self.assertIn("never says an answer", self.page(GOOD.replace("Astute.say('line', 0).then(() => Astute.done(1))", "Astute.done(1)")))

    def test_what_it_is_called_and_stands_on(self):
        self.assertTrue(self.page(title=None))
        self.assertIn("is a colour", self.page(ground="paper"))
        self.assertIn("is not a key of a page", self.page(sound=True))

    def test_the_folder_holds_a_page_and_nothing_else(self):
        self.page()
        (self.root / "a-page" / "notes.txt").write_text("later", encoding="utf-8")
        self.assertIn("nothing else", " ".join(pages.check(pages.load(self.root))))
        (self.root / "empty").mkdir()
        said = " ".join(pages.check(pages.load(self.root)))
        self.assertIn("has no page.html", said)
        self.assertIn("has no page.json", said)


if __name__ == "__main__":
    unittest.main()
