# the cards of the two belts, only among the ones the owner kept on 28 December (../oggi/scelte.json: "loved", kept with their drawing), each at the moment
# that is most drawing and fewest words, in the order of the colour wheel; two hard cards as the app draws them, dark with their ring.
# leaves a/x/ and wall.json, which belts.js reads
import json,os
from PIL import Image
S='economics sport nature science maths language technology space philosophy cinema psychology music weird_facts art pop_culture human_body medicine food history life thinking'.split()
# card, and its moment: a number is a frame of its film (clips/h_<card>/), k and a digit one of its stills (act/k_<card>/), ring the app's own picture of a hard card
W='''economics-home-or-office 62
economics-slot-payback ring
economics-home-or-office 130
economics-slot-payback k3
sport-ancient-2 72
sport-ancient-2 118
nature-longest-straw 90
nature-glass-co2-savings 84
nature-longest-straw 150
science-rock-restoration 77
science-quasi-crystal-icosahedrons 60
science-gravel-third-friction ring
science-kepler-water-units k1
science-quasi-crystal-icosahedrons 130
maths-knot-tricolorability 84
maths-sandpile-any-size 115
maths-stack-the-books 98
maths-two-tiles-never 90
maths-stack-the-books 168
new-crisis 90
new-crisis 215
technology-induction-magnetic-field 78
technology-louvre-blind-spots k3
technology-rotor-sail 90
technology-micromouse-navigation-speed 100
technology-messina-record-span k2
technology-induction-magnetic-field 115
technology-rotor-sail 112
space-gps-relativity-clocks 109
space-graphene-space-elevator 112
space-gravity-delay k1
space-gps-relativity-clocks 200
space-graphene-space-elevator 195
philosophy-zeno-4 342
philosophy-erase-the-dream 82
philosophy-zeno-4 209
philosophy-erase-the-dream 130
new-cinema 150
new-cinema 230
psychology-e-on-forehead 84
psychology-seven-percent k0
psychology-slot-reward-loop k2
psychology-the-open-door 120
psychology-e-on-forehead 130
psychology-midas-touch k3
psychology-spotlight k3
psychology-who-holds-wheel k3
psychology-status-leverage k0
music-piano-1 160
music-piano-1 300
weird_facts-air-holds-you-up 62
weird_facts-covered-ferris-wheel 62
weird_facts-marble-football-fields k3
weird_facts-air-holds-you-up 160
art-turn-the-ambassadors 70
art-turn-the-ambassadors 128
new-pop 120
new-pop 215
human_body-dream-switch 75
human_body-egg-breaks-spell 73
human_body-radiation-breaks-dna 124
human_body-dream-switch 104
human_body-egg-breaks-spell 98
medicine-eclipse-blind-spot 62
medicine-headline-18-percent 150
medicine-eclipse-blind-spot 113
food-cut-the-farmland 78
food-shark-fin-soup 75
food-cut-the-farmland 113
history-caesar-cipher-wheel 90
history-caesar-cipher-wheel 128
history-caesar-cipher-wheel 185
life-jerks-dont-climb 62
life-jerks-dont-climb 189
thinking-airport-tells 94
thinking-confusion-helps-memory k4
thinking-eyes-dont-tell 138
thinking-random-end-cooperation k3
thinking-the-blame-trap k3
thinking-airport-tells 64'''.splitlines()
KEPT=json.load(open('../oggi/scelte.json'))['loved'];MADE={'new-crisis':'language','new-cinema':'cinema','new-pop':'pop_culture'}   # no kept card has a drawing in these three
RING=dict(economics='#FFE600',science='#00E093')
sub=lambda i:MADE.get(i) or max((s for s in S if i.startswith(s+'-')),key=len)
R=[(sub(i),i,m) for i,m in (l.split() for l in W)]
assert not [i for _,i,_ in R if i not in KEPT and i not in MADE],'a card he did not keep'
assert [S.index(r[0]) for r in R]==sorted(S.index(r[0]) for r in R)
# the one that lands last stands at number 16: seen from there the belts gather from left to right
a=(next(n for n,r in enumerate(R) if r[1]=='philosophy-erase-the-dream')-16)%len(R);R=R[a:]+R[:a]
f=lambda i,m:f'../oggi/ring/{i}.webp' if m=='ring' else f'act/k_{i}/f{int(m[1:]):05d}.jpg' if m[0]=='k' else f'clips/h_{i}/f{int(m):05d}.jpg'
os.makedirs('a/x',exist_ok=True)
for n,(s,i,m) in enumerate(R):Image.open(f(i,m)).convert('RGB').resize((458,758) if m=='ring' else (366,606),Image.LANCZOS).save(f'a/x/w{n:02d}.jpg',quality=93)
json.dump([[f'w{n:02d}',RING[s] if m=='ring' else None,i] for n,(s,i,m) in enumerate(R)],open('wall.json','w'))
C=20;o=Image.new('RGB',(C*96,-(-len(R)//C)*164))
for n in range(len(R)):o.paste(Image.open(f'a/x/w{n:02d}.jpg').resize((92,152)),(n%C*96,n//C*164))
o.save('wall.jpg',quality=90);print(len(R),'cards,',len({r[1] for r in R}),'different,',len({r[0] for r in R}),'subjects; the landing card is number',next(n for n,r in enumerate(R) if r[1]=='philosophy-erase-the-dream'))
