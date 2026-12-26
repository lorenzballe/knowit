"""What each course has on its cover: one object, large, lit from the upper
left, on a cover whose cloth is the course's colour (lib/courses/cover.dart).
A square of 240, the object filling it: it stands in the corner of a book,
on the ground GROUNDS gives it: the field, the disc behind it, the foot."""

import math

from kit import Art, f


def sleep():
    """A moon asleep on its cloud."""
    a = Art(240, 240)
    a.shade(124, 222, 96, 13, "#000000", .4)
    a.path("M142 14A96 96 0 1 0 224 146A78 78 0 0 1 142 14Z", a.lin("#FFFFFF", "#FFEBB0", "#F0B45C", a=58))
    a.path("M70 118Q80 128 91 117", stroke="#A85F1E", stroke_width=6, stroke_linecap="round")
    a.path("M96 148Q104 153 110 146", stroke="#A85F1E", stroke_width=5, stroke_linecap="round")
    a.cloud(150, 220, 2, a.lin("#FFFFFF", "#D3DCFF", "#94A5EA"))
    a.cloud(66, 226, 1.15, a.lin("#FFFFFF", "#BFCBFA"))
    a.circ(196, 52, 6, "#FFD873")
    a.circ(168, 96, 3.5, "#FFFFFF")
    a.circ(224, 100, 3.5, "#FFFFFF")
    return a


def grows():
    """Money that has been left to grow."""
    a = Art(240, 240)
    a.shade(120, 224, 92, 13, "#000000", .4)
    edge = a.lin("#FFE27A", "#F9B021", "#B35D08", a=0)
    for y in (204, 187, 170):
        a.path(f"M48 {y}V{y + 13}A72 20 0 0 0 192 {y + 13}V{y}Z", edge)
        a.path(f"M48 {y + 13}A72 20 0 0 0 192 {y + 13}", stroke="#8E4406", stroke_width=2.4, o=.8)
        for t in range(12, 180, 13):
            x, q = 120 - math.cos(math.radians(t)) * 72, math.sin(math.radians(t)) * 20
            a.rect(x - 1, y + q + 3.4, 2, 7.5, "#A8520A", 1, .45)
    a.ell(120, 170, 72, 20, a.lin("#FFF1A0", "#FFC72E", "#F09A0C", a=40))
    a.ell(120, 170, 52, 13, a.lin("#F09A0C", "#FFDB5C", a=40))
    a.path("M116 172C114 140 112 104 122 74L130 76C122 106 124 142 126 172Z", a.lin("#8FE36B", "#1F8A4C"))
    for d, c in [("M122 126C94 132 48 116 36 70C82 64 118 86 122 126Z", ("#E3FF9A", "#5FD06B", "#148550")),
                 ("M124 104C124 62 158 24 210 26C214 74 178 112 124 104Z", ("#C9F77E", "#3CB868", "#0C6B46")),
                 ("M124 78C104 60 100 28 118 6C140 24 144 56 124 78Z", ("#F2FFC4", "#7FDB72", "#2A9E58"))]:
        a.path(d, a.lin(*c, a=40))
    a.path("M120 122C98 106 74 88 50 80M127 102C146 78 170 52 198 38M123 74C120 54 119 36 119 20", stroke="#FFFFFF", stroke_width=2.6, stroke_linecap="round", o=.5)
    return a


def prices():
    """A tag, and the price that was never the price."""
    a = Art(240, 240)
    a.shade(128, 226, 84, 11, "#000000", .36)
    a.path("M96 46C70 6 16 14 22 52C26 78 60 74 88 60", stroke=a.lin("#FFFFFF", "#D9C9B8", a=0), stroke_width=6, stroke_linecap="round")
    a.open("rotate(14 124 130)")
    tag = "M60 74L112 22Q120 14 128 22L180 74Q186 80 186 90V204Q186 218 172 218H68Q54 218 54 204V90Q54 80 60 74Z"
    a.path(tag, "#EE7B30", 1, transform="translate(8 7)")
    a.path(tag, "#F8BC2C")
    a.path("M60 74L112 22Q120 14 128 22L134 28L70 100V212Q54 216 54 204V90Q54 80 60 74Z", "#FFFFFF", .22)
    a.circ(120, 56, 13, "#1B1740")
    a.circ(120, 56, 13, "none", 1, stroke="#FFE3EC", stroke_width=4)
    # The old price, struck out; the new one, large.
    a.rect(86, 97, 68, 15, "#FBF1DC", 6.5)
    a.path("M74 104.5H166", stroke="#1B1740", stroke_width=5, stroke_linecap="round")
    a.path("M148 145A29 29 0 1 0 148 190M86 160H128M86 175H124", stroke="#1B1740", stroke_width=12, stroke_linecap="round")
    a.close()
    return a


def numbers():
    """A glass over a chart: one bar is not what it looked."""
    a = Art(240, 240)
    a.shade(116, 226, 100, 11, "#000000", .38)
    for x, h, c in [(16, 72, ("#FFFFFF", "#B9F2DC", "#4FBE96")), (68, 112, ("#FFFFFF", "#B9F2DC", "#4FBE96")), (120, 154, ("#FFE79A", "#FFB52E", "#E07A0C")), (172, 96, ("#FFFFFF", "#B9F2DC", "#4FBE96"))]:
        a.rect(x, 222 - h, 42, h, a.lin(*c, a=30), 9)
        a.rect(x + 6, 230 - h, 5, h - 18, "#FFFFFF", 2.5, .6)
    a.open("rotate(42 150 92)")
    a.rect(139, 156, 22, 82, a.lin("#FF8A6B", "#E0344A", "#8E1236", a=0), 11)
    a.rect(143, 146, 14, 18, "#F2E3D3", 3)
    a.close()
    a.circ(150, 92, 66, a.lin(("#FFFFFF", .42), ("#D9FFF2", .16), a=50))
    c = a.clip('<circle cx="150" cy="92" r="62"/>')
    a.open(clip=c)
    a.rect(112, 44, 76, 130, a.lin("#FFF0B0", "#FFC23C", "#F0900F", a=30), 14)
    a.rect(122, 58, 9, 110, "#FFFFFF", 4.5, .65)
    a.path("M88 92A62 62 0 0 1 150 30Q118 60 100 120Z", "#FFFFFF", .3)
    a.close()
    a.circ(150, 92, 66, "none", 1, stroke=a.lin("#FFFFFF", "#E9DCCB", "#A8917C", a=50), stroke_width=13)
    a.path("M96 74A58 58 0 0 1 128 40", stroke="#FFFFFF", stroke_width=7, stroke_linecap="round", o=.95)
    return a


def decide():
    """A post with two ways on it."""
    a = Art(240, 240)
    a.shade(122, 226, 84, 12, "#000000", .4)
    a.path("M70 226Q78 200 104 204Q118 190 138 202Q168 198 174 226Z", a.lin("#9BE88A", "#2A9A5C"))
    a.rect(111, 14, 20, 206, a.lin("#FFE3B8", "#D98A4A", "#8A4418", a=0), 7)
    a.path("M111 22Q121 4 131 22Z", "#FFF3DC")
    for d, c, edge, k in [("M42 38H190Q196 38 200 43L222 66L200 89Q196 94 190 94H42Q34 94 34 86V46Q34 38 42 38Z", ("#FFF6D6", "#FFD04A", "#F09A14"), "#B0620A", 1),
                          ("M198 112H56Q50 112 46 117L20 140L46 163Q50 168 56 168H198Q206 168 206 160V120Q206 112 198 112Z", ("#C9FBFF", "#4FD1EE", "#1692C8"), "#0A5A8E", -1)]:
        a.path(d, edge, 1, transform="translate(0 8)")
        a.path(d, a.lin(*c, a=62))
        y = 66 if k == 1 else 140
        a.path(f"M{74 if k == 1 else 168} {y}H{170 if k == 1 else 72}M{154 if k == 1 else 88} {y - 13}L{170 if k == 1 else 72} {y}L{154 if k == 1 else 88} {y + 13}", stroke="#1B1740", stroke_width=9, stroke_linecap="round", stroke_linejoin="round")
    return a


def space():
    """A world with its ring."""
    a = Art(240, 240)
    a.open("rotate(-20 120 124)")
    ring = "M8 124A112 32 0 0 1 232 124"
    back, front = a.lin("#8E6BE8", "#D9C4FF", "#8E6BE8", a=0), a.lin("#FFFFFF", "#FFD98A", "#FF9A5C", a=0)
    a.path(ring, stroke=back, stroke_width=17)
    a.path("M20 124A100 26 0 0 1 220 124", stroke="#5C3AB8", stroke_width=5, o=.6)
    a.circ(120, 124, 74, a.rad(("#FFF3D0", 1, 0), ("#FFB05C", 1, .42), ("#F0587A", 1, .74), ("#8E2A8E", 1, 1), cx=.34, cy=.28, r=.82))
    c = a.clip('<circle cx="120" cy="124" r="74"/>')
    a.open(clip=c)
    for y, h, col, o in [(74, 13, "#FFFFFF", .32), (98, 9, "#C22E6A", .3), (120, 17, "#FFE3B0", .3), (150, 11, "#8E1F6E", .34), (172, 13, "#FFB08A", .24)]:
        a.path(f"M40 {y}Q120 {y + 17} 200 {y}V{y + h}Q120 {y + h + 17} 40 {y + h}Z", col, o)
    a.path("M46 132Q120 170 194 132V150Q120 188 46 150Z", "#3E0F4E", .34)
    a.close()
    a.path("M8 124A112 32 0 0 0 232 124", stroke=front, stroke_width=17)
    a.path("M20 124A100 26 0 0 0 220 124", stroke="#C25A5C", stroke_width=4, o=.45)
    a.close()
    a.circ(44, 44, 5, "#FFD873")
    a.star4(206, 196, 13, "#FFFFFF")
    a.star4(196, 34, 9, "#FFFFFF", .9)
    a.circ(30, 200, 11, a.lin("#FFFFFF", "#A8BCFF", a=50))
    return a


COVERS = {
    "body-sleep": sleep,
    "economics-money-grows": grows,
    "economics-price-tricks": prices,
    "maths-read-numbers": numbers,
    "psychology-decide-better": decide,
    "space-how-we-know": space,
}

# Every one an ink of the press (press.py).
GROUNDS = {
    "body-sleep": ("indigo", "blue", "ink"),
    "economics-money-grows": ("leaf", "sea", "ink"),
    "economics-price-tricks": ("plum", "red", "ink"),
    "maths-read-numbers": ("blue", "indigo", "ink"),
    "psychology-decide-better": ("red", "plum", "ink"),
    "space-how-we-know": ("ink", "indigo", "plum"),
}
