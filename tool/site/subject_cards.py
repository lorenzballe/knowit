"""Writes the cards the first page shows under each subject (site/assets/subject-cards.json).

On the first page a reader clicks a subject and sees that subject's cards, turned over in
place, as the apps people compare Astute with do. The promise is five really useful things
a day, so the site shows the cards that teach one clear idea and keep it in a line: cards in
words (no drawing to load), with a "what to keep", evergreen, short enough to read on a
card, the practical and the how-it-works first. Six per subject, and how many the subject
has in all.

    python3 tool/site/subject_cards.py           # writes the file from the bank
    python3 tool/site/subject_cards.py --check   # fails if the file is not what it writes
    python3 tool/site/subject_cards.py --out _site/assets/subject-cards.json   # the deploy: from the bank as published
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BANK = ROOT / 'web' / 'cards' / 'v2' / 'cards.json'
OUT = ROOT / 'site' / 'assets' / 'subject-cards.json'
PER_SUBJECT = 6

MOOD = {'practical': 5, 'sober': 2, 'wonder': 2}
HOOK = {'practical': 3, 'mechanism': 3, 'misconception': 2, 'number': 1}


def shown(card):
    """A card the site can show and link to (its /q/ page exists, tool/cards/card_pages.py)."""
    return not card.get('disabled') and not card.get('mature') and card.get('kind') != 'book'


def clean(card):
    return (shown(card) and card.get('kind') in ('read', 'pickOne') and not (card.get('web') or {}).get('page')
            and card.get('move') and card.get('shelf_life', 'evergreen') == 'evergreen'
            and len(card.get('question', '')) <= 78 and 120 <= len(card.get('answer', '')) <= 400
            and len(card['move']) <= 120)


def score(card):
    return (MOOD.get(card.get('mood'), 0) + HOOK.get(card.get('hook'), 0)
            - abs(len(card['answer']) - 260) / 200)


def build():
    cards = json.loads(BANK.read_text(encoding='utf-8'))['cards']
    out = {}
    for topic in sorted({c.get('topic') for c in cards if c.get('topic')}):
        mine = [c for c in cards if c.get('topic') == topic]
        picks = sorted((c for c in mine if clean(c)), key=lambda c: (-score(c), c['id']))[:PER_SUBJECT]
        out[topic] = {
            'count': sum(1 for c in mine if shown(c)),
            'cards': [{'id': c['id'], 'q': c['question'], 'a': c['answer'], 'keep': c['move']} for c in picks],
        }
    return json.dumps(out, ensure_ascii=False, separators=(',', ':')) + '\n'


def main(argv):
    text = build()
    if '--check' in argv:
        if not OUT.exists() or OUT.read_text(encoding='utf-8') != text:
            print(f'{OUT.relative_to(ROOT)} is not what subject_cards.py writes: run it and commit', file=sys.stderr)
            return 1
        return 0
    out = Path(argv[argv.index('--out') + 1]) if '--out' in argv else OUT
    out.write_text(text, encoding='utf-8')
    print(f'wrote {out}')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
