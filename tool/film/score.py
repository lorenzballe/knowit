# The film's score: written here, note by note, on the picture's own 120 BPM.
import numpy as np, subprocess, sys
from scipy.signal import butter,sosfilt,fftconvolve
SR=48000;D=71;N=SR*D;rng=np.random.default_rng(7);SFX=sys.argv[1]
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
for t in(9.4,10.45,11.5):put(wet,pluck(83,.5,.8),t,.22);k(t,.25)
put(wet,pad([43,55,62,66],2.1,800),12.6,.5);put(wet,pad([45,57,61,64],1.4,1300),14.1,.55);put(fx,riser(2.1),13.8,1.1)
# 15.85-23.5  the line opens, every colour, and the name
hit(15.85,31,(43,55,62,66,71),.9,2600,1.2);fall(15.9,20,.026,.24);k(16.5,.7);k(16.75,.7);fall(16.95,20,.028,.24,-1);put(fx,riser(1.5),16.0,.9)
hit(17.5,26,(50,57,62,66,69,73),1.,3800,2);put(wet,bell(86,3),17.8,.5);groove(17.5,23.5,1.,2600,4200);hook(17.5,23.5,.9)
for i in range(5):put(wet,bell(PEN[i+1]),20.7+i*.08,.4,(i-2)*.35)
# 23.5-29.5  four verbs, four pages of colour
groove(23.5,29.5,1.05,2200,4600,arp=False)
for i,(t,b,n) in enumerate(((23.5,35,(59,62,66,71)),(25,31,(55,62,67,71)),(26.5,33,(57,61,64,69)),(28,38,(62,66,69,74)))):
    put(drum,C,t,.6);put(wet,pad(n,.8,4200),t,.7)
    for j in range(3):put(wet,bell(n[j]+12,1.4),t+.1+j*.125,.36,(j-1)*.4)
put(wet,bell(66),27.,.4);put(wet,bell(65),27.05,.3)
for j in range(4):put(wet,bell(PEN[j*2]),28.5+j*.08,.42)
# 29.5-35.5  what it is for
groove(29.5,30.1,.9,900,1800);k(30.125,1.);put(wet,pad([47,59,62,66],.9,900),30.1,.7)
hit(31,35,(59,62,66,71),1.,1200,1.2);put(fx,riser(.7),31,.6);put(wet,bell(83),31.7,.5)
hit(32.25,31,(55,62,67,71),1.,3000,1.2);k(33.,.7);hit(33.5,33,(57,61,64,69,76),.9,3400,.45)
hit(33.95,26,(50,57,62,66,69,73),1.05,4600,1.5);fall(33.95,16,.03,.2);put(fx,riser(.9),34.6,1.)
for i in range(6):k(34.75+i*.125,.35+.08*i)
# 35.5-54  everything
groove(35.5,43.5,1.05,2800,4600);groove(43.5,49.5,1.15,4200,6000);hook(35.5,43.5,.9);hook(43.5,49.5,1.,0)
cuts=[35.5+i for i in range(8)]+[43.5+i*.5 for i in range(12)]
for i,t in enumerate(cuts):put(wet,bell(PEN[[0,2,3,1,4,2,3,5,4,3,5,6,4,5,3,4,5,6,7,5][i]]),t,.45,.4*(-1)**i)
hit(49.5,26,(50,57,62,66,69,73),1.1,5000,2);groove(49.5,54,1.2,5200,6000);hook(49.5,54,1.05,0);fall(50.2,24,.09,.12)
# 54-60.75  the phone, three pages
groove(54,60.75,.9,2000,3400)
for i in range(3):put(drum,C,54+i*2.25,.5);[put(wet,bell(PEN[(2+i+j*2)%8]+12*((2+i+j*2)//8)),54.05+i*2.25+j*.09,.35) for j in range(3)]
# 60.75-71  the same question, answered; and the name
put(wet,pad([47,59,62,66],1.2,650),60.95,.55);put(wet,bell(74),60.95,.35);put(wet,pad([43,55,62,66,71],2.3,1500),61.9,.5);put(fx,riser(2.2),62.7,1.)
put(wet,bell(81),63.7,.45);put(wet,bell(86),63.85,.4);fall(64.4,20,.018,.2)
hit(65,26,(50,57,62,66,69,73),1.1,4200,2);fall(65.1,20,.05,.2);hook(65,69,.8);hit(67,31,(43,55,62,66,71),.8,2600,1.6)
for t in(65.5,66,66.5,67.5,68):k(t,.7);put(drum,C,t,.35)
hit(69,26,(50,57,62,66,69),.7,2000,2);put(wet,bell(90,3),69,.45)
# sounds on the things that move
def load(n):
    r=subprocess.run(['ffmpeg','-loglevel','error','-i',f'{SFX}/{n}.mp3','-f','f32le','-ac','2','-ar',str(SR),'-'],capture_output=True);x=np.frombuffer(r.stdout,np.float32).reshape(-1,2).astype(float);x=x/max(1e-6,abs(x).max());i=np.argmax(abs(x).max(1)>.03);return x[i:]
S={n:load(n) for n in['whoosh','whoosh-short','pop','click','click-soft','key-press','impact-bass-1','impact-bass-2','sparkle']}
def s(n,t,g):put(fx,S[n],t,g)
for i in range(38):s('key-press',12.4+(i+1)*1.9/39,.26+.1*(i%3==0))
for i in range(27):s('key-press',61.9+(i+1)*1.45/28,.26+.1*(i%3==0))
s('impact-bass-1',1.,.5);s('impact-bass-2',3.5,.6);s('impact-bass-1',6.,.7);s('impact-bass-1',17.5,.9);s('whoosh',15.6,.6);s('sparkle',17.8,.35);s('impact-bass-2',31,.6);s('impact-bass-1',33.95,.8);s('sparkle',34.,.35);s('impact-bass-1',35.5,.7);s('impact-bass-2',49.5,.9);s('impact-bass-2',65,.8);s('sparkle',65.2,.35);s('whoosh',7.35,.6)
for t in(1.7,2.33,2.83,3.2,3.45,5.95,16.9,20.3,23.2,24.95,26.45,27.95,29.2,30.95,32.2,33.5,35.2,49.4,53.7,56.2,58.45,60.45,64.4,65.0):s('whoosh-short',t,.36)
for t in cuts:s('whoosh-short',t-.08,.2)
for i in range(5):s('pop',20.75+i*.07,.35)
for t in(24.3,25.45,25.7,26.,28.45):s('click',t,.55)
s('pop',67.05,.4);s('click-soft',33.62,.5)
# room, pump, mix
t=T(2.4);ir=rng.standard_normal((len(t),2))*np.exp(-t*2.8)[:,None];ir=hp(lp(ir,6500),260);ir/=np.sqrt((ir**2).sum(0))
rv=np.stack([fftconvolve(wet[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1)
m=hp((wet+.42*rv)*side[:,None],110)+bassb*side[:,None]*.9+drum+.16*np.stack([fftconvolve(drum[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1)*.4+fx*.7
# true silence where the picture holds its breath
g=np.ones(len(m))
for a,b,l in[(7.86,8.06,0),(12.0,12.3,.05),(15.52,15.8,.25),(30.02,30.1,0),(60.72,60.93,.05),(64.92,64.99,.1)]:g[int(a*SR):int(b*SR)]=l
g=np.convolve(g,np.ones(480)/480,'same');g[int(69.2*SR):N]*=np.linspace(1,0,N-int(69.2*SR))**1.5;m=(m*g[:,None])[:N]
m=np.tanh(m/np.percentile(abs(m),99.7)*.9)*.8
m.astype(np.float32).tofile('score.f32')
subprocess.run('ffmpeg -loglevel error -y -f f32le -ar 48000 -ac 2 -i score.f32 -af loudnorm=I=-15:TP=-1.2:LRA=14:linear=true -ar 48000 score.wav',shell=True,check=True)
rms=[20*np.log10(np.sqrt((m[i*SR:(i+1)*SR]**2).mean())+1e-9) for i in range(D)];print(' '.join(f'{r:.0f}' for r in rms))
