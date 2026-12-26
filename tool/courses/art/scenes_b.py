"""Never fall for a price trick; Read any number."""

import math
import random

from kit import Art, f


def _bottle(a, x, y, s, glass, cap, label=("#FFFDF4", "#EBDCC0"), ink="#D9A441"):
    a.open(f"translate({f(x)} {f(y)}) scale({s})")
    a.shade(8, 0, 58, 8, "#0A0126", .8)
    d = "M-34 -8V-104C-34 -128 -13 -136 -13 -160V-214H13V-160C13 -136 34 -128 34 -104V-8Q34 0 26 0H-26Q-34 0 -34 -8Z"
    a.path(d, a.lin(*glass, a=0))
    a.path("M-26 -12V-100C-26 -120 -7 -132 -7 -158V-206", stroke="#FFFFFF", stroke_width=5, stroke_linecap="round", o=.5)
    a.path("M34 -104V-8Q34 0 26 0H12C24 -40 22 -108 13 -140C16 -128 34 -122 34 -104Z", "#000000", .16)
    a.rect(-34, -88, 68, 58, a.lin(*label, a=0))
    a.rect(-20, -73, 40, 5, ink, 2.5)
    a.rect(-12, -60, 24, 4, ink, 2, .55)
    a.rect(-16, -246, 32, 40, a.lin(*cap, a=0), 6)
    a.rect(-16, -214, 32, 7, "#FFFFFF", 0, .28)
    a.close()


def anchor():
    """The number you see first: one dear bottle, and what it does to the
    other two."""
    a = Art()
    a.sky("#2A0F7A", "#4A1FB0", "#6E33D6")
    a.glow(195, 190, 220, "#FFB14A", .7)
    a.poly([(150, 0), (240, 0), (330, 346), (60, 346)], a.lin(("#FFE3A6", .34), ("#FFE3A6", 0)))
    a.rect(0, 340, 390, 90, a.lin("#1F0A63", "#12053F"))
    a.rect(0, 340, 390, 9, a.lin("#A866FF", "#6A35D0"))
    _bottle(a, 74, 340, .66, ("#7FE3A8", "#1FA765", "#0B6142"), ("#0F7A50", "#07402D"), ink="#1FA765")
    _bottle(a, 316, 340, .66, ("#FF9BB8", "#E8306F", "#8E0F45"), ("#B01850", "#5C0830"), ink="#E8306F")
    _bottle(a, 195, 340, 1.02, ("#FFE58A", "#FFB01F", "#C96A06"), ("#8A3A12", "#4A1905"))
    # Its price, on a string: the only one that hangs.
    a.path("M206 128Q246 130 256 160", stroke="#FFF1CC", stroke_width=2.6, stroke_linecap="round")
    a.open("translate(256 160) rotate(14)")
    a.path("M-15 14L0 0L15 14V62Q15 68 9 68H-9Q-15 68 -15 62Z", a.lin("#FFFFFF", "#FFD9E2"))
    a.circ(0, 14, 3.6, "#7A2BC8")
    for i, w in enumerate((18, 18, 12)):
        a.rect(-9, 28 + i * 10, w, 4.6, "#FF3D78", 2.3)
    a.close()
    for x, y, r in [(118, 122, 9), (286, 124, 6), (130, 214, 5), (270, 262, 7)]:
        a.star4(x, y, r, "#FFF3C9", .9)
    return a


def scarce():
    """Only one left, and a glass over it."""
    a = Art()
    a.sky("#06304A", "#0B5876", "#1287A0")
    a.poly([(160, 0), (230, 0), (330, 350), (60, 350)], a.lin(("#D8FBFF", .5), ("#D8FBFF", .04)))
    a.glow(195, 230, 170, "#BFF6FF", .5)
    a.rect(0, 344, 390, 86, a.lin("#07364C", "#041F30"))
    a.shade(195, 366, 142, 17, "#01090F", .85)
    # The stand.
    a.path("M172 352H218L230 372H160Z", a.lin("#C98A3A", "#7A4715"))
    a.ell(195, 350, 124, 17, a.lin("#A8661F", "#E9A94A", a=0))
    a.ell(195, 344, 124, 17, a.lin("#FFF0C2", "#F2B95C", "#C98A3A", a=0))
    a.ell(195, 343, 108, 13, a.lin("#FFFBEA", "#FFE3A8", a=0))
    # The slice.
    a.shade(200, 338, 64, 8, "#7A4715", .55)
    a.path("M140 268L262 262V328L140 338Z", a.lin("#FFE9C2", "#F2BD84", a=0))
    for y, c in [(286, "#FF5F91"), (307, "#FF5F91")]:
        a.path(f"M140 {y}L262 {y - 7}V{y + 1}L140 {y + 9}Z", c)
        a.path(f"M140 {y}L262 {y - 7}V{y - 4}L140 {y + 3}Z", "#FFFFFF", .5)
    a.path("M136 262Q136 250 150 246L214 230Q224 228 234 232L262 246Q268 250 266 258V272Q262 282 254 275Q246 268 240 278Q234 288 226 279Q218 271 210 281Q203 291 194 282Q186 273 178 284Q170 296 162 286Q154 277 148 286Q138 292 136 278Z",
           a.lin("#FFC3D8", "#FF7FAE", "#F0528D", a=50))
    a.path("M146 256Q178 240 216 234Q188 246 160 262Q148 268 146 256Z", "#FFFFFF", .6)
    a.circ(205, 224, 17, a.rad(("#FF9A9A", 1, 0), ("#F0213F", 1, .5), ("#8E0626", 1, 1), cx=.35, cy=.3, r=.8))
    a.path("M205 210Q206 186 226 178", stroke=a.lin("#7BD66A", "#1F8A4C"), stroke_width=4, stroke_linecap="round")
    a.ell(199, 217, 4.4, 3, "#FFFFFF", .85)
    # The glass.
    dome = "M92 344V212A103 103 0 0 1 298 212V344"
    a.path(dome + "Q195 366 92 344Z", a.lin(("#FFFFFF", .3), ("#FFFFFF", .06), ("#FFFFFF", .2), a=0))
    a.path(dome, stroke=a.lin(("#FFFFFF", .95), ("#BFF6FF", .45), ("#FFFFFF", .85), a=0), stroke_width=4, stroke_linecap="round")
    a.path("M110 316V214A86 86 0 0 1 152 141", stroke="#FFFFFF", stroke_width=9, stroke_linecap="round", o=.6)
    a.path("M280 314V258", stroke="#FFFFFF", stroke_width=5, stroke_linecap="round", o=.4)
    a.rect(188, 96, 14, 16, a.lin("#FFE3A8", "#C98A3A", a=0), 3)
    a.circ(195, 86, 14, a.rad(("#FFFBE8", 1, 0), ("#FFC95C", 1, .5), ("#B06A18", 1, 1), cx=.36, cy=.3, r=.8))
    return a


def _fish(a, x, y, s, turn, c, back=1):
    a.open(f"translate({f(x)} {f(y)}) rotate({turn}) scale({f(s * back)} {s})")
    a.path("M-26 0Q0 -18 24 -2L38 -13Q34 0 38 13L24 3Q0 18 -26 0Z", a.lin(*c))
    a.path("M-2 -11Q8 -22 16 -8Z", c[1])
    a.circ(-13, -2, 3, "#FFFFFF")
    a.circ(-13.6, -2, 1.6, "#0B2B3A")
    a.close()


def free():
    """The most expensive word: a present, on a hook."""
    a = Art()
    a.rect(0, 0, 390, 112, a.lin("#FFD9A8", "#FFB08A"))
    a.circ(306, 70, 24, a.lin("#FFFFFF", "#FFE59A"))
    a.sea(96, a.lin("#2FD3C0", "#0FA3A6", "#08637E", "#053F5E"), 6, 3)
    a.sea(96, "#C9FFF2", 6, 3, foot=101, o=.7)
    for x, w, q in [(40, 46, 80), (150, 60, 60), (276, 44, 100)]:
        a.poly([(x, 106), (x + w, 106), (x + w + q, 430), (x + q - 60, 430)], a.lin(("#D9FFF2", .26), ("#D9FFF2", 0)))
    a.path("M0 372Q90 344 190 374T390 358V430H0Z", a.lin("#06435F", "#032B42"))
    for x, h in [(34, 60), (50, 42), (346, 66), (362, 44)]:
        a.line(f"M{x} 396q-9 -{h // 4} 0 -{h // 2}t0 -{h // 2}", a.lin("#1FB38A", "#0B6B62"), 7)
    a.line("M196 0V150", "#FFFFFF", 2.4, .85)
    # The hook, behind its bait and out from under it.
    steel = a.lin("#FFFFFF", "#B9D3E0", "#6F93A8", a=0)
    a.circ(196, 152, 7, "none", stroke=steel, stroke_width=5)
    a.path("M196 160V312A34 34 0 0 1 128 312V296", stroke=steel, stroke_width=9, stroke_linecap="round")
    a.path("M128 276L142 306H128L114 312Z", steel)
    a.open("rotate(-7 205 236)")
    a.rect(146, 208, 118, 86, a.lin("#FF6F9C", "#F0306E", "#A80F4C", a=25), 7)
    a.rect(146, 208, 118, 14, "#6E0733", 0, .28)
    a.rect(192, 208, 26, 86, a.lin("#FFF0A0", "#FFC42E", "#E08A0A", a=0))
    a.rect(136, 184, 138, 30, a.lin("#FF9DBD", "#FF4F88", "#C81B5C", a=25), 7)
    a.rect(192, 184, 26, 30, a.lin("#FFF6BF", "#FFCF3F", "#E8960F", a=0))
    a.path("M205 184C176 190 148 172 158 154C168 138 198 156 205 184Z", a.lin("#FFF3A8", "#F5A912", a=30))
    a.path("M205 184C234 190 262 172 252 154C242 138 212 156 205 184Z", a.lin("#FFE06A", "#E08A0A", a=30))
    a.path("M198 178C186 176 168 170 168 162C174 156 192 164 198 178Z", "#B45F06", .6)
    a.path("M212 178C224 176 242 170 242 162C236 156 218 164 212 178Z", "#8F4704", .6)
    a.circ(205, 182, 9, a.lin("#FFF6BF", "#F5A912", a=50))
    a.close()
    _fish(a, 72, 214, 1, 8, ("#FFE07A", "#FF8A1F"), -1)
    _fish(a, 322, 258, 1.15, -8, ("#FFB08A", "#F0442E"))
    _fish(a, 74, 340, .75, -14, ("#FFE07A", "#FFAA1F"), -1)
    for x, y, r in [(112, 188, 4), (120, 170, 2.6), (284, 222, 4.4), (278, 204, 2.8), (290, 192, 2), (106, 318, 3)]:
        a.circ(x, y, r, "#E9FFFB", .6)
    return a


def realcost():
    """What it costs in the end: the part under the water."""
    a = Art()
    a.sky("#FF7A4D", "#FFB06B", "#FFE0A3")
    a.glow(292, 104, 170, "#FFF8D9", .95)
    a.circ(292, 104, 25, a.lin("#FFFFFF", "#FFF0BE"))
    a.cloud(78, 112, .62, "#FFFFFF", .55)
    a.rect(0, 172, 390, 258, a.lin("#2F9BF2", "#1359C9", "#0A2E8E", "#061A5C"))
    for x, w, q in [(20, 50, -10), (338, 50, 30)]:
        a.poly([(x, 174), (x + w, 174), (x + w + q + 30, 420), (x + q - 40, 420)], a.lin(("#CFEBFF", .24), ("#CFEBFF", 0)))
    # Above.
    a.poly([(142, 172), (158, 122), (178, 108), (196, 74), (214, 88), (232, 128), (250, 144), (260, 172)], a.lin("#FFFFFF", "#DCEBFF"))
    a.poly([(196, 74), (190, 112), (204, 138), (196, 172), (142, 172), (158, 122), (178, 108)], a.lin("#BFD8FF", "#8FB4F2"))
    a.poly([(214, 88), (232, 128), (250, 144), (260, 172), (228, 172), (222, 134)], "#FFE3C4", .8)
    a.poly([(178, 108), (190, 112), (176, 146), (158, 172), (142, 172), (158, 122)], "#FFFFFF", .35)
    # Below.
    out = [(92, 172), (308, 172), (326, 214), (300, 268), (276, 296), (252, 350), (206, 396), (168, 344), (132, 316), (104, 262), (76, 222)]
    a.poly(out, a.lin("#A9DCFF", "#4C9BF5", "#1C55C4", box=(190, 172, 200, 396)))
    a.poly([(92, 172), (182, 172), (150, 240), (168, 344), (132, 316), (104, 262), (76, 222)], a.lin("#6FB6FA", "#1F5BCB"), .85)
    a.poly([(182, 172), (260, 172), (236, 232), (150, 240)], "#E3F5FF", .55)
    a.poly([(260, 172), (308, 172), (326, 214), (300, 268), (236, 232)], "#C4E7FF", .5)
    a.poly([(236, 232), (300, 268), (276, 296), (252, 350), (214, 300)], a.lin("#7FC0FA", "#2C6FDA"), .7)
    a.poly([(214, 300), (252, 350), (206, 396), (168, 344)], "#0F3FA8", .55)
    a.rect(0, 170, 390, 4, "#FFFFFF", 0, .85)
    a.rect(84, 174, 232, 7, "#FFFFFF", 3.5, .35)
    for x, y, w in [(22, 206, 40), (338, 196, 34), (30, 276, 26), (336, 318, 32)]:
        a.rect(x, y, w, 3, "#CFEBFF", 1.5, .4)
    # A boat, for its size.
    a.path("M52 160H86L80 170H58Z", a.lin("#FF4C6E", "#A3123F"))
    a.path("M68 132V157H86Z", "#FFFFFF")
    a.path("M65 138V157H53Z", "#FFD9C2")
    return a


def double():
    """Twice the risk of what? Two red ones, in a whole field."""
    a = Art()
    a.sky("#FFB37A", "#FFD9A0", "#FFF0C9")
    a.glow(280, 150, 200, "#FFFFFF", .9)
    a.circ(280, 146, 27, "#FFFFFF", .95)
    a.cloud(96, 118, .7, "#FFFFFF", .7)
    a.path("M0 190Q80 158 170 184T390 170V260H0Z", a.lin("#8FCBA0", "#4FA98A"))
    a.path("M0 208Q130 186 230 200T390 196V260H0Z", a.lin("#4DB07C", "#1F8460"))
    a.rect(0, 212, 390, 218, a.lin("#2C9A62", "#0D6448", "#064232"))
    rnd = random.Random(4)
    white, red = a.lin("#FFFFFF", "#FFF3E0", "#C9DDEB"), a.lin("#FF9A7A", "#FF2D4F", "#B30A3A")
    y, row = 226, 0
    while y < 440:
        s = .26 + (y - 212) / 218 * 1.1
        gap = 44 * s
        n = int(390 / gap) + 2
        x0 = 195 - (n - 1) / 2 * gap + (gap / 2 if row % 2 else 0)
        order = []
        for i in range(n):
            x = x0 + i * gap + rnd.uniform(-2, 2) * s
            order.append((x, y + rnd.uniform(-3, 3) * s))
        # The two of them near the middle of one row.
        near = sorted(order, key=lambda q: abs(q[0] - 178))[:1] + sorted(order, key=lambda q: abs(q[0] - 236))[:1] if row == 6 else []
        for x, yy in order:
            hot = (x, yy) in near
            a.path(f"M{f(x)} {f(yy)}V{f(yy + 26 * s)}", stroke="#8BE08F" if s > .5 else "#6CCB8A", stroke_width=f(3 * s))
            if hot:
                a.glow(x, yy - 10 * s, 34 * s, "#FFD0A0", .75)
            u = lambda q: f(q * s)  # noqa: E731  said from its own foot, so it is short
            a.path(f"M{f(x - 11 * s)} {f(yy - 24 * s)}l{u(6)} {u(7)}l{u(5)} {u(-10)}l{u(5)} {u(10)}l{u(6)} {u(-7)}c{u(4)} {u(20)} {u(-3)} {u(26)} {u(-11)} {u(26)}s{u(-15)} {u(-6)} {u(-11)} {u(-26)}Z",
                   red if hot else white)
        y += 27 * s + 5
        row += 1
    return a


def average():
    """Nobody is average: the line falls where no roof is."""
    a = Art()
    a.sky("#1C1F6E", "#5B3BA8", "#F2708C", "#FFC58A")
    a.stars(26, 6, 0, 130)
    a.glow(120, 300, 230, "#FFE3A8", .8)
    a.circ(120, 268, 34, a.lin("#FFFDF0", "#FFD98A"))
    for x, w, h in [(0, 40, 74), (44, 30, 50), (150, 34, 66), (190, 26, 96), (330, 44, 90), (362, 40, 60)]:
        a.rect(x, 346 - h, w, h, a.lin("#C95A94", "#8E3F92"), 0, .6)
    # The average.
    for x in range(8, 390, 21):
        a.rect(x, 226, 12, 4.4, "#FFFFFF", 2.2)
    # The one tower.
    a.rect(238, 104, 34, 244, a.lin("#4A3FC0", "#2A1F86"))
    a.rect(272, 104, 58, 244, a.lin("#2A1D7C", "#160D52"))
    a.poly([(238, 104), (272, 104), (330, 104), (318, 88), (250, 88)], "#6A5BE0")
    a.rect(276, 60, 5, 30, "#8F82F2")
    a.circ(278.5, 57, 4.6, "#FF5C6E")
    a.glow(278.5, 57, 16, "#FF5C6E", .8)
    rnd = random.Random(12)
    for r in range(14):
        for c, x in enumerate((243, 254.5)):
            a.rect(x, 116 + r * 16, 8, 9.5, "#FFD98A" if rnd.random() < .7 else "#5C50CC", 1.4)
        for c, x in enumerate((278, 291, 304, 317)):
            a.rect(x, 116 + r * 16, 8.6, 9.5, "#FFE9B0" if rnd.random() < .55 else "#33258C", 1.4)
    # The small houses.
    for x, wall, roof in [(34, ("#FFB3A0", "#E8606E"), ("#D93C5C", "#8E1C4E")), (104, ("#FFE3A0", "#F2A03C"), ("#E0762A", "#96401E")), (170, ("#A8F0D8", "#38B59C"), ("#1C8E86", "#0C5662"))]:
        a.rect(x, 306, 30, 42, a.lin(*wall, a=0))
        a.rect(x + 30, 306, 18, 42, wall[1])
        a.poly([(x - 5, 307), (x + 15, 284), (x + 35, 307)], roof[0])
        a.poly([(x + 15, 284), (x + 40, 284), (x + 54, 307), (x + 35, 307)], roof[1])
        a.rect(x + 7, 314, 11, 11, "#FFF6CC", 1.5)
        a.rect(x + 34, 322, 10, 26, "#3A1450", 1.5)
    a.rect(0, 346, 390, 84, a.lin("#2B1262", "#14073A"))
    a.rect(0, 346, 390, 4, "#7A4CC0")
    return a


def baserate():
    """The test says yes: many turn up red, one of them is."""
    a = Art()
    a.rect(0, 0, 390, 430, a.lin("#2C6FB0", "#1A4480", "#0E2A5C", a=62))
    a.glow(90, 70, 260, "#8FD0FF", .4)
    rnd = random.Random(3)
    cool = [("#6FA6DC", "#2F62A6"), ("#5C93CF", "#27559A"), ("#7DB4E6", "#3A70B4")]
    warm = ("#FFC98A", "#F0862E")
    hot = ("#FF7A7A", "#D9123F")
    fills = {}

    def umbrella(x, y, r, c, turn):
        if c not in fills:
            fills[c] = a.lin(*c, a=62)
        a.circ(x + r * .2, y + r * .26, r * .96, "#071B40", .36)
        a.open(f"translate({f(x)} {f(y)}) rotate({turn})")
        p = [(math.cos(math.radians(k * 45)) * r, math.sin(math.radians(k * 45)) * r) for k in range(8)]
        d = f"M{f(p[0][0])} {f(p[0][1])}"
        for k in range(8):
            u, v = p[k], p[(k + 1) % 8]
            m = ((u[0] + v[0]) / 2 * .93, (u[1] + v[1]) / 2 * .93)
            d += f"Q{f(m[0])} {f(m[1])} {f(v[0])} {f(v[1])}"
        a.path(d + "Z", fills[c])
        for k in (0, 1, 2, 7) if turn % 90 < 45 else (0, 1, 2, 3):
            u, v = p[k], p[(k + 1) % 8]
            if k % 2 == 0:
                a.poly([(0, 0), u, v], "#000000", .13)
        for k in (4, 5):
            u, v = p[k], p[(k + 1) % 8]
            a.poly([(0, 0), (u[0] * .97, u[1] * .97), (v[0] * .97, v[1] * .97)], "#FFFFFF", .2 if k == 4 else .32)
        a.circ(0, 0, r * .09, "#FFFFFF", .95)
        a.close()

    spots, yes = [], {(1, 1), (2, 4), (4, 0), (5, 3), (0, 3), (5, 1)}
    for row in range(8):
        for col in range(6):
            x = 6 + col * 70 + (35 if row % 2 else 0)
            y = 14 + row * 61
            spots.append((row, col, x, y))
    for row, col, x, y in spots:
        if (row, col) == (3, 2):
            continue
        umbrella(x + rnd.uniform(-4, 4), y + rnd.uniform(-4, 4), 31, warm if (row, col) in yes else rnd.choice(cool), rnd.randrange(0, 45, 5))
    a.glow(181, 210, 100, "#FFE3C4", .75)
    umbrella(181, 208, 47, hot, 12)
    return a


def cause():
    """Ice cream and sharks: they rise together, and neither moves the
    other. The sun does."""
    a = Art()
    a.sky("#0FA3E8", "#52CDF5", "#C9F4FF")
    a.glow(284, 116, 190, "#FFFBE0", 1)
    a.circ(284, 116, 36, a.lin("#FFFFFF", "#FFE46B", "#FFBE1F", a=60))
    a.cloud(82, 104, .72, "#FFFFFF", .85)
    a.cloud(186, 80, .42, "#FFFFFF", .7)
    a.sea(230, a.lin("#4CC3F2", "#1C8ED6"), 6, 3, -.2)
    # The fin.
    fin = "M218 286C224 232 254 176 322 146C300 190 304 238 332 286Z"
    a.path(fin, a.lin("#8FA8C4", "#4E6486", "#2B3B5C", a=20))
    a.path("M218 286C224 232 254 176 322 146C276 184 254 232 252 286Z", "#C4D6EA", .5)
    a.ell(276, 284, 78, 9, "#E3FAFF", .85)
    a.sea(276, a.lin("#2A9EE2", "#1272BE"), 7, 2.6, -.4)
    # The cone.
    cone = "M78 232H168L128 362Q123 370 118 362Z"
    a.path(cone, a.lin("#FFD28A", "#F0A04A", "#B8662A", a=10))
    c = a.clip(f'<path d="{cone}"/>')
    a.open(clip=c)
    for k in range(-6, 9):
        a.path(f"M{60 + k * 17} 226L{128 + k * 17} 372M{190 - k * 17} 226L{122 - k * 17} 372", stroke="#A8571F", stroke_width=2.2, o=.5)
    a.rect(74, 228, 100, 16, "#7A3A10", 0, .28)
    a.close()
    a.circ(98, 212, 31, a.rad(("#FFFFFF", 1, 0), ("#FFF0D0", 1, .5), ("#EAC08E", 1, 1), cx=.36, cy=.3, r=.8))
    a.circ(150, 212, 31, a.rad(("#E3C9FF", 1, 0), ("#A46BF2", 1, .5), ("#6A2FC0", 1, 1), cx=.36, cy=.3, r=.8))
    a.circ(123, 176, 36, a.rad(("#FFD3E3", 1, 0), ("#FF7AAC", 1, .5), ("#D92B72", 1, 1), cx=.36, cy=.3, r=.8))
    a.path("M68 226Q70 240 80 240Q88 240 92 234Q98 244 108 244Q116 244 120 236Q126 246 136 244Q144 242 146 236Q154 244 164 240Q178 236 180 224Q124 214 68 226Z", a.lin("#FFF3DC", "#F2CDA0"))
    a.circ(126, 136, 12, a.rad(("#FF9A9A", 1, 0), ("#F0213F", 1, .5), ("#8E0626", 1, 1), cx=.35, cy=.3, r=.8))
    a.line("M127 126Q128 108 144 100", "#1F8A4C", 3.4)
    a.sea(318, a.lin("#1C86D0", "#0B5AA2", "#07427E"), 7, 2.2, -.1)
    a.sea(318, "#BDEBFF", 7, 2.2, -.1, foot=321, o=.35)
    for x, y in [(250, 348), (60, 380), (310, 386)]:
        a.line(f"M{x - 18} {y}q9 -5 18 0t18 0", "#BFE9FF", 3, .5)
    return a


SCENES = {
    "economics-price-tricks-anchor": anchor,
    "economics-price-tricks-scarce": scarce,
    "economics-price-tricks-free": free,
    "economics-price-tricks-realcost": realcost,
    "maths-read-numbers-double": double,
    "maths-read-numbers-average": average,
    "maths-read-numbers-baserate": baserate,
    "maths-read-numbers-cause": cause,
}
