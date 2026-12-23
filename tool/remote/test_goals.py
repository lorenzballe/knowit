"""The paths with a goal: the live document passes, and what the app would
leave out is named.

    cd tool/remote && python3 -m unittest -q test_goals
"""
import copy
import json
import unittest
from pathlib import Path

from parts import goals

LIVE = json.loads((Path(__file__).resolve().parents[2] / "remote" / "goals.json").read_text(encoding="utf-8"))


class GoalsTest(unittest.TestCase):
    def said(self, change):
        doc = copy.deepcopy(LIVE)
        change(doc["goals"][0])
        return " ".join(goals.check(doc))

    def test_the_live_document_is_clear(self):
        self.assertEqual(goals.check(LIVE), [])

    def test_what_would_be_left_out(self):
        self.assertIn("not in tool/cards/bank", self.said(lambda g: g["before"].append("no-such-card")))
        self.assertIn("is there twice", self.said(lambda g: g["after"].append(g["before"][0])))
        self.assertIn("2 to 6 steps", self.said(lambda g: g.update(steps=[])))
        self.assertIn("not a subject", self.said(lambda g: g.update(topic="alchemy")))
        self.assertIn("is not a key", self.said(lambda g: g.update(price=3)))
        self.assertIn("an SVG path", self.said(lambda g: g["art"]["paths"].append({"d": "<svg>"})))


if __name__ == "__main__":
    unittest.main()
