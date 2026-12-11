"""Joins tool/shots/today2/*.png into assets/brand/review/today-options-2.png."""
from PIL import Image, ImageDraw, ImageFont

D = 'tool/shots/today2/'
COLS = [
    ('B2  ticks + glass X outside', [('B2-drawn', 'drawn card'), ('B2-text', 'true / false')]),
    ('D  edge to edge', [('D-drawn', 'at rest'), ('D-swipe', 'mid-swipe: ticks stay')]),
    ('E  special day (on B2)', [('E-sunflower', 'big drawing'), ('E-io', 'big drawing')]),
]
W, H = 402, 874
GAP, CGAP, M, TOP, SUB = 36, 90, 50, 120, 56
font = ImageFont.truetype('assets/fonts/Figtree.ttf', 52)
small = ImageFont.truetype('assets/fonts/Figtree.ttf', 30)
cw = 2 * W + GAP
img = Image.new('RGB', (2 * M + 3 * cw + 2 * CGAP, TOP + SUB + H + M), (17, 17, 19))
d = ImageDraw.Draw(img)
x = M
for title, shots in COLS:
    d.text((x, 34), title, font=font, fill=(240, 240, 240))
    for i, (name, sub) in enumerate(shots):
        sx = x + i * (W + GAP)
        d.text((sx, TOP + 4), sub, font=small, fill=(150, 150, 158))
        im = Image.open(D + name + '.png').convert('RGB').resize((W, H), Image.LANCZOS)
        img.paste(im, (sx, TOP + SUB))
    x += cw + CGAP
img.save('assets/brand/review/today-options-2.png', optimize=True)
