"""The cards on the landing page's first screen, written from the bank.

    python3 tool/site/hero_pool.py          # write the pool into site/index.html
    python3 tool/site/hero_pool.py --check  # what the tests run

The first screen deals today's nine from this pool: five on the phone's
shelf, four around it (the script in site/index.html). They are set in type,
as the app sets a card in words: the subject, the question, its three
answers, how hard it is; turned, the answer, its chart where the app draws
one (bars, a split), and the line to keep. No hand drawings: the owner found
the drawn ones looked cheap next to the phone, and asked for questions that
make a reader sharp, set like a magazine's cover, with a clean chart or two.

Each card is a question that asks (pickOne) and is dealt, chosen by eye in
December 2026 for what makes a reader stop and want to answer (a surprising
number, a fact that runs against intuition, an everyday mystery), a few to a
subject, never rote trivia (no what year, who invented, where was it founded:
the owner asked for questions to reason out, not to remember), and leaving out war, politics, death and the grim. Thirteen carry a
chart, so that every day's five have one. Its words are the bank's own,
copied here between `// @pool` and `// /@pool`; nothing is written by hand,
and a card edited in the bank is written again here (or the check fails).
The cards stay in English on the Italian page too, as the app deals them.

And a few drawn ones (PAGES): the owner, seeing only type, asked for some of
the bank's drawn and moving cards too, the best made, and to reason out: the
Earth's orbit round the year, a coin rolling round a coin, a pinhole turning
the Sun upside down. Not hand sketches (those he found cheap) but the
bank's own pages, as polished as anything in the app, chosen by eye in
December 2026 from their pictures, start and end. One is on the phone every
day, in front; never around it. It is shown as the app shows it: first its
picture (web/cards/thumbs/large, published at /cards/thumbs/), then the page
itself (/cards/pages/<id>.html), live and playable, once it is in front and
in sight. Each is written between `// @pages` and `// /@pages`: its id, its
question and what it shows said in words, for a reader who cannot see it.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PAGE = ROOT / 'site' / 'index.html'
BANK = ROOT / 'tool' / 'cards' / 'bank'

IDS = [
    'art-lost-colour-10', 'art-first-photos-7', 'art-famous-fakes-1', 'art-who-gets-in-museums-1', 'art-street-art-1',
    'cinema-hits-6', 'cinema-lighting-7', 'cinema-film-preservation-2',
    'economics-too-good-to-be-true-3', 'economics-loyalty-traps-3', 'economics-averages-that-mislead-2', 'economics-charm-prices-5',
    'food-emulsions-6', 'food-local-or-not-1', 'food-taste-and-smell-2', 'food-meat-2', 'food-food-waste-1',
    'history-straight-lines-8', 'history-old-maps-8',
    'human_body-microbiome-6', 'human_body-digestion-4', 'human_body-circulation-7',
    'language-who-invents-words-2', 'language-how-they-form-5', 'language-words-that-changed-meaning-2',
    'life-starting-again-3', 'life-mornings-2', 'life-practice-that-works-3',
    'maths-paradoxes-6', 'maths-game-theory-7', 'maths-averages-6', 'maths-scaling-7',
    'medicine-hospitals-4', 'medicine-scans-1',
    'music-frequencies-9', 'music-hooks-7', 'music-silence-3',
    'nature-seeing-like-an-animal-3', 'nature-unintended-fixes-2', 'nature-ants-1', 'nature-night-vision-5',
    'philosophy-ship-of-theseus-3', 'philosophy-trust-and-experts-1',
    'pop_culture-trends-3', 'pop_culture-memes-10', 'pop_culture-status-signals-1', 'pop_culture-forums-4', 'pop_culture-fast-fashion-8',
    'psychology-gut-feelings-1', 'psychology-sunk-cost-3', 'psychology-streaks-1',
    'science-averages-3', 'science-energy-1', 'science-pigments-2', 'science-optical-illusions-3', 'science-cherry-picking-2',
    'space-distances-2', 'space-light-years-10', 'space-tides-7', 'space-living-on-mars-1',
    'sport-balls-8', 'sport-streaks-2', 'sport-set-pieces-1',
    'technology-refresh-rates-8', 'technology-limits-3',
    'thinking-h6', 'thinking-s1', 'thinking-z11', 'thinking-z15',
    'weird_facts-odd-fines-3', 'weird_facts-dates-10', 'weird_facts-goosebumps-4',
]

# The drawn ones, as many as the days a round of the pool lasts, so that
# every day has one: one a subject at most but space, the one he asked for.
PAGES = [
    'space-nearest-day', 'maths-coin-rotation-paradox', 'science-pinhole-sun-image',
    'science-hanging-wheel-precession', 'thinking-noisy-tit-for-tat', 'space-dzhanibekov-flip',
    'history-straight-ramp-waste', 'science-light-fields-in-phase',
]

WEB = ROOT / 'web' / 'cards'

BLOCK = re.compile(r'(// @pool\n)(.*?)(\s*// /@pool)', re.S)
PAGES_BLOCK = re.compile(r'(// @pages\n)(.*?)(\s*// /@pages)', re.S)


def card(id_: str) -> dict:
    found = list(BANK.glob(f'*/{id_}.json'))
    if len(found) != 1:
        raise SystemExit(f'{id_}: not in the bank')
    d = json.loads(found[0].read_text())
    if d.get('kind') != 'pickOne' or d.get('mature') or d.get('disabled'):
        raise SystemExit(f'{id_}: not a question the app deals')
    return d


def chart(d: dict) -> str:
    """The card's diagram, where the page can draw it as the app does: bars
    and a split. Any other kind (a line, dots, a tree) the app draws as a
    picture to open, and the page leaves out."""
    g = d.get('diagram') or {}
    q = lambda s: json.dumps(s, ensure_ascii=False)
    num = lambda v: json.dumps(v)
    if g.get('type') == 'bars':
        rows = ', '.join(f'[{q(i["label"])}, {num(i["value"])}{", 1" if i.get("hi") else ""}]' for i in g['items'])
    elif g.get('type') == 'split':
        rows = ', '.join(f'[{q(i["label"])}, {num(i["value"])}{", 1" if i.get("hi") else ""}]' for i in g['parts'])
    else:
        return ''
    return f', g: {{ t: {q(g["type"])}, u: {q(g.get("unit", ""))}, r: [{rows}], n: {q(g.get("caption", ""))} }}'


def line(d: dict) -> str:
    q = lambda s: json.dumps(s, ensure_ascii=False)
    opts = ', '.join(q(o) for o in d['options'])
    return (f'      {{ id: {q(d["id"])}, q: {q(d["question"])}, o: [{opts}], '
            f'c: {d["correct"]}, d: {q(d.get("difficulty", "medium"))}, k: {q(d["move"])}, '
            f'a: {q(d["answer"])}{chart(d)} }}')


def drawn(id_: str) -> dict:
    """A drawn card the phone can show: a page the app deals, its page and
    its picture published beside the bank."""
    found = list(BANK.glob(f'*/{id_}.json'))
    if len(found) != 1:
        raise SystemExit(f'{id_}: not in the bank')
    d = json.loads(found[0].read_text())
    if d.get('kind') != 'page' or d.get('mature') or d.get('disabled'):
        raise SystemExit(f'{id_}: not a drawn card the app deals')
    if (d.get('web') or {}).get('ground'):
        raise SystemExit(f'{id_}: drawn on a ground of its own, not its subject\'s')
    for f in (WEB / 'pages' / f'{id_}.html', WEB / 'thumbs' / 'large' / f'{id_}-front.webp'):
        if not f.is_file():
            raise SystemExit(f'{id_}: no {f.relative_to(ROOT)}')
    return d


def page_line(d: dict) -> str:
    q = lambda s: json.dumps(s, ensure_ascii=False)
    return f'      {{ p: {q(d["id"])}, q: {q(d["question"])}, l: {q(d["web"]["label"])} }}'


def written(page: str) -> str:
    body = ',\n'.join(line(card(i)) for i in IDS)
    m = BLOCK.search(page)
    if not m:
        raise SystemExit('site/index.html: no // @pool block')
    page = page[:m.start(2)] + body + page[m.end(2):]
    body = ',\n'.join(page_line(drawn(i)) for i in PAGES)
    m = PAGES_BLOCK.search(page)
    if not m:
        raise SystemExit('site/index.html: no // @pages block')
    return page[:m.start(2)] + body + page[m.end(2):]


def main(argv: list[str]) -> int:
    page = PAGE.read_text()
    new = written(page)
    if argv == ['--check']:
        if new != page:
            print('the first screen\'s pool is not what the bank says: run tool/site/hero_pool.py')
            return 1
        print('the first screen\'s pool is current')
        return 0
    PAGE.write_text(new)
    print(f'wrote {len(IDS)} cards and {len(PAGES)} drawn ones into {PAGE.relative_to(ROOT)}')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
