"""The press every drawing of the courses goes through, the last step.

A drawing is made with light and gradients (kit.py); printed as it is it looks
like any stock picture made by a machine. Here it is pulled the way a poster
is: sixteen inks and no others, the same for every course, so they look like
one hand's; no gradient, but the lit side and the side in shadow with a clean
edge between; no glow, no gloss, no sparkle, no veils: what was half there is
there or is not. The owner, 26 December 2026: "defined, very defined, much
contrast"."""

import re

INKS = {
    "ink": "#1B1740", "indigo": "#33308C", "blue": "#2E62D9", "sky": "#8FC7EE",
    "sea": "#0E5C66", "leaf": "#1F8A5B", "mint": "#A9DDB8", "cream": "#FBF1DC",
    "sand": "#F6D3A0", "yellow": "#F8BC2C", "orange": "#EE7B30", "red": "#DB3D3B",
    "pink": "#F4A0A8", "plum": "#6B2150", "bark": "#8C4A2B", "lilac": "#BDAEEA",
}


def _lab(c):
    v = []
    for i in (1, 3, 5):
        x = int(c[i:i + 2], 16) / 255
        v.append(((x + .055) / 1.055) ** 2.4 if x > .04045 else x / 12.92)
    r, g, b = v
    x, y, z = (.4124 * r + .3576 * g + .1805 * b) / .9505, .2126 * r + .7152 * g + .0722 * b, (.0193 * r + .1192 * g + .9505 * b) / 1.089
    h = [t ** (1 / 3) if t > .008856 else 7.787 * t + 16 / 116 for t in (x, y, z)]
    return 116 * h[1] - 16, 500 * (h[0] - h[1]), 200 * (h[1] - h[2])


_LABS = {k: _lab(v) for k, v in INKS.items()}
_seen = {}


def ink(c, among=None):
    """The ink nearest a colour."""
    c = c.upper()
    if len(c) == 4:
        c = "#" + "".join(x * 2 for x in c[1:])
    key = (c, tuple(among) if among else None)
    if key not in _seen:
        lab = _lab(c)
        _seen[key] = INKS[min(among or INKS, key=lambda k: sum((a - b) ** 2 * w for a, b, w in zip(lab, _LABS[k], (1.1, 1, 1))))]
    return _seen[key]


STOP = re.compile(r'<stop offset="([\d.]+)" stop-color="(#[0-9A-Fa-f]{3,6})"(?: stop-opacity="([\d.]+)")?/>')


def press(svg):
    """The drawing, printed."""
    flat, gone = {}, {}

    def grad(m):
        tag, at, i, rest, body = m.group(1), m.group(0), m.group(2), m.group(3), m.group(4)
        st = [(float(a), c, float(o or 1)) for a, c, o in STOP.findall(body)]
        if any(o < 1 for _, _, o in st):
            # Light with no edge: gone when it fades to nothing all round, one thin flat tint otherwise.
            top = max(st, key=lambda s: s[2])
            if tag == "radial":
                gone[i] = (ink(top[1]), top[2])
            else:
                # Cream over a dark field goes grey: a light is the clean blue.
                c = ink(top[1])
                flat[i] = (INKS["sky"] if c in (INKS["cream"], INKS["sand"], INKS["yellow"]) else c, round(min(.34, top[2]), 2))
            return ""
        cs = []
        for _, c, _ in st:
            k = ink(c)
            if not cs or cs[-1] != k:
                cs.append(k)
        if len(cs) == 1:
            flat[i] = (cs[0], 1)
            return ""
        # Lit and in shadow: two, the light and the last.
        cs = [cs[0], cs[-1]] if len(cs) > 2 and tag == "linear" else cs[:3]
        n = len(cs)
        out = "".join(f'<stop offset="{round(j / n, 2)}" stop-color="{c}"/><stop offset="{round((j + 1) / n, 2)}" stop-color="{c}"/>' for j, c in enumerate(cs))
        return f'<{tag}Gradient id="{i}"{rest}>{out}</{tag}Gradient>'

    svg = re.sub(r'<(linear|radial)Gradient id="(\w+)"([^>]*)>(.*?)</\1Gradient>', grad, svg)

    def shape(m):
        t = m.group(0)
        g = re.search(r'fill="url\(#(\w+)\)"', t)
        if g and g.group(1) in gone:
            c, a = gone[g.group(1)]
            if t.startswith("<ellipse") and c in (INKS["ink"], INKS["sea"], INKS["plum"], INKS["indigo"], INKS["bark"]):
                # A soft shadow under a thing: a flat one, smaller.
                t = re.sub(r'r([xy])="([\d.]+)"', lambda q: f'r{q.group(1)}="{round(float(q.group(2)) * .82, 1)}"', t)
                return re.sub(r'fill="[^"]*"', f'fill="{INKS["ink"]}" fill-opacity=".45"', t)
            return ""
        for att in ("fill", "stroke"):
            q = re.search(rf' {att}="url\(#(\w+)\)"', t)
            if q and q.group(1) in flat:
                c, a = flat[q.group(1)]
                t = t.replace(q.group(0), f' {att}="{c}"' + ("" if a == 1 else f' {att}-opacity="{a}"'))
        return re.sub(r' (fill|stroke)="(#[0-9A-Fa-f]{3,6})"', lambda q: f' {q.group(1)}="{ink(q.group(2))}"', t)

    def veil(m):
        """What was half there: there, or not."""
        t = m.group(0)
        q = re.search(r' (fill-opacity|stroke-opacity|opacity)="([\d.]+)"', t)
        if not q:
            return t
        a = float(q.group(2))
        c = re.search(r' (?:fill|stroke)="(#[0-9A-Fa-f]{3,6})"', t)
        light = c and _lab(ink(c.group(1)))[0] > 60
        if a >= .5:
            return t.replace(q.group(0), "")
        if light:
            return "" if a < .42 else t.replace(q.group(0), "")
        return t if a < .3 else re.sub(r'opacity="[\d.]+"', 'opacity=".5"', t)

    svg = re.sub(r'<(?:path|rect|circle|ellipse|polygon)\b[^>]*/>', veil, svg)
    svg = re.sub(r'<(?:path|rect|circle|ellipse|polygon)\b[^>]*/>', shape, svg)
    return svg.replace("<defs></defs>", "")
