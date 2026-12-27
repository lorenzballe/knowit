"""The objects on the courses' covers as they were first drawn, flat: one thing
of the course's own, cut out in its colour, the dark of the same hue, paper and
one warm light, 240 square and with no ground.

A phone whose build cannot print a cover's picture (a course's `front` and
`head`, tool/courses/art/covers/) shows these on its books, and so would a
course that has no picture yet. draw.py writes them into the courses' files as
`cover`. What the lessons show is drawn in tool/courses/art/covers/lessons.js.
"""

import math

K, P, A = "#0B0B0D", "#F6F1E4", "#FFC94A"

# The course's one colour: white is read on every one of them.
#: A course's inks: its own colour, the dark of the same hue (never black: black
#: beside red looked like a horror poster), the warm light.
INKS = {
    "body-sleep": ("#E23B52", "#3B1140", "#FFC94A"),
    "economics-money-grows": ("#0A8A50", "#06392C", "#FFD04A"),
    "economics-price-tricks": ("#E2480F", "#4A1238", "#FFC94A"),
    "maths-read-numbers": ("#1463EC", "#0A1F5E", "#FFD04A"),
    "psychology-decide-better": ("#7B34E0", "#2A0D5C", "#FFB84D"),
    "space-how-we-know": ("#3B2FC9", "#130D4A", "#FFD04A"),
}
COLOURS = {k: v[0] for k, v in INKS.items()}


def drawn(course, make):
    """[make]'s picture in [course]'s inks."""
    global K, A
    colour, K, A = INKS[course]
    return make(colour).svg()


def n(v):
    return f"{v:.1f}".rstrip("0").rstrip(".")


class Sheet:
    def __init__(self, ground=None, w=390, h=430):
        self.w, self.h, self.ground, self.out = w, h, ground, []
        if ground:
            self.rect(0, 0, w, h, ground)

    def add(self, s):
        self.out.append(s)

    def rect(self, x, y, w, h, c):
        self.add(f'<rect x="{n(x)}" y="{n(y)}" width="{n(w)}" height="{n(h)}" fill="{c}"/>')

    def disc(self, x, y, r, c):
        self.add(f'<circle cx="{n(x)}" cy="{n(y)}" r="{n(r)}" fill="{c}"/>')

    def ring(self, x, y, r, c, w):
        self.add(f'<circle cx="{n(x)}" cy="{n(y)}" r="{n(r)}" fill="none" stroke="{c}" stroke-width="{n(w)}"/>')

    def path(self, d, c):
        self.add(f'<path d="{d}" fill="{c}"/>')

    def line(self, pts, c, w):
        self.add(f'<path d="M{"L".join(f"{n(x)} {n(y)}" for x, y in pts)}" fill="none" stroke="{c}" stroke-width="{n(w)}"/>')

    def poly(self, pts, c):
        self.path("M" + "L".join(f"{n(x)} {n(y)}" for x, y in pts) + "Z", c)

    def svg(self):
        return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {self.w} {self.h}">{"".join(self.out)}</svg>'


# Sleep -----------------------------------------------------------------------
def coins(a, x, foot, r, n_, top, side, line):
    """A pile of [n_] coins, struck: a milled edge, a raised rim on the face."""
    q, t = r * .3, r * .34
    y = foot - n_ * t
    a.path(f"M{n(x - r)} {n(y)}V{n(foot)}A{n(r)} {n(q)} 0 0 0 {n(x + r)} {n(foot)}V{n(y)}Z", side)
    # The milling, closer together towards the sides, as on a cylinder.
    mill = ""
    for i in range(n_):
        for k in range(1, 16):
            u = math.pi * k / 16
            mx, my = x - r * math.cos(u), y + i * t + q * math.sin(u)
            mill += f"M{n(mx)} {n(my + t * .3)}V{n(my + t * .82)}"
    a.add(f'<path d="{mill}" fill="none" stroke="{line}" stroke-width="{n(max(1, r * .022))}"/>')
    for i in range(1, n_):
        yy = y + i * t
        a.add(f'<path d="M{n(x - r)} {n(yy)}A{n(r)} {n(q)} 0 0 0 {n(x + r)} {n(yy)}" fill="none" stroke="{line}" stroke-width="{n(max(2, r * .045))}"/>')
    a.add(f'<ellipse cx="{n(x)}" cy="{n(y)}" rx="{n(r)}" ry="{n(q)}" fill="{top}"/>')
    a.add(f'<ellipse cx="{n(x)}" cy="{n(y)}" rx="{n(r * .8)}" ry="{n(q * .76)}" fill="none" stroke="{side}" stroke-width="{n(max(1.2, r * .028))}"/>')
    return y


# The covers: one thing, alone ------------------------------------------
def c_sleep(c):
    """The moon, and the cloud before it."""
    a = Sheet(w=240, h=240)
    a.path("M146 6A100 100 0 1 0 226 146A86 86 0 0 1 146 6Z", A)
    for x, y, r in ((66, 78, 9), (92, 120, 6), (54, 114, 4), (88, 52, 4.5)):
        a.ring(x, y, r, K, 2)
    for x, y, r in ((190, 40, 7), (216, 82, 4.5), (168, 84, 3.5)):
        a.path(f"M{x} {y - r * 2}Q{x} {y} {x + r * 2} {y}Q{x} {y} {x} {y + r * 2}Q{x} {y} {x - r * 2} {y}Q{x} {y} {x} {y - r * 2}Z", P)
    a.path("M40 236A32 32 0 0 1 44 172A46 46 0 0 1 126 154A38 38 0 0 1 188 176A30 30 0 0 1 196 236Z", K)
    for x0, x1, y in ((34, 122, 206), (136, 196, 206), (62, 176, 219)):
        a.line([(x0, y), (x1, y)], P, 2.4)
    return a


def c_money(c):
    """What was left alone, growing."""
    a = Sheet(w=240, h=240)
    y = coins(a, 120, 214, 80, 3, A, K, c)
    a.path(f"M115 {n(y + 4)}V84H125V{n(y + 4)}Z", K)
    a.path("M119 116C60 120 22 88 18 40C76 38 116 66 119 116Z", K)
    a.path("M121 88C122 36 160 4 222 4C224 58 184 96 121 88Z", P)
    a.path("M121 88C146 64 184 36 222 4C224 58 184 96 121 88Z", K)
    # The veins, on both leaves, all at one angle.
    a.line([(119, 116), (40, 56)], c, 2)
    for t in (.3, .5, .7):
        x0, y0 = 119 - 79 * t, 116 - 60 * t
        a.line([(x0, y0), (x0 - 2, y0 - 26 * (1.1 - t))], c, 1.6)
        a.line([(x0, y0), (x0 - 27 * (1.1 - t), y0 + 6)], c, 1.6)
    for t in (.3, .5, .7):
        x0, y0 = 121 + 101 * t, 88 - 84 * t
        a.line([(x0, y0), (x0 + 1, y0 - 26 * (1.1 - t))], K, 1.6)
        a.line([(x0, y0), (x0 + 28 * (1.1 - t), y0 + 3)], c, 1.6)
    return a


def c_price(c):
    """The tag, and its code."""
    a = Sheet(w=240, h=240)
    a.add('<g transform="translate(17 15) scale(.86) rotate(18 120 120)">')
    a.path("M80 58L138 8L196 58V236H80Z", K)
    a.path("M60 56L118 6L176 56V234H60Z", A)
    a.add(f'<path d="M69 60.5L118 18L167 60.5V225H69Z" fill="none" stroke="{K}" stroke-width="1.8"/>')
    a.disc(118, 48, 13, K)
    a.disc(118, 48, 7, c)
    a.line([(90, 160), (146, 92)], K, 9)
    a.ring(93, 104, 12, K, 7.5)
    a.ring(143, 148, 12, K, 7.5)
    x = 80
    for i, w in enumerate((3, 1.5, 5, 2, 1.5, 4, 2, 6, 1.5, 3, 2, 5, 1.5, 3)):
        a.rect(x, 180, w, 34, K)
        x += w + 2.55
    a.add("</g>")
    return a


def c_numbers(c):
    """A glass, over one of them."""
    a = Sheet(w=240, h=240)
    for i, h in enumerate((62, 104, 150, 88)):
        a.rect(16 + i * 56, 230 - h, 40, h, K)
        for k in range(1, int(h // 14) + 1):
            a.rect(16 + i * 56, 230 - k * 14, 40, 1.6, c)
    a.rect(8, 230, 224, 4, P)
    a.line([(90, 146), (20, 216)], P, 22)
    a.line([(72, 164), (30, 206)], K, 3)
    a.disc(148, 86, 82, P)
    a.ring(148, 86, 77, K, 2)
    a.add('<clipPath id="g"><circle cx="148" cy="86" r="66"/></clipPath><g clip-path="url(#g)">')
    a.disc(148, 86, 66, c)
    a.rect(118, 56, 62, 120, A)
    for k in range(1, 5):
        a.rect(118, 56 + k * 22, 62, 2.4, K)
    a.add("</g>")
    a.add(f'<path d="M98 72A52 52 0 0 1 132 37" fill="none" stroke="{P}" stroke-width="5" stroke-linecap="round"/>')
    return a


def c_decide(c):
    """The post, and its two ways."""
    a = Sheet(w=240, h=240)
    a.rect(111, 6, 18, 228, K)
    a.rect(111, 6, 6, 228, P)
    a.rect(103, 0, 34, 8, K)
    a.rect(84, 230, 72, 6, K)
    a.poly([(26, 26), (190, 26), (230, 62), (190, 98), (26, 98)], A)
    a.poly([(214, 112), (50, 112), (10, 148), (50, 184), (214, 184)], K)
    a.add(f'<path d="M33 33H187.3L219.5 62L187.3 91H33Z" fill="none" stroke="{K}" stroke-width="2"/>')
    a.add(f'<path d="M207 119H52.7L20.5 148L52.7 177H207Z" fill="none" stroke="{P}" stroke-width="2"/>')
    a.path("M56 57H150V46L176 62L150 78V67H56Z", K)
    a.path("M184 143H90V132L64 148L90 164V153H184Z", P)
    for x, y, k in ((44, 62, K), (196, 148, P)):
        a.disc(x, y, 3.2, k)
    return a


def c_space(c):
    """Saturn: its bands, and the gap in its rings."""
    a = Sheet(w=240, h=240)
    a.add('<g transform="rotate(-20 120 120)">')
    ring = lambda k, w: f'fill="none" stroke="{k}" stroke-width="{w}"'  # noqa: E731
    for r, q, w in ((116, 33, 5), (103, 28, 11)):
        a.add(f'<ellipse cx="120" cy="120" rx="{r}" ry="{q}" {ring(A, w)}/>')
    a.disc(120, 120, 74, P)
    a.add('<clipPath id="s"><circle cx="120" cy="120" r="74.5"/></clipPath><g clip-path="url(#s)">')
    for y, h, q in ((70, 7, 9), (86, 3, 11), (98, 10, 13), (150, 8, 17), (168, 3, 14)):
        a.add(f'<path d="M40 {y}Q120 {y + q * 2} 200 {y}" {ring(c, h)}/>')
    a.path("M120 46A74 74 0 0 1 120 194A122 122 0 0 0 120 46Z", K)
    a.add(f'<path d="M12 120A108 30 0 0 0 228 120" {ring(c, 26)}/>')
    a.add("</g>")
    for r, q, w in ((116, 33, 5), (103, 28, 11)):
        a.add(f'<path d="M{120 - r} 120A{r} {q} 0 0 0 {120 + r} 120" {ring(A, w)}/>')
    a.add("</g>")
    for x, y in ((28, 40), (206, 200), (56, 212), (196, 26)):
        a.disc(x, y, 2.6, P)
    return a


COVERS = {
    "body-sleep": c_sleep, "economics-money-grows": c_money, "economics-price-tricks": c_price,
    "maths-read-numbers": c_numbers, "psychology-decide-better": c_decide, "space-how-we-know": c_space,
}
