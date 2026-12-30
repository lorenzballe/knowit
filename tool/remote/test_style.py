"""The look: what is live and the example pass, and what would leave a screen
unreadable, or change nothing at all, is named.

    cd tool/remote && python3 -m unittest -q test_style
"""
import json
import unittest

import look
from parts import kit, style

LIVE = json.loads((kit.ROOT / "remote" / "style.json").read_text(encoding="utf-8"))
EXAMPLES = sorted((kit.ROOT / "remote" / "examples").glob("style-*.json"))


def said(doc):
    return " ".join(style.check(doc))


class StyleTest(unittest.TestCase):
    def test_nothing_said_what_is_live_and_the_examples_pass(self):
        self.assertEqual(style.check(None), [])
        self.assertEqual(style.check({}), [])
        self.assertEqual(style.check(LIVE), [])
        self.assertTrue(EXAMPLES)
        for path in EXAMPLES:
            self.assertEqual(style.check(json.loads(path.read_text(encoding="utf-8"))), [], path.name)

    def test_a_colour_that_cannot_be_read_is_refused(self):
        self.assertEqual(style.check({"colours": {"dark": {"surface": "#0B0B0E"}}}), [])
        self.assertIn("contrast", said({"colours": {"dark": {"surface": "#8A8A90"}}}))
        self.assertIn("contrast", said({"colours": {"light": {"ink": "#C9C6BD"}}}))
        # On one screen, against what the app's own then is.
        self.assertIn("contrast", said({"screens": {"saved": {"light": {"surface": "#2A2A30"}}}}))
        self.assertEqual(style.check({"screens": {"saved": {"light": {"surface": "#FFFFFF"}}}}), [])

    def test_names_and_colours_are_the_apps(self):
        self.assertIn("'paper' is not a colour of the app", said({"colours": {"light": {"paper": "#FFFFFF"}}}))
        self.assertIn("is a colour", said({"colours": {"light": {"ink": "black"}}}))
        self.assertIn("is not a subject", said({"subjects": {"astrology": {"colour": "#FF00A8"}}}))
        self.assertIn("is not a part of the look", said({"fonts": {}}))

    def test_a_subjects_ink_is_read_on_its_colour(self):
        self.assertEqual(style.check({"subjects": {"art": {"colour": "#FF1FA9"}}}), [])
        self.assertIn("contrast", said({"subjects": {"art": {"colour": "#FFE600", "ink": "#FFFFFF"}}}))
        self.assertIn("not the colour it goes on", said({"subjects": {"art": {"ink": "#FFFFFF"}}}))
        self.assertIn("SVG path data", said({"subjects": {"art": {"mark": "<svg>"}}}))

    def test_only_a_size_something_is_set_at_can_change(self):
        there = look.everywhere()["display"]
        some = max(there)
        self.assertEqual(style.check({"letters": {"display": {look._plain(some): some - 1}}}), [])
        self.assertIn("nothing is set at 999", said({"letters": {"display": {"999": 700}}}))
        self.assertIn("nothing is set at", said({"screens": {"saved": {"gaps": {"77": 70}}}}))

    def test_letters_stay_readable_and_nothing_doubles(self):
        self.assertIn("never set under 12", said({"letters": {"body": {"15": 11}}}))
        self.assertIn("goes from", said({"gaps": {"24": 60}}))
        self.assertIn("0.7 to 1.4", said({"letters": {"body": {"*": 2}}}))
        self.assertIn("never all by a share", said({"margins": {"*": 0.9}}))

    def test_a_page_of_ours_takes_the_place_of_a_page_only(self):
        self.assertEqual(style.check({"screens": {"saved": {"page": "trust-your-eyes"}}}), [])
        self.assertIn("is not one of remote/pages/", said({"screens": {"saved": {"page": "no-such-page"}}}))
        for name in ("paywall", "settings"):
            self.assertIn("nothing takes this screen's place", said({"screens": {name: {"page": "trust-your-eyes"}}}))
        for name in ("today", "sheet share"):
            self.assertIn("only a page that opens over the others", said({"screens": {name: {"page": "trust-your-eyes"}}}))

    def test_the_pace_and_the_screens_names(self):
        self.assertEqual(style.check({"pace": 120}), [])
        self.assertIn("60 to 160", said({"pace": 300}))
        self.assertIn("no screen is called that", said({"screens": {"savde": {}}}))


class LookTest(unittest.TestCase):
    def test_the_screens_are_read_from_the_apps_code(self):
        there = look.screens()
        self.assertGreater(len(there), 100)
        for name in ("today", "explore", "saved", "paywall", "sheet share", "sheet window"):
            self.assertIn(name, there)

    def test_every_page_says_which_screen_it_is(self):
        # Only looked at, from the developer tools.
        self.assertEqual([u for u in look.unnamed() if "points_moment" not in u], [],
                         "open it with AstuteRoute(screen: '…'), or make it a NamedScreen (lib/widgets/dress.dart)")

    def test_what_a_screen_is_set_in(self):
        sizes = look.sizes("saved")
        self.assertIn(24.0, [n for n, _ in sizes["gaps"]])
        self.assertTrue(sizes["display"] and sizes["body"])


if __name__ == "__main__":
    unittest.main()
