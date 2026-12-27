# the owner's own picks, one still each, in the order of the colour wheel
import os,json,numpy as np
from PIL import Image
S='economics sport nature science maths language technology space philosophy cinema psychology music weird_facts art pop_culture human_body medicine food history life thinking'.split()
# too grim or too political for an advert
OUT='china-execution guayaquil dresden nazi crimea greenland congo-miner disarm russia-warhead towers xm42 not-a-flame alcohol deadliest codeine bones-in-orbit dupont quit-smoking hidden-shark deodorant airport arlington kgb dark-web cage seven-percent conflict-two gentle-slope lucky-trap knot-theory mersenne storm-jar blame rotten lituya cinema-cgi egg-breaks second-knock confidence-trap music-piano art-florence radiation-cancer lead-crime'+' 48-hour cold-laminar globe-inertia apparent-dip wave-base mercator collatz upside-down graphene-bionic google swaying weak-weld brenner rich-get sky-airspace yellow-button smart-road deep-alpine centrifugal backlash diagonal'
OUT=OUT.split()
I=[i for i in os.listdir('act') if not any(o in i for o in OUT)]
R=[]
for i in I:
    b=None
    for f in sorted(os.listdir('act/'+i))[2:]:
        if not f.endswith('jpg'):continue
        im=Image.open(f'act/{i}/{f}').convert('RGB');a=np.asarray(im.convert('L'),float)[110:360];e=abs(np.diff(a)).mean()+abs(np.diff(a,axis=0)).mean()
        if b is None or e>b[0]:b=(e,im)
    R.append((i,b[1]))
for n in 'art cinema music huh pop'.split():
    d=f'clips/s_new-{n}';F=len(os.listdir(d))-1
    for q in(.42,.6) if n!='huh' else (.5,.72):
        R.append(({'pop':'pop_culture','huh':'language'}.get(n,n)+'-new',Image.open(f'{d}/f{int(F*q):05d}.jpg').convert('RGB')))
for i,q in(('sport-ancient-2',.3),):
    F=len(os.listdir('clips/s_'+i))-1;R.append((i,Image.open(f'clips/s_{i}/f{int(F*q):05d}.jpg').convert('RGB')))
k=lambda i:max((len(s),n) for n,s in enumerate(S) if i.startswith(s+'-'))[1]
R.sort(key=lambda r:k(r[0]));os.makedirs('a/x',exist_ok=True)
for f in os.listdir('a/x'):os.remove('a/x/'+f)
for n,(i,im) in enumerate(R):im.resize((366,606),Image.LANCZOS).save(f'a/x/{n:03d}.jpg',quality=92)
from collections import Counter;print(len(R),Counter(S[k(i)] for i,_ in R))
json.dump([S[k(i)] for i,_ in R],open('wall.json','w'))
C=14;o=Image.new('RGB',(C*112,-(-len(R)//C)*185))
rows=-(-len(R)//C)
for n,(i,im) in enumerate(R):o.paste(im.resize((108,179)),(n//rows*112,n%rows*185))
o.save('wall.jpg',quality=88)
