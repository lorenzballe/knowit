"""What the steps that are told show (remote/steps.json, `screens`), one scene
each, drawn with the signs' own hand and light (render.py) and each in a way of
its own: solid beside wire, iron, paper, hair, a field of coins.

    PYTHONPATH=<bpy>:<shapely> python3 tool/paths/signs/render.py <out-dir> steps/price-anchor
    python3 tool/paths/signs/make.py <out-dir>

make.py names what comes out after its bytes, `steps/price-anchor-1a2b3c4d.webp`,
and prints the name: it goes in the screen's `picture`.
"""
import math

from shapes import bar, disc, poly

K = .045  # as render.py has it


# ── The shop ──────────────────────────────────────────────────────────────
def _camera(s, e, wire=False):
    """A camera, fifty points wide: all there, or only its edges."""
    body = bar(0, 0, 52, 33, 6)
    hump = poly((-10, 16), (-7, 23), (7, 23), (10, 16))
    if not wire:
        s.slab(body, 16, s.light, parent=e, bevel=2.6)
        s.slab(hump, 12, s.light, parent=e, bevel=1.4)
        s.slab(bar(-19.5, -1, 11, 29, 4), 20.5, s.mid, parent=e, bevel=2.2)
        s.slab(disc(2, -1.5, 13.4) - disc(2, -1.5, 10.6), 11, s.light, parent=e, at=(0, 0, 12), bevel=1.3)
        s.slab(disc(2, -1.5, 10.6) - disc(2, -1.5, 7.2), 6, s.mid, parent=e, at=(0, 0, 11.5), bevel=.8)
        s.ball((2, -1.5, 6.5), 8.2, s.dark, parent=e)
        s.lathe([(3.4, 19.4), (3.6, 19), (3.6, 15)], s.glow, parent=e, at=(17, 0, 0), steps=48)
        s.slab(bar(17.5, 9.8, 8.6, 5, 1.6), 1.6, s.glow, parent=e, at=(0, 0, 8.4), bevel=.4)
        return
    r = .62
    for shape, z in ((body, 8), (hump, 6)):
        edge = list(shape.exterior.simplify(.02).coords)[:-1]
        for side in (-z, z):
            s.tube([(x, y, side) for x, y in edge], r, s.light, closed=True, parent=e)
    for x, y in ((-26, 10.5), (-26, -10.5), (26, 10.5), (26, -10.5), (-20, 16.5), (20, 16.5), (-20, -16.5), (20, -16.5)):
        s.tube([(x, y, -8), (x, y, 8)], r * .8, s.light, parent=e)
    for x, y in ((-7, 23), (7, 23)):
        s.tube([(x, y, -6), (x, y, 6)], r * .8, s.light, parent=e)
    for R, z in ((13.4, 8), (13.4, 17.5), (10.2, 17.5), (6.4, 14.5), (2.6, 13)):
        s.ring(R, r, s.light, parent=e, at=(2, -1.5, z))
    for i in range(12):
        t = 2 * math.pi * i / 12
        c, d = math.cos(t), math.sin(t)
        s.tube([(2 + 13.4 * c, -1.5 + 13.4 * d, 8), (2 + 13.4 * c, -1.5 + 13.4 * d, 17.5), (2 + 10.2 * c, -1.5 + 10.2 * d, 17.5),
                (2 + 6.4 * c, -1.5 + 6.4 * d, 14.5)], r * .7, s.light, parent=e)
    for y in (17, 19.6):
        s.ring(3.6, r * .8, s.light, parent=e, at=(17, y, 0), turn=(90, 0, 0))
    s.tube(list(bar(17.5, 9.8, 8.6, 5, 1.6).exterior.coords)[:-1], r * .8, s.light, closed=True, parent=e, at=(0, 0, 8.2))


def cameras(s):
    """Two to buy, and the dear one: it is not really there."""
    for at, turn, by, wire in (((2, 17, -26), (0, 4, 0), 1.72, True), ((-28, -27, 14), (0, 14, 0), .98, False),
                               ((29, -28, 14), (0, -12, 0), .98, False)):
        e = s.empty(s.root, at, turn)
        e.scale = (by, by, by)
        _camera(s, e, wire)
    s.turn, s.fill, s.lens = (12, -9, 0), .8, 58


def bottles(s):
    """Three bottles on a wine list: the tall one is there for the other two."""
    def bottle(at, by, m, label, cap):
        e = s.empty(s.root, at)
        e.scale = (by, by, by)
        side = [(3.3, 47), (3.9, 46.6), (3.9, 44), (3.3, 43.6), (3.2, 30), (3.9, 25), (7.0, 19), (10.2, 14.5), (11.6, 8), (11.8, 0),
                (11.8, -36), (11.2, -38), (9, -38.6)]
        from signs import side as smooth
        s.lathe(smooth(side, 8), m, parent=e, sharp=60)
        s.lathe([(4.5, 48), (4.6, 47.6), (4.6, 33), (4.3, 32.6)], cap, parent=e, sharp=60)
        s.lathe([(12.15, 2), (12.25, 1.7), (12.25, -23.7), (12.15, -24)], label, parent=e, sharp=60)
    bottle((-29, -8, 6), .82, s.dark, s.mid, s.mid)
    bottle((29, -8, 6), .82, s.dark, s.mid, s.mid)
    bottle((0, 4, -10), 1.24, s.dark, s.glow, s.light)
    s.turn, s.at, s.lens, s.fill = (9, 0, 0), (0, 0, 0), 60, .9


# ── The first number ──────────────────────────────────────────────────────
def _link(s, at, turn, long=9.0, r=5.4, thick=1.75, m=None, cut=0.0, parent=None):
    """A link of a chain; `cut`, how much of it is missing at its side."""
    pts = [(r * math.cos(a), long - r + r * math.sin(a)) for a in (math.pi * i / 24 for i in range(25))]
    pts += [(-x, -y) for x, y in pts]
    e = s.empty(parent or s.root, at, turn)
    if not cut:
        s.tube(pts, thick, m or s.light, closed=True, parent=e)
        return e
    # The right side is open, and its two ends lean out of their line.
    side = pts[-1:] + pts[:1]
    y0, y1 = side[0][1], side[1][1]
    s.tube([(r + 3.4, y1 - (y1 - y0) * (.5 - cut) - 1, 2.6), (r + 1.2, y1 - 1.5, .7), *pts, (r + .3, y0 + (y1 - y0) * (.5 - cut) * .8, -.6)],
           thick, m or s.light, parent=e)
    return e


def anchor(s):
    """An anchor, and the chain it holds by."""
    s.lathe([(2.4, 33), (2.9, 32), (3.0, 26), (3.3, -30), (4.4, -40), (3.4, -44)], s.light)
    s.slab(disc(0, 36, 5.6) - disc(0, 36, 2.9), 4.6, s.light, bevel=1.4)
    s.tube([(-21, 21, 0), (21, 21, 0)], 2.1, s.light)
    for x in (-21, 21):
        s.ball((x, 21, 0), 3.7, s.light)
    out, back = [], []
    for i in range(49):
        a = math.radians(200 + 140 * i / 48)
        u = abs(i - 24) / 24
        thick = 9.6 - 6.4 * u ** 1.4
        out.append((38 * math.cos(a), -8 + 38 * math.sin(a)))
        back.append(((38 - thick) * math.cos(a), -8 + (38 - thick) * math.sin(a)))
    s.slab(poly(*out, *back[::-1]), 7.4, s.light, bevel=2.4)
    for k in (-1, 1):
        # A palm at each end, on along the arm.
        t = math.radians(-20)
        x, y, tx, ty = 36 * math.cos(t), -8 + 36 * math.sin(t), -math.sin(t), math.cos(t)
        palm = [(x + tx * u + ty * v, y + ty * u - tx * v) for u, v in ((17, 1.5), (-4.5, 9.5), (-1.5, 0), (-4.5, -9.5))]
        s.slab(poly(*[(k * p, q) for p, q in palm]), 5.6, s.light, bevel=1.9)
    # The chain goes up from the ring, and over.
    at, way = (0, 42), 90.0
    for i in range(6):
        a = math.radians(way)
        mid = (at[0] + 6.7 * math.cos(a), at[1] + 6.7 * math.sin(a), 0)
        e = s.empty(s.root, mid, (0, 0, way - 90))
        _link(s, (0, 0, 0), (0, 82 if i % 2 else 8, 0), 8.4, 4.6, 1.55, parent=e)
        at = (at[0] + 12.6 * math.cos(a), at[1] + 12.6 * math.sin(a))
        way -= 24 + 9 * i
    s.turn, s.at, s.lens = (6, -26, -9), (-7, -6, 0), 56


def chain(s):
    """A chain, and the link that gives way."""
    e = s.empty(s.root, turn=(0, 0, -52))
    for i, y in enumerate((-51, -25.5, 0, 25.5, 51)):
        _link(s, (0, y, 0), (0, 72 if i % 2 else -14, 0), 18.5, 10.4, 3.5, s.glow if i == 2 else s.light, .24 if i == 2 else 0, parent=e)
    s.turn, s.lens = (4, -16, 0), 62


# ── The small print ───────────────────────────────────────────────────────
def receipt(s):
    """A receipt that goes on and on, down to what nobody reads."""
    way, step = [], .5
    y, z, a = 40.0, 0.0, 0.0
    # Down from the roll: straight, then curling up towards the eye.
    down = []
    for i in range(int(118 / step)):
        d = i * step
        turn = 0 if d < 62 else 1 / (15.5 - .11 * (d - 62))
        a += turn * step
        y -= math.cos(a) * step
        z += math.sin(a) * step
        down.append((y, z))
    y, z, a = 40.0, 0.0, 0.0
    up = [(y, z)]
    for i in range(int(150 / step)):
        a += step / (10.2 - .036 * i * step)
        y += math.cos(a) * step
        z -= math.sin(a) * step
        up.append((y, z))
    way = up[::-1] + down
    half, n = 23, 24
    verts, faces = [], []
    for k, (y, z) in enumerate(way):
        for i in range(n + 1):
            u = i / n
            tooth = 0
            if k == len(way) - 1:
                tooth = 1.6 * (i % 2)
            verts.append((-half + 2 * half * u, y + tooth, z))
    for k in range(len(way) - 1):
        for i in range(n):
            q = k * (n + 1) + i
            faces.append((q, q + 1, q + n + 2, q + n + 1))
    o = s.mesh(verts, faces, s.light, smooth=True)
    thick = o.modifiers.new("t", "SOLIDIFY")
    thick.thickness, thick.offset = .02, 0
    # What is written on it: large, then small, then very small.
    row = lambda y, x, w, h, m: s.slab(bar(x + w / 2, y, w, h, h / 2.2), .5, m, at=(0, 0, .55), bevel=.1)
    row(33.5, -11, 22, 4.2, s.dark)
    y = 25
    for w, c in ((19, 7), (14, 6), (23, 7), (17, 5)):
        row(y, -18, w, 2.1, s.dark)
        row(y, 18 - c, c, 2.1, s.dark)
        y -= 5.6
    row(y - 1.6, -18, 12, 3.4, s.dark)
    row(y - 1.6, 5, 13, 3.4, s.dark)
    y -= 8
    for w in (36, 34, 36, 31, 36, 35, 22):
        row(y, -18, w, .95, s.dark)
        y -= 2.15
    s.turn, s.at, s.fill = (12, -27, 5), (0, 3, 0), 1.2


# ── Where the money goes ──────────────────────────────────────────────────
def wheat(s):
    """An ear of wheat, to its last hair."""
    from mathutils import Vector
    way = lambda t: Vector((-22 + 30 * t + 13 * t * t, -62 + 104 * t, 6 * math.sin(2.4 * t)))
    at = lambda t: (way(t), (way(t + .01) - way(t - .01)).normalized())
    s.tube([tuple(way(i / 60)) for i in range(0, 61)], 1.15, s.light)

    def grain(p, d, long, wide, hair):
        o = s.ball((0, 0, 0), 1, s.light)
        o.scale = (wide, wide * .9, long)
        o.rotation_mode = "QUATERNION"
        o.rotation_quaternion = d.to_track_quat("Z", "Y")
        o.location = [c * K for c in p]
        tip = p + d * long * .92
        bend = Vector((s.random.uniform(-.1, .1), .22, s.random.uniform(-.12, .12)))
        s.tube([tuple(tip + (d + bend * u * .9) * hair * u) for u in (j / 10 for j in range(11))], .24, s.light)
    for i in range(12):
        t = .5 + .042 * i
        p, up = at(t)
        k = 1 - .034 * max(0, i - 4) - .05 * max(0, 2 - i)
        for q, lean in ((0, .52), (180, .52), (62, .4), (242, .4)):
            q = q + (31 if i % 2 else 0)
            across = up.cross(Vector((0, 0, 1))).normalized()
            front = across.cross(up).normalized()
            side = across * math.cos(math.radians(q)) + front * math.sin(math.radians(q))
            grain(p + side * 3.1 * k, (up + side * lean).normalized(), 6.6 * k, 2.9 * k, s.random.uniform(27, 36) * k)
    p, up = at(1.0)
    grain(p, up, 6, 2.6, 30)
    s.turn, s.at, s.lens, s.fill = (0, 0, -7), (-3, -8, 0), 58, .7


def dollar(s):
    """A hundred cents, and the fifteen that get as far as the farm."""
    gap = 10.4
    floor = s.empty(s.root, turn=(0, 36, 0))
    for i in range(100):
        row, col = divmod(i, 10)
        won = i < 15
        e = s.empty(floor, ((col - 4.5) * gap, 5 if won else 0, (4.5 - row) * gap), (-90, 0, 0))
        m = s.light if won else s.dark
        s.slab(disc(0, 0, 4.8), 2.6, m, parent=e, bevel=.6)
        s.slab(disc(0, 0, 4.1) - disc(0, 0, 3.3), .7, m, parent=e, at=(0, 0, 1.4), bevel=.2)
    s.turn, s.at, s.lens, s.fill = (46, 0, 0), (0, 4, 0), 54, .5


STEPS = {
    "steps/shop-cameras": cameras, "steps/three-bottles": bottles, "steps/price-anchor": anchor, "steps/chain-cut": chain,
    "steps/small-print": receipt, "steps/food-wheat": wheat, "steps/food-dollar": dollar,
}
