"""The courses' covers on the landing page, made from the ones the app shows.

    python3 tool/site/covers.py

The app's covers (web/cards/courses/covers/, named with a hash of what they
are, tool/courses) are 800 across; the page shows six of them in an arc, 250
across at the most, so 560 is more than two pixels for each one. Written as
site/assets/covers/<course>.webp, the names without the hash, so that a cover
drawn again only has to be made again here.
"""
import json
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'site' / 'assets' / 'covers'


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


if __name__ == '__main__':
    main()
