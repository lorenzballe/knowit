"""The courses' pictures: one idea a lesson, said with geometry alone.

No objects, no scenes, no faces: circles, bars, lines, in the course's one
colour, black and paper, as a poster or the cover of an essay is (owner,
26 December 2026: the drawn objects, however finished, "look like toys, little
drawings for children"). Each shape is the lesson's own thing, to measure
where it can be: the hypnogram, the half-life, the Ebbinghaus circles, the
parallax. The grounds take turns down a course: colour, black, paper, colour.

A lesson's picture is 390 by 430; what matters stands between 100 and 340
from the top, and inside the middle square its row shows. A cover's is 240
square, with no ground (the cover's own colour is behind it).
"""

import math
import random

K, P = "#0B0B0D", "#F6F1E4"

# The course's one colour: white is read on every one of them.
COLOURS = {
    "body-sleep": "#D11B45",
    "economics-money-grows": "#087A45",
    "economics-price-tricks": "#D8400C",
    "maths-read-numbers": "#0F5BE0",
    "psychology-decide-better": "#7B2CE0",
    "space-how-we-know": "#2B1FA8",
}


def n(v):
    return f"{v:.1f}".rstrip("0").rstrip(".")


class Sheet:
    def __init__(self, ground=None, w=390, h=430):
        self.w, self.h, self.out = w, h, []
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
def twoforces(c):
    """The pressure to sleep that builds all day, and the clock's own wave."""
    a = Sheet(c)
    for i in range(16):
        h = 22 + 208 * (1 - math.exp(-i / 7)) / (1 - math.exp(-15 / 7))
        a.rect(27 + i * 21, 336 - h, 11, h, K)
    a.line([(x, 218 - 66 * math.sin((x - 20) / 350 * 2 * math.pi)) for x in range(0, 391, 5)], P, 11)
    return a


def caffeine(c):
    """Half, and half again, and it is still there: each disc half the area."""
    a = Sheet(K)
    r = 124
    for i in range(6):
        a.disc(195, 346 - r, r, [P, c, K][i % 3])
        r /= math.sqrt(2)
    return a


def light(c):
    """One light, and everything turned to it."""
    a = Sheet(P)
    for i in range(36):
        t = math.radians(i * 10)
        u = math.radians(i * 10 + 4.2)
        k = 330
        a.poly([(195 + math.cos(t) * 96, 222 + math.sin(t) * 96), (195 + math.cos(t) * k, 222 + math.sin(t) * k), (195 + math.cos(u) * k, 222 + math.sin(u) * k), (195 + math.cos(u) * 96, 222 + math.sin(u) * 96)], K)
    a.disc(195, 222, 78, c)
    return a


def stages(c):
    """A night, as a sleep laboratory draws it: awake at the top, deep at the
    foot, and the dreams longer towards morning."""
    a = Sheet(c)
    night = [(0, 1.4), (2, 2.4), (3, 5), (2, 2.4), (1, 2), (2, 3), (3, 4), (2, 2), (1, 3.4), (2, 5), (1, 4.4), (2, 3), (1, 6), (0, 1.4)]
    k = 390 / sum(w for _, w in night)
    x, line, dreams = 0, [], []
    for d, w in night:
        y = 112 + d * 74
        line += [(x, y), (x + w * k, y)]
        if d == 1:
            dreams.append((x, y, w * k))
        x += w * k
    a.line(line, K, 12)
    for x, y, w in dreams:
        a.rect(x - 6, y - 21, w + 12, 42, P)
    return a


# How money grows --------------------------------------------------------------
def compound(c):
    """The same step, every time a third larger."""
    a = Sheet(c)
    for i in range(9):
        r = 430 / 1.34 ** i
        a.path(f"M0 340V{n(340 - r)}A{n(r)} {n(r)} 0 0 1 {n(r)} 340Z", [K, c, P, c][i % 4])
    return a


def inflation(c):
    """The same money, a little less of it every year."""
    a = Sheet(K)
    y = 88.0
    for i in range(12):
        t = 26 * .8 ** i
        a.rect(75, y, 240, t, c if i == 0 else P)
        y += t + 11
    return a


def fees(c):
    """Two lines from one place, seven per cent and five: what is between
    them is what the fees took."""
    a = Sheet(P)
    f = lambda rate, x: 336 - 26 * (math.exp(rate * x / 390 * 40) - 1) * .62  # noqa: E731
    xs = range(0, 391, 6)
    hi, lo = [(x, f(.0677, x)) for x in xs], [(x, f(.0488, x)) for x in xs]
    a.poly(hi + lo[::-1], c)
    a.poly(lo + [(390, 430), (0, 430)], K)
    return a


def risk(c):
    """Many small sails: one goes down, the fleet does not."""
    a = Sheet(c)
    for r in range(5):
        for q in range(6):
            x, y = 33 + q * 56, 88 + r * 56
            if (r, q) == (2, 3):
                a.poly([(x, y), (x + 44, y), (x, y + 44)], P)
            else:
                a.poly([(x, y + 44), (x + 44, y + 44), (x + 44, y)], K)
    return a


# Price tricks ------------------------------------------------------------------
def anchor(c):
    """The two in the middle are the same size (Ebbinghaus)."""
    a = Sheet(c)
    for cx, k, r, d in ((112, 6, 34, 74), (298, 8, 10, 42)):
        for i in range(k):
            t = math.radians(i * 360 / k + 30)
            a.disc(cx + math.cos(t) * d, 222 + math.sin(t) * d, r, K)
        a.disc(cx, 222, 25, P)
    return a


def scarce(c):
    """Only two left."""
    a = Sheet(K)
    for r in range(4):
        for q in range(4):
            x, y = 195 + (q - 1.5) * 68, 222 + (r - 1.5) * 68
            if (r, q) in ((1, 2), (2, 1)):
                a.disc(x, y, 27, c)
            else:
                a.ring(x, y, 25.5, P, 3)
    return a


def free(c):
    """Nought: the figure that makes us stop counting."""
    a = Sheet(P)
    a.add(f'<ellipse cx="195" cy="222" rx="112" ry="142" fill="{K}"/>')
    a.add(f'<ellipse cx="195" cy="222" rx="58" ry="92" fill="{c}"/>')
    return a


def realcost(c):
    """What it costs, and what it costs in the end."""
    a = Sheet(c)
    a.rect(0, 172, 390, 258, K)
    a.poly([(160, 166), (230, 166), (195, 106)], P)
    a.poly([(48, 178), (342, 178), (195, 430)], P)
    return a


# Numbers -------------------------------------------------------------------------
def double(c):
    """Twice the risk: one in two hundred and four, or two."""
    a = Sheet(c)
    for r in range(17):
        for q in range(16):
            x, y = 22.5 + q * 23, 34 + r * 23
            if (r, q) in ((8, 7), (8, 8)):
                a.disc(x, y, 11, P)
            else:
                a.disc(x, y, 4, K)
    return a


def average(c):
    """The average, and nobody standing at it."""
    a = Sheet(K)
    hs = [96, 62, 208, 80, 232, 54, 190, 74, 88, 246]
    m = sum(hs) / len(hs)
    for i, h in enumerate(hs):
        a.rect(30 + i * 34, 340 - h, 24, h, P)
    a.rect(0, 340 - m - 4, 390, 8, c)
    return a


def baserate(c):
    """All of these tested positive. One of them is ill."""
    a = Sheet(P)
    for r in range(8):
        for q in range(7):
            x = 6 + q * 63 + (31.5 if r % 2 else 0)
            y = 4 + r * 54.6 + 36
            a.disc(x, y, 26, c if (r, q) == (3, 2) else K)
    return a


def cause(c):
    """Two things that rise together, and the one that moves both."""
    a = Sheet(c)
    f = lambda x: -58 * math.exp(-((x - 195) / 78) ** 2)  # noqa: E731
    for y, k in ((262, P), (318, K)):
        pts = [(x, y + f(x)) for x in range(0, 391, 5)]
        a.poly(pts + [(x, yy + 26) for x, yy in pts[::-1]], k)
    a.disc(195, 128, 38, P)
    return a


# Deciding --------------------------------------------------------------------------
def sunk(c):
    """Going down, a little further each time."""
    a = Sheet(c)
    a.rect(0, 222, 390, 208, K)
    for i in range(4):
        x, y, r = 57 + i * 92, 222 + (-30, -6, 20, 50)[i], 38
        a.disc(x, y, r, P)
    # What is under is under.
    a.rect(0, 222, 390, 208, K)
    for i in range(4):
        x, y, r = 57 + i * 92, 222 + (-30, -6, 20, 50)[i], 38
        a.ring(x, y, r - 1.5, P, 3) if i == 3 else None
        if i < 3 and y + r > 222:
            d = y - 222
            w = math.sqrt(r * r - d * d)
            a.add(f'<path d="M{n(x - w + 1)} 222A{r - 1.5} {r - 1.5} 0 {1 if d > 0 else 0} 0 {n(x + w - 1)} 222" fill="none" stroke="{P}" stroke-width="3"/>')
    return a


def outside(c):
    """Every plan, and the day it was meant to end."""
    a = Sheet(K)
    for i, w in enumerate((262, 214, 330, 236, 300, 390)):
        y = 98 + i * 42
        a.rect(0, y, 168, 28, P)
        a.rect(168, y, w - 168, 28, c)
    return a


def doors(c):
    """One you can come back through, one you cannot."""
    a = Sheet(P)
    for x in (45, 213):
        a.path(f"M{x} 328V168A66 66 0 0 1 {x + 132} 168V328Z", K)
    a.path("M45 328V168A66 66 0 0 1 111 102L150 146V368Z", c)
    return a


def luck(c):
    """Well aimed, and off."""
    a = Sheet(c)
    for i, r in enumerate((132, 104, 76, 48, 20)):
        a.disc(182, 226, r, K if i % 2 == 0 else c)
    a.disc(300, 132, 17, P)
    return a


# The universe -------------------------------------------------------------------------
def oldlight(c):
    """Light that left long ago, still arriving."""
    a = Sheet(c)
    for i in range(11):
        a.ring(312, 128, 34 + i * 33, P if i == 7 else K, 13 if i == 7 else 9)
    a.disc(312, 128, 15, P)
    return a


def ladder(c):
    """Six months apart, the star has moved: that angle is the ruler."""
    a = Sheet(K)
    a.poly([(73, 330), (317, 330), (195, 104)], c)
    a.add(f'<ellipse cx="195" cy="330" rx="122" ry="30" fill="{K}"/>')
    a.add(f'<ellipse cx="195" cy="330" rx="122" ry="30" fill="none" stroke="{P}" stroke-width="3"/>')
    a.line([(73, 330), (238, 24)], P, 3)
    a.line([(317, 330), (152, 24)], P, 3)
    for x, y, r in ((73, 330, 10), (317, 330, 10), (195, 104, 15)):
        a.disc(x, y, r, P)
    return a


def stars(c):
    """Four become one, and what goes missing is the light."""
    a = Sheet(P)
    for i in range(4):
        a.disc(70, 140 + i * 62, 27, K)
    a.disc(238, 233, 112, c)
    return a


def bigbang(c):
    """The oldest light there is, in patches, a little warmer or colder."""
    a = Sheet(c)
    rnd = random.Random(4)
    waves = [(rnd.uniform(.03, .062), rnd.uniform(0, 6.28), rnd.uniform(0, 6.28)) for _ in range(9)]
    pts = []
    for r in range(24):
        for q in range(22):
            x, y = 8 + q * 17.8, 10 + r * 17.8
            v = sum(math.sin((x * math.cos(t) + y * math.sin(t)) * k + p) for k, t, p in waves) / 9
            pts.append((x, y, v))
    m = sorted(v for _, _, v in pts)
    for x, y, v in pts:
        u = m.index(v) / len(m)
        a.disc(x, y, 1.2 + 7 * u, P if u > .86 else K)
    return a


LESSONS = {
    "body-sleep": {"twoforces": twoforces, "caffeine": caffeine, "light": light, "stages": stages},
    "economics-money-grows": {"compound": compound, "inflation": inflation, "fees": fees, "risk": risk},
    "economics-price-tricks": {"anchor": anchor, "scarce": scarce, "free": free, "realcost": realcost},
    "maths-read-numbers": {"double": double, "average": average, "baserate": baserate, "cause": cause},
    "psychology-decide-better": {"sunk": sunk, "outside": outside, "doors": doors, "luck": luck},
    "space-how-we-know": {"oldlight": oldlight, "ladder": ladder, "stars": stars, "bigbang": bigbang},
}


# The covers: an object of the same kind, alone ------------------------------------------
def c_sleep(c):
    a = Sheet(w=240, h=240)
    a.disc(120, 120, 112, P)
    a.disc(156, 96, 80, K)
    return a


def c_money(c):
    a = Sheet(w=240, h=240)
    for i, r in enumerate((232, 164, 116, 82, 58)):
        a.path(f"M4 236V{n(236 - r)}A{r} {r} 0 0 1 {n(4 + r)} 236Z", (P, K)[i % 2])
    return a


def c_price(c):
    """The old price, struck out, and the one it makes look small."""
    a = Sheet(w=240, h=240)
    a.rect(4, 4, 108, 232, K)
    a.rect(128, 116, 108, 120, P)
    a.line([(4, 236), (112, 4)], P, 12)
    return a


def c_numbers(c):
    a = Sheet(w=240, h=240)
    for i, h in enumerate((96, 176, 62, 232, 128)):
        a.rect(4 + i * 48, 236 - h, 38, h, P if i == 3 else K)
    return a


def c_decide(c):
    a = Sheet(w=240, h=240)
    a.path("M100 236V120A46 46 0 0 0 54 74H4V34H54A86 86 0 0 1 140 120V236Z", K)
    a.path("M100 236V120A86 86 0 0 1 186 34H236V74H186A46 46 0 0 0 140 120V236Z", P)
    return a


def c_space(c):
    a = Sheet(w=240, h=240)
    for r in (112, 84, 56):
        a.ring(120, 120, r, K, 12)
    a.disc(120, 120, 28, P)
    a.disc(120 + 112 * math.cos(-.8), 120 + 112 * math.sin(-.8), 15, P)
    return a


COVERS = {
    "body-sleep": c_sleep, "economics-money-grows": c_money, "economics-price-tricks": c_price,
    "maths-read-numbers": c_numbers, "psychology-decide-better": c_decide, "space-how-we-know": c_space,
}
