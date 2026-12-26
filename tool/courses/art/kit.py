"""What every drawing of the courses is made with: shapes, light, and a few
things that come back (stars, hills, clouds, water).

A scene is 390 by 430. Its object stands between 100 and 340 from the top:
above it the phone's clock, under it the lesson's name; a row crops it to a
square, so nothing that matters touches the sides. One light a scene, from
one place, and every shape is lit from there. No text, no outlines, no rings.
"""

import math
import random

from press import press

W, H = 390, 430


def f(x):
    """A number as short as it can be written."""
    s = f"{x:.1f}"
    return s[:-2] if s.endswith(".0") else s


def pts(ps):
    return " ".join(f"{f(x)},{f(y)}" for x, y in ps)


class Art:
    def __init__(self, w=W, h=H):
        self.w, self.h, self.defs, self.body = w, h, [], []

    # ── Paint ────────────────────────────────────────────────────────────
    def _stops(self, stops):
        n = len(stops) - 1
        out = []
        for i, s in enumerate(stops):
            c, a, at = s if isinstance(s, tuple) and len(s) == 3 else (*s, i / n) if isinstance(s, tuple) else (s, 1, i / n)
            op = "" if a == 1 else f' stop-opacity="{a}"'
            out.append(f'<stop offset="{round(at, 3)}" stop-color="{c}"{op}/>')
        return "".join(out)

    def lin(self, *stops, a=90, box=None):
        """A gradient along [a] degrees (90 is downwards); a stop is a colour,
        (colour, opacity) or (colour, opacity, place)."""
        i = f"g{len(self.defs)}"
        r = math.radians(a)
        dx, dy = math.cos(r) / 2, math.sin(r) / 2
        if box:
            x1, y1, x2, y2 = box
            at = f'gradientUnits="userSpaceOnUse" x1="{f(x1)}" y1="{f(y1)}" x2="{f(x2)}" y2="{f(y2)}"'
        else:
            at = f'x1="{0.5 - dx:.2f}" y1="{0.5 - dy:.2f}" x2="{0.5 + dx:.2f}" y2="{0.5 + dy:.2f}"'
        self.defs.append(f'<linearGradient id="{i}" {at}>{self._stops(stops)}</linearGradient>')
        return f"url(#{i})"

    def rad(self, *stops, cx=0.5, cy=0.5, r=0.5):
        i = f"g{len(self.defs)}"
        self.defs.append(f'<radialGradient id="{i}" cx="{cx}" cy="{cy}" r="{r}">{self._stops(stops)}</radialGradient>')
        return f"url(#{i})"

    def clip(self, shape):
        """An id to clip by, from one shape's own tag."""
        i = f"c{len(self.defs)}"
        self.defs.append(f'<clipPath id="{i}">{shape}</clipPath>')
        return i

    # ── Shapes ───────────────────────────────────────────────────────────
    def add(self, s):
        self.body.append(s)
        return self

    @staticmethod
    def _at(fill, o, more):
        return f' fill="{fill}"' + ("" if o == 1 else f' opacity="{o}"') + "".join(
            f' {k.replace("_", "-")}="{v}"' for k, v in more.items())

    def rect(self, x, y, w, h, fill, r=0, o=1, **m):
        rx = f' rx="{f(r)}"' if r else ""
        return self.add(f'<rect x="{f(x)}" y="{f(y)}" width="{f(w)}" height="{f(h)}"{rx}{self._at(fill, o, m)}/>')

    def circ(self, x, y, r, fill, o=1, **m):
        return self.add(f'<circle cx="{f(x)}" cy="{f(y)}" r="{f(r)}"{self._at(fill, o, m)}/>')

    def ell(self, x, y, rx, ry, fill, o=1, **m):
        return self.add(f'<ellipse cx="{f(x)}" cy="{f(y)}" rx="{f(rx)}" ry="{f(ry)}"{self._at(fill, o, m)}/>')

    def path(self, d, fill="none", o=1, **m):
        return self.add(f'<path d="{d}"{self._at(fill, o, m)}/>')

    def poly(self, ps, fill, o=1, **m):
        return self.add(f'<polygon points="{pts(ps)}"{self._at(fill, o, m)}/>')

    def line(self, d, color, w, o=1, cap="round"):
        return self.path(d, "none", o, stroke=color, stroke_width=f(w), stroke_linecap=cap, stroke_linejoin="round")

    def open(self, t=None, clip=None, o=1):
        a = (f' transform="{t}"' if t else "") + (f' clip-path="url(#{clip})"' if clip else "") + (f' opacity="{o}"' if o != 1 else "")
        return self.add(f"<g{a}>")

    def close(self):
        return self.add("</g>")

    # ── Light and ground ─────────────────────────────────────────────────
    def sky(self, *stops):
        return self.rect(0, 0, self.w, self.h, self.lin(*stops) if len(stops) > 1 else stops[0])

    def glow(self, x, y, r, color, a=0.7, mid=0.35):
        """Light falling off all round, with no edge."""
        return self.circ(x, y, r, self.rad((color, a, 0), (color, round(a * mid, 3), 0.45), (color, 0, 1)))

    def shade(self, x, y, rx, ry, color="#000000", a=0.45):
        """The soft shadow under a thing."""
        return self.ell(x, y, rx, ry, self.rad((color, a, 0), (color, round(a * 0.55, 3), 0.55), (color, 0, 1)))

    def stars(self, n, seed, top=0, foot=300, color="#FFFFFF", keep=None):
        rnd = random.Random(seed)
        done = 0
        while done < n:
            x, y = rnd.uniform(4, self.w - 4), rnd.uniform(top, foot)
            if keep and any((x - a) ** 2 + (y - b) ** 2 < c * c for a, b, c in keep):
                continue
            r = rnd.choice([0.7, 0.8, 0.9, 1.1, 1.3, 1.9])
            self.circ(x, y, r, color, round(rnd.uniform(0.35, 0.95), 2))
            done += 1
        return self

    def star4(self, x, y, r, color="#FFFFFF", o=1):
        """A star: a point of light, not a sparkle; four-pointed only when it
        is the one the drawing is about."""
        if r < 24:
            return self.circ(x, y, max(1.6, r * .3), color, o)
        k = r * 0.13
        self.path(f"M{f(x)} {f(y - r)}Q{f(x + k)} {f(y - k)} {f(x + r)} {f(y)}Q{f(x + k)} {f(y + k)} {f(x)} {f(y + r)}"
                  f"Q{f(x - k)} {f(y + k)} {f(x - r)} {f(y)}Q{f(x - k)} {f(y - k)} {f(x)} {f(y - r)}Z", color, o)
        return self

    def cloud(self, x, y, s, color, o=1):
        self.path(f"M{f(x - 44 * s)} {f(y)}a{f(14 * s)} {f(14 * s)} 0 0 1 {f(8 * s)} {f(-26 * s)}a{f(22 * s)} {f(22 * s)} 0 0 1 {f(40 * s)} {f(-8 * s)}"
                  f"a{f(17 * s)} {f(17 * s)} 0 0 1 {f(27 * s)} {f(12 * s)}a{f(11.5 * s)} {f(11.5 * s)} 0 0 1 {f(5 * s)} {f(22 * s)}Z", color, o)
        return self

    def moon(self, x, y, r, turn=-28, lit="#FFF6D8", low="#F2CE86"):
        """A crescent, thick, lit from its own side."""
        self.path(f"M{f(x + r * .28)} {f(y - r * .96)}A{f(r)} {f(r)} 0 1 0 {f(x + r * .96)} {f(y + r * .28)}"
                  f"A{f(r * .79)} {f(r * .79)} 0 1 1 {f(x + r * .28)} {f(y - r * .96)}Z", self.lin(lit, low, a=70))
        return self

    def sea(self, y, color, amp=5, n=3, phase=0.0, foot=None, o=1):
        """A sheet of water from [y] down, its edge a slow wave."""
        foot = foot or self.h
        step = self.w / n
        d = f"M{f(-step)} {f(y)}"
        x = -step + phase * step
        d = f"M{f(x)} {f(y)}"
        while x < self.w:
            d += f"q{f(step / 4)} {f(-amp)} {f(step / 2)} 0t{f(step / 2)} 0"
            x += step
        d += f"V{f(foot)}H{f(-step)}Z"
        return self.path(d, color, o)

    def coin(self, x, y, r, tilt=1.0, turn=0):
        """A coin, seen at [tilt] (1 full on), with its thickness."""
        self.open(f"translate({f(x)} {f(y)}) rotate({f(turn)})")
        t = r * 0.2
        self.ell(0, t, r, r * tilt, "#B45309")
        self.ell(0, 0, r, r * tilt, self.lin("#FFE98A", "#FFC21F", "#F59A0B", a=60))
        self.ell(0, 0, r * .72, r * .72 * tilt, self.lin("#F7A80F", "#FFD84F", a=60))
        return self.close()

    def svg(self):
        return press(self.drawn())

    def drawn(self):
        """As it was drawn, before the press."""
        d = f"<defs>{''.join(self.defs)}</defs>" if self.defs else ""
        return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {self.w} {self.h}">{d}{"".join(self.body)}</svg>')
