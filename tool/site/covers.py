"""The covers on the landing page, the courses' and the books', made from the
ones the app shows.

    python3 tool/site/covers.py

The app's covers (web/cards/courses/covers/, named with a hash of what they
are, tool/courses) are 800 across; the page shows six of them in an arc, 250
across at the most, so 560 is more than two pixels for each one. Written as
site/assets/covers/<course>.webp, the names without the hash, so that a cover
drawn again only has to be made again here.

The books' are the publishers' own (web/cards/covers/, where each comes from
is in its SOURCES.json), eleven of the app's fifty-six in the row behind the
courses, 180 across at the most: site/assets/covers/books/<book>.webp, 360
across. BOOKS is their order from left to right; the page names the same
ones (test_site.py checks it does).
"""
import json
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'site' / 'assets' / 'covers'

# The middle ones are all a phone shows: the best known, light or bright, over
# the courses' deep blues.
BOOKS = [
    'the-selfish-gene', 'gut', 'shoe-dog', 'sapiens', 'weapons-of-math-destruction',
    'atomic-habits', 'zero-to-one', 'thinking-in-bets', 'thinking-fast-and-slow',
    'range', 'cosmos',
]


def main() -> None:
    courses = json.loads((ROOT / 'web/courses/courses.json').read_text())
    OUT.mkdir(parents=True, exist_ok=True)
    for course in courses.get('courses', courses):
        picture = Image.open(ROOT / 'web/cards' / course['front']).convert('RGB')
        width = 560
        height = round(picture.height * width / picture.width)
        out = OUT / f"{course['id']}.webp"
        picture.resize((width, height), Image.LANCZOS).save(out, 'WEBP', quality=80, method=6)
        print(out.relative_to(ROOT), out.stat().st_size // 1024, 'kB', width, height)
    (OUT / 'books').mkdir(exist_ok=True)
    for book in BOOKS:
        picture = Image.open(ROOT / 'web/cards/covers' / f'{book}.jpg').convert('RGB')
        out = OUT / 'books' / f'{book}.webp'
        picture.resize((360, 540), Image.LANCZOS).save(out, 'WEBP', quality=82, method=6)
        print(out.relative_to(ROOT), out.stat().st_size // 1024, 'kB')


if __name__ == '__main__':
    main()
