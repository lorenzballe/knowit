#!/usr/bin/env python3
"""Teaches the two typefaces to set quotes the way a book does.

Everything the app shows is typed with the keyboard's straight ' and ": the
cards, the courses, the thirteen languages, the remote document. Rewriting the
words would change what the recordings, the search and the tests are keyed by,
and the next text would come straight again. So the typeface does it: a rule
inside Fraunces and Figtree draws the turned quote for the straight one, by
what stands beside it. The text itself never changes.

    python3 tool/fonts/quotes.py            add the rule to every copy (FONTS)
    python3 tool/fonts/quotes.py --check    shape the cases below, with HarfBuzz

The copies are the app's, the drawn cards' (docs/cards/kit) and the site's. A
new copy of a typeface needs the first command again; a file that has the rule
is left as it is. It needs fonttools and brotli, and the check uharfbuzz; what
the app draws is held by test/quotes_test.dart. Both typefaces are under the
SIL Open Font License, neither with a reserved name, so a changed copy keeps it.
"""
import argparse
import io
import sys
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FONTS = [ROOT / f for f in (
    "assets/fonts/Fraunces.ttf",
    "assets/fonts/Figtree.ttf",
    "docs/cards/kit/fonts/Fraunces.woff2",
    "docs/cards/kit/fonts/FrauncesItalic-latin.woff2",
    "docs/cards/kit/fonts/Figtree.woff2",
    "site/assets/fonts/fraunces-latin.woff2",
    "site/assets/fonts/figtree-latin.woff2",
)]
MARK = "; straight quotes set by tool/fonts/quotes.py"

# What a quote opens after: a space, a bracket, a dash, another opening quote.
OPENERS = " \u00a0\u2002\u2003\u2009\u200a\u202f([{¿¡–—/=“‘«‹„‚"
# What may come first inside a quote, besides a letter or a digit.
FIRST = "$€£¥#@…¿¡([{"
# What ends a word.
AFTER = " \u00a0\u202f.,;:!?…)]}–—-"

# Typed, and how it must look. The same cases as test/quotes_test.dart.
CASES = [
    ("don't", "don’t"),
    ("It's a circle", "It’s a circle"),
    ("l'idea, dell'arte", "l’idea, dell’arte"),
    ("Astute'un", "Astute’un"),
    ("the students' names", "the students’ names"),
    ("the painter's 'Impression', twice", "the painter’s ‘Impression’, twice"),
    ("'Potatoes': the fries", "‘Potatoes’: the fries"),
    ("'small' is", "‘small’ is"),
    ("'About 2%': the fee", "‘About 2%’: the fee"),
    ("'30% off'", "‘30% off’"),
    ("a '3 nm' chip", "a ‘3 nm’ chip"),
    ("the late '80s, Italia '90, Black '47 and", "the late ’80s, Italia ’90, Black ’47 and"),
    ("rock 'n' roll", "rock ’n’ roll"),
    ("give 'em time", "give ’em time"),
    ('"Compared to what?" is', "“Compared to what?” is"),
    ('He said "no."', "He said “no.”"),
    ('("Fine")', "(“Fine”)"),
    ('the "\'70% chance\' trap"', "the “‘70% chance’ trap”"),
    ("'\"Art\", they said'", "‘“Art”, they said’"),
    ("in 1987's film", "in 1987’s film"),
    # A run that starts after a word set in another style.
    ("'s work", "’s work"),
    ("'re wrong", "’re wrong"),
    ("', he said", "’, he said"),
    ('", he said', "”, he said"),
    # Minutes and seconds stay as typed, and so does a quote all alone, which
    # says nothing of the side it stands on.
    ("4'33\" of silence", "4'33\" of silence"),
    ('"', '"'),
]


def classes(font):
    """The glyphs of each kind, every drawn variant of a letter included."""
    cmap = font.getBestCmap()
    order = font.getGlyphOrder()
    base = {}
    for name in order:
        base.setdefault(name.split(".")[0] or name, []).append(name)

    def of(chars):
        return {g for c in chars if ord(c) in cmap for g in base.get(cmap[ord(c)].split(".")[0], [cmap[ord(c)]])}

    letters = {g for code, name in cmap.items() if unicodedata.category(chr(code))[0] == "L"
               for g in base.get(name.split(".")[0], [name])}
    letters |= {g for g in order if "_" in g.split(".")[0] and g[0].isalpha()}
    digits = of("0123456789")
    openers = of(OPENERS)
    quotes = {cmap[ord("'")], cmap[ord('"')]}
    letters -= openers | digits | quotes
    return {
        "OPEN": openers,
        "LETTER": letters,
        "DIGIT": digits,
        "FIRST": (letters | digits | of(FIRST)) - quotes,
        "AFTER": of(AFTER),
        "ANY": set(order) - openers - {".notdef"},
        "S": of("s"), "N": of("n"), "E": of("e"), "M": of("m"), "T": of("t"),
        "I": of("i"), "L": of("l"), "R": of("r"), "V": of("v"),
    }


def rules(font):
    cmap = font.getBestCmap()
    order = {g: i for i, g in enumerate(font.getGlyphOrder())}
    out = ["languagesystem DFLT dflt;", "languagesystem latn dflt;"]
    for name, glyphs in classes(font).items():
        # Written with a backslash, so that no glyph name reads as a keyword.
        out.append(f"@{name} = [{' '.join(chr(92) + g for g in sorted(glyphs, key=order.get))}];")
    one, two, left, right, opened, closed = (cmap[ord(c)] for c in "'\"‘’“”")
    out.append(f"""
lookup Opened {{ sub {one} by {left}; sub {two} by {opened}; }} Opened;
lookup Closed {{ sub {one} by {right}; sub {two} by {closed}; }} Closed;

lookup Doubles {{
  ignore sub @DIGIT {one} @DIGIT @DIGIT {two}';
  sub @OPEN {two}' lookup Opened;
  sub {one} {two}' lookup Opened @FIRST;
  sub \\.notdef {two}' lookup Opened @FIRST;
  sub @ANY {two}' lookup Closed;
  sub \\.notdef {two}' lookup Closed;
  sub {two}' lookup Opened [@FIRST {one}];
  sub {two}' lookup Closed @AFTER;
}} Doubles;

lookup Singles {{
  ignore sub @DIGIT {one}' @DIGIT;
  sub @OPEN {one}' lookup Closed @DIGIT @DIGIT [@AFTER @S];
  sub @OPEN {one}' lookup Closed @N {one};
  sub @OPEN {one}' lookup Closed @E @M @AFTER;
  sub @OPEN {one}' lookup Closed @T @I @L @AFTER;
  sub @OPEN {one}' lookup Opened;
  sub \\.notdef {one}' lookup Opened [@FIRST {opened}];
  sub @ANY {one}' lookup Closed;
  sub \\.notdef {one}' lookup Closed;
  sub {one}' lookup Closed @DIGIT @DIGIT @S;
  sub {one}' lookup Opened @S @LETTER;
  sub {one}' lookup Closed @S;
  sub {one}' lookup Closed @R @E @AFTER;
  sub {one}' lookup Closed @L @L @AFTER;
  sub {one}' lookup Closed @V @E @AFTER;
  sub {one}' lookup Opened [@FIRST {opened}];
  sub {one}' lookup Closed;
}} Singles;

feature ccmp {{ lookup Doubles; lookup Singles; }} ccmp;
""")
    return "\n".join(out)


def moved(node, by, seen):
    """Every lookup [node] calls, [by] places further down the list."""
    if isinstance(node, list):
        for x in node:
            moved(x, by, seen)
    elif hasattr(node, "__dict__") and id(node) not in seen:
        seen.add(id(node))
        if type(node).__name__ == "SubstLookupRecord":
            node.LookupListIndex += by
        for x in list(vars(node).values()):
            moved(x, by, seen)


def teach(path):
    from fontTools.feaLib.builder import addOpenTypeFeaturesFromString
    from fontTools.ttLib import TTFont
    from fontTools.ttLib.tables import otTables

    font = TTFont(path, recalcTimestamp=False)
    versions = [r for r in font["name"].names if r.nameID == 5]
    if any(MARK in str(r) for r in versions):
        return False

    own = TTFont(path)
    addOpenTypeFeaturesFromString(own, rules(own), tables=["GSUB"])
    new, old = own["GSUB"].table, font["GSUB"].table
    ours = next(r.Feature.LookupListIndex for r in new.FeatureList.FeatureRecord)
    first = len(old.LookupList.Lookup)
    moved(new.LookupList.Lookup, first, set())
    old.LookupList.Lookup += new.LookupList.Lookup
    old.LookupList.LookupCount = len(old.LookupList.Lookup)
    ours = [i + first for i in ours]

    # Into the ccmp each language already has, or a new one: that feature is
    # never switched off, not even by letter spacing.
    records = old.FeatureList.FeatureRecord
    systems = [s for r in old.ScriptList.ScriptRecord
               for s in [r.Script.DefaultLangSys, *(x.LangSys for x in r.Script.LangSysRecord)] if s]
    done, fresh = set(), None
    for system in systems:
        had = [i for i in system.FeatureIndex if records[i].FeatureTag == "ccmp"]
        if not had:
            if fresh is None:
                record = otTables.FeatureRecord()
                record.FeatureTag = "ccmp"
                record.Feature = otTables.Feature()
                record.Feature.FeatureParams = None
                record.Feature.LookupListIndex = list(ours)
                records.append(record)
                fresh = len(records) - 1
            system.FeatureIndex.append(fresh)
            continue
        for i in had:
            if i not in done:
                done.add(i)
                records[i].Feature.LookupListIndex += ours

    # The list of features is kept in order of name, and all that points into
    # it follows.
    turn = sorted(range(len(records)), key=lambda i: (records[i].FeatureTag, i))
    place = {was: now for now, was in enumerate(turn)}
    old.FeatureList.FeatureRecord = [records[i] for i in turn]
    old.FeatureList.FeatureCount = len(records)
    for system in systems:
        system.FeatureIndex = sorted(place[i] for i in system.FeatureIndex)
        system.FeatureCount = len(system.FeatureIndex)
        if system.ReqFeatureIndex != 0xFFFF:
            system.ReqFeatureIndex = place[system.ReqFeatureIndex]
    variations = getattr(old, "FeatureVariations", None)
    for record in variations.FeatureVariationRecord if variations else []:
        for swap in record.FeatureTableSubstitution.SubstitutionRecord:
            swap.FeatureIndex = place[swap.FeatureIndex]
            assert old.FeatureList.FeatureRecord[swap.FeatureIndex].FeatureTag != "ccmp"
        record.FeatureTableSubstitution.SubstitutionRecord.sort(key=lambda s: s.FeatureIndex)

    for record in versions:
        record.string = str(record) + MARK
    font.save(path)
    return True


def check(path):
    import uharfbuzz as hb

    from fontTools.ttLib import TTFont

    # HarfBuzz reads no compressed font: the check opens it first.
    plain = io.BytesIO()
    opened = TTFont(path)
    opened.flavor = None
    opened.save(plain)
    face = hb.Face(plain.getvalue())
    font = hb.Font(face)

    def shaped(text):
        buffer = hb.Buffer()
        buffer.add_str(text)
        buffer.guess_segment_properties()
        hb.shape(font, buffer)
        return [(font.glyph_to_string(i.codepoint), p.x_advance)
                for i, p in zip(buffer.glyph_infos, buffer.glyph_positions)]

    wrong = 0
    for typed, wanted in CASES:
        got, want = [g for g, _ in shaped(typed)], None
        # What must stay as typed is compared by its glyphs' names.
        if typed == wanted:
            ok = got.count("quotesingle") == typed.count("'") and got.count("quotedbl") == typed.count('"')
        else:
            want = shaped(wanted)
            ok = shaped(typed) == want
        if not ok:
            wrong += 1
            print(f"{path.name}: {typed!r} is drawn {got}")
    print(f"{path.name}: {len(CASES) - wrong} of {len(CASES)} as a book sets them")
    return wrong


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--check", action="store_true")
    parser.add_argument("fonts", nargs="*", type=Path)
    args = parser.parse_args()
    paths = args.fonts or FONTS
    if args.check:
        sys.exit(1 if sum(check(p) for p in paths) else 0)
    for path in paths:
        print(f"{path.name}: {'the rule is in' if teach(path) else 'has the rule already'}")


if __name__ == "__main__":
    main()
