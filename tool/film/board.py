# Adelson's checkerboard, traced by hand: two tiles whose grey is the same number, one in the light, one in the shadow.
import numpy as np
from PIL import Image
W,H=1920,1080;S=2
def scene():
    w,h=W*S,H*S
    y,x=np.mgrid[0:h,0:w].astype(np.float32);u=(x+.5-w/2)/(h/2);v=-(y+.5-h/2)/(h/2)
    eye=np.array([0,-9.6,8.2]);tgt=np.array([.35,.15,.25]);f=tgt-eye;f/=np.linalg.norm(f);r=np.cross(f,[0,0,1]);r/=np.linalg.norm(r);up=np.cross(r,f);k=.268
    D=f+u[...,None]*r*k+v[...,None]*up*k;D/=np.linalg.norm(D,axis=-1,keepdims=True)
    return eye,D.astype(np.float32),r,up,f,k
eye,D,r,up,f,k=scene()
th=np.radians(33);R=np.array([[np.cos(th),np.sin(th)],[-np.sin(th),np.cos(th)]])
C=np.array([1.72,.92]);rad=.72;hc=1.75                         # the cylinder
def tile(P):q=P@R.T;return q[...,0],q[...,1]
t=-eye[2]/D[...,2];G=eye[:2]+t[...,None]*D[...,:2];a,b=tile(G)
n=5;inb=(np.abs(a)<n/2)&(np.abs(b)<n/2);i=np.floor(a+n/2).astype(int);j=np.floor(b+n/2).astype(int);light=((i+j)%2==0)
# soft shadow of the cylinder, light from the right and behind: distance of the point from the shadow's axis
L=np.array([-.93,-.37]);L/=np.linalg.norm(L);rel=G-C;al=rel@L;ac=np.abs(rel@np.array([-L[1],L[0]]));Ln=3.6
sm=lambda e0,e1,x:np.clip((x-e0)/(e1-e0),0,1)**2*(3-2*np.clip((x-e0)/(e1-e0),0,1))
sh=(1-sm(rad-.02,rad+.42,ac))*(1-sm(Ln-.6,Ln+.5,al))*sm(-.2,.3,al)
def show(f1): return np.clip(f1,0,1)
LT,DK=.80,.42;shade=1-.475*sh                                  # .80 x .525 = .42
val=np.where(light,LT,DK)*shade

Am=inb&(i==1)&(j==0);Bm=inb&(i==2)&(j==2);print('B shadow min',sh[Bm].min(),'mean',sh[Bm].mean());val[Am]=DK;val[Bm]=DK
# the board's own thickness, and the cylinder standing on it
o=eye;top=np.zeros(val.shape);alpha=inb.astype(float)
# sides of the slab
for ax,sg in((0,-1),(1,-1),(0,1),(1,1)):
    dd=D[...,:2]@R.T;oo=R@o[:2];tt=(sg*n/2-oo[ax])/dd[...,ax];z=o[2]+tt*D[...,2];q=oo[1-ax]+tt*dd[...,1-ax];m=(tt>0)&(np.abs(q)<n/2)&(z<0)&(z>-.28)&~inb&(np.sign(-dd[...,ax])==sg)
    val=np.where(m,.30 if ax==0 else .19,val);alpha=np.where(m,1,alpha)
dx=D[...,0];dy=D[...,1];ox=o[0]-C[0];oy=o[1]-C[1];A2=dx*dx+dy*dy;B2=ox*dx+oy*dy;C2=ox*ox+oy*oy-rad*rad;disc=B2*B2-A2*C2
tc=(-B2-np.sqrt(np.maximum(disc,0)))/A2;z=o[2]+tc*D[...,2];nx=(ox+tc*dx)/rad;ny=(oy+tc*dy)/rad;m=(disc>0)&(z>0)&(z<hc)
lam=np.clip(-(nx*L[0]+ny*L[1])*.9+.1*0,0,1);cyl=.17+.62*lam**.9+.05*np.clip(nx*L[0]+ny*L[1],0,1)
val=np.where(m,cyl,val);alpha=np.where(m,1,alpha)
tt=(hc-o[2])/D[...,2];P=o[:2]+tt[...,None]*D[...,:2]-C;m=((P**2).sum(-1)<rad*rad);val=np.where(m,.86,val);alpha=np.where(m,1,alpha)
dn=lambda x:x.reshape(H,S,W,S).mean((1,3));al=dn(alpha);v=dn(val*alpha)/np.maximum(al,1e-6)
g=np.round(v*255).clip(0,255).astype(np.uint8);im=np.dstack([g,g,g,np.round(al*255).astype(np.uint8)]);Image.fromarray(im).save('a/board.png')
# corners of the two tiles on the screen, and what is really there
def scr(p):
    q=np.append(R.T@np.array(p),0)-eye;zc=q@f;return [round(float(W/2+(q@r)/zc/k*H/2),2),round(float(H/2-(q@up)/zc/k*H/2),2)]
quad=lambda i,j:[scr((i-n/2,j-n/2)),scr((i+1-n/2,j-n/2)),scr((i+1-n/2,j+1-n/2)),scr((i-n/2,j+1-n/2))]
import json
qa,qb=quad(1,0),quad(2,2);print(json.dumps([qa,qb]))
for q in(qa,qb):
    x,y=[int(sum(p[c] for p in q)/4) for c in(0,1)];print('grey at',x,y,'=',im[y-8:y+9,x-8:x+9,0].min(),im[y-8:y+9,x-8:x+9,0].max())
bg=Image.new('RGBA',(W,H),(0,0,0,255));bg.alpha_composite(Image.fromarray(im));bg.convert('RGB').save('x.jpg',quality=92)
