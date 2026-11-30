"""The plain cards' pictures on the landing page's phone, from what
tool/site_plain_shots.dart takes.

    SHOTS=/some/folder flutter test tool/site_plain_shots.dart --update-goldens
    python3 tool/site/plain_shots.py /some/folder

Each <id>-front.png the camera wrote becomes site/assets/plain/<id>-front.webp,
915 by 1515 like a drawn card's large picture, and well under 100 kB.
"""
import sys
from pathlib import Path

from PIL import Image

OUT = Path(__file__).resolve().parents[2] / 'site' / 'assets' / 'plain'


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for png in sorted(Path(sys.argv[1]).glob('*-front.png')):
        target = OUT / (png.stem + '.webp')
        Image.open(png).convert('RGB').save(target, 'WEBP', quality=82, method=6)
        print(target.name, target.stat().st_size // 1024, 'kB')


if __name__ == '__main__':
    main()
