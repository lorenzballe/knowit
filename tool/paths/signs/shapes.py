"""The signs' shapes: what each path, and each chapter that has its own, is
drawn as. A shape is flat, in a square from -50 to 50, y going up; render.py
cuts it across into slices and makes a solid thing of it, lit from above.

One line of a few pieces is enough for most: a new chapter's sign is a new
entry in SIGNS, then `make.py <name>`.
"""
from __future__ import annotations

import math
import re

from shapely import affinity
from shapely.geometry import LineString, MultiPolygon, Point, Polygon, box
from shapely.ops import unary_union


# ── The pieces ────────────────────────────────────────────────────────────
def disc(x, y, r):
    return Point(x, y).buffer(r, 64)


def oval(x, y, rx, ry, turn=0):
    return affinity.rotate(affinity.scale(disc(0, 0, 1), rx, ry), turn, (0, 0)) \
        and affinity.translate(affinity.rotate(affinity.scale(disc(0, 0, 1), rx, ry), turn, (0, 0)), x, y)


def bar(x, y, w, h, r=0.0, turn=0):
    """A bar centred on x, y; r rounds its corners."""
    r = min(r, w / 2 - 1e-6, h / 2 - 1e-6)
    b = box(x - w / 2 + r, y - h / 2 + r, x + w / 2 - r, y + h / 2 - r)
    b = b.buffer(r, 32) if r > 0 else b
    return affinity.rotate(b, turn, (x, y))


def poly(*points):
    return Polygon(points)


def line(points, w, round_=True):
    return LineString(points).buffer(w / 2, 32, cap_style=1 if round_ else 2, join_style=1)


def arc(x, y, r, a, b, n=64):
    """The points of an arc from [a] to [b], in degrees."""
    return [(x + r * math.cos(math.radians(a + (b - a) * i / n)),
             y + r * math.sin(math.radians(a + (b - a) * i / n))) for i in range(n + 1)]


def path(d):
    """A closed shape as SVG writes one: M, L, C and Q, y going up."""
    out, at, said = [], (0, 0), re.findall(r"([MLCQZ])([^MLCQZ]*)", d)
    for c, rest in said:
        n = [float(v) for v in re.findall(r"-?\d*\.?\d+", rest)]
        p = [(n[i], n[i + 1]) for i in range(0, len(n) - 1, 2)]
        step = {"M": 1, "L": 1, "Q": 2, "C": 3}.get(c)
        if step is None:
            continue
        for i in range(0, len(p), step):
            q = [at, *p[i:i + step]]
            if step == 1:
                out.append(q[1])
            else:
                for k in range(1, 25):
                    t, pts = k / 24, q
                    while len(pts) > 1:
                        pts = [((1 - t) * a[0] + t * b[0], (1 - t) * a[1] + t * b[1])
                               for a, b in zip(pts, pts[1:])]
                    out.append(pts[0])
            at = q[-1]
    return Polygon(out).buffer(0)


def join(*shapes):
    return unary_union(shapes)


def soft(shape, r=1.4):
    """[shape] with every corner, out and in, rounded by [r]."""
    return shape.buffer(r, 24).buffer(-2 * r, 24).buffer(r, 24)


def flip(shape):
    return affinity.scale(shape, -1, 1, origin=(0, 0))


def move(shape, x=0, y=0, by=1, turn=0):
    return affinity.translate(affinity.rotate(affinity.scale(shape, by, by, origin=(0, 0)), turn, (0, 0)), x, y)


def fit(shape, size=100):
    """[shape] in the middle of its square, as large as it takes."""
    a, b, c, d = shape.bounds
    k = size / max(c - a, d - b)
    return affinity.scale(affinity.translate(shape, -(a + c) / 2, -(b + d) / 2), k, k, origin=(0, 0))


# ── The signs ─────────────────────────────────────────────────────────────
def tag():
    return soft(poly((-14, 52), (14, 52), (34, 24), (34, -54), (-34, -54), (-34, 24)), 5) - disc(0, 28, 7.5)


def flask():
    body = path("M -9 46 L -9 16 C -9 10 -14 2 -20 -8 L -40 -40 C -44 -47 -40 -52 -32 -52 L 32 -52 "
                "C 40 -52 44 -47 40 -40 L 20 -8 C 14 2 9 10 9 16 L 9 46 Z")
    return join(soft(body, 2), bar(0, 48, 28, 8, 4))


def set_square():
    big = soft(poly((-46, -46), (46, -46), (-46, 50)), 3)
    return big - soft(poly((-28, -28), (8, -28), (-28, 10)), 2.5)


def planet():
    ring = oval(0, 0, 58, 17, 24) - oval(0, 0, 46, 10.5, 24)
    ball = disc(0, 0, 31)
    gap = oval(0, 0, 50, 13, 24)
    front = affinity.translate(affinity.rotate(box(-70, -40, 70, 0), 24, (0, 0)), 0, 0)
    return join(ball - ((oval(0, 0, 61, 19.5, 24) - gap) & front), ring - (ball - front).buffer(2.4))


def head():
    return soft(path(
        "M -4 50 C 22 51 38 34 38 12 C 38 0 33 -8 28 -15 C 24 -21 23 -26 23 -34 L 24 -52 L -16 -52 "
        "L -16 -40 C -16 -36 -19 -34 -23 -34 L -30 -34 C -35 -34 -37 -37 -36 -41 C -36 -44 -35 -46 -37 -48 "
        "C -35 -48 -34 -24 -35 -20 C -36 -17 -39 -15 -42 -13 C -44 -11 -44 -9 -42 -6 C -38 1 -35 7 -34 14 "
        "C -33 36 -22 49 -4 50 Z"), 1.6)


def chip():
    body = bar(0, 0, 62, 62, 10) - (bar(0, 0, 34, 34, 6) - bar(0, 0, 22, 22, 3))
    pins = [bar(x, 0, 6.5, 96, 3) for x in (-20, 0, 20)] + [bar(0, y, 96, 6.5, 3) for y in (-20, 0, 20)]
    return join(body, *[p - bar(0, 0, 60, 60, 9) for p in pins])


def column():
    top = [bar(0, 46, 74, 9, 2), bar(0, 36.5, 58, 7, 3.4)]
    foot = [bar(0, -47, 74, 9, 2), bar(0, -37.5, 58, 7, 3.4)]
    shaft = poly((-20.5, 33), (20.5, 33), (24, -34), (-24, -34))
    flutes = [line([(x * .88, 25), (x, -27)], 3.4) for x in (-13.5, -4.5, 4.5, 13.5)]
    return join(shaft - join(*flutes), *top, *foot)


def hand():
    fingers = [line([(-21, -6), (-27, 26)], 13), line([(-7, 0), (-9, 41)], 13.6),
               line([(8, 0), (9, 43)], 13.6), line([(22, -6), (26, 31)], 12.6),
               line([(20, -34), (36, -18), (44, -2)], 13)]
    palm = path("M -28 2 L 28 2 L 29 -22 C 29 -38 22 -46 18 -52 L -16 -52 C -22 -44 -29 -36 -28 -18 Z")
    return soft(join(palm, *fingers), 1.6)


def arches():
    def one(w, h):
        return join(box(-w, -52, w, h - w), disc(0, h - w, w))
    return join(one(44, 50) - one(34, 40), one(27, 33) - one(17, 23), one(10, 16))


def star():
    pts = []
    for i in range(10):
        r = 56 if i % 2 == 0 else 25
        a = math.radians(90 + 36 * i)
        pts.append((r * math.cos(a), r * math.sin(a)))
    return soft(Polygon(pts), 4)


def leaf():
    body = path("M -40 -34 C -52 14 -14 50 48 48 C 50 -12 16 -50 -30 -40 Z")
    veins = [line([(-46, -50), (-26, -26), (30, 30)], 4.4), line([(-8, -8), (-10, 18)], 3.2),
             line([(8, 8), (8, 31)], 3.2), line([(-4, -4), (22, -8)], 3.2), line([(12, 12), (34, 10)], 3.2)]
    return join(soft(body, 2) - join(*veins), line([(-47, -51), (-37, -39)], 6))


def bubble():
    return soft(join(bar(0, 8, 98, 70, 24), poly((-30, -20), (-34, -50), (2, -22))), 3) - join(
        *[disc(x, 8, 6.2) for x in (-22, 0, 22)])


def keyhole():
    plate = join(bar(0, 0, 58, 104, 29))
    hole = join(disc(0, 13, 12.5), poly((-6, 12), (6, 12), (12, -25), (-12, -25)))
    return plate - soft(hole, 1.2)


def cup():
    bowl = path("M -27 48 L 27 48 L 27 22 C 27 2 14 -8 0 -8 C -14 -8 -27 2 -27 22 Z")
    ears = (oval(0, 27, 45, 19) - oval(0, 27, 36, 11)) - box(-26, -10, 26, 60)
    stem = path("M -5 -4 L 5 -4 C 5 -20 9 -28 18 -34 L -18 -34 C -9 -28 -5 -20 -5 -4 Z")
    return join(soft(bowl, 1.5), ears, stem, bar(0, -36, 44, 7, 2), bar(0, -47, 56, 11, 2.5))


def reel():
    holes = [disc(28 * math.cos(math.radians(90 + 72 * i)), 28 * math.sin(math.radians(90 + 72 * i)), 11.5)
             for i in range(5)]
    return disc(0, 0, 52) - join(disc(0, 0, 5), *holes)


def note():
    heads = [oval(-28, -38, 17, 12.5, 18), oval(27, -26, 17, 12.5, 18)]
    stems = [bar(-14.5, 0, 6.5, 76), bar(40.5, 12, 6.5, 76)]
    beam = poly((-17.7, 40), (43.7, 52), (43.7, 34), (-17.7, 22))
    return soft(join(*heads, *stems, beam), 1.2)


def frames():
    return join(bar(0, 0, 82, 104, 3) - bar(0, 0, 66, 88, 1.5), bar(0, 0, 56, 78, 2) - bar(0, 0, 45, 67, 1.5),
                bar(0, 0, 34, 56, 2))


def capsule():
    whole = bar(0, 0, 46, 112, 23)
    return affinity.rotate(whole - bar(0, 0, 60, 2.4), -24, (0, 0))


def pear():
    body = path("M 0 26 C 11 26 14 18 16 8 C 19 -4 36 -10 36 -30 C 36 -46 20 -52 0 -52 C -20 -52 -36 -46 -36 -30 "
                "C -36 -10 -19 -4 -16 8 C -14 18 -11 26 0 26 Z")
    leaf_ = path("M 6 38 C 14 52 28 54 38 50 C 34 38 20 32 6 38 Z")
    return join(soft(body, 2), line([(0, 24), (1, 36), (-4, 50)], 5.2), leaf_)


def hourglass():
    glass = path("M -30 42 L 30 42 C 30 22 8 14 4.5 2 L 4.5 -2 C 8 -14 30 -22 30 -42 L -30 -42 C -30 -22 -8 -14 -4.5 -2 "
                 "L -4.5 2 C -8 14 -30 22 -30 42 Z")
    return join(glass, bar(0, 47, 76, 10, 3), bar(0, -47, 76, 10, 3))


def bulb():
    glass = path("M 0 52 C 24 52 37 36 37 17 C 37 0 26 -8 20 -17 C 17 -21 16 -23 16 -26 L -16 -26 C -16 -23 -17 -21 -20 -17 "
                 "C -26 -8 -37 0 -37 17 C -37 36 -24 52 0 52 Z")
    return join(soft(glass, 1.4), bar(0, -33, 32, 7.5, 3), bar(0, -43, 26, 7.5, 3), bar(0, -51.5, 13, 6, 3))


def lens():
    ring = disc(-10, 12, 38) - disc(-10, 12, 27)
    handle = line([(20, -18), (45, -43)], 14.5)
    neck = line([(15, -13), (22, -20)], 7)
    return join(ring, neck, handle)


def signpost():
    right = poly((-24, 45), (30, 45), (44, 32), (30, 19), (-24, 19))
    left = poly((24, 12), (-30, 12), (-44, -1), (-30, -14), (24, -14))
    return join(bar(0, -2, 8.5, 108, 3), soft(right, 1.8), soft(left, 1.8))


def coin():
    return join(disc(0, 0, 52) - disc(0, 0, 44.5), disc(0, 0, 40.5) - bar(0, 0, 21, 21, 1.5, 45))


def die():
    return bar(0, 0, 92, 92, 18) - join(*[disc(x * 23, y * 23, 8.4) for x, y in
                                           ((-1, -1), (-1, 1), (1, -1), (1, 1), (0, 0))])


def two_bubbles():
    a = soft(join(bar(-12, 22, 72, 50, 19), poly((-36, 4), (-42, -16), (-14, 2))), 2.4)
    b = soft(join(bar(16, -20, 64, 44, 17), poly((34, -38), (42, -53), (12, -40))), 2.4)
    return join(a, b - a.buffer(4.2))


def megaphone():
    horn = poly((-14, 17), (38, 44), (38, -34), (-14, -7))
    grip = path("M -22 -7 L -6 -7 L 2 -38 C 2 -43 -14 -44 -16 -39 Z")
    waves = [line(arc(38, 5, 0.1, 0, 1), 1)]
    del waves
    return join(soft(horn, 2), bar(-27, 5, 24, 24, 7) - bar(-13, 5, 3, 40), grip, bar(44, 5, 9, 94, 4.5))


def two_heads():
    one = affinity.scale(head(), .56, .56, origin=(0, 0))
    return join(move(flip(one), -27, 0), move(one, 27, 0))


def mask():
    face = path("M -42 40 C -20 47 20 47 42 40 C 46 4 34 -40 0 -52 C -34 -40 -46 4 -42 40 Z")
    eyes = [path("M -31 14 C -25 24 -13 23 -8 12 C -14 7 -25 7 -31 14 Z"),
            path("M 31 14 C 25 24 13 23 8 12 C 14 7 25 7 31 14 Z")]
    mouth = path("M -19 -14 C -8 -24 8 -24 19 -14 C 14 -33 -14 -33 -19 -14 Z")
    return soft(face, 2) - join(*eyes, mouth)


def microscope():
    tube = affinity.rotate(join(bar(-4, 28, 17, 44, 3), bar(-4, 53, 11, 8, 2), bar(-4, 1, 10, 9, 2)), 28, (0, 10))
    arm = line(arc(-6, -12, 34, 62, -74), 9)
    return join(tube, arm, bar(-8, -27, 42, 6.5, 2), bar(0, -49, 74, 9, 4))


def target():
    return join(disc(0, 0, 52) - disc(0, 0, 41), disc(0, 0, 32) - disc(0, 0, 21), disc(0, 0, 11.5))


def king():
    cross = join(bar(0, 47, 5.6, 17, 1), bar(0, 48.5, 15, 5.6, 1))
    crown = path("M -8 38 L 8 38 L 22 30 L 14 4 L -14 4 L -22 30 Z")
    neck = path("M -11 2 L 11 2 C 11 -16 15 -28 22 -35 L -22 -35 C -15 -28 -11 -16 -11 2 Z")
    return join(cross, soft(crown, 2), bar(0, 3, 36, 6, 3), neck, bar(0, -38, 52, 7.5, 3), bar(0, -48, 64, 10, 3))


def amphora():
    body = path("M -11 44 L 11 44 C 10 32 12 28 22 20 C 40 6 32 -28 10 -42 L -10 -42 C -32 -28 -40 6 -22 20 C -12 28 -10 32 -11 44 Z")
    ears = (oval(0, 27, 33, 14) - oval(0, 27, 26.5, 8.5)) - box(-14, 0, 14, 60)
    return join(soft(body, 1.4), ears, bar(0, 47, 32, 7, 3), bar(0, -47, 30, 9, 2.5))


def coins():
    """A pile that grows: money that lasts."""
    return join(*[bar((-1) ** i * 1.6, -46 + i * 13.4, 64, 10.6, 4.4) for i in range(8)])


def bubbles():
    """A bubble, and the smaller ones it leaves."""
    return join(disc(-6, 12, 40) - (disc(-6, 12, 31) - disc(-14, 4, 31)), disc(33, -32, 13.5), disc(9, -46, 7))


def links():
    a = oval(-19, 10, 33, 25, 45) - oval(-19, 10, 21, 13, 45)
    b = oval(19, -10, 33, 25, 45) - oval(19, -10, 21, 13, 45)
    over = affinity.rotate(box(-60, 0, 60, 60), 45, (0, 0))
    return join(a - (b.buffer(3) & over), b - (a.buffer(3) - over))


SIGNS = {
    # Subjects
    "science": flask, "maths": set_square, "space": planet, "psychology": head, "economics": tag,
    "technology": chip, "history": column, "human_body": hand, "philosophy": arches, "pop_culture": star,
    "nature": leaf, "language": bubble, "weird_facts": keyhole, "sport": cup, "cinema": reel, "music": note,
    "art": frames, "medicine": capsule, "food": pear, "life": hourglass, "thinking": bulb,
    # Skills
    "skill.critical": lens, "skill.decisions": signpost, "skill.money": coin, "skill.numbers": die,
    "skill.talk": two_bubbles, "skill.persuade": megaphone, "skill.people": two_heads, "skill.fakes": mask,
    "skill.science": microscope, "skill.focus": target, "skill.lead": king, "skill.culture": amphora,
    # Chapters with their own
    "economics/money": coins, "economics/ec-news": bubbles, "economics/ec-works": links,
}

# How a sign is cut and turned, where the common way does not suit it.
CUT = {}
TURN = {}


def shape(name: str):
    s = fit(SIGNS[name](), 100)
    return s if isinstance(s, (Polygon, MultiPolygon)) else MultiPolygon([g for g in s.geoms if g.area > 1])


def slices(name: str, count: int = 6, lean: float = 0.2, gap: float = 2.6, first: float = 1.9, round_: float = 1.0):
    """[name]'s shape cut across from its top into [count] slices, the first
    [first] times as tall as the others, [gap] apart; each a list of pieces.
    The cuts lean, as the thing itself does when it is hung."""
    s = shape(name)
    a, b, c, d = s.bounds
    corners = [y - lean * x for x in (a, c) for y in (b, d)]
    top, foot = d - lean * 0, b
    # What the cuts divide: the shape's height, measured along its middle.
    tall = top - foot
    each = (tall - gap * (count - 1)) / (count - 1 + first)
    out, y = [], top
    for i in range(count):
        h = each * (first if i == 0 else 1)
        hi = max(corners) + 200 if i == 0 else y
        lo = min(corners) - 200 if i == count - 1 else y - h
        band = Polygon([(-300, hi - 300 * lean), (300, hi + 300 * lean), (300, lo + 300 * lean), (-300, lo - 300 * lean)])
        cut = s & band
        cut = cut.buffer(-round_, 16).buffer(round_, 16) if round_ else cut
        parts = [g for g in (cut.geoms if hasattr(cut, "geoms") else [cut]) if g.geom_type == "Polygon" and g.area > 3]
        out.append(parts)
        y -= h + gap
    return out
