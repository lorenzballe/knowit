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
GAMES = json.loads((kit.ROOT / "tool" / "paths" / "games.json").read_text(encoding="utf-8"))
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

    def test_what_the_page_says_of_a_live_step_is_in_every_language(self):
        # Its name, and what it asks: the page leaves out a question it only
        # has in English.
        for name, step in LIVE["steps"].items():
            self.assertEqual(set(step["title"]), set(kit.LANGUAGES), name)
            self.assertEqual(set(step["ask"]), set(kit.LANGUAGES), name)

    def test_every_live_step_is_on_a_path(self):
        doc = json.loads((kit.ROOT / "remote" / "paths.json").read_text(encoding="utf-8"))
        called = {
            s[len("step:"):] for g in ("subjects", "skills") for p in doc[g].values()
            for c in p["chapters"] for s in [*c["steps"], *c.get("walk", ())]
            if isinstance(s, str) and s.startswith("step:")
        }
        self.assertEqual(set(LIVE["steps"]) - called, set())

    def test_the_games_kept_aside_can_go_back(self):
        self.assertEqual(steps.told(GAMES), [])
        self.assertEqual(set(GAMES["steps"]) & set(LIVE["steps"]), set())
        self.assertEqual({s["kind"] for s in GAMES["steps"].values()}, set(steps.KINDS) - {"story", "read", "page"})
        chapters = {c["id"] for g in ("subjects", "skills") for p in json.loads(
            (kit.ROOT / "remote" / "paths.json").read_text(encoding="utf-8"))[g].values() for c in p["chapters"]}
        self.assertEqual(set(GAMES["chapters"]) - chapters, set())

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

    def test_what_a_reading_asks(self):
        def ask(**kw):
            return said("read", lambda s: s["asks"][0].update(**kw))

        def dumb(step):
            for one in step["asks"]:
                one["before"] = step["asks"][0]["before"]
                one.pop("why", None)
        self.assertIn("is the page that tells", ask(before=0))
        self.assertIn("is the page that tells", ask(before=20))
        self.assertIn("is asked for twice", said("read", dumb))
        self.assertIn("is which answer it is", ask(right=9))
        self.assertIn("2 to 4 answers", ask(answers=["Yes"]))
        self.assertIn("only one of them is the right one", ask(answers=["Yes", "Yes"], right=0))
        self.assertIn("1 to 5 paragraphs", said("read", lambda s: s.update(points=["Keep this."] * 6)))
        self.assertIn("points", said("read", lambda s: s.update(points=["x" * 131])))

    def test_a_story(self):
        question = {"question": "Which of the two?", "answers": ["This", "That"], "right": 0}

        def screens(*those):
            return said("story", lambda s: s.update(screens=list(those)))
        first = {"title": "One thing", "text": "And why."}
        self.assertEqual(screens(first, {"ask": question}, {"yes": "You got it", "no": "It was this", "text": "Why."}), "")
        self.assertEqual(screens(first, {"ask": {**question, "why": "Because."}}), "")
        self.assertIn("2 to 40 screens", screens(first))
        self.assertIn("ends on a question nobody answers", screens(first, {"ask": question}))
        self.assertIn("after a question", screens(first, {"yes": "You got it", "no": "It was this", "text": "Why."}))
        self.assertIn("has both `yes` and `no`", screens(first, {"ask": question}, {"yes": "You got it", "text": "Why."}))
        self.assertIn("stands alone on its screen", screens(first, {"ask": {**question, "why": "Because."}, "title": "And"}))
        self.assertIn("a card stands alone", screens(first, {"card": "thinking-14", "text": "Look."}))
        self.assertIn("shows one thing", screens(first, {"figure": "9", "art": '<svg viewBox="0 0 1 1"></svg>', "text": "Nine."}))
        self.assertIn("goes in `by`", screens(first, {"quote": "So it is."}))
        self.assertIn("film is not", screens(first, {"film": "a.mp4"}))
        self.assertIn("a picture, steps/", screens(first, {"picture": "a.webp", "text": "Look."}))
        self.assertIn("of 100", screens(first, {"title": "Two", "parts": [["This", "9", 9], ["That", "900", 900]]}))

    def test_what_a_chapter_ends_on(self):
        one = {"question": "Which of the two?", "answers": ["This", "That"], "right": 0, "why": "Because."}

        def ends(*asks, chapter="prices"):
            return " ".join(steps.check({"asks": {chapter: list(asks)}}))
        three = [{**one, "question": q} for q in ("One?", "Two?", "Three?")]
        self.assertEqual(ends(*three), "")
        self.assertIn("3 to 30 questions", ends(one))
        self.assertIn("no path has a chapter called that", ends(*three, chapter="nowhere"))
        self.assertIn("why", ends(*three[:2], {k: v for k, v in one.items() if k != "why"}))
        self.assertIn("each is asked once", ends(one, one, one))
        # As many as the page asks at the most, so that a second go has others.
        for chapter, asks in LIVE["asks"].items():
            self.assertGreaterEqual(len(asks), 8, chapter)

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
