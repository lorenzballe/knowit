# The film's score: written here, note by note, on the picture's own 120 BPM.
import numpy as np, subprocess, sys
from scipy.signal import butter,sosfilt,fftconvolve
SR=48000;D=86 if sys.argv[2]=='A' else 55;N=SR*D;rng=np.random.default_rng(7);SFX=sys.argv[1];VAR=sys.argv[2]
def bus():return np.zeros((N+SR*8,2))
dry,wet,bassb,drum,fx=bus(),bus(),bus(),bus(),bus()
f=lambda m:440*2**((m-69)/12)
def lp(x,c,o=2):return sosfilt(butter(o,min(c,SR*.45),fs=SR,output='sos'),x,axis=0)
def hp(x,c,o=2):return sosfilt(butter(o,c,'high',fs=SR,output='sos'),x,axis=0)
def put(b,x,t,g=1,pan=0):
    i=int(t*SR); x=x if x.ndim==2 else np.stack([x*np.cos((pan+1)*np.pi/4),x*np.sin((pan+1)*np.pi/4)],1)*1.2
    n=min(len(x),len(b)-i); b[i:i+n]+=x[:n]*g
def T(d):return np.arange(int(d*SR))/SR
def env(n,a,r):
    e=np.ones(n);A=int(a*SR);R=int(r*SR);e[:A]=np.linspace(0,1,A);e[-R:]*=np.linspace(1,0,R)**2;return e
def saw(fr,t,ph):return 2*((fr*t+ph)%1)-1
def pad(notes,d,cut):
    t=T(d+.6);o=np.zeros((len(t),2))
    for m in notes:
        for k,dt in enumerate([-.09,-.04,0,.05,.1]):
            s=saw(f(m+dt),t,rng.random());p=(k-2)/2.6;o+=np.stack([s*(1-p)/2,s*(1+p)/2],1)
    return lp(lp(o,cut),cut*1.6)*env(len(t),.05,.55)[:,None]/(len(notes)*2.4)
def pluck(m,d=.7,br=2.2):
    t=T(d);w=2*np.pi*f(m);return np.sin(w*t+br*np.exp(-t*14)*np.sin(2*w*t))*np.exp(-t*6.5)*np.minimum(1,t*600)*.5
def bell(m,d=2.2):
    t=T(d);w=2*np.pi*f(m);return (np.sin(w*t+1.2*np.exp(-t*4)*np.sin(3.5*w*t))*np.exp(-t*2.4))*np.minimum(1,t*400)*.4
def bass(m,d):
    t=T(d);w=f(m);x=.8*np.sin(2*np.pi*w*t)+.35*lp(saw(w,t,0),520);return x*env(len(t),.006,.07)
def kick():
    t=T(.42);return np.sin(2*np.pi*(48*t+ 5.2*(1-np.exp(-t*34))))*np.exp(-t*8.5)+.25*np.exp(-t*400)
def clap():
    t=T(.3);n=hp(rng.standard_normal(len(t)),1100);return lp(n,7500)*(np.exp(-t*20)+.6*(np.exp(-((t-.012)*300)**2)))*.32
def hat(d=.05):
    t=T(.2);return hp(rng.standard_normal(len(t)),7500)*np.exp(-t/d*2)*.2
def riser(d):
    t=T(d);x=rng.standard_normal((len(t),2));o=np.zeros_like(x);B=16
    for i in range(B):
        a,b=i*len(t)//B,(i+1)*len(t)//B;seg=x[max(0,a-2000):b];o[a:b]=hp(lp(seg,500*(16**((i+1)/B))),200)[-(b-a):]
    return o*((t/d)**2.4)[:,None]*.3
K,C=kick(),clap()
CH=[[62,66,69,73],[61,64,69,73],[59,62,66,69],[55,62,66,71]];BS=[38,33,35,31]   # Dmaj7  A/C#  Bm7  G
BM=[[59,62,66,69],[55,59,62,66]];side=np.ones(N+SR*8)
def k(t,g=1):
    put(drum,K,t,.85*g);i=int(t*SR);n=int(.3*SR);side[i:i+n]=np.minimum(side[i:i+n],1-.62*g*np.exp(-np.arange(n)/SR*11))
def groove(a,b,lv,cut0,cut1,arp=True,four=True):
    lv*=1.3
    n=int(round((b-a)*2))
    for i in range(n):
        t=a+i*.5;c=(i//4)%4
        if i%4==0:put(wet,pad(CH[c],min(2,b-t),cut0+(cut1-cut0)*i/n),t,.40*lv)
        if four or i%2==0:k(t)
        if i%2:put(drum,C,t,.8*lv)
        for j in range(4):
            put(drum,hat(.09 if j==2 else .035),t+j*.125,(.75 if j==2 else .35)*lv,.25*(-1)**j)
            if j in(0,2,3):put(bassb,bass(BS[c],.2 if j else .11),t+j*.125,.42*(1 if j else .6))
            if arp:
                q=CH[c];m=q[[0,2,1,3,2,0,3,1][(i*4+j)%8]]+12;put(wet,pluck(m,.6,1.4+1.4*i/n),t+j*.125,.17*lv,.5*(-1)**(i+j))
PEN=[74,76,78,81,83,86,88,90]
# one piece from the first second to the last: the same four chords and the same tune all the way,
# and a table that says how much of each part is heard. 17 s, the name, is where the first chord falls.
def at(tab,t):
    x=[p for p,_ in tab];y=[v for _,v in tab];return float(np.interp(t,x,y))
OP=dict(
 pad =[(0,.55),(3,.6),(3.5,.75),(8,.8),(15,.8),(17,.95),(31,.95)],
 cut =[(0,700),(3.4,1100),(3.5,1900),(7,3000),(8,1100),(12,1000),(16.9,2800),(17,3000),(19.5,3600),(31,4600)],
 bass=[(0,.35),(3.4,.35),(3.5,.85),(7,.85),(8,.4),(12.4,.4),(15.5,.6),(17,1),(31.4,1.05)],
 kick=[(0,0),(.9,0),(1,.5),(3.4,.5),(3.5,.85),(7.4,.85),(8,.42),(15.4,.42),(15.5,.6),(16.4,.7),(17,1),(31.4,1.05)],
 clap=[(0,0),(3.4,0),(3.5,.55),(7.4,.6),(7.9,0),(15.4,0),(17,.8),(31.4,.9)],
 hat =[(0,.12),(3.4,.25),(3.5,.7),(7.4,.7),(8,.16),(12.4,.22),(16.9,.75),(17,.85),(31.4,1.05)],
 arp =[(0,0),(1.5,.5),(3.4,.7),(3.5,.8),(7.4,.9),(8,.35),(12.4,.4),(16.9,1),(17,.75),(31.4,.8)],
 tune=[(0,0),(2.9,0),(3,.55),(7.4,.6),(8,.5),(15.4,.55),(15.5,.4),(17,1),(26,1.1),(31.4,1.1)])
MID=dict(
 pad =[(31.6,.85),(41,1),(44.9,1.1),(47,.9),(52.7,1.05),(55,.9),(69,1),(72.6,1.1),(76.9,1),(78.9,1.05)],
 cut =[(31.6,1000),(36,1400),(41,1200),(44.85,4200),(45,2600),(47.5,1100),(52.6,1500),(52.8,2600),(55,1600),(62,2200),(69,3000),(72.6,3800),(73,1700),(76.9,1400),(78.95,5000)],
 bass=[(31.6,.3),(36.4,.35),(36.6,.6),(41,.5),(44.9,.6),(45,.95),(47,.55),(49.6,.35),(52.7,.4),(52.8,.8),(55,.75),(62,.9),(72.6,1),(73,.4),(76.9,.45),(78.9,.6)],
 kick=[(31.6,0),(37.9,0),(38,.35),(40.4,.35),(40.8,0),(44.9,0),(45,.75),(46.9,.6),(47,.25),(49.4,.3),(49.6,0),(54.9,0),(55,.5),(58.4,.55),(58.5,.7),(65.5,.85),(72.4,.95),(72.6,0),(78.9,0)],
 clap=[(31.6,0),(61.9,0),(62,.4),(65.5,.55),(72.4,.7),(72.6,0),(78.9,0)],
 hat =[(31.6,.04),(38,.1),(40.5,.2),(45,.4),(47,.12),(54.9,.1),(55,.3),(62,.5),(72.4,.85),(72.6,.05),(76.9,.1),(78.9,.8)],
 arp =[(31.6,.35),(36.5,.45),(41,.3),(44.9,1),(45,.7),(47,.35),(52.7,.4),(55,.55),(62,.7),(72.4,.95),(73,.5),(76.9,.6),(78.9,1.1)],
 tune=[(31.6,.8),(36.5,.8),(38,.5),(41,.6),(45,1.1),(47,.7),(49.6,.8),(55,.75),(62,.9),(72.4,1),(73,1.05),(78.9,.95)]) if VAR=='A' else dict(
 pad =[(31.6,.95),(36,.9),(41,1.1),(44,1),(47,1),(48.9,1.05)],
 cut =[(31.6,900),(35.5,1600),(36,1100),(41,2600),(44,1500),(47,1200),(48.95,5000)],
 bass=[(31.6,.3),(35.9,.4),(36,.6),(40.8,.6),(41,.85),(44,.6),(44.5,.3),(48.9,.6)],
 kick=[(31.6,0),(35.9,0),(36,.4),(40.6,.45),(41,.6),(43.5,.4),(44,0),(48.9,0)],
 clap=[(31.6,0),(48.9,0)],
 hat =[(31.6,.03),(36,.15),(41,.3),(44,.05),(47,.2),(48.9,.8)],
 arp =[(31.6,.4),(35.5,.6),(36,.45),(41,.75),(44,.3),(47,.5),(48.9,1.1)],
 tune=[(31.6,.75),(36,.7),(41,1.05),(44,.7),(48.9,.9)])
HIT=D-(7 if VAR=='A' else 6);TAIL=dict(pad=[(0,1),(4,.9)],cut=[(0,4200),(5,2200)],bass=[(0,1),(4,.8)],kick=[(0,1),(3.9,1),(4.1,0)],clap=[(0,.75),(3.9,.75),(4,0)],hat=[(0,.85),(3.9,.8),(4,0)],arp=[(0,.7),(4,.35),(6,0)],tune=[(0,1.05),(4,.6),(6,0)])
LV={k_:OP[k_]+MID[k_]+[(HIT+x_,v_) for x_,v_ in TAIL[k_]] for k_ in OP}
MEL=[[81,78,76,78,74],[81,78,76,73,76],[78,76,74,76,71],[74,76,78,81,83]]
t=-1
while t<D:                                            # bars of two seconds: ... 15, 17, 19 ...
    n=int(round((t-17)/2));c=n%4;u=max(t,0)
    put(wet,pad(CH[c],min(t+2-u,D-u),at(LV['cut'],u+.02)),u,.42*at(LV['pad'],u+.02))
    for q,m in zip((0,.375,.75,1.25,1.5),MEL[c]):
        g=at(LV['tune'],t+q+.01)
        if t+q>=0 and g>.02:put(wet,pluck(m,.9,2.4),t+q,.4*g,.15);put(wet,bell(m+12,1.3),t+q,.15*g,-.2)
    for i in range(16):
        x=t+i*.125
        if x<0 or x>=D-1:continue
        L=lambda k_:at(LV[k_],x+.01)
        if i%4==0 and L('kick')>.02 and (L('kick')>.65 or i%8==0):k(x,L('kick'))
        if i%8==4 and L('clap')>.02:put(drum,C,x,.95*L('clap'))
        put(drum,hat(.09 if i%4==2 else .035),x,(.85 if i%4==2 else .4)*L('hat'),.25*(-1)**i)
        if L('bass')>.6 and i%4!=1 or i%8==0:put(bassb,bass(BS[c],.2 if i%4 else .11) if L('bass')>.6 else bass(BS[c],.9),x,.52*(1 if i%4 else .62)*L('bass'))
        g=L('arp')
        if g>.02:put(wet,pluck(CH[c][[0,2,1,3,2,0,3,1][i%8]]+12,.6,1.4+at(LV['cut'],x)/4000),x,.2*g,.5*(-1)**i)
    t+=2
# breaths before the three places where it opens
for a,d in((2.4,1.1),(15.2,1.8))+(((42,3),(70.6,1.9),(77.1,1.9)) if VAR=='A' else ((39.4,1.6),(47.1,1.9))):put(fx,riser(d),a,.8)
for a in(3.5,17,26.5)+((45,55,65.5,79) if VAR=='A' else (41,49)):put(drum,C,a,.5);put(fx,hp(rng.standard_normal((SR*2,2)),5000)*np.exp(-T(2)*2.6)[:,None]*.16,a,1)
# the picture's own notes, always from the chord that is sounding
def note(t,i,g=.4,pan=0):c=CH[int(np.floor((t-17)/2))%4];put(wet,bell(c[i%4]+12*(1+i//4),1.6),t,g,pan)
for i,x in enumerate((1.75,2.375,2.875,3.25)):note(x,i+1,.35)
for i in range(20):note(15.65+i*.065,i%8,.16,(i/10-1)*.8)
note(17.3,7,.45)
for i in range(18):note(19.9+i*.36,2+i%6,.2,.4*(-1)**i)
for j in range(6):note(26.7+j*.07,j+2,.24,(j-2.5)*.3)
if VAR=='A':
    note(32.2,0,.4)
    for i in range(28):note(32.4+2.8*(i/28),(0,2,4,7,5,3,6,1)[i%8],.05+.006*i,np.sin(i*1.7)*.8)      # it grows
    note(36.55,1,.4);note(37.3,3,.25);note(39.8,6,.4)
    for i in range(5):note(38.7+i*.06,2+i,.22,(i-2)*.4)
    for i in range(34):note(41.6+3.3*(i/34),7-(i*3)%8,.05+.005*i,np.sin(i*2.1)*.9)                    # given back to the air
    note(47,3,.35);note(47.9,1,.45);note(49.75,4,.35);note(52.8,0,.5);note(53.1,5,.35)
    for k in range(5):                                                                                # each line, and what it grows
        a=55+k*3.5;note(a+.05,k%4,.35);[note(a+.4+j*.06,j+3,.22,(j-1)*.4) for j in range(3)]
        for i in range(12+2*k):note(a+.6+i*2/(12+2*k),(0,2,4,3,5,7,6,1)[i%8],.05+.004*i,np.sin(i*1.7)*.8)
    note(73.05,3,.45);note(74.6,6,.4)
else:
    for i in range(34):note(31.6+2.6*(i/34),(0,4,2,7,5,3,6,1)[i%8],.05+.004*i,np.sin(i*1.7)*.8)      # the face gathers
    note(32.1,1,.35);note(34,4,.3);note(36.1,2,.4);note(38.3,5,.4);note(41.05,7,.45)
    for i in range(26):note(42+2.4*(i/26),7-(i*3)%8,.08+.004*i,np.sin(i*2.1)*.9)                      # and goes
    note(44.5,3,.45);note(45.1,0,.4)
Z=HIT-2
for i in range(26):note(Z+.15+1.75*(i/26)**.8,i%8,.07+.008*i,np.sin(i)*.9)          # the dust gathers
for j in range(8):note(HIT+.02+j*.05,j%8,.26,(j/4-1)*.7)
note(HIT+1.7,5,.3);note(HIT+2.7,6,.35);note(HIT+4,7,.4)
# sounds on the things that move
def load(n):
    r=subprocess.run(['ffmpeg','-loglevel','error','-i',f'{SFX}/{n}.mp3','-f','f32le','-ac','2','-ar',str(SR),'-'],capture_output=True);x=np.frombuffer(r.stdout,np.float32).reshape(-1,2).astype(float);x=x/max(1e-6,abs(x).max());i=np.argmax(abs(x).max(1)>.03);return x[i:]
S={n:load(n) for n in['whoosh','whoosh-short','pop','click','click-soft','key-press','impact-bass-1','impact-bass-2','sparkle']}
def s(n,t,g):put(fx,S[n],t,g)
for i in range(38):s('key-press',12.45+(i+1)*1.65/39,.15+.05*(i%3==0))
for x,g in((1.,.4),(3.5,.45),(17,.7),(26.5,.4),(HIT,.75))+(((36.6,.6),(45,.8),(47.9,.4),(52.8,.65),(55,.5),(73,.45)) if VAR=='A' else ((41,.7),(44.5,.45))):s('impact-bass-1',x,g)
for x,g in((15.5,.5),(19.4,.35),(26.45,.35),(31.4,.4),(Z,.45))+(((41.6,.4),(54.5,.35),(72.4,.4)) if VAR=='A' else ((36.2,.3),(38.4,.3),(41.9,.45))):s('whoosh',x,g)
for x in(1.7,2.33,2.83,3.2)+((36.2,38.1,40.5,58.3,61.8,65.3,68.8) if VAR=='A' else ()):s('whoosh-short',x,.22)
if VAR=='A':s('click',39.76,.5)
[s('sparkle',q,.13) for q in(16.6,17.5,18.3)];s('pop',HIT+2.65,.25);s('pop',9.75,.35)
# room, pump, mix
t=T(2.4);ir=rng.standard_normal((len(t),2))*np.exp(-t*2.8)[:,None];ir=hp(lp(ir,6500),260);ir/=np.sqrt((ir**2).sum(0))
rv=np.stack([fftconvolve(wet[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1)
m=hp((wet+.42*rv)*side[:,None],110)+bassb*side[:,None]*.9+drum+.16*np.stack([fftconvolve(drum[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1)*.4+fx*.7
g=np.ones(len(m));g[int((D-1.8)*SR):N]*=np.linspace(1,0,N-int((D-1.8)*SR))**1.5;m=(m*g[:,None])[:N]
m=np.tanh(m/np.percentile(abs(m),99.7)*.9)*.8
m.astype(np.float32).tofile(f'score_{VAR}.f32')
subprocess.run(f'ffmpeg -loglevel error -y -f f32le -ar 48000 -ac 2 -i score_{VAR}.f32 -af loudnorm=I=-15:TP=-1.2:LRA=14:linear=true -ar 48000 score_{VAR}.wav',shell=True,check=True)
rms=[20*np.log10(np.sqrt((m[i*SR:(i+1)*SR]**2).mean())+1e-9) for i in range(D)];print(' '.join(f'{r:.0f}' for r in rms))
