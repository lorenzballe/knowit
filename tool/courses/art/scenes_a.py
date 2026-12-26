"""How sleep works; How money grows."""

import math
import random

from kit import Art, f


def twoforces():
    """What makes you sleepy: a day running down through a glass, and the
    night filling up under it."""
    a = Art()
    a.sky("#160B4A", "#2B1480", "#4A1FA8")
    a.stars(46, 4, 0, 330, keep=[(195, 215, 135)])
    a.glow(195, 215, 210, "#8E5BFF", .75)
    a.path("M0 372Q195 340 390 372V430H0Z", a.lin("#1D0E5C", "#12083E"))
    a.shade(195, 366, 104, 15, "#060220", .75)
    top = "M121 112C121 168 178 188 187 215H203C212 188 269 168 269 112Z"
    foot = "M187 215C178 242 121 262 121 344H269C269 262 212 242 203 215Z"
    c1, c2 = a.clip(f'<path d="{top}"/>'), a.clip(f'<path d="{foot}"/>')
    # The day, in the upper glass.
    a.open(clip=c1)
    a.rect(110, 105, 170, 115, a.lin("#3EC3FF", "#FFB169", "#FF6E54"))
    a.glow(195, 163, 60, "#FFF3B0", 1)
    a.circ(195, 163, 21, a.lin("#FFF7C9", "#FFD23C"))
    a.cloud(156, 146, .42, "#FFFFFF", .9)
    a.cloud(238, 152, .34, "#FFFFFF", .8)
    a.close()
    # The night, in the lower one, its sand made of the hours awake.
    a.open(clip=c2)
    a.rect(110, 210, 170, 140, a.lin("#1A1168", "#0B0637"))
    for x, y, r in [(168, 268, 1.4), (214, 262, 1.1), (247, 282, 1.3), (156, 292, 1.1), (182, 252, .9), (243, 306, 1.1), (146, 311, 1.3)]:
        a.circ(x, y, r, "#FFFFFF", .9)
    a.moon(222, 282, 13)
    a.rect(193.6, 210, 2.8, 96, "#FFD779")
    a.path("M110 350V338C150 334 172 300 195 299C218 300 240 334 280 338V350Z", a.lin("#FFE59A", "#F39B2B"))
    a.path("M110 350V338C150 334 172 300 195 299C178 312 170 336 150 350Z", "#FFF2C2", .45)
    a.close()
    # The glass itself: only its light.
    a.path("M127 118C129 164 176 188 184 212", stroke="#FFFFFF", stroke_width=4, stroke_linecap="round", o=.55)
    a.path("M184 226C172 250 131 268 128 330", stroke="#FFFFFF", stroke_width=4, stroke_linecap="round", o=.4)
    a.path("M262 122C260 150 238 170 222 184", stroke="#FFFFFF", stroke_width=2.4, stroke_linecap="round", o=.3)
    for y in (96, 340):
        a.rect(105, y, 180, 18, a.lin("#FFC27A", "#E87F4C", "#B5482F"), 9)
        a.rect(114, y + 3.4, 162, 3.4, "#FFE3B8", 1.7, .75)
    return a


def caffeine():
    """The coffee that stays: the night, still lying in the cup."""
    a = Art()
    a.rect(0, 0, 390, 430, a.lin("#D9622B", "#A83A17", "#7A230D", a=62))
    a.glow(120, 90, 270, "#FFB070", .55)
    # The shadow, long, as late light throws it.
    a.path("M95 292A128 128 0 0 0 286 312L390 430H214Z", a.lin(("#3D0E04", .55), ("#3D0E04", 0), a=48))
    a.circ(195, 222, 134, a.lin("#FFFFFF", "#F2E2D3", "#D6B9A3", a=52))
    a.circ(195, 222, 118, a.lin("#DCC2AE", "#FFFDF9", a=52))
    a.circ(204, 235, 92, "#8A5A3E", .28)
    # Its handle, then its rim and the coffee.
    a.open("rotate(-38 195 222)")
    a.path("M276 203H303A19 19 0 0 1 303 241H276", stroke=a.lin("#FFFFFF", "#DCC6B6"), stroke_width=13, stroke_linecap="round")
    a.close()
    a.circ(195, 222, 90, a.lin("#FFFFFF", "#F0E0D2", "#CDB09B", a=52))
    a.circ(195, 222, 79, a.lin("#1B0803", "#4A1D0D", a=60))
    c = a.clip('<circle cx="195" cy="222" r="76"/>')
    a.open(clip=c)
    a.rect(110, 140, 170, 170, a.lin("#0D0A34", "#23145E", "#5A2A3C", a=70))
    a.glow(214, 200, 74, "#8D7BFF", .5)
    for x, y, r in [(150, 196, 1.6), (166, 170, 1.1), (178, 252, 1.3), (143, 236, 1), (236, 262, 1.5), (205, 160, 1.2), (252, 232, 1.1), (160, 266, 1), (246, 176, 1.4), (215, 274, 1.1)]:
        a.circ(x, y, r, "#FFFFFF", .9)
    a.moon(203, 216, 32)
    # The light on what is still a liquid.
    a.path("M128 196A72 72 0 0 1 176 153", stroke="#FFFFFF", stroke_width=5, stroke_linecap="round", o=.5)
    a.close()
    # The spoon.
    a.open("rotate(28 312 330)")
    a.path("M306 262H314L316 332H304Z", a.lin("#FFFFFF", "#C9A58D", a=0))
    a.ell(310, 346, 15, 22, a.lin("#FFFFFF", "#D9BBA6", "#A87A60", a=20))
    a.ell(311, 347, 10, 16, a.lin("#B88B72", "#F6E7DB", a=40))
    a.close()
    return a


def light():
    """The light that sets you: morning, coming in."""
    a = Art()
    a.rect(0, 0, 390, 430, a.lin("#2A1B66", "#43237E", "#5A2B86"))
    a.rect(0, 338, 390, 92, a.lin("#2B1560", "#1B0C44"))
    a.glow(150, 190, 230, "#FF9A62", .5)
    a.rect(74, 88, 168, 214, a.lin("#5B3A9C", "#3A1F74"), 10)
    c = a.clip('<rect x="84" y="98" width="148" height="194" rx="4"/>')
    a.open(clip=c)
    a.rect(84, 98, 148, 194, a.lin("#5AB9FF", "#FFC3A0", "#FFD98A", "#FFB04E"))
    a.glow(198, 226, 120, "#FFF6C4", 1)
    a.circ(198, 226, 24, a.lin("#FFFFFF", "#FFEFA3"))
    a.cloud(118, 150, .5, "#FFFFFF", .85)
    a.cloud(206, 172, .38, "#FFFFFF", .7)
    a.path("M84 262Q120 236 158 250T232 238V292H84Z", a.lin("#E5677E", "#B53F78"))
    a.path("M84 276Q126 256 170 270T232 262V292H84Z", a.lin("#94307A", "#6A1F6B"))
    a.close()
    a.rect(154, 98, 8, 194, "#4A2A88")
    a.rect(84, 186, 148, 8, "#4A2A88")
    a.rect(64, 300, 188, 13, a.lin("#7E57C2", "#4A2A88"), 4)
    # The light on the floor and on the bed.
    a.poly([(96, 344), (240, 344), (330, 430), (128, 430)], a.lin(("#FFD48A", .85), ("#FF9A62", .25)))
    a.poly([(162, 344), (168, 344), (226, 430), (217, 430)], "#2B1560", .55)
    a.poly([(242, 88), (390, 300), (390, 378), (242, 302)], a.lin(("#FFE3A6", .34), ("#FFE3A6", 0), a=32))
    # A curtain, drawn back.
    a.path("M52 74H92C96 150 86 210 60 252C76 270 74 300 70 330H34C38 230 30 150 34 74Z", a.lin("#FF7FA3", "#D93C7D", a=0))
    a.path("M62 74H76C80 150 72 206 54 246C64 268 62 300 58 330H50C52 290 46 262 44 246C58 200 62 140 62 74Z", "#B4246B", .6)
    a.rect(20, 68, 280, 8, a.lin("#FFD9A8", "#C98357"), 4)
    a.circ(302, 72, 8, a.lin("#FFE7C2", "#C98357"))
    # The plant that has turned to it.
    a.shade(322, 352, 46, 9, "#0B0428", .7)
    a.path("M300 304H346L339 352H307Z", a.lin("#FFB07A", "#E0633F", "#A83A3C", a=20))
    a.rect(295, 296, 56, 13, a.lin("#FFC79A", "#D9583C", a=20), 4)
    for d, g in [("M322 298C318 262 300 232 268 222C268 256 288 284 322 298Z", ("#B9F27C", "#2FB36B")),
                 ("M324 298C326 252 318 214 292 186C284 226 296 268 324 298Z", ("#D9FF9A", "#3CC46E")),
                 ("M325 298C338 262 338 226 326 200C310 232 312 268 325 298Z", ("#8FE07A", "#1D8F62")),
                 ("M326 298C346 280 358 256 356 232C334 246 322 270 326 298Z", ("#4FBF77", "#136B57"))]:
        a.path(d, a.lin(*g, a=30))
    return a


def stages():
    """What the night is for: a bed, over all the depth of it."""
    a = Art()
    a.sky("#0A1147", "#1B2C8F", "#3F62D6")
    a.stars(44, 9, 0, 170, keep=[(278, 104, 58)])
    a.glow(278, 104, 150, "#BFD0FF", .6)
    a.circ(278, 104, 39, a.lin("#FFFFFF", "#FFEFC4", "#F2CF92", a=60))
    for x, y, r in [(266, 94, 7), (290, 116, 9), (284, 86, 4), (264, 118, 4)]:
        a.circ(x, y, r, "#DDB678", .5)
    a.cloud(74, 118, .7, "#9DB4FF", .35)
    a.cloud(196, 82, .45, "#9DB4FF", .28)
    a.sea(216, a.lin("#3FA2FF", "#1E63E0"), 5, 3)
    for y, w, o in [(224, 60, .8), (233, 42, .6), (242, 50, .42), (251, 28, .3)]:
        a.rect(278 - w / 2, y, w, 3.4, "#FFF1C9", 1.7, o)
    # The bed.
    a.open("rotate(-4 160 214)")
    a.path("M72 148Q72 138 82 138H92Q102 138 102 148V240H72Z", a.lin("#FFB56B", "#C65A2E", a=20))
    a.path("M232 182Q232 174 240 174H248Q256 174 256 182V240H232Z", a.lin("#FFB56B", "#B94C2A", a=20))
    a.rect(84, 204, 162, 38, a.lin("#D66A38", "#8C2F22"), 6)
    a.rect(98, 186, 138, 28, a.lin("#FFFFFF", "#D3DCFF"), 10)
    a.path("M102 190Q100 166 124 166H146Q160 168 158 190Z", a.lin("#FFFFFF", "#C9D5FF"))
    # Whoever sleeps in it.
    a.circ(134, 170, 15, a.lin("#FFD8B5", "#F2A57E"))
    a.path("M119 170A15.5 15.5 0 0 1 149 164C142 168 132 164 126 172Q122 176 119 170Z", "#43204F")
    a.path("M128 174Q131 177 134 174", stroke="#8A3E3E", stroke_width=1.8, stroke_linecap="round")
    a.path("M146 190C150 168 172 160 194 164C218 168 238 172 240 192V216H146Z", a.lin("#FF7BA8", "#E0357F", "#A81D6F", a=60))
    a.path("M146 190C150 176 160 168 172 165C164 178 162 200 164 216H146Z", "#FFB3CC", .75)
    a.close()
    # The night under it, each layer deeper and quieter.
    a.sea(236, a.lin("#2B7BF0", "#1B55CC"), 6, 2.4, -.3)
    a.sea(276, a.lin("#1F56CF", "#173FA8"), 7, 2, -.1)
    a.sea(320, a.lin("#1A3BA0", "#122A7C"), 7, 1.6, -.45)
    a.sea(366, a.lin("#122576", "#0A154F"), 7, 1.8, -.2)
    for x, y, s, o in [(86, 300, 1, .9), (318, 318, .7, .75)]:
        a.open(f"translate({x} {y}) scale({s})", o=o)
        a.path("M-22 0Q0 -15 20 -2L32 -11Q29 0 32 11L20 3Q0 15 -22 0Z", a.lin("#A9D2FF", "#5C8CFF"))
        a.circ(-11, -1, 1.8, "#0A154F")
        a.close()
    # What only comes up in the deepest part.
    a.glow(208, 356, 58, "#9FE8FF", .45)
    a.path("M184 356A24 24 0 0 1 232 356Q226 363 220 357Q214 364 208 357Q202 364 196 357Q190 363 184 356Z", a.lin("#E6FBFF", "#7CC5FF"))
    for x, d in [(193, "q-6 12 0 22t-2 20"), (203, "q6 12 0 24t2 20"), (213, "q-5 12 1 24t-1 20"), (223, "q6 11 0 21t3 18")]:
        a.line(f"M{x} 361{d}", "#A9DDFF", 2.4, .7)
    for x, y, r in [(150, 392, 2.4), (268, 380, 3), (290, 402, 1.8), (120, 344, 2), (60, 384, 2)]:
        a.circ(x, y, r, "#BFE4FF", .5)
    return a


def _tree(a, x, y, s, seed):
    """A round tree in fruit, [s] times its size, standing on [y]."""
    rnd = random.Random(seed)
    a.shade(x + 10 * s, y + 1, 62 * s, 8 * s, "#06341F", .55)
    a.path(f"M{f(x - 7 * s)} {f(y)}Q{f(x - 3 * s)} {f(y - 40 * s)} {f(x - 5 * s)} {f(y - 78 * s)}H{f(x + 5 * s)}Q{f(x + 4 * s)} {f(y - 40 * s)} {f(x + 9 * s)} {f(y)}Z",
           a.lin("#8A4A24", "#4A2212", a=0))
    for dx, dy, r, c in [(26, -78, 36, ("#1E9E55", "#0B5C3B")), (-28, -80, 36, ("#3CC466", "#11784A")), (2, -112, 44, ("#6BE07B", "#17905A"))]:
        a.circ(x + dx * s, y + dy * s, r * s, a.lin(*c, a=60))
    a.circ(x - 10 * s, y - 126 * s, 22 * s, a.rad(("#D2FF9C", .75), ("#D2FF9C", 0)))
    n = 11 if s > .8 else 6 if s > .4 else 3
    put = []
    while len(put) < n:
        t, q = rnd.uniform(0, 6.28), rnd.uniform(8, 46)
        px, py = math.cos(t) * q * 1.05, -98 + math.sin(t) * q * .8
        if all((px - u) ** 2 + (py - v) ** 2 > 330 for u, v in put):
            put.append((px, py))
    for px, py in put:
        a.circ(x + px * s, y + py * s, max(6.2 * s, 2.4), a.lin("#FFF0A0", "#FFB400", "#F08A00", a=60))


def compound():
    """The patience of money: the same tree, left alone."""
    a = Art()
    a.sky("#FF8A3C", "#FFB84A", "#FFE08A")
    a.glow(112, 236, 260, "#FFF7C7", .9)
    a.circ(112, 236, 34, a.lin("#FFFFFF", "#FFF0AE"))
    a.cloud(88, 126, .7, "#FFFFFF", .5)
    a.cloud(212, 98, .5, "#FFFFFF", .4)
    a.path("M0 286Q70 256 150 272T300 258Q350 250 390 264V430H0Z", a.lin("#F7A64B", "#D9713F"), .75)
    a.path("M0 336C120 330 230 318 390 288V430H0Z", a.lin("#37B45F", "#0E7A4B"))
    a.path("M0 336C120 330 230 318 390 288V297C230 326 120 338 0 344Z", "#C9F27A", .7)
    _tree(a, 44, 336, .2, 1)
    _tree(a, 98, 334, .36, 2)
    _tree(a, 174, 330, .66, 5)
    _tree(a, 292, 318, 1.36, 8)
    a.path("M0 384Q150 352 390 378V430H0Z", a.lin("#0B6B45", "#064A34"))
    return a


def inflation():
    """The money that melts."""
    a = Art()
    a.rect(0, 0, 390, 430, a.lin("#FF6B8B", "#F43F74", "#C81E63", a=75))
    a.glow(150, 130, 260, "#FFC0B8", .75)
    a.shade(198, 372, 110, 16, "#5A0632", .55)
    a.ell(196, 368, 84, 13, a.lin("#FFD84A", "#F59A0B"))
    a.ell(180, 365, 40, 5, "#FFF3B0", .8)
    a.rect(183, 296, 24, 76, a.lin("#F9D9A8", "#C48A52", a=0), 11)
    a.rect(183, 296, 24, 22, "#8A4A24", .35)
    body = ("M118 168A77 77 0 0 1 272 168V286C272 300 252 300 252 286C252 276 240 276 240 287V318C240 332 220 332 220 318V300"
            "C220 291 208 291 208 300V306C208 316 190 316 190 306V296C190 286 176 286 176 296V338C176 353 155 353 155 338V298C155 288 143 288 143 296C143 310 118 310 118 292Z")
    a.path(body, a.lin("#FFE86B", "#FFC51F", "#F58F0B", a=62))
    c = a.clip(f'<path d="{body}"/>')
    a.open(clip=c)
    a.path("M236 90H280V360H236C250 300 252 170 236 90Z", "#D96A04", .38)
    a.path("M118 168A77 77 0 0 1 178 94C150 118 142 160 142 360H110V168Z", "#FFF8C9", .55)
    a.close()
    # The coin it was.
    a.circ(196, 190, 47, a.lin("#D9740A", "#FFDB57", a=62))
    a.circ(194.5, 188.5, 42, a.lin("#FFE37A", "#F7A80F", a=62))
    a.path("M213 167A25 25 0 1 0 213 212M160 183H198M160 196H195", stroke="#A84E05", stroke_width=8.5, stroke_linecap="round")
    a.path("M145 156Q149 124 172 112", stroke="#FFFFFF", stroke_width=8, stroke_linecap="round", o=.9)
    a.circ(143.5, 176, 4.2, "#FFFFFF", .9)
    return a


def fees():
    """The leak you don't see."""
    a = Art()
    a.rect(0, 0, 390, 430, a.lin("#5B2BD6", "#3D14A6", "#250A70", a=75))
    a.glow(130, 120, 250, "#A98BFF", .65)
    a.path("M0 352H390V430H0Z", a.lin("#2A0C7C", "#17064C"))
    a.shade(186, 358, 104, 14, "#08021F", .8)
    a.path("M104 176C104 84 268 84 268 176", stroke=a.lin("#FFFFFF", "#B9A6F2", a=0), stroke_width=9, stroke_linecap="round")
    a.ell(186, 176, 92, 19, a.lin("#8F1244", "#C92263"))
    for x, y, r, t in [(130, 168, 20, -14), (238, 168, 21, 12), (164, 160, 23, 8), (206, 158, 24, -10), (184, 146, 23, 5), (150, 150, 17, -22), (226, 150, 17, 18)]:
        a.coin(x, y, r, .82, t)
    body = "M94 176C96 188 134 196 186 196S276 188 278 176L258 340C256 352 224 359 186 359S116 352 114 340Z"
    a.path(body, a.lin("#FF8FB4", "#FF4C86", "#D81E68", "#99104F", a=8))
    c = a.clip(f'<path d="{body}"/>')
    a.open(clip=c)
    a.path("M94 176C96 188 134 196 186 196S276 188 278 176V200C262 212 230 218 186 218S110 212 96 200Z", "#7E0B42", .28)
    a.path("M118 190L134 356H146L134 194Z", "#FFFFFF", .42)
    a.close()
    a.path("M94 176C96 188 134 196 186 196S276 188 278 176", stroke="#FFC2D6", stroke_width=6, stroke_linecap="round")
    # The hole, and what goes out of it.
    a.ell(239, 292, 10, 13, "#3A0425")
    a.path("M230 296A10 13 0 0 0 246 301", stroke="#FFB3CC", stroke_width=2.6, stroke_linecap="round", o=.8)
    a.coin(258, 304, 11, .9, 30)
    a.coin(280, 326, 11, .75, 55)
    a.coin(294, 356, 11, .5, 10)
    a.coin(318, 366, 11, .42, -6)
    a.coin(344, 360, 9, .42, 8)
    return a


def _boat(a, x, y, s, hull, sail=("#FFFFFF", "#D5E4FF")):
    a.open(f"translate({f(x)} {f(y)}) scale({s})")
    a.ell(4, 25, 64, 7, "#06345E", .38)
    a.path("M-3 -118Q50 -66 50 -6H-3Z", a.lin(*sail, a=20))
    a.path("M-9 -100Q-46 -46 -44 -6H-9Z", a.lin("#FFF1DC", "#F2B98C", a=60))
    a.path("M22 -90Q50 -56 50 -6H30Q36 -52 22 -90Z", "#9DB9EA", .55)
    a.rect(-8.5, -124, 5, 126, a.lin("#A8663A", "#5E2E18", a=0), 2)
    a.path("M-60 2H62Q54 25 34 25H-36Q-54 22 -60 2Z", a.lin(*hull))
    a.rect(-60, 0, 122, 5.5, "#FFF3DE", 2.6)
    a.close()


def risk():
    """Many small boats, none of them the whole fleet."""
    a = Art()
    a.sky("#FF6F4E", "#FF9E58", "#FFD083")
    a.glow(196, 186, 250, "#FFF6CC", .95)
    a.circ(196, 178, 40, a.lin("#FFFFFF", "#FFEFB0"))
    a.cloud(66, 118, .72, "#FFFFFF", .5)
    a.cloud(330, 92, .5, "#FFFFFF", .42)
    a.rect(0, 206, 390, 230, a.lin("#FFAE7A", "#3AA7D8", "#0D72C4", box=(0, 206, 0, 262)))
    for y, w, o in [(212, 88, .95), (221, 64, .8), (231, 76, .6), (241, 48, .5), (252, 58, .38)]:
        a.rect(196 - w / 2, y, w, 4, "#FFF6CC", 2, o)
    _boat(a, 62, 214, .3, ("#FF5C8A", "#B81D5E"))
    _boat(a, 330, 218, .36, ("#2BC48A", "#0B7A5C"))
    _boat(a, 268, 214, .24, ("#FFC93C", "#D9770B"))
    a.sea(236, a.lin("#2E9BDD", "#0F74C8"), 4, 4, -.4, o=.9)
    _boat(a, 98, 262, .58, ("#FFC93C", "#E0800C"))
    _boat(a, 306, 272, .66, ("#FF5C8A", "#B81D5E"))
    a.sea(290, a.lin("#1C86D6", "#0B5FB4"), 6, 3, -.2)
    _boat(a, 202, 324, 1.2, ("#7C4DFF", "#3D14A6"))
    a.sea(352, a.lin("#0F6CC0", "#074A92"), 7, 2.3, -.55)
    a.sea(390, a.lin("#0A56A4", "#063B78"), 7, 2, -.2)
    for x, y in [(60, 318), (330, 334), (300, 376), (90, 384)]:
        a.line(f"M{x - 18} {y}q9 -5 18 0t18 0", "#BFE6FF", 3, .5)
    return a


SCENES = {
    "body-sleep-twoforces": twoforces,
    "body-sleep-caffeine": caffeine,
    "body-sleep-light": light,
    "body-sleep-stages": stages,
    "economics-money-grows-compound": compound,
    "economics-money-grows-inflation": inflation,
    "economics-money-grows-fees": fees,
    "economics-money-grows-risk": risk,
}
