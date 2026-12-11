"""Joins tool/shots/todayall/*.png into assets/brand/review/today-all{,-1,-2}.png."""
from PIL import Image, ImageDraw, ImageFont

D = 'tool/shots/todayall/'
SHOTS = [
    ('TN', '1  Today now', 'title + tab bar, ticks above'),
    ('T', '2  Title, no tab bar', 'ticks above card'),
    ('N', '3  Tab bar, no title', 'ticks above card'),
    ('0', '4  No title, no tab bar', 'ticks above card'),
    ('below', '5  Ticks below card', 'no title, no tab bar'),
    ('belowTN', '6  Ticks below card', 'title + tab bar'),
    ('full', '7  Full screen', 'stories, at rest'),
    ('swipe', '8  Full screen', 'mid horizontal swipe'),
    ('special', '9  Special day', 'big drawing, on today now'),
]
W, H = 402, 874
B = 12  # bezel
GAP, M, TOP = 60, 62, 136
font = ImageFont.truetype('assets/fonts/Figtree.ttf', 40)
small = ImageFont.truetype('assets/fonts/Figtree.ttf', 28)

S = 3  # drawn at 3x, then shrunk, for smooth edges
bold = ImageFont.truetype('assets/fonts/Figtree.ttf', 17 * S)
bold.set_variation_by_axes([650]) if hasattr(bold, 'set_variation_by_axes') else None

def rr(size, r):
    m = Image.new('L', size, 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, size[0] - 1, size[1] - 1), r, fill=255)
    return m

phone_mask = rr((W + 2 * B, H + 2 * B), 62 + B)

def phone(name):
    """An iPhone 17 Pro: thin bezel, round screen, Dynamic Island, status bar, home bar."""
    scr = Image.open(D + name + '.png').convert('RGB').resize((W * S, H * S), Image.LANCZOS)
    d = ImageDraw.Draw(scr)
    # The ink of the status bar follows the screen under it.
    r, g, b = scr.getpixel((W * S // 2, 30 * S))
    ink = (0, 0, 0) if (0.299 * r + 0.587 * g + 0.114 * b) > 150 else (255, 255, 255)
    d.rounded_rectangle(((W / 2 - 63) * S, 11 * S, (W / 2 + 63) * S, 48 * S), 19 * S, fill=(0, 0, 0))
    d.text((58 * S, 30 * S), '9:41', font=bold, fill=ink, anchor='mm')
    # signal, wifi, battery
    bx = 300
    for i in range(4):
        h = 4 + i * 2.2
        d.rounded_rectangle(((bx + i * 4.6) * S, (35 - h) * S, (bx + i * 4.6 + 3) * S, 35 * S), S, fill=ink)
    wx, wy = 330, 35
    for k, rad in enumerate((10, 6.6, 3.2)):
        if k < 2:
            d.arc(((wx - rad) * S, (wy - rad - 2) * S, (wx + rad) * S, (wy + rad - 2) * S), 225, 315, fill=ink, width=int(2.1 * S))
        else:
            d.pieslice(((wx - rad) * S, (wy - rad - 2) * S, (wx + rad) * S, (wy + rad - 2) * S), 225, 315, fill=ink)
    d.rounded_rectangle((346 * S, 24.5 * S, 371 * S, 36.5 * S), 3.8 * S, outline=ink, width=S)
    d.rounded_rectangle((348 * S, 26.5 * S, 369 * S, 34.5 * S), 2.4 * S, fill=ink)
    d.rounded_rectangle((372.5 * S, 28.5 * S, 374 * S, 32.5 * S), S, fill=ink)
    d.rounded_rectangle(((W / 2 - 72) * S, (H - 13) * S, (W / 2 + 72) * S, (H - 8) * S), 3 * S, fill=ink)
    scr = scr.resize((W, H), Image.LANCZOS)
    body = Image.new('RGB', (W + 2 * B, H + 2 * B), (58, 58, 62))
    ImageDraw.Draw(body).rounded_rectangle((2, 2, W + 2 * B - 3, H + 2 * B - 3), 62 + B - 2, fill=(8, 8, 9))
    body.paste(scr, (B, B), rr((W, H), 62))
    return body

def sheet(items, out, cols):
    rows = (len(items) + cols - 1) // cols
    img = Image.new('RGB', (2 * M + cols * W + (cols - 1) * GAP, M + rows * (TOP + H + M)), (17, 17, 19))
    d = ImageDraw.Draw(img)
    for i, (name, title, sub) in enumerate(items):
        x = M + (i % cols) * (W + GAP)
        y = M + (i // cols) * (TOP + H + M)
        d.text((x, y), title, font=font, fill=(240, 240, 240))
        d.text((x, y + 56), sub, font=small, fill=(150, 150, 158))
        img.paste(phone(name), (x - B, y + TOP - 20 - B), phone_mask)
    img.save(out, optimize=True)

SOLO = [
    ('solo', '10  Solo card', 'next card peeking, nothing else'),
    ('solo2', '10b  Solo card, stack', 'the two to come as edges'),
]
sheet(SOLO, 'assets/brand/review/today-10.png', 2)
sheet(SHOTS, 'assets/brand/review/today-all.png', 5)
sheet(SHOTS[:5], 'assets/brand/review/today-all-1.png', 5)
sheet(SHOTS[5:], 'assets/brand/review/today-all-2.png', 4)
