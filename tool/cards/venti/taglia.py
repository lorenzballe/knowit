# Free drawings (Openclipart, PhyloPic given with no condition, museums' open
# pictures) -> black outlines as path strings, a thousand tall, feet at 0,
# middle at 0, added to sagome.json beside this file:
#   python3 -I tool/cards/venti/taglia.py <todo.json> [again]
# todo.json: {"name": {"id": <Openclipart's number>} or {"file": "/path.png"}, with
# "mode" (scuro | alfa | pieno<n>), "box", "one", "flip", "split", "turd", "opt", "cx"}
import json,subprocess,sys,os,tempfile
import numpy as np, cv2, potrace
S=os.path.dirname(os.path.abspath(__file__))+'/'
GRANDI=os.environ.get('GRANDI') or os.path.join(tempfile.gettempdir(),'grandi'); os.makedirs(GRANDI,exist_ok=True)
def fetch(i):
    p=f'{GRANDI}/{i}.png'
    if not os.path.exists(p) or os.path.getsize(p)<2000:
        subprocess.run(['curl','-s','-L','-m','40','-A','Mozilla/5.0 (X11; Linux x86_64) picture-search/1.0','-o',p,f'https://openclipart.org/image/2000px/{i}'])
    im=cv2.imread(p,cv2.IMREAD_UNCHANGED); 
    if im is None: raise SystemExit(f'{i}: no picture')
    if im.ndim==2: im=cv2.cvtColor(im,cv2.COLOR_GRAY2BGRA)
    if im.shape[2]==3: im=np.dstack([im,np.full(im.shape[:2],255,np.uint8)])
    return im
def mask(im,mode):
    if im.ndim==2: im=cv2.cvtColor(im,cv2.COLOR_GRAY2BGRA)
    if im.shape[2]==3: im=np.dstack([im,np.full(im.shape[:2],255,np.uint8)])
    a=im[...,3].astype(np.float32)/255; rgb=im[...,:3].astype(np.float32)*a[...,None]+255*(1-a[...,None])
    if mode=='scuro': return (rgb.mean(2)<128).astype(np.uint8)
    if mode=='alfa': return (a>.5).astype(np.uint8)
    m=((255-rgb.min(2))>18).astype(np.uint8)               # 'pieno': whatever is not paper, its outline filled
    k=np.ones((5,5),np.uint8); m=cv2.morphologyEx(m,cv2.MORPH_CLOSE,k,iterations=int(mode[5:] or 2) if mode.startswith('pieno') else 2)
    cs,_=cv2.findContours(m,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); out=np.zeros_like(m); cv2.drawContours(out,cs,-1,1,-1); return out
def path(m,turd=20,al=1.0,opt=.6,h=1000,cx=None,H=900):
    ys,xs=np.where(m); m=m[ys.min():ys.max()+1,xs.min():xs.max()+1]; k=H/m.shape[0]
    if m.shape[1]*k>1500: k=1500/m.shape[1]
    f=cv2.resize(m.astype(np.float32),(max(1,round(m.shape[1]*k)),max(1,round(m.shape[0]*k))),interpolation=cv2.INTER_AREA if k<1 else cv2.INTER_CUBIC)
    f=cv2.GaussianBlur(f,(0,0),.9)>.5; f=np.pad(f,2); hh,ww=f.shape; s=h/(hh-4); mid=(ww/2 if cx is None else cx*(ww-4)+2)
    pl=potrace.Bitmap(~f).trace(turdsize=turd,alphamax=al,opttolerance=opt); X=lambda p:(f'{round((p.x-mid)*s)}',f'{round((p.y-(hh-2))*s)}'); d=''
    for c in pl:
        d+='M'+' '.join(X(c.start_point))
        for g in c.segments: d+=('L'+' '.join(X(g.c))+' '+' '.join(X(g.end_point))) if g.is_corner else 'C'+' '.join(' '.join(X(q)) for q in (g.c1,g.c2,g.end_point))
        d+='Z'
    return d,round((ww-4)*s)
if __name__=='__main__':
    out=json.load(open(S+'sagome.json')) if os.path.exists(S+'sagome.json') else {}
    todo=json.load(open(sys.argv[1]))
    for n,o in todo.items():
        if n in out and len(sys.argv)<3: continue
        im=fetch(o['id']) if 'id' in o else cv2.imread(o['file'],cv2.IMREAD_UNCHANGED); m=mask(im,o.get('mode','scuro')); h,w=m.shape
        if 'box' in o: x0,y0,x1,y1=o['box']; z=np.zeros_like(m); z[int(y0*h):int(y1*h),int(x0*w):int(x1*w)]=1; m=m*z
        if o.get('one'):                                 # only the largest piece
            nn,l,st,_=cv2.connectedComponentsWithStats(m,connectivity=8); m=(l==1+np.argmax(st[1:,4])).astype(np.uint8)
        if o.get('flip'): m=m[:,::-1]
        if 'split' in o:                                  # a sheet of people: each on their own
            nn,l,st,_=cv2.connectedComponentsWithStats(m,connectivity=8); big=[i for i in range(1,nn) if st[i,3]>o['split']*h]; big.sort(key=lambda i:(st[i,1]//int(.25*h),st[i,0]))
            for j,i in enumerate(big): d,ww=path((l==i).astype(np.uint8),H=420,opt=.8); out[f'{n}{j}']={'d':d,'w':ww}
            print(n,len(big)); continue
        d,ww=path(m,turd=o.get('turd',20),opt=o.get('opt',.6),cx=o.get('cx')); out[n]={'d':d,'w':ww}; print(n,ww,len(d))
    json.dump(out,open(S+'sagome.json','w'))
