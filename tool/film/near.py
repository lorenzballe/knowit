# the bigger faces of the falling cards, in the order they fall, each at the moment named here: a/near/. only cards the owner kept
import os
from PIL import Image
S='''economics-hormuz-oil-cut 90
sport-ancient-2 110
nature-longest-straw 150
science-zero-g-smoke 118
maths-knot-tricolorability 84
new-crisis 100
technology-eshima-rigid-frame 30
space-corona-outshone 110
philosophy-zeno-4 330
new-cinema 230
psychology-stranger-distance 96
new-music 220
weird_facts-covered-ferris-wheel 66
new-art 297
new-pop 150
human_body-dream-switch 104
medicine-eclipse-blind-spot 72
food-shark-fin-soup 75
history-franklin-cannon-shutters 80
life-jerks-dont-climb 130
economics-resource-curse-flask 90
sport-ancient-2 90
nature-longest-straw 90
science-zero-g-smoke 73
maths-windows-of-order 135
new-crisis 215
technology-micromouse-navigation-speed 61
space-corona-outshone 120
philosophy-zeno-4 200
cinema-cgi-7 120
psychology-stroop-other-way 30
music-piano-1 120
weird_facts-air-holds-you-up 90
art-florence-5 100
new-pop 240
human_body-radiation-breaks-dna 60
medicine-eclipse-blind-spot 56
food-shark-fin-soup 60
history-franklin-cannon-shutters 62
life-jerks-dont-climb 90'''.splitlines()
os.makedirs('a/near',exist_ok=True)
for i,l in enumerate(S):
    d,f=l.split();Image.open(f'clips/h_{d}/f{int(f):05d}.jpg').convert('RGB').resize((640,1060),Image.LANCZOS).save(f'a/near/{i:02d}.jpg',quality=93)
