# the double row: the owner's picks, and among them the hard cards as the app draws them, dark with their ring
import json
from PIL import Image
T='../ring/web/cards/thumbs/';F=json.load(open(T+'list.json'));W=json.load(open('wall.json'))
H=[2,1,24,26,32,13,41,43,40,0,19,4]
S='economics sport nature science maths language technology space philosophy cinema psychology music weird_facts art pop_culture human_body medicine food history life thinking'.split()
C=dict(economics='#FFE600',science='#00E093',maths='#0FA06E',technology='#00A3FF',space='#5B84FF',cinema='#8B5CFF',medicine='#FF3B30',history='#FFB400',nature='#00D451')
seq=[(s,f'{i:03d}',None) for i,s in enumerate(W)]
used={}
for h in H:
    s=max((x for x in S if F[h].startswith(x+'-')),key=len);Image.open('../ring/web/cards/thumbs/large/'+F[h]).convert('RGB').resize((458,758),Image.LANCZOS).save(f'a/x/h{h:02d}.jpg',quality=93)
    at=[i for i,x in enumerate(seq) if x[0]==s and not x[2]];k=used.get(s,0);used[s]=k+1
    p=at[min(len(at)-1,1+k*3)] if at else next(i for i,x in enumerate(seq) if S.index(x[0])>S.index(s))
    seq.insert(p,(s,f'h{h:02d}',C[s]))
print(len(seq),[i for i,x in enumerate(seq) if x[2]]);json.dump([x[1:] for x in seq],open('double.json','w'))
