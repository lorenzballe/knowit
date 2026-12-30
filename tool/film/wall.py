# the cards of the two belts, only among the ones the owner kept on 28 December (../oggi/scelte.json: "loved", kept with their drawing), each at the moment
# that is most drawing and fewest words, in the order of the colour wheel; two hard cards as the app draws them, dark with their ring.
# leaves a/x/ and wall.json, which belts.js reads
import json,os
from PIL import Image
S='economics sport nature science maths language technology space philosophy cinema psychology music weird_facts art pop_culture human_body medicine food history life thinking'.split()
# card, and its moment: a number is a frame of its film (clips/h_<card>/), k and a digit one of its stills (act/k_<card>/), ring the app's own picture of a hard card, q the question alone as the app sets it (a/q/)
W='''economics-urv 22
economics-home-or-office 62
economics-4 q
economics-urv 70
sport-ancient-2 72
sport-kanakuri 40
sport-bad-stats-2 q
sport-ancient-2 118
nature-lemmings 20
nature-lemmings 40
nature-lemmings 62
nature-storms-8 q
science-cat 21
science-rock-restoration 77
science-gravel-third-friction ring
science-cat 70
maths-knot-tricolorability 84
maths-hilbert 14
maths-dots 0
maths-stack-the-books 98
maths-sandpile-any-size 115
language-boa 21
new-crisis 215
language-boa 74
technology-otis 24
technology-rotor-sail 112
technology-induction-magnetic-field 78
technology-otis 70
space-krikalev 20
space-gps-relativity-clocks 109
space-gravity-delay k1
space-krikalev 68
philosophy-erase-the-dream 82
philosophy-newcomb-1 q
philosophy-diogenes 40
philosophy-zeno-4 342
cinema-notorious 12
new-cinema 150
cinema-notorious 150
psychology-rope 26
psychology-e-on-forehead 84
psychology-the-open-door 120
psychology-rope 72
psychology-midas-touch k3
music-piano-1 160
music-koln 45
music-piano-1 300
weird_facts-wojtek 45
weird_facts-air-holds-you-up 160
weird_facts-air-holds-you-up 62
art-daguerre 44
art-turn-the-ambassadors 70
art-daguerre 112
art-turn-the-ambassadors 128
pop_culture-spaghetti 20
pop_culture-bandwagons-2 q
new-pop 120
pop_culture-spaghetti 76
human_body-knuckles 24
human_body-radiation-breaks-dna 124
human_body-knuckles 80
medicine-headline-18-percent 60
medicine-forssmann 40
medicine-risk-explained-1 q
medicine-headline-18-percent 150
food-dom-perignon 20
food-cut-the-farmland 78
food-dom-perignon 60
food-cut-the-farmland 113
history-yamaguchi 20
history-caesar-cipher-wheel 90
history-yamaguchi 78
history-caesar-cipher-wheel 128
life-tail-end 21
life-jerks-dont-climb 62
life-tail-end 86
thinking-chandeliers 26
thinking-b1 q
thinking-airport-tells 94
thinking-eyes-dont-tell 138'''.splitlines()
KEPT=json.load(open('../oggi/scelte.json'))['loved']+json.load(open('../oggi/scelte.json'))['kept_questions']+[l.strip() for l in open('../idee/c/nuove21.txt')]
MADE={'new-crisis':'language','new-cinema':'cinema','new-pop':'pop_culture'}   # drawn for the film, among the 74 he passed on 29 December
RING=dict(economics='#FFE600',science='#00E093')
sub=lambda i:MADE.get(i) or max((s for s in S if i.startswith(s+'-')),key=len)
R=[(sub(i),i,m) for i,m in (l.split() for l in W)]
assert not [i for _,i,_ in R if i not in KEPT and i not in MADE],'a card he did not keep'
assert [S.index(r[0]) for r in R]==sorted(S.index(r[0]) for r in R)
# the one that steps out stands at number 33: the lower belt has it in the middle when the belts part
a=(next(n for n,r in enumerate(R) if r[1]=='maths-dots')-33)%len(R);R=R[a:]+R[:a]
f=lambda i,m:f'../oggi/ring/{i}.webp' if m=='ring' else f'a/q/{i}.jpg' if m=='q' else f'act/k_{i}/f{int(m[1:]):05d}.jpg' if m[0]=='k' else f'clips/h_{i}/f{int(m):05d}.jpg'
os.makedirs('a/x',exist_ok=True)
for n,(s,i,m) in enumerate(R):Image.open(f(i,m)).convert('RGB').resize((458,758) if m=='ring' else (366,606),Image.LANCZOS).save(f'a/x/w{n:02d}.jpg',quality=93)
json.dump([[f'w{n:02d}',RING[s] if m=='ring' else None,i] for n,(s,i,m) in enumerate(R)],open('wall.json','w'))
C=20;o=Image.new('RGB',(C*96,-(-len(R)//C)*164))
for n in range(len(R)):o.paste(Image.open(f'a/x/w{n:02d}.jpg').resize((92,152)),(n%C*96,n//C*164))
o.save('wall.jpg',quality=90);print(len(R),'cards,',len({r[1] for r in R}),'different,',len({r[0] for r in R}),'subjects; the card that steps out is number',next(n for n,r in enumerate(R) if r[1]=='maths-dots'))
