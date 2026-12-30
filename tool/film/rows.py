# the rows of Explore joined to their full length, and the page they stand on, from the app's own photographs (MODE=rows):
# python rows.py <folder with rows-N.png and rows.json>, in the working folder  ->  a/pg/explore_E.jpg, a/pg/all_E.jpg, a/pg/row_<n>.jpg and rows.js, which says where every tile is
from PIL import Image
import numpy as np,json,sys
IN=sys.argv[1]+'/';R=2
N=json.load(open(IN+'rows.json'));K=len(N);ims=[Image.open(IN+f'rows-{k}.png').convert('RGB') for k in range(K)]
def strip(r):
    x,y,w,h,_,_=N[0][r];W=round((max(n[r][4] for n in N)+440)*R);H=round(h*R);o=Image.new('RGB',(W,H))
    for k in range(K-1,-1,-1):n=N[k][r];o.paste(ims[k].crop((0,round(n[1]*R),880,round(n[1]*R)+H)),(round(n[4]*R),0))
    return y,h,o
def runs(on,least):
    x=np.flatnonzero(np.diff(np.r_[0,on.astype(int),0]));return [(int(p),int(q)) for p,q in zip(x[::2],x[1::2]) if q-p>least]
out=[]
def add(name,y,o,tiles,period,rad):          # tiles: [left, width] in points of the strip. the strip is saved as it is
    o.save(f'a/pg/row_{name}.jpg',quality=93,subsampling=0);out.append(dict(n=name,y=round(y,2),h=o.height/R,W=o.width/R,t=tiles,p=period,r=rad));print(name,round(y,1),o.size,len(tiles),period,tiles[:3])
y,h,o=strip(1);n=(o.width//R-40+12)//312;add('paths',y,o,[[20+312*i,300] for i in range(n)],312*n,24)
y,h,o=strip(2);a=np.asarray(o.convert('L')).astype(int)
# a cell of the top ten is a number and the card that covers its end. the cards are the runs of light along their upper half
c=runs((a[20:260]>24).sum(0)>60,200)[:9];L=[19]+[round(q/R+3,1) for _,q in c];print([(p/2,q/2) for p,q in c])
add('ten',y,o,[[L[i],round(c[i][1]/R+.5-L[i],1)] for i in range(9)],round(L[9]-L[0],1),0)
y,h,o=strip(3);q=Image.new('RGB',(o.width-316*R,o.height));q.paste(o.crop((0,0,(20+316*4)*R,o.height)),(0,0));q.paste(o.crop(((20+316*5)*R,0,o.width,o.height)),((20+316*4)*R,0))   # without the coins: he does not like them
add('courses',y,q,[[20+316*i,304] for i in range(5)],316*5,24)
y,h,o=strip(4);a=o.crop((0,0,o.width,round(291*R)));b=o.crop((0,round(296*R),o.width,o.height))
add('books1',y,a,[[20+148*i,136] for i in range(22)],148*22,0);add('books2',y+296,b,[[20+148*i,136] for i in range(21)],148*21,0)
open('rows.js','w').write('/* the rows of Explore: where they stand on its page and where every tile of theirs is, in points. made by rows.py */\nconst ROWS='+json.dumps(out)+';\n')
p=ims[0];q=p.crop((0,0,880,7600));q.save('a/pg/explore_E.jpg',quality=93,subsampling=0)
# the same page for the floor of pages, which runs round and round: its end goes into the dark, so that no card is cut
q=p.crop((0,0,880,8000));f=Image.new('L',(1,8000),255);[f.putpixel((0,7999-i),int(255*min(1,i/260))) for i in range(260)];q=Image.composite(q,Image.new('RGB',q.size),f.resize(q.size));q.save('a/pg/all_E.jpg',quality=92,subsampling=0)
