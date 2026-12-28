# the owner's own picks (his numbers of 26 December, less what he put aside on this wall on the 27th), each at the moment that is most drawing and fewest words, in the order of the colour wheel;
# among them five hard cards as the app draws them, dark with their ring. leaves a/x/ and wall.json, which belts.js reads
import json,os
from PIL import Image
S='economics sport nature science maths language technology space philosophy cinema psychology music weird_facts art pop_culture human_body medicine food history life thinking'.split()
# card -> which of its stills in act/<card>/
PICK=dict(l.split() for l in '''economics-one-mine-share 1
economics-slot-payback 3
economics-resource-curse-flask 1
economics-hormuz-oil-cut 1
sport-ancient-2 3
nature-malaria-smell-trick 1
nature-longest-straw 1,2
science-branching-energy-slices 3
science-aseismic-fault-creep 1
science-glass-shatters-voice 2
science-adiabatic-compression 4
science-globe-spin-inertia 0
science-light-fields-in-phase 1
science-zero-g-smoke 1
maths-one-seventh-10adic 4
maths-windows-of-order 3
maths-odd-perfect-numbers 1
technology-fastest-not-shortest 1
technology-relay-maze-brain 1
technology-eshima-rigid-frame 1
technology-micromouse-navigation-speed 3
space-gravity-delay 1
space-gps-relativity-clocks 2
space-spin-magnetic-shield 1
space-corona-outshone 3
space-graphene-space-elevator 3
space-frozen-horizon-light 1
philosophy-zeno-4 5
psychology-who-holds-wheel 1
psychology-stroop-other-way 1
psychology-stranger-distance 1
psychology-seven-percent 1
psychology-the-lucky-trap 1
weird_facts-marble-football-fields 1
weird_facts-covered-ferris-wheel 1
weird_facts-air-holds-you-up 1
human_body-love-chemistry 1
human_body-dream-switch 2
human_body-radiation-breaks-dna 3
medicine-eclipse-blind-spot 1
medicine-heart-period-doubling 1
medicine-dose-makes-poison 1
food-estimated-weight-tolerance 1
food-shark-fin-soup 1
history-ashgabat-carrara-marble 1
history-franklin-cannon-shutters 1
history-ashgabat-star-symbol 3
life-fancy-car-crosswalk 4
life-jerks-dont-climb 1
thinking-random-end-cooperation 4
thinking-eyes-dont-tell 3
thinking-weight-of-disproof 1
thinking-one-word 3
thinking-effort-body-signs 2
thinking-the-blame-trap 1'''.splitlines())
# subject, film in clips/s_<card>/, frames: the cards drawn for the film, and two whose best moment is between two stills
CLIP=[('sport','sport-ancient-2',(78,)),('maths','maths-knot-tricolorability',(62,)),('language','new-crisis',(90,215)),('cinema','new-cinema',(150,230)),('music','new-music',(140,220)),('art','new-art',(150,250)),('pop_culture','new-pop',(120,215))]
# the hard ones, from the app's own pictures of them (web/cards/thumbs/large on the branch that made them)
HARD=['economics-slot-payback','maths-mersenne-glass-rack','cinema-cgi-7','medicine-heart-period-doubling','history-franklin-cannon-shutters']
RING=dict(economics='#FFE600',maths='#0FA06E',cinema='#8B5CFF',medicine='#FF3B30',history='#FFB400')
NO='48-hour cold-laminar globe-inertia apparent-dip wave-base mercator collatz upside-down graphene-bionic google swaying weak-weld brenner rich-get sky-airspace yellow-button smart-road deep-alpine centrifugal backlash diagonal hundred-billion trees-from-air half-mountain bones-in-orbit new-huh'.split()
assert not [i for i in [*PICK,*HARD,*(c[1] for c in CLIP)] if any(n in i for n in NO)]
sub=lambda i:max((s for s in S if i.startswith(s+'-')),key=len)
R=[(sub(i),i,f'act/{i}/f{int(n):05d}.jpg',None) for i,k in PICK.items() for n in k.split(',')]+[(s,i,f'clips/s_{i}/f{n:05d}.jpg',None) for s,i,N in CLIP for n in N]
R.sort(key=lambda r:S.index(r[0]))
for i in HARD:
    at=next(k for k,r in enumerate(R) if r[0]==sub(i));R.insert(at+1,(sub(i),i,f'../ring/web/cards/thumbs/large/{i}-ringed-back.webp',RING[sub(i)]))
os.makedirs('a/x',exist_ok=True)
for n,(s,i,p,c) in enumerate(R):Image.open(p).convert('RGB').resize((458,758) if c else (366,606),Image.LANCZOS).save(f'a/x/w{n:02d}.jpg',quality=93)
json.dump([[f'w{n:02d}',c,i] for n,(s,i,p,c) in enumerate(R)],open('wall.json','w'))
C=20;o=Image.new('RGB',(C*96,-(-len(R)//C)*164))
for n in range(len(R)):o.paste(Image.open(f'a/x/w{n:02d}.jpg').resize((92,152)),(n%C*96,n//C*164))
o.save('wall.jpg',quality=90);print(len(R),'cards,',len({r[0] for r in R}),'subjects; the smoke card is number',next(n for n,r in enumerate(R) if r[1]=='science-zero-g-smoke'))
