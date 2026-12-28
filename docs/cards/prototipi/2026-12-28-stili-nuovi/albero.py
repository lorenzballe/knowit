# A tree and its roots, grown (space colonisation), written as short integer lists. Units: the crown's radius is 125.
import numpy as np, json
rng=np.random.default_rng(23)
def grow(att, seeds, step, inf, kill, n_max, bias=(0,0)):
    P=[np.array(s[0],float) for s in seeds]; par=[s[1] for s in seeds]; att=att.copy()
    pos=np.array(P); near=np.full(len(att),1e9); who=np.zeros(len(att),int)
    d=np.linalg.norm(att[:,None]-pos[None],axis=2); who=d.argmin(1); near=d.min(1)
    while len(pos)<n_max and len(att):
        act=near<inf
        if not act.any(): break
        idx=np.unique(who[act]); new=[];pn=[]
        for i in idx:
            v=att[act&(who==i)]-pos[i]; v/=np.linalg.norm(v,axis=1)[:,None]+1e-9; u=v.sum(0)+np.array(bias); u+=rng.normal(0,.12,2); L=np.linalg.norm(u)
            if L<1e-6: continue
            q=pos[i]+u/L*step; new.append(q); pn.append(i)
        if not new: break
        new=np.array(new); base=len(pos); pos=np.vstack([pos,new]); par+=pn
        d=np.linalg.norm(att[:,None]-new[None],axis=2); m=d.min(1); w=d.argmin(1)+base; b=m<near; near[b]=m[b]; who[b]=w[b]
        keep=near>kill; att,near,who=att[keep],near[keep],who[keep]
    return pos,np.array(par)
def radii(par,tip,e,fix=0):
    n=len(par); r=np.zeros(n)
    for i in range(n-1,-1,-1):
        if r[i]==0: r[i]=tip**e
        if par[i]>=0: r[par[i]]+=r[i]
    return r**(1/e)
# crown: a broad oak; the leaves hang in clumps, so light comes through between them
def inside(x,y):
    return (((x)/122)**2+((y+150)/66)**2<1) or (((x+8)/86)**2+((y+176)/62)**2<1) or (((x-44)/62)**2+((y+178)/46)**2<1)
C=[]; tries=0
while len(C)<74 and tries<40000:
    tries+=1; x=rng.uniform(-124,124); y=rng.uniform(-240,-84)
    if not inside(x,y): continue
    if all(np.hypot(x-c[0],(y-c[1])*1.25)>17.5 for c in C): C.append((x,y,rng.uniform(10,17.5)))
A=[]
for (x,y,q) in C:
    for _ in range(int(q*q*.17)):
        a=rng.uniform(0,2*np.pi); d=q*np.sqrt(rng.uniform()); A.append((x+d*np.cos(a),y+d*.8*np.sin(a)))
A=np.array(A); trunk=[((0,0),-1)]+[((np.sin(i*.45)*2.2,-5.*i),i-1) for i in range(1,12)]
P,par=grow(A,trunk,3.4,60,4.6,4200,(0,-.12)); r=radii(par,.5,2.35); r=r/r[0]*11.5; r=np.clip(r,.42,None)
# roots: walked out from the trunk, wavering, shedding side roots, all of them in the top metre
R=125*3.8; Q=[(0.,2.)]; pq=[-1]; rq=[7.]; eq=[100]
def deep(x): return 63*(1-.52*min(1,abs(x)/R))
def walk(at,ang,w,L,lvl,s,e):
    i=at; x,y=Q[at]; step=4.4 if lvl==0 else 3.8; n=max(4,int(L/step)); w0=w; bend=0.; own=rng.uniform(.5,1.); own=1. if lvl==0 else own
    for j in range(n):
        t=j/n; bend=bend*.86+rng.normal(0,.05+.045*lvl); ang+=bend; ang-=ang*(.06 if lvl==0 else .025); D=deep(x)*own
        ang-=.2*max(0,(y-(D-16))/16); ang+=.16*max(0,(12-y)/12)
        ang=max(-1.2,min(1.5,ang)); x+=s*np.cos(ang)*step; y+=np.sin(ang)*step; y=max(3.4,y)
        if abs(x)>R: break
        ww=w0*(1-t)**(1.05 if lvl==0 else .85)+.34
        Q.append((x,y)); pq.append(i); rq.append(ww); eq.append(e); i=len(Q)-1
        if lvl<3 and j>2 and rng.uniform()<(.15,.115,.05)[lvl]:
            walk(i,ang+rng.choice([-1,1])*rng.uniform(.4,.95),ww*.6,rng.uniform(*((46,150),(24,70),(10,28))[lvl])*(1-.25*t),lvl+1,s if rng.uniform()<.93 else -s,int(e*rng.uniform(.8,1.03)))
for s in (-1,1):
    for ang,w,L,e in ((.06,4.6,R*1.2,103),(.2,4.2,R*1.06,95),(.38,3.7,R*.86,99),(.62,3.0,R*.55,88),(.98,2.4,R*.32,92),(1.3,1.9,R*.16,96)): walk(0,ang,w,L,0,s,e)
Q=np.array(Q); pq=np.array(pq); rq=np.array(rq)
r=np.clip(11.5*(r/r[0])**1.28,.4,None); r[:12]=np.linspace(11.8,9.4,12)
def ints(a,k): return [int(v) for v in np.round(np.asarray(a)*k)]
out={'bx':ints(P[:,0],10),'by':ints(P[:,1],10),'bp':[int(v) for v in par],'br':ints(r,10),'rx':ints(Q[:,0],10),'ry':ints(Q[:,1],10),'rp':[int(v) for v in pq],'rr':ints(rq,100),'re':[int(v) for v in eq],'c':[[int(round(v*10)) for v in c] for c in C]}
open('albero.js','w').write('window.TREE='+json.dumps(out,separators=(',',':'))+';')
print('rami',len(P),'radici',len(Q),'chioma',P[:,0].min(),P[:,0].max(),P[:,1].min(),'radici da',Q[:,0].min(),'a',Q[:,0].max(),'profonde',Q[:,1].max())
