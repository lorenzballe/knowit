"""The signs, one a path and one a chapter that has its own, each made in its
own way (a fern still rolled up, a flask cut like a stone, a maze, a trolley all
wire): never two in a row alike, and none of them a thing cut in slices. A new
one is a new function here and its name in SIGNS; README.md says what it has to
keep, and how it gets to the app.
"""
from __future__ import annotations

import math

from shapely import affinity
from shapely.geometry import LineString, box
from shapely.ops import unary_union

import shapes as sh
from shapes import bar, disc, poly, soft


# ── What several are made with ────────────────────────────────────────────
def puff(shape, high=15.0, wide=20.0):
    """How far towards the eye a point of [shape] stands, as if it were full:
    nothing at its edge, [high] from [wide] points in."""
    edge = shape.boundary

    def at(x, y):
        from shapely.geometry import Point
        d = min(1.0, edge.distance(Point(x, y)) / wide)
        return high * math.sqrt(max(0.0, 1 - (1 - d) ** 2))
    return at


def threads(s, shape, step=3.4, r=1.05, high=15, wide=20, upright=False, m=None):
    """[shape] in threads side by side, each going up and down with it."""
    a, b, c, d = shape.bounds
    up = puff(shape, high, wide)
    lo, hi = (a, c) if upright else (b, d)
    v = lo + step / 2
    while v < hi:
        l = LineString([(v, b - 9), (v, d + 9)] if upright else [(a - 9, v), (c + 9, v)]) & shape
        for g in getattr(l, "geoms", [l]):
            if g.length < 2.2 * r:
                continue
            n = max(3, int(g.length / 1.6))
            pts = [g.interpolate(i / n, normalized=True) for i in range(n + 1)]
            s.tube([(p.x, p.y, up(p.x, p.y)) for p in pts], r, m)
        v += step


def side(points, n=14):
    """A smooth outline through [points], (r, y) from the top down."""
    out = []
    P = [points[0], *points, points[-1]]
    for i in range(1, len(P) - 2):
        p0, p1, p2, p3 = P[i - 1:i + 3]
        for k in range(n):
            t = k / n
            out.append(tuple(.5 * (2 * p1[j] + (p2[j] - p0[j]) * t + (2 * p0[j] - 5 * p1[j] + 4 * p2[j] - p3[j]) * t * t
                                   + (3 * p1[j] - p0[j] - 3 * p2[j] + p3[j]) * t ** 3) for j in (0, 1)))
    out.append(points[-1])
    return [(max(.02, r), y) for r, y in out]


def wide_at(outline, y):
    for (r0, y0), (r1, y1) in zip(outline, outline[1:]):
        if y1 <= y <= y0 and y0 != y1:
            return r0 + (r1 - r0) * (y0 - y) / (y0 - y1)
    return 0


def plate(r, y, h, b=.7):
    """A round plate's outline, its edge softened."""
    return [(.02, y + h), (r - b, y + h), (r - b * .3, y + h - b * .3), (r, y + h - b), (r, y + b), (r - b * .3, y + b * .3), (r - b, y), (.02, y)]


def coin_edge(r, teeth=84, deep=.9):
    pts = []
    for i in range(teeth * 2):
        t = math.pi * i / teeth
        k = r - (deep if i % 2 else 0)
        pts.append((k * math.cos(t), k * math.sin(t)))
    from shapely.geometry import Polygon
    return Polygon(pts)


# ── The subjects ──────────────────────────────────────────────────────────
def economics(s):
    """A pair of scales: what a thing costs, and what it is."""
    s.lathe(plate(19, -52, 5, 1.6), s.light)
    s.lathe(side([(13, -47), (6, -42), (2.6, -30), (2.2, 10), (3.6, 30), (2.4, 37)], 10) + [(.02, 37)], s.light)
    s.ball((0, 41, 0), 4.4, s.glow)
    b = s.empty(s.root, at=(0, 34, 0), turn=(0, 0, 11))
    s.tube(_bend([(-43, -1.5, 0), (-22, 2.2, 0), (0, .6, 0), (22, 2.2, 0), (43, -1.5, 0)]), 1.7, s.light, parent=b)
    for k in (-1, 1):
        t = math.radians(11)
        x, y = k * 43 * math.cos(t) + 1.5 * math.sin(t), 34 + k * 43 * math.sin(t) - 1.5
        s.ball((x, y, 0), 2.6, s.light)
        drop = y - 38
        for i in range(4):
            a = math.radians(45 + 90 * i)
            s.tube([(x, y, 0), (x + 17.4 * math.cos(a), drop, 17.4 * math.sin(a))], .42, s.light)
        s.lathe([(18.4, drop), (18.9, drop - .8), (15.4, drop - 4.6), (9, drop - 6.8), (.02, drop - 7.4), (.02, drop - 6.3), (8.8, drop - 5.7), (14.6, drop - 3.7), (17.6, drop)], s.light, at=(x, 0, 0), sharp=50)
        if k < 0:
            for i in range(5):
                s.slab(coin_edge(8.6, 40, .4), 2.9, s.glow, at=(x + s.random.uniform(-.8, .8), drop - 3.6 + i * 3.1, s.random.uniform(-.8, .8)), turn=(90, 0, i * 9), bevel=.3)
        else:
            s.slab(bar(0, 0, 13, 13, 1), 13, s.light, at=(x, drop + 1.4, 0), turn=(0, 24, 0), bevel=.9)
    s.turn, s.at = (13, 22, 0), (0, 1, 0)


def _bend(P, n=16):
    Q, out = [P[0], *P, P[-1]], []
    for i in range(1, len(Q) - 2):
        a, b, c, d = Q[i - 1:i + 3]
        for k in range(n):
            t = k / n
            out.append(tuple(.5 * (2 * b[j] + (c[j] - a[j]) * t + (2 * a[j] - 5 * b[j] + 4 * c[j] - d[j]) * t * t
                                   + (3 * b[j] - a[j] - 3 * c[j] + d[j]) * t ** 3) for j in range(len(b))))
    return [*out, P[-1]]


def science(s):
    """A flask cut like a stone: its edges where it is empty, all of it where
    it is full."""
    n, R = 9, [(9.6, 41), (8.6, 20), (18.5, 3), (31, -14), (43, -34), (36, -47)]

    def at(j, i, k=1.0):
        t = 2 * math.pi * (i + j / 2) / n
        return R[j][0] * k * math.cos(t), R[j][1], R[j][0] * k * math.sin(t)
    for j in range(3):
        for i in range(n):
            if j:
                s.tube([at(j, i), at(j, i + 1)], .72, s.light)
            if j < 2:
                s.tube([at(j, i), at(j + 1, i)], .72, s.light)
                s.tube([at(j, i), at(j + 1, i - 1)], .72, s.light)
    s.tube([at(0, i) for i in range(n)], 2.0, s.light, closed=True)
    V = [at(j, i, .985) for j in range(2, 6) for i in range(n)] + [(0, R[2][1], 0), (0, R[5][1], 0)]
    F = []
    for j in range(3):
        for i in range(n):
            a, b, c, d = j * n + i, j * n + (i + 1) % n, (j + 1) * n + i, (j + 1) * n + (i - 1) % n
            F += [(a, b, c), (a, c, d)]
    F += [(4 * n, (i + 1) % n, i) for i in range(n)] + [(4 * n + 1, 3 * n + i, 3 * n + (i + 1) % n) for i in range(n)]
    s.mesh(V, F, s.light)
    for x, y, z, r in ((3, 12, 2, 3.4), (-3.5, 21, 0, 2.6), (2, 31, 1, 2.0), (-1, 47, 0, 3.0), (6, 55, 0, 1.9)):
        s.stone((x, y, z), r, s.glow, turn=(20 * r, 31 * r, 0))
    s.turn, s.at, s.fill = (15, 8, 9), (0, -3, 0), .8


def maths(s):
    """Squares in squares, each turned a little more than the last."""
    t = 9.0
    k = 1 / (math.cos(math.radians(t)) + math.sin(math.radians(t)))
    size = 92.0
    for i in range(13):
        w = max(1.5, size * .047)
        sq = bar(0, 0, size, size, .8)
        s.slab(sq - bar(0, 0, size - 2 * w, size - 2 * w, .3) if i < 12 else sq, 7, s.glow if i == 12 else s.light,
               at=(0, 0, -i * 5.2), turn=(0, 0, t * i), bevel=.5)
        size *= k
    s.turn, s.at = (-10, 24, 8), (0, 0, 6)


def space(s):
    """A planet, and its rings as thin as they are."""
    p = s.empty(s.root, turn=(-68, -17, 0))
    for r0, r1, m in ((36, 39.4, s.light), (41, 48, s.light), (49.2, 50.6, s.mid), (52, 57.6, s.light)):
        s.slab(disc(0, 0, r1) - disc(0, 0, r0), .8, m, parent=p, bevel=.2)
    s.ball((0, 0, 0), 28, s.light)
    s.ball((-41, 30, 10), 4.4, s.glow)
    s.turn, s.fill = (0, 0, 0), .4


def round_(points, n=10):
    """A smooth closed outline through [points]; one given a third number, 0,
    is a corner."""
    out, k = [], len(points)
    for i in range(k):
        p0, p1, p2, p3 = (points[(i + j) % k] for j in (-1, 0, 1, 2))
        if len(p1) > 2:
            p0 = p1
        if len(p2) > 2:
            p3 = p2
        for t in (j / n for j in range(n)):
            out.append(tuple(.5 * (2 * p1[c] + (p2[c] - p0[c]) * t + (2 * p0[c] - 5 * p1[c] + 4 * p2[c] - p3[c]) * t * t
                                   + (3 * p1[c] - p0[c] - 3 * p2[c] + p3[c]) * t ** 3) for c in (0, 1)))
    return poly(*out)


def psychology(s):
    """A head, and the knot in it."""
    head = round_([(-22, 40), (-33, 25), (-36.5, 13), (-35.5, 5), (-41, -4), (-46, -11), (-42, -14.5), (-37.5, -16),
                   (-39.6, -20), (-36.6, -22.6), (-38, -27), (-34.6, -31), (-35.4, -37), (-29, -42.6), (-15, -40.6),
                   (-11, -50, 0), (24, -50, 0), (23, -33), (35, -14), (43, 8), (38, 30), (22, 45), (0, 49)])
    x, y, r = 1.5, 13, 25
    s.slab(soft(head, .9) - disc(x, y, r), 15, s.light, bevel=2)
    s.ring(r, 1.3, s.light, at=(x, y, 6.4))
    knot = []
    for i in range(1200):
        t = i / 1200 * 2 * math.pi
        a, b = 5 * t + .9 * math.sin(3 * t + 1), 7 * t + .8 * math.sin(2 * t)
        k = 17.6 + 3.2 * math.sin(4 * t + .6)
        knot.append((x + k * math.sin(b) * math.cos(a), y + k * math.cos(b), 1 + .7 * k * math.sin(b) * math.sin(a)))
    s.tube(knot, 1.5, s.light, closed=True)
    s.turn, s.fill = (3, 23, 0), .5


def technology(s):
    """A chip, and the ways out of it."""
    s.slab(bar(0, 0, 96, 96, 12), 4, s.dark, at=(0, 0, -4), bevel=1.4)
    s.slab(bar(0, 0, 40, 40, 6), 11, s.light, at=(0, 0, 3), bevel=1.5)
    s.slab(bar(0, 0, 22, 22, 3), 2, s.glow, at=(0, 0, 9), bevel=.6)
    for q in range(4):
        e = s.empty(s.root, turn=(0, 0, 90 * q))
        for x, out, far in ((-14, -30, 38), (-7, -13, 44), (0, 0, 34), (7, 13, 44), (14, 30, 38)):
            mid = 25 + abs(x) * .28
            s.tube([(x, 20, -.6), (x, mid, -.6), (out, mid + abs(out - x), -.6), (out, max(far, mid + abs(out - x) + 2), -.6)], 1.1, s.light, parent=e)
            s.ball((out, max(far, mid + abs(out - x) + 2), -.4), 2.3, s.light, parent=e)
    s.turn, s.at = (-42, 0, 32), (0, 3, 0)


def history(s):
    """What was held up is gone; the column is there."""
    s.lathe(side([(15.2, 20), (15.6, 12), (16.8, -12), (17.8, -33)], 10), s.light, flutes=20, steps=480, sharp=24)
    s.lathe(side([(16.4, 25.4), (20.4, 23.4), (20.6, 20.6), (16.2, 18.6)], 8), s.light)
    s.lathe(side([(17.6, -33), (22.6, -35.6), (22.6, -38.6), (19.4, -40.4), (24.4, -42.6), (24.4, -45.4), (21, -47)], 8), s.light)
    s.slab(bar(0, 0, 53, 53, 1), 5, s.light, at=(0, -49.4, 0), turn=(90, 0, 0), bevel=1)
    # The two scrolls, and what goes from one to the other.
    for k in (-1, 1):
        s.slab(disc(0, 0, 12.4), 31, s.light, at=(k * 20.4, 27, 0), bevel=1.2)
        line = []
        for i in range(261):
            u = i / 260
            r, a = 12.2 * (.24 ** u), math.pi / 2 - k * 2 * math.pi * 3.1 * u
            line.append((r * math.cos(a), r * math.sin(a), 0, 1 - .45 * u))
        for z in (-15.6, 15.6):
            s.tube(line, 1.2, s.light, at=(k * 20.4, 27, z))
            s.ball((k * 20.4, 27, z), 2.6, s.pearl)
    band = sh.path("M -20 39.4 L 20 39.4 L 20 33 C 11 33 8 29.4 0 29.4 C -8 29.4 -11 33 -20 33 Z")
    s.slab(band, 30, s.light, bevel=.8)
    s.slab(bar(0, 28, 34, 10, 1), 25, s.light, bevel=.8)
    for z in (-15.4, 15.4):
        s.tube([(-20.4, 39.2, z), (20.4, 39.2, z)], 1.2, s.light)
    s.slab(bar(0, 0, 50, 38, 1), 4.6, s.light, at=(0, 42.8, 0), turn=(90, 0, 0), bevel=1.1)
    s.turn, s.at = (10, 25, 0), (0, 2, 0)


def human_body(s):
    """A fingerprint: nobody else has it."""
    whole = sh.oval(0, 0, 38, 51)
    up = puff(whole, 13, 30)
    lines = []
    for i in range(10):
        r = 3.4 + i * 4.5
        cx, cy = 1.4 * math.sin(i * .9), 5 + i * .35
        lines.append(LineString([(cx - r * 1.06, -70), (cx - r * 1.02, -30), *sh.arc(cx, cy, r, 180, 0, 60), (cx + r * 1.02, -30), (cx + r * 1.1, -70)]))
    cuts = unary_union([disc(x, y, 2.6) for x, y in ((-12, -12), (17, 14), (22, -22), (-26, 8), (6, -30), (-4, 27), (30, 2), (-19, -34), (10, 41))])
    for l in lines:
        for g in getattr((l & whole.buffer(-1)) - cuts, "geoms", [(l & whole.buffer(-1)) - cuts]):
            if g.length < 5:
                continue
            n = max(6, int(g.length / 1.5))
            pts = [g.interpolate(k / n, normalized=True) for k in range(n + 1)]
            s.tube([(p.x, p.y, up(p.x, p.y)) for p in pts], 1.45, s.light)
    s.turn, s.fill = (6, -24, -9), .6


def philosophy(s):
    """A maze, and what stands in the middle of it."""
    gaps = {10: [(200, 40)], 18: [(20, 26)], 26: [(140, 20), (320, 18)], 34: [(70, 15)], 42: [(230, 13)], 50: [(340, 11)]}
    for r, holes in gaps.items():
        w = disc(0, 0, r) - disc(0, 0, r - 2.4)
        for a, half in holes:
            far = 90
            w = w - poly((0, 0), *[(far * math.cos(math.radians(a + d)), far * math.sin(math.radians(a + d))) for d in (-half, 0, half)])
        s.slab(w, 11, s.light, bevel=.5)
    for a, r0, r1 in ((250, 10, 18), (75, 18, 26), (185, 18, 26), (15, 26, 34), (255, 34, 42), (120, 34, 42), (300, 42, 50), (45, 42, 50)):
        s.slab(affinity.rotate(box(r0 - 1.4, -1.1, r1 - 1.2, 1.1), a, origin=(0, 0)), 11, s.light, bevel=.5)
    s.slab(disc(0, 0, 51), 2, s.dark, at=(0, 0, -7))
    s.ball((0, 0, 0), 5.2, s.glow)
    s.turn, s.at, s.fill = (-47, 0, 0), (0, 2, 0), .7


def pop_culture(s):
    """A star, and the ones behind it."""
    def star(R, r):
        return [((R if i % 2 == 0 else r) * math.cos(math.radians(90 + 36 * i)), (R if i % 2 == 0 else r) * math.sin(math.radians(90 + 36 * i))) for i in range(10)]
    p = star(33, 13.4)
    V = [(0, 0, 12), *[(x, y, 0) for x, y in p], (0, 0, -9)]
    F = [(0, 1 + i, 1 + (i + 1) % 10) for i in range(10)] + [(11, 1 + (i + 1) % 10, 1 + i) for i in range(10)]
    s.mesh(V, F, s.light)
    for i, R in enumerate((41, 48.5, 56)):
        a, b = poly(*star(R, R * .405)), poly(*star(R - 5.4, (R - 5.4) * .405))
        s.slab(a - b, 3, (s.light, s.mid, s.mid)[i], at=(0, 0, -9 - i * 9), bevel=.5)
    s.turn, s.at = (-6, -24, 7), (0, -2, 6)


def nature(s):
    """A fern before it opens."""
    cx, cy, R, turns = 3.0, 8.0, 41.0, 2.95

    def curl(u):  # the frond, from where it leaves the stem to its eye
        a = math.pi - 2 * math.pi * turns * u
        r = 1.6 + (R - 1.6) * (1 - u) ** 1.12
        return cx + r * math.cos(a), cy + r * math.sin(a)
    stem = _bend([(-13, -66, 0), (-24, -47, 0), (-34, -22, 0), (cx - R, cy, 0)], 24)
    line = [(x, y) for x, y, _ in stem[:-1]] + [curl(i / 320) for i in range(321)]
    n = len(line)
    thick = lambda i: 4.1 - 3.0 * (i / n) ** .75
    s.tube([(x, y, 0, thick(i)) for i, (x, y) in enumerate(line)], 1, s.light)
    # Its leaves, two by two, each still rolled up on itself.
    far, last = [0.0], line[0]
    for p in line[1:]:
        far.append(far[-1] + math.hypot(p[0] - last[0], p[1] - last[1]))
        last = p
    at, i = 22.0, 0
    while at < far[-1] - 3:
        while far[i] < at:
            i += 1
        (x0, y0), (x1, y1) = line[i - 1], line[min(n - 1, i + 1)]
        d = math.hypot(x1 - x0, y1 - y0)
        tx, ty = (x1 - x0) / d, (y1 - y0) / d
        nx, ny = -ty, tx  # out of the curl
        u = at / far[-1]
        long = 17.5 * (1 - u) ** .62 * min(1, .34 + u * 3.4) + 1.6
        for z in (-1, 1):
            P = []
            for j in range(34):
                v = j / 33
                turn = 5.8 * v ** 1.9  # it goes straight, and then in
                step = long / 33 * (1 - .55 * v)
                if not P:
                    q = [line[i][0], line[i][1], z * thick(i) * .5]
                else:
                    c, e = math.cos(turn), math.sin(turn)
                    q = [q[0] + step * (nx * c + tx * e), q[1] + step * (ny * c + ty * e), q[2] + z * step * .62 * (1 - v)]
                P.append((*q, max(.16, (1 - .7 * v) * thick(i) * .42)))
            s.tube(P, 1, s.light)
        at += 2.0 + 3.0 * (1 - u)
    s.ball((*curl(1), 0), 2.7, s.pearl)
    s.turn, s.at, s.fill = (-8, -30, -6), (-1, 4, -4), .8


def language(s):
    """The tower they were building when they stopped understanding each other:
    one street that goes round it to the top."""
    arch = lambda w, h: sh.join(box(-w, 0, w, h - w), disc(0, h - w, w))
    n, turns = 120, 6.0

    def way(i):  # how far out it is there, and how high
        u = i / n
        return 45.5 - 6.1 * u, -50 + 15.8 * u - .42 * u * u
    P = lambda r, y, i: (r * math.sin(2 * math.pi * i / n), y, r * math.cos(2 * math.pi * i / n))
    V, F, m = [], [], int(n * turns)
    for i in range(-n, m + 1):  # its first turn comes up out of the ground
        (r, y), (r1, y1) = way(i), way(i + n)
        V += [P(r, max(y, -50) - 2, i), P(r, y1, i), P(r1 - 1.5, y1, i)]
    for i in range(m + n):
        a, b = 3 * i, 3 * i + 3
        F += [(a, b, b + 1, a + 1), (a + 1, b + 1, b + 2, a + 2)]
    s.mesh(V, F, s.light)
    s.tube([P(way(i)[0] + .25, way(i + n)[1], i) for i in range(-n, m + 1)], 1.15, s.light)
    r, y = way(m)
    s.lathe([(.02, way(m + n)[1]), (r - .4, way(m + n)[1]), (r - .4, y - 4), (.02, y - 4)], s.mid)
    i = -n * .62
    while i < m - 3:
        r, y = way(i)
        y = max(y, -50)
        t = 360 * i / n
        tall = way(i + n)[1] - y
        s.slab(arch(2.7 - max(0, i) / m, tall * .6), 1.4, s.dark, at=P(r - .3, y + 1.4, i), turn=(0, t, 1.2), bevel=.2)
        i += 11.0 / (2 * math.pi * r) * n
    s.turn, s.at = (19, 34, -3), (0, 10.5, -14)


def weird_facts(s):
    """Nine cubes in a ring that cannot be: every one in front of the next.
    Seen from their corner, and flat, three steps along each side come back to
    where they began; the last is laid over the first by make.py."""
    from mathutils import Quaternion, Vector
    a, step = 20.0, 25.0
    P = [(i, 0, 0) for i in range(3)] + [(3, i, 0) for i in range(3)] + [(3, 3, i) for i in range(3)]
    if s.part == 1:
        P[0] = (3, 3, 3)
    r = s.empty(s.root)
    mid = Vector([sum(p[k] for p in P[1:]) / 9 for k in range(3)])
    q = Quaternion((0, 0, 1), math.radians(30)) @ Vector((1, 1, 1)).rotation_difference(Vector((0, 0, 1)))
    for p in P:
        for o in s.slab(bar(0, 0, a, a, 1.4), a, s.light, bevel=1.2):
            o.parent = r
            o.location = q @ (Vector(p) * step * .045)
            o.rotation_mode = "QUATERNION"
            o.rotation_quaternion = q
    c = q @ (Vector((2.1, 1.05, .33)) * step * .045)
    r.location = (-c.x, -c.y, -c.z)
    s.turn, s.flat, s.fill = (0, 0, 0), 5.6, .5


def sport(s):
    """A stadium, tier on tier."""
    def ring(a):
        return bar(0, 0, 40 + 2 * a, 12 + 2 * a, 6 + a)
    s.slab(ring(9), 1.6, s.light, at=(0, 0, -1), bevel=.4)
    s.slab(ring(6) - ring(5.1), 1, s.glow, at=(0, 0, .4), bevel=.2)
    s.slab(bar(0, 0, 1, 22, .3), 1, s.glow, at=(0, 0, .4), bevel=.2)
    for i in range(8):
        a = 12 + i * 3.5
        s.slab(ring(a + 2.6) - ring(a), 3 + i * 3.4, s.light if i % 3 else s.mid, at=(0, 0, (3 + i * 3.4) / 2 - 1.5), bevel=.45)
    s.turn, s.at = (-55, 0, 14), (0, 0, 0)


def cinema(s):
    """A reel, full."""
    holes = unary_union([disc(29 * math.cos(math.radians(90 + 72 * i)), 29 * math.sin(math.radians(90 + 72 * i)), 11.6) for i in range(5)])
    face = disc(0, 0, 50) - holes - disc(0, 0, 4.6)
    s.slab(face, 3, s.light, at=(0, 0, 9), bevel=1)
    s.slab(face, 3, s.light, at=(0, 0, -9), turn=(0, 0, 36), bevel=1)
    for i in range(12):
        s.slab(disc(0, 0, 44 - i * .1) - disc(0, 0, 13), .9, s.mid, at=(0, 0, -6.6 + i * 1.2), bevel=.25)
    s.slab(disc(0, 0, 11) - disc(0, 0, 4.6), 22, s.light, bevel=1)
    s.turn = (-7, -38, 6)


def music(s):
    """Keys, as a hand has just gone over them."""
    for i in range(9):
        x = -44 + i * 11
        a = 15 * math.exp(-((i - 5.4) / 1.5) ** 2) - 3 * math.sin(i * 1.1)
        e = s.empty(s.root, at=(x, 44, 0), turn=(a, 0, 0))
        s.slab(bar(0, -45, 9.9, 90, 1.6), 8, s.light, parent=e, bevel=1)
        if i % 7 not in (2, 6) and i < 8:
            a2 = 15 * math.exp(-((i + .5 - 5.4) / 1.5) ** 2) - 3 * math.sin((i + .5) * 1.1)
            f = s.empty(s.root, at=(x + 5.5, 44, 5), turn=(a2, 0, 0))
            s.slab(bar(0, -28, 6.2, 56, 1.2), 9, s.dark, parent=f, bevel=1)
    s.turn, s.at = (-30, -20, -10), (2, 2, 0)


def art(s):
    """A frame in a frame, and at the end of them the picture."""
    for i in range(6):
        w, h = 74, 92
        f = bar(0, 0, w, h, .6) - bar(0, 0, w - 11, h - 11, .4)
        s.slab(f, 4, s.light, at=(i * 3.4, i * 1.2, -i * 22), bevel=1.5)
    s.slab(bar(0, 0, 63, 81, .4), 2, s.glow, at=(17, 6, -112), bevel=.3)
    s.turn, s.at, s.rim = (0, -17, 0), (-3, 0, 4), 1.4


def medicine(s):
    """A capsule, and what is in it: grain by grain."""
    r, d = 20.0, 5.7
    cap = [(r * math.sin(math.radians(a)), 32 + r * math.cos(math.radians(a))) for a in range(0, 91, 5)]
    s.lathe([(max(.02, x), y) for x, y in cap] + [(r, -2.2), (r - .9, -3.2), (.02, -3.2)], s.light)
    core = [(13.4 * math.cos(math.radians(a)), -30 - 13.4 * math.sin(math.radians(a))) for a in range(0, 91, 6)]
    s.lathe([(.02, -3), (13.4, -3), *core[:-1], (.02, core[-1][1])], s.dark)
    rows, y = [], -5.6
    while y > -30:
        rows.append((r - 2.9, y))
        y -= d * .87
    a = 7.0
    while a < 88:
        rows.append(((r - 2.9) * math.cos(math.radians(a)), -30 - (r - 2.9) * math.sin(math.radians(a))))
        a += math.degrees(d * .87 / (r - 2.9))
    for j, (q, y) in enumerate(rows):
        k = max(1, int(2 * math.pi * q / d))
        for i in range(k):
            t = 2 * math.pi * (i + .5 * (j % 2)) / k
            away = max(0, j - 5) * s.random.uniform(0, .55)
            s.ball((q * math.cos(t) * (1 + away * .06), y - away * 1.2, q * math.sin(t) * (1 + away * .06)), 2.75, s.glow if s.random.random() < .1 else s.light)
    for x, y, z, b in ((-4, -58, 4, 2.7), (5, -61, 2, 2.4), (-1, -67, 5, 2.2), (9, -70, 0, 1.9), (2, -76, 3, 1.6)):
        s.ball((x, y, z), b, s.light)
    s.turn, s.at = (14, 0, -31), (-3, 4, 0)


def food(s):
    """A fork, and what it has turned round itself."""
    f = s.empty(s.root, turn=(0, -24, 0))
    s.slab(soft(sh.join(poly((-2.1, 66), (2.1, 66), (1.7, 24), (-1.7, 24)), sh.path("M -1.8 27 C -2.4 18 -11 17 -11 5 L 11 5 C 11 17 2.4 18 1.8 27 Z")), .8), 3, s.light, parent=f, bevel=1)
    for x in (-9.4, -3.15, 3.15, 9.4):
        s.slab(soft(poly((x - 1.55, 7), (x + 1.55, 7), (x + 1.2, -30), (x, -34), (x - 1.2, -30)), .4), 2.4, s.light, parent=f, bevel=.8)
    for k in range(19):
        ph, turns, big = s.random.uniform(0, 6.3), s.random.uniform(2.0, 3.0), s.random.uniform(27, 34)
        lo, hi, lean, by = s.random.uniform(-47, -39), s.random.uniform(-9, 1), s.random.uniform(-3.4, 3.4), s.random.uniform(0, 6.3)
        P = []
        for i in range(150):
            u = i / 149
            r = 3 + big * math.sin(math.pi * (.03 + .94 * u)) ** .62
            a = ph + turns * 2 * math.pi * u
            P.append((r * math.cos(a), hi + (lo - hi) * u + lean * math.sin(a + by), r * .9 * math.sin(a)))
        s.tube(P, 1.75, s.glow if k == 4 else s.light)
    s.turn, s.at = (13, 0, -15), (0, 0, 0)


def life(s):
    """An hourglass, with most of it still to come."""
    o = side([(27, 42), (28, 31), (19, 12), (3.2, 0), (19, -12), (28, -31), (27, -42)])
    s.lathe(o, s.glass(), sharp=60)
    s.lathe([(.02, 22.6), (10, 23.6), (22.6, 21.4), (23, 19.6), (16.6, 10.4), (8, 4.6), (1.4, .4), (.02, 0)], s.glow, sharp=60)
    s.lathe(side([(.02, -29), (5, -31), (13, -36.6), (22, -41), (22, -42), (.02, -42)], 8), s.glow)
    s.tube([(0, 0, 0), (0, -30, 0)], .6, s.glow)
    for k in (-1, 1):
        s.lathe([(q, k * y) for q, y in side([(.02, 50), (30, 50), (35.6, 48.4), (35.6, 45.6), (31, 44.4), (31, 42.4), (.02, 42.4)], 8)][::k], s.light)
    for a in (28, 148, 268):
        x, z = 31 * math.cos(math.radians(a)), 31 * math.sin(math.radians(a))
        for h in (0, math.pi):  # two strands, one round the other
            s.tube([(x + 1.25 * math.cos(h + y * .28), y, z + 1.25 * math.sin(h + y * .28)) for y in [v * .8 for v in range(-55, 56)]], 1.25, s.light)
    s.turn = (11, 12, 13)


def thinking(s):
    """A bulb drawn in wire, and what is lit inside it."""
    o = side([(1, 50), (16, 47), (29, 35), (33, 20), (27, 3), (16, -13), (13, -22)])
    for i in range(16):
        t = 2 * math.pi * i / 16
        s.tube([(r * math.cos(t), y, r * math.sin(t)) for r, y in o], .62, s.light)
    for y in (20, 38):
        s.ring(wide_at(o, y), .62, s.light, at=(0, y, 0), turn=(90, 0, 0))
    for i, y in enumerate((-24.5, -30, -35.5, -41)):
        s.ring(12.2 - i * .7, 2.5, s.light, at=(0, y, 0), turn=(90, 0, 0))
    s.lathe(side([(9, -43), (7, -47), (2, -49.5), (.02, -50)], 6), s.light)
    s.tube(_bend([(-5, -20, 0), (-6, 0, 0), (-12, 14, 3), (-7, 25, 3), (0, 15, 0), (7, 25, -3), (12, 14, -3), (6, 0, 0), (5, -20, 0)]), 1.25, s.glow)
    s.turn = (15, 0, 15)


# ── The skills ────────────────────────────────────────────────────────────
def critical(s):
    """A lens: what is under it is seen."""
    cx, cy, R, step = -9, 10, 31, 8.2
    for i in range(-7, 8):
        for j in range(-7, 8):
            x, y = i * step, j * step
            if math.hypot(x - cx, y - cy) > R + 4.5 and abs(x) < 52 and abs(y) < 52:
                s.ball((x, y, -6), 1.25, s.light)
    for i in range(-2, 3):
        for j in range(-2, 3):
            if math.hypot(i, j) < 1.9:
                s.ball((cx + i * 14.4, cy + j * 14.4, -2), 4.6, s.glow if (i, j) == (0, 0) else s.light)
    s.ring(R, 2.6, s.light, at=(cx, cy, 5))
    a = math.radians(-46)
    p = lambda d: (cx + d * math.cos(a), cy + d * math.sin(a), 5)
    s.tube([p(R + 2), p(R + 11)], 2.4, s.light)
    s.tube([p(R + 11), p(R + 38)], 4.4, s.light)
    s.turn = (-6, 21, 0)


def decisions(s):
    """One way, then two."""
    n = 10
    for i in range(n):
        k = i - (n - 1) / 2
        left = i < n / 2
        far = (-1 if left else 1) * (13 + abs(k) * 5.6)
        P = [(k * 4.3, -54, 0), (k * 4.3, -30, 0), (k * 4.3, -14, 0), ((k * 4.3 + far) / 2, 6, 3 if left else -3), (far, 24, 6 if left else -6), (far * 1.06, 52, 8 if left else -8)]
        s.tube(_bend(P), 1.75, s.light if left else s.mid)
        if left:
            s.ball((far * 1.06, 52, 8), 2.6, s.glow)
    s.turn, s.at = (-16, 19, 0), (0, 0, 0)


def money_skill(s):
    """A coin, and the one behind it."""
    def coin(at, turn, m):
        e = s.empty(s.root, at=at, turn=turn)
        s.slab(coin_edge(40), 8, m, parent=e, bevel=.4)
        for z in (4.4, -4.4):
            s.slab(disc(0, 0, 39) - disc(0, 0, 34.5), 1.6, m, at=(0, 0, z), parent=e, bevel=.6)
            s.slab(disc(0, 0, 30.5) - disc(0, 0, 29), 1.2, m, at=(0, 0, z), parent=e, bevel=.4)
            s.slab(bar(0, 0, 20, 20, 1.5, 45) - bar(0, 0, 13, 13, .8, 45), 1.6, m, at=(0, 0, z), parent=e, bevel=.5)
    coin((18, 9, -30), (0, 24, 0), s.mid)
    coin((-9, -5, 6), (0, -29, 0), s.light)
    s.turn = (-9, 0, -8)


def numbers(s):
    """A die, on its corner."""
    a = 58.0
    s.slab(bar(0, 0, a, a, 6), a, s.light, bevel=5)
    q, h = 14.5, a / 2
    spots = {(0, 0, 1): [(0, 0), (-q, -q), (q, q), (-q, q), (q, -q)], (1, 0, 0): [(-q, q), (0, 0), (q, -q)], (0, 1, 0): [(0, 0)]}
    for face, at in spots.items():
        for u, v in at:
            c = (u, v, h) if face[2] else (h, v, -u) if face[0] else (u, h, -v)
            s.lathe(plate(5.2, -.3, .7, .2), s.dark, at=c, turn=(90, 0, 0) if face[2] else (0, 0, 90) if face[0] else (0, 0, 0))
    s.turn, s.fill = (33, -39, 9), .8


def talk(s):
    """Two who speak: one is heard, the other waits."""
    a = soft(sh.join(bar(0, 5, 62, 46, 17), poly((-22, -10), (-27, -31), (0, -14))), 2.2)
    behind = affinity.translate(affinity.scale(a, -1, 1, origin=(0, 0)), 19, 17)
    s.tube([(x, y, 0) for x, y in list(behind.simplify(.05).exterior.coords)[:-1]], 1.9, s.light, closed=True)
    s.slab(affinity.translate(a, -14, -13), 13, s.light, at=(0, 0, 20), bevel=2.4)
    for x in (-14, 0, 14):
        s.slab(disc(x - 14, -8, 3.6), 2, s.dark, at=(0, 0, 26.6), bevel=.6)
    s.turn, s.at = (-7, -26, -4), (0, 3, 0)


def persuade(s):
    """A horn, and how far it goes."""
    e = s.empty(s.root, at=(-21, -13, 0), turn=(0, 0, -57))
    s.lathe(side([(23, 22), (15, 10), (9, -6), (7.4, -14)], 12) + [(.02, -14)], s.light, parent=e)
    s.lathe([(.02, 21.4), (21, 21.4), (21, 21), (.02, 21)], s.dark, parent=e, at=(0, -1.4, 0))
    s.ring(23, 1.4, s.light, parent=e, at=(0, 22, 0), turn=(90, 0, 0))
    s.lathe(plate(8.8, -29, 15, 2.4), s.light, parent=e)
    s.slab(soft(poly((-4, 0), (5, 0), (6, -22), (-3, -24)), 1.4), 6, s.light, at=(-31, -23, 0), bevel=1.4)
    for i, R in enumerate((27, 33, 40)):
        s.ring(R, 1.5 - i * .22, (s.glow, s.light, s.light)[i], parent=e, at=(0, 34 + i * 12, 0), turn=(90, 0, 0))
    s.turn, s.at = (10, -34, 0), (-3, 0, 0)


def people(s):
    """A crowd, and one of them."""
    body = side([(.02, 19), (3.6, 17.4), (5.4, 11), (6.6, 0), (8.6, -9), (8.6, -11), (.02, -11)], 8)
    for r in range(5):
        for c in range(5):
            x, z = (c - 2) * 21 + (10.5 if r % 2 else 0) - 5, 22 - r * 22
            one = (r, c) == (1, 2)
            m = s.glow if one else s.mid
            s.lathe(body, m, at=(x, 0, z), steps=64)
            s.ball((x, 24.5, z), 6.6, m)
    s.turn, s.at, s.lens = (31, -14, 0), (0, -2, -30), 66


def fakes(s):
    """A face that is put on: only its front is there."""
    face = soft(poly((-40, 47), (-18, 43), (0, 46), (18, 43), (40, 47), (43, 20), (39, -8), (24, -36), (0, -50),
                     (-24, -36), (-39, -8), (-43, 20)).buffer(3), 5)
    eye = soft(sh.path("M-31 12 C-26 23 -14 23 -8 12 C-14 8 -25 7 -31 12 Z"), .8)
    smile = soft(sh.path("M-26 -11 C-15 -20 15 -20 26 -11 C20 -31 7 -36 0 -36 C-7 -36 -20 -31 -26 -11 Z"), .8)
    face = face - eye - affinity.scale(eye, -1, 1, origin=(0, 0)) - smile

    def z(x, y):
        dome = 31 * math.sqrt(max(0, 1 - (x / 52) ** 2 * .92 - ((y + 2) / 62) ** 2 * .6))
        nose = 13 * math.exp(-(x / 6.5) ** 2) * (1 / (1 + math.exp((y - 17) / 3.4))) * (1 / (1 + math.exp((-7 - y) / 1.7)))
        brow = 4.5 * math.exp(-((y - 27 + .010 * (abs(x) - 20) ** 2) / 4.6) ** 2)
        return dome + nose + brow
    s.skin(face, z, thick=2.6, step=.5)
    s.turn, s.at, s.fill = (2, 33, -7), (-3, 1, -14), .5


def science_skill(s):
    """What goes round what."""
    for i, m in enumerate((s.light, s.light, s.light)):
        e = s.empty(s.root, turn=(0, 0, 60 * i + 15))
        f = s.empty(e, turn=(69, 0, 0))
        s.ring(49, 1.25, m, parent=f)
        a = math.radians((40, 205, 310)[i])
        s.ball((49 * math.cos(a), 49 * math.sin(a), 0), 4.4, s.glow, parent=f)
    for x, y, z in ((0, 0, 7), (6.5, 3, 0), (-6, 4, 1), (1, -7.4, 1), (-1, 7, -3), (4.6, -4, -4), (-6, -4, -3)):
        s.ball((x, y, z), 5.8, s.light)
    s.turn = (-9, -14, 0)


def focus(s):
    """An iris, closing on one thing."""
    n = 9
    for i in range(n):
        blade = disc(0, 0, 47) & poly((-60, 13), (60, 13), (60, 70), (-60, 70)) & disc(-20, 22, 48)
        e = s.empty(s.root, turn=(0, 0, i * 360 / n))
        s.slab(soft(blade, .6), 1.5, s.light, parent=e, turn=(0, 9, 0), bevel=.4)
    s.slab(disc(0, 0, 52) - disc(0, 0, 46.5), 11, s.light, bevel=1.8)
    s.ball((0, 0, -9), 7.2, s.glow)
    s.turn = (-10, -27, 0)


def lead(s):
    """The king."""
    o = side([(.02, 36), (6, 35), (12.6, 31), (12, 24), (8.8, 12), (8.2, 10)], 10) + side([(13, 9), (14.4, 7), (12, 5), (8, 4), (6.6, -4), (7.4, -16), (11, -26), (14.6, -30)], 10) + \
        side([(20.5, -31), (22, -33.4), (20.5, -36), (19, -37), (24, -38.6), (27, -42.6), (27, -47), (25.6, -49), (.02, -49)], 8)
    s.lathe(o, s.light, sharp=34)
    s.slab(sh.join(bar(0, 43, 3.8, 15, .5), bar(0, 44.6, 11.5, 3.8, .5)), 3.8, s.light, bevel=.8)
    s.turn, s.rim = (13, 0, 7), 1.5


def culture(s):
    """An amphora, and the line that goes round it."""
    o = side([(11, 47), (9.6, 42), (7.6, 34), (9.4, 27), (18, 19), (26.5, 5), (25.5, -12), (15.5, -33), (8.4, -43)])
    s.lathe([(.02, 47), *o, (.02, -43)], s.matter(.5, .3, .5), sharp=60)
    s.ring(12, 1.9, s.light, at=(0, 48, 0), turn=(90, 0, 0))
    s.lathe(side([(8.6, -42), (13.6, -46), (14, -49), (.02, -49)], 8), s.light)
    out = lambda u, y, up=.35: ((wide_at(o, y) + up) * math.sin(u), y, (wide_at(o, y) + up) * math.cos(u))
    for y in (15.2, -13.4):
        s.tube([out(2 * math.pi * i / 160, y) for i in range(160)], .62, s.glow, closed=True)
    n, tall, foot = 12, 4.6, -9.8
    key = [(0, 0), (0, 4.6), (4.1, 4.6), (4.1, 1.35), (1.45, 1.35), (1.45, 3.1), (2.75, 3.1)]
    for i in range(n):
        P = []
        for (a, b), (c, d) in zip(key, key[1:]):
            k = max(2, int(math.hypot(c - a, d - b) * 6))
            P += [(a + (c - a) * j / k, b + (d - b) * j / k) for j in range(k + 1)]
        s.tube([out(2 * math.pi * (i + u / 5.2) / n, foot + v * tall) for u, v in P], .95, s.glow)
    s.tube([out(2 * math.pi * i / 160, foot) for i in range(160)], .95, s.glow, closed=True)
    for i in range(22):  # leaves on its shoulder
        u = 2 * math.pi * i / 22
        s.tube([(*out(u, y), .25 + 1.0 * math.sin(math.pi * (27.4 - y) / 9.6)) for y in [27 - j * .55 for j in range(17)]], .95, s.light)
    for k in (-1, 1):
        s.tube(_bend([(k * 8.6, 41, 0), (k * 17, 43.4, 0), (k * 25.6, 36, 0), (k * 26, 25, 0), (k * 18.6, 17, 0)]), 2.1, s.light)
    s.turn = (13, 24, -9)


# ── The chapters with their own ───────────────────────────────────────────
def prices(s):
    """A trolley, all wire."""
    def at(t, u, v):  # t from the floor of the basket to its rim, u along it, v across
        x0, x1, z, y = -21 - 12 * t, 27 + 12 * t, 11 + 7 * t, -12 + 37 * t + (6 * t * (1 - u))
        return (x0 + (x1 - x0) * u, y, z * (2 * v - 1))
    for t, r in ((0, 1.0), (.25, .7), (.5, .7), (.75, .7), (1, 1.75)):
        s.tube([at(t, 0, 0), at(t, 1, 0), at(t, 1, 1), at(t, 0, 1)], r, s.light, closed=True)
    for i in range(12):
        for v in (0, 1):
            s.tube([at(0, i / 11, v), at(1, i / 11, v)], .62, s.light)
        s.tube([at(0, i / 11, 0), at(0, i / 11, 1)], .62, s.light)
    for i in range(1, 6):
        for u in (0, 1):
            s.tube([at(0, u, i / 6), at(1, u, i / 6)], .62, s.light)
    s.tube(_bend([at(1, 0, 0), (-43, 34, -18), (-46, 36, -14), (-46, 36, 14), (-43, 34, 18), at(1, 0, 1)]), 1.75, s.glow)
    for z in (-13, 13):
        s.tube(_bend([(-33, 28, z * 1.36), (-29, 4, z), (-24, -20, z), (-19, -33, z), (-8, -36, z), (30, -36, z)]), 1.5, s.light)
        for x in (-17, 28):
            s.ring(5.4, 1.7, s.light, at=(x, -44, z))
            s.ball((x, -44, z), 1.6, s.glow)
            s.tube([(x, -36, z), (x, -44, z)], 1.1, s.light)
    s.tube([(30, -36, -13), (30, -36, 13)], 1.5, s.light)
    s.turn, s.at = (17, -33, 0), (2, 4, 0)


def money(s):
    """A safe."""
    s.slab(bar(0, 0, 88, 88, 11), 44, s.light, at=(0, 0, -24), bevel=2.6)
    s.slab(bar(0, 0, 76, 76, 6) - disc(0, 0, 33.4), 3, s.light, at=(0, 0, -1.4), bevel=1.2)
    s.slab(disc(0, 0, 32), 7, s.light, at=(0, 0, 1), bevel=2)
    s.slab(disc(0, 0, 27.4) - disc(0, 0, 25.4), 2, s.light, at=(0, 0, 4.6), bevel=.8)
    for i in range(24):  # the numbers of its lock, as strokes
        a = 2 * math.pi * i / 24
        s.tube([(k * math.cos(a), k * math.sin(a), 4.9) for k in ((19.4 if i % 6 else 17.6), 22.6)], .62, s.pearl)
    for i in range(3):
        t = math.radians(90 + 120 * i)
        c, d = math.cos(t), math.sin(t)
        s.tube([(0, 0, 12, 1.3), (6 * c, 6 * d, 13, 1.1), (15.4 * c, 15.4 * d, 14, .9)], 1.9, s.light)
        s.ball((17 * c, 17 * d, 14.2), 3.1, s.light)
    s.lathe(plate(5.4, 4, 9, 1.4), s.light, turn=(90, 0, 0))
    s.ball((0, 0, 12.6), 3.7, s.glow)
    for y in (-19, 19):  # its hinges
        s.lathe(plate(3.3, y - 6, 12, 1), s.light, at=(-37.4, 0, 2.6))
    for x in (-30, 30):
        for z in (-8, -40):
            s.lathe(plate(5, -51, 9, 1), s.light, at=(x, 0, z))
    s.turn, s.at, s.fill = (12, -31, 0), (2, 3, 4), .7


def news(s):
    """A bubble with the money in it, and a pin."""
    x, y = -9, 7
    s.ball((x, y, 0), 38, s.glass(.92, .035))
    e = s.empty(s.root, at=(x - 1, y - 2, 0), turn=(-10, 34, -12))
    s.slab(coin_edge(17.6, 64, .7), 4.4, s.light, parent=e, bevel=.4)
    for z in (2.5, -2.5):
        s.slab(disc(0, 0, 16.6) - disc(0, 0, 14), 1.1, s.light, at=(0, 0, z), parent=e, bevel=.4)
        s.slab(bar(0, 0, 9.4, 9.4, 1, 45), 1.2, s.glow, at=(0, 0, z), parent=e, bevel=.4)
    t = math.radians(-41)
    at = lambda d, z=0: (x + d * math.cos(t), y + d * math.sin(t), z)
    s.tube([(*at(40.4), .12), (*at(44), .55), (*at(52), 1), (*at(77), 1)], 1.25, s.light)
    s.ball(at(80), 6.2, s.pearl)
    for a, b, r in ((35, 40, 6.4), (45, 27, 3.4), (-47, -34, 4.4)):
        s.ball((a, b, 4), r, s.glass(.92, .05))
    s.turn, s.at, s.fill = (0, 0, 0), (-6, 3, 0), .5


def works(s):
    """Everything holds something else."""
    for i, (x, y, t, m) in enumerate(((-22, 21, (0, 32, 0), s.light), (0, 0, (0, -44, 0), s.glow), (22, -21, (0, 32, 0), s.light))):
        e = s.empty(s.root, at=(x, y, 0), turn=t)
        s.ring(21, 4.7, m, parent=e, ry=24)
    s.turn = (-10, -8, 0)


SIGNS = {
    "science": science, "maths": maths, "space": space, "psychology": psychology, "economics": economics,
    "technology": technology, "history": history, "human_body": human_body, "philosophy": philosophy,
    "pop_culture": pop_culture, "nature": nature, "language": language, "weird_facts": weird_facts, "sport": sport,
    "cinema": cinema, "music": music, "art": art, "medicine": medicine, "food": food, "life": life, "thinking": thinking,
    "skill.critical": critical, "skill.decisions": decisions, "skill.money": money_skill, "skill.numbers": numbers,
    "skill.talk": talk, "skill.persuade": persuade, "skill.people": people, "skill.fakes": fakes,
    "skill.science": science_skill, "skill.focus": focus, "skill.lead": lead, "skill.culture": culture,
    "economics/prices": prices, "economics/money": money, "economics/ec-news": news, "economics/ec-works": works,
}

# The ones a single picture cannot say.
PARTS = {"weird_facts": 2}
