"""The cards on the landing page's first screen, written from the bank.

    python3 tool/site/hero_pool.py          # write the pool into site/index.html
    python3 tool/site/hero_pool.py --check  # what the tests run

The first screen deals today's nine from this pool: five on the phone's
shelf, four around it (the script in site/index.html). They are set in type,
as the app sets a card in words: the subject, the question, its three
answers, how hard it is; turned over, the right one and the line to keep. No drawings: the
owner found the drawn ones looked cheap next to the phone, and asked for
questions that make a reader sharp, set like a magazine's cover.

Each card is a question that asks (pickOne) and is dealt, chosen by eye in
December 2026 for what makes a reader stop and wonder, a few to a subject,
leaving out war, politics, death and the grim. Its words are the bank's own,
copied here between `// @pool` and `// /@pool`; nothing is written by hand,
and a card edited in the bank is written again here (or the check fails).
The cards stay in English on the Italian page too, as the app deals them.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PAGE = ROOT / 'site' / 'index.html'
BANK = ROOT / 'tool' / 'cards' / 'bank'

IDS = [
    'art-lost-colour-10', 'art-mummy-brown-4', 'art-ultramarine-8', 'art-famous-fakes-1',
    'cinema-destroyed-8', 'cinema-miniatures-9', 'cinema-rediscovered-3', 'cinema-lighting-7',
    'economics-geography-2', 'economics-too-good-to-be-true-3', 'economics-silk-roads-4', 'economics-loyalty-traps-3',
    'food-emulsions-6', 'food-crust-5', 'food-local-or-not-1', 'food-taste-and-smell-2',
    'history-straight-lines-8', 'history-the-fall-2', 'history-cathedrals-9',
    'human_body-grey-hair-4', 'human_body-microbiome-6', 'human_body-digestion-4', 'human_body-circulation-7',
    'language-false-origins-3', 'language-latin-roots-8', 'language-brand-names-2', 'language-words-that-changed-meaning-2',
    'life-starting-again-3', 'life-mornings-2', 'life-practice-that-works-3',
    'maths-paradoxes-6', 'maths-logic-4', 'maths-averages-6', 'maths-scaling-7',
    'medicine-blood-tests-3', 'medicine-hospitals-4', 'medicine-scans-1',
    'music-frequencies-9', 'music-hooks-7', 'music-techno-5', 'music-silence-3',
    'nature-seeing-like-an-animal-3', 'nature-unintended-fixes-2', 'nature-ants-1', 'nature-night-vision-5',
    'philosophy-science-1', 'philosophy-ship-of-theseus-3', 'philosophy-trust-and-experts-1',
    'pop_culture-denim-10', 'pop_culture-memes-10', 'pop_culture-status-signals-1', 'pop_culture-forums-4',
    'psychology-gut-feelings-1', 'psychology-sunk-cost-3', 'psychology-insomnia-4',
    'science-averages-3', 'science-energy-1', 'science-pigments-2', 'science-optical-illusions-3',
    'space-distances-2', 'space-star-death-1', 'space-tides-7',
    'sport-ancient-3', 'sport-balls-8', 'sport-streaks-2',
    'technology-refresh-rates-8', 'technology-telephones-9', 'technology-limits-3',
    'thinking-h6', 'thinking-s1', 'thinking-z11', 'thinking-z15',
    'weird_facts-names-8', 'weird_facts-dates-10', 'weird_facts-ghost-towns-8', 'weird_facts-goosebumps-4',
]

BLOCK = re.compile(r'(// @pool\n)(.*?)(\s*// /@pool)', re.S)


def card(id_: str) -> dict:
    found = list(BANK.glob(f'*/{id_}.json'))
    if len(found) != 1:
        raise SystemExit(f'{id_}: not in the bank')
    d = json.loads(found[0].read_text())
    if d.get('kind') != 'pickOne' or d.get('mature') or d.get('disabled'):
        raise SystemExit(f'{id_}: not a question the app deals')
    return d


def line(d: dict) -> str:
    q = lambda s: json.dumps(s, ensure_ascii=False)
    opts = ', '.join(q(o) for o in d['options'])
    return (f'      {{ id: {q(d["id"])}, q: {q(d["question"])}, o: [{opts}], '
            f'c: {d["correct"]}, d: {q(d.get("difficulty", "medium"))}, k: {q(d["move"])} }}')


def written(page: str) -> str:
    body = ',\n'.join(line(card(i)) for i in IDS)
    m = BLOCK.search(page)
    if not m:
        raise SystemExit('site/index.html: no // @pool block')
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
    print(f'wrote {len(IDS)} cards into {PAGE.relative_to(ROOT)}')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
