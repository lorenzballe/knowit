"""Free cards on the bank's road: the page's gate, the card around it, the bundle.

    python3 -m unittest discover tool/cards
"""
from __future__ import annotations

import json
import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

import bundle
import check
import pages

TEMPLATE = (Path(__file__).resolve().parent / "web" / "template.html").read_text(encoding="utf-8")
QUESTION = "A bat and a ball cost 1.10 together. The bat costs 1.00 more than the ball. What does the ball cost?"


def page_card(**over) -> dict:
    card = {
        "id": "thinking-free-bat",
        "topic": "thinking",
        "kind": "page",
        "difficulty": "medium",
        "principle": "reflection",
        "question": QUESTION,
        "answer": "Five cents. Then the bat is 1.05 and together they are 1.10; ten cents comes first because 1.10 splits so neatly.",
        "move": "The answer that arrives first is the one to check.",
        "web": {"kit": 1, "touch": "taps", "label": "Three answers to pick from, then how sure you are, then the working."},
        "source": "Frederick, Journal of Economic Perspectives, 2005",
        "keywords": ["cognitive reflection", "bat and ball", "intuition"],
        "era": "recent",
        "region": "none",
        "hook": "puzzle",
        "mood": "playful",
        "numeracy": 2,
        "abstraction": "concrete",
        "shelf_life": "evergreen",
        "mature": False,
        "language": "en",
        "_html": TEMPLATE,
    }
    card.update(over)
    return card


class ThePage(unittest.TestCase):
    def setUp(self):
        self.files = pages.kit_files()

    def problems(self, page: str | None = TEMPLATE, **over) -> list[str]:
        card = page_card(**over)
        return pages.check_page(card, page, files=self.files)

    def test_the_template_is_a_page_the_app_can_show(self):
        self.assertEqual(self.problems(), [])

    def test_a_link_stands_for_a_kit_file_or_nothing(self):
        f = self.files
        self.assertEqual(pages.resolve("kit/astute-card.css", f), "astute-card.css")
        self.assertEqual(pages.resolve("../../kit/vendor/gsap.min.js", f), "vendor/gsap.min.js")
        self.assertEqual(pages.resolve("https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js", f), "vendor/gsap.min.js")
        self.assertEqual(pages.resolve("https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/SplitText.min.js", f), "vendor/gsap-plugins/SplitText.min.js")
        self.assertEqual(pages.resolve("https://fonts.googleapis.com/css2?family=Fraunces", f), "fonts.css")
        self.assertIsNone(pages.resolve("https://example.org/x.js", f))
        self.assertIsNone(pages.resolve("kit/vendor/jquery.js", f))

    def test_the_kit_the_app_ships_is_whole(self):
        for name in ("astute-card.css", "astute-card.js", "astute-bridge.js", "fonts.css", "fonts/Fraunces.woff2", "fonts/Figtree.woff2", "vendor/gsap.min.js"):
            self.assertIn(name, self.files)

    def test_the_page_lives_beside_the_card(self):
        self.assertIn("a free card keeps its page beside it: thinking-free-bat.html", self.problems(page=None))
        web = dict(page_card()["web"], html="<p>")
        self.assertTrue(any("web.html is the bundle's" in p for p in self.problems(web=web)))

    def test_what_the_app_needs_from_the_face(self):
        self.assertTrue(any("web.label" in p for p in self.problems(web={"kit": 1})))
        self.assertTrue(any("no build could show it" in p for p in self.problems(web=dict(page_card()["web"], kit=pages.KIT_VERSION + 1))))
        self.assertTrue(any("taps or drags" in p for p in self.problems(web=dict(page_card()["web"], touch="all"))))
        self.assertEqual(self.problems(web=dict(page_card()["web"], ground="#dc2318")), [])
        self.assertTrue(any("small letters" in p for p in self.problems(web=dict(page_card()["web"], ground="#DC2318"))))

    def test_one_card_in_the_kit_s_single_mode_played_through(self):
        self.assertTrue(any("Kit.single()" in p for p in self.problems(page=TEMPLATE.replace("Kit.single();", ""))))
        self.assertTrue(any("Kit.play.card" in p for p in self.problems(page=TEMPLATE.replace("Kit.play.card =", "Kit.later ="))))
        two = TEMPLATE.replace("</article>", '</article><article class="card" id="two"></article>')
        self.assertTrue(any("one <article" in p for p in self.problems(page=two)))
        self.assertTrue(any("dressed as thinking" in p for p in self.problems(topic="space")))

    def test_its_question_is_the_card_s(self):
        self.assertTrue(any("the same words" in p for p in self.problems(question="What does the ball cost, really?")))

    def test_it_answers_where_the_card_asks_and_only_there(self):
        self.assertTrue(any("answers through Kit.answer" in p for p in self.problems(page=TEMPLATE.replace("Kit.answer(", "Kit.say("))))
        self.assertTrue(any("records nothing" in p for p in self.problems(kind="read", principle="none", difficulty="easy")))
        drags = dict(page_card()["web"], touch="drags")
        self.assertTrue(any("data-drag" in p for p in self.problems(web=drags)))

    def test_a_card_the_app_never_asks_how_sure_does_not_promise_it(self):
        promise = TEMPLATE.replace("</article>", '<p class="say">Pick one. Then say how sure you are.</p></article>', 1)
        self.assertNotEqual(promise, TEMPLATE)
        ungraded = dict(page_card()["web"], graded=False)
        said = [x for x in self.problems(promise, web=ungraded) if "will not ask" in x]
        self.assertEqual(len(said), 1)
        self.assertTrue([x for x in self.problems(promise, sure=0.35) if "will not ask" in x])
        # Asked every time, or said only when it is coming, it may.
        self.assertEqual(self.problems(promise), [])
        behind = TEMPLATE.replace("Kit.single()", "if (sure.asks) Kit.$('say').textContent = 'Now say how sure you are.';\nKit.single()", 1)
        self.assertEqual([x for x in self.problems(behind, web=ungraded) if "will not ask" in x], [])

    def test_a_slider_is_the_page_s_to_drag(self):
        slider = TEMPLATE + '<input type="range" min="0" max="10">'
        found = self.problems(page=slider)
        self.assertTrue(any("takes drags" in p for p in found))
        self.assertTrue(any("marked data-drag" in p for p in found))
        drags = dict(page_card()["web"], touch="drags")
        marked = TEMPLATE + '<input data-drag type="range" min="0" max="10">'
        self.assertFalse(any("slider" in p for p in self.problems(page=marked, web=drags)))

    def test_nothing_from_anywhere_but_the_kit(self):
        cases = {
            '<link rel="stylesheet" href="https://example.org/a.css">': "not in the kit",
            '<script src="https://example.org/a.js"></script>': "not in the kit",
            '<script type="importmap">{"imports":{"x":"https://example.org/x.js"}}</script>': "import map",
            '<script type="module">import x from "https://example.org/x.js"</script>': "from the network",
            '<img src="https://example.org/a.png">': "from outside the page",
            '<style>.a{background:url(https://example.org/a.png)}</style>': "a stylesheet points at",
            '<script>fetch("https://example.org")</script>': "asks the network",
            '<script>new WebSocket("wss://example.org")</script>': "asks the network",
            '<iframe src="https://example.org"></iframe>': "<iframe>",
            '<link rel="prefetch" href="https://example.org/next">': "only stylesheets",
        }
        for extra, said in cases.items():
            page = TEMPLATE.replace("</style>", "</style>" + extra, 1)
            self.assertTrue(any(said in p for p in self.problems(page=page)), extra)
        # A blob it made itself, and a picture it carries, are its own.
        own = '<script>fetch(Kit.url("vendor/rive.wasm"))</script><img src="data:image/png;base64,AAAA">'
        self.assertEqual(self.problems(page=TEMPLATE.replace("</style>", "</style>" + own, 1)), [])
        # A grain carried as data names its own filter, encoded as a data URL must be.
        grain = ("<style>.g{background:url(\"data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg'%3E"
                 "%3Cfilter id='n'%3E%3CfeTurbulence/%3E%3C/filter%3E%3Crect filter='url(%23n)'/%3E%3C/svg%3E\")}</style>")
        self.assertEqual(self.problems(page=TEMPLATE.replace("</style>", "</style>" + grain, 1)), [])
        beside = grain.replace("}</style>", ",url(https://example.org/a.png)}</style>")
        self.assertTrue(any("a stylesheet points at" in p for p in self.problems(page=TEMPLATE.replace("</style>", "</style>" + beside, 1))))
        # A function of the page that ends in url is not a stylesheet pointing anywhere.
        drawn = "<script>function curl(g, cx, cy){return g} curl(g, cx + (x1 - xm), cy)</script>"
        self.assertEqual(self.problems(page=TEMPLATE.replace("</style>", "</style>" + drawn, 1)), [])

    def test_small_enough_to_travel_and_for_the_embedded_bank_to_hold(self):
        heavy = TEMPLATE.replace("</style>", "</style><!--" + "x" * pages.MAX_BYTES + "-->", 1)
        self.assertTrue(any("KB; at most" in p for p in self.problems(page=heavy)))
        self.assertTrue(any("three quotes" in p for p in self.problems(page=TEMPLATE + "'''")))


class TheCard(unittest.TestCase):
    def setUp(self):
        self.schema = check.load_schema()

    def check(self, **over) -> list[str]:
        return check.check_card(page_card(**over), schema=self.schema, banned=check.load_banned())

    def test_a_page_card_passes(self):
        self.assertEqual(self.check(), [])

    def test_a_page_card_is_shaped_by_what_its_page_marks(self):
        self.assertIn("a graded card carries a principle", self.check(principle="none"))
        self.assertIn("a card that asks is at least medium", self.check(difficulty="easy"))
        ungraded = dict(page_card()["web"], graded=False)
        self.assertIn("a page that marks nothing carries no principle", self.check(web=ungraded))
        self.assertEqual(self.check(web=ungraded, principle="none"), [])
        self.assertIn("a page card has no options: the page asks", self.check(options=["A", "B"]))
        no_face = page_card()
        no_face.pop("web")
        self.assertIn("a page card has a web face: its page asks, and marks the answer",
                      check.check_card(no_face, schema=self.schema))

    def test_any_kind_may_have_a_face(self):
        card = page_card(kind="pickOne", options=["10 cents", "5 cents", "1 cent"], correct=1,
                         trap="Ten cents, because 1.10 splits so neatly.")
        self.assertEqual(check.check_card(card, schema=self.schema), [])

    def test_a_page_beside_a_card_without_a_face_is_a_mistake(self):
        card = page_card()
        card.pop("web")
        card.update(kind="read", principle="none", difficulty="easy", question="Why does the ball cost five cents?")
        self.assertIn("a page sits beside a card that has no web face", check.check_card(card, schema=self.schema))

    def test_the_face_sits_after_the_scene_in_a_file(self):
        order = check.KEY_ORDER
        self.assertEqual(order.index("web"), order.index("scene") + 1)


class TheBundle(unittest.TestCase):
    def test_the_card_names_its_page_and_the_page_travels_alone(self):
        card = page_card()
        out = bundle.bundled(card)
        self.assertNotIn("html", out["web"])
        self.assertEqual(out["web"]["page"], f"pages/thinking-free-bat.html?v={bundle.page_hash(TEMPLATE)}")
        self.assertEqual(out["web"]["bytes"], len(TEMPLATE.encode("utf-8")))
        self.assertNotIn("_html", out)
        self.assertNotIn("page", card["web"], "the bank's own file is left as it was")
        self.assertEqual(bundle.pages_of([card]), {"pages/thinking-free-bat.html": TEMPLATE})

    def test_a_changed_page_is_a_new_name(self):
        a, b = page_card(), page_card(_html=TEMPLATE + "<!-- again -->")
        self.assertNotEqual(bundle.bundled(a)["web"]["page"], bundle.bundled(b)["web"]["page"])
        self.assertEqual(len(bundle.page_hash(TEMPLATE)), 12)

    def test_a_hard_card_names_its_pictures_taken_ringed_at_night_and_on_paper(self):
        # Its own pair while taken from the page as it is; the two ringed pairs only while taken under the ring as
        # it is too, with a name of their own (lib/widgets/hard_ring.dart, tool/cards/thumbs.cjs).
        card = page_card(difficulty="hard")
        cid, own, ringed = card["id"], bundle.picture_hash(TEMPLATE), bundle.ringed_hash(TEMPLATE)
        self.assertNotEqual(own, ringed)
        self.assertEqual(bundle.ringed_hash(TEMPLATE), bundle.page_hash(TEMPLATE + bundle.PICTURES + bundle.RINGED))
        pictures = bundle.thumbs_of(card, {cid: own}, {cid: ringed})
        self.assertEqual(pictures["front"], f"thumbs/{cid}-front.webp?v={own}")
        self.assertEqual(pictures["ringed"], {"front": f"thumbs/{cid}-ringed-front.webp?v={ringed}",
                                              "back": f"thumbs/{cid}-ringed-back.webp?v={ringed}"})
        self.assertEqual(pictures["ringed_day"]["back"], f"thumbs/{cid}-ringed-day-back.webp?v={ringed}")
        # Taken under another ring, or never: its own pair alone.
        self.assertNotIn("ringed", bundle.thumbs_of(card, {cid: own}, {cid: "000000000000"}))
        self.assertNotIn("ringed_day", bundle.thumbs_of(card, {cid: own}, {}))
        # A card that is not hard never has them, whatever the index says.
        self.assertNotIn("ringed", bundle.thumbs_of(page_card(difficulty="medium"), {cid: own}, {cid: ringed}))
        # Its own pair taken from another page: nothing named at all.
        self.assertIsNone(bundle.thumbs_of(card, {cid: "000000000000"}, {cid: ringed}))

    def test_the_builds_from_before_get_the_page_inside_the_card(self):
        card = page_card()
        out = bundle.bundled(card, inline=True)
        self.assertEqual(out["web"]["html"], TEMPLATE)
        self.assertNotIn("page", out["web"])
        self.assertNotIn("html", card["web"], "the bank's own file is left as it was")

    def test_the_builds_from_before_never_meet_a_page_they_did_not_know(self):
        old, new = page_card(), page_card(id="thinking-free-new")
        plain = {k: v for k, v in page_card(id="thinking-plain").items() if k not in ("_html", "web")}
        out = bundle.build_legacy([old, new, plain], {"1": "thinking-free-new", "2": "thinking-plain"},
                                  {"1": ["thinking-free-new", "thinking-plain"]},
                                  version=7, built="2026-11-03T00:00:00Z", keep={"thinking-free-bat"})
        self.assertEqual(out["format"], 1)
        self.assertEqual([c["id"] for c in out["cards"]], ["thinking-free-bat", "thinking-plain"])
        self.assertEqual(out["editions"], {"2": "thinking-plain"})
        self.assertEqual(out["commons"], {"1": ["thinking-plain"]})
        everything = bundle.build([old, new, plain], {}, {}, version=7, built="2026-11-03T00:00:00Z")
        self.assertEqual(everything["format"], 2)
        self.assertEqual(len(everything["cards"]), 3)

    def test_the_published_pages_are_exactly_the_banks(self):
        with tempfile.TemporaryDirectory() as tmp:
            saved = bundle.PAGES
            try:
                bundle.PAGES = Path(tmp) / "pages"
                pages = bundle.pages_of([page_card()])
                self.assertFalse(bundle.pages_current(pages))
                bundle.write_pages(pages)
                self.assertTrue(bundle.pages_current(pages))
                (bundle.PAGES / "thinking-gone.html").write_text("old", encoding="utf-8")
                self.assertFalse(bundle.pages_current(pages), "a page no card names is stale")
                bundle.write_pages(pages)
                self.assertEqual([f.name for f in bundle.PAGES.iterdir()], ["thinking-free-bat.html"])
            finally:
                bundle.PAGES = saved

    def test_the_bank_reads_the_page_beside_a_card_and_finds_one_alone(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp) / "bank"
            (root / "thinking").mkdir(parents=True)
            card = {k: v for k, v in page_card().items() if not k.startswith("_")}
            (root / "thinking" / "thinking-free-bat.json").write_text(json.dumps(card), encoding="utf-8")
            (root / "thinking" / "thinking-free-bat.html").write_text(TEMPLATE, encoding="utf-8")
            (root / "thinking" / "thinking-alone.html").write_text(TEMPLATE, encoding="utf-8")
            [loaded] = check.load_bank(root)
            self.assertEqual(loaded["_html"], TEMPLATE)
            self.assertEqual(check.check_orphan_pages(root), ["bank/thinking/thinking-alone.html has no card beside it"])

    def test_a_page_card_never_becomes_the_question_of_the_day(self):
        self.assertNotIn("page", check.GRADED)


class TheRing(unittest.TestCase):
    @unittest.skipUnless(shutil.which("node"), "node is not installed")
    def test_a_hard_page_and_its_pictures_are_ringed_in_the_apps_colours(self):
        # The checker and the camera tell a hard page the colours of hard_env.cjs; the app rings its picture in its
        # own (lib/widgets/hard_ring.dart). The same five test/hard_ring_test.dart pins, so the two never drift: a
        # deep colour lifted at night, a light one taken down by day, one that reads already kept.
        script = ("const h = require(process.argv[1]); console.log(JSON.stringify(["
                  "h('space'), h('technology', {day: true}), h('economics', {day: true}), h('history', {day: true}),"
                  " h('medicine'), h('maths', {day: true, label: 'DIFFICILE'})]))")
        ran = subprocess.run(["node", "-e", script, str(Path(__file__).resolve().parent / "hard_env.cjs")],
                             capture_output=True, text=True, check=True)
        space, tech, economics, history, medicine, maths = json.loads(ran.stdout)
        self.assertEqual((space["c"], space["k"], space["q"], space["edge"]), ("#0b0b0d", "#809dff", "#f2f1ec", "#2b5cff"))
        self.assertEqual((tech["c"], tech["k"], tech["q"], tech["edge"]), ("#ffffff", "#007bbd", "#131316", "#00a6ff"))
        self.assertEqual((economics["k"], economics["edge"]), ("#827500", "#9e8f00"))
        self.assertEqual(history["k"], "#9e6d00")
        self.assertEqual(medicine["k"], "#ff3b30")
        self.assertEqual((space["label"], maths["label"]), ("HARD", "DIFFICILE"))

    def test_the_camera_takes_pictures_under_the_editions_the_bundle_names_them_by(self):
        # thumbs.cjs takes a picture under the hash bundle.py names it by: an edition bumped in one is bumped in both,
        # or the pictures are never named and every hard card shows its words.
        camera = (Path(__file__).resolve().parent / "thumbs.cjs").read_text(encoding="utf-8")
        for name in ("PICTURES", "RINGED"):
            found = re.search(rf"^const {name} = '(.*)';$", camera, re.M)
            self.assertIsNotNone(found, name)
            self.assertEqual(found.group(1).replace("\\n", "\n"), getattr(bundle, name), name)


if __name__ == "__main__":
    unittest.main()
