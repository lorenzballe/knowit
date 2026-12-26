"""Decide better; How we know the universe."""

import math
import random

from kit import Art, f


def _seat(a, x, y, s, c, back, pip):
    """A cinema's seat from behind it, [y] its foot."""
    a.open(f"translate({f(x)} {f(y)}) scale({s})")
    a.path("M-30 0V-46Q-30 -66 -10 -66H10Q30 -66 30 -46V0Z", c)
    a.path("M-22 -40Q-22 -58 -6 -58H6Q22 -58 22 -40Q22 -28 12 -28H-12Q-22 -28 -22 -40Z", pip, .5)
    a.rect(-38, -26, 13, 30, back, 6)
    a.rect(25, -26, 13, 30, back, 6)
    a.close()


def sunk():
    """The film you don't like, and the one person still sitting there."""
    a = Art()
    a.sky("#1B0B3B", "#2C1052", "#160730")
    a.glow(195, 170, 260, "#7FB8FF", .5)
    a.path("M0 60H46V300H0ZM344 60H390V300H344Z", a.lin("#8C1546", "#3E0A32"))
    for x in (12, 28, 358, 374):
        a.rect(x, 60, 6, 240, "#5C0E3A", 0, .8)
    a.rect(52, 92, 286, 166, "#0A0420", 6)
    c = a.clip('<rect x="58" y="98" width="274" height="154" rx="3"/>')
    a.open(clip=c)
    a.rect(58, 98, 274, 154, a.lin("#9AD5FF", "#D6EEFF", "#FFF0CF"))
    a.circ(262, 146, 17, "#FFFFFF", .95)
    a.path("M58 214Q110 176 168 204T332 188V252H58Z", a.lin("#F5C27A", "#D98F4E"))
    a.path("M58 232Q140 208 210 230T332 220V252H58Z", a.lin("#D98F4E", "#A85F38"))
    # Nothing happens in it: a desert, a cactus, a road.
    a.path("M108 222V176Q108 168 115 168T122 176V222Z", a.lin("#4FA36B", "#1F6B4C", a=0))
    a.path("M108 204H98Q91 204 91 197V186M122 196H131Q138 196 138 189V180", stroke="#2F8558", stroke_width=8, stroke_linecap="round")
    a.close()
    a.poly([(58, 252), (332, 252), (390, 430), (0, 430)], a.lin(("#BFE0FF", .34), ("#BFE0FF", 0)))
    far, mid, near = a.lin("#8E1C4C", "#4E0E38"), a.lin("#C22A56", "#6B1238"), a.lin("#5E1034", "#1E0620")
    for x in range(14, 400, 45):
        _seat(a, x, 308, .56, far, "#4E0E38", "#D94A78")
    for i, x in enumerate(range(-3, 420, 66)):
        if i == 3:
            continue
        _seat(a, x, 356, .84, mid, "#5E1034", "#F2618C")
    # The one who stays, for the ticket's sake.
    a.glow(195, 296, 74, "#CFE6FF", .4)
    a.path("M157 352C157 322 172 312 195 312S233 322 233 352Z", a.lin("#FFC247", "#D97A0F"))
    a.rect(186, 296, 18, 22, "#D98A62", 6)
    a.circ(195, 284, 19, a.lin("#FFD0A8", "#E09468"))
    a.path("M175 288C170 258 220 256 215 288C214 298 208 301 195 301S176 298 175 288Z", a.lin("#4A2560", "#24103A"))
    _seat(a, 195, 368, .94, a.lin("#D4325F", "#7A1640"), "#5E1034", "#FF7BA0")
    for x in range(-14, 440, 84):
        _seat(a, x, 432, 1.12, near, "#240822", "#8E1C4C")
    return a


def outside():
    """It will take longer: Sydney's sails, ten years late."""
    a = Art()
    a.sky("#FF5F55", "#FF9259", "#FFC97D")
    a.glow(292, 140, 210, "#FFF6CC", .95)
    a.circ(292, 134, 33, a.lin("#FFFFFF", "#FFEDB0"))
    a.cloud(84, 104, .68, "#FFFFFF", .5)
    a.path("M0 296L40 268L74 280L120 256L190 284L280 262L340 282L390 266V320H0Z", a.lin("#D94F72", "#A33268"), .75)
    # The sails, each a shell with its lit side and its dark one.
    lit = a.lin("#FFFFFF", "#FFF3E0", "#EBC9B8", a=20)
    dark = a.lin("#C5CDF2", "#8089CC", a=30)
    for x, y, w, h, k in [(40, 304, 128, 188, 1), (140, 304, 98, 138, 1), (214, 304, 72, 96, 1), (268, 304, 50, 60, 1)]:
        tip = (x + w * .86, y - h)
        a.path(f"M{f(x)} {y}C{f(x + w * .02)} {f(y - h * .52)} {f(x + w * .34)} {f(y - h * .94)} {f(tip[0])} {f(tip[1])}"
               f"C{f(x + w * .62)} {f(y - h * .62)} {f(x + w * .6)} {f(y - h * .28)} {f(x + w * .72)} {y}Z", lit)
        a.path(f"M{f(tip[0])} {f(tip[1])}C{f(x + w * .62)} {f(y - h * .62)} {f(x + w * .6)} {f(y - h * .28)} {f(x + w * .72)} {y}H{f(x + w)}"
               f"C{f(x + w * .84)} {f(y - h * .34)} {f(x + w * .78)} {f(y - h * .64)} {f(tip[0])} {f(tip[1])}Z", dark)
        for q in (.3, .5):
            a.path(f"M{f(x + w * q * .9)} {y}C{f(x + w * (q * .9 + .02))} {f(y - h * .45)} {f(x + w * (q * .6 + .3))} {f(y - h * .75)} {f(tip[0])} {f(tip[1])}",
                   stroke="#E0AE9C", stroke_width=1.4, o=.55)
    a.rect(20, 302, 316, 13, a.lin("#FFE3C9", "#E5A583"), 3)
    a.rect(12, 314, 334, 18, a.lin("#B9694F", "#7D3A44"), 2)
    for x in range(24, 340, 21):
        a.rect(x, 319, 10, 8, "#FFD79A" if x % 4 else "#5A2438", 1.5)
    # The crane still over them.
    for d in ("M344 332V170M352 332V170", "M344 326L352 312L344 298L352 284L344 270L352 256L344 242L352 228L344 214L352 200L344 186L352 172"):
        a.path(d, stroke="#5B1F4E", stroke_width=2.4)
    a.path("M250 176H384M250 170H384M348 170V148L268 170M348 148L382 170", stroke="#5B1F4E", stroke_width=2.4, stroke_linecap="round")
    a.rect(372, 176, 12, 14, "#5B1F4E", 1)
    a.line("M272 176V214", "#5B1F4E", 1.8)
    a.rect(262, 214, 20, 8, "#8E2F58", 1)
    a.rect(0, 330, 390, 100, a.lin("#F2866B", "#8A3C86", "#33226E", box=(0, 330, 0, 400)))
    for y, x, w, o in [(341, 40, 88, .7), (341, 152, 52, .5), (351, 64, 66, .5), (351, 224, 44, .38), (362, 92, 48, .36), (341, 272, 44, .9), (351, 278, 30, .7), (361, 270, 44, .5), (373, 280, 26, .36)]:
        a.rect(x, y, w, 3.6, "#FFF1DC", 1.8, o)
    return a


def doors():
    """Two kinds of doors: one you can come back through, one you can't."""
    a = Art()
    a.sky("#2B49D9", "#1D2FA8", "#141C78")
    a.rect(0, 340, 390, 90, a.lin("#101660", "#080B3C"))
    a.rect(0, 336, 390, 7, "#4867F2")
    # The one that opens both ways.
    a.glow(122, 226, 190, "#FFD58A", .8)
    a.rect(58, 116, 128, 226, a.lin("#FFFFFF", "#C4D0FF", a=0), 5)
    c = a.clip('<rect x="68" y="126" width="108" height="216"/>')
    a.open(clip=c)
    a.rect(68, 126, 108, 216, a.lin("#6FD2FF", "#D9F5FF", "#FFF2C4"))
    a.glow(136, 218, 70, "#FFFFFF", 1)
    a.circ(136, 216, 17, "#FFFFFF")
    a.cloud(110, 168, .4, "#FFFFFF", .95)
    a.path("M60 272Q100 242 140 262T190 252V350H60Z", a.lin("#9BE07A", "#3DB069"))
    a.path("M60 298Q120 276 190 296V350H60Z", a.lin("#4CC070", "#14845A"))
    a.path("M112 350C116 326 136 318 124 302C118 292 128 286 134 282L138 284C134 290 130 294 138 304C152 322 140 332 148 350Z", "#FFF3D0")
    a.close()
    a.poly([(68, 342), (176, 342), (262, 430), (40, 430)], a.lin(("#FFE7A8", .75), ("#FFE7A8", .04)))
    a.poly([(68, 126), (30, 104), (30, 372), (68, 342)], a.lin("#FF6E92", "#D42660", a=0))
    for q in ([(60, 146), (38, 134), (38, 222), (60, 220)], [(60, 238), (38, 242), (38, 342), (60, 322)]):
        a.poly(q, "#A3174B", .75)
    a.circ(36, 232, 4.6, a.lin("#FFF3B0", "#E8960F"))
    # The one that does not: a vault's.
    a.shade(278, 346, 80, 11, "#02031C", .9)
    a.rect(212, 112, 134, 230, a.lin("#5E6CB8", "#2A3277", a=20), 10)
    a.rect(222, 122, 114, 220, a.lin("#A8B4E8", "#6673B8", "#3B4590", a=35), 5)
    a.rect(232, 132, 94, 200, "none", 4, .5, stroke="#E3E9FF", stroke_width=2)
    for y in (146, 318):
        for x in (244, 279, 314):
            a.circ(x, y, 4, a.lin("#F2F5FF", "#5A66AC", a=60))
    for y in (166, 276):
        a.rect(206, y, 15, 30, a.lin("#DDE4FF", "#4A5599", a=0), 4)
    a.shade(284, 240, 50, 50, "#0B0F48", .55)
    wheel = a.lin("#FFFFFF", "#C3CDF7", "#6E7BC4", a=50)
    a.circ(279, 230, 30, "none", stroke=wheel, stroke_width=8)
    for k in range(4):
        t = math.radians(22 + k * 45)
        dx, dy = math.cos(t) * 43, math.sin(t) * 43
        a.line(f"M{f(279 - dx)} {f(230 - dy)}L{f(279 + dx)} {f(230 + dy)}", wheel if k % 2 else "#AEBAF0", 6)
        a.circ(279 - dx, 230 - dy, 5, "#FFFFFF")
        a.circ(279 + dx, 230 + dy, 5, "#8D9AE0")
    a.circ(279, 230, 12, a.lin("#FFE79A", "#F0A11E", "#A8620A", a=60))
    a.circ(275.5, 226, 3.4, "#FFFFFF", .8)
    return a


def _die(a, s, faces):
    """A die at the middle, its three faces' pips."""
    t, l, r = [(0, -58), (52, -29), (0, 0), (-52, -29)], [(-52, -29), (0, 0), (0, 60), (-52, 31)], [(52, -29), (0, 0), (0, 60), (52, 31)]
    a.add(f'<g transform="scale({s})" stroke-linejoin="round">')
    for q, c in ((t, ("#FFFFFF", "#F2F6FF")), (l, ("#E8ECFF", "#B9C3EE")), (r, ("#B4BEEA", "#7E8AC8"))):
        g = a.lin(*c)
        a.poly(q, g, stroke=g, stroke_width=9)
    spot = {1: [(.5, .5)], 2: [(.27, .27), (.73, .73)], 3: [(.25, .25), (.5, .5), (.75, .75)], 5: [(.25, .25), (.75, .25), (.5, .5), (.25, .75), (.75, .75)],
            4: [(.27, .27), (.73, .27), (.27, .73), (.73, .73)], 6: [(.27, .22), (.27, .5), (.27, .78), (.73, .22), (.73, .5), (.73, .78)]}
    for (o, u, v), n, m in (((( -52, -29), (52, -29), (52, 29)), faces[0], (13, 7.4, 0)), (((-52, -29), (52, 29), (0, 60)), faces[1], (6.4, 9.6, -14)), (((0, 0), (52, -29), (0, 60)), faces[2], (6.4, 9.6, 14))):
        for p, q in spot[n]:
            x, y = o[0] + u[0] * p + v[0] * q, o[1] + u[1] * p + v[1] * q
            big = 1.35 if n == 1 else 1
            a.open(f"translate({f(x)} {f(y)}) rotate({m[2]})")
            a.ell(0, 0, m[0] * .62 * big, m[1] * .66 * big, "#E5174B" if n == 1 else "#1E2150")
            a.close()
    a.close()


def luck():
    """A good choice that went badly: well thrown, badly fallen."""
    a = Art()
    a.rect(0, 0, 390, 430, a.lin("#1FBF86", "#0B8A66", "#04523F", a=68))
    a.glow(120, 96, 260, "#A8FFD0", .5)
    # The rail of the table.
    a.path("M0 0H390V56Q195 92 0 56Z", a.lin("#8A4322", "#4C1D10"))
    a.path("M0 56Q195 92 390 56V66Q195 102 0 66Z", a.lin("#E59A5A", "#8A4322"))
    a.path("M-10 342Q190 250 400 330", stroke="#C9FFE3", stroke_width=3, o=.4)
    a.path("M-10 362Q190 270 400 350", stroke="#C9FFE3", stroke_width=1.6, o=.3)
    # The way they came.
    for d, w, o in [("M22 116Q84 92 146 144", 9, .3), ("M10 158Q70 140 116 176", 6, .22), ("M170 118Q212 122 238 170", 6, .22)]:
        a.line(d, "#FFFFFF", w, o)
    a.shade(196, 296, 92, 24, "#02261C", .8)
    a.open("translate(182 224) rotate(-9)")
    _die(a, 1.22, (1, 3, 5))
    a.close()
    a.shade(306, 334, 66, 18, "#02261C", .8)
    a.open("translate(296 284) rotate(13)")
    _die(a, .82, (1, 4, 2))
    a.close()
    # What was at stake.
    for x, y, n, c in [(70, 340, 4, ("#FF7A9E", "#C2164F")), (118, 362, 2, ("#7C8CFF", "#3438B8"))]:
        a.shade(x + 8, y + 6, 38, 11, "#02261C", .7)
        for k in range(n):
            yy = y - k * 9
            a.ell(x, yy + 5, 29, 12, c[1])
            a.ell(x, yy, 29, 12, a.lin(*c, a=0))
            for q in (-19, 0, 19):
                a.rect(x + q - 4, yy + (8 if q == 0 else 5.5), 8, 5, "#FFFFFF", 1, .85)
        a.ell(x, y - (n - 1) * 9, 18, 7.2, "none", 1, stroke="#FFFFFF", stroke_width=2.2)
    return a


def oldlight():
    """You are looking at the past: an open dome, and a light that left
    before there was anyone."""
    a = Art()
    a.sky("#070A33", "#1A1C6B", "#5433A8", "#E0668F")
    a.open("rotate(-38 195 150)")
    a.ell(195, 130, 330, 62, a.rad(("#B9A0FF", .55, 0), ("#7D5CF0", .28, .5), ("#7D5CF0", 0, 1)))
    a.ell(195, 128, 260, 26, a.rad(("#FFE3F2", .6, 0), ("#FFB8DD", .2, .55), ("#FFB8DD", 0, 1)))
    a.close()
    a.stars(120, 21, 0, 280)
    for x, y, r in [(62, 92, 8), (330, 176, 7), (118, 196, 5), (356, 70, 5)]:
        a.star4(x, y, r, "#FFFFFF", .95)
    # The one it is looking at, and its light.
    a.poly([(250, 78), (256, 82), (214, 246), (178, 230)], a.lin(("#FFF1C4", .75), ("#FFF1C4", .1), a=110))
    a.glow(254, 78, 60, "#FFE9B0", .9)
    a.star4(254, 78, 24, "#FFFFFF")
    a.circ(254, 78, 5.5, "#FFFFFF")
    a.path("M0 326Q70 290 150 306T300 298T390 280V430H0Z", a.lin("#4A2A8C", "#25145E"))
    # The dome.
    a.rect(116, 268, 158, 76, a.lin("#F2EDFF", "#B5A3E8", "#5D479F", a=0))
    a.rect(116, 268, 158, 9, "#3D2A80", 0, .4)
    a.path("M108 270A87 87 0 0 1 282 270Z", a.lin("#FFFFFF", "#D3C7FA", "#7A64C4", a=20))
    c = a.clip('<path d="M108 270A87 87 0 0 1 282 270Z"/>')
    a.open(clip=c)
    a.path("M176 172L222 180L214 274H170Z", a.lin("#170D47", "#3B2480"))
    a.path("M168 172L178 172L172 274H160Z", "#FFFFFF", .9)
    a.path("M220 178L230 180L224 274H213Z", "#8E79D6")
    for q in (118, 140, 246, 264):
        a.path(f"M195 176Q{q} 206 {q - 4 if q < 195 else q + 6} 274", stroke="#6B55B8", stroke_width=1.6, o=.45)
    # The telescope inside it.
    a.open("rotate(16 196 262)")
    a.rect(183, 192, 26, 84, a.lin("#FFD98A", "#F0932E", "#A8480F", a=0), 4)
    a.rect(179, 186, 34, 13, a.lin("#FFF0C4", "#E07F1E", a=0), 4)
    a.close()
    a.close()
    a.rect(102, 266, 186, 9, a.lin("#FFFFFF", "#8D78D6", a=0), 4)
    a.path("M184 330V306A11 11 0 0 1 206 306V330Z", "#2A1866")
    a.glow(195, 318, 26, "#FFC46B", .8)
    a.path("M187 330V307A8 8 0 0 1 203 307V330Z", a.lin("#FFE9A8", "#FFAE42"))
    a.path("M0 344Q110 318 200 329T390 322V430H0Z", a.lin("#2B1668", "#120835"))
    for x, y, h in [(26, 346, 46), (46, 342, 34), (64, 340, 26), (336, 326, 40), (356, 326, 56), (376, 326, 36)]:
        a.path(f"M{x} {y - h}L{f(x + h * .27)} {y}H{f(x - h * .27)}Z", "#160A42")
    return a


def ladder():
    """A ruler for the stars: rung after rung, each held by the last."""
    a = Art()
    a.sky("#0B0F4A", "#2A2399", "#6A3FD0", "#B05CE0")
    a.stars(80, 13, 0, 320, keep=[(262, 128, 78)])
    a.glow(262, 126, 190, "#FFE9B8", .75)
    a.circ(262, 126, 62, a.lin("#FFFFFF", "#FFF0C6", "#F0C070", a=50))
    for x, y, r in [(242, 106, 11), (284, 122, 15), (252, 150, 9), (270, 92, 6), (286, 158, 6), (228, 134, 5)]:
        a.circ(x, y, r, a.lin("#D9A860", "#F7DFA6", a=50), .85)
    # Clouds it goes up through, one behind it and one before.
    a.cloud(94, 214, 1.15, a.lin("#D3B8FF", "#8A63E0"), .85)
    # The ladder: near and wide at its foot, far and fine at the top.
    p0, p1, q0, q1 = (118, 372), (186, 384), (228, 150), (250, 156)
    at = lambda u, v, t: (u[0] + (v[0] - u[0]) * t, u[1] + (v[1] - u[1]) * t)  # noqa: E731
    wood = a.lin("#FFF3C9", "#FFC24A", "#E8820F")
    n = 13
    for i in range(n):
        t = 1 - (1 - (i + .6) / n) ** 1.35
        l, r = at(p0, q0, t), at(p1, q1, t)
        w = 9 * (1 - t) + 3 * t
        a.line(f"M{f(l[0])} {f(l[1] + w * .3)}L{f(r[0])} {f(r[1] + w * .3)}", "#9C4A12", w)
        a.line(f"M{f(l[0])} {f(l[1])}L{f(r[0])} {f(r[1])}", "#FFD56B", w * .8)
    for u, v in ((p0, q0), (p1, q1)):
        a.poly([(u[0] - 6, u[1]), (u[0] + 6, u[1] + 1), (v[0] + 2, v[1]), (v[0] - 2, v[1])], wood)
        a.poly([(u[0] + 2, u[1]), (u[0] + 6, u[1] + 1), (v[0] + 2, v[1]), (v[0] + .6, v[1])], "#B85A0C", .7)
    a.cloud(262, 292, .95, a.lin("#FFFFFF", "#B797F5"), .95)
    a.cloud(212, 226, .5, a.lin("#F2E6FF", "#B797F5"), .9)
    for x, y, r in [(66, 120, 9), (134, 88, 6), (344, 226, 7), (40, 256, 5)]:
        a.star4(x, y, r, "#FFF3C9", .95)
    a.path("M0 380Q120 344 230 370T390 356V430H0Z", a.lin("#4A2BB0", "#1E0F66"))
    a.path("M0 380Q120 344 230 370T390 356V362Q300 384 230 376T0 387Z", "#A77DFF", .7)
    return a


def stars():
    """What burns in the Sun, seen through to its heart."""
    a = Art()
    a.sky("#1A0620", "#4A0C2E", "#7A1730")
    a.stars(70, 5, 0, 430, color="#FFD9B0")
    cx, cy, r = 195, 226, 118
    a.glow(cx, cy, 250, "#FF6A1F", .95)
    # Its edge, and the arches of fire that leave it and fall back, each
    # wider than many Earths.
    a.circ(cx, cy, r + 26, a.rad(("#FFB04A", 0, .78), ("#FF9A3C", .75, .82), ("#FF6A1F", 0, 1)))
    for d, w in (("M96 160C38 112 92 62 140 122", 9), ("M126 322C104 372 156 388 172 340", 7)):
        a.line(d, "#F2551A", w)
        a.line(d, "#FFB03C", w * .6)
        a.line(d, "#FFF0B0", w * .24)
    a.circ(cx, cy, r, a.rad(("#FFF0A0", 1, 0), ("#FFB52E", 1, .5), ("#FF7417", 1, .82), ("#E0400F", 1, 1), cx=.4, cy=.36, r=.72))
    rnd = random.Random(8)
    c = a.clip(f'<circle cx="{cx}" cy="{cy}" r="{r}"/>')
    a.open(clip=c)
    for _ in range(34):
        x, y = rnd.uniform(cx - r, cx + r), rnd.uniform(cy - r, cy + r)
        a.ell(x, y, rnd.uniform(8, 20), rnd.uniform(3, 7), rnd.choice(["#FFE98A", "#FF6A12"]), .24)
    for x, y, q in [(134, 262, 7), (150, 272, 4), (240, 316, 5)]:
        a.ell(x, y, q * 1.5, q, "#A8260A", .6)
    a.close()
    # Cut open: the quarter that shows how it is made.
    cut = lambda k: f"M{cx} {cy}L{f(cx + math.cos(math.radians(-62)) * k)} {f(cy + math.sin(math.radians(-62)) * k)}A{k} {k} 0 0 1 {f(cx + math.cos(math.radians(34)) * k)} {f(cy + math.sin(math.radians(34)) * k)}Z"  # noqa: E731
    a.path(cut(r), "#8E1D0C")
    a.path(cut(r - 6), a.lin("#FF6A1F", "#E03A12", a=0))
    a.path(cut(88), a.lin("#FFA02E", "#FF7417", a=0))
    a.path(cut(62), a.lin("#FFD35C", "#FFB02E", a=0))
    a.glow(cx, cy, 78, "#FFFBE0", .95)
    a.circ(cx, cy, 32, a.rad(("#FFFFFF", 1, 0), ("#FFFFFF", 1, .5), ("#FFF0A8", 1, 1)))
    # Light, finding its way out for a hundred thousand years.
    walk = [(232, 214), (241, 206), (236, 195), (247, 190), (256, 197), (265, 190), (259, 179), (269, 172), (280, 178), (288, 169), (299, 167), (311, 163)]
    for k, (x, y) in enumerate(walk):
        a.circ(x, y, 1.9 + k * .13, "#FFFFFF", round(.55 + k * .037, 2))
    a.circ(322, 160, 5, "#FFFFFF")
    a.glow(322, 160, 20, "#FFFFFF", .7)
    return a


def bigbang():
    """The noise that wouldn't go away: the first light of all, in the snow
    of an old set, and one of the pigeons they blamed for it."""
    a = Art()
    a.sky("#160A3E", "#2F1568", "#5A2391")
    a.glow(182, 236, 250, "#FF7FA8", .6)
    a.rect(0, 352, 390, 78, a.lin("#3A1656", "#160626"))
    a.rect(0, 352, 390, 5, "#8E4AA8", 0, .8)
    a.shade(195, 360, 156, 13, "#08021A", .85)
    for x, t in ((112, 14), (278, -14)):
        a.open(f"rotate({t} {x} 336)")
        a.path(f"M{x - 8} 322H{x + 8}L{x + 4} 362H{x - 4}Z", a.lin("#F2A35C", "#8A3E1E", a=0))
        a.close()
    # Its aerial.
    a.line("M178 142L120 66M206 142L276 78", a.lin("#FFFFFF", "#A893D0", a=0), 4)
    a.circ(120, 66, 6, a.lin("#FFFFFF", "#C98EFF", a=50))
    a.circ(276, 78, 6, a.lin("#FFFFFF", "#C98EFF", a=50))
    a.path("M160 146A32 24 0 0 1 224 146Z", a.lin("#7A4A9E", "#3E1C64"))
    # The set.
    a.rect(52, 140, 286, 192, a.lin("#FFB873", "#E8703E", "#A83A2C", a=62), 30)
    a.path("M82 146H308Q326 147 331 164Q318 153 304 153H86Q72 153 59 164Q64 147 82 146Z", "#FFFFFF", .5)
    a.rect(68, 156, 196, 160, "#5E1C22", 36)
    a.rect(74, 161, 184, 150, a.lin("#2A1048", "#120426"), 32)
    screen = "M84 206Q82 172 114 170Q166 164 218 170Q250 172 248 206Q252 236 248 266Q250 300 218 302Q166 308 114 302Q82 300 84 266Q80 236 84 206Z"
    c = a.clip(f'<path d="{screen}"/>')
    a.open(clip=c)
    a.rect(74, 160, 184, 150, a.lin("#2B3FA8", "#6A3FC0", "#C2458E", a=38))
    rnd = random.Random(20)
    pal = ["#FFE08A", "#FF9A4D", "#FF5C7E", "#7FA8FF", "#4C6BF2", "#B98CFF", "#FFD3A0"]
    for _ in range(26):
        x, y, q = rnd.uniform(80, 252), rnd.uniform(164, 306), rnd.uniform(16, 32)
        col = rnd.choice(pal)
        a.circ(x, y, q, a.rad((col, .8, 0), (col, .42, .5), (col, 0, 1)))
    for col in ("#FFFFFF", "#FFE9B0", "#120426"):
        d = "".join(f"M{f(rnd.uniform(82, 250))} {f(rnd.uniform(166, 304))}h{f(rnd.uniform(1.5, 5))}" for _ in range(150))
        a.path(d, stroke=col, stroke_width=2, o=.6 if col != "#120426" else .3)
    a.path("M84 206Q82 172 114 170Q142 167 166 167Q116 196 96 262L82 270Q80 236 84 206Z", "#FFFFFF", .2)
    a.close()
    a.path(screen, stroke="#FFFFFF", stroke_width=2, o=.25)
    # Its knobs.
    for y, t in ((192, 35), (238, -50)):
        a.circ(299, y + 3, 18, "#6E2018", .6)
        a.circ(299, y, 18, a.lin("#FFF3DC", "#E0A878", "#9A5238", a=55))
        a.circ(299, y, 12.5, a.lin("#E8B88C", "#FFF3DC", a=55))
        a.open(f"rotate({t} 299 {y})")
        a.rect(297.4, y - 12, 3.2, 10, "#8A3A28", 1.6)
        a.close()
    for k in range(5):
        a.rect(282, 272 + k * 8, 34, 3.6, "#6E2018", 1.8, .8)
    # The pigeon.
    a.open("translate(232 122) scale(1.12)")
    a.path("M-20 8C-22 -6 -8 -14 4 -12C8 -24 24 -26 27 -14L36 -10L27 -7C26 6 14 16 0 16H-12L-36 24L-30 12Z", a.lin("#FFFFFF", "#B4C2F0", "#6C7AC0", a=50))
    a.path("M-18 8C-10 -2 4 -2 12 4C4 14 -10 16 -34 22Z", "#5563AC", .8)
    a.path("M9 -10C14 -4 22 -4 27 -8L26 0C20 6 12 2 8 -4Z", "#4FC7A0", .85)
    a.path("M27 -14L36 -10L27 -8Z", "#FFB02E")
    a.circ(20, -15, 2.2, "#24103A")
    a.line("M-2 16V20M6 15V20", "#FF7A5C", 2.6)
    a.close()
    for x, y, r in [(58, 108, 8), (336, 112, 6), (44, 200, 4)]:
        a.star4(x, y, r, "#FFE3F2", .8)
    return a


SCENES = {
    "psychology-decide-better-sunk": sunk,
    "psychology-decide-better-outside": outside,
    "psychology-decide-better-doors": doors,
    "psychology-decide-better-luck": luck,
    "space-how-we-know-oldlight": oldlight,
    "space-how-we-know-ladder": ladder,
    "space-how-we-know-stars": stars,
    "space-how-we-know-bigbang": bigbang,
}
