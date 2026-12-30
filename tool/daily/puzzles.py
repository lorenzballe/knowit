"""The drawings of the weekly puzzles (remote/explore.json, `daily-week`):
flat shapes in the app's black and paper with one accent, on the card's own
colour. Letters are drawn as outlines of the app's own faces, so that a
drawing never waits for a font.

    python3 tool/daily/puzzles.py OUT_DIR LAND_110M.json

OUT_DIR gets each drawing and `art.json`, all of them by the puzzle's id: what
goes in the document's `art`. LAND_110M.json is the world-atlas package's
`land-110m.json` (Natural Earth, public domain), for the globe.
"""
import json, math, random, re, sys
from pathlib import Path
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen

ROOT = Path(__file__).resolve().parents[2]
K, P, Y = '#0A0A0C', '#F2F1EC', '#FFE600'
W, H = 320, 128

def f(v):
    s = f'{v:.1f}'
    return s[:-2] if s.endswith('.0') else s

_faces = {}
def face(name, **at):
    key = (name, tuple(sorted(at.items())))
    if key not in _faces:
        font = TTFont(ROOT / f'assets/fonts/{name}.ttf')
        _faces[key] = instantiateVariableFont(font, at)
    return _faces[key]

def display(size=None): return face('Fraunces', opsz=72, wght=600, SOFT=0, WONK=0)
def label(): return face('Figtree', wght=700)

def words(text, x, y, size, fill, font, anchor='middle', track=0):
    """Text as one path, its baseline at y."""
    glyphs, cmap = font.getGlyphSet(), font.getBestCmap()
    k = size / font['head'].unitsPerEm
    names = [cmap[ord(c)] for c in text]
    wide = sum(glyphs[n].width * k + track for n in names) - track
    at = x - (wide / 2 if anchor == 'middle' else wide if anchor == 'end' else 0)
    out = []
    for n in names:
        pen = SVGPathPen(glyphs, ntos=lambda v: f(v))
        glyphs[n].draw(TransformPen(pen, (k, 0, 0, -k, at, y)))
        out.append(pen.getCommands()); at += glyphs[n].width * k + track
    return f'<path d="{"".join(out)}" fill="{fill}"/>'

def rect(x, y, w, h, fill, r=0, extra=''):
    return f'<rect x="{f(x)}" y="{f(y)}" width="{f(w)}" height="{f(h)}"' + (f' rx="{f(r)}"' if r else '') + f' fill="{fill}"{extra}/>'
def disc(x, y, r, fill): return f'<circle cx="{f(x)}" cy="{f(y)}" r="{f(r)}" fill="{fill}"/>'
def poly(points, fill): return '<path d="M' + 'L'.join(f'{f(x)} {f(y)}' for x, y in points) + f'Z" fill="{fill}"/>'
def line(d, stroke, width, extra=''): return f'<path d="{d}" fill="none" stroke="{stroke}" stroke-width="{f(width)}"{extra}/>'
def smooth(points):
    """A closed curve through the points (Catmull-Rom as Béziers)."""
    n = len(points); d = f'M{f(points[0][0])} {f(points[0][1])}'
    for i in range(n):
        p0, p1, p2, p3 = (points[(i + j - 1) % n] for j in range(4))
        c1 = (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6)
        d += f'C{f(c1[0])} {f(c1[1])} {f(c2[0])} {f(c2[1])} {f(p2[0])} {f(p2[1])}'
    return d + 'Z'
def svg(parts): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}">' + ''.join(parts) + '</svg>'

def doors():
    w, h, gap, top = 66, 116, 30, 6
    x = [(W - 3 * w - 2 * gap) / 2 + i * (w + gap) for i in range(3)]
    d = display()
    out = [rect(0, top + h, W, 3, K)]
    for i, fill in ((0, Y), (1, P)):
        out += [rect(x[i], top, w, h, fill), disc(x[i] + w - 10, top + h / 2 + 4, 3.6, K),
                words(str(i + 1), x[i] + w / 2, top + 48, 40, K, d)]
    # The one the host has opened: dark inside, its leaf swung out.
    out += [rect(x[2], top, w, h, K),
            poly([(x[2] + w, top), (x[2] + w + 27, top - 5), (x[2] + w + 27, top + h + 6), (x[2] + w, top + h)], P),
            disc(x[2] + w + 21.5, top + h / 2 + 4, 3.2, K)]
    return svg(out)

def potato(cx, cy, w, h, turn, seed):
    r = random.Random(seed); pts = []
    for i in range(9):
        a = 2 * math.pi * i / 9
        k = 1 + r.uniform(-.075, .075)
        x, y = w / 2 * k * math.cos(a), h / 2 * k * math.sin(a)
        x += .1 * h * math.sin(a) ** 2
        t = math.radians(turn)
        pts.append((cx + x * math.cos(t) - y * math.sin(t), cy + x * math.sin(t) + y * math.cos(t)))
    return pts

def potatoes():
    cream, eye = '#FFE3A3', K
    out = []
    heap = [(112, 58, 62, 40, -12, 3), (208, 57, 64, 41, 14, 8), (160, 59, 70, 42, 3, 5), (136, 29, 60, 38, -18, 11), (186, 28, 58, 37, 20, 21)]
    for n, (cx, cy, w, h, t, s) in enumerate(heap):
        pts = potato(cx, cy, w, h, t, s)
        out.append(f'<path d="{smooth(pts)}" fill="{cream}" stroke="#FF7A1A" stroke-width="2.6"/>')
        r = random.Random(s * 7)
        for k in range(3):
            a = r.uniform(0, 6.28); q = r.uniform(.25, .62)
            ex, ey = cx + q * w / 2 * math.cos(a), cy + q * h / 2 * math.sin(a)
            out.append(disc(ex, ey, 1.6, eye))
    out += [rect(56, 78, 208, 8, K, 4), poly([(98, 86), (222, 86), (238, 128), (82, 128)], K),
            words('100 kg', 160, 115, 23, P, label())]
    return svg(out)

def globe(land):
    """The Earth seen from over Africa and Europe, a rope around it, and a metre more."""
    cx, cy, R = 116, 64, 52; lon0, lat0 = math.radians(14), math.radians(22)
    def project(lon, lat):
        a, b = math.radians(lon) - lon0, math.radians(lat)
        c = math.sin(lat0) * math.sin(b) + math.cos(lat0) * math.cos(b) * math.cos(a)
        return (R * math.cos(b) * math.sin(a), -R * (math.cos(lat0) * math.sin(b) - math.sin(lat0) * math.cos(b) * math.cos(a)), c)
    def area(p): return abs(sum(p[i][0] * p[(i + 1) % len(p)][1] - p[(i + 1) % len(p)][0] * p[i][1] for i in range(len(p)))) / 2
    d = ''
    for ring in land:
        pts = [project(*q) for q in ring]
        if all(c <= 0 for *_, c in pts): continue
        # What is behind the edge is pushed onto it.
        flat = []
        for x, y, c in pts:
            if c < 0:
                m = math.hypot(x, y) or 1; x, y = x / m * R, y / m * R
            flat.append((x + cx, y + cy))
        thin = [flat[0]]
        for q in flat[1:]:
            if math.hypot(q[0] - thin[-1][0], q[1] - thin[-1][1]) > 1.5: thin.append(q)
        if len(thin) < 4 or area(thin) < 5: continue
        d += 'M' + 'L'.join(f'{f(x)} {f(y)}' for x, y in thin) + 'Z'
    out = [disc(cx, cy, R, P), f'<path d="{d}" fill="{K}"/>',
           f'<circle cx="{cx}" cy="{cy}" r="{R + 4.5}" fill="none" stroke="{Y}" stroke-width="5"/>']
    # The knot, and the metre to add.
    out += [line(f'M{cx + 43} {cy - 34}q9 -13 20 -11', Y, 5, ' stroke-linecap="round"'), line(f'M{cx + 45} {cy - 33}q13 -2 16 9', Y, 5, ' stroke-linecap="round"')]
    out += [words('+ 1 m', 238, 62, 38, P, display()), line('M196 82q10.5 -9 21 0t21 0t21 0t21 0', Y, 5, ' stroke-linecap="round"')]
    return svg(out)

def crowd():
    """People, two of them with a party hat on."""
    out = []
    def one(x, top, hat, fill):
        g = [f'<path d="M{f(x-21)} 128V{f(top+46)}a21 19 0 0 1 42 0V128Z" fill="{fill}"/>', disc(x, top + 13, 13, fill)]
        if hat: g += [poly([(x - 11, top + 4.5), (x + 11, top + 4.5), (x, top - 21)], Y), disc(x, top - 21, 3.6, P)]
        return g
    back = [20 + i * 40 for i in range(8)]
    for i, x in enumerate(back): out += one(x, 24, i == 2, '#7E0F33')
    for i, x in enumerate([40 + i * 40 for i in range(7)]): out += one(x, 60, i == 4, K)
    return svg(out)

def thousand():
    """A thousand people as dots, fifty by twenty, and the one who is ill."""
    step, r = 6.3, 2.05; x0, y0 = (W - 49 * step) / 2, (H - 19 * step) / 2
    ill = (33, 7); out = []
    # Each row on its own: a dash that runs on from one row into the next
    # leaves the grid askew.
    rows = ''.join(f'<path d="M{f(x0)} {f(y0 + j * step)}h{49 * step + .05:.2f}"/>' for j in range(20))
    out.append(f'<g fill="none" stroke="#06281C" stroke-width="{f(2 * r)}" stroke-linecap="round" stroke-dasharray=".01 {step - .01:.2f}">{rows}</g>')
    ix, iy = x0 + ill[0] * step, y0 + ill[1] * step
    out += [disc(ix, iy, 8.6, '#0E9A70'), disc(ix, iy, 6.2, Y)]
    return svg(out)

def speed():
    cx, cy, R = 160, 116, 108; red = '#FF2D5F'
    out = [f'<path d="M{cx-R} {cy}a{R} {R} 0 0 1 {2*R} 0v5a7 7 0 0 1 -7 7H{cx-R+7}a7 7 0 0 1 -7 -7Z" fill="{K}"/>']
    def at(v, r):
        a = math.pi * (1 - v / 120); return cx + r * math.cos(a), cy - r * math.sin(a)
    big = small = ''
    for v in range(0, 121, 5):
        if v in (0, 120): pass
        a, b = at(v, R - 7), at(v, R - (18 if v % 30 == 0 else 13))
        s = f'M{f(a[0])} {f(a[1])}L{f(b[0])} {f(b[1])}'
        if v % 30 == 0: big += s
        else: small += s
    out += [line(small, P, 1.6, ' stroke-opacity=".6"'), line(big, P, 3.4)]
    for v in (0, 30, 60, 90, 120):
        x, y = at(v, R - 33); out.append(words(str(v), x, y + 5, 15, P, label()))
    x, y = at(30, R - 46); n = (math.sin(math.pi * .75), math.cos(math.pi * .75))
    out += [poly([(cx - 4.4 * n[0], cy - 4.4 * n[1]), (x, y), (cx + 4.4 * n[0], cy + 4.4 * n[1])], red), disc(cx, cy, 9, red), disc(cx, cy, 3, K)]
    return svg(out)

def boxes():
    w, h, gap, top = 86, 78, 21, 36
    x0 = (W - 3 * w - 2 * gap) / 2; out = []
    gold, rim = '#FFD84A', '#C98A00'; silver, srim = '#E4E6EA', '#9398A1'
    for i, coins in enumerate((('g', 'g'), ('s', 's'), ('g', 's'))):
        x = x0 + i * (w + gap)
        # The lid, ajar.
        out.append(f'<g transform="rotate(-9 {f(x)} {top - 5})">' + rect(x - 3, top - 15, w + 6, 10, K, 3) + '</g>')
        out.append(rect(x, top, w, h, K, 7))
        for j, c in enumerate(coins):
            cx, cy = x + w / 2 + (-19.5 if j == 0 else 19.5), top + h / 2
            a, b = (gold, rim) if c == 'g' else (silver, srim)
            out += [disc(cx, cy, 17, a), f'<circle cx="{f(cx)}" cy="{f(cy)}" r="12" fill="none" stroke="{b}" stroke-width="2.2"/>']
    return svg(out)

def cards():
    w, h, gap = 64, 94, 14; x0 = (W - 4 * w - 3 * gap) / 2; out = []
    for i, (c, turn, dy) in enumerate((('A', -3, 2), ('K', 1.6, -2), ('4', -1.4, 2), ('7', 3, -1))):
        x, y = x0 + i * (w + gap), 17 + dy
        out.append(f'<g transform="rotate({turn} {f(x + w / 2)} {f(y + h / 2)})">' + rect(x, y, w, h, K, 9)
                   + words(c, x + w / 2, y + h / 2 + 18.5, 54, P, display()) + '</g>')
    return svg(out)

def rings(path):
    t = json.load(open(path)); s, o = t['transform']['scale'], t['transform']['translate']; arcs = []
    for a in t['arcs']:
        x = y = 0; pts = []
        for dx, dy in a:
            x += dx; y += dy; pts.append((x * s[0] + o[0], y * s[1] + o[1]))
        arcs.append(pts)
    out = []
    def walk(ids):
        ring = []
        for i in ids:
            a = arcs[i] if i >= 0 else arcs[~i][::-1]
            ring += a[1:] if ring else a
        return ring
    for g in t['objects']['land']['geometries']:
        for p in (g['arcs'] if g['type'] == 'MultiPolygon' else [g['arcs']]): out.append(walk(p[0]))
    return out

if __name__ == '__main__':
    out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
    art = {'three-doors': doors(), 'potatoes': potatoes(), 'rope': globe(rings(sys.argv[2])), 'birthdays': crowd(),
           'positive-test': thousand(), 'two-miles': speed(), 'gold-coins': boxes(), 'four-cards': cards()}
    for name, s in art.items(): (out / f'{name}.svg').write_text(s)
    json.dump(art, open(out / 'art.json', 'w'))
    print({k: len(v) for k, v in art.items()})
