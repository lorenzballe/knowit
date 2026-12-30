"""The screens from the server: the checkers of remote/profile.json,
paywall.json, onboarding.json, games.json, notifications.json, looks.json
and messages.json (tool/remote/parts/)."""
from __future__ import annotations

import json
import re
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from parts import games, kit, looks, messages, notifications, onboarding, paywall, profile  # noqa: E402
from parts.explore import bank  # noqa: E402

EXAMPLES = HERE.parent.parent / "remote" / "examples"


def _tf(n: int) -> list[str]:
    return [cid for cid, c in sorted(bank().items())
            if "trueOrFalse" in c["formats"] and not c["disabled"] and not c["place"]][:n]


def _said(problems: list[str], words: str) -> bool:
    return any(words in p for p in problems)


class NamesFromTheAppTest(unittest.TestCase):
    def test_the_names_are_read_from_the_apps_code(self):
        self.assertIn("account", kit.screens("sections"))
        self.assertEqual(set(kit.screens("kept")), {"account", "about"})
        self.assertEqual(kit.screens("steps"), ("personalize", "loves", "skips", "skills"))
        self.assertEqual(kit.screens("pages"), ("why", "time", "when", "goal"))
        self.assertIn("crossword", kit.quick_games())
        self.assertIn("sharePicture", kit.looks())
        self.assertIn("paywall", kit.messages("kMessageActions"))

    def test_every_example_passes(self):
        mods = {"profile": profile, "paywall": paywall, "onboarding": onboarding, "games": games,
                "notifications": notifications, "looks": looks, "messages": messages}
        seen = set()
        for path in sorted(EXAMPLES.glob("*.json")):
            part = path.stem.split("-", 1)[0]
            if part in mods:
                seen.add(part)
                self.assertEqual(mods[part].check(json.loads(path.read_text())), [], path.name)
        self.assertEqual(seen, set(mods))

    def test_nothing_said_is_as_built(self):
        for mod in (profile, paywall, onboarding, games, notifications, looks, messages):
            self.assertEqual(mod.check(None), [], mod.__name__)


class ProfileTest(unittest.TestCase):
    def test_an_order_and_titles(self):
        self.assertEqual(profile.check({"order": ["library", "top"], "hidden": ["takeaways"],
                                        "titles": {"library": {"en": "Shelf", "it": "Scaffale"}}}), [])

    def test_the_plan_and_the_policy_are_never_hidden(self):
        p = profile.check({"hidden": ["account", "about"]})
        self.assertEqual(len([x for x in p if "can never be hidden" in x]), 2, p)

    def test_unknown_sections_keys_and_titles(self):
        p = profile.check({"order": ["topp"], "colour": "red", "titles": {"plus": "Buy"}})
        self.assertTrue(_said(p, "'topp' is not one of"), p)
        self.assertTrue(_said(p, "colour: is not a key"), p)
        self.assertTrue(_said(p, "has no head to rename"), p)

    def test_what_goes_behind_the_gear(self):
        self.assertEqual(profile.check({"settings": ["nudge", "account"]}), [])
        self.assertEqual(profile.check({"settings": []}), [])
        p = profile.check({"settings": ["top", "gears"]})
        self.assertTrue(_said(p, "'top' stays on Profile"), p)
        self.assertTrue(_said(p, "'gears' is not one of"), p)

    def test_layouts_by_audience(self):
        self.assertEqual(profile.check({"layouts": [{"audience": {"plus": False}, "order": ["plus"]},
                                                    {"order": ["top"]}]}), [])
        p = profile.check({"layouts": [{"audience": {"stars": 5}, "order": ["plus"]}]})
        self.assertTrue(_said(p, "'stars' is not an audience key"), p)

    def test_a_title_needs_english(self):
        self.assertTrue(_said(profile.check({"titles": {"library": {"it": "Scaffale"}}}), "has no \"en\""))


class PaywallTest(unittest.TestCase):
    def test_look_plan_offering_headline(self):
        self.assertEqual(paywall.check({"look": "d", "plan": "year", "offering": "winter_2026",
                                        "headlines": {"journey": {"title": {"en": "See your record"},
                                                                  "mark": {"en": "record"}}}}), [])

    def test_no_prices_free_days_or_terms(self):
        p = paywall.check({"price": "9.99", "headlines": {"*": {"title": {"en": "7 days free, then €29.99"}}}})
        self.assertTrue(_said(p, "price: is not a key"), p)
        self.assertTrue(_said(p, "only the store says those"), p)

    def test_the_painted_word_is_in_the_title(self):
        p = paywall.check({"headlines": {"*": {"title": {"en": "Know more"}, "mark": {"en": "spring"}}}})
        self.assertTrue(_said(p, "is not in the title"), p)

    def test_a_look_the_build_has_not_got(self):
        self.assertTrue(_said(paywall.check({"look": "z", "plan": "week"}), "is one of the paywall's looks"))

    def test_what_the_first_screen_shows_and_names(self):
        self.assertEqual(paywall.check({"points": ["books", "ask"], "cards": ["economics-4", "nature-2"],
                                        "courses": ["body-sleep"], "books": ["quiet"]}), [])
        p = paywall.check({"points": ["ask", "price"], "cards": ["economics-4", "no-such-card"],
                           "courses": ["cooking"], "books": []})
        self.assertTrue(_said(p, "points: 'price' is not one of"), p)
        self.assertTrue(_said(p, "'no-such-card' is not a card the app has"), p)
        self.assertTrue(_said(p, "'cooking' is not a course the app has"), p)
        self.assertTrue(_said(p, "books: is a list of ids, at least one"), p)

    def test_a_card_in_the_hand_is_live_and_short(self):
        retired = next(cid for cid, c in sorted(bank().items()) if c["disabled"])
        long = next(cid for cid, c in sorted(bank().items())
                    if len(c["question"]) > paywall.QUESTION and not c["disabled"] and not c["place"])
        p = paywall.check({"cards": [retired, long]})
        self.assertTrue(_said(p, f"{retired!r} is retired"), p)
        self.assertTrue(_said(p, f"{long!r} asks"), p)

    def test_what_stands_under_the_first_screen(self):
        self.assertEqual(paywall.check({"below": ["compare", "features", "faq"]}), [])
        self.assertEqual(paywall.check({"below": list(kit.screens("under"))}), [])
        p = paywall.check({"below": ["compare", "restore", "compare"]})
        self.assertTrue(_said(p, "below: 'restore' is not one of"), p)
        self.assertTrue(_said(p, "names one twice"), p)
        self.assertTrue(_said(paywall.check({"below": []}), "names at least one"))

    def test_reviews_say_whose_and_from_where(self):
        """The shape alone: there is no review in the repository, and none is
        ever written by anybody but a reader."""
        good = {"stars": 5, "quote": "x", "name": "x", "store": "google"}
        self.assertEqual(paywall.check({"reviews": [good]}), [])
        self.assertEqual(paywall.check({"reviews": [{**good, "quote": {"it": "x", "en": "x"}, "original": "it"}]}), [])
        for bad, why in (
            ([], "leave the key out while there are none"),
            ([{**good, "stars": 6}], "1 to 5"),
            ([{**good, "stars": True}], "1 to 5"),
            ([{**good, "quote": "x" * 241}], "at most 240"),
            ([{**good, "name": " "}], "name it was left under"),
            ([{**good, "store": "amazon"}], "the store it was left on"),
            ([{**good, "quote": {"it": "x", "en": "x"}}], "does not say which it was written in"),
            ([{**good, "quote": "Placeholder review text"}], "stand-in"),
            ([{**good, "date": "2027-01-01"}], "is not a key of a review"),
            (["five stars"], "is {"),
            ([good] * 13, "12 is the most"),
        ):
            with self.subTest(why=why):
                self.assertTrue(_said(paywall.check({"reviews": bad}), why), paywall.check({"reviews": bad}))

    def test_the_build_s_own_hand_would_pass_too(self):
        text = (kit.ROOT / "lib" / "screens" / "paywall_show.dart").read_text(encoding="utf-8")
        named = {}
        for key, name in (("cards", "kPaywallShowCards"), ("books", "kPaywallShowBooks")):
            start = text.index(f"const List<String> {name} = [")
            named[key] = re.findall(r"'([^']+)'", text[start:text.index("];", start)])
        self.assertEqual(len(named["cards"]), 20)
        self.assertEqual(paywall.check(named), [])


class OnboardingTest(unittest.TestCase):
    def test_steps_and_pages(self):
        self.assertEqual(onboarding.check({"steps": [], "personalize": ["goal", "why"]}), [])

    def test_unknown_steps_and_no_pages(self):
        p = onboarding.check({"steps": ["quiz"], "personalize": []})
        self.assertTrue(_said(p, "'quiz' is not one of"), p)
        self.assertTrue(_said(p, "names at least one"), p)

    def test_the_opening_that_is_live(self):
        doc = json.loads((onboarding.BANK.parents[2] / "remote" / "onboarding.json").read_text(encoding="utf-8"))
        self.assertEqual(onboarding.check(doc), [])
        self.assertTrue(all(len(doc["opening"][d]) >= 5 for d in ("1", "2", "3")))

    def test_a_card_of_the_opening_is_live_and_for_everybody(self):
        doc = json.loads((onboarding.BANK.parents[2] / "remote" / "onboarding.json").read_text(encoding="utf-8"))
        bad: dict[str, str] = {}
        for path in sorted(onboarding.BANK.glob("*/*.json")):
            card = json.loads(path.read_text(encoding="utf-8"))
            for key, is_so in (("retired", card.get("disabled")), ("for grown-ups", card.get("mature")),
                               ("a dark one", card.get("mood") == "dark")):
                if is_so and not (key != "retired" and card.get("disabled")):
                    bad.setdefault(key, card["id"])
        for why, card in bad.items():
            p = onboarding.check({"opening": {**doc["opening"], "more": [card]}})
            self.assertTrue(_said(p, why), (card, p))
        self.assertIn("retired", bad)

    def test_a_day_of_four_a_stranger_and_a_card_twice(self):
        doc = json.loads((onboarding.BANK.parents[2] / "remote" / "onboarding.json").read_text(encoding="utf-8"))
        day = doc["opening"]["2"]
        p = onboarding.check({"opening": {**doc["opening"], "2": day[:3] + ["no-such-card"], "more": [day[0]]}})
        self.assertTrue(_said(p, "five cards at least"), p)
        self.assertTrue(_said(p, "is not a card of the bank"), p)
        self.assertTrue(_said(p, "is listed twice"), p)


class GamesTest(unittest.TestCase):
    def test_order_off_words_limit_picks(self):
        doc = {"order": ["crossword"], "off": ["in-order"],
               "games": {"sixty": {"title": "One minute", "picks": [{"date": "2026-12-24", "ids": _tf(8)}]},
                         "bets-range": {"limit": 5, "audience": {"minDays": 2}}}}
        self.assertEqual(games.check(doc), [])

    def test_picks_must_fit_the_game(self):
        not_tf = next(cid for cid, c in sorted(bank().items())
                      if "trueOrFalse" not in c["formats"] and not c.get("disabled"))
        p = games.check({"games": {"sixty": {"picks": [{"date": "2026-12-24", "ids": _tf(7) + [not_tf]}]},
                                   "crossword": {"picks": []}}})
        self.assertTrue(_said(p, "is not a true-or-false card"), p)
        self.assertTrue(_said(p, "only sixty plays"), p)

    def test_limit_only_on_bets_and_not_every_game_off(self):
        p = games.check({"off": list(kit.quick_games()), "games": {"sixty": {"limit": 3}}})
        self.assertTrue(_said(p, "switches every game off"), p)
        self.assertTrue(_said(p, "only the games of bets"), p)

    def test_the_explore_checker_knows_the_crossword(self):
        from parts.explore_blocks import core
        self.assertIn("crossword", core.QUICK_GAMES)


class NotificationsTest(unittest.TestCase):
    def test_a_day_and_off(self):
        self.assertEqual(notifications.check({"days": [{"date": "2026-12-24", "title": {"en": "Hi"},
                                                        "body": {"en": "Today: {question}"}}],
                                              "off": ["freeze", "book"]}), [])

    def test_every_week_and_what_the_reader_has(self):
        self.assertEqual(notifications.check({"days": [{"weekdays": [4], "title": {"en": "{step}"},
                                                        "body": {"en": "The next step in “{chapter}”, {streak} days in a row."}}]}), [])
        p = notifications.check({"days": [{"weekdays": [0], "title": {"en": "Hi"}},
                                          {"weekdays": [4], "date": "2026-12-24", "title": {"en": "Hi"}}]})
        self.assertTrue(_said(p, "1 (Monday) to 7"), p)
        self.assertTrue(_said(p, "not both"), p)

    def test_placeholders_and_the_trial_warning(self):
        p = notifications.check({"days": [{"date": "x", "title": {"en": "{name}"}, "body": {"en": "{streak}"}}],
                                 "trialWarning": False, "off": ["gift"]})
        self.assertTrue(_said(p, "says its day"), p)
        self.assertTrue(_said(p, "{name} is not something"), p)
        self.assertTrue(_said(p, "the trial's warning is never the server's"), p)
        self.assertTrue(_said(p, "'gift' is not one of"), p)


class LooksTest(unittest.TestCase):
    def test_looks_and_audiences(self):
        self.assertEqual(looks.check({"shareDay": "c", "learn": {"look": "weekly", "audience": {"plus": True}}}), [])

    def test_unknown_looks(self):
        p = looks.check({"paywall": "c", "hardCards": "neon"})
        self.assertTrue(_said(p, "remote/paywall.json"), p)
        self.assertTrue(_said(p, "hardCards: is one of"), p)


class MessagesTest(unittest.TestCase):
    def _m(self, **over) -> dict:
        m = {"id": "a-message", "place": "today", "style": "card", "title": {"en": "Hello"}}
        m.update(over)
        return m

    def test_every_action(self):
        card = _tf(1)[0]
        msgs = [self._m(id=f"m{i}", action=a) for i, a in enumerate([
            {"open": "card", "id": card}, {"open": "book", "id": "a-brief-history-of-time"},
            {"open": "subject", "id": "space"}, {"open": "library"}, {"open": "journey"},
            {"open": "paywall"}, {"open": "url", "url": "https://astutetheapp.com/sfida"},
            {"open": "courses"}])]
        self.assertEqual(messages.check({"messages": msgs}), [])

    def test_what_a_phone_would_drop_is_refused(self):
        p = messages.check({"messages": [
            self._m(place="settings", style="popup", action={"open": "url", "url": "https://example.com/"}),
            self._m(action={"open": "book", "id": "no-such-book"}, subject="astrology"),
            self._m(id="Bad Id", button={"en": "Go"}),
            self._m(id="b", action={"open": "course", "id": "no-such-course"}),
        ]})
        for words in ("place: is one of", "style: is one of", "a page of our own site", "not a book the app has",
                      "'astrology' is not a subject", "the id is taken", "is its own name",
                      "a button needs an action", "not a course the app has"):
            self.assertTrue(_said(p, words), (words, p))

    def test_caps_and_a_sheet_closes(self):
        p = messages.check({"messages": [self._m(times=0, everyDays="2", style="sheet", dismissible=False)]})
        self.assertTrue(_said(p, "times: is a whole number"), p)
        self.assertTrue(_said(p, "everyDays: is a whole number"), p)
        self.assertTrue(_said(p, "a sheet can always be closed"), p)

    def test_a_banner_is_short(self):
        p = messages.check({"messages": [self._m(style="banner", title={"en": "x" * 80})]})
        self.assertTrue(_said(p, "make it a card"), p)

    def test_audience_with_trial(self):
        self.assertEqual(messages.check({"messages": [self._m(audience={"trial": True, "platforms": ["ios"]})]}), [])

    # ── over the app, as it is opened ──

    def _w(self, **over):
        return self._m(**{"place": "open", "style": "window", "title": {"en": "Paths have things to do"},
                          "times": 1, **over})

    def test_a_window_with_its_points_and_its_two_ways_out(self):
        m = self._w(later={"en": "Later"}, button={"en": "See the paths"}, action={"open": "paths"},
                    points=[{"title": {"en": "Short lessons"}, "line": {"en": "Two minutes each."}}])
        self.assertEqual(messages.check({"messages": [m]}), [])

    def test_what_rises_stands_at_open_and_not_for_ever(self):
        self.assertTrue(messages.check({"messages": [self._m(style="window")]}))
        self.assertTrue(messages.check({"messages": [self._m(place="open", style="banner", times=1)]}))
        endless = self._w()
        del endless["times"]
        self.assertTrue(messages.check({"messages": [endless]}))

    def test_a_window_says_little(self):
        point = {"title": {"en": "One"}, "line": {"en": "A line."}}
        for over in ({"title": {"en": "x" * 61}}, {"body": {"en": "x" * 171}}, {"points": [point] * 4},
                     {"points": [{"line": {"en": "No title"}}]}, {"picture": "https://example.com/a.png"}):
            self.assertTrue(messages.check({"messages": [self._w(**over)]}), over)

    def test_a_page_is_one_of_ours(self):
        self.assertEqual(messages.check({"messages": [self._w(style="page", page="trust-your-eyes")]}), [])
        self.assertTrue(messages.check({"messages": [self._w(style="page", page="no-such-page")]}))
        self.assertTrue(messages.check({"messages": [self._w(style="page")]}))

    def test_words_the_app_fills_in_are_for_builds_that_do(self):
        title = {"en": "Everything is open until {until}"}
        self.assertEqual(messages.check({"messages": [self._m(title=title, audience={"gift": True})]}), [])
        self.assertTrue(_said(messages.check({"messages": [self._m(title=title)]}), "write the braces out"))
        said = messages.check({"messages": [self._m(title={"en": "Hello {name}"}, audience={"gift": True})]})
        self.assertTrue(_said(said, "is not something the app fills in"), said)

    def test_the_new_doors(self):
        msgs = [self._m(id=f"d{i}", action=a) for i, a in enumerate([
            {"open": "path", "id": "economics"}, {"open": "path", "id": "skill.money"}, {"open": "paths"},
            {"open": "skills"}, {"open": "invite"}, {"open": "page", "id": "trust-your-eyes"},
            {"open": "tab", "id": "explore"}])]
        self.assertEqual(messages.check({"messages": msgs}), [])
        for wrong in ({"open": "path", "id": "astrology"}, {"open": "tab", "id": "settings"}, {"open": "page"}):
            self.assertTrue(messages.check({"messages": [self._m(action=wrong)]}), wrong)

    def test_a_deck_a_lesson_a_step_and_a_person(self):
        two = ",".join(_tf(2))
        msgs = [self._m(id=f"d{i}", action=a) for i, a in enumerate([
            {"open": "cards", "id": two, "at": 1, "title": "Two of them"},
            {"open": "lesson", "id": sorted(messages.lessons())[0]},
            {"open": "path", "id": "economics/prices"},
            {"open": "step", "id": "human_body/bo-brain-eyes"},
            {"open": "step", "id": "human_body/step:bo-brain-eyes"},
            {"open": "person", "id": sorted(messages.founders())[0]},
            {"open": "saved"}, {"open": "liked"}, {"open": "archive"}, {"open": "notes"}])]
        self.assertEqual(messages.check({"messages": msgs}), [])
        for wrong, words in (
                ({"open": "cards", "id": two + ",no-such-card"}, "no-such-card"),
                ({"open": "lesson", "id": "no-such-lesson"}, "no-such-lesson"),
                ({"open": "path", "id": "economics/no-such"}, "is not a chapter of economics"),
                ({"open": "step", "id": "human_body"}, "names a step after its path"),
                ({"open": "step", "id": "human_body/no-such-step"}, "is not a step of human_body"),
                ({"open": "person", "id": "nobody"}, "nobody")):
            said = messages.check({"messages": [self._m(action=wrong)]})
            self.assertTrue(_said(said, words), (wrong, said))


if __name__ == "__main__":
    unittest.main()
