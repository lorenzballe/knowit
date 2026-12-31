"""The Explore part's checker: the fields every section shares, where its
cards come from, and every block of the core family — what passes, and that
what does not says what to change.

    python3 tool/remote/test_explore.py
"""
from __future__ import annotations

import json
import re
import sys
import unittest
from unittest import mock
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import check  # noqa: E402
from parts import explore  # noqa: E402
from parts.explore_blocks import core  # noqa: E402

ROOT = HERE.parent.parent


def problems(*sections) -> list[str]:
    return explore.check({"sections": list(sections)})


def one(problems_: list[str], fragment: str) -> bool:
    return any(fragment in p for p in problems_)


def a_card(**want) -> str:
    """The id of a dealt card of the bank that has what [want] says."""
    for cid, card in explore.bank().items():
        if card["disabled"] or card["place"]:
            continue
        if all(card.get(k) == v for k, v in want.items()):
            return cid
    raise LookupError(want)


class CommonFieldsTest(unittest.TestCase):
    def test_null_is_the_builds_own(self):
        self.assertEqual(explore.check(None), [])

    def test_the_document_is_a_list_of_sections(self):
        self.assertEqual(explore.check({"sections": "no"}), ['is not {"sections": [...]}'])
        self.assertEqual(explore.check([]), ['is not {"sections": [...]}'])

    def test_each_section_has_its_own_id_and_a_known_block(self):
        got = problems(
            {"block": "today"},
            {"id": "a", "block": "today"},
            {"id": "a", "block": "top"},
            {"id": "b", "block": "no-such-block"},
        )
        self.assertTrue(one(got, "sections[0]: has no id"))
        self.assertTrue(one(got, "section 'a': the id is used twice"))
        self.assertTrue(one(got, "block 'no-such-block' is not one the app can draw"))

    def test_words_are_one_string_or_one_per_language_with_english(self):
        self.assertEqual(problems({"id": "a", "block": "top", "title": "Top"}), [])
        self.assertEqual(problems({"id": "a", "block": "top", "title": {"en": "Top", "it": "In cima"}}), [])
        got = problems({"id": "a", "block": "top", "title": {"it": "In cima"}, "subtitle": {"en": "x", "xx": "y"}})
        self.assertTrue(one(got, "`title` has no English"))
        self.assertTrue(one(got, "`subtitle` has 'xx', which is not a language of the app"))
        self.assertTrue(one(problems({"id": "a", "block": "top", "title": " "}), "`title` is empty"))

    def test_limit_gap_size_and_style_are_what_they_say(self):
        got = problems(
            {"id": "a", "block": "today", "limit": 0},
            {"id": "b", "block": "today", "limit": True},
            {"id": "c", "block": "today", "gap": 121},
            {"id": "d", "block": "carousel", "size": 3, "source": {"shelf": "today"}},
        )
        self.assertTrue(one(got, "section 'a': `limit` is a whole number"))
        self.assertTrue(one(got, "section 'b': `limit` is a whole number"))
        self.assertTrue(one(got, "section 'c': `gap` is the room above the section"))
        self.assertTrue(one(got, "section 'd': `size` is a name"))
        self.assertEqual(problems({"id": "e", "block": "today", "gap": 0, "limit": 12}), [])

    def test_a_section_may_stand_apart_on_a_subjects_page_alone(self):
        # Today's three opens Explore, and follows the courses on a subject's page.
        for block in ("three", "learn", "today"):
            self.assertEqual(problems({"id": "a", "block": block, "gap": 8, "subjectGap": 24}), [], block)
            got = problems({"id": "a", "block": block, "subjectGap": 121})
            self.assertTrue(one(got, "subjectGap"), (block, got))

    def test_subject_pages_is_true_or_false_on_any_block(self):
        got = problems({"id": "a", "block": "promo", "subjectPages": "no"})
        self.assertTrue(one(got, "section 'a': `subjectPages` is true or false"))
        for block in ("promo", "today", "bets-day", "stack", "purpose.set", "shape-deck"):
            self.assertEqual(
                [p for p in problems({"id": "b", "block": block, "subjectPages": False}) if "subjectPages" in p],
                [],
                block,
            )

    def test_an_audience_key_the_app_does_not_know_is_refused(self):
        got = problems({"id": "a", "block": "top", "audience": {"all": [{"plus": False}, {"moon": "full"}]}})
        self.assertTrue(one(got, "audience key 'moon' is not one the app knows"))
        self.assertEqual(problems({"id": "a", "block": "top", "audience": {"weekdays": [6, 7], "rollout": 50}}), [])

    def test_a_note_for_whoever_reads_the_document_is_passed_over(self):
        self.assertEqual(problems({"id": "a", "block": "top", "_why": "kept for the launch"}), [])


class SourceTest(unittest.TestCase):
    def section(self, source, block="carousel"):
        return {"id": "s", "block": block, "source": source}

    def test_a_shelf_of_the_servers_explore(self):
        self.assertEqual(problems(self.section({"shelf": "topWeek"})), [])
        self.assertTrue(one(problems(self.section({"shelf": "best"})), "shelf 'best' is not one of the server's Explore"))

    def test_cards_by_id_are_in_the_bank_and_dealt(self):
        good = a_card(topic="space")
        self.assertEqual(problems(self.section({"ids": [good]})), [])
        got = problems(self.section({"ids": [good, good, "no-such-card", 3]}))
        self.assertTrue(one(got, f"card {good} is named twice"))
        self.assertTrue(one(got, "card no-such-card is not in tool/cards/bank/"))
        self.assertTrue(one(got, "ids has 3, which is not a card id"))
        retired = next((cid for cid, c in explore.bank().items() if c["disabled"]), None)
        if retired:
            self.assertTrue(one(problems(self.section({"ids": [retired]})), "is retired"))
        place = next(cid for cid, c in explore.bank().items() if c["place"] and not c["disabled"])
        self.assertTrue(one(problems(self.section({"ids": [place]})), "is about a place"))

    def test_a_query_of_the_bank(self):
        self.assertEqual(problems(self.section({"query": {
            "subjects": ["space", "history"], "formats": ["pickOne", "story"], "difficulty": ["hard", "medium"],
            "unread": True, "perSubject": 3, "limit": 12, "seed": "week",
        }})), [])
        got = problems(self.section({"query": {"subjects": ["astrology"], "formats": ["quiz"], "seed": "hour", "limit": 0, "moon": 1}}))
        self.assertTrue(one(got, "query key 'moon' is not one the app reads"))
        self.assertTrue(one(got, "'astrology', which is not a subject of the bank"))
        self.assertTrue(one(got, "'quiz', which is not a kind of card or of scene"))
        self.assertTrue(one(got, "query `seed` is day, week or fixed"))
        self.assertTrue(one(got, "query `limit` is a whole number"))

    def test_a_query_that_finds_nothing_is_refused(self):
        got = problems(self.section({"query": {"subjects": ["thinking"], "formats": ["music"]}}))
        self.assertTrue(one(got, "the query finds no card in the bank"))

    def test_the_readers_own(self):
        self.assertEqual(problems(self.section({"mine": "saved"})), [])
        self.assertTrue(one(problems(self.section({"mine": "starred"})), "mine 'starred' is not one of"))

    def test_one_kind_of_source_at_a_time(self):
        got = problems(self.section({"shelf": "today", "mine": "saved"}))
        self.assertTrue(one(got, "`source` names one of shelf, ids, query or mine"))


class PagesTest(unittest.TestCase):
    """Pages of Explore of its own (`pages`), and a section that gives its
    place to a newer block (`replacedBy`)."""

    def page(self, **more) -> dict:
        return {
            "id": "learn", "icon": "book", "title": {"en": "Books & courses"},
            "sections": [{"id": "learn-books", "block": "books", "only": "week"}],
            **more,
        }

    def said(self, *pages, sections=()) -> list[str]:
        return explore.check({"sections": list(sections), "pages": list(pages)})

    def test_a_page_passes_and_none_is_fine(self):
        self.assertEqual(self.said(self.page()), [])
        self.assertEqual(self.said(), [])
        self.assertEqual(explore.check({"sections": []}), [])
        self.assertTrue(one(explore.check({"sections": [], "pages": {}}), "pages: is not a list"))

    def test_a_page_says_what_it_is_missing(self):
        self.assertTrue(one(self.said({"icon": "book"}), "pages[0]: is not a page with an id"))
        self.assertTrue(one(self.said(self.page(), self.page()), "the id is used twice"))
        self.assertTrue(one(self.said(self.page(icon="film")), "`icon` is one of book, course"))
        self.assertTrue(one(self.said(self.page(sections=[])), "`sections` is a list of sections"))
        self.assertTrue(one(self.said(self.page(subject="Economics")), "`subject` is not read"))
        bare = self.page()
        del bare["title"]
        self.assertTrue(one(self.said(bare), "needs a `title`"))

    def test_the_words_a_search_finds_a_page_by(self):
        self.assertEqual(self.said(self.page(find={"en": ["books"], "it": ["libri"]})), [])
        self.assertTrue(one(self.said(self.page(find=["books"])), "English among them"))
        self.assertTrue(one(self.said(self.page(find={"en": []})), "1 to 20 words"))

    def test_a_pages_sections_are_read_as_explores_own(self):
        got = self.said(self.page(sections=[{"id": "a", "block": "no-such-block"}]))
        self.assertTrue(one(got, "page 'learn'"), got)
        got = self.said(
            self.page(sections=[{"id": "top", "block": "top"}]),
            sections=[{"id": "top", "block": "top"}],
        )
        self.assertTrue(one(got, "has an id Explore uses already"), got)
        got = self.said(self.page(sections=[{"id": "l", "block": "library"}, {"id": "b", "block": "books"}]))
        self.assertTrue(one(got, "it stands last"), got)

    def test_a_shelfs_see_all_names_a_page_there_is(self):
        shelf = {"id": "both", "block": "books-courses", "page": "learn"}
        self.assertEqual(self.said(self.page(), sections=[shelf]), [])
        got = self.said(self.page(), sections=[{**shelf, "page": "library"}])
        self.assertTrue(one(got, "`page` names 'library', which is none of `pages`"), got)
        # Without the key the app has a page of its own, which this cannot see.
        self.assertEqual(problems(shelf), [])

    def test_a_section_gives_its_place_to_a_block_the_app_draws(self):
        old = {"id": "old", "block": "top"}
        for by in ("your-paths", {"subject": "path"}, {"all": "your-paths", "subject": "path"}):
            self.assertEqual(problems({**old, "replacedBy": by}), [], by)
        self.assertTrue(one(problems({**old, "replacedBy": "your-path"}), "which is no block the app can draw"))
        self.assertTrue(one(problems({**old, "replacedBy": {"all": "your-path"}}), "which is no block the app can draw"))
        for by in ({}, {"everywhere": "path"}):
            self.assertTrue(one(problems({**old, "replacedBy": by}), "for one place alone"), by)


class CoreBlocksTest(unittest.TestCase):
    """The names here are the app's: test/explore/core_blocks_test.dart holds
    this list to the blocks lib/explore/blocks/core_blocks.dart draws."""

    def test_a_shelf_deals_its_own_cards(self):
        got = problems({"id": "a", "block": "today", "source": {"shelf": "today"}})
        self.assertTrue(one(got, "deals its own cards and reads no `source`"))

    def test_a_shelf_with_a_frame_of_its_own_takes_no_words(self):
        got = problems({"id": "a", "block": "mood", "title": "Your minutes"})
        self.assertTrue(one(got, "`title` is not a field this block reads"))

    def test_the_charts_that_mislead_take_a_look_they_have(self):
        for look in core.UNMASK_LOOKS:
            self.assertEqual(problems({"id": "a", "block": "unmask", "look": look}), [])
        got = problems({"id": "a", "block": "unmask", "look": "unmasked"})
        self.assertTrue(one(got, "`look` is how the charts show their trick"))

    def test_a_misspelt_field_is_caught(self):
        got = problems({"id": "a", "block": "carousel", "sise": "xl", "source": {"shelf": "today"}})
        self.assertTrue(one(got, "`sise` is not a field this block reads"))

    def test_card_blocks_need_a_source_and_a_size_they_have(self):
        got = problems(
            {"id": "a", "block": "carousel"},
            {"id": "b", "block": "carousel", "size": "xxl", "source": {"shelf": "today"}},
            {"id": "c", "block": "hero", "size": "s", "source": {"shelf": "today"}},
            {"id": "d", "block": "ticker", "size": "l", "source": {"shelf": "today"}},
        )
        self.assertTrue(one(got, "section 'a': needs a `source`"))
        self.assertTrue(one(got, "section 'b': size 'xxl' is not one of xs, s, m, l, xl"))
        self.assertTrue(one(got, "section 'c': size 's' is not one of m, l, xl"))
        self.assertTrue(one(got, "section 'd': size 'l' is not one of xs, s, m"))

    def test_every_size_of_every_card_block_passes(self):
        sizes = {
            "carousel": ["xs", "s", "m", "l", "xl"], "hero": ["m", "l", "xl"], "banner": ["s", "m", "l"],
            "pair": ["s", "m", "l"], "list": ["s", "m", "l"], "stack": ["s", "m", "l"], "ticker": ["xs", "s", "m"],
        }
        for block, names in sizes.items():
            for size in names:
                with self.subTest(block=block, size=size):
                    self.assertEqual(problems({"id": "a", "block": block, "size": size, "source": {"shelf": "today"}}), [])

    def test_a_grid_too_small_to_hold_a_question_is_refused(self):
        def grid(columns, shape):
            # The bank's quarter moves a character or two as cards come in: the rule is held to a fixed one.
            with mock.patch.object(core, "quarter_length", return_value=80):
                return problems({"id": "g", "block": "grid", "columns": columns, "shape": shape, "source": {"shelf": "today"}})

        for columns, shape in [(2, "square"), (2, "portrait"), (2, "landscape"), (3, "square"), (3, "portrait"), (4, "portrait")]:
            with self.subTest(columns=columns, shape=shape):
                self.assertEqual(grid(columns, shape), [])
        for columns, shape in [(3, "landscape"), (4, "square"), (4, "landscape")]:
            with self.subTest(columns=columns, shape=shape):
                self.assertTrue(one(grid(columns, shape), "too small to set a quarter of the bank's questions whole"))
        self.assertTrue(one(grid(5, "square"), "`columns` is 2, 3 or 4"))
        self.assertTrue(one(grid(2, "round"), "`shape` is square, portrait or landscape"))

    def test_a_mosaic_spans_what_it_has_and_holds_its_questions(self):
        def bento(**fields):
            return problems({"id": "b", "block": "bento", "source": {"shelf": "today"}, **fields})

        self.assertEqual(bento(), [])
        self.assertEqual(bento(columns=4, items=["2x2", "2x1", "1x2", "4x1"]), [])
        self.assertTrue(one(bento(columns=2, items=["3x1"]), "spans 3 columns of a mosaic of 2"))
        self.assertTrue(one(bento(items=["2x4"]), "a span is \"CxR\""))
        self.assertTrue(one(bento(columns=4, items=["1x1"]), "items[0] (1x1) is 78 by 78 points"))
        self.assertEqual(bento(columns=4, ratio=2, items=["1x1"]), [])
        self.assertTrue(one(bento(ratio=3), "how tall a row is for its width"))
        self.assertTrue(one(bento(items=[]), "`items` is a list of one to twelve spans"))

    def test_the_feed_is_the_whole_bank_and_stands_last(self):
        self.assertEqual(problems({"id": "f", "block": "feed", "title": "Keep exploring"}), [])
        got = problems({"id": "f", "block": "feed", "source": {"shelf": "today"}})
        self.assertTrue(one(got, "deals its own cards and reads no `source`"))
        got = problems({"id": "f", "block": "feed"}, {"id": "after", "block": "top"})
        self.assertTrue(one(got, "the feed goes on without an end, so it stands last"))

    def test_the_feed_has_a_line_of_its_own_for_a_subject(self):
        self.assertEqual(problems({
            "id": "f", "block": "feed", "title": "Keep exploring", "chapter": True, "rule": False,
            "subtitle": "In no order.", "subjectSubtitle": {"en": "Beyond the path."},
        }), [])
        got = problems({"id": "f", "block": "feed", "subjectSubtitle": {"it": "Oltre il percorso."}})
        self.assertTrue(one(got, "subjectSubtitle"), got)

    def test_the_paths_on_the_page(self):
        self.assertEqual(problems(
            {"id": "path", "block": "path", "gap": 8},
            {"id": "yours", "block": "your-paths", "title": "Your paths", "limit": 3},
        ), [])
        got = problems({"id": "path", "block": "path", "title": "The path"})
        self.assertTrue(one(got, "`title` is not a field this block reads"), got)
        for block in ("path", "your-paths"):
            got = problems({"id": "x", "block": block, "source": {"shelf": "today"}})
            self.assertTrue(one(got, "deals its own cards and reads no `source`"), block)

    def test_what_was_begun_is_kept_to_the_kinds_named(self):
        self.assertEqual(problems({"id": "c", "block": "continue", "kinds": ["course", "goal", "book"]}), [])
        for kinds in ([], ["film"], "course"):
            got = problems({"id": "c", "block": "continue", "kinds": kinds})
            self.assertTrue(one(got, "`kinds` keeps it to some of what was begun"), kinds)

    def test_the_weeks_book_can_stand_alone(self):
        self.assertEqual(problems({"id": "b", "block": "books", "only": "week"}), [])
        self.assertTrue(one(problems({"id": "b", "block": "books", "only": "best"}), "`only` is week"))

    def test_the_courses_the_document_puts_first_are_courses(self):
        learn = {"id": "l", "block": "learn", "limit": 12}
        self.assertEqual(problems({**learn, "first": ["space-how-we-know", "body-sleep"]}), [])
        self.assertTrue(one(problems({**learn, "first": ["space-travel"]}), "there is no course 'space-travel'"))
        self.assertTrue(one(problems({**learn, "first": ["body-sleep", "body-sleep"]}), "names a course twice"))
        self.assertTrue(one(problems({**learn, "first": "body-sleep"}), "`first` is the courses to put before"))

    def test_the_library_goes_on_and_stands_last(self):
        self.assertEqual(problems(
            {"id": "t", "block": "top"},
            {"id": "l", "block": "library", "title": "All the books", "chapter": True},
        ), [])
        got = problems({"id": "l", "block": "library"}, {"id": "after", "block": "top"})
        self.assertTrue(one(got, "every book follows, so it stands last"), got)

    def test_the_readers_own_blocks_work_out_their_own(self):
        self.assertEqual(problems(
            {"id": "d", "block": "your-day", "gap": 4},
            {"id": "q", "block": "quick-games", "title": "Challenges", "games": ["sixty", "bets-bigger", "bets-closer", "bets-stake", "in-order", "what-year", "before-after"]},
            {"id": "s", "block": "subject-levels", "title": "Your subjects", "limit": 12},
            {"id": "l", "block": "like-saved", "title": "More like what you saved", "limit": 6},
        ), [])
        for block in ("your-day", "quick-games", "subject-levels", "like-saved"):
            got = problems({"id": "x", "block": block, "source": {"shelf": "today"}})
            self.assertTrue(one(got, "deals its own cards and reads no `source`"), block)
        self.assertTrue(one(problems({"id": "d", "block": "your-day", "limit": 3}), "`limit` is not a field this block reads"))
        self.assertTrue(one(problems({"id": "q", "block": "quick-games", "games": ["chess"]}), "games has 'chess'"))
        self.assertTrue(one(problems({"id": "q", "block": "quick-games", "games": []}), "`games` is a list of one or more"))
        self.assertTrue(one(problems({"id": "q", "block": "quick-games", "games": ["three"]}), "games has 'three'"))
        self.assertTrue(one(problems({"id": "q", "block": "quick-games", "games": ["sixty", "sixty"]}), "games names one twice"))
        self.assertTrue(one(problems({"id": "s", "block": "subject-levels", "limit": 40}), "`limit` is at most 20"))

    def test_text_countdown_subjects_promo_spacer_divider_web(self):
        self.assertEqual(problems(
            {"id": "t", "block": "text", "kind": "quote", "text": {"en": "Look twice."}, "by": "A reader", "subject": "space", "style": {"align": "center"}},
            {"id": "c", "block": "countdown", "to": "2027-08-02", "label": {"en": "to the eclipse"}, "subject": "space", "source": {"shelf": "today"}, "size": "xs"},
            {"id": "s", "block": "subjects", "subjects": ["space", "art"], "size": "l"},
            {"id": "p", "block": "promo", "from": "explore", "plan": "all", "headline": {"en": "Five of your own"}},
            {"id": "sp", "block": "spacer", "height": 40},
            {"id": "d", "block": "divider", "label": {"en": "and"}},
            {"id": "w", "block": "web", "html": {"en": "<p>Hi</p>"}, "height": 200},
        ), [])
        got = problems(
            {"id": "t", "block": "text", "kind": "poem", "by": "Nobody"},
            {"id": "c", "block": "countdown", "to": "2027-02-30"},
            {"id": "s", "block": "subjects", "subjects": ["thinking", "space", "space"]},
            {"id": "p", "block": "promo", "plan": "plus", "from": "Explore!"},
            {"id": "sp", "block": "spacer", "height": 500},
            {"id": "w", "block": "web", "html": "<p>Hi</p>"},
        )
        for fragment in [
            "section 't': needs `text`", "section 't': `kind` is headline, paragraph or quote",
            "section 't': `by` says who said a quote", "section 'c': needs `to`", "section 'c': needs `label`",
            "subjects has 'thinking'", "subjects names one twice", "section 'p': `plan` is free",
            "section 'p': `from` names the door", "section 'sp': `height` is the room",
            "section 'w': needs `height`",
        ]:
            with self.subTest(fragment=fragment):
                self.assertTrue(one(got, fragment), got)


class DrawnDayTest(unittest.TestCase):
    """The day's row of drawn cards, and the days a card of the day leaves to it."""

    ROW = {"id": "daily-hands", "block": "daily-drawn", "kind": "drawn", "title": {"en": "Hands on"},
           "start": "2026-12-28", "items": [{"card": "maths-stack-the-books"}, {"card": "food-cut-the-farmland"}]}
    GUESS = {"id": "daily-estimate", "block": "daily-card", "kind": "estimate", "title": {"en": "Take a guess"},
             "items": [{"card": "maths-stack-the-books", "question": {"en": "How many?"}, "value": 5,
                        "line": {"en": "Five."}}]}

    def test_a_row_of_drawn_cards_is_what_it_takes(self):
        self.assertEqual(problems(self.ROW), [])

    def test_a_card_with_no_poster_or_twice_or_unknown_is_said(self):
        for items, word in ((["economics-1"], "has no poster"), (["maths-stack-the-books"] * 2, "is there twice"),
                            (["maths-no-such-card"], "maths-no-such-card")):
            said = problems({**self.ROW, "items": [{"card": c} for c in items]})
            self.assertTrue(any(word in p for p in said), (items, said))
        self.assertTrue(any("needs `items`" in p for p in problems({**self.ROW, "items": []})))
        self.assertTrue(any("`kind` is drawn" in p for p in problems({**self.ROW, "kind": "side"})))
        self.assertTrue(any("`start` is a day" in p for p in problems({**self.ROW, "start": "Monday"})))

    def test_a_card_of_the_day_leaves_days_to_a_block_there_is(self):
        def said(to):
            return [p for p in problems({**self.GUESS, "givesWay": to}) if "givesWay" in p]

        self.assertEqual(said({"to": "daily-drawn", "weekdays": [6]}), [])
        self.assertTrue(any("not a block" in p for p in said({"to": "daily-sung", "weekdays": [6]})))
        for wrong in ("daily-drawn", [6], {"to": "daily-drawn"}, {"to": "daily-drawn", "weekdays": []},
                      {"to": "daily-drawn", "weekdays": [8]}, {"to": "daily-drawn", "weekdays": [6], "of": 1}):
            self.assertTrue(any("on which days" in p for p in said(wrong)), wrong)

    def test_every_day_of_the_week_has_its_own_and_no_two_are_alike(self):
        """The document as it is served: a build of today meets one thing of the
        day each day, seven of them, all different."""
        page = json.loads((ROOT / "remote" / "explore.json").read_text(encoding="utf-8"))
        met = {}
        for section in page["sections"]:
            if section["block"] not in ("daily-card", "daily-drawn") or section["id"] == "daily-week":
                continue
            away = section.get("givesWay", {}).get("weekdays", [])
            for day in section.get("audience", {}).get("weekdays", range(1, 8)):
                if day not in away:
                    met.setdefault(day, []).append(section["id"])
        self.assertEqual(sorted(met), list(range(1, 8)))
        self.assertTrue(all(len(v) == 1 for v in met.values()), met)
        self.assertEqual(len({v[0] for v in met.values()}), 7, met)


class PollTest(unittest.TestCase):
    """A question with a few answers, told at once, never, or on a day to come."""

    WEEK = {"id": "daily-week", "block": "daily-card", "kind": "poll", "title": {"en": "This week’s puzzle"},
            "per": "week", "start": "2026-12-28", "reveal": 7,
            "items": [{"id": "doors", "question": {"en": "Do you switch?"}, "options": ["Yes", "No"], "correct": 0,
                       "line": "Two times in three.", "art": '<svg viewBox="0 0 320 128"><path d="M0 0h9"/></svg>'}]}

    def said(self, item=None, **section):
        items = [{**self.WEEK["items"][0], **(item or {})}]
        return problems({**self.WEEK, "items": items, **section})

    def test_a_puzzle_of_the_week_is_what_it_takes(self):
        self.assertEqual(self.said(), [])

    def test_an_opinion_needs_no_right_answer_and_a_puzzle_may_wait_for_it(self):
        item = {k: v for k, v in self.WEEK["items"][0].items() if k not in ("correct", "line")}
        self.assertEqual(problems({**self.WEEK, "items": [item]}), [])
        dated = {**item, "reveal": "2027-01-10"}
        self.assertEqual(problems({**{k: v for k, v in self.WEEK.items() if k not in ("per", "reveal")}, "items": [dated]}), [])

    def test_what_is_wrong_with_one_is_said(self):
        for item, word in (({"options": ["Yes"]}, "two to five answers"), ({"options": ["a", "b", "c", "d", "e", "f"]}, "two to five"),
                           ({"correct": 2}, "0 for the first"), ({"correct": True}, "0 for the first"), ({"id": "side~x"}, "small letters"),
                           ({"reveal": "Sunday"}, "as 2027-01-03"), ({"art": "doors.svg"}, "drawing written out"),
                           ({"art": '<svg viewBox="0 0 1 1"><text>A</text></svg>'}, "no text"),
                           ({"art": '<svg viewBox="0 0 1 1"><image href="https://x.com/a.png"/></svg>'}, "no picture fetched")):
            with self.subTest(item=item):
                self.assertTrue(any(word in p for p in self.said(item)), self.said(item))
        why = {k: v for k, v in self.WEEK["items"][0].items() if k != "line"}
        self.assertTrue(any("needs `line`" in p for p in problems({**self.WEEK, "items": [why]})))
        self.assertTrue(any("is there twice" in p for p in problems({**self.WEEK, "items": self.WEEK["items"] * 2})))

    def test_the_day_of_the_answer_is_a_weekday_of_the_week(self):
        for wrong in (0, 8, True, "Sunday"):
            self.assertTrue(any("`reveal` is the weekday" in p for p in self.said(reveal=wrong)), wrong)
        self.assertTrue(any("`reveal` is the weekday" in p for p in self.said(per="turn")))

    def test_a_word_says_where_its_number_goes(self):
        self.assertTrue(any("{day}" in p for p in self.said(later={"en": "The answer comes soon"})))
        self.assertTrue(any("{n}" in p for p in self.said(wrong={"en": "Most got it wrong"})))
        self.assertEqual(self.said(later={"en": "The answer comes on {day}"}, wrong={"en": "{n} got it wrong"}), [])

    def test_the_week_asks_a_puzzle_on_every_day_of_it(self):
        page = json.loads((ROOT / "remote" / "explore.json").read_text(encoding="utf-8"))
        week = next(s for s in page["sections"] if s["id"] == "daily-week")
        self.assertNotIn("weekdays", week.get("audience", {}))
        self.assertEqual((week["per"], week["reveal"]), ("week", 7))
        self.assertTrue(all("correct" in i and "art" in i for i in week["items"]))


class ExamplesTest(unittest.TestCase):
    def test_the_examples_pass_and_are_never_bundled(self):
        self.assertEqual(check.check_examples(), [])
        bundled = json.loads((ROOT / "web" / "remote" / "config.json").read_text(encoding="utf-8"))
        self.assertNotIn("gallery-intro", json.dumps(bundled))

    def test_todays_explore_as_a_document_draws_every_shelf_once(self):
        doc = json.loads((ROOT / "remote" / "examples" / "explore-today.json").read_text(encoding="utf-8"))
        blocks = [s["block"] for s in doc["sections"]]
        self.assertEqual(len(blocks), len(set(blocks)))
        self.assertEqual(explore.check(doc), [])

    def test_the_gallery_shows_every_card_block_at_every_size(self):
        doc = json.loads((ROOT / "remote" / "examples" / "explore-gallery.json").read_text(encoding="utf-8"))
        shown = {(s["block"], s.get("size")) for s in doc["sections"]}
        for block, sizes in {
            "carousel": ["xs", "s", "m", "l", "xl"], "hero": ["m", "l", "xl"], "banner": ["s", "m", "l"],
            "pair": ["s", "m", "l"], "list": ["s", "m", "l"], "stack": ["s", "m", "l"], "ticker": ["xs", "s", "m"],
            "subjects": ["s", "m", "l"],
        }.items():
            for size in sizes:
                self.assertIn((block, size), shown)
        blocks = {s["block"] for s in doc["sections"]}
        self.assertTrue({"grid", "bento", "single", "text", "countdown", "promo", "spacer", "divider", "web"} <= blocks)

    def test_every_example_in_the_catalogue_passes(self):
        text = (ROOT / "docs" / "explore" / "core.md").read_text(encoding="utf-8")
        examples = re.findall(r"```json\n(.*?)\n```", text, re.S)
        self.assertGreaterEqual(len(examples), 18)
        for example in examples:
            section = json.loads(example)
            # A section, or a part of the document beside the sections
            # (themes, rota, events), checked with the page it sits on.
            if "id" not in section:
                doc = {"sections": [{"id": "cover", "block": "today"}], **section}
                with self.subTest(document=sorted(section)):
                    self.assertEqual(explore.check(doc), [])
                continue
            with self.subTest(section=section["id"]):
                self.assertEqual(explore.check({"sections": [section]}), [])

    def test_the_document_in_docs_remote_passes(self):
        text = (ROOT / "docs" / "REMOTE.md").read_text(encoding="utf-8")
        # Each closes at the indent it opened at: one stands inside a list.
        documents = [json.loads(d) for _, d in re.findall(r"^( *)```json\n(.*?)\n\1```$", text, re.S | re.M)]
        self.assertTrue(any("sections" in d for d in documents))
        for doc in documents:
            if "sections" in doc:
                self.assertEqual(explore.check(doc), [])

    def test_an_example_of_no_part_is_refused(self):
        stray = check.EXAMPLES / "nothing-at-all.json"
        stray.write_text("{}", encoding="utf-8")
        try:
            self.assertTrue(one(check.check_examples(), "is named for no part of the document"))
        finally:
            stray.unlink()


def doc(**parts) -> list[str]:
    return explore.check({"sections": [{"id": "cover", "block": "today"}], **parts})


class ThemesTest(unittest.TestCase):
    """`themes` and `rota`: the themed rows' words, cards, size and colours
    from the server, wherever the rows stand."""

    def test_a_theme_takes_words_cards_size_and_colours(self):
        ids = [a_card(topic="history"), a_card(topic="science")]
        self.assertEqual(
            doc(themes={"origins": {
                "title": {"en": "Where it all began", "it": "Dove è cominciato"},
                "subtitle": "The first time",
                "source": {"ids": ids, "query": {"subjects": ["history"]}},
                "size": "l",
                "style": {"accent": "#B3122E", "tint": "#1E5B3A"},
                "dates": [{"from": "2026-12-20", "until": "2026-12-26", "title": {"en": "Christmas"}}],
            }, "sixty": {"off": True}}, rota={"order": ["origins", "stories"], "perDay": 2}),
            [],
        )

    def test_an_unknown_card_or_a_wrong_field_is_said(self):
        got = doc(themes={
            "origins": {"source": {"ids": ["no-such-card"]}, "size": "xl", "style": {"accent": "red"}},
            "today": {"title": "x"},
            "series": {"source": {"ids": [a_card()]}},
            "stories": {"off": "yes", "dates": [{"from": "2026-12-31", "until": "2026-12-01"}]},
        })
        self.assertTrue(one(got, "themes.origins: card no-such-card is not in tool/cards/bank/"))
        self.assertTrue(one(got, "themes.origins: section 'theme-origins': size 'xl'") or one(got, "size 'xl' is not one of s, m, l"))
        self.assertTrue(one(got, "style.accent` is a colour"))
        self.assertTrue(one(got, "themes.today: is not a themed row"))
        self.assertTrue(one(got, "reads no `source`"))
        self.assertTrue(one(got, "`off` is true or false"))
        self.assertTrue(one(got, "ends before it starts"))

    def test_a_themed_row_placed_on_the_page_takes_a_source_too(self):
        self.assertEqual(problems({"id": "o", "block": "origins", "source": {"ids": [a_card()]}}), [])
        got = problems({"id": "o", "block": "origins", "source": {"shelf": "today"}})
        self.assertTrue(one(got, "names ids, a query or both"))

    def test_a_query_by_genre_and_move(self):
        genre = next(iter(explore.genres()))
        self.assertEqual(problems({"id": "c", "block": "carousel", "source": {"query": {"genres": [genre], "principles": ["sampling"]}}}) and [], [])
        got = problems({"id": "c", "block": "carousel", "source": {"query": {"genres": ["nope"], "principles": ["nope"]}}})
        self.assertTrue(one(got, "which is not a genre of the bank"))
        self.assertTrue(one(got, "which is not a move the bank's cards train"))

    def test_the_rota(self):
        got = doc(rota={"order": ["origins", "today", "origins"], "perDay": 9, "speed": 1})
        self.assertTrue(one(got, "'today', which is not a themed row"))
        self.assertTrue(one(got, "names a row twice"))
        self.assertTrue(one(got, "`perDay` is a whole number from 0 to 6"))
        self.assertTrue(one(got, "`speed` is not read"))

    def test_the_live_document_has_the_structure_and_one_row_off(self):
        live = json.loads((ROOT / "remote" / "explore.json").read_text(encoding="utf-8"))
        # Charts that mislead is off (owner, 21 December 2026), and so is
        # every game (owner, 23 December 2026).
        self.assertEqual(
            {k: v for k, v in live["themes"].items() if not k.startswith("_")},
            {
                **{k: {"off": True} for k in ("how-sure", "sixty", "true-false", "unmask", "what-if")},
                "sharpest": {"seeAll": False},
            },
        )
        games = {"quick-games", "sixty", "how-sure", "unmask"}
        self.assertFalse(games & {s["block"] for s in live["sections"]})
        # One themed row a day, not three (owner, 21 December 2026).
        self.assertEqual({k: v for k, v in live["rota"].items() if not k.startswith("_")},
                         {"perDay": 0, "after": "line-of-day"})
        self.assertEqual(live["events"], [])


class EventsTest(unittest.TestCase):
    CHRISTMAS = {
        "id": "christmas",
        "audience": {"from": "2026-12-20", "until": "2026-12-26"},
        "accent": "#B3122E",
        "tint": "#1E5B3A",
        "banner": {"kicker": {"en": "Christmas week"}, "title": {"en": "Twelve cards of Christmas"}, "art": "snow"},
        "after": "cover",
        "sections": [{"id": "xmas-origins", "block": "origins", "size": "l"}],
        "themes": {"origins": {"title": {"en": "Where Christmas came from"}}},
    }

    def test_christmas_passes(self):
        self.assertEqual(doc(events=[self.CHRISTMAS]), [])

    LINE = {
        "text": "The unexamined life is not worth living.",
        "author": "Plato", "work": "Apology", "year": "c. 399 BC", "translator": "Benjamin Jowett",
        "theme": "thinking", "url": "https://www.gutenberg.org/ebooks/1656",
    }

    def test_a_line_of_the_day_is_added_set_for_a_day_or_taken_away(self):
        built = sorted(explore.built_lines())
        # Every line of the build's is read off its code, whatever its marks.
        self.assertEqual(len(built), (ROOT / "lib/data/day_lines.dart").read_text().count("DayLine(\n    text:"))
        self.assertGreaterEqual(len(built), 60)
        self.assertEqual(doc(lines=[self.LINE, {**self.LINE, "text": "Know thyself.", "on": "2026-12-25"},
                                    {"text": built[0], "off": True, "_": "why it went"}]), [])

    def test_what_is_wrong_with_a_line_of_the_day_is_said(self):
        for line, words in [
            ({**self.LINE, "text": ""}, "is the words"),
            ({**self.LINE, "text": "The unexamined life"}, "ends as a sentence does"),
            ({**self.LINE, "text": "It's not worth living."}, "straight quote mark"),
            ({**self.LINE, "author": " "}, "says who wrote it"),
            ({k: v for k, v in self.LINE.items() if k != "work"}, "says where it was first written"),
            ({**self.LINE, "year": 399}, "says when"),
            ({**self.LINE, "theme": "love"}, "theme: is one of"),
            ({**self.LINE, "url": "http://example.com"}, "a line nobody can check is not published"),
            ({**self.LINE, "on": "25 December"}, "`on` is a day written YYYY-MM-DD"),
            ({**self.LINE, "source": "a friend"}, "'source' is not a key of a line"),
            ({"text": "Nobody ever said this.", "off": True}, "no line of the build says"),
            ({"text": sorted(explore.built_lines())[0], "off": False}, "off: is true"),
        ]:
            with self.subTest(words):
                self.assertTrue(one(doc(lines=[line]), words), doc(lines=[line]))
        self.assertTrue(one(doc(lines=[self.LINE, self.LINE]), "stand twice"))
        twice = [{**self.LINE, "on": "2026-12-25"}, {**self.LINE, "text": "Know thyself.", "on": "2026-12-25"}]
        self.assertTrue(one(doc(lines=twice), "has a line already"))
        self.assertTrue(one(doc(lines=[]), "`lines` is a list"))

    def test_what_is_wrong_with_an_event_is_said(self):
        bad = {**self.CHRISTMAS, "audience": {}, "accent": "red", "after": "nowhere",
               "banner": {"art": "fireworks"}, "sections": [{"id": "cover", "block": "cover"}], "colour": 1}
        got = doc(events=[bad, {"id": "christmas", "audience": {"from": "2027-01-01"}}])
        for fragment in ("names its days", "`accent` is a colour", "`after` names 'nowhere'",
                         "needs `title`", "`art` is one of", "has an id the page uses already",
                         "`colour` is not read", "the id is used twice"):
            self.assertTrue(one(got, fragment), fragment)


if __name__ == "__main__":
    unittest.main()
