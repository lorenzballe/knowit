# The film's score: written here, note by note, on the picture's own 120 BPM.
import numpy as np, subprocess, sys
from scipy.signal import butter,sosfilt,fftconvolve
SR=48000;D=100;N=SR*D;rng=np.random.default_rng(7);SFX=sys.argv[1]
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
# 0-15.5  the question: a clock, a drone, a held breath
for t0,t1,g in[(0,5.9,.5),(6,10.9,.6),(11.1,15.4,.8)]:
    d=t1-t0;t=T(d);x=(np.sin(2*np.pi*f(35)*t)+.4*np.sin(2*np.pi*f(47)*t)*(1+.3*np.sin(2*np.pi*.5*t)));put(bassb,x*env(len(t),.6,.3)*.2,t0,g)
for i in range(26):put(wet,pluck([59,62,66,69,71,74,78,81,83][i%9]+(12 if i>13 else 0),.9,1.2),1.2+i*.145,.05+.007*i,.7*np.sin(i*1.7))
for t,m in[(1.1,71),(2.6,74),(3.8,76),(4.6,78)]:put(wet,bell(m),t,.42,rng.uniform(-.4,.4))
for i in range(2,12):put(drum,hat(.03),i*.5,.4,.3*(-1)**i)
put(wet,pad([47,59,62,66],2,900),6.1,.6);k(6.1)
for i,m in enumerate([66,69,71,74,78]):put(wet,pluck(m+12),8.5+i*.07,.45,(i-2)*.3)
put(wet,bell(83),9.5,.6);k(10.05,.7)
for i in range(18):put(drum,hat(.03),11.5+i*.25 if i<8 else 13.5+(i-8)*.125,.3+.03*i,.3*(-1)**i)
for i,t in enumerate(np.arange(11.5,15,.5)):k(t,.35+.07*i);put(wet,pluck([59,62,66,69,71,74,78][i]+12),t,.4)
put(fx,riser(3.4),11.9,.9)
# 15.5  two
put(wet,pad([43,55,62,67,71],1.7,2600),15.5,.95);put(bassb,bass(31,1.5),15.5,.8);k(15.5)
put(wet,bell(66),17.6,.4);put(wet,pad([47,59,62,66],1.6,650),18.8,.6);put(bassb,bass(35,1.4),18.8,.5);put(wet,bell(74),19.05,.4)
# 21-26.4  the noise, faster and faster
for i in range(4):put(wet,pad(BM[i//2%2],1.35,450*1.7**i),21+i*1.35,.4)
t=21.
while t<26.3:
    p=(t-21)/5.3;put(drum,hat(.03),t,.25+.5*p,rng.uniform(-.8,.8));put(wet,pluck(rng.choice([59,62,64,66,69,71])+12,.25,3),t,.08+.17*p,rng.uniform(-.9,.9));t+=.25 if p<.35 else .125 if p<.75 else .0625
for i in range(10):k(21+i*.5,.4+.05*i)
put(fx,riser(5.3),21.1,1.1)
# 28-33.5  what if you kept five
for i,m in enumerate([62,66,69,73,74]):put(wet,bell(m+12),30.5+i*.06+.0,.4,(i-2)*.35)
put(wet,pad([50,57,62,66],1.9,500),29.6,.45);put(wet,pad([50,57,62,66,69],1.9,1300),31.5,.55)
for i in range(8):k(31.5+i*.25 if i<4 else 32.5+(i-4)*.125,.4+.05*i)
put(fx,riser(2.6),30.8,1.0)
# 33.5  Astute
k(33.5);groove(33.5,37,.95,1500,2200);groove(37,42,.95,1700,2600);groove(42,47,1,2000,3400)
groove(47,64.5,1.1,2600,5200)
PEN=[74,76,78,81,83,86,88,90];cuts=[47,48,49,50,51.5,52.5,53.5,54.5,55.5,56.5,57.5,58.5,59.5,60.5,61.5,62,62.5,63,63.5,64]
for i,t in enumerate(cuts):put(wet,bell(PEN[[0,2,3,1,4,2,3,5,4,3,5,6,4,5,3,4,5,6,7,5][i]]),t,.5,.4*(-1)**i)
# 64.5-72  how sure
for i in range(4):put(wet,pad(CH[i],2,[900,1000,1300,1700][i]),64.5+i*1.9,.55);put(bassb,bass(BS[i],1.7),64.5+i*1.9,.4)
for i in range(5):put(wet,pluck(PEN[i]),64.95+i*.07,.3);put(wet,pluck(PEN[i]),65.6+i*.25,.45,(i-2)*.3)
for i in range(15):put(drum,hat(.03),64.5+i*.5,.35,.3*(-1)**i)
put(wet,bell(78),68.9,.5);put(wet,bell(86),70.1,.45);put(fx,riser(1.8),70.2,.7)
groove(72,76.5,1,2000,3000);groove(76.5,86.5,1.05,2200,4600)
for i in range(5):put(wet,bell(PEN[(i*2)%8]),76.6+i*2.05,.35)
# 87-100  back to the coin, and the name
t=T(5);put(bassb,np.sin(2*np.pi*f(38)*t)*env(len(t),.5,.6)*.22,87)
for i in range(9):put(drum,hat(.03),87+i*.5,.35,.3*(-1)**i)
for t,m in[(87.1,74),(87.6,78),(88.4,81),(89.4,83),(90.4,86)]:put(wet,bell(m),t,.42,rng.uniform(-.3,.3))
put(wet,pad([55,62,66,71],1.9,900),89.3,.5);put(fx,riser(2.4),91.5,.8);[put(wet,pluck([62,66,69,73,74,78,81][i%7]+12,.8,1.1),87.1+i*.11,.09,.7*np.sin(i*1.7)) for i in range(18)]
for i in range(20):put(wet,pluck([62,66,69,73,74,78,81,85,86,90][i%10]+(0 if i<10 else 0),.5),92.25+i*.055,.2,np.sin(i))
k(94);put(wet,pad([50,57,62,66,69,73],2.4,3000),94,.8);put(bassb,bass(38,2.2),94,.7)
put(wet,pad([43,55,62,66,71],1.4,2200),95.9,.6);put(bassb,bass(31,1.3),95.9,.55);put(wet,pad([50,57,62,66,69],2,1800),97.2,.65);put(bassb,bass(38,2),97.2,.55)
for t,m in[(94,86),(95.9,83),(97.2,90)]:put(wet,bell(m,3),t,.45)
# sounds on the things that move
def load(n):
    r=subprocess.run(['ffmpeg','-loglevel','error','-i',f'{SFX}/{n}.mp3','-f','f32le','-ac','2','-ar',str(SR),'-'],capture_output=True);x=np.frombuffer(r.stdout,np.float32).reshape(-1,2).astype(float);x=x/max(1e-6,abs(x).max());i=np.argmax(abs(x).max(1)>.03);return x[i:]
S={n:load(n) for n in['whoosh','whoosh-short','pop','click','click-soft','key-press','impact-bass-1','impact-bass-2','sparkle']}
def s(n,t,g):put(fx,S[n],t,g)
s('impact-bass-2',1.08,.4)
for i in range(5):s('click-soft',8.5+i*.07,.3)
s('click',9.5,.7);s('whoosh-short',10.02,.4);s('whoosh-short',5.6,.35);s('impact-bass-1',15.5,.9);s('impact-bass-2',18.85,.45)
for i in range(22):s('key-press',28+(i+1)*1.15/22,.28+.1*(i%3==0))
for i in range(5):s('pop',30.5+i*.06,.32)
s('whoosh-short',31.1,.4);s('whoosh',32.95,.6);s('impact-bass-1',33.5,.75)
for t in(37.25,41.1,42.05,46.35,71.9,72.95,74.15,76.5,86.3,91.2,93.2):s('whoosh-short',t,.35)
for t in cuts:s('whoosh-short',t-.06,.2)
for i in range(5):s('click-soft',65.55+i*.25,.4)
s('click',66.6,.5);s('pop',68.9,.35);s('pop',90.4,.35);s('impact-bass-2',94,.6);s('sparkle',94.1,.3)
# room, pump, mix
t=T(2.4);ir=rng.standard_normal((len(t),2))*np.exp(-t*2.8)[:,None];ir=hp(lp(ir,6500),260);ir/=np.sqrt((ir**2).sum(0))
rv=np.stack([fftconvolve(wet[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1)
m=hp((wet+.42*rv)*side[:,None],110)+bassb*side[:,None]*.9+drum+.16*np.stack([fftconvolve(drum[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1)*.4+fx*.7
# true silence where the picture holds its breath
g=np.ones(len(m))
for a,b,l in[(15.36,15.49,0),(46.62,46.98,.22),(26.5,27.0,.12),(33.40,33.49,.05),(71.9,71.98,.3)]:g[int(a*SR):int(b*SR)]=l
g=np.convolve(g,np.ones(480)/480,'same');g[int(98.6*SR):N]*=np.linspace(1,0,N-int(98.6*SR))**1.5;m=(m*g[:,None])[:N]
m=np.tanh(m/np.percentile(abs(m),99.7)*.9)*.8
m.astype(np.float32).tofile('score.f32')
subprocess.run('ffmpeg -loglevel error -y -f f32le -ar 48000 -ac 2 -i score.f32 -af loudnorm=I=-15:TP=-1.2:LRA=14:linear=true -ar 48000 score.wav',shell=True,check=True)
rms=[20*np.log10(np.sqrt((m[i*SR:(i+1)*SR]**2).mean())+1e-9) for i in range(D)];print(' '.join(f'{r:.0f}' for r in rms))
