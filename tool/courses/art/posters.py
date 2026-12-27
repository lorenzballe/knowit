"""The courses' pictures: the lesson's own thing, cut out in flat inks.

The course's colour, its own dark, paper and one warm light; the shaded side dark,
clean edges, true proportions. Nothing cute, no faces, no gradients; and never
a shape alone that does not say what the lesson is about (owner, 26 December
2026: "halfway": things that belong to the subject, but stylised, very sharp,
very high contrast). The grounds take turns down a course.

A lesson's picture is 390 by 430; what matters stands between 90 and 340 from
the top, and inside the middle square its row shows. A cover's is 240 square,
with no ground (the cover's own colour is behind it).
"""

import math
import random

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
def twoforces(c):
    """What makes you sleepy: the day running out."""
    a = Sheet(c)
    a.path("M118 340H272L390 430H236Z", K)
    glass = "M126 108H264C264 172 214 190 207 222C214 254 264 272 264 336H126C126 272 176 254 183 222C176 190 126 172 126 108Z"
    a.path(glass, P)
    a.path("M137 142H253C244 172 212 188 204 214H186C178 188 146 172 137 142Z", A)
    a.rect(192.5, 210, 5, 110, A)
    a.path("M128 332C132 306 168 298 195 270C222 298 258 306 262 332Z", A)
    for y in (88, 332):
        a.rect(106, y, 178, 22, K)
        a.rect(106, y, 60, 22, P)
    a.add(f'<path d="M136 120C140 166 176 186 190 208M136 324C139 290 160 268 178 252" fill="none" stroke="{c}" stroke-width="2.4"/>')
    for y in (96, 340):
        a.line([(112, y + 3), (278, y + 3)], c, 1.8)
    for x, y in ((180, 300), (195, 292), (210, 300), (166, 314), (195, 310), (224, 314)):
        a.disc(x, y, 1.8, K)
    return a


def caffeine(c):
    """The coffee that stays: a cup, and the night in it."""
    a = Sheet(c)
    # The shadow: the saucer's own width, straight down the light.
    a.poly([(288.3, 126.7), (101.7, 313.3), (301.7, 513.3), (488.3, 326.7)], K)
    a.disc(195, 220, 132, P)
    a.ring(195, 220, 124, c, 2)
    a.ring(195, 220, 98, c, 2)
    a.add('<g transform="rotate(-45 195 220)">')
    # The cup's shadow, one even crescent; then the handle and the cup.
    a.disc(195, 234, 82, c)
    a.path("M268 206H312A14 14 0 0 1 312 234H268Z", P)
    a.path("M268 214.5H309A5.5 5.5 0 0 1 309 225.5H268Z", K)
    a.add("</g>")
    a.disc(195, 220, 82, P)
    a.ring(195, 220, 77, c, 1.6)
    a.disc(195, 220, 70, K)
    a.path("M214 178A44 44 0 1 0 237 233A36 36 0 1 1 214 178Z", A)
    for x, y in ((222, 196), (236, 214), (216, 216)):
        a.disc(x, y, 2.2, P)
    return a


def light(c):
    """The light that sets you: morning, through a window."""
    a = Sheet(K)
    a.rect(84, 66, 174, 210, P)
    a.add(f'<clipPath id="w"><rect x="84" y="66" width="174" height="210"/></clipPath><g clip-path="url(#w)">')
    a.disc(206, 214, 58, c)
    a.path("M84 240C130 214 170 250 258 226V276H84Z", K)
    a.add("</g>")
    a.rect(167, 66, 9, 210, K)
    a.rect(84, 162, 174, 9, K)
    a.rect(72, 276, 198, 12, P)
    # What it throws on the floor.
    f = lambda x, y: (x + (y - 318) * .95, y)  # noqa: E731
    for x0, x1 in ((112, 194), (204, 286)):
        for y0, y1 in ((318, 354), (362, 430)):
            a.poly([f(x0, y0), f(x1, y0), f(x1 + 6, y1), f(x0 + 6, y1)], A)
    for x0, x1, y in ((92, 250, 226), (92, 250, 240), (92, 250, 254)):
        a.line([(x0, y + 8), (x1, y + 8)], c, 1.6)
    a.rect(80, 62, 182, 4, P)
    a.rect(76, 280, 190, 2, K)
    for x in (96, 109, 122):
        a.line([(x, 74), (x, 156)], c, 1.4)
    for x in (220, 233, 246):
        a.line([(x, 74), (x, 156)], c, 1.4)
    return a


def stages(c):
    """What the night is for: a bed, from above, the lamp still on one side."""
    a = Sheet(c)
    a.rect(77, 58, 262, 372, K)
    a.rect(51, 58, 262, 372, P)
    for x in (68, 190):
        a.path(f"M{x + 12} 78H{x + 94}Q{x + 108} 78 {x + 106} 92Q{x + 100} 116 {x + 106} 142Q{x + 108} 156 {x + 94} 156H{x + 12}Q{x - 2} 156 {x} 142Q{x + 6} 116 {x} 92Q{x - 2} 78 {x + 12} 78Z", K)
        a.path(f"M{x + 10} 74H{x + 88}Q{x + 102} 74 {x + 100} 88Q{x + 94} 110 {x + 100} 134Q{x + 102} 148 {x + 88} 148H{x + 10}Q{x - 4} 148 {x - 2} 134Q{x + 4} 110 {x - 2} 88Q{x - 4} 74 {x + 10} 74Z", A if x > 100 else P)
        a.add(f'<path d="M{x + 10} 74H{x + 88}Q{x + 102} 74 {x + 100} 88Q{x + 94} 110 {x + 100} 134Q{x + 102} 148 {x + 88} 148H{x + 10}Q{x - 4} 148 {x - 2} 134Q{x + 4} 110 {x - 2} 88Q{x - 4} 74 {x + 10} 74Z" fill="none" stroke="{K}" stroke-width="3"/>')
    # The cover, one corner thrown back.
    a.path("M51 210H200L313 318V430H51Z", K)
    a.path("M200 210V270Q200 318 248 318H313Z", c)
    a.rect(309, 318, 4, 112, P)
    # The quilting, one even net over the cover.
    a.add('<clipPath id="q"><path d="M51 210H200V270Q200 318 248 318H309V430H51Z"/></clipPath><g clip-path="url(#q)">')
    for k in range(-10, 16):
        a.line([(51 + k * 26, 210), (51 + k * 26 + 220, 430)], c, 1.2)
        a.line([(51 + k * 26 + 220, 210), (51 + k * 26, 430)], c, 1.2)
    a.add("</g>")
    a.line([(51, 200), (196, 200)], K, 1.6)
    a.line([(206, 214), (306, 312)], P, 1.6)
    return a


# How money grows --------------------------------------------------------------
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


def compound(c):
    """The patience of money: the same coin, left alone."""
    a = Sheet(c)
    for i, k in enumerate((1, 3, 6, 13)):
        coins(a, 58 + i * 92, 330, 38, k, A, K, c)
    return a


def inflation(c):
    """The money that melts."""
    a = Sheet(K)
    a.add(f'<ellipse cx="195" cy="366" rx="112" ry="15" fill="{c}"/>')
    # What has already run off it, each drip round at its end.
    for x, y, w in ((128, 288, 22), (162, 326, 26), (199, 300, 22), (233, 352, 26), (262, 276, 18)):
        a.rect(x - w / 2, 190, w, y - 190, A)
        a.disc(x, y, w / 2, A)
    a.disc(195, 186, 108, A)
    a.ring(195, 186, 88, K, 4)
    mill = "".join(f"M{n(195 + 95 * math.cos(u))} {n(186 + 95 * math.sin(u))}L{n(195 + 103 * math.cos(u))} {n(186 + 103 * math.sin(u))}" for u in (2 * math.pi * k / 90 for k in range(90)))
    a.add(f'<path d="{mill}" fill="none" stroke="{K}" stroke-width="2"/>')
    a.add(f'<path d="M232 150A50 50 0 1 0 232 222M132 174H204M132 199H198" fill="none" stroke="{K}" stroke-width="15"/>')
    return a


def fees(c):
    """The leak you don't see."""
    a = Sheet(A)
    # The tap.
    a.rect(0, 150, 60, 74, K)
    a.rect(60, 134, 20, 106, K)
    a.path("M80 156H226Q292 156 292 222V262H228V232Q228 218 214 218H80Z", K)
    a.rect(218, 256, 84, 18, K)
    a.rect(140, 112, 22, 46, K)
    a.path("M94 90H208A12 12 0 0 1 208 114H94A12 12 0 0 1 94 90Z", K)
    a.rect(80, 168, 134, 9, P)
    # What it loses: paper, with an edge, or it would melt into the ground.
    for y, r in ((312, 24), (386, 24)):
        a.disc(260, y, r, K)
        a.disc(260, y, r - 3, P)
        a.ring(260, y, r - 7.5, K, 2)
    for x in (96, 206):
        a.line([(x, 97), (x, 107)], P, 2.4)
    for x in range(108, 200, 10):
        a.line([(x, 97), (x, 107)], P, 1.4)
    a.line([(70, 140), (70, 234)], P, 2)
    for y in (262, 268):
        a.line([(222, y), (298, y)], P, 1.4)
    for x in (12, 24, 36, 48):
        a.line([(x, 150), (x, 224)], P, 1.4)
    for y in (312, 386):
        a.add(f'<path d="M268 {y - 7}A10 10 0 1 0 268 {y + 7}M252 {y - 3}H264M252 {y + 3}H263" fill="none" stroke="{K}" stroke-width="2.4"/>')
    return a


def risk(c):
    """Many small boats: one is down, the fleet is not."""
    a = Sheet(c)
    for r in range(3):
        for q in range(4):
            x, y = 52 + q * 95, 158 + r * 98
            if (r, q) == (1, 2):
                a.add(f'<g transform="rotate(118 {x} {y - 30})">')
            a.path(f"M{x - 3} {y - 76}V{y - 8}H{x - 32}Q{x - 10} {y - 40} {x - 3} {y - 76}Z", K)
            a.path(f"M{x + 3} {y - 70}V{y - 8}H{x + 30}Q{x + 22} {y - 40} {x + 3} {y - 70}Z", P)
            a.path(f"M{x - 38} {y - 2}H{x + 38}L{x + 26} {y + 14}H{x - 26}Z", A if (r, q) == (1, 2) else K)
            if (r, q) == (1, 2):
                a.add("</g>")
    for r in range(3):
        y = 158 + r * 98 + 21
        for q in range(4):
            x = 52 + q * 95
            a.line([(x - 40, y), (x - 8, y)], P, 1.6)
            a.line([(x + 2, y), (x + 40, y)], P, 1.6)
            a.line([(x - 22, y + 6), (x + 18, y + 6)], P, 1.6)
    return a


# Price tricks ------------------------------------------------------------------
def bottle(a, x, foot, k, body, shade, label):
    """A wine bottle, [k] its size, its shadow side on the right."""
    p = lambda u, v: f"{n(x + u * k)} {n(foot + v * k)}"  # noqa: E731
    a.path(f"M{p(-30, 0)}V{n(foot - 112 * k)}C{p(-30, -146)} {p(-11, -146)} {p(-11, -176)}V{n(foot - 226 * k)}H{n(x + 11 * k)}V{n(foot - 176 * k)}C{p(11, -146)} {p(30, -146)} {p(30, -112)}V{n(foot)}Z", body)
    a.path(f"M{p(8, 0)}V{n(foot - 226 * k)}H{n(x + 11 * k)}V{n(foot - 176 * k)}C{p(11, -146)} {p(30, -146)} {p(30, -112)}V{n(foot)}Z", shade)
    a.rect(x - 30 * k, foot - 84 * k, 60 * k, 52 * k, label)


def anchor(c):
    """The number you see first: the bottle that makes the others cheap."""
    a = Sheet(c)
    a.rect(0, 344, 390, 86, K)
    bottle(a, 78, 344, .78, K, K, P)
    bottle(a, 312, 344, .78, K, K, P)
    bottle(a, 195, 344, 1.16, P, K, A)
    a.rect(195 - 22, 344 - 66, 44, 6, K)
    a.rect(195 - 22, 344 - 53, 26, 6, K)
    for x, k in ((78, .78), (312, .78), (195, 1.16)):
        a.rect(x - 11 * k, 344 - 226 * k, 22 * k, 30 * k, A if k > 1 else P)
        for m in (4, 9):
            a.rect(x - 11 * k, 344 - (196 + m) * k, 22 * k, 1.4, K)
    for x in (78, 312):
        a.rect(x - 15, 292, 30, 3, K)
        a.rect(x - 9, 300, 18, 2, K)
    a.add(f'<path d="M173 240C174 214 186 206 190 176" fill="none" stroke="{c}" stroke-width="2"/>')
    for y in (356, 362):
        a.line([(0, y), (390, y)], c, 1.4)
    return a


def scarce(c):
    """Only two left: a rail, and what still hangs on it."""
    a = Sheet(K)
    a.rect(0, 112, 390, 9, P)
    for i in range(6):
        x = 38 + i * 63
        a.add(f'<path d="M{x - 2} 104A9 9 0 1 1 {x + 7} 122V136" fill="none" stroke="{P}" stroke-width="4"/>')
        if i in (2, 3):
            continue
        a.add(f'<path d="M{x + 7} 136L{x + 40} 164H{x - 26}Z" fill="none" stroke="{P}" stroke-width="4"/>')
    for x, k in ((171, c), (234, A)):
        a.path(f"M{x - 15} 134Q{x} 150 {x + 15} 134L{x + 52} 152L{x + 66} 206L{x + 42} 214L{x + 36} 194V330H{x - 36}V194L{x - 42} 214L{x - 66} 206L{x - 52} 152Z", k)
        if k == A:
            a.line([(x - 37, 330), (x - 37, 194), (x - 43, 214), (x - 67, 206)], K, 5)
    for x, k in ((234, K),):
        a.add(f'<path d="M{x - 15} 141Q{x} 157 {x + 15} 141" fill="none" stroke="{k}" stroke-width="1.8"/>')
        a.line([(x - 36, 322), (x + 36, 322)], k, 1.6)
        a.line([(x - 49, 208), (x - 63, 201)], k, 1.6)
        a.line([(x + 41, 206), (x + 63, 199)], k, 1.6)
        a.line([(x - 36, 194), (x - 33, 166)], k, 1.6)
        a.line([(x + 36, 194), (x + 33, 166)], k, 1.6)
    a.line([(135, 322), (194, 322)], K, 1.6)
    a.line([(108, 201), (124, 208)], K, 1.6)
    a.rect(0, 114, 390, 1.6, K)
    return a


def free(c):
    """The most expensive word: a present, on a hook."""
    a = Sheet(A)
    a.rect(224, 0, 4, 98, K)
    a.ring(226, 108, 11, K, 7)
    a.add(f'<path d="M226 118V300A56 56 0 0 1 114 300V276" fill="none" stroke="{K}" stroke-width="15"/>')
    a.path("M106.500 300V232L152 286L121.500 276V300Z", K)
    a.rect(160, 188, 132, 104, c)
    a.rect(226, 188, 66, 104, K)
    a.rect(150, 164, 152, 32, c)
    a.rect(226, 164, 76, 32, K)
    a.rect(214, 164, 24, 128, P)
    # The orange side's edge: orange alone is too near the yellow.
    a.add(f'<path d="M238 165.5H151.5V194.5H214M161.5 194.5V290.5H238" fill="none" stroke="{K}" stroke-width="3"/>')
    a.path("M226 164C196 170 158 160 166 138C176 116 214 134 226 164Z", c)
    a.add(f'<path d="M226 164C196 170 158 160 166 138C176 116 214 134 226 164Z" fill="none" stroke="{K}" stroke-width="3"/>')
    a.path("M226 164C256 170 294 160 286 138C276 116 238 134 226 164Z", K)
    for x in (172, 184, 196, 208):
        a.line([(x, 200), (x, 288)], K, 1.4)
    for x in (246, 258, 270, 282):
        a.line([(x, 200), (x, 288)], c, 1.4)
    a.line([(218, 167), (218, 289)], c, 1.4)
    a.line([(234, 167), (234, 289)], c, 1.4)
    a.add(f'<path d="M218 158C200 160 176 152 178 142M234 158C252 160 276 152 274 142" fill="none" stroke="{P}" stroke-width="2"/>')
    return a


def realcost(c):
    """What it costs in the end: the part under the water."""
    a = Sheet(c)
    a.disc(92, 128, 28, A)
    a.rect(0, 182, 390, 248, K)
    a.poly([(140, 182), (160, 138), (182, 122), (200, 92), (222, 112), (238, 150), (262, 182)], P)
    a.poly([(200, 92), (222, 112), (238, 150), (262, 182), (214, 182), (206, 146)], K)
    a.poly([(82, 190), (318, 190), (334, 232), (304, 290), (282, 318), (250, 374), (204, 418), (160, 362), (124, 330), (96, 276), (62, 236)], P)
    a.poly([(226, 190), (318, 190), (334, 232), (304, 290), (282, 318), (250, 374), (204, 418), (222, 322), (196, 262)], c)
    for x0, y0, x1, y1 in ((196, 262, 82, 190), (196, 262, 62, 236), (222, 322, 124, 330), (196, 262, 124, 330), (222, 322, 160, 362)):
        a.line([(x0, y0), (x1, y1)], K, 1.5)
    for x0, y0, x1, y1 in ((196, 262, 334, 232), (196, 262, 304, 290), (222, 322, 304, 290), (222, 322, 250, 374)):
        a.line([(x0, y0), (x1, y1)], K, 1.5)
    a.line([(200, 92), (172, 156), (140, 182)], K, 1.5)
    a.line([(172, 156), (190, 182)], K, 1.5)
    for x0, x1, y in ((18, 52, 204), (12, 40, 214), (346, 380, 204), (352, 374, 214), (24, 46, 224)):
        a.line([(x0, y), (x1, y)], P, 1.8)
    return a


# Numbers -------------------------------------------------------------------------
def person(a, x, y, k, col):
    """A figure, as a statistics office draws one; (x, y) its feet."""
    a.disc(x, y - 58 * k, 8.5 * k, col)
    a.path(f"M{n(x - 13 * k)} {n(y - 38 * k)}Q{n(x - 13 * k)} {n(y - 46 * k)} {n(x - 5 * k)} {n(y - 46 * k)}H{n(x + 5 * k)}Q{n(x + 13 * k)} {n(y - 46 * k)} {n(x + 13 * k)} {n(y - 38 * k)}V{n(y - 18 * k)}H{n(x + 8 * k)}V{n(y)}H{n(x - 8 * k)}V{n(y - 18 * k)}H{n(x - 13 * k)}Z", col)


def double(c):
    """Twice the risk of what: two, where there was one."""
    a = Sheet(c)
    for r in range(6):
        for q in range(10):
            person(a, 24 + q * 38, 72 + r * 70, .92, A if (r, q) in ((2, 4), (2, 5)) else K)
    return a


def average(c):
    """Nobody is average: the street, and the tower that moves its mean."""
    a = Sheet(K)
    a.rect(232, 60, 104, 280, P)
    a.rect(288, 60, 48, 280, c)
    for r in range(12):
        for q in range(3):
            a.rect(243 + q * 14, 74 + r * 21, 8, 12, K)
        for q in range(3):
            a.rect(296 + q * 13, 74 + r * 21, 7, 12, K)
    for x in (22, 90, 158):
        a.poly([(x - 5, 292), (x + 26, 262), (x + 57, 292)], c)
        a.rect(x, 292, 52, 48, P)
        a.rect(x + 9, 304, 12, 12, K)
        a.rect(x + 32, 312, 12, 28, K)
    a.rect(0, 340, 390, 6, P)
    for x in range(4, 232, 20):
        a.rect(x, 204, 12, 5, A)
    for x in (22, 90, 158):
        for m in (1, 2):
            a.line([(x - 5 + m * 10, 292 - m * 0), (x + 26, 262 + m * 9), (x + 57 - m * 10, 292)], K, 1.3)
        a.line([(x, 298), (x + 52, 298)], K, 1.4)
    a.rect(244, 48, 80, 12, P)
    a.rect(282, 22, 3, 26, P)
    a.rect(262, 322, 20, 18, K)
    return a


def baserate(c):
    """The test says yes."""
    a = Sheet(A)
    a.add('<g transform="rotate(24 195 222)">')
    a.path("M160 60H262Q276 60 276 74V398Q276 412 262 412H160Q146 412 146 398V74Q146 60 160 60Z", K)
    a.path("M130 44H232Q246 44 246 58V382Q246 396 232 396H130Q116 396 116 382V58Q116 44 130 44Z", c)
    a.path("M164 96H198Q210 96 210 108V226Q210 238 198 238H164Q152 238 152 226V108Q152 96 164 96Z", P)
    a.rect(152, 134, 58, 10, K)
    a.rect(152, 182, 58, 10, K)
    a.disc(181, 316, 26, A)
    a.disc(181, 316, 14, K)
    a.add("</g>")
    a.add('<g transform="rotate(24 195 222)">')
    a.add(f'<rect x="122" y="50" width="118" height="340" rx="9" fill="none" stroke="{P}" stroke-width="1.8"/>')
    for y in range(110, 232, 8):
        a.line([(216, y), (222, y)], P, 1.6)
    a.ring(181, 316, 20, K, 1.6)
    for x in (160, 170, 180, 190, 200):
        a.line([(x, 64), (x, 78)], P, 2)
    a.add("</g>")
    return a


def cause(c):
    """Ice cream and sharks: one summer behind both."""
    a = Sheet(c)
    a.disc(262, 104, 38, A)
    a.path("M206 336C216 256 258 198 332 174C316 228 320 284 346 336Z", K)
    a.path("M0 336Q24 324 48 336T96 336T144 336T192 336T240 336T288 336T336 336T384 336T432 336V430H0Z", K)
    for x, y, w in ((196, 352, 72), (284, 352, 62), (232, 368, 90)):
        a.rect(x, y, w, 5, P)
    a.poly([(58, 194), (170, 194), (114, 322)], K)
    a.line([(86, 194), (128, 290)], c, 4)
    a.line([(114, 194), (142, 258)], c, 4)
    a.line([(142, 194), (100, 290)], c, 4)
    a.line([(114, 194), (86, 258)], c, 4)
    a.path("M50 194A64 64 0 0 1 178 194Q170 212 158 198Q146 216 132 198Q120 218 104 198Q90 216 76 198Q62 212 50 194Z", P)
    a.path("M150 146A64 64 0 0 1 178 194Q170 212 158 198Q152 206 146 206Q164 178 150 146Z", K)
    for x, y in ((92, 160), (108, 148), (126, 156), (80, 178), (102, 176), (124, 180), (142, 172)):
        a.line([(x, y), (x + 7, y - 4)], c, 2.6)
    a.ring(262, 104, 46, A, 1.8)
    return a


# Deciding --------------------------------------------------------------------------
def sunk(c):
    """The film you don't like: everybody has gone, and one stays."""
    a = Sheet(K)
    a.poly([(52, 70), (338, 70), (338, 226), (52, 226)], P)
    a.poly([(52, 226), (338, 226), (430, 430), (-40, 430)], c)
    for k in (1, 2, 3):
        a.add(f'<rect x="{52 + k * 8}" y="{70 + k * 8}" width="{286 - k * 16}" height="{156 - k * 16}" fill="none" stroke="{c}" stroke-width="1.4"/>')
    a.disc(195, 148, 34, c)
    a.poly([(185, 130), (185, 166), (214, 148)], P)
    def seat(x, y, w, col, foot=None):
        foot = foot or y + w
        a.path(f"M{n(x - w / 2)} {n(foot)}V{n(y + w * .2)}Q{n(x - w / 2)} {n(y)} {n(x - w * .3)} {n(y)}H{n(x + w * .3)}Q{n(x + w / 2)} {n(y)} {n(x + w / 2)} {n(y + w * .2)}V{n(foot)}Z", col)
    for i in range(7):
        seat(42 + i * 51, 248, 42, K)
    a.disc(195, 262, 25, A)
    a.path("M150 330Q150 288 195 288T240 330Z", A)
    for i in range(5):
        seat(15 + i * 90, 316, 76, K, 430)
    for i in range(5):
        if i != 2:
            x = 15 + i * 90
            a.path(f"M{x - 28} 326H{x + 28}V332H{x - 28}Z", c)
    a.path("M167 326H223V332H167Z", P)
    return a


def outside(c):
    """It will take longer: the Sydney Opera House, ten years late."""
    a = Sheet(c)
    a.disc(300, 214, 64, A)
    # The crane that stayed.
    a.rect(330, 96, 7, 240, K)
    a.rect(232, 108, 150, 7, K)
    a.line([(333, 88), (240, 110)], K, 3)
    a.line([(333, 88), (376, 110)], K, 3)
    a.rect(262, 112, 3, 34, K)
    a.rect(254, 146, 19, 15, K)
    for x, w, h in ((34, 122, 206), (128, 98, 160), (206, 74, 116), (262, 50, 76)):
        y = 316
        a.path(f"M{x} {y}C{x + w * .06} {n(y - h * .56)} {n(x + w * .42)} {n(y - h * .9)} {x + w} {y - h}C{n(x + w * .8)} {n(y - h * .6)} {n(x + w * .78)} {n(y - h * .3)} {n(x + w * .84)} {y}Z", P)
        a.path(f"M{x + w} {y - h}C{n(x + w * .8)} {n(y - h * .6)} {n(x + w * .78)} {n(y - h * .3)} {n(x + w * .84)} {y}H{n(x + w * 1.1)}C{n(x + w * .98)} {n(y - h * .4)} {n(x + w * .94)} {n(y - h * .7)} {x + w} {y - h}Z", K)
    # The shells' ribs, fanning from the foot as the real ones do.
    for x, w, h in ((34, 122, 206), (128, 98, 160), (206, 74, 116), (262, 50, 76)):
        d = ""
        for m in (.2, .4, .6, .8):
            d += f"M{n(x + w * .84 * m)} 316C{n(x + w * (.06 + .72 * m))} {n(316 - h * (.56 - .26 * m))} {n(x + w * (.42 + .38 * m))} {n(316 - h * (.9 - .3 * m))} {x + w} {316 - h}"
        a.add(f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{n(max(1.1, w * .016))}"/>')
    a.rect(14, 316, 330, 14, P)
    a.rect(0, 330, 390, 100, K)
    for x, y, w in ((40, 350, 96), (152, 350, 60), (236, 350, 70), (64, 368, 50), (130, 368, 84)):
        a.rect(x, y, w, 5, P)
    return a


def doors(c):
    """Two kinds of doors: one is open behind you, one is not."""
    a = Sheet(K)
    a.poly([(52, 330), (168, 330), (250, 430), (6, 430)], A)
    a.rect(52, 92, 116, 238, A)
    a.poly([(52, 92), (104, 116), (104, 366), (52, 330)], c)
    a.disc(94, 238, 5, P)
    a.rect(222, 92, 116, 238, c)
    a.disc(280, 204, 13, K)
    a.poly([(275, 208), (285, 208), (291, 244), (269, 244)], K)
    a.add(f'<path d="M236 108H324V160H236ZM236 256H324V314H236Z" fill="none" stroke="{K}" stroke-width="1.8"/>')
    a.add(f'<path d="M62 116L95 130V204L62 196ZM62 216L88 222V338L62 322Z" fill="none" stroke="{K}" stroke-width="1.8"/>')
    for x, y0, y1 in ((46, 86, 330), (174, 86, 330), (216, 86, 330), (344, 86, 330)):
        a.line([(x, y0), (x, y1)], c, 1.8)
    a.line([(46, 86), (174, 86)], c, 1.8)
    a.line([(216, 86), (344, 86)], c, 1.8)
    return a


def luck(c):
    """A good choice that went badly: well thrown."""
    a = Sheet(c)
    def die(x, y, s, turn, faces, lit):
        """A cube, seen from above one corner; [s] its edge."""
        u, v, w = (.866 * s, .5 * s), (-.866 * s, .5 * s), (0, s)
        a.add(f'<g transform="rotate({turn} {x} {y})">')
        q = lambda o, i, j, e, g: (o[0] + i * e[0] + j * g[0], o[1] + i * e[1] + j * g[1])  # noqa: E731
        o = (x, y)
        for (e, g), col, dot, spots in zip(((u, (-u[0], -u[1])), (u, w), (v, w)), (lit, K, K), (K, P, P), faces):
            if col == lit:
                top = (x, y - s)
                a.poly([top, (x + u[0], y - s + u[1]), (x, y), (x + v[0], y - s + v[1])], col)
                e, g, o1 = u, v, top
            else:
                o1 = o
                a.poly([o, (x + e[0], y - e[1]), (x + e[0], y - e[1] + s), (x, y + s)], col)
                e = (e[0], -e[1])
            for i, j in spots:
                cx, cy = q(o1, i, j, e, g)
                m = f'matrix({e[0] / s:.3f} {e[1] / s:.3f} {g[0] / s:.3f} {g[1] / s:.3f} {n(cx)} {n(cy)})'
                a.add(f'<circle r="{n(s * .1)}" fill="{dot}" transform="{m}"/>')
        a.line([(x, y), (x, y + s)], c, 4)
        a.add("</g>")
    one, five, three = [(.5, .5)], [(.25, .25), (.75, .25), (.5, .5), (.25, .75), (.75, .75)], [(.25, .25), (.5, .5), (.75, .75)]
    two, four = [(.27, .27), (.73, .73)], [(.27, .27), (.73, .27), (.27, .73), (.73, .73)]
    die(142, 210, 98, -9, (one, five, three), P)
    die(300, 284, 62, 14, (one, two, four), A)
    return a


# The universe -------------------------------------------------------------------------
def oldlight(c):
    """You are looking at the past: one old star, and who is looking."""
    a = Sheet(c)
    rnd = random.Random(5)
    for _ in range(46):
        a.disc(rnd.uniform(6, 384), rnd.uniform(6, 250), rnd.choice((1.6, 2, 2.8)), P)
    a.disc(298, 78, 13, A)
    a.path("M0 344Q90 314 195 322T390 306V430H0Z", K)
    a.rect(96, 256, 176, 76, K)
    a.path("M88 256A96 96 0 0 1 280 256Z", K)
    a.path("M88 256A96 96 0 0 1 150 171Q118 206 116 256Z", P)
    # Its slit, open on the star.
    a.poly([(298, 78), (236, 252), (170, 252)], A)
    a.rect(80, 252, 208, 11, P)
    a.rect(172, 290, 26, 42, c)
    for x in (118, 140, 162, 206, 228, 250):
        a.line([(x, 270), (x, 326)], c, 1.4)
    a.add(f'<path d="M116 250Q120 214 146 182M130 250Q132 222 148 196" fill="none" stroke="{c}" stroke-width="1.5"/>')
    a.line([(80, 257.5), (288, 257.5)], K, 1.4)
    a.add(f'<circle cx="298" cy="78" r="21" fill="none" stroke="{A}" stroke-width="1.6"/>')
    return a


def ladder(c):
    """A ruler for the stars: one rung, and then the next."""
    a = Sheet(K)
    a.disc(272, 138, 96, P)
    a.path("M272 42A96 96 0 0 1 272 234A128 128 0 0 0 272 42Z", c)
    for x, y, r in ((236, 96, 13), (214, 142, 8), (262, 166, 12), (236, 194, 6)):
        a.disc(x, y, r, c)
    p0, p1, q0, q1 = (44, 430), (126, 430), (186, 168), (206, 196)
    at = lambda u, v, t: (u[0] + (v[0] - u[0]) * t, u[1] + (v[1] - u[1]) * t)  # noqa: E731
    for u, v in ((p0, q0), (p1, q1)):
        a.poly([(u[0] - 5, u[1]), (u[0] + 5, u[1]), (v[0] + 2.5, v[1]), (v[0] - 2.5, v[1])], A)
    for i in range(10):
        t = 1 - (1 - (i + .3) / 10) ** 1.3
        a.line([at(p0, q0, t), at(p1, q1, t)], A, 9 - 5 * t)
    for x, y, r in ((236, 96, 13), (214, 142, 8), (262, 166, 12), (236, 194, 6)):
        a.ring(x, y, r + 4, c, 1.5)
    return a


def stars(c):
    """What burns in the Sun: its edge, seen the one time it can be."""
    a = Sheet(c)
    rnd = random.Random(3)
    pts, m = [], 40
    for i in range(m):
        t = 2 * math.pi * i / m
        far = 132 + rnd.uniform(4, 46) + 26 * abs(math.cos(t * 1.5 + .4))
        pts.append((t, far))
    d = ""
    for i, (t, far) in enumerate(pts):
        u = t + math.pi / m
        lean = .07
        x, y = 195 + math.cos(t + lean) * far, 222 + math.sin(t + lean) * far
        x0, y0 = 195 + math.cos(t - math.pi / m) * 118, 222 + math.sin(t - math.pi / m) * 118
        x1, y1 = 195 + math.cos(u) * 118, 222 + math.sin(u) * 118
        k = 126
        qx, qy = 195 + math.cos(t - .02) * k, 222 + math.sin(t - .02) * k
        rx, ry = 195 + math.cos(t + .07) * k, 222 + math.sin(t + .07) * k
        d += (f"M{n(x0)} {n(y0)}" if i == 0 else "") + f"Q{n(qx)} {n(qy)} {n(x)} {n(y)}Q{n(rx)} {n(ry)} {n(x1)} {n(y1)}"
    a.path(d + "Z", A)
    a.disc(195, 222, 104, K)
    return a


def bigbang(c):
    """The noise that wouldn't go away: the first light, in an old set."""
    a = Sheet(A)
    a.line([(186, 128), (118, 48)], K, 6)
    a.line([(204, 128), (290, 62)], K, 6)
    a.disc(118, 48, 8, K)
    a.disc(290, 62, 8, K)
    a.path("M160 130A35 26 0 0 1 230 130Z", K)
    a.poly([(86, 318), (110, 318), (92, 362), (80, 362)], K)
    a.poly([(304, 318), (280, 318), (298, 362), (310, 362)], K)
    a.path("M58 126H332Q352 126 352 146V306Q352 326 332 326H58Q38 326 38 306V146Q38 126 58 126Z", K)
    a.path("M76 148H246Q262 148 262 164V288Q262 304 246 304H76Q60 304 60 288V164Q60 148 76 148Z", c)
    rnd = random.Random(8)
    for r in range(17):
        x, y = 68, 155 + r * 8.6
        while x < 252:
            w = rnd.choice((4, 7, 11, 16))
            if rnd.random() < .56:
                a.rect(x, y, min(w, 254 - x), 5, P if rnd.random() < .7 else K)
            x += w + 3
    a.disc(306, 178, 21, A)
    a.rect(303, 160, 6, 19, K)
    a.disc(306, 232, 21, A)
    a.poly([(306, 232), (322, 220), (325, 225), (309, 236)], K)
    for i in range(4):
        a.rect(286, 270 + i * 9, 40, 4, P)
    a.add(f'<rect x="44" y="132" width="302" height="188" rx="15" fill="none" stroke="{A}" stroke-width="1.6"/>')
    return a


# The Check: the whole course at once ------------------------------------------------
# Its four scenes on one sheet, each brought down to about half with its own
# ground, so that the grounds take turns here too. What carries the idea keeps
# clear of the way back (over the first quarter: 20 to 64 from the side, down to
# 111) and of the phone's island (across the two at the top, down to 48); the
# card at the foot of the lesson before cuts 26 off the top and off the foot.
def four(*quarters):
    """For each quarter a scene, how large it is, and the point of the scene
    that stands at a point of the quarter; then the strips laid under it, in the
    scene's own measures, dark or light: where its sea goes on below the sheet,
    where two shapes that only touch would part once they are smaller."""
    def make(c):
        a, inks = Sheet(), {"dark": K, "light": A}
        for i, (scene, k, x, y, at_x, at_y, *under) in enumerate(quarters):
            left, top, one = i % 2 * 195, i // 2 * 215, scene(c)
            # A little under the next one, or the page would show between the two
            # once scaled. The phone takes its clock's colour from the first.
            a.rect(left, top, 195 + 4 * (left == 0), 215 + 4 * (top == 0), one.ground)
            a.add(f'<clipPath id="p{i}"><rect x="{left}" y="{top}" width="195" height="215"/></clipPath><g clip-path="url(#p{i})">')
            a.add(f'<g transform="translate({n(left + at_x - x * k)} {n(top + at_y - y * k)}) scale({k})">')
            for *strip, ink in under:
                a.rect(*strip, inks[ink])
            a.out += one.out[1:]
            a.add("</g></g>")
        return a
    return make


LESSONS = {
    "body-sleep": {
        "twoforces": twoforces, "caffeine": caffeine, "light": light, "stages": stages,
        "check": four((twoforces, .57, 106, 88, 78, 52), (light, .56, 171, 62, 87, 52),
                      (stages, .77, 51, 58, -.5, -2), (caffeine, .62, 195, 220, 95, 104)),
    },
    "economics-money-grows": {
        "compound": compound, "inflation": inflation, "fees": fees, "risk": risk,
        "check": four((compound, .7, 372, 330, 187, 192), (inflation, .52, 195, 186, 92, 103),
                      (fees, .62, 302, 90, 178, 9), (risk, .68, 242, 231.5, 97.5, 107.5)),
    },
    "economics-price-tricks": {
        "anchor": anchor, "scarce": scarce, "free": free, "realcost": realcost,
        "check": four((scarce, .62, 202, 104, 125, 57), (anchor, .54, 195, 344, 97.5, 204),
                      (realcost, .52, 198, 62, 97.5, 0, (0, 420, 390, 60, "dark")), (free, .58, 204, 364, 98, 186)),
    },
    "maths-read-numbers": {
        "double": double, "average": average, "baserate": baserate, "cause": cause,
        "check": four((average, .56, 336, 340, 187, 186), (double, .82, 195, 181, 97.5, 107.5),
                      (cause, .56, 198, 66, 97.5, 12), (baserate, .5, 197, 222, 97.5, 107.5)),
    },
    "psychology-decide-better": {
        "sunk": sunk, "outside": outside, "doors": doors, "luck": luck,
        "check": four((outside, .5, 382, 330, 191, 207), (doors, .56, 195, 330, 97.5, 191, (52, 320, 116, 20, "light")),
                      (sunk, .56, 195, 46, 97.5, 0), (luck, .57, 204.5, 228, 97.5, 103)),
    },
    "space-how-we-know": {
        "oldlight": oldlight, "ladder": ladder, "stars": stars, "bigbang": bigbang,
        "check": four((oldlight, .56, 184, 332, 102.8, 204), (ladder, .6, 272, 138, 124, 107),
                      (bigbang, .56, 195, 200, 97.5, 96), (stars, .56, 195, 222, 97.5, 107.5)),
    },
}


# What a drawing explains ---------------------------------------------------------
# A drawing between the paragraphs is as wide as their words on a phone, 342: a
# unit is a point. Two grounds, the facts in paper, the point of it in yellow;
# nothing is written in it, its words are the stop's `line`.
def night(c):
    """The line of one night, eleven to seven: deep early, dreams late."""
    a = Sheet(K, 342, 240)
    awake, light, low, deep = 48, 61, 212, 180
    at = lambda minute: 30 + 282 * minute / 480  # noqa: E731
    a.rect(0, deep, 342, 240 - deep, c)
    hours = "".join(f"M{n(at(t))} {awake - 9}V{awake}" for t in range(0, 481, 60))
    a.add(f'<path d="M30 {awake}H312{hours}" fill="none" stroke="{c}" stroke-width="1.6"/>')
    # Five journeys: the minute it goes down, the one it is up again and the
    # dreams begin, the one they end; how far down it went. About an hour and a
    # half below the line of deep sleep, all of it early; as much of dreams.
    line, dreams, y = f"M0 {awake}H30", "", awake
    for t0, t1, t2, far in ((0, 85, 92, 1), (92, 170, 185, .93), (185, 261, 283, .6), (283, 353, 382, .44), (382, 445, 480, .33)):
        x0, x1, bottom = at(t0), at(t1), light + (low - light) * far
        x, u = (x0 + x1) / 2, (x1 - x0) / 2 * .36
        line += f"C{n(x0 + u)} {n(y)} {n(x0)} {n(bottom)} {n(x)} {n(bottom)}S{n(x1 - u)} {light} {n(x1)} {light}H{n(at(t2))}"
        dreams += f"M{n(x1)} {light}H{n(at(t2))}"
        y = light
    a.add(f'<path d="{line}C321 {light} 317 {awake} 326 {awake}H342" fill="none" stroke="{P}" stroke-width="6"/>')
    a.add(f'<path d="{dreams}" fill="none" stroke="{A}" stroke-width="6"/>')
    return a


def thousand(c):
    """A thousand people take the test; below, those who are told yes."""
    a = Sheet(K, 342, 305)
    across, down, step = 40, 25, 306 / 39
    # The one who is ill, then fifty who are not, each far from the others.
    rnd, yes = random.Random(9), [(27, 11)]
    while len(yes) < 51:
        some = [(rnd.randrange(across), rnd.randrange(down)) for _ in range(26)]
        yes.append(max(some, key=lambda q: min(math.dist(q, p) for p in yes)))
    at = lambda q: (18 + q[0] * step, 18 + q[1] * step)  # noqa: E731
    # A dot is a line with round ends and no length: a thousand circles would
    # be three times the drawing.
    no = [at((x, y)) for y in range(down) for x in range(across) if (x, y) not in yes]
    a.add(f'<path d="{"".join(f"M{n(x)} {n(y)}h.1" for x, y in no)}" fill="none" stroke="{c}" stroke-width="4.2" stroke-linecap="round"/>')
    for q in yes[1:]:
        a.disc(*at(q), 3.1, P)
    a.disc(*at(yes[0]), 4, A)
    a.rect(0, 224.5, 342, 80.5, c)
    for i in range(51):
        a.disc(21.5 + i % 17 * 299 / 16, 246 + i // 17 * 299 / 16, 5.6, A if i == 28 else P)
    return a


def parallax(c):
    """The near star, looked at in January and in July: it seems to jump."""
    a = Sheet(c, 342, 344)
    a.rect(0, 0, 342, 118, K)
    star, sun, sky = (192, 150), (171, 284), 56
    earths = (51, 284), (291, 284)
    # Where each line of sight meets the far stars.
    seen = [(x + (star[0] - x) * (y - sky) / (y - star[1]), sky) for x, y in earths]
    rnd, far = random.Random(21), []
    while len(far) < 21:
        q = rnd.uniform(14, 328), rnd.uniform(15, 105)
        free = min(math.dist(q, s) for s in seen) > 19 and all(math.dist(q, s) > 24 for s in far)
        for s in seen:
            k = (q[1] - star[1]) / (s[1] - star[1])
            free = free and abs(q[0] - star[0] - (s[0] - star[0]) * k) > 11
        if free and not (abs(q[0] - 171) > 145 and q[1] < 26):
            far.append(q)
    for i, q in enumerate(far):
        a.disc(*q, (1.4, 1.8, 2.3, 3)[i % 4], P)
    a.add(f'<ellipse cx="171" cy="284" rx="120" ry="33" fill="none" stroke="{K}" stroke-width="2.4"/>')
    a.disc(*sun, 27, A)
    beyond = ""
    for earth, s in zip(earths, seen):
        a.line([earth, star], P, 2.4)
        # Past the star there is nothing: dashes, to where it seems to be.
        way = math.dist(star, s)
        u, v = (s[0] - star[0]) / way, (s[1] - star[1]) / way
        many = round((way - 30) / 14)
        long = (way - 30) / (many - .44)
        for i in range(many):
            g, e = 17 + i * long, 17 + (i + .56) * long
            beyond += f"M{n(star[0] + u * g)} {n(star[1] + v * g)}L{n(star[0] + u * e)} {n(star[1] + v * e)}"
    a.add(f'<path d="{beyond}" fill="none" stroke="{P}" stroke-width="2.4"/>')
    a.disc(*star, 11, A)
    for s in seen:
        a.ring(*s, 9.7, A, 2.6)
    # The Earth, its day towards the Sun.
    for (x, y), night_side in zip(earths, (0, 1)):
        a.disc(x, y, 13, P)
        a.path(f"M{x} {y - 13}A13 13 0 0 {night_side} {x} {y + 13}Z", K)
    return a


EXPLAINS = {
    "body-sleep": {"stages": night},
    "maths-read-numbers": {"baserate": thousand},
    "space-how-we-know": {"ladder": parallax},
}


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
