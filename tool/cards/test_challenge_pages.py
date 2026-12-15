import tempfile
import unittest
from pathlib import Path
from unittest import mock

import challenge_pages as cp

BANK = {
    "cards": [
        {"id": "space-x", "topic": "space", "kind": "page", "question": 'Is "dark" <really> dark?',
         "web": {"page": "pages/space-x.html?v=abc", "thumbs": {"front": "thumbs/space-x-front.webp?v=abc"}}},
        {"id": "maths-y", "topic": "maths", "kind": "page", "question": "No picture yet?",
         "web": {"page": "pages/maths-y.html?v=def"}},
        {"id": "art-pick", "topic": "art", "kind": "pickOne", "question": "Which one?",
         "options": ["First", "Second <b>", "Third"], "correct": 1,
         "answer": "The second, because.", "move": "Keep this.", "source": "A book, 1970"},
        {"id": "history-read", "topic": "history", "kind": "read", "question": "Why so?",
         "answer": "Because of that.", "move": "Remember it."},
        {"id": "art-side", "topic": "art", "kind": "debate", "question": "Did it?",
         "sides": ["Yes", "No"], "answer": "One side.", "counterpoint": "The other.", "move": "Either way."},
        {"id": "art-sum", "topic": "art", "kind": "number", "question": "How much?",
         "hint": "Add them up.", "steps": ["One plus one", "Two"], "answer": "Two.", "value": 2, "unit": "apples"},
        {"id": "art-guess", "topic": "art", "kind": "estimate", "question": "Roughly?",
         "value": 5.6, "unit": "tonnes", "withinFactor": 3, "answer": "About 5.6."},
        {"id": "no-question", "topic": "art", "kind": "read"},
        {"id": "art-retired", "topic": "art", "kind": "read", "question": "Taken out?",
         "answer": "Yes.", "disabled": True},
    ]
}


def card(cid: str) -> dict:
    return next(c for c in BANK["cards"] if c["id"] == cid)


class CardPages(unittest.TestCase):
    def test_a_page_for_every_card_and_the_shared_style(self):
        with tempfile.TemporaryDirectory() as d:
            n = cp.write(Path(d), BANK)
            self.assertEqual(n, 7, "every card with a question, but the one taken out")
            for cid in ("space-x", "maths-y", "art-pick", "history-read", "art-side", "art-sum"):
                self.assertTrue((Path(d) / "c" / f"{cid}.html").exists(), cid)
            self.assertFalse((Path(d) / "c" / "no-question.html").exists())
            # A card taken out of the app has no page to be found at.
            self.assertFalse((Path(d) / "c" / "art-retired.html").exists())
            self.assertIn(".card.words", (Path(d) / "c" / "card.css").read_text())
            self.assertIn("Not quite.", (Path(d) / "c" / "card.js").read_text())

    def test_a_page_names_its_short_link_and_offers_the_app(self):
        page = cp.render(card("history-read"))
        self.assertIn('<link rel="canonical" href="https://astutetheapp.com/c/history-read">', page)
        self.assertIn('content="app-id=6806852300, app-argument=https://astutetheapp.com/c/history-read"', page)

    def test_a_drawn_card_plays_inside_and_its_drawing_is_the_preview(self):
        page = cp.render(card("space-x"))
        self.assertIn('<iframe src="/cards/pages/space-x.html?v=abc"', page)
        self.assertIn('content="Is &quot;dark&quot; &lt;really&gt; dark?"', page)
        self.assertIn('og:image" content="https://astutetheapp.com/cards/thumbs/space-x-front.webp?v=abc"', page)
        self.assertIn("summary_large_image", page)
        self.assertIn("--c:#2B5CFF", page)
        # The store links carry the campaign: Google Play's here, Apple's once it is live.
        self.assertIn("referrer=utm_source%3Dchallenge", page)
        self.assertNotIn("card.js", page, "a page plays itself")

    def test_a_drawn_card_without_its_picture_shows_its_subject(self):
        page = cp.render(card("maths-y"))
        self.assertIn('og:image" content="https://astutetheapp.com/cards/og/maths.png"', page)

    def test_a_card_in_words_asks_first_and_answers_behind_a_tap(self):
        page = cp.render(card("art-pick"))
        self.assertIn('<div class="subject"><span class="l-en">ART</span><span class="l-it" lang="it">ARTE</span></div>', page)
        self.assertIn('<h1 class="q">Which one?</h1>', page)
        self.assertIn('data-right="1">Second &lt;b&gt;</button>', page)
        self.assertEqual(page.count('data-right="0"'), 2)
        self.assertIn('<section class="answer" hidden>', page)
        self.assertIn("The second, because.", page)
        self.assertIn("WHAT TO KEEP", page)
        self.assertIn('<span class="l-en">Source</span><span class="l-it" lang="it">Fonte</span> · A book, 1970', page)
        self.assertIn('og:image" content="https://astutetheapp.com/cards/og/art.png"', page)
        self.assertIn("Can you get it?", page)
        self.assertIn('<script src="/c/card.js?v=', page)
        self.assertIn("--c:#FF00A8;--ink:#FFFFFF", page)

    def test_a_read_shows_its_answer_on_a_tap(self):
        page = cp.render(card("history-read"))
        self.assertIn('class="reveal"><span class="l-en">Show the answer</span><span class="l-it" lang="it">Mostra la risposta</span></button>', page)
        self.assertNotIn('class="choices"', page)
        self.assertIn("--ink:#10100C", page, "dark words on history's yellow")

    def test_a_debate_takes_a_side_then_shows_both(self):
        page = cp.render(card("art-side"))
        self.assertEqual(page.count('data-right="side"'), 2)
        self.assertIn("The other side.", page)
        self.assertIn('<p class="verdict"></p>', page)

    def test_a_number_gives_its_hint_and_its_working(self):
        page = cp.render(card("art-sum"))
        self.assertIn('<span class="l-en">Hint</span><span class="l-it" lang="it">Suggerimento</span> · Add them up.', page)
        self.assertIn("<li>One plus one</li>", page)
        self.assertNotIn("<li>Two</li>", page, "the last step is the answer, said once")
        self.assertIn('<form class="guess" data-value="2" data-unit="apples">', page)
        self.assertIn('placeholder="Your guess"', page)
        self.assertNotIn('class="reveal"', page, "a number is guessed, not shown")

    def test_the_page_s_own_words_in_both_languages_the_card_s_in_its_own(self):
        page = cp.render(card("art-pick"))
        # The reader's language picked before anything is drawn, as on every
        # page of the site that holds both.
        self.assertIn(cp.chrome.lang_script("both", "/c/art-pick"), page)
        self.assertLess(page.index("<!-- @lang -->"), page.index("<title>"))
        self.assertIn('html[data-lang="it"] .l-en,html:not([data-lang="it"]) .l-it{display:none!important}', cp.CSS)
        self.assertIn("Un amico ti ha mandato questa carta", page)
        self.assertIn("DA PORTARE CON TE", page)
        self.assertIn("Gratis su Android, e presto su iPhone.", page)
        # The card's own words are the card's, in English.
        self.assertIn('<h1 class="q">Which one?</h1>', page)
        self.assertIn("'Non proprio.'", cp.SCRIPT)
        self.assertIn("'Not quite.'", cp.SCRIPT)

    def test_apple_s_button_leads_to_the_list_while_its_listing_is_not_live(self):
        with mock.patch.object(cp, "APP_STORE_OPEN", False):
            stores = cp.stores()
            self.assertNotIn("apps.apple.com", stores)
            self.assertIn('href="/get#notify"', stores)
            self.assertIn('href="/it/get#notify"', stores)
            self.assertLess(stores.index("Google Play"), stores.index("App Store"))
        with mock.patch.object(cp, "APP_STORE_OPEN", True):
            self.assertIn("https://apps.apple.com/app/id6806852300?ct=challenge", cp.stores())

    def test_an_estimate_counts_a_guess_within_its_factor_as_close(self):
        page = cp.render(card("art-guess"))
        self.assertIn('data-factor="3"', page)

    def test_a_card_and_its_answer_are_set_to_fit_never_to_scroll_inside(self):
        # On a wide screen the card and the answer beside it hold the
        # window's height: the question is sized by the height too, and what
        # either says is set no larger than it holds, on load, on a resize
        # and when the answer opens (tool/site/fit_check.js checks every
        # card of Today's five in a browser).
        self.assertIn("min(3.1vw,5.4vh)", cp.CSS)
        self.assertIn("function fit(box, text, least)", cp.SCRIPT)
        self.assertIn("fit(card, card && card.querySelector('.q'), 18)", cp.SCRIPT)
        self.assertIn("fit(answer, answer.querySelector('.a'), 13)", cp.SCRIPT)
        self.assertIn("block: 'nearest'}); fitAll(); }", cp.SCRIPT)
        self.assertIn("window.addEventListener('resize', fitAll)", cp.SCRIPT)


if __name__ == "__main__":
    unittest.main()
