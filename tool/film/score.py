# The film's score: written here, note by note, on the picture's own 120 BPM.
import numpy as np, subprocess, sys
from scipy.signal import butter,sosfilt,fftconvolve
SR=48000;D=67;N=SR*D;rng=np.random.default_rng(7);SFX=sys.argv[1]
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
def drone(m,a,b,g):
    t=T(b-a);put(bassb,(np.sin(2*np.pi*f(m)*t)+.4*np.sin(2*np.pi*f(m+12)*t)*(1+.3*np.sin(np.pi*t)))*env(len(t),.4,.5)*.2,a,g)
def hook(a,b,g=1,o=0):
    # the tune: the same five notes over four chords, so that it can be hummed
    MEL=[[81,78,76,78,74],[81,78,76,73,76],[78,76,74,76,71],[74,76,78,81,83]];n=0;t=a
    while t<b-.01:
        for q,m in zip((0,.375,.75,1.25,1.5),MEL[n%4]):
            if t+q<b:put(wet,pluck(m+o,.8,2.6),t+q,.42*g,.15);put(wet,bell(m+12+o,1.2),t+q,.16*g,-.2)
        t+=2;n+=1
def hit(t,b=26,n=(50,57,62,66,69,73),g=1.,cut=3600,d=1.8):
    k(t);put(drum,C,t,.7*g);put(bassb,bass(b+12 if b<30 else b,min(d,1.4)),t,.8*g);put(wet,pad(n,d,cut),t,.55*g)
def fall(t,n=20,dt=.018,g=.2,up=1):
    for i in range(n):put(wet,pluck(PEN[(i if up>0 else n-i)%8]+12*((i if up>0 else n-i)//8%2),.5),t+i*dt,g,(i/n*2-1)*.8*up)
# 0-8  a phone lights up, and an hour runs away
drone(35,0.1,7.4,.8);put(fx,riser(.95),.05,.5);k(1.,.8);put(wet,bell(78),1.,.4);put(wet,pad([47,59,62,66],2.4,900),1.,.5)
for i,t in enumerate((1.75,2.375,2.875,3.25)):k(t,.5);put(wet,pluck([74,76,78,81][i],.5,2.4),t,.4)
for i in range(4):put(drum,hat(.05),1.5+i*.5,.4,.3*(-1)**i)
hit(3.5,35,(59,62,66,71),.9,2200,2)
groove(3.5,6,.85,1500,3600);put(fx,riser(2.4),3.6,1.1)
for i in range(40):put(wet,pluck([59,62,64,66,69,71,74][i*3%7]+12,.3,2+i/20),3.6+2.4*(i/40)**.8,.12+.1*i/40,.8*np.sin(i))
hit(6.,31,(55,62,66,71,74),1.,3400,1.5);groove(6,7.4,.8,3000,1200)
for i in range(14):put(wet,pluck(88-i*2,.4),7.38+i*.04,.2,np.sin(i*2))
# 8-15.5  a question, a cursor, and nothing to say
put(wet,pad([47,59,62,66],2.2,650),8.1,.55);put(wet,bell(74),8.1,.35);put(wet,bell(71),8.6,.3)
for t in(9.4,):put(wet,pluck(83,.5,.8),t,.22);k(t,.25)
put(wet,pad([43,55,62,66],2.1,800),12.6,.5);put(wet,pad([45,57,61,64],1.4,1300),14.1,.55);put(fx,riser(2.1),13.8,1.1)
# 15.5-21.5  twenty cards open like a hand, and the name
hit(15.5,31,(43,55,62,66,71),.9,2600,1.2);fall(15.65,20,.07,.24);k(16.5,.7);put(fx,riser(1.4),15.55,.9)
hit(17,26,(50,57,62,66,69,73),1.,3800,2);put(wet,bell(86,3),17.3,.5);groove(17,21.5,1.,2600,4200);hook(17,21.5,.9)
# 21.5-26.5  five a day: five columns, five notes, every half second
groove(21.5,26.5,1.05,2400,4600,arp=False)
for i in range(8):
    for j in range(5):put(wet,bell(PEN[(i+j)%8]+(12 if i+j>7 else 0),1.1),22+i*.5+j*.045,.3,(j-2)*.35)
# 26.5-33  four verbs
groove(26.5,32.5,1.,2200,4600,arp=False)
for i,(t,b,n) in enumerate(((26.5,35,(59,62,66,71)),(28.125,31,(55,62,67,71)),(29.75,33,(57,61,64,69)),(31.375,38,(62,66,69,74)))):
    put(drum,C,t,.6);put(wet,pad(n,.8,4200),t,.7)
    for j in range(3):put(wet,bell(n[j]+12,1.4),t+.1+j*.125,.36,(j-1)*.4)
put(wet,bell(66),30.55,.4);put(wet,bell(65),30.6,.3)
for j in range(4):put(wet,bell(PEN[j*2]),32.2+j*.08,.42)
# 33-38  what it is for
hit(33,35,(59,62,66,71),1.,1200,1.2);put(fx,riser(.7),33,.6);put(wet,bell(83),33.75,.5)
hit(34.5,31,(55,62,67,71),1.,3000,1.2);k(35.,.7);k(35.5,.7);hit(36,33,(57,61,64,69,76),.9,3400,.5)
hit(36.6,26,(50,57,62,66,69,73),1.05,4600,1.4);fall(36.6,16,.03,.2);put(fx,riser(.9),37.1,1.)
for i in range(6):k(37.25+i*.125,.35+.08*i)
# 38-52  the ribbon, then everything at once
groove(38,46,1.05,2800,5200);hook(38,46,1.)
for i in range(20):put(wet,bell(PEN[[0,2,3,1,4,2,3,5,4,3,5,6,4,5,3,4,5,6,7,5][i]]),38.4+i*.37,.34,.4*(-1)**i)
hit(46,26,(50,57,62,66,69,73),1.1,5000,2);groove(46,51.5,1.2,5200,6000);hook(46,51.5,1.05);fall(48.3,32,.03,.15);hit(49.5,31,(55,62,67,71,74),1.,5000,1.8)
# 52-61  tomorrow: the opening again, in a brighter key
put(wet,pad([43,55,62,66,71],2.2,1200),52,.6);put(fx,riser(1.),52.45,.6);k(53.4,.9);put(wet,bell(78),53.4,.45);put(wet,bell(83),53.5,.35)
groove(53.5,57,.85,1800,3400)
for i,t in enumerate((54.5,55.25,56,56.625)):put(wet,bell([74,78,81,86][i]),t,.5);put(wet,pluck([74,78,81,86][i],.5,2.4),t,.4)
put(wet,pad([47,59,62,66],2.2,1100),57.4,.55)
for t in(57.95,58.3):put(wet,pluck(83,.5,.8),t,.3);k(t,.35)
put(wet,pad([43,55,62,66,71],1.7,1700),59.1,.6);put(wet,bell(81),59.1,.4);put(wet,bell(86),59.8,.35);put(fx,riser(1.6),59.4,1.)
# 61-67  the name
hit(61,26,(50,57,62,66,69,73),1.1,4200,2);fall(61.1,20,.05,.2);hook(61,65,.8);hit(63,31,(43,55,62,66,71),.8,2600,1.6)
for t in(61.5,62,62.5,63.5,64):k(t,.7);put(drum,C,t,.35)
hit(65,26,(50,57,62,66,69),.7,2000,2);put(wet,bell(90,3),65,.45)
# sounds on the things that move
def load(n):
    r=subprocess.run(['ffmpeg','-loglevel','error','-i',f'{SFX}/{n}.mp3','-f','f32le','-ac','2','-ar',str(SR),'-'],capture_output=True);x=np.frombuffer(r.stdout,np.float32).reshape(-1,2).astype(float);x=x/max(1e-6,abs(x).max());i=np.argmax(abs(x).max(1)>.03);return x[i:]
S={n:load(n) for n in['whoosh','whoosh-short','pop','click','click-soft','key-press','impact-bass-1','impact-bass-2','sparkle']}
def s(n,t,g):put(fx,S[n],t,g)
for i in range(38):s('key-press',12.45+(i+1)*1.65/39,.26+.1*(i%3==0))
for i in range(16):s('key-press',9.9+i*.75/16,.24)
for i in range(8):s('key-press',11.1+i*.036,.18)
s('impact-bass-1',1.,.5);s('impact-bass-2',3.5,.6);s('impact-bass-1',6.,.7);s('whoosh',15.5,.7);s('impact-bass-1',17,.9);s('sparkle',17.3,.3);s('impact-bass-2',33,.6);s('impact-bass-1',36.6,.8);s('impact-bass-1',38,.7);s('impact-bass-2',46,.9);s('whoosh',46.2,.5);s('impact-bass-2',61,.8);s('sparkle',61.9,.35);s('impact-bass-1',53.4,.6)
for t in(1.7,2.33,2.83,3.2,3.45,20.95,21.45,26.2,26.45,28.05,29.65,31.3,32.65,34.45,35.6,36.4,37.85,51.5,54.45,55.2,55.95,56.55,57.2,60.6):s('whoosh-short',t,.36)
for i in range(8):s('whoosh-short',21.93+i*.5,.16)
for i in range(22):s('click-soft',6.4+.05*i,.1+.12*(i%3==0))
for t in(28.8,29.05,29.35,30.3,57.95,58.3):s('click',t,.5)
s('pop',63.25,.4)
# room, pump, mix
t=T(2.4);ir=rng.standard_normal((len(t),2))*np.exp(-t*2.8)[:,None];ir=hp(lp(ir,6500),260);ir/=np.sqrt((ir**2).sum(0))
rv=np.stack([fftconvolve(wet[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1)
m=hp((wet+.42*rv)*side[:,None],110)+bassb*side[:,None]*.9+drum+.16*np.stack([fftconvolve(drum[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1)*.4+fx*.7
# true silence where the picture holds its breath
g=np.ones(len(m))
for a,b,l in[(7.86,8.06,0),(12.1,12.35,.05),(15.4,15.48,.1),(60.9,60.98,.1)]:g[int(a*SR):int(b*SR)]=l
g=np.convolve(g,np.ones(480)/480,'same');g[int(65.2*SR):N]*=np.linspace(1,0,N-int(65.2*SR))**1.5;m=(m*g[:,None])[:N]
m=np.tanh(m/np.percentile(abs(m),99.7)*.9)*.8
m.astype(np.float32).tofile('score.f32')
subprocess.run('ffmpeg -loglevel error -y -f f32le -ar 48000 -ac 2 -i score.f32 -af loudnorm=I=-15:TP=-1.2:LRA=14:linear=true -ar 48000 score.wav',shell=True,check=True)
rms=[20*np.log10(np.sqrt((m[i*SR:(i+1)*SR]**2).mean())+1e-9) for i in range(D)];print(' '.join(f'{r:.0f}' for r in rms))
