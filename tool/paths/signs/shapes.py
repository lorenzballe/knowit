"""The outlines the signs start from. A shape is flat, in a square from -50 to
50, y going up; signs.py and steps.py make a thing of it (render.py).
"""
from __future__ import annotations

import math
import re

from shapely import affinity
from shapely.geometry import LineString, MultiPolygon, Point, Polygon, box
from shapely.ops import unary_union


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
