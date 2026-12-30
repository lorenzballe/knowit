"""Says the greys of an icon's ground, from its top edge to its bottom one.

    python3 tool/icons/greys.py picture.png [more.png …]
    python3 tool/icons/greys.py --try ios/Runner/AppIcon.icon OUT 43,21,.62 33,13,1 system-dark

The first reads them down a column near the left edge, where the A never
reaches. Used on the pictures Icon Composer's own tool draws
(.github/workflows/ios-check.yml, the job `icon`), to set them beside what a
phone shows. With each picture goes a small copy of it as base64, so it can be
looked at from the log alone.

The second writes a copy of the icon in OUT for each ground named, a plain
grey falling from the first number to the second at that share of the height or
one of iOS's own by name, so several can be drawn side by side before one is
chosen.
"""

import base64
import io
import json
import shutil
import sys
from pathlib import Path

from PIL import Image


def ground(said):
    """`43,21,.62` as Icon Composer writes a gradient, or a name as it is."""
    parts = said.split(",")
    if len(parts) != 3:
        return said
    lit, shade, fall = (float(p) for p in parts)
    grey = lambda v: "srgb:" + ",".join([f"{v / 255:.5f}"] * 3) + ",1.00000"
    return {
        "linear-gradient": [grey(lit), grey(shade)],
        "orientation": {"start": {"x": 0.5, "y": 0}, "stop": {"x": 0.5, "y": fall}},
    }


def trials(icon, out, said):
    for one in said:
        to = Path(out) / (one.replace(",", "_").replace(".", "") + ".icon")
        shutil.rmtree(to, ignore_errors=True)
        shutil.copytree(icon, to)
        doc = json.loads((to / "icon.json").read_text())
        doc["fill-specializations"] = [
            {"value": ground(one)},
            {"appearance": "dark", "value": ground(one)},
        ]
        (to / "icon.json").write_text(json.dumps(doc, indent=2))
        print(to)


def main():
    if sys.argv[1:2] == ["--try"]:
        trials(sys.argv[2], sys.argv[3], sys.argv[4:])
        return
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
