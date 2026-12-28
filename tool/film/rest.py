# the real things the part on the rest of the app is made of: pages, paths, books (python rest.py, in the working folder)
from PIL import Image,ImageStat
import json,os
F='';A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../')
SUB='economics sport nature science maths language technology space philosophy cinema psychology music weird_facts art pop_culture human_body medicine food history life'.split()
for i,s in enumerate(SUB):Image.open(F+f'pg/p-{s}.png').convert('RGB').save(F+f'a/pg/{i:02d}.jpg',quality=92,subsampling=0)
e=Image.open(F+'pg/explore.png').convert('RGB');w,h=e.size
e.save(F+'a/pg/all.jpg',quality=92,subsampling=0)
# the three tabs at the foot of the app, alone (440 points wide page, 2 pixels a point)
b=e.crop((0,h-150,w,h));px=b.load()
ys=[y for y in range(b.size[1]) if max(px[60,y])>14];y0,y1=ys[0],ys[-1]
xs=[x for x in range(w) if max(px[x,(y0+y1)//2])>14];x0,x1=xs[0],xs[-1]
print('tabs',x0,x1,y0,y1);b.crop((x0,y0,x1+1,y1+1)).save(F+'a/pg/tabs.png')
# the two real buttons of a book's page, only their icon and words
p=Image.open(F+'pg/book/1-pagina.png').convert('RGB')
def cut(y0,y1,x0,x1,n):
    c=p.crop((x0*3,y0*3,x1*3,y1*3));bg=c.getpixel((2,2));L=c.convert('L');q=L.load();W,H=c.size;b0=L.getpixel((2,2))
    on=[x for x in range(W) if any(abs(q[x,y]-b0)>24 for y in range(0,H,2))];c=c.crop((on[0]-6,0,on[-1]+7,H));c.save(F+f'a/pg/{n}.png');print(n,c.size,'#%02x%02x%02x'%bg)
cut(1056,1148,120,660,'read');cut(1180,1272,120,660,'listen')
# the hero: its scan leans by half a degree
c=Image.open(F+'bk/the-black-swan.orig.jpg').convert('RGB');c=c.resize((c.size[0]*2,c.size[1]*2),Image.LANCZOS).rotate(.585,Image.BICUBIC,fillcolor=(255,255,255))
c=c.crop((18,24,c.size[0]-18,c.size[1]-24)).resize((1000,1600),Image.LANCZOS);c.save(F+'a/bk/hero.jpg',quality=94,subsampling=0)
# the others: id, title on the spine, author on the spine
B='''humble-pi|Humble Pi|Matt Parker
thinking-in-bets|Thinking in Bets|Annie Duke
deep-work|Deep Work|Cal Newport
weapons-of-math-destruction|Weapons of Math Destruction|Cathy O’Neil
range|Range|David Epstein
silent-spring|Silent Spring|Rachel Carson
a-short-history-of-nearly-everything|A Short History of Nearly Everything|Bill Bryson
zero-to-one|Zero to One|Peter Thiel
the-structure-of-scientific-revolutions|The Structure of Scientific Revolutions|Thomas S. Kuhn
cosmos|Cosmos|Carl Sagan
sapiens|Sapiens|Yuval Noah Harari
thinking-fast-and-slow|Thinking, Fast and Slow|Daniel Kahneman
business-adventures|Business Adventures|John Brooks
factfulness|Factfulness|Hans Rosling
the-intelligent-investor|The Intelligent Investor|Benjamin Graham
because-internet|Because Internet|Gretchen McCulloch
the-disappearing-spoon|The Disappearing Spoon|Sam Kean
gut|Gut|Giulia Enders
influence|Influence|Robert B. Cialdini
this-is-your-brain-on-music|This Is Your Brain on Music|Daniel J. Levitin
the-psychology-of-money|The Psychology of Money|Morgan Housel
nudge|Nudge|Thaler, Sunstein
atomic-habits|Atomic Habits|James Clear
superforecasting|Superforecasting|Tetlock, Gardner'''.split('\n')
out=[]
for i,l in enumerate(B):
    d,t,a=l.split('|');f=F+f'bk/{d}.orig.jpg';g=A+f'web/cards/covers/{d}.jpg'
    if not os.path.exists(f) or Image.open(f).size[0]<Image.open(g).size[0]:f=g
    im=Image.open(f).convert('RGB');W,H=im.size
    m=round(W*.012);im=im.crop((m,round(H*.008),W-m,H-round(H*.008)));r=im.size[0]/im.size[1]
    im.resize((600,900),Image.LANCZOS).save(F+f'a/bk/{i:02d}.jpg',quality=93,subsampling=0)
    s=im.crop((0,0,max(2,round(im.size[0]*.05)),im.size[1]));k=[round(x) for x in ImageStat.Stat(s).median]
    lum=.2126*k[0]+.7152*k[1]+.0722*k[2];out.append([round(r,4),'#%02x%02x%02x'%tuple(k),'#111' if lum>120 else '#f2f1ec',t,a]);print(i,d,W,H,out[-1][:3])
P={p['id']:p for p in json.load(open(F+'pg/paths.json'))}
S='money numbers science talk culture critical people lead persuade fakes decisions focus'.split()
left='thinking cinema psychology music weird_facts art pop_culture human_body medicine food history'.split()
right='life economics sport nature science maths language technology space philosophy'.split()
O=left+['skill.'+s for s in S]+right;assert len(set(O))==33,len(set(O))
road=[[P[o]['name'],P[o]['colour'],sum(len(c['steps']) for c in P[o]['chapters'])] for o in O]
print(O.index('skill.critical'))
C=P['skill.critical'];ch=[[c['title'],[[s['title'],s['line'].replace(' · Free','')] for s in c['steps']]] for c in C['chapters']]
sw=json.load(open(A+'web/cards/summaries/the-black-swan.json'))
txt=[[q['title'],q['text']] for q in sw['parts']]
open(F+'rest_data.js','w').write('/* the paths and the books of the part on the rest of the app: made by rest.py from the app itself */\nconst ROADS='+json.dumps(road,ensure_ascii=False)+',CHAPTERS='+json.dumps(ch,ensure_ascii=False)+',BOOKS='+json.dumps(out,ensure_ascii=False)+',SWAN='+json.dumps(txt,ensure_ascii=False)+';\n')
print(json.dumps(ch,ensure_ascii=False)[:900])
