"""Says the greys of an icon's ground, from its top edge to its bottom one.

    python3 tool/icons/greys.py picture.png [more.png …]

Read down a column near the left edge, where the A never reaches. Used on the
pictures Icon Composer's own tool draws (.github/workflows/ios-check.yml, the
job `icon`), to set them beside what a phone shows. With each picture goes a
small copy of it as base64, so it can be looked at from the log alone.
"""

import base64
import io
import sys

from PIL import Image


def main():
    for path in sys.argv[1:]:
        img = Image.open(path).convert("RGBA")
        w, h = img.size
        said = []
        for part in (0.06, 0.12, 0.25, 0.4, 0.5, 0.6, 0.75, 0.88, 0.94):
            r, g, b, a = img.getpixel((round(w * 0.12), min(round(h * part), h - 1)))
            said.append(f"{part:.2f}:{r}/{g}/{b}" + ("" if a > 250 else f"({a})"))
        print(path, f"{w}x{h}", " ".join(said))
        small = Image.new("RGB", img.size, (0, 0, 0))
        small.paste(img, mask=img.split()[3])
        out = io.BytesIO()
        small.resize((240, 240), Image.LANCZOS).save(out, "JPEG", quality=90)
        print("base64", path, base64.b64encode(out.getvalue()).decode())


if __name__ == "__main__":
    main()
