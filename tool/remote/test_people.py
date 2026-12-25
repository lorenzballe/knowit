"""What founders read: the live part and its example pass, and what the app
would leave out is named.

    cd tool/remote && python3 -m unittest -q test_people
"""
import unittest

from parts import people

NEW = {"id": "ada", "name": "Ada", "role": {"en": "Wrote it"},
       "picks": [{"book": "sapiens", "where": "A letter", "year": 1990, "url": "https://a.org"}]}


class PeopleTest(unittest.TestCase):
    def test_what_passes(self):
        self.assertEqual(people.check(None), [])
        self.assertEqual(people.check({"people": [NEW], "order": ["ada", "bill-gates"], "hide": ["tobi-lutke"]}), [])

    def test_what_is_named(self):
        def said(**kw):
            return " ".join(people.check({"people": [{**NEW, **kw}]}))
        self.assertIn("is not there", said(photo={"file": "people/none.webp", "author": "a", "licence": "b", "page": "https://c"}))
        self.assertIn("licence", said(photo={"file": "people/bill-gates.jpg", "author": "a", "licence": "", "page": "https://c"}))
        self.assertIn("one book or more", said(picks=[]))
        self.assertIn("a new person needs it", " ".join(people.check({"people": [{"id": "ada"}]})))
        self.assertIn("nobody the app has", " ".join(people.check({"hide": ["no-one"]})))


if __name__ == "__main__":
    unittest.main()
