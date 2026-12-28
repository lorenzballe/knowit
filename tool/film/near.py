# the bigger faces of the falling cards, in the order they fall, each at the moment named here: a/near/. only cards the owner kept (and the three made for the film)
# they start one step further on the colour wheel, so that the last to fall is space and the one that turns over is philosophy
import os,json
from PIL import Image
S='''sport-ancient-2 112
nature-longest-straw 150
science-rock-restoration 84
maths-knot-tricolorability 84
new-crisis 100
technology-rotor-sail 92
space-graphene-space-elevator 112
philosophy-zeno-4 330
new-cinema 230
psychology-e-on-forehead 126
music-piano-1 230
weird_facts-covered-ferris-wheel 66
art-turn-the-ambassadors 72
new-pop 150
human_body-dream-switch 75
medicine-eclipse-blind-spot 60
food-cut-the-farmland 80
history-caesar-cipher-wheel 100
life-jerks-dont-climb 186
economics-home-or-office 60
sport-ancient-2 98
nature-glass-co2-savings 84
science-quasi-crystal-icosahedrons 60
maths-stack-the-books 100
new-crisis 215
technology-induction-magnetic-field 76
space-gps-relativity-clocks 109
philosophy-erase-the-dream 82'''.splitlines()
KEPT=json.load(open('../oggi/scelte.json'))['loved'];assert not [l for l in S if l.split()[0] not in KEPT and l[:4]!='new-']
for i,l in enumerate(S):
    d,f=l.split();Image.open(f'clips/h_{d}/f{int(f):05d}.jpg').convert('RGB').resize((640,1060),Image.LANCZOS).save(f'a/near/{i:02d}.jpg',quality=93)
