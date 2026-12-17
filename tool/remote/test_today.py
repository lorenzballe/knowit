"""Today, played by hand from the server: the checker of remote/today.json
(tool/remote/parts/today.py)."""
from __future__ import annotations

import json
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from parts import today  # noqa: E402
from parts.explore import bank  # noqa: E402


def _cards(n: int) -> list[str]:
    ids = [cid for cid, c in sorted(bank().items()) if not c["disabled"] and not c["place"]]
    return ids[:n]


def _doc(*days) -> dict:
    return {"days": list(days)}


def _day(**over) -> dict:
    day = {"date": "2026-12-24", "cards": [{"dealt": True}] * 5}
    day.update(over)
    return day


class TodayCheckTest(unittest.TestCase):
    def test_nothing_said_is_the_readers_own_day(self):
        self.assertEqual(today.check(None), [])
        self.assertEqual(today.check(_doc()), [])

    def test_the_examples_and_the_source_pass(self):
        for path in sorted((HERE.parent.parent / "remote" / "examples").glob("today-*.json")):
            self.assertEqual(today.check(json.loads(path.read_text())), [], path.name)

    def test_a_day_of_cards_by_id_and_dealt(self):
        a, b = _cards(2)
        doc = _doc(_day(cards=[a, {"id": b, "present": "full"}, {"dealt": True},
                               {"id": "video-eratosthenes", "present": "video"}]))
        self.assertEqual(today.check(doc), [])

    def test_a_card_the_bank_has_not_got(self):
        problems = today.check(_doc(_day(cards=["no-such-card", {"dealt": True}, {"dealt": True}])))
        self.assertTrue(any("not in tool/cards/bank" in p for p in problems), problems)

    def test_a_mode_the_app_does_not_know(self):
        problems = today.check(_doc(_day(cards=[{"dealt": True, "present": "hologram"}] + [{"dealt": True}] * 2)))
        self.assertTrue(any("hologram" in p for p in problems), problems)

    def test_a_day_too_short_or_too_long(self):
        self.assertTrue(today.check(_doc(_day(cards=[{"dealt": True}] * 2))))
        self.assertTrue(today.check(_doc(_day(cards=[{"dealt": True}] * 6))))

    def test_a_card_twice(self):
        (a,) = _cards(1)
        problems = today.check(_doc(_day(cards=[a, a, {"dealt": True}])))
        self.assertTrue(any("twice" in p for p in problems), problems)

    def test_a_video_needs_a_film(self):
        (a,) = _cards(1)
        problems = today.check(_doc(_day(cards=[{"id": a, "present": "video"}, {"dealt": True}, {"dealt": True}])))
        self.assertTrue(any("needs a film" in p for p in problems), problems)
        ok = _doc(_day(cards=[{"id": a, "present": "video", "film": "video-eratosthenes"},
                              {"dealt": True}, {"dealt": True}]))
        self.assertEqual(today.check(ok), [])
        site = _doc(_day(cards=[{"id": a, "present": "video",
                                 "film": {"file": "eratosthenes", "languages": ["en", "it"],
                                          "seconds": 52.7, "ground": "#ffb000"}},
                                {"dealt": True}, {"dealt": True}]))
        self.assertEqual(today.check(site), [])
        missing = _doc(_day(cards=[{"id": a, "present": "video",
                                    "film": {"file": "nowhere", "languages": ["en"], "seconds": 30}},
                                   {"dealt": True}, {"dealt": True}]))
        self.assertTrue(any("nowhere-en.mp4" in p for p in today.check(missing)))

    def test_cover_words(self):
        (a,) = _cards(1)
        good = {"id": a, "present": "full", "cover": {"button": {"en": "Begin", "it": "Via"}}}
        self.assertEqual(today.check(_doc(_day(cards=[good, {"dealt": True}, {"dealt": True}]))), [])
        long = {"id": a, "present": "full", "cover": {"button": {"en": "x" * 40}}}
        self.assertTrue(today.check(_doc(_day(cards=[long, {"dealt": True}, {"dealt": True}]))))
        nolang = {"id": a, "present": "full", "cover": {"title": {"xx": "hi", "en": "hi"}}}
        self.assertTrue(today.check(_doc(_day(cards=[nolang, {"dealt": True}, {"dealt": True}]))))

    def test_audience_and_subjects(self):
        self.assertEqual(today.check(_doc(_day(audience={"languages": ["it"]}, subjects=["history"]))), [])
        self.assertTrue(today.check(_doc(_day(audience={"colour": "blue"}))))
        self.assertTrue(today.check(_doc(_day(subjects=["astrology"]))))

    def test_typos_are_caught_though_the_app_would_pass_them_over(self):
        self.assertTrue(today.check(_doc(_day(card=[]))))
        self.assertTrue(today.check(_doc(_day(cards=[{"dealt": True, "presnt": "full"}] * 3))))
        self.assertTrue(today.check({"day": []}))

    def test_a_date_played_for_everybody_hides_the_ones_after(self):
        problems = today.check(_doc(_day(), _day(audience={"plus": True})))
        self.assertTrue(any("never reached" in p for p in problems), problems)
        self.assertEqual(today.check(_doc(_day(audience={"plus": True}), _day())), [])


if __name__ == "__main__":
    unittest.main()
