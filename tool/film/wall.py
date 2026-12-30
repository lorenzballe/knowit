# the cards of the two belts: mostly the older ones he kept, about one of the new style a subject, each at the moment that is most drawing and fewest words
import json,os
from PIL import Image
S='economics sport nature science maths language technology space philosophy cinema psychology music weird_facts art pop_culture human_body medicine food history life thinking'.split()
W='''economics-home-or-office 56
economics-4 q
economics-urv 22
sport-ancient-2 72
sport-kanakuri 62
sport-bad-stats-2 q
sport-ancient-2 118
nature-glass-co2-savings 100
nature-lemmings 20
nature-longest-straw 120
nature-storms-8 q
science-rock-restoration 77
science-gravel-third-friction ring
science-knotted-molecule 60
science-cat 21
science-quasi-crystal-icosahedrons 110
maths-knot-tricolorability 84
maths-mercator-russia 56
maths-stack-the-books 98
maths-sandpile-any-size 115
maths-two-tiles-never 70
language-boa 21
new-crisis 215
new-crisis 110
technology-rotor-sail 112
technology-induction-magnetic-field 78
technology-micromouse-navigation-speed 121
technology-yellow-button-anomaly 121
space-gps-relativity-clocks 109
space-krikalev 20
space-gravity-delay k1
space-graphene-space-elevator 130
philosophy-zeno-4 342
philosophy-erase-the-dream 82
philosophy-newcomb-1 q
philosophy-zeno-4 300
cinema-notorious 12
new-cinema 110
new-cinema 250
psychology-e-on-forehead 84
psychology-the-open-door 120
psychology-midas-touch k3
psychology-status-leverage k1
psychology-spotlight k2
music-piano-1 160
music-koln 45
weird_facts-covered-ferris-wheel 80
weird_facts-air-holds-you-up 160
weird_facts-marble-football-fields k1
weird_facts-wojtek 45
art-turn-the-ambassadors 70
art-daguerre 112
new-pop 120
pop_culture-bandwagons-2 q
pop_culture-spaghetti 76
new-pop 260
human_body-dream-switch 90
human_body-knuckles 24
human_body-radiation-breaks-dna 124
human_body-dream-switch 130
medicine-eclipse-blind-spot 70
medicine-headline-18-percent 60
medicine-risk-explained-1 q
medicine-eclipse-blind-spot 110
food-cut-the-farmland 78
food-shark-fin-soup 100
food-dom-perignon 20
food-cut-the-farmland 113
history-caesar-cipher-wheel 90
history-yamaguchi 20
life-jerks-dont-climb 62
life-tail-end 21
thinking-airport-tells 94
thinking-b1 q
thinking-eyes-dont-tell 138
thinking-chandeliers 26'''.splitlines()
NEW={l.strip() for l in open('../idee/c/nuove21.txt')};KEPT=set(json.load(open('../D/kept.json')))|NEW
MADE={'new-crisis':'language','new-cinema':'cinema','new-pop':'pop_culture'};RING=dict(economics='#FFE600',science='#00E093')
sub=lambda i:MADE.get(i) or max((s for s in S if i.startswith(s+'-')),key=len)
R=[(sub(i),i,m) for i,m in (l.split() for l in W)]
print(len(R),'cards,',len({r[1] for r in R}),'different,',sum(i in NEW for _,i,_ in R),'of the new style');assert not [i for _,i,_ in R if i not in KEPT and i not in MADE],[i for _,i,_ in R if i not in KEPT and i not in MADE]
assert [S.index(r[0]) for r in R]==sorted(S.index(r[0]) for r in R)
for a in range(len(R)):assert R[a][1]!=(R[a+2][1] if a+2<len(R) else 0),('too near',R[a])   # the same card twice, side by side in one belt
f=lambda i,m:f'../oggi/ring/{i}.webp' if m=='ring' else f'a/q/{i}.jpg' if m=='q' else f'act/k_{i}/f{int(m[1:]):05d}.jpg' if m[0]=='k' else f'clips/h_{i}/f{int(m):05d}.jpg'
os.makedirs('a/xd',exist_ok=True)
for n,(s,i,m) in enumerate(R):Image.open(f(i,m)).convert('RGB').resize((458,758) if m=='ring' else (366,606),Image.LANCZOS).save(f'a/xd/w{n:02d}.jpg',quality=93)
json.dump([[f'w{n:02d}',RING[s] if m=='ring' else None] for n,(s,i,m) in enumerate(R)],open('wall.json','w'))
C=20;o=Image.new('RGB',(C*116,-(-len(R)//C)*192))
for n in range(len(R)):o.paste(Image.open(f'a/xd/w{n:02d}.jpg').resize((112,186)),(n%C*116,n//C*192))
o.save('wall.jpg',quality=90)
