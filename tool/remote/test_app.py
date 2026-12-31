"""The app part's checker: the update gate, the switches, the numbers and the
experiments, each held to what the app can read, item by item — and the
store links the gate sends readers to, held to the site's."""
from __future__ import annotations

import json
import re
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))

import check  # noqa: E402
from parts import app  # noqa: E402


def problems(doc) -> list[str]:
    return app.check(doc)


class GateTest(unittest.TestCase):
    def test_the_brief_s_three_gates_pass(self):
        self.assertEqual(problems({"gate": {"minBuild": {"ios": 7, "android": 7}, "blocked": [5, 6]}}), [])
        self.assertEqual(problems({"gate": {"suggestBuild": {"ios": 8}}}), [])
        self.assertEqual(problems({"gate": {"pause": {"on": True, "audience": {"platforms": ["android"]}}}}), [])
        self.assertEqual(problems({"gate": None}), [])
        self.assertEqual(problems({"gate": {
            "minBuild": {"ios": 7}, "suggestBuild": {"ios": 9}, "blocked": {"android": [3]},
            "pause": {"on": False},
            "message": {"hard": {"it": "Serve la versione nuova.", "en": "The new version is needed."},
                        "pause": {"en": "Back within the hour."}},
        }}), [])

    def test_a_build_is_a_whole_number_for_a_store(self):
        said = problems({"gate": {"minBuild": {"web": 3, "ios": 0, "android": "7"}}})
        self.assertTrue(any("gate.minBuild.web" in p and "store" in p for p in said), said)
        self.assertTrue(any("gate.minBuild.ios" in p for p in said), said)
        self.assertTrue(any("gate.minBuild.android" in p for p in said), said)
        self.assertTrue(problems({"gate": {"minBuild": 7}}))

    def test_a_suggestion_below_the_floor_would_never_be_seen(self):
        said = problems({"gate": {"minBuild": {"ios": 8}, "suggestBuild": {"ios": 8}}})
        self.assertEqual(len(said), 1)
        self.assertIn("gate.suggestBuild.ios", said[0])

    def test_blocked_builds(self):
        self.assertTrue(problems({"gate": {"blocked": [5, 5]}}))
        self.assertTrue(problems({"gate": {"blocked": []}}))
        self.assertTrue(problems({"gate": {"blocked": [0, "6"]}}))
        self.assertTrue(problems({"gate": {"blocked": {"web": [4]}}}))
        self.assertEqual(problems({"gate": {"blocked": {"ios": [4, 5], "android": [2]}}}), [])

    def test_a_pause_says_whether_it_is_on(self):
        self.assertTrue(problems({"gate": {"pause": {"audience": {}}}}))
        self.assertTrue(problems({"gate": {"pause": {"on": "yes"}}}))
        self.assertTrue(problems({"gate": {"pause": {"on": True, "until": "2026-10-20"}}}))
        self.assertTrue(problems({"gate": {"pause": {"on": True, "audience": {"country": "IT"}}}}))

    def test_messages_by_screen_and_language(self):
        self.assertTrue(problems({"gate": {"message": {"update": {"en": "x"}}}}))
        self.assertTrue(problems({"gate": {"message": {"pause": {"xx": "x"}}}}))
        self.assertTrue(problems({"gate": {"message": {"pause": {"en": " "}}}}))
        self.assertTrue(problems({"gate": {"message": {"pause": {"en": "x" * 301}}}}))
        self.assertTrue(problems({"gate": {"message": {"pause": {"en": "Back at {time}"}}}}))

    def test_what_the_window_says_of_a_new_version(self):
        line = {"title": {"en": "New widgets"}, "line": {"en": "Your day on the Home Screen.", "it": "La tua giornata."}}
        good = {
            "suggestBuild": {"ios": 9}, "again": 5, "times": 2,
            "title": {"soft": {"en": "Astute 1.1 is here"}},
            "news": [line, {"title": {"en": "Questions that settle later"}}],
            "picture": "https://astutetheapp.com/remote/pictures/paths-lessons.webp",
        }
        self.assertEqual(problems({"gate": good}), [])
        self.assertTrue(problems({"gate": {**good, "news": [line] * 4}}), "a fourth line has no room")
        self.assertTrue(problems({"gate": {**good, "news": [{"line": {"en": "x"}}]}}), "a line needs its strong words")
        self.assertTrue(problems({"gate": {**good, "news": [{"title": {"it": "Solo in italiano"}}]}}), "and English")
        self.assertTrue(problems({"gate": {**good, "news": [{"title": {"en": "x" * 61}}]}}))
        self.assertTrue(problems({"gate": {**good, "title": {"soft": {"en": "x" * 61}}}}))
        self.assertTrue(problems({"gate": {**good, "again": 0}}))
        self.assertTrue(problems({"gate": {**good, "times": "2"}}))
        self.assertTrue(problems({"gate": {**good, "picture": "https://example.com/one.jpg"}}), "our own site only")

    def test_unknown_keys_are_named(self):
        said = problems({"gate": {"minimum": {"ios": 3}}, "switches": {}})
        self.assertTrue(any("'minimum'" in p for p in said), said)
        self.assertTrue(any("'switches'" in p for p in said), said)


class FlagsTest(unittest.TestCase):
    def test_a_switch_is_a_bool_or_on_with_an_audience(self):
        self.assertEqual(problems({"flags": {"review.ask": False}}), [])
        self.assertEqual(problems({"flags": {"push.ask": {"on": False, "audience": {"maxBuild": 9, "rollout": 50}}}}), [])

    def test_only_the_app_s_own_switches(self):
        said = problems({"flags": {"push.asks": False}})
        self.assertEqual(len(said), 1)
        self.assertIn("flags.push.asks", said[0])
        self.assertIn("review.ask", said[0], "it lists the ones there are")

    def test_on_is_a_bool_and_the_audience_is_read(self):
        self.assertTrue(problems({"flags": {"place.ask": {"on": 1}}}))
        self.assertTrue(problems({"flags": {"place.ask": {"on": True, "when": 1}}}))
        self.assertTrue(problems({"flags": {"place.ask": "off"}}))
        self.assertTrue(problems({"flags": {"place.ask": {"on": True, "audience": {"languages": ["xx"]}}}}))


class TunablesTest(unittest.TestCase):
    def test_numbers_in_range(self):
        self.assertEqual(problems({"tunables": {"push.askGapDays": 5, "review.streakDays": 14}}), [])
        for bad in (0, 31, 2.5, "3", True, None):
            with self.subTest(bad=bad):
                self.assertTrue(problems({"tunables": {"push.askGapDays": bad}}))

    def test_the_second_place_day_comes_after_the_first(self):
        self.assertEqual(problems({"tunables": {"place.firstAskDay": 3, "place.lastAskDay": 9}}), [])
        self.assertTrue(problems({"tunables": {"place.lastAskDay": 2}}), "not after the build's 2")
        self.assertTrue(problems({"tunables": {"place.firstAskDay": 7}}), "not before the build's 7")
        self.assertTrue(problems({"tunables": {"place.firstAskDay": 9, "place.lastAskDay": 8}}))

    def test_the_reminder_times_stay_in_their_parts_of_the_day(self):
        self.assertEqual(problems({"tunables": {"push.times": ["07:45", "13:00", "21:30"]}}), [])
        for bad in (["08:30", "12:30"], ["08:30", "12:30", "16:00"], ["12:00", "12:30", "19:00"],
                    ["8:30", "12:30", "19:00"], ["08:30", "12:30", "24:00"], "08:30"):
            with self.subTest(bad=bad):
                self.assertTrue(problems({"tunables": {"push.times": bad}}))

    def test_only_the_app_s_own_numbers(self):
        self.assertTrue(problems({"tunables": {"push.askGap": 3}}))


class ExperimentsTest(unittest.TestCase):
    def test_a_well_formed_experiment(self):
        self.assertEqual(problems({"experiments": {"push.firstAsk": {
            "variants": ["cameBack", "firstDay"], "weights": [1, 1], "audience": {"rollout": 20},
        }}}), [])
        self.assertEqual(problems({"experiments": {"push.firstAsk": {"variants": ["firstDay"]}}}), [])

    def test_what_makes_one_ill_formed(self):
        for bad in (
            {"variants": ["cameBack", "secondDay"]},
            {"variants": []},
            {"variants": ["firstDay", "firstDay"]},
            {"variants": ["cameBack", "firstDay"], "weights": [1]},
            {"variants": ["cameBack", "firstDay"], "weights": [0, 0]},
            {"variants": ["cameBack", "firstDay"], "weights": [1, -1]},
            {"variants": ["cameBack", "firstDay"], "split": [1, 1]},
            {"variants": ["cameBack"], "audience": {"rollout": 120}},
            ["cameBack", "firstDay"],
        ):
            with self.subTest(bad=bad):
                self.assertTrue(problems({"experiments": {"push.firstAsk": bad}}))
        self.assertTrue(problems({"experiments": {"paywall.copy": {"variants": ["a"]}}}))


class AudienceTest(unittest.TestCase):
    def test_every_key_holds_what_it_asks_for(self):
        good = {
            "platforms": ["ios"], "minBuild": 3, "maxBuild": 9, "languages": ["it", "en"],
            "plus": False, "minDays": 1, "maxDays": 30, "from": "2026-10-20", "until": "2026-11-01",
            "weekdays": [6, 7], "hours": [22, 3], "rollout": 12.5, "salt": "autumn",
            "all": [{"plus": True}], "any": [{"minDays": 7}, {"platforms": ["web"]}], "not": {"languages": ["ru"]},
        }
        self.assertEqual(app.check_audience(good, "a"), [])
        for key, bad in (
            ("platforms", ["iphone"]), ("minBuild", -1), ("languages", ["english"]), ("plus", "yes"),
            ("from", "20/10/2026"), ("until", "2026-02-30"), ("weekdays", [0]), ("hours", [9, 9]),
            ("hours", [9]), ("rollout", 101), ("salt", ""), ("all", []), ("not", [{}]), ("country", "IT"),
        ):
            with self.subTest(key=key, bad=bad):
                self.assertTrue(app.check_audience({key: bad}, "a"))

    def test_how_far_the_reader_is(self):
        good = {"gift": True, "lapsed": False, "doneToday": True, "freeLeft": [1, 3], "doneDays": 7, "streak": [3, 30], "read": 100}
        self.assertEqual(app.check_audience(good, "a"), [])
        for key, bad in (("gift", 1), ("lapsed", "yes"), ("doneToday", None), ("freeLeft", [3, 1]), ("freeLeft", 200),
                         ("doneDays", 31), ("streak", -1), ("read", "100"), ("read", [1, 2, 3])):
            with self.subTest(key=key, bad=bad):
                self.assertTrue(app.check_audience({key: bad}, "a"))

    def test_a_rule_nobody_is_in(self):
        self.assertTrue(app.check_audience({"minBuild": 9, "maxBuild": 3}, "a"))
        self.assertTrue(app.check_audience({"from": "2026-11-02", "until": "2026-11-01"}, "a"))
        self.assertTrue(app.check_audience({"joinedFrom": "2027-01-10", "joinedBefore": "2027-01-10"}, "a"))

    def test_when_the_reader_joined(self):
        self.assertEqual(app.check_audience({"joinedFrom": "2026-12-01", "joinedBefore": "2027-01-10"}, "a"), [])
        self.assertTrue(app.check_audience({"joinedBefore": 20270110}, "a"))

    def test_what_a_build_has(self):
        self.assertEqual(app.check_audience({"has": ["lessons"]}, "a"), [])
        for bad in ([], ["not yet made"], "lessons", ["lessons", 3]):
            with self.subTest(bad=bad):
                self.assertTrue(app.check_audience({"has": bad}, "a"))

    def test_a_window_s_picture_is_on_the_site(self):
        ours = "https://astutetheapp.com/remote/pictures/"
        self.assertEqual(app.our_picture(ours + "paths-lessons.webp", "p"), [])
        for bad in (ours + "not-there.webp", ours + "../config.json", "https://example.com/a.webp",
                    "http://astutetheapp.com/remote/pictures/paths-lessons.webp", 3,
                    # The document itself is there, but no window waits for it.
                    "https://astutetheapp.com/remote/config.json"):
            with self.subTest(bad=bad):
                self.assertTrue(app.our_picture(bad, "p"))

    def test_nested_rules_are_read_too(self):
        said = app.check_audience({"any": [{"plus": True}, {"stars": 5}]}, "x")
        self.assertEqual(len(said), 1)
        self.assertIn("x.any[1]", said[0])


class KnobsTest(unittest.TestCase):
    def test_the_list_is_well_formed(self):
        spec = app.knobs()
        self.assertEqual(set(spec), {"flags", "tunables", "experiments"})
        # A sanity bound on how many knobs the app reads, not a budget: it
        # grows as features land behind their own switches.
        self.assertTrue(8 <= sum(len(v) for v in spec.values()) <= 800)
        for name, flag in spec["flags"].items():
            self.assertIsInstance(flag["default"], bool, name)
        for name, t in spec["tunables"].items():
            if t["type"] == "count":
                self.assertTrue(t["min"] <= t["default"] <= t["max"], name)
            elif t["type"] == "names":
                self.assertIsNone(app._names_problem(t["default"], t), name)
            elif t["type"] == "parts":
                self.assertIsNone(app._parts_problem(t["default"], t), name)
                # What is written is what says something: a list of every
                # part only when the build's own leaves some out.
                self.assertNotEqual(t.get("of"), t["default"], name)
                self.assertTrue(set(t.get("always", [])) <= set(t.get("of", t["default"])), name)
            elif t["type"] == "cards":
                self.assertIsNone(app._cards_problem(t["default"]), name)
            else:
                self.assertEqual(t["type"], "times")
                self.assertIsNone(app._times_problem(t["default"], t), name)
            if "after" in t:
                self.assertIn(t["after"], spec["tunables"])
        for name, e in spec["experiments"].items():
            self.assertIn(e["default"], e["variants"], name)
        # The defaults, written as a document, are a document that passes.
        doc = {
            "flags": {k: v["default"] for k, v in spec["flags"].items()},
            "tunables": {k: v["default"] for k, v in spec["tunables"].items()},
            "experiments": {k: {"variants": v["variants"]} for k, v in spec["experiments"].items()},
        }
        self.assertEqual(problems(doc), [])

    def test_names_are_a_list_of_those_there_are(self):
        for good in ([], ["poll"], ["poll", "diagram"]):
            self.assertEqual(problems({"tunables": {"firstDays.formats": good}}), [])
        for bad in ("poll", ["poll", 3], ["pool"], ["poll", "poll"]):
            with self.subTest(bad=bad):
                self.assertTrue(problems({"tunables": {"firstDays.formats": bad}}))

    def test_parts_are_a_screen_s_own_in_any_order(self):
        """A list of a screen's parts (RemoteParts): any order, some left
        out, never a stranger, a double, an empty list or a list without the
        part the screen cannot do without."""
        spec = {"type": "parts", "default": ["head", "list", "foot"], "always": ["foot"]}
        for good in (["head", "list", "foot"], ["foot", "head"], ["foot"]):
            with self.subTest(good=good):
                self.assertIsNone(app._parts_problem(good, spec))
        for bad, why in (
            ([], "leave the key out"),
            ("foot", "leave the key out"),
            (["foot", 3], "leave the key out"),
            (["foot", "fot"], "not one of"),
            (["foot", "head", "foot"], "twice"),
            (["head", "list"], "cannot do without"),
        ):
            with self.subTest(bad=bad):
                said = app._parts_problem(bad, spec)
                self.assertIsNotNone(said)
                self.assertIn(why, said)
        # More parts than the build shows, and parts that may come back.
        self.assertIsNone(app._parts_problem(["b"], {"default": ["a"], "of": ["a", "b"]}))
        self.assertIsNone(app._parts_problem(["a", "b", "a"], {"default": ["a", "b"], "repeats": True}))

    def test_cards_are_a_list_of_ids(self):
        for good in ([], ["philosophy-zeno-4"]):
            self.assertEqual(problems({"tunables": {"explore.posterOff": good}}), [])
        for bad in ("philosophy-zeno-4", ["philosophy-zeno-4", 3], ["Zeno 4"], ["art-1", "art-1"]):
            with self.subTest(bad=bad):
                self.assertTrue(problems({"tunables": {"explore.posterOff": bad}}))

    def test_the_docs_list_every_knob(self):
        docs = (ROOT / "docs" / "REMOTE.md").read_text(encoding="utf-8")
        for kind, names in app.knobs().items():
            for name in names:
                with self.subTest(name=name):
                    self.assertTrue(f"`{name}`" in docs, f"docs/REMOTE.md says nothing of the {kind[:-1]} {name}")

    def test_the_sources_as_they_are_pass(self):
        parts, said = check.load_and_check()
        self.assertEqual([p for p in said if p.startswith("app:")], [])
        self.assertIn("experiments", parts["app"])


class ServerKnobsTest(unittest.TestCase):
    """The server's own knobs (functions/src/knobs.ts), set in the same
    document the phones read, which skip them."""

    def test_the_list_is_well_formed_and_shares_no_name_with_the_app(self):
        spec = app.server_knobs()
        self.assertEqual(set(spec), {"flags", "tunables"})
        self.assertTrue(spec["flags"] and spec["tunables"])
        for name, flag in spec["flags"].items():
            self.assertIsInstance(flag["default"], bool, name)
        for name, t in spec["tunables"].items():
            if t["type"] == "photos":
                continue
            self.assertEqual(t["type"], "count", name)
            self.assertTrue(t["min"] <= t["default"] <= t["max"], name)
        mine = app.knobs()
        for kind in ("flags", "tunables"):
            self.assertEqual(set(spec[kind]) & set(mine[kind]), set(), "a name is the app's and the server's")

    def test_a_document_may_set_them_in_their_ranges(self):
        self.assertEqual(problems({
            "flags": {"appCheck.enforce": True},
            "tunables": {"ai.dayCents": 300, "ai.trialPerDay": 0, "gift.perAddressMonth": 2, "push.askGapDays": 5},
        }), [])
        self.assertEqual(problems({"flags": {"appCheck.enforce": {"on": False}}}), [])
        for bad in (-1, 100_001, 2.5, "300", True):
            with self.subTest(bad=bad):
                self.assertTrue(problems({"tunables": {"ai.dayCents": bad}}))

    def test_a_document_may_name_a_subjects_photographs(self):
        self.assertEqual(problems({"tunables": {"news.photos": {"nature": ["Snow", "Glacier"]}}}), [])
        for bad in (["Snow"], {"gossip": ["Crown"]}, {"nature": []}, {"nature": ["Snow", "Snow"]}, {"nature": [""]}, {"nature": [3]}, {"nature": "Snow"}):
            with self.subTest(bad=bad):
                self.assertTrue(problems({"tunables": {"news.photos": bad}}))

    def test_a_server_switch_has_no_audience(self):
        said = problems({"flags": {"appCheck.enforce": {"on": True, "audience": {"platforms": ["android"]}}}})
        self.assertEqual(len(said), 1)
        self.assertIn("flags.appCheck.enforce", said[0])
        self.assertTrue(problems({"flags": {"appCheck.enforce": "on"}}))
        self.assertTrue(problems({"flags": {"appCheck.enforce": {"on": 1}}}))

    def test_the_defaults_written_as_a_document_pass(self):
        spec = app.server_knobs()
        self.assertEqual(problems({
            "flags": {k: v["default"] for k, v in spec["flags"].items()},
            "tunables": {k: v["default"] for k, v in spec["tunables"].items()},
        }), [])

    def test_the_docs_list_every_server_knob(self):
        docs = (ROOT / "docs" / "REMOTE.md").read_text(encoding="utf-8")
        costs = (ROOT / "docs" / "COSTS.md").read_text(encoding="utf-8")
        for kind, names in app.server_knobs().items():
            for name in names:
                with self.subTest(name=name):
                    self.assertIn(f"`{name}`", docs, f"docs/REMOTE.md says nothing of the server's {kind[:-1]} {name}")
                    self.assertIn(f"`{name}`", costs, f"docs/COSTS.md says nothing of the server's {kind[:-1]} {name}")


class StoreLinksTest(unittest.TestCase):
    """The app's store links (lib/store_links.dart) are the site's."""

    def test_the_app_and_the_site_send_readers_to_the_same_pages(self):
        dart = (ROOT / "lib" / "store_links.dart").read_text(encoding="utf-8")

        def const(name: str) -> str:
            m = re.search(name + r"\s*=\s*'([^']+)'", dart)
            self.assertIsNotNone(m, name)
            return m.group(1)

        chrome = (ROOT / "tool" / "site" / "chrome.py").read_text(encoding="utf-8")
        site_app_store = re.search(r"^APP_STORE = '([^']+)'", chrome, re.M).group(1)
        site_play = re.search(r"^GOOGLE_PLAY = '([^']+)'", chrome, re.M).group(1)
        self.assertEqual(const("kAppStoreUrl"), site_app_store)
        self.assertEqual(const("kGooglePlayUrl"), site_play)
        account = (ROOT / "site" / "assets" / "account.js").read_text(encoding="utf-8")
        self.assertIn(f"'{const('kAppStoreUrl')}'", account)
        self.assertIn(f"'{const('kGooglePlayUrl')}'", account)
        self.assertIn(const("kAppStoreSubscriptionsUrl"), account)
        self.assertIn(const("kGooglePlaySubscriptionsUrl"), account)

    def test_the_app_says_which_stores_are_live_as_the_site_does(self):
        """The web app's paywall offers the stores lib/store_links.dart says
        are live: the same two switches as the site's, the day one moves."""
        dart = (ROOT / "lib" / "store_links.dart").read_text(encoding="utf-8")
        chrome = (ROOT / "tool" / "site" / "chrome.py").read_text(encoding="utf-8")

        def app(name: str) -> bool:
            m = re.search(r"const bool " + name + r" = (true|false);", dart)
            self.assertIsNotNone(m, name)
            return m.group(1) == "true"

        def site(name: str) -> bool:
            m = re.search(r"^" + name + r" = (True|False)$", chrome, re.M)
            self.assertIsNotNone(m, name)
            return m.group(1) == "True"

        self.assertEqual(app("kAppStoreOpen"), site("APP_STORE_OPEN"))
        self.assertEqual(app("kGooglePlayOpen"), site("GOOGLE_PLAY_OPEN"))
        # The app has words for both stores, and for Android with the iPhone
        # on its way: a store live on its own other than Google Play wants
        # words of its own before it ships.
        self.assertTrue(app("kGooglePlayOpen"))


if __name__ == "__main__":
    unittest.main()
