"""The paths: the live part passes, every subject and every skill has one, and
what the app would leave out is named.

    cd tool/remote && python3 -m unittest -q test_paths
"""
import json
import sys
import unittest

from parts import kit, paths

sys.path.insert(0, str(kit.ROOT / "tool" / "paths"))
import shades  # noqa: E402

LIVE = json.loads((kit.ROOT / "remote" / "paths.json").read_text(encoding="utf-8"))
CHAPTER = {"id": "prices", "title": {"en": "Never overpay"}, "steps": ["pricing_tricks"]}


def said(*chapters, group="subjects", name="economics", **kw):
    return " ".join(paths.check({group: {name: {"chapters": list(chapters), **kw}}}))


class PathsTest(unittest.TestCase):
    def test_every_subject_and_skill_has_one(self):
        self.assertEqual(paths.check(None), [])
        self.assertEqual(paths.check(LIVE), [])
        self.assertEqual(set(LIVE["subjects"]), paths.subjects())
        self.assertEqual(set(LIVE["skills"]), set(paths.skills()))
        for name, path in LIVE["subjects"].items():
            self.assertIn("line", path, name)

    def test_every_word_is_in_every_language(self):
        def words(node):
            if isinstance(node, dict):
                if "en" in node:
                    yield node
                else:
                    for v in node.values():
                        yield from words(v)
            elif isinstance(node, list):
                for v in node:
                    yield from words(v)
        for w in words(LIVE):
            self.assertEqual(set(w), set(kit.LANGUAGES), w.get("en"))

    def test_what_passes(self):
        self.assertEqual(said(CHAPTER, line={"en": "See through prices."}), "")
        self.assertEqual(said({**CHAPTER, "steps": ["everyday_costs/2", "course:economics-price-tricks"], "books": ["nudge"]}), "")
        self.assertEqual(said({**CHAPTER, "steps": ["economics.pricing_tricks", "life.decisions"]}, group="skills", name="money"), "")

    def test_every_path_has_its_picture(self):
        for group in ("subjects", "skills"):
            for name, path in LIVE[group].items():
                self.assertIn("art", path, name)
        self.assertGreater(len(LIVE["road"]), 20)
        # Two paths with one picture is a name given wrong.
        art = [p["art"] for g in ("subjects", "skills") for p in LIVE[g].values()]
        self.assertEqual(len(art), len(set(art)))

    def test_every_picture_has_its_colours(self):
        for group in ("subjects", "skills"):
            for name, path in LIVE[group].items():
                self.assertIn("tone", path, name)
        self.assertEqual(said(CHAPTER, tone=["#0a141e"] * 6), "")
        for bad in (["#0a141e"] * 5, ["#0a141e"] * 5 + ["red"], ["#0A141E"] * 6, "#0a141e", None):
            self.assertIn("6 colours", said(CHAPTER, tone=bad), bad)

    def test_every_chapter_after_the_first_has_its_shade(self):
        for name, path in LIVE["subjects"].items():
            self.assertNotIn("shade", path["chapters"][0], name)
            worn = [c.get("shade") for c in path["chapters"][1:]]
            self.assertTrue(all(worn), name)
            # Each its own, and told from the one before it.
            colours = [paths._colours()[name][0].lower(), *worn]
            for i, a in enumerate(colours):
                for b in colours[:i]:
                    self.assertGreater(paths.apart(a, b), 2, f"{name}: {a} {b}")
        # The tool that writes them has nothing to add.
        self.assertEqual(shades.told((kit.ROOT / "remote" / "paths.json").read_text(encoding="utf-8")),
                         (kit.ROOT / "remote" / "paths.json").read_text(encoding="utf-8"))

    def test_every_path_opens_on_the_best_of_its_subject(self):
        served = json.loads((kit.ROOT / "web" / "cards" / "v2" / "cards.json").read_text(encoding="utf-8"))
        bank = {c["id"]: c for c in served["cards"]}
        for group in ("subjects", "skills"):
            for name, path in LIVE[group].items():
                steps = path["chapters"][0]["steps"]
                # A step that is told comes first, where there is one in
                # the builds' order; the first cards are right behind it.
                first = next(s for s in steps[:2] if not (isinstance(s, str) and s.startswith("step:")))
                # The step everybody reads whole: cards chosen by hand, all
                # of them judged good, none unfit for a first day.
                self.assertIsInstance(first, dict, name)
                self.assertGreaterEqual(len(first["cards"]), 8, name)
                for card in first["cards"]:
                    self.assertTrue(bank[card].get("pick"), f"{name}: {card}")
                    self.assertFalse(bank[card].get("mature"), f"{name}: {card}")

    def test_what_a_shade_is(self):
        self.assertEqual(said({**CHAPTER, "shade": "#ffd100"}), "")
        for bad in ("gold", "#FFD100", "#fd1", 3, None):
            self.assertIn("is a colour, #rrggbb", said({**CHAPTER, "shade": bad}), bad)
        self.assertIn("no shade of economics's", said({**CHAPTER, "shade": "#00a6ff"}))
        self.assertIn("does not read on it", said({**CHAPTER, "steps": ["pop_songs"], "shade": "#d977ff"}, name="music"))
        skill = {**CHAPTER, "steps": ["economics.pricing_tricks"], "shade": "#ffd100"}
        self.assertIn("is for a subject's path", said(skill, group="skills", name="money"))

    def test_what_a_picture_is(self):
        art = LIVE["subjects"]["economics"]["art"]
        self.assertEqual(said(CHAPTER, art=art), "")
        self.assertIn("is not there", said(CHAPTER, art="paths/economics-00000000.webp"))
        self.assertIn("a picture, paths/", said(CHAPTER, art="economics.webp"))
        self.assertIn("a picture, paths/", said(CHAPTER, art=3))
        cover = next((paths.kit.ROOT / "web" / "cards" / "courses" / "covers").glob("*-front-*.webp"))
        self.assertIn("a picture, paths/", said(CHAPTER, art=f"courses/covers/{cover.name}"))

    def test_every_path_goes_by_a_sign_of_its_own(self):
        signs = {}
        for group in ("subjects", "skills"):
            for name, path in LIVE[group].items():
                self.assertIn("sign", path, name)
                signs[f"{group}.{name}"] = path["sign"]
        self.assertEqual(len(signs), len(set(signs.values())))
        # A chapter in two paths is one chapter, and wears one sign.
        worn = {}
        for group in ("subjects", "skills"):
            for path in LIVE[group].values():
                for c in path["chapters"]:
                    self.assertEqual(worn.setdefault(c["id"], c.get("sign")), c.get("sign"), c["id"])

    def test_what_a_sign_is(self):
        sign = LIVE["subjects"]["economics"]["sign"]
        self.assertEqual(said({**CHAPTER, "sign": sign}, sign=sign), "")
        self.assertIn("is not there", said(CHAPTER, sign="signs/economics-00000000.webp"))
        for bad in ("economics.webp", "signs/economics.webp", LIVE["subjects"]["economics"]["art"], 3):
            self.assertIn("a sign, signs/", said({**CHAPTER, "sign": bad}), bad)

    def test_the_way_a_chapter_is_walked(self):
        walk = ["step:prices-shop", "step:prices-anchor"]
        self.assertEqual(said({**CHAPTER, "walk": walk}), "")
        # Made of these alone, which `steps` may not be: what a build before
        # them walks is there underneath.
        self.assertIn("steps", said({**CHAPTER, "steps": walk}))
        self.assertIn("no-such-step", said({**CHAPTER, "walk": ["step:no-such-step"]}))
        self.assertIn("in the path twice", said({**CHAPTER, "walk": [walk[0]] * 2}))
        for bad in ([], "prices-shop", ["pricing_tricks"] * 13):
            self.assertIn("is a list of 1 to 12 steps", said({**CHAPTER, "walk": bad}))

    def test_what_stands_beside_a_chapter(self):
        course = "economics-price-tricks"
        self.assertEqual(said({**CHAPTER, "beside": [{"course": course}]}), "")
        self.assertEqual(said({**CHAPTER, "beside": [{"course": course, "after": 1}]}), "")
        self.assertIn("1 to 1", said({**CHAPTER, "beside": [{"course": course, "after": 2}]}))
        self.assertEqual(said({**CHAPTER, "walk": ["step:prices-shop", "step:prices-anchor"], "beside": [{"course": course, "after": 2}]}), "")
        self.assertIn("one of tool/courses/src/", said({**CHAPTER, "beside": [{"course": "none"}]}))
        for bad in ([], [{"course": course}] * 4, course):
            self.assertIn("is a list of 1 to 3 courses", said({**CHAPTER, "beside": bad}))

    def test_every_course_stands_beside_a_chapter(self):
        beside = {b["course"] for p in LIVE["subjects"].values() for c in p["chapters"] for b in c.get("beside", ())}
        self.assertEqual(paths.courses() - beside, set())

    def test_where_the_road_is(self):
        def road(points):
            return " ".join(paths.check({"subjects": {"economics": {"chapters": [CHAPTER]}}, "road": points}))
        up = [[0.5, 0.9 - i / 20, 0.1] for i in range(9)]
        self.assertEqual(road(up), "")
        self.assertIn("8 points or more", road(up[:4]))
        self.assertIn("from the foot", road(up[::-1]))
        self.assertIn("each from 0 to 1", road([*up, [0.5, 0.2, 2]]))
        self.assertIn("each from 0 to 1", road([*up, [0.5, 0.2]]))

    def test_what_is_named(self):
        self.assertIn("no theme", said({**CHAPTER, "steps": ["nothing"]}))
        self.assertIn("no theme", said({**CHAPTER, "steps": ["pricing_tricks"]}, group="skills", name="money"))
        self.assertIn("step(s) of ten", said({**CHAPTER, "steps": ["inequality/3"]}))
        self.assertIn("no course", said({**CHAPTER, "steps": ["course:none"]}))
        self.assertIn("no book", said({**CHAPTER, "books": ["none"]}))
        self.assertIn("in the path twice", said(CHAPTER, {**CHAPTER, "id": "again"}))
        self.assertIn("the id is taken", said(CHAPTER, {**CHAPTER, "steps": ["crises"]}))
        self.assertIn("the id is taken", said({**CHAPTER, "id": "deeper"}))
        self.assertIn("3 to 20 cards", said({**CHAPTER, "steps": [{"id": "a", "title": {"en": "A"}, "cards": ["thinking-14"]}]}))
        self.assertIn("is not in", said({**CHAPTER, "steps": [{"id": "a", "title": {"en": "A"}, "cards": ["thinking-14", "x", "y"]}]}))
        self.assertIn("is not one of", " ".join(paths.check({"subjects": {"cooking": {"chapters": [CHAPTER]}}})))

    def test_the_words_people_search_with(self):
        def find(target, by):
            return " ".join(paths.check({"subjects": {"economics": {"chapters": [CHAPTER]}}, "find": {target: by}}))
        for target in ("economics", f"economics/{CHAPTER['id']}"):
            self.assertEqual(find(target, {"en": ["money"], "it": ["soldi"]}), "")
        self.assertIn("is no path", find("space", {"en": ["moon"]}))
        self.assertIn("English among them", find("economics", {"it": ["soldi"]}))
        self.assertIn("English among them", find("economics", ["money"]))
        self.assertIn("not one of the app's languages", find("economics", {"en": ["money"], "xx": ["a"]}))
        self.assertIn("1 to 20 words", find("economics", {"en": []}))
        self.assertIn("a word twice", find("economics", {"en": ["money", "Money"]}))

    def test_the_words_a_search_passes_over(self):
        def small(by):
            return " ".join(paths.check({"subjects": {"economics": {"chapters": [CHAPTER]}}, "small": by}))
        self.assertEqual(small({"en": ["better", "learn"], "it": ["meglio"]}), "")
        self.assertIn("English among them", small({"it": ["meglio"]}))
        self.assertIn("more than a word", small({"en": ["get better"]}))
        self.assertIn("1 to 120 words", small({"en": []}))

    def test_what_a_step_opens_on(self):
        def first(by):
            return " ".join(paths.check({"subjects": {"economics": {"chapters": [CHAPTER]}}, "first": by}))
        balls, shell = "science-cleaning-1", "science-cleaning-2"
        self.assertEqual(first({"science.chemistry_at_home": [balls], "science.chemistry_at_home/2": [shell]}), "")
        self.assertIn("is not one of the theme's cards", first({"economics.pricing_tricks": [balls]}))
        self.assertIn("already opens", first({"science.chemistry_at_home": [balls], "science.chemistry_at_home/2": [balls]}))
        self.assertIn("already opens", first({"science.chemistry_at_home": [balls, balls]}))
        self.assertIn("is a theme with its subject", first({"chemistry_at_home": [balls]}))
        self.assertIn("is a theme with its subject", first({"science.chemistry_at_home/1": [balls]}))
        self.assertIn("step(s) of ten", first({"economics.inequality/3": ["economics-2"]}))
        self.assertIn("1 to 10 cards", first({"science.chemistry_at_home": []}))
        self.assertIn("is not in", first({"science.chemistry_at_home": ["none"]}))
        self.assertIn("is an object", first([balls]))


if __name__ == "__main__":
    unittest.main()
