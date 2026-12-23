"""The checks for the top slot (the `slot` of the three section,
docs/explore/daily.md): the example passes, and every way of saying
something the app would pass over is refused."""
from __future__ import annotations

import json
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))

from parts import explore  # noqa: E402
from parts.explore_blocks import bets, slot  # noqa: E402

QUIZ = ["nature-adaptation-2", "nature-animal-minds-3", "nature-ancient-trees-8"]


def check(slot_doc) -> list[str]:
    return bets.BLOCKS["three"]({"id": "three", "block": "three", "slot": slot_doc})


def pick(**fields) -> list[str]:
    return check({"picks": [fields]})


class TheSlot(unittest.TestCase):
    def test_the_example_passes(self):
        doc = json.loads((ROOT / "remote" / "examples" / "explore-slot.json").read_text(encoding="utf-8"))
        self.assertEqual(explore.check(doc), [])

    def test_a_plain_pick_passes(self):
        self.assertEqual(pick(subject="nature", date="2026-12-24", ids=QUIZ), [])
        self.assertEqual(pick(subject=["nature", "space"], weekdays=[6, 7], format="story", count=1), [])
        self.assertEqual(pick(subject="all", format="quiz", filter={"kinds": ["trueOrFalse"]}, count=4), [])
        self.assertEqual(pick(subject="nature", format="card", cards=[{"id": QUIZ[0], "opens": "story"}]), [])
        self.assertEqual(pick(subject="history", format="video", ids=["video-eratosthenes"], height="hero"), [])
        self.assertEqual(pick(subject="nature", format="link", ids=[QUIZ[0]], link={"subject": "space"}), [])

    def test_unknown_values_are_refused(self):
        for problems in (
            pick(subject="nature", format="hologram"),
            pick(subject="nature", height="giant"),
            pick(subject="nature", opens="teleport"),
            pick(subject="nature", cards=[{"id": QUIZ[0], "opens": "teleport"}]),
            pick(subject="nowhere"),
            pick(subject="nature", date="24/12/2026"),
            pick(subject="nature", date="2026-02-30"),
            pick(subject="nature", weekdays=[0]),
            pick(subject="nature", count=9),
            pick(subject="nature", colour="red"),
            pick(subject="nature", filter={"kinds": ["poem"]}),
            pick(subject="nature", until="2026-13-01"),
            check({"height": "giant"}),
            check({"picks": {}}),
            check({"shape": 1}),
        ):
            self.assertTrue(problems)

    def test_cards_must_be_the_pages_and_playable(self):
        art = next(cid for cid, (s, c) in slot.cards().items() if s == "art" and bets.daily_kind(c) and not c.get("disabled"))
        self.assertTrue(any("never shown on nature" in p for p in pick(subject="nature", ids=[art])))
        self.assertTrue(any("no card" in p for p in pick(subject="nature", ids=["nature-nope"])))
        read = next(cid for cid, (s, c) in slot.cards().items()
                    if s == "nature" and bets.daily_kind(c) is None and not c.get("disabled"))
        self.assertTrue(any("not one a quiz plays" in p for p in pick(subject="nature", ids=[read])))
        self.assertEqual(pick(subject="nature", format="card", ids=[read]), [])
        self.assertTrue(pick(subject="nature", format="video", ids=[QUIZ[0]]))
        self.assertTrue(pick(subject="nature", format="video", ids=["video-eratosthenes"]))
        self.assertTrue(pick(subject="nature", ids=[QUIZ[0], QUIZ[0]]))

    def test_links(self):
        self.assertTrue(pick(subject="nature", format="link", ids=[QUIZ[0]]))
        self.assertTrue(pick(subject="nature", format="link", ids=[QUIZ[0]], link={"planet": "x"}))
        self.assertTrue(pick(subject="nature", format="link", ids=[QUIZ[0]], link={"book": "no-such-book"}))
        self.assertTrue(pick(subject="nature", ids=QUIZ, link={"subject": "space"}))
        self.assertEqual(pick(subject="nature", ids=QUIZ, opens="link", link={"subject": "space"}), [])

    def test_words(self):
        self.assertEqual(check({"title": {"en": "Winter"}, "line": "Picked by us."}), [])
        self.assertTrue(check({"title": {"xx": "Winter"}}))
        self.assertTrue(pick(subject="nature", button=""))


if __name__ == "__main__":
    unittest.main()
