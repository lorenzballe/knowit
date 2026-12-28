"""The app's pictures on the site, made from what tool/site_shots.dart takes.

    SHOTS=/some/folder flutter test tool/site_shots.dart --update-goldens
    python3 tool/site/shots.py /some/folder

    SHOTS=/other/folder LANG_SHOT=it flutter test tool/site_shots.dart --update-goldens
    python3 tool/site/shots.py /other/folder it

The camera photographs an iPhone 16 Pro, 402 by 874 points at three pixels a
point (1206 by 2622); the site shows each picture in a phone of its own drawn
in CSS (site/assets/landing.css, .device), 290 pixels across at the most, so
840 by 1826 is about three pixels for each one it is shown at, and each
picture stays around 100 kB: one with much grain in it is pressed a little
harder until it does. The day as it is sent (share-day.png, 1080
across) is shown flat, and kept at two thirds of its size.

Each picture is written under the name the pages use (SHOTS below), as WebP;
a name the camera has no picture for is left as it is. Pictures of the app in
another language go under site/assets/<lang>/, where that language's pages
(tool/site/i18n.py) take them in place of the English ones.
"""
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
ASSETS = ROOT / 'site' / 'assets'

# The camera's name for each picture, the site's name for it, and its size.
PHONE = (840, 1826)
SHOTS = {
    'today': ('app-today', PHONE),
    'answer': ('app-flipped', PHONE),
    'answer-words': ('app-words', PHONE),
    'sure': ('app-sure', PHONE),
    'deeper': ('app-deeper', PHONE),
    'done': ('app-day-done', PHONE),
    'explore': ('app-explore', PHONE),
    'learn': ('app-learn', PHONE),
    'books': ('app-books', PHONE),
    'path': ('app-path', PHONE),
    'subject': ('app-subject', PHONE),
    'explore-news': ('app-news', PHONE),
    'journey': ('app-journey', PHONE),
    'level': ('app-level', PHONE),
    'profile': ('app-profile', PHONE),
    'share-day': ('share-day', (720, 900)),
}
# And the welcome, from tool/welcome_shots.dart (LOOKS=mix, the look that
# ships) taken into the same folder: its first scene, and the one of the
# twenty subjects. The phone is a little narrower, so each is cut to the
# site's shape before it is made smaller.
WELCOME = {
    '0': 'app-welcome',
    '1': 'app-mix',
}


def save(picture: Image.Image, out: Path) -> None:
    """[picture] as WebP, pressed no harder than its weight asks for."""
    for quality in (82, 78, 74, 70, 66):
        picture.save(out, 'WEBP', quality=quality, method=6)
        if out.stat().st_size <= 105 * 1024:
            return


def main(argv: list[str]) -> int:
    if len(argv) not in (1, 2):
        print(__doc__, file=sys.stderr)
        return 2
    shots = Path(argv[0])
    into = ASSETS / argv[1] if len(argv) == 2 else ASSETS
    into.mkdir(parents=True, exist_ok=True)
    made = []
    for shot, (name, size) in SHOTS.items():
        src = shots / f'{shot}.png'
        if not src.exists():
            continue
        picture = Image.open(src).convert('RGB').resize(size, Image.LANCZOS)
        out = into / f'{name}.webp'
        save(picture, out)
        made.append(f'{out.relative_to(ROOT)} ({out.stat().st_size // 1024} kB)')
    for scene, name in WELCOME.items():
        found = sorted(shots.glob(f'welcome-*-mix-{scene}-rest.png'))
        if not found:
            continue
        picture = Image.open(found[0]).convert('RGB')
        w, h = picture.size
        keep = round(h * PHONE[0] / PHONE[1])
        picture = picture.crop(((w - keep) // 2, 0, (w - keep) // 2 + keep, h)).resize(PHONE, Image.LANCZOS)
        out = into / f'{name}.webp'
        save(picture, out)
        made.append(f'{out.relative_to(ROOT)} ({out.stat().st_size // 1024} kB)')
    print('\n'.join(made) or 'no pictures in ' + str(shots))
    return 0 if made else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
