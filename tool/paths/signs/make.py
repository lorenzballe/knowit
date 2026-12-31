#!/usr/bin/env python3
"""Turns what render.py made into what the app reads.

    python3 tool/paths/signs/make.py <dir>      # the PNGs of render.py

Each `<name>.png` is cut to the thing itself, its light set so that every sign
is as lit as the others and goes dark towards its foot, and put in
`web/cards/signs/` under its own name and the first eight characters of its
SHA-256. `remote/paths.json` is told: the `sign` of the path, or of the
chapter ("economics/prices"). The pictures have no colour: the app gives them
their path's (lib/paths/sign.dart), so one does for both themes, and for every
path that has the same chapter. A changed one has another name, so a phone
never goes on showing the one it kept; the old file stays for those that still
hold the old document.

`steps/<name>.png` is a picture of a step that is told: it goes in
`web/cards/steps/`, and its name, printed here, in the screen's `picture`
(remote/steps.json). Then:

    python3 tool/remote/bundle.py
"""
from __future__ import annotations

import hashlib
import sys
from io import BytesIO
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[3]
CARDS = ROOT / "web" / "cards"
SIDE = 960
# How dark the foot is, to the top's one.
FOOT = .42


def read(path: Path) -> np.ndarray:
    """Light and cover, 0 to 1."""
    import cv2  # sixteen bits a channel, which PIL gives up
    im = cv2.imread(str(path), cv2.IMREAD_UNCHANGED).astype(np.float32)
    im /= 65535 if im.max() > 255 else 255
    return np.dstack([im[..., :3].mean(-1), im[..., 3]])


# Where the second cube of the impossible ring stands over the first, of the
# picture's side: under it everywhere else, which is what cannot be.
OVER = [(.3503, .6126), (.45, .584), (.45, .76), (.435, .742), (.4005, .7095), (.3465, .6545), (.3425, .6495),
        (.3418, .6455)]


def ring(first: np.ndarray, second: np.ndarray) -> np.ndarray:
    """weird_facts: the first cube over the last one, and under the next."""
    side, fine = first.shape[0], 4
    mask = Image.new("L", (side * fine, side * fine))
    ImageDraw.Draw(mask).polygon([(x * side * fine, y * side * fine) for x, y in OVER], fill=255)
    held = np.asarray(mask.resize((side, side), Image.LANCZOS)).astype(np.float32)[..., None] / 255
    return first * held + second * (1 - held)


def clear(im: np.ndarray) -> np.ndarray:
    """The grain taken out of what is glass: where the cover is neither all nor
    nothing, and is not an edge."""
    import cv2
    cover = im[..., 1]
    glass = ((cover > .015) & (cover < .97)).astype(np.float32)
    glass = cv2.GaussianBlur((cv2.erode(glass, np.ones((9, 9))) > 0).astype(np.float32), (0, 0), 2)[..., None]
    if glass.mean() < .02:
        return im
    calm = np.dstack([cv2.bilateralFilter(cv2.medianBlur(im[..., i].copy(), 5), 11, .16, 6) for i in (0, 1)])
    return im * (1 - glass) + calm * glass


def finish(im: np.ndarray) -> Image.Image:
    im = clear(im)
    light, cover = im[..., 0], im[..., 1]
    ys, xs = np.nonzero(cover > .02)
    light, cover = (a[ys.min():ys.max() + 1, xs.min():xs.max() + 1] for a in (light, cover))
    h = light.shape[0]
    y = np.linspace(0, 1, h)[:, None]
    down = np.clip((y - .18) / .82, 0, 1)
    light = light * (1 - (1 - FOOT) * down * down * (3 - 2 * down))
    inside = light[cover > .9]
    light = light * (.60 / max(.05, float(np.percentile(inside, 86))))
    # What is brighter than bright is held, not cut.
    light = np.where(light > .7, .7 + .3 * np.tanh((light - .7) / .3), light)
    k = SIDE / max(light.shape)
    grey = Image.fromarray((np.clip(light, 0, 1) * 255 + .5).astype("uint8"))
    mask = Image.fromarray((np.clip(cover, 0, 1) * 255 + .5).astype("uint8"))
    size = tuple(round(v * k) for v in grey.size)
    if k < 1:
        grey, mask = grey.resize(size, Image.LANCZOS), mask.resize(size, Image.LANCZOS)
    return Image.merge("RGBA", (grey, grey, grey, mask))


def made(source: Path) -> dict[str, Image.Image]:
    out = {}
    for f in sorted(source.glob("*.png")):
        if f.stem.endswith("~"):
            continue
        im, other = read(f), f.with_name(f.stem + "~.png")
        out[f.stem.replace("+", "/")] = finish(ring(im, read(other)) if other.exists() else im)
    return out


def main() -> None:
    from put import put_signs  # the document's own hand
    refs = {}
    for name, picture in made(Path(sys.argv[1])).items():
        b = BytesIO()
        picture.save(b, "WEBP", quality=86, method=6, alpha_quality=92)
        data = b.getvalue()
        told = name.startswith("steps/")
        clean = name.removeprefix("steps/").replace("/", "-").replace(".", "-").replace("_", "-")
        ref = f"{'steps' if told else 'signs'}/{clean}-{hashlib.sha256(data).hexdigest()[:8]}.webp"
        (CARDS / ref).parent.mkdir(parents=True, exist_ok=True)
        (CARDS / ref).write_bytes(data)
        if not told:
            refs[name] = ref
        print(f"{ref}  {picture.size[0]}x{picture.size[1]}  {len(data) // 1024} KB")
    put_signs(refs)


if __name__ == "__main__":
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    main()
