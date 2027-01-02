# the same film of the same cat, with another coat: what is orange loses its colour; the eyes, the whites and the grass keep theirs
import numpy as np,sys
from PIL import Image,ImageFilter
from multiprocessing import Pool
EYES=((.313,.475),(.668,.475))                       # about where the eyes are, in parts of the picture: the film is already cut around the face
# where they are exactly: the middle of the dark of the pupil
def eyes(i):
    a=np.asarray(Image.open(f'r/cat/{i:03d}.jpg').convert('L')).astype(np.float32);H,W=a.shape;o=[]
    for ex,ey in EYES:
        x,y=int(ex*W),int(ey*H);R=int(.085*W);q=a[y-R:y+R,x-R:x+R];t=np.sort(q.ravel())[int(q.size*.10)];v,u=np.nonzero(q<=t);o+=[x-R+np.median(u),y-R+np.median(v)]
    return o
def one(z):
    i,E=z
    im=Image.open(f'r/cat/{i:03d}.jpg').convert('RGB');W,H=im.size;a=np.asarray(im).astype(np.float32)/255;r,g,b=a[...,0],a[...,1],a[...,2];mx,mn=a.max(-1),a.min(-1);d=mx-mn+1e-6;s=d/(mx+1e-6)
    h=np.where(mx==r,((g-b)/d)%6,np.where(mx==g,(b-r)/d+2,(r-g)/d+4))*60
    m=np.clip((70-h)/16,0,1);m=np.where(h>330,np.clip((h-330)/10,0,1),m)
    m=np.asarray(Image.fromarray((m*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.6))).astype(np.float32)/255
    yy,xx=np.mgrid[0:H,0:W]
    for ex,ey in((E[0],E[1]),(E[2],E[3])):q=np.hypot(xx-ex,(yy-ey)*1.12);m*=np.clip((q-.062*W)/(.014*W),0,1)
    # the paler it is the less it is touched: the white of the muzzle stays warm white
    y=.34*r+.50*g+.16*b;dark=np.clip(s*2.4,0,1);v=y*(1-.36*dark);tone=np.stack([v*.97,v*1.0,v*1.06],-1)
    o=a*(1-m[...,None])+tone*m[...,None];Image.fromarray((np.clip(o,0,1)*255).astype(np.uint8)).save(f'cat2/{i:03d}.jpg',quality=92)
if __name__=='__main__':
    L=[int(x) for x in sys.argv[1:]] or range(1,151)
    with Pool(4) as p:
        e=np.array(p.map(eyes,range(1,151),chunksize=8));k=np.ones(7)/7;e=np.stack([np.convolve(np.pad(c,3,'edge'),k,'valid') for c in e.T],1);print(e[[0,40,80,120,149]].round(0).tolist());p.map(one,[(i,e[i-1]) for i in L],chunksize=4)
