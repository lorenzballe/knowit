"""The steps to read and to do: the live part passes, one of each kind passes,
and what the app would leave out, or could not show whole, is named.

    cd tool/remote && python3 -m unittest -q test_steps
"""
import copy
import json
import unittest

from parts import kit, paths, steps

LIVE = json.loads((kit.ROOT / "remote" / "steps.json").read_text(encoding="utf-8"))
ONE_OF_EACH = json.loads((kit.ROOT / "remote" / "examples" / "steps-one-of-each.json").read_text(encoding="utf-8"))
BY_KIND = {s["kind"]: (name, s) for name, s in ONE_OF_EACH["steps"].items()}


def said(kind, change):
    """What is said of the example of [kind], once [change] has had it."""
    name, step = BY_KIND[kind]
    step = copy.deepcopy(step)
    change(step)
    return " ".join(steps.check({"steps": {name: step}}))


class StepsTest(unittest.TestCase):
    def test_what_is_live_passes(self):
        self.assertEqual(steps.check(None), [])
        self.assertEqual(steps.check(LIVE), [])

    def test_there_is_one_of_each_kind_and_they_pass(self):
        self.assertEqual(set(BY_KIND), set(steps.KINDS))
        self.assertEqual(steps.check(ONE_OF_EACH), [])

    def test_the_words_are_in_every_language(self):
        for name, words in LIVE["words"].items():
            self.assertEqual(set(words), set(kit.LANGUAGES), name)
        self.assertEqual({f"{k}.kind" for k in steps.KINDS} - set(LIVE["words"]), set())

    def test_every_live_title_is_in_every_language(self):
        for name, step in LIVE["steps"].items():
            self.assertEqual(set(step["title"]), set(kit.LANGUAGES), name)

    def test_every_live_step_is_on_a_path(self):
        doc = json.loads((kit.ROOT / "remote" / "paths.json").read_text(encoding="utf-8"))
        called = {
            s[len("step:"):] for g in ("subjects", "skills") for p in doc[g].values()
            for c in p["chapters"] for s in c["steps"] if isinstance(s, str) and s.startswith("step:")
        }
        self.assertEqual(set(LIVE["steps"]) - called, set())

    def test_a_path_calls_only_the_steps_there_are(self):
        def path(*named):
            chapter = {"id": "prices", "title": {"en": "Never overpay"}, "steps": list(named)}
            return " ".join(paths.check({"subjects": {"economics": {"chapters": [chapter]}}}))

        self.assertEqual(path("pricing_tricks", f"step:{sorted(LIVE['steps'])[0]}"), "")
        self.assertIn("no-such-step", path("pricing_tricks", "step:no-such-step"))
        self.assertNotEqual(path(f"step:{sorted(LIVE['steps'])[0]}"), "", "a chapter is not made of these alone")

    def test_what_is_common_to_all(self):
        self.assertIn("kind", said("read", lambda s: s.update(kind="film")))
        self.assertIn("title", said("read", lambda s: s.pop("title")))
        self.assertIn("cards", said("read", lambda s: s.update(cards=["no-such-card"])))
        self.assertIn("cards", said("read", lambda s: s.update(cards=[])))
        self.assertIn("`pairs` is not read on a read", said("read", lambda s: s.update(pairs=[])))
        self.assertIn("words.match.no", " ".join(steps.check({"words": {"match.no": {"en": "x"}}})))
        self.assertIn("{n}", " ".join(steps.check({"words": {"guess.said": {"en": "You said"}}})))

    def test_a_reading(self):
        self.assertIn("quote stands alone", said("read", lambda s: s["pages"].__setitem__(1, {"quote": "Q", "by": "A", "title": "T"})))
        self.assertIn("goes in `by`", said("read", lambda s: s["pages"].__setitem__(1, {"quote": "Q"})))
        self.assertIn("first page has a title", said("read", lambda s: s["pages"].__setitem__(0, {"figure": "9", "text": "nine"})))
        self.assertIn("a drawing written out", said("read", lambda s: s["pages"][0].update(art="https://x.org/a.svg")))
        for bad in ('<script>x</script>', '<image href="a.png"/>', '<text>a</text>', '<g onclick="x"/>'):
            art = f'<svg viewBox="0 0 1 1">{bad}</svg>'
            self.assertIn("no script", said("read", lambda s, a=art: s["pages"][0].update(art=a)), bad)

    def test_things_to_match_and_to_order(self):
        self.assertIn("there twice", said("match", lambda s: s["pairs"][1].__setitem__(1, s["pairs"][0][1])))
        self.assertIn("list of 4 to 6", said("match", lambda s: s.update(pairs=s["pairs"][:3])))
        self.assertIn("neither of the two comes first", said("order", lambda s: s["items"][1].__setitem__(1, s["items"][0][1])))

    def test_things_to_throw_to_a_side(self):
        def all_one(step):
            for item in step["items"]:
                item[1] = 1
        self.assertIn("no question", said("sort", all_one))
        self.assertIn("0 or 1", said("sort", lambda s: s["items"][0].__setitem__(1, 2)))

    def test_numbers_to_guess(self):
        self.assertIn("between `low` and `high`", said("guess", lambda s: s["items"][0].update(value=-5)))
        self.assertIn("gives it away", said("guess", lambda s: s["items"][0].update(value=s["items"][0]["low"])))
        self.assertIn("is taken by", said("guess", lambda s: s["items"][1].update(id=s["items"][0]["id"])))

    def test_sides_to_take(self):
        self.assertIn("is two of", said("side", lambda s: s["items"][0].update(sides=s["items"][0]["sides"][:1])))
        self.assertIn("the name its answers", said("side", lambda s: s["items"][0].update(id="Not A Name")))

    def test_what_gives_it_away_is_in_the_text(self):
        self.assertIn("0 times", said("spot", lambda s: s["marks"][0].__setitem__(0, "not in it")))
        self.assertIn("comes before", said("spot", lambda s: s["marks"].reverse()))
        self.assertIn("is one of", said("spot", lambda s: s.update(look="poster")))

    def test_a_talk_has_one_best_reply(self):
        def two(step):
            for reply in step["turns"][0]["replies"]:
                reply[1] = 1
        self.assertIn("only one", said("talk", two))


if __name__ == "__main__":
    unittest.main()
