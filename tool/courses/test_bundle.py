"""The courses' gate (tool/courses/bundle.py).

    python3 -m unittest discover -s tool/courses -p "test_*.py"
"""
from __future__ import annotations

import copy
import json
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import bundle  # noqa: E402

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
            {"kind": "guess", "after": 1, "q": "How much?", "min": 0, "max": 100, "step": 5, "answer": 45, "unit": "{n}%", "why": "So."},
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
            (1, {"answer": 101}), (1, {"answer": 44}), (1, {"unit": "%"}),
            (2, {"art": "courses/not-there.webp"}), (2, {"shape": 9}),
            (3, {"line": " "}), (5, {"card": "no-such-card"}),
        ]:
            with self.subTest(wrong=wrong):
                bad = copy.deepcopy(doc)
                bad["parts"][0]["lessons"][0]["stops"][i].update(wrong)
                self.assertNotEqual(problems(bad), [])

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


class CopiesTest(unittest.TestCase):
    def test_every_copy_is_current(self):
        self.assertEqual(bundle.main(["--check"]), 0)


if __name__ == "__main__":
    unittest.main()
