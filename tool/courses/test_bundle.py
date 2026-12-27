"""The courses' gate (tool/courses/bundle.py), and how their pictures take
their place (tool/courses/pictures.py).

    python3 -m unittest discover -s tool/courses -p "test_*.py"
"""
from __future__ import annotations

import copy
import json
import re
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE / "art")]

import bundle  # noqa: E402
import pictures  # noqa: E402
import posters  # noqa: E402

FIXTURE = HERE.parent.parent / "test" / "data" / "courses_fixture.json"


def lesson(lid: str, **over) -> dict:
    return {
        "id": lid,
        "title": "Why the coin rang",
        "kind": "read",
        "minutes": 4,
        "paragraphs": ["A first paragraph.", "A second one."],
        "sources": [{"title": "A history of money", "url": "https://example.org/money"}],
        **over,
    }


def course(cid: str = "economics-money", **over) -> dict:
    return {
        "id": cid,
        "subject": "economics",
        "title": "How money works",
        "line": "From barter to banks.",
        "themes": ["economics.money_and_banks"],
        "parts": [{"title": "The basics", "lessons": [lesson(f"{cid}-1"), lesson(f"{cid}-2", kind="listen")]}],
        **over,
    }


def ask(answer: int = 0, options: tuple[str, ...] = ("One", "Two", "Six"), **over) -> dict:
    return {"q": "Which?", "options": list(options), "answer": answer, "why": "So.", **over}


def check(lid: str, asks: int = 4, **over) -> dict:
    """A lesson that only asks about the ones before it, with no sources."""
    stops = [ask(i % 3, kind="ask", after=1) for i in range(asks)]
    out = lesson(lid, title="Check", paragraphs=["Four new cases."], stops=stops, **over)
    if "sources" not in over:
        del out["sources"]
    return out


def problems(doc: dict, name: str | None = None) -> list[str]:
    return bundle.check_course(doc, name or doc.get("id", "x"), bundle.subjects(), bundle.themes())


class CheckTest(unittest.TestCase):
    def test_a_good_course_passes(self):
        self.assertEqual(problems(course()), [])

    def test_a_drawing_has_its_own_gradients_and_nothing_from_outside(self):
        art = '<svg viewBox="0 0 1 1"><rect fill="{}"/></svg>'
        self.assertEqual(bundle.check_art(art.format("url(#g0)"), "art"), [])
        self.assertTrue(bundle.check_art(art.format("url(https://example.org/a.svg)"), "art"))

    def test_the_app_subjects_are_read(self):
        subjects = bundle.subjects()
        self.assertEqual(len(subjects), 20)
        self.assertEqual(subjects[0], "economics")

    def test_what_stands_between_the_paragraphs(self):
        good = [
            {"kind": "ask", "after": 0, "q": "Which?", "options": ["A", "B"], "answer": 1, "why": "B."},
            {"kind": "guess", "after": 1, "q": "How much?", "min": 0, "max": 100, "step": 5, "answer": 25, "unit": "{n}%", "why": "So."},
            {"kind": "art", "after": 1, "art": '<svg viewBox="0 0 1 1"></svg>', "shape": 1.5, "line": "A coin."},
            {"kind": "figure", "after": 2, "big": "45%", "line": "of them."},
            {"kind": "quote", "after": 2, "text": "Money talks.", "by": "Somebody"},
            {"kind": "card", "after": 2, "card": "maths-logarithms-7"},
        ]
        doc = course(cover='<svg viewBox="0 0 1 1"></svg>', color="#3A0CA3")
        doc["parts"][0]["lessons"][0]["stops"] = good
        self.assertEqual(problems(doc), [])
        self.assertEqual(bundle.published(doc)["parts"][0]["lessons"][0]["stops"], good)
        for i, wrong in [
            (0, {"answer": 2}), (0, {"after": 3}), (0, {"colour": "red"}), (0, {"kind": "poll"}),
            (1, {"answer": 101}), (1, {"answer": 44}), (1, {"answer": 45}), (1, {"unit": "%"}),
            (2, {"art": "courses/not-there.webp"}), (2, {"shape": 9}),
            (3, {"line": " "}), (5, {"card": "no-such-card"}),
        ]:
            with self.subTest(wrong=wrong):
                bad = copy.deepcopy(doc)
                bad["parts"][0]["lessons"][0]["stops"][i].update(wrong)
                self.assertNotEqual(problems(bad), [])

    def test_a_number_to_guess_is_not_right_before_it_is_moved(self):
        # The line starts half way, and a tenth of it either side is right.
        for least, most, step, answer, right in [
            (0, 100, 5, 45, True), (0, 100, 5, 40, True), (0, 100, 5, 35, False),
            (0, 40, 1, 17, True), (0, 60, 1, 17, False),
            (0, 20000, 500, 15000, False), (0, 200, 1, 56, False),
            # Half way is no step: it starts on the one above.
            (0, 5, 1, 3, True), (0, 5, 1, 2, False),
        ]:
            with self.subTest(least=least, most=most, answer=answer):
                self.assertEqual(bundle.right_untouched(least, most, step, answer), right)

    def test_a_hook_is_one_short_line(self):
        for hook, good in [
            ("The jar held two.", True), ("x" * bundle.MOST_HOOK, True),
            ("x" * (bundle.MOST_HOOK + 1), False), ("", False), (" The jar.", False),
            ("Two\nlines", False), (3, False),
        ]:
            with self.subTest(hook=hook):
                doc = course()
                doc["parts"][0]["lessons"][1]["hook"] = hook
                self.assertEqual(problems(doc) == [], good)
        doc["parts"][0]["lessons"][1]["hook"] = "The jar held two."
        first, second = bundle.published(doc)["parts"][0]["lessons"]
        self.assertNotIn("hook", first)
        self.assertEqual(second["hook"], "The jar held two.")

    def test_a_check_leaves_the_sources_to_the_lessons_before_it(self):
        doc = course()
        lessons = doc["parts"][0]["lessons"]
        lessons.append(check("economics-money-check"))
        self.assertEqual(problems(doc), [])
        # The app reads a list, whatever the build.
        self.assertEqual(bundle.published(doc)["parts"][0]["lessons"][2]["sources"], [])
        # Its own, when what it asks is new.
        new = [{"title": "A history of money"}]
        lessons[2] = check("economics-money-check", sources=new)
        self.assertEqual(problems(doc), [])
        self.assertEqual(bundle.published(doc)["parts"][0]["lessons"][2]["sources"], new)

    def test_only_a_check_goes_without_sources(self):
        two = check("economics-money-check")
        two["paragraphs"] = ["Four new cases.", "And something the lessons never said."]
        for name, wrong in {
            "two paragraphs": two,
            "one question": check("economics-money-check", asks=1),
            "an empty list": check("economics-money-check", sources=[]),
        }.items():
            with self.subTest(name):
                doc = course()
                doc["parts"][0]["lessons"].append(wrong)
                self.assertTrue(any("sources" in p for p in problems(doc)), problems(doc))
        # With nothing before it, nobody has sourced anything.
        doc = course()
        doc["parts"][0]["lessons"].insert(0, check("economics-money-check"))
        self.assertTrue(any("lesson 1: sources" in p for p in problems(doc)), problems(doc))

    def test_what_is_wrong_is_named(self):
        cases = {
            "subject": course(subject="astrology"),
            "file's name": course(),
            "unknown key 'titel'": course(titel="x"),
            "not a theme": course(themes=["economics.nope"]),
            "parts": course(parts=[]),
        }
        for want, doc in cases.items():
            name = "other" if want == "file's name" else doc["id"]
            got = "\n".join(problems(doc, name))
            self.assertIn(want, got, want)

    def test_a_lesson_is_whole(self):
        for over, want in [
            ({"kind": "video"}, "kind"),
            ({"minutes": 0}, "minutes"),
            ({"minutes": True}, "minutes"),
            ({"paragraphs": []}, "paragraphs"),
            ({"paragraphs": ["ok", " "]}, "paragraphs"),
            ({"sources": []}, "sources"),
            ({"sources": [{"title": "x", "url": "http://plain"}]}, "https"),
            ({"id": "Bad Id"}, "id"),
        ]:
            doc = course()
            doc["parts"][0]["lessons"][0].update(over)
            self.assertTrue(any(want in p for p in problems(doc)), (over, problems(doc)))

    def test_stand_in_words_and_long_lessons_are_refused(self):
        doc = course()
        doc["parts"][0]["lessons"][0]["paragraphs"] = ["This is a sample lesson. The real text will be written later."]
        self.assertTrue(any("stand-in" in p for p in problems(doc)))
        doc = course()
        doc["parts"][0]["lessons"][0]["paragraphs"] = [("Words. " * 2000).strip()]
        self.assertTrue(any("split it" in p for p in problems(doc)))

    def test_the_test_fixture_is_a_good_bundle(self):
        doc = json.loads(FIXTURE.read_text(encoding="utf-8"))
        for c in doc["courses"]:
            self.assertEqual(problems(c), [], c["id"])
        self.assertEqual(bundle.build(doc["courses"])["hash"], doc["hash"])


class LoadTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.was = bundle.SOURCES
        bundle.SOURCES = Path(self.dir.name)

    def tearDown(self):
        bundle.SOURCES = self.was
        self.dir.cleanup()

    def write(self, doc: dict, name: str | None = None) -> None:
        (bundle.SOURCES / f"{name or doc['id']}.json").write_text(json.dumps(doc), encoding="utf-8")

    def test_courses_in_the_subjects_order_drafts_left_out(self):
        self.write(course("history-rome", subject="history", themes=[]))
        self.write(course("economics-money"))
        self.write(course("economics-crises", order=-1, themes=[]))
        self.write(course("science-draft", subject="science", draft=True, themes=[]))
        courses, probs = bundle.load()
        self.assertEqual(probs, [])
        self.assertEqual([c["id"] for c in courses], ["economics-crises", "economics-money", "history-rome"])
        self.assertNotIn("draft", courses[0])
        self.assertNotIn("order", courses[0])

    def test_a_lesson_id_belongs_to_one_course(self):
        a = course("economics-money")
        b = copy.deepcopy(course("economics-crises", themes=[]))
        b["parts"][0]["lessons"][0]["id"] = "economics-money-1"
        self.write(a)
        self.write(b)
        _, probs = bundle.load()
        self.assertTrue(any("already" in p for p in probs), probs)

    def asking(self, cid: str, asks: list[dict], **over) -> dict:
        """A course whose first lesson asks [asks]."""
        doc = course(cid, **over)
        doc["parts"][0]["lessons"][0]["stops"] = [{**a, "kind": "ask", "after": 1} for a in asks]
        return doc

    def test_the_right_answer_is_not_told_by_its_place(self):
        # Four of eight in the first place is as far as it goes.
        self.write(self.asking("economics-money", [ask(0)] * 4 + [ask(1)] * 2 + [ask(2)] * 2))
        self.assertEqual(bundle.load()[1], [])
        # A question half way counts with the others, whichever course asks it.
        more = course("economics-crises", themes=[])
        more["parts"][0]["lessons"][0]["ask"] = ask(0, after=1)
        self.write(more)
        _, probs = bundle.load()
        self.assertEqual(len(probs), 1, probs)
        self.assertIn("option 1 in 5 of 9", probs[0])
        # A course not yet published says nothing of those that are.
        self.write({**more, "draft": True})
        self.assertEqual(bundle.load()[1], [])

    def test_the_right_answer_is_not_told_by_its_length(self):
        def set_of(longest: int, as_long: int = 0) -> list[dict]:
            return [
                ask(i % 3, tuple("Longer" if i < longest and j == i % 3 or i < longest + as_long and i >= longest else "Short" for j in range(3)))
                for i in range(8)
            ]

        self.write(self.asking("economics-money", set_of(4)))
        self.assertEqual(bundle.load()[1], [])
        # As long as another is not the longest.
        self.write(self.asking("economics-money", set_of(4, as_long=4)))
        self.assertEqual(bundle.load()[1], [])
        self.write(self.asking("economics-money", set_of(5)))
        _, probs = bundle.load()
        self.assertEqual(len(probs), 1, probs)
        self.assertIn("the longest in 5 of 8", probs[0])

    def test_a_few_questions_say_nothing_of_a_habit(self):
        self.write(self.asking("economics-money", [ask(1)] * (bundle.LEAST_ASKS - 1)))
        self.assertEqual(bundle.load()[1], [])

    def test_no_course_is_an_empty_document(self):
        courses, probs = bundle.load()
        self.assertEqual((courses, probs), ([], []))
        doc = bundle.build(courses)
        self.assertEqual(doc["courses"], [])
        self.assertEqual(len(doc["hash"]), 16)

    def test_the_same_courses_are_the_same_document(self):
        self.assertEqual(bundle.build([bundle.published(course())])["hash"], bundle.build([bundle.published(course())])["hash"])
        other = course()
        other["title"] = "Money"
        self.assertNotEqual(bundle.build([bundle.published(course())])["hash"], bundle.build([bundle.published(other)])["hash"])


def webp(wide: int, high: int, weight: int = 0) -> bytes:
    """The first bytes of a WebP of that size, and as many more as [weight]."""
    head = b"RIFF" + (22).to_bytes(4, "little") + b"WEBPVP8X" + (10).to_bytes(4, "little") + b"\0\0\0\0"
    return head + (wide - 1).to_bytes(3, "little") + (high - 1).to_bytes(3, "little") + b"\0" * weight


class PicturesTest(unittest.TestCase):
    """The courses' pictures: named by their own bytes, whole and of a size."""

    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.addCleanup(self.dir.cleanup)
        self.drawn = Path(self.dir.name) / "drawn"
        self.drawn.mkdir()
        kept = bundle.PICTURES
        bundle.PICTURES = Path(self.dir.name) / "web"
        self.addCleanup(setattr, bundle, "PICTURES", kept)

    def draw(self, name: str, wide: int, high: int, weight: int = 0) -> Path:
        path = self.drawn / f"{name}.webp"
        path.write_bytes(webp(wide, high, weight))
        return path

    def test_its_size_is_read_from_its_bytes(self):
        self.assertEqual(bundle.webp_size(webp(936, 1032)), (936, 1032))
        self.assertIsNone(bundle.webp_size(b"\x89PNG" + b"\0" * 40))
        # The three ways a WebP is written: the ones the site has.
        for path in sorted((bundle.ROOT / "web" / "cards" / "courses").glob("*.webp"))[:3]:
            wide, high = bundle.webp_size(path.read_bytes())
            self.assertGreaterEqual(wide, bundle.LEAST_ACROSS, path.name)
            self.assertGreater(high, 0)

    def test_every_picture_takes_its_own_place(self):
        found = {}
        for name, size in {
            "economics-money-front": (1000, 1500), "economics-money-head": (1170, 1200),
            "economics-money-1": (936, 1032), "economics-money-1-stop": (958, 854),
        }.items():
            found[name] = self.draw(name, *size)
        doc = course()
        doc["cover"], doc["flat"], doc["color"] = '<svg viewBox="0 0 240 240"></svg>', True, "#0A8A50"
        doc["parts"][0]["lessons"][0]["stops"] = [
            {"kind": "figure", "after": 1, "big": "7", "line": "Seven."},
            {"kind": "art", "after": 1, "art": "<svg ></svg>", "line": "What it shows."},
        ]
        told, took = pictures.place(doc, found)
        self.assertEqual(sorted(took), sorted(found))
        self.assertRegex(told["front"], r"^courses/covers/economics-money-front-[0-9a-f]{8}\.webp$")
        self.assertRegex(told["head"], r"^courses/covers/economics-money-head-[0-9a-f]{8}\.webp$")
        # The covers before the drawing they stand for, whatever stood there.
        keys = list(told)
        self.assertLess(keys.index("head"), keys.index("cover"))
        first, second = told["parts"][0]["lessons"]
        self.assertRegex(first["art"], r"^courses/economics-money-1-[0-9a-f]{8}\.webp$")
        self.assertNotIn("art", second)
        between = first["stops"][1]
        self.assertRegex(between["art"], r"^courses/economics-money-1-stop-[0-9a-f]{8}\.webp$")
        self.assertEqual((between["shape"], between["line"]), (1.1218, "What it shows."))
        self.assertEqual(problems(told), [])
        # Drawn again and no other: the same names. Changed: another name.
        again, _ = pictures.place(copy.deepcopy(told), found)
        self.assertEqual(again, told)
        self.draw("economics-money-1", 936, 1032, weight=9)
        moved, _ = pictures.place(copy.deepcopy(told), found)
        self.assertNotEqual(moved["parts"][0]["lessons"][0]["art"], first["art"])
        self.assertEqual(moved["front"], told["front"])

    def test_what_is_wrong_with_a_picture_is_named(self):
        def scene(art: str) -> list[str]:
            doc = course()
            doc["parts"][0]["lessons"][0]["art"] = art
            return problems(doc)

        good = pictures.put(self.draw("a", 936, 1032), "a")
        self.assertEqual(scene(good), [])
        self.assertIn("is not there", scene("courses/b-00000000.webp")[0])
        self.assertIn("first 8", scene("courses/a.webp")[0])
        (bundle.PICTURES / good).write_bytes(webp(936, 1032, 5))
        self.assertIn("not the picture it is named after", scene(good)[0])
        for wide, high, weight, said in (
            (936, 936, 0, "its width to its height"),
            (468, 516, 0, "pixels across"),
            (936, 1032, bundle.MOST_PICTURE, "larger than"),
        ):
            with self.subTest(said):
                self.assertIn(said, scene(pictures.put(self.draw("a", wide, high, weight), "a"))[0])

    def test_a_cover_is_a_picture_of_its_own_shape(self):
        front = pictures.put(self.draw("f", 1000, 1500), "f", "courses/covers")
        head = pictures.put(self.draw("h", 1170, 1200), "h", "courses/covers")
        self.assertEqual(problems(course(front=front, head=head)), [])
        self.assertIn("its width to its height", problems(course(front=head, head=head))[0])
        self.assertTrue(problems(course(front="<svg ></svg>")))

    def test_what_stands_between_the_paragraphs_keeps_its_shape(self):
        ref = pictures.put(self.draw("s", 958, 854), "s")
        doc = course()
        doc["parts"][0]["lessons"][0]["stops"] = [{"kind": "art", "after": 1, "art": ref, "shape": 1.1218}]
        self.assertEqual(problems(doc), [])
        doc["parts"][0]["lessons"][0]["stops"][0]["shape"] = 1.4
        self.assertTrue(problems(doc))


class PublishedTest(unittest.TestCase):
    """The courses themselves: every one printed, and nothing left over."""

    def test_every_course_and_lesson_has_its_picture(self):
        for path in sorted(bundle.SOURCES.glob("*.json")):
            doc = json.loads(path.read_text(encoding="utf-8"))
            with self.subTest(doc["id"]):
                self.assertTrue(doc.get("front") and doc.get("head"))
                for part in doc["parts"]:
                    for one in part["lessons"]:
                        self.assertRegex(one.get("art", ""), bundle.PICTURE, one["id"])

    def test_the_objects_of_the_covers_are_the_ones_drawn(self):
        # What a build that prints no pictures shows on its books.
        for course_id, make in posters.COVERS.items():
            with self.subTest(course_id):
                doc = json.loads((bundle.SOURCES / f"{course_id}.json").read_text(encoding="utf-8"))
                self.assertEqual(doc["cover"], posters.drawn(course_id, make))
                self.assertEqual(doc["color"], posters.COLOURS[course_id])

    def test_the_thousand_people_are_the_lesson_s_own(self):
        # maths-read-numbers-baserate: of a thousand, one ill and told so, and
        # fifty told yes who are not. The drawing counts them itself and will
        # not be drawn otherwise (lessons.js); here, that its lesson still says so.
        doc = json.loads((bundle.SOURCES / "maths-read-numbers.json").read_text(encoding="utf-8"))
        one = next(o for p in doc["parts"] for o in p["lessons"] if o["id"].endswith("-baserate"))
        said = " ".join(one["paragraphs"])
        self.assertRegex(said, r"(?i)one person in a thousand")
        self.assertRegex(said, r"(?i)5 healthy people in every 100")
        drawn = (HERE / "art" / "covers" / "lessons.js").read_text(encoding="utf-8")
        self.assertIn("yes.size !== 50", drawn)


class CopiesTest(unittest.TestCase):
    def test_every_copy_is_current(self):
        self.assertEqual(bundle.main(["--check"]), 0)


if __name__ == "__main__":
    unittest.main()
