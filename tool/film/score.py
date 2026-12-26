# The film's score: written here, note by note, on the picture's own 120 BPM.
import numpy as np, subprocess, sys
from scipy.signal import butter,sosfilt,fftconvolve
SR=48000;D=108;N=SR*D;rng=np.random.default_rng(7);SFX=sys.argv[1]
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
PEN=[74,76,78,81,83,86,88,90]
def drone(m,a,b,g):
    t=T(b-a);put(bassb,(np.sin(2*np.pi*f(m)*t)+.4*np.sin(2*np.pi*f(m+12)*t)*(1+.3*np.sin(np.pi*t)))*env(len(t),.4,.5)*.2,a,g)
# 0-7.45  an hour goes by: a clock that runs away
drone(35,0.3,7.45,.8);k(.5,.5);put(wet,bell(71),.5,.4);put(wet,bell(66),1.75,.3)
t=1.
while t<7.4:
    p=part=max(0,(t-2.6)/4.8);put(drum,hat(.03),t,.3+.5*p,.6*np.sin(t*9));put(wet,pluck([59,62,64,66,69,71,74][int(t*13)%7]+(12 if p>.4 else 0),.3,2+2*p),t,.05+.2*p,.8*np.sin(t*5));t+=.5 if p<.08 else .25 if p<.35 else .125 if p<.7 else .0625
for i in range(9):k(3+i*.5,.3+.07*i)
for i in range(4):put(wet,pad(BM[i%2],1.25,420*1.75**i),2.6+i*1.2,.4)
put(fx,riser(4.8),2.62,1.1)
# 8-15.7  a question, a cursor, and nothing to say
put(wet,pad([47,59,62,66],2.2,650),8.1,.55);put(wet,bell(74),8.1,.35);put(wet,bell(71),8.6,.3)
for t in(9.4,10.45,11.5):put(wet,pluck(83,.5,.8),t,.22);k(t,.25)
put(wet,pad([43,55,62,66],2.3,800),13.,.5);put(wet,pad([45,57,61,64],1.4,1300),14.5,.55);put(fx,riser(3.2),16.2,1.)
# 15.8-19.4  twenty colours open
k(15.8,.6);put(bassb,bass(31,1.2),15.8,.6);put(wet,pad([43,55,62,66,71],1.6,1700),15.8,.65);put(wet,pad([45,57,64,69,73],1.8,2400),17.5,.7)
for i in range(20):put(wet,pluck(PEN[i%8]+(12 if i>11 else 0),.6),15.85+i*.055,.22,np.sin(i));put(wet,pluck(PEN[(i*3)%8],.5),17.2+i*.06,.17,np.cos(i))
for i in range(6):k(17.5+i*.25 if i<4 else 18.5+(i-4)*.25,.4+.06*i)
# 19.5  Astute
put(wet,pad([50,57,62,66,69,73],3,3600),19.5,1.);put(wet,bell(86,3),19.5,.5);groove(19.5,22.5,1.,2200,3400)
# 22.5-34.9  the puzzle: light, then sure of itself, then not
for i in range(6):put(bassb,bass([38,38,33,35,35,31][i],.35),22.5+i,.5)
for i in range(12):put(drum,hat(.03),22.5+i*.5,.35,.3*(-1)**i)
for i in range(3):put(wet,bell([74,78,81][i]),24.2+i*.25,.45,(i-1)*.4)
for i in range(8):put(wet,pluck(81 if i%4 else 86,.3,1.),26.8+i*.25,.2+.02*i)
put(wet,pad([50,57,62,66],2.2,700),26.5,.4)
groove(29,33.5,.72,1200,2600,arp=False)
for t,m in((30.48,78),(31.23,81),(31.98,86)):put(wet,bell(m),t,.5);put(wet,bell(m+4),t+.05,.3)
drone(29,33.5,34.8,.9);put(wet,pad([41,53,56,60],1.1,900),33.5,.7);put(wet,bell(80),33.9,.4)
k(35.,1.);put(bassb,bass(31,1.8),35.,.8);put(wet,pad([43,55,62,66,71],1.9,3000),35.,.9)
for i in range(3):put(wet,bell([74,78,83][i]),35.35+i*.13,.5,(i-1)*.4)
put(wet,pad([45,57,61,64,69],2.2,2200),37.1,.8);put(bassb,bass(33,2),37.1,.6);put(wet,bell(81),37.2,.4)
for i in range(8):put(drum,hat(.04),35.5+i*.5,.4,.3*(-1)**i)
# 39.5-43.5  what it is for
put(wet,pad([47,59,62,66],1,800),39.5,.6)
for t,b,c in((40.5,35,[59,62,66,71]),(41.25,31,[55,62,67,71]),(42.,33,[57,61,64,69,76])):k(t);put(drum,C,t,.5);put(bassb,bass(b,.6),t,.8);put(wet,pad(c,.7,2800),t,.95)
put(fx,riser(1.4),42.1,.9)
# 43.5-61.8  the card
k(43.5);put(wet,pad([50,57,62,66,69],1.8,1500),43.5,.7);put(wet,bell(78),43.6,.4);groove(45.5,53,.86,1500,2600,arp=False);groove(53,61.5,.95,2200,3600)
for i in range(16):put(wet,pluck(62+i,.25,1.5),46.4+i*.09,.12)
for i in range(7):put(wet,pluck(77-i,.25,1.5),48.0+i*.1,.1)
put(wet,bell(66),51.35,.5);put(wet,bell(63),51.45,.35);[put(wet,bell(PEN[i*2]),53.2+i*.08,.4) for i in range(4)]
# 61.8-71  sure is not right
for i in range(4):put(wet,pad(BM[i%2],1.75,[900,1000,1500,2000][i]),61.9+i*1.8,.6);put(bassb,bass([35,31][i%2],1.6),61.9+i*1.8,.45)
for i in range(10):put(wet,pluck(PEN[i%8],.4),61.95+i*.06,.25,(i-5)*.15)
for i in range(3):put(wet,bell([68,65,62][i],1.2),64.6+i*.28,.5);k(64.6+i*.28,.55)
put(wet,bell(86),66.4,.45);put(wet,bell(90),66.9,.3)
for i in range(14):put(drum,hat(.03),62+i*.5,.35,.3*(-1)**i)
k(69.);put(wet,pad([55,62,66,71],1.7,2600),69.,.8);put(bassb,bass(31,1.5),69.,.7);put(fx,riser(1.9),69.,1.1)
for i in range(8):k(70+i*.125,.3+.06*i)
# 71-91.5  everything
groove(71,81,1.05,2800,4600);groove(81,87,1.15,4200,6000);groove(87,91.3,1.2,5200,6000)
cuts=[71+i*1.25 for i in range(8)]+[81+i*.5 for i in range(12)]
for i,t in enumerate(cuts):put(wet,bell(PEN[[0,2,3,1,4,2,3,5,4,3,5,6,4,5,3,4,5,6,7,5][i]]),t,.5,.4*(-1)**i)
for i in range(24):put(wet,pluck(PEN[(i*5)%8]+12*(i%2),.6),87.1+i*.05,.14,np.sin(i*2))
# 91.5-98.2  the phone
groove(91.5,98,.85,1700,2800)
for i in range(3):put(wet,bell(PEN[2+i*2]),91.55+i*2.25,.4)
# 98.25-108  the same question, answered; and the name
put(wet,pad([47,59,62,66],1.2,650),98.3,.55);put(wet,bell(74),98.3,.35);put(wet,pad([43,55,62,66,71],2.4,1500),99.6,.5);put(fx,riser(1.6),101.2,.8)
put(wet,bell(81),101.65,.45);put(wet,bell(86),101.8,.4)
k(103);put(wet,pad([50,57,62,66,69,73],2.4,3000),103,.85);put(bassb,bass(38,2.2),103,.7)
for i in range(20):put(wet,pluck(PEN[i%8]+(12 if i>11 else 0),.6),102.85+i*.05,.2,np.sin(i))
put(wet,pad([43,55,62,66,71],1.4,2200),104.75,.6);put(bassb,bass(31,1.3),104.75,.55);put(wet,pad([50,57,62,66,69],2,1800),106.1,.65);put(bassb,bass(38,2),106.1,.55)
for t,m in[(103,86),(104.75,83),(106.1,90)]:put(wet,bell(m,3),t,.45)
# sounds on the things that move
def load(n):
    r=subprocess.run(['ffmpeg','-loglevel','error','-i',f'{SFX}/{n}.mp3','-f','f32le','-ac','2','-ar',str(SR),'-'],capture_output=True);x=np.frombuffer(r.stdout,np.float32).reshape(-1,2).astype(float);x=x/max(1e-6,abs(x).max());i=np.argmax(abs(x).max(1)>.03);return x[i:]
S={n:load(n) for n in['whoosh','whoosh-short','pop','click','click-soft','key-press','impact-bass-1','impact-bass-2','sparkle']}
def s(n,t,g):put(fx,S[n],t,g)
for i in range(38):s('key-press',12.4+(i+1)*2.1/39,.26+.1*(i%3==0))
for i in range(46):s('key-press',99.4+(i+1)*1.9/47,.24+.1*(i%3==0))
s('impact-bass-1',19.5,.9);s('whoosh',19.0,.6);s('sparkle',19.6,.3);s('impact-bass-2',35.,.7);s('impact-bass-1',71.,.7);s('impact-bass-2',87.,.8);s('impact-bass-2',103.,.6);s('sparkle',103.1,.3)
for t in(23.8,28.8,34.85,39.45,43.45,45.4,48.95,51.3,55.05,57.25,59.55,61.6,66.3,86.95,91.4,93.7,95.95,98.2):s('whoosh-short',t,.34)
for t in[*cuts,40.45,41.2,41.95]:s('whoosh-short',t-.05,.22)
for i in range(3):s('pop',24.2+i*.25,.4)
for t in(30.45,31.2,31.95,33.85):s('pop',t,.35)
s('click-soft',46.35,.5);s('click',50.8,.7);s('whoosh',52.4,.45)
for i in range(3):s('click',64.6+i*.28,.6)
s('pop',104.75,.35)
# room, pump, mix
t=T(2.4);ir=rng.standard_normal((len(t),2))*np.exp(-t*2.8)[:,None];ir=hp(lp(ir,6500),260);ir/=np.sqrt((ir**2).sum(0))
rv=np.stack([fftconvolve(wet[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1)
m=hp((wet+.42*rv)*side[:,None],110)+bassb*side[:,None]*.9+drum+.16*np.stack([fftconvolve(drum[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1)*.4+fx*.7
# true silence where the picture holds its breath
g=np.ones(len(m))
for a,b,l in[(7.46,8.02,0),(12.0,12.3,.05),(19.36,19.48,0),(34.72,34.98,.03),(70.8,70.97,.05),(91.36,91.49,.1)]:g[int(a*SR):int(b*SR)]=l
g=np.convolve(g,np.ones(480)/480,'same');g[int(105.9*SR):N]*=np.linspace(1,0,N-int(105.9*SR))**1.5;m=(m*g[:,None])[:N]
m=np.tanh(m/np.percentile(abs(m),99.7)*.9)*.8
m.astype(np.float32).tofile('score.f32')
subprocess.run('ffmpeg -loglevel error -y -f f32le -ar 48000 -ac 2 -i score.f32 -af loudnorm=I=-15:TP=-1.2:LRA=14:linear=true -ar 48000 score.wav',shell=True,check=True)
rms=[20*np.log10(np.sqrt((m[i*SR:(i+1)*SR]**2).mean())+1e-9) for i in range(D)];print(' '.join(f'{r:.0f}' for r in rms))
