"""The cards on the landing page's first screen, written from the bank.

    python3 tool/site/hero_pool.py          # write the pool into site/assets/pile.js
    python3 tool/site/hero_pool.py --check  # what the tests run

The phone at the top of the page deals five of these at every visit, by
chance, and plays them as the app does: the card's own page
(/cards/pages/<id>.html), live, touched and thrown away (site/assets/pile.js).

All of them are drawn cards the owner kept on 28 December 2026, when every
drawn card was put to them one by one (docs/cards/scelte-owner.json): a card
thrown out there never stands here. Cards in words are not here either: the
phone showed eighty of them until 29 December 2026, and a first screen is for
the ones made to be touched. Of the sixty-one kept, ten are left out: three
only for grown-ups, and seven on politics, drugs, slot machines, terror or a
birth, which are for a reader who has chosen the app, not for whoever opens a
page.

Beside its question each card says what a finger moves on its page, so that
the phone knows whose the finger is and where the page may still be scrolled:

    tap  nothing: every touch but a tap is the pile's
    x    something that goes along the line, or is held down: going up or
         down there still scrolls the site
    xy   something that goes any way: a finger there never scrolls the site

Its words are the bank's own, copied between `// @pool` and `// /@pool`;
nothing is written by hand, and a card edited in the bank is written again
here (or the check fails). The cards stay in English on the Italian page too,
as the app deals them.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCRIPT = ROOT / 'site' / 'assets' / 'pile.js'
BANK = ROOT / 'tool' / 'cards' / 'bank'
WEB = ROOT / 'web' / 'cards'
KEPT = ROOT / 'docs' / 'cards' / 'scelte-owner.json'

CARDS = {
    'art-turn-the-ambassadors': 'x',
    'economics-home-or-office': 'tap',
    'food-cut-the-farmland': 'xy',
    'food-shark-fin-soup': 'tap',
    'history-caesar-cipher-wheel': 'xy',
    'human_body-dream-switch': 'x',
    'human_body-egg-breaks-spell': 'tap',
    'human_body-radiation-breaks-dna': 'x',
    'life-jerks-dont-climb': 'tap',
    'maths-knot-tricolorability': 'tap',
    'maths-mercator-russia': 'xy',
    'maths-sandpile-any-size': 'tap',
    'maths-stack-the-books': 'x',
    'maths-two-tiles-never': 'tap',
    'medicine-eclipse-blind-spot': 'x',
    'medicine-headline-18-percent': 'tap',
    'music-piano-1': 'x',
    'nature-glass-co2-savings': 'tap',
    'nature-longest-straw': 'xy',
    'philosophy-erase-the-dream': 'xy',
    'philosophy-zeno-4': 'tap',
    'psychology-e-on-forehead': 'tap',
    'psychology-effort-means-learning': 'tap',
    'psychology-midas-touch': 'xy',
    'psychology-seven-percent': 'tap',
    'psychology-spotlight': 'x',
    'psychology-status-leverage': 'x',
    'psychology-the-open-door': 'x',
    'psychology-who-holds-wheel': 'x',
    'science-gravel-third-friction': 'tap',
    'science-kepler-water-units': 'tap',
    'science-knotted-molecule': 'x',
    'science-quasi-crystal-icosahedrons': 'x',
    'science-rock-restoration': 'xy',
    'space-gps-relativity-clocks': 'xy',
    'space-graphene-space-elevator': 'x',
    'space-gravity-delay': 'tap',
    'sport-ancient-2': 'tap',
    'technology-induction-magnetic-field': 'xy',
    'technology-louvre-blind-spots': 'tap',
    'technology-messina-record-span': 'x',
    'technology-micromouse-diagonal-cut-15': 'xy',
    'technology-micromouse-navigation-speed': 'x',
    'technology-rotor-sail': 'tap',
    'thinking-confusion-helps-memory': 'x',
    'thinking-eyes-dont-tell': 'tap',
    'thinking-random-end-cooperation': 'tap',
    'thinking-the-blame-trap': 'x',
    'weird_facts-air-holds-you-up': 'x',
    'weird_facts-covered-ferris-wheel': 'x',
    'weird_facts-marble-football-fields': 'xy',
}

# The ones a visit can open on: one look, and there is something to do.
FIRST = {
    'art-turn-the-ambassadors', 'economics-home-or-office', 'food-cut-the-farmland',
    'history-caesar-cipher-wheel', 'maths-stack-the-books', 'medicine-headline-18-percent',
    'philosophy-erase-the-dream', 'psychology-midas-touch', 'sport-ancient-2',
}

# The pages drawn on a paper of their own, which the bank does not say: the
# colour their picture has at its edge.
PAPER = {
    'science-gravel-third-friction': '#EEE3C7',
    'science-kepler-water-units': '#E8EEF2',
    'technology-messina-record-span': '#E7F0F0',
}

BLOCK = re.compile(r'(// @pool\n)(.*?)(\s*// /@pool)', re.S)


def drawn(id_: str) -> dict:
    """A drawn card the phone can show: one the app deals and the owner kept,
    its page and its picture published beside the bank."""
    found = list(BANK.glob(f'*/{id_}.json'))
    if len(found) != 1:
        raise SystemExit(f'{id_}: not in the bank')
    d = json.loads(found[0].read_text())
    if not d.get('web') or d.get('mature') or d.get('disabled'):
        raise SystemExit(f'{id_}: not a drawn card the app deals')
    if id_ not in json.loads(KEPT.read_text())['loved']:
        raise SystemExit(f'{id_}: not one the owner kept')
    for f in (WEB / 'pages' / f'{id_}.html', WEB / 'thumbs' / 'large' / f'{id_}-front.webp'):
        if not f.is_file():
            raise SystemExit(f'{id_}: no {f.relative_to(ROOT)}')
    return d


def line(d: dict) -> str:
    q = lambda s: json.dumps(s, ensure_ascii=False)
    question = d['question'].replace("'", '’')
    ground = PAPER.get(d['id']) or d['web'].get('ground')
    return (f'    {{ id: {q(d["id"])}, s: {q(d["topic"])}, m: {q(CARDS[d["id"]])}'
            + (f', c: {q(ground.upper())}' if ground else '')
            + (', first: 1' if d['id'] in FIRST else '')
            + f', q: {q(question)} }},')


def written(script: str) -> str:
    m = BLOCK.search(script)
    if not m:
        raise SystemExit('site/assets/pile.js: no // @pool block')
    return script[:m.start(2)] + '\n'.join(line(drawn(i)) for i in CARDS) + script[m.end(2):]


def main(argv: list[str]) -> int:
    script = SCRIPT.read_text()
    new = written(script)
    if argv == ['--check']:
        if new != script:
            print('the first screen\'s cards are not what the bank says: run tool/site/hero_pool.py')
            return 1
        print('the first screen\'s cards are current')
        return 0
    SCRIPT.write_text(new)
    print(f'wrote {len(CARDS)} cards into {SCRIPT.relative_to(ROOT)}')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
