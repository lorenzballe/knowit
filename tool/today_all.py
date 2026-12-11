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
GAP, M, TOP = 44, 50, 130
font = ImageFont.truetype('assets/fonts/Figtree.ttf', 40)
small = ImageFont.truetype('assets/fonts/Figtree.ttf', 28)

def sheet(items, out, cols):
    rows = (len(items) + cols - 1) // cols
    img = Image.new('RGB', (2 * M + cols * W + (cols - 1) * GAP, M + rows * (TOP + H + M)), (17, 17, 19))
    d = ImageDraw.Draw(img)
    for i, (name, title, sub) in enumerate(items):
        x = M + (i % cols) * (W + GAP)
        y = M + (i // cols) * (TOP + H + M)
        d.text((x, y), title, font=font, fill=(240, 240, 240))
        d.text((x, y + 56), sub, font=small, fill=(150, 150, 158))
        im = Image.open(D + name + '.png').convert('RGB').resize((W, H), Image.LANCZOS)
        img.paste(im, (x, y + TOP - 20))
    img.save(out, optimize=True)

sheet(SHOTS, 'assets/brand/review/today-all.png', 5)
sheet(SHOTS[:5], 'assets/brand/review/today-all-1.png', 5)
sheet(SHOTS[5:], 'assets/brand/review/today-all-2.png', 4)
