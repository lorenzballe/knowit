# The film's score: written here, note by note, on the picture's own 120 BPM. python score.py <folder of sound effects> <letter of the cut>
import numpy as np, subprocess, sys, json
from scipy.signal import butter,sosfilt,fftconvolve
SR=48000;D=102;N=SR*D;rng=np.random.default_rng(7);SFX=sys.argv[1];VAR=sys.argv[2]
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
CH=[[62,66,69,73],[61,64,69,73],[59,62,66,69],[55,62,66,71],[55,59,64,71],[57,62,64,69]];BS=[38,33,35,31,40,33]   # Dmaj7  A/C#  Bm7  G  Em  A4
# the chord of each two-second bar. four, turning, until the film leaves the ground; then where the picture goes
WHERE={45:0,47:2,49:2,51:3,53:4,55:5,57:0,59:2,61:3,63:0,65:1,67:2,69:3,71:0,73:4,75:5,77:2,79:3,81:0,83:1,85:2,87:3,89:4,91:3,93:5,95:0,97:3,99:0,101:0}
def chord(n):return WHERE.get(17+2*n,n%4)
side=np.ones(N+SR*8)
def k(t,g=1):
    put(drum,K,t,.85*g);i=int(t*SR);n=int(.3*SR);side[i:i+n]=np.minimum(side[i:i+n],1-.62*g*np.exp(-np.arange(n)/SR*11))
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
 pad =[(31.3,.6),(33,.95),(41,1),(43,1),(44.9,1.1),(45,1.5),(46.9,1.3),(47,0),(48.9,0),(49,.45),(51,.5),(53,.75),(55,1.15),(56.9,1.2),(57,0),(58.9,0),(59,.6),(61,.95),(62.9,.9),
   (63,.7),(65,.95),(67,1.05),(68.9,.9),(69,.85),(73,1),(75,1.2),(76.1,.8),(76.9,.7),(77,.3),(78.9,.3),(79,.45),(80.9,.5),
   (81,.8),(84.9,.7),(85,.5),(89,.75),(91,.95),(93,1.1),(94.9,1.1)],
 cut =[(31.3,1300),(32.9,1500),(33,2300),(41,3300),(43,2700),(44.9,3000),(45,5600),(47,900),(51,1100),(53,1700),(55,3800),(57,600),(59,1300),(61,2500),(62.9,2500),
   (63,1500),(64.9,2800),(65,4000),(67,4800),(67.5,1900),(68.9,2000),(69,2600),(73,3800),(75,5200),(76.9,3000),(77,900),(80.9,900),
   (81,1100),(83,1000),(84.9,1000),(85,1000),(87,1400),(89,1900),(91,2800),(93,4200),(94.9,4200)],
 bass=[(31.3,.3),(32.9,.3),(33,.95),(43.9,1.05),(44,.4),(44.95,.4),(45,.6),(46.9,.6),(47,0),(48.9,0),(49,.2),(52.9,.25),(53,.45),(56.5,.6),(56.6,0),(58.9,0),(59,.4),(61,.55),
   (63,.4),(64.9,.55),(65,1.05),(67.4,1.05),(67.5,.45),(68.9,.45),(69,.95),(75,1.05),(75.1,.5),(76.9,.5),(77,0),(78.95,0),(79,.4),(80.9,.4),
   (81,.4),(84.9,.4),(85,.25),(88.9,.45),(89,.62),(93,1),(93.3,1),(93.36,0),(94.95,0)],
 kick=[(31.3,0),(32.95,0),(33,.8),(43.9,.95),(44,0),(52.9,0),(53,.3),(56.4,.6),(56.5,0),(60.9,0),(61,.42),(62.9,.42),
   (63,.5),(64.9,.66),(65,1),(67.4,1),(67.5,0),(68.95,0),(69,.85),(74.9,1),(75.1,0),(80.95,0),
   (81,.42),(84.4,.42),(84.5,0),(88.9,0),(89,.5),(90.9,.6),(91,.72),(93.2,.95),(93.32,0),(94.95,0)],
 clap=[(31.3,0),(32.95,0),(33,.55),(43.9,.75),(44,0),
   (63,0),(64.95,0),(65,.7),(67.4,.75),(67.5,0),(68.95,0),(69,.5),(74.9,.8),(75,0),(80.95,0),
   (90.9,0),(91,.45),(93.2,.8),(93.32,0),(94.95,0)],
 hat =[(31.3,.1),(32.95,.2),(33,.6),(43.9,.95),(44,.3),(45,.06),(46.95,.06),(47,0),(62.9,0),
   (63,.4),(64.9,.7),(65,1),(67.4,1),(67.5,.1),(68.95,.15),(69,.6),(74.9,.95),(75.1,.08),(77,0),(80.95,0),
   (81,.16),(84.9,.2),(85,0),(88.9,0),(89,.25),(91,.55),(93.3,1),(93.42,0),(94.95,0)],
 arp =[(31.3,.55),(33,.6),(43,.85),(45,1.25),(46.95,1.15),(47,0),(48.9,0),(49,.14),(52.4,.25),(53,.4),(56.7,1.1),(56.8,0),(60.9,0),(61,.5),
   (63,.45),(64.9,.8),(65,1.05),(67.4,1.15),(67.6,.35),(68.9,.4),(69,.6),(74.9,.95),(75.2,.35),(76.9,.35),(77,0),(80.95,0),
   (81,.35),(84.4,.4),(84.5,0),(90.9,0),(91,.15),(93.3,.7),(93.42,0),(94.95,0)],
 tune=[(31.3,.8),(33,.95),(41,1.05),(44,1),(45,1.15),(46.7,.9),(46.8,0),(60.9,0),(61,1),(62.9,.9),
   (63,.45),(65,1),(67.4,1),(67.5,.5),(68.9,.5),(69,.35),(73,.45),(75,.95),(76.9,.6),(77,0),(80.95,0),
   (81,.5),(84.4,.55),(84.5,0),(94.95,0)])
HIT=95;TAIL=dict(pad=[(0,1),(4,.9)],cut=[(0,4200),(5,2200)],bass=[(0,1),(4,.8)],kick=[(0,1),(3.9,1),(4.1,0)],clap=[(0,.75),(3.9,.75),(4,0)],hat=[(0,.85),(3.9,.8),(4,0)],arp=[(0,.7),(4,.35),(6,0)],tune=[(0,1.05),(4,.6),(6,0)])
LV={k_:OP[k_]+MID[k_]+[(HIT+x_,v_) for x_,v_ in TAIL[k_]] for k_ in OP}
MEL=[[81,78,76,78,74],[81,78,76,73,76],[78,76,74,76,71],[74,76,78,81,83],[79,76,74,71,74],[81,79,76,74,76]]
t=-1
while t<D:                                            # bars of two seconds: ... 15, 17, 19 ...
    n=int(round((t-17)/2));c=chord(n);u=max(t,0)
    put(wet,pad(CH[c],min(t+2-u,D-u,.5 if t==93 else 9),at(LV['cut'],u+.02)),u,.42*at(LV['pad'],u+.02))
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
TM=json.load(open('times.json'))
# breaths before the places where it opens
for a,d in((2.4,1.1),(15.2,1.8),(29.8,1.18),(31.6,1.4),(43.1,1.9),(53.6,3),(63.7,1.25),(68.05,.9),(75.7,1.25),(90.2,3.25),(94.08,.92)):put(fx,riser(d),a,.8)
for a in(3.5,17,26.5,33,45,HIT):put(drum,C,a,.5);put(fx,hp(rng.standard_normal((SR*2,2)),5000)*np.exp(-T(2)*2.6)[:,None]*.16,a,1)
# the picture's own notes, always from the chord that is sounding
def note(t,i,g=.4,pan=0):c=CH[chord(int(np.floor((t-17)/2)))];put(wet,bell(c[i%4]+12*(1+i//4),1.6),t,g,pan)
for i,x in enumerate((1.75,2.375,2.875,3.25)):note(x,i+1,.35)
for i in range(20):note(15.65+i*.065,i%8,.16,(i/10-1)*.8)
note(17.3,7,.45)
for i in range(18):note(19.9+i*.36,2+i%6,.2,.4*(-1)**i)
for j in range(6):note(26.7+j*.07,j+2,.24,(j-2.5)*.3)
# a card turns: air, then it lands
def turn(g=1):
    t=T(.5);n=rng.standard_normal((len(t),2));a=np.exp(-((t-.11)/.050)**2);b=np.exp(-((t-.20)/.075)**2)*.55
    x=lp(hp(n,900),3200)*a[:,None]+lp(hp(n[::-1],1800),7000)*b[:,None];l=np.where(t>.31,np.exp(-(t-.31)*70),0);return (x*.5+(np.sin(2*np.pi*170*t)*l*.5+lp(n[:,0],2600)*l*.35)[:,None])*g
FLIPS=[(33.,.95),(35.,.85),(37.,.85),(39.,.85),(41.,.85),(52.61,1.1),(59.01,1.),(94.70,1.3)]+[(43.03+i*.075,.42) for i in range(5)]
for x,g in FLIPS:put(fx,turn(g),x,.95)
for i,x in enumerate((33,35,37,39,41)):[note(x+.05+j*.06,j+2+i%2,.24,(j-1)*.4) for j in range(4)]
for j in range(8):note(43.02+j*.07,j,.22,(j/4-1)*.6)
# the Sun: the widest moment. then somebody presses
for i in range(30):note(45.1+1.8*(i/30),(0,2,4,7,5,3,6,8)[i%8],.10+.005*i,np.sin(i*1.7)*.9)
def drone(ms,d,cut,a,r_):t=T(d);x=pad(ms,d,cut)[:len(t)];return x*env(len(t),a,r_)[:,None]
put(wet,drone([38,45],5.7,420,1.0,1.6),47.25,.55)                                                       # what is left when the light goes: one low note
note(47.6,0,.30);note(48.9,2,.18);note(49.74,5,.34);note(49.86,4,.26);note(50.2,1,.16);note(51.55,6,.30)
# the wait: one tick a beat, then two, then four, while the light runs out
t0=53.2
while t0<56.55:
    p=(t0-53.2)/3.4;x=T(.09);put(fx,np.sin(2*np.pi*(1900+500*p)*x)*np.exp(-x*85)*.5+hp(rng.standard_normal(len(x)),4000)*np.exp(-x*220)*.4,t0,.16+.20*p,.35*(-1)**int(round((t0-53.2)*8)));note(t0,(0,2,1,3,4,2,5,3)[int(round((t0-53.2)*8))%8],.05+.13*p,.5);t0+=.5 if p<.3 else .25 if p<.66 else .125
def boom(d=3.2):t=T(d);return np.sin(2*np.pi*(31*t+3.4*(1-np.exp(-t*7))))*np.exp(-t*1.25)*np.minimum(1,t*300)
put(bassb,boom(),57,1.15);put(wet,drone([38,45,50],2.2,520,.02,1.4),57,.42)
note(57.2,1,.16);note(57.75,3,.13)
for x,g in((59.06,1),(59.98,1.15)):put(bassb,boom(1.1),x,.62*g);put(drum,C,x,.35*g)
note(59.1,2,.34);note(60.0,1,.34);note(60.06,0,.30)
for j in range(5):note(61.05+j*.07,j+2,.26,(j-2)*.35)
def tock(g=1,p=1):t=T(.16);return (np.sin(2*np.pi*(430*p*t+1.6*(1-np.exp(-t*60))))*np.exp(-t*42)+lp(hp(rng.standard_normal(len(t)),1200),6000)*np.exp(-t*160)*.55)*g
def thud():t=T(.7);return np.sin(2*np.pi*(52*t+2.6*(1-np.exp(-t*26))))*np.exp(-t*6.5)+lp(rng.standard_normal(len(t)),900)*np.exp(-t*34)*.5
def leaf(p):t=T(.11);return lp(hp(rng.standard_normal(len(t)),1300*p),7000)*np.exp(-((t-.03)/.016)**2)
# the words do what they say, and are heard doing it. quiet: they sit under the beat
def rub(d,r=8):t=T(d);return lp(hp(rng.standard_normal(len(t)),700),3000)*np.abs(np.sin(np.pi*r*t))**.7*np.minimum(1,np.minimum(t,d-t)*30)
put(fx,rub(.46,9),33.36,.10,.35);put(fx,rub(.40,10),33.78,.20,-.35)
for i in range(16):x=T(.03);put(fx,np.sin(2*np.pi*(2600+1500*rng.random())*x)*np.exp(-x*190),33.95+.55*rng.random()**1.3,.07,-.6*rng.random())
def shove():t=T(.16);return lp(hp(rng.standard_normal(len(t)),260),1500)*np.exp(-((t-.05)/.035)**2)+.8*np.sin(2*np.pi*170*t)*np.exp(-np.maximum(0,t-.11)*60)*(t>.11)
for i,x in enumerate((35.30,35.55,35.80,36.05)):put(fx,shove(),x,.30+.03*i,-.3+.2*i);note(x+.11,1+i,.13,-.3+.2*i)
def tick(p=1):t=T(.05);return np.sin(2*np.pi*(1500*p*t+.5*(1-np.exp(-t*220))))*np.exp(-t*130)+lp(hp(rng.standard_normal(len(t)),2500),9000)*np.exp(-t*420)*.5
for i in range(12):put(fx,tick(1+.05*(i%4)),36.42+.80*(i/12)**1.15,.15*(1-i/16),-.5+.05*i)                 # the letters go down the alphabet
for i in range(20):put(fx,tick(.72),37.24+.96*(1-(1-i/20)**1.5),.17,.45)                                       # the dial
def slice_():t=T(.26);n=rng.standard_normal(len(t));return hp(lp(n,9000),3400)*np.exp(-((t-.07)/.040)**2)+.5*hp(n,6000)*np.exp(-np.maximum(0,t-.09)*22)*(t>.09)
put(fx,slice_(),39.31,.34,-.1);put(drum,thud(),39.40,.22)
def glide(m,d,k):t=T(d);u=np.clip(t/d,0,1);u=u*u*(3-2*u);return np.sin(2*np.pi*np.cumsum(f(m-k*(1-u)))/SR)*np.sin(np.pi*np.clip(t/d,0,1))**1.2
c=CH[chord(int((41-17)//2))];[put(wet,glide(c[j]+12,1.15,k),40.47,.07,p) for j,k,p in((0,9,-.5),(1,-7,.5),(2,5,0))]   # out of tune until you stand in the right place
# twenty become one: seventy cards into one hand, round the wheel of notes, and the last one lands on the bar
for r in range(70):
    x=29.60+.78*(r/69)**.85+.34;put(fx,leaf(.7+.6*rng.random()),x,.34,(1 if r%2 else -1)*(1-r/70)*.7)
    if r%5==0:note(x,r//5%9,.12+.010*r/5,.5*(-1)**(r//5))
put(drum,thud(),30.985,.95);put(bassb,boom(1.1),30.985,.5)
# the rest of the app. the pages of all the subjects turn over, from the middle outwards
for i in range(16):put(fx,turn(.34),66.5+i*.085,.95)
for j in range(8):note(67.62+j*.07,j,.20,(j/4-1)*.7)
# a path: every step is a note, and each chapter starts a little higher
for n,i in enumerate((1,2,3, 2,3,4,5, 4,6,8)):x=69+.5*n;note(x,i,.42);note(x+.125,i+1,.14,.5);put(fx,tock(.8,1.4),x,.34)
# the books land on the quarters, the last one on the half
for i in range(6):put(drum,thud(),74+.25*i,.55+.05*i);note(74.02+.25*i,1+i,.26,.6*(-1)**i)
put(bassb,boom(1.6),75.5,.9);[note(75.52+j*.06,2+j,.28,(j-1.5)*.4) for j in range(4)]
# it opens: forty-four pages, and a quarter of an hour
put(fx,turn(1.2),76.86,.95)
for j in range(44):put(fx,leaf(.7+.7*rng.random()),77.17+1.24*(j/44)**.86,.30,.5-j/44)
for i in range(15):x=T(.09);put(fx,np.sin(2*np.pi*(1900+40*i)*x)*np.exp(-x*85)*.5,77.16+1.54*(i+.5)/15,.22,.35*(-1)**i);note(77.16+1.54*(i+.5)/15,(0,2,1,3)[i%4]+i//5,.13,.5*(-1)**i)
put(drum,thud(),79.0,.85);put(bassb,boom(1.6),79.0,.45);note(79.12,1,.26);note(79.62,3,.18);note(80.12,2,.16)
# the pieces fall: the four big ones are the drum, and every card is one note higher than the last
RUN=TM['run']
for i,x in enumerate(RUN):
    if i==0:continue
    if i<5:put(drum,thud(),x,.55+.08*i);[note(x+.02,(1,3,4,6)[i-1],.42,0)]
    else:
        q=(i-5)/(len(RUN)-6);put(fx,tock(1,1+.5*q),x,.20+.06*q,.5*np.sin(i*.9));note(x,int(round(i%4+q*6)),.15+.12*q,.45*(-1)**i)
put(bassb,boom(1.6),RUN[-1],.55)
for j,g in enumerate((.42,.2,.1)):note(RUN[-1]+.01+j*.25,7,g,.3*(-1)**j)                                  # the last one only trembles
for j in range(8):note(HIT+.02+j*.05,j%8,.26,(j/4-1)*.7)
note(96.07,5,.34);note(97.0,6,.34);note(98.02,4,.26);note(98.14,7,.30)
# sounds on the things that move
def load(n):
    r=subprocess.run(['ffmpeg','-loglevel','error','-i',f'{SFX}/{n}.mp3','-f','f32le','-ac','2','-ar',str(SR),'-'],capture_output=True);x=np.frombuffer(r.stdout,np.float32).reshape(-1,2).astype(float);x=x/max(1e-6,abs(x).max());i=np.argmax(abs(x).max(1)>.03);return x[i:]
S={n:load(n) for n in['whoosh','whoosh-short','whoosh-cinematic','pop','click','click-soft','key-press','impact-bass-1','impact-bass-2','sparkle']}
def s(n,t,g):put(fx,S[n],t,g)
for i,x in enumerate(TM['cat']+TM['typed']):s('key-press',x,.20+.06*(i%3==0))
for i in range(38):s('key-press',12.45+(i+1)*1.65/39,.15+.05*(i%3==0))
for x,g in((1.,.4),(3.5,.45),(17,.7),(26.5,.4),(33,.6),(41,.35),(45,.85),(57,.9),(65,.6),(69,.45),(75.5,.7),(77,.45),(79,.6),(HIT,.9)):s('impact-bass-1',x,g)
for x,g in((15.5,.5),(19.4,.35),(26.45,.35),(42.55,.35),(44.2,.55),(53.0,.4),(29.62,.4),(62.72,.35),(65.0,.6),(66.62,.5),(73.7,.35),(95.55,.25)):s('whoosh',x,g)
for x in(1.7,2.33,2.83,3.2,34.62,36.62,38.62,40.62,63.86,64.40,64.86):s('whoosh-short',x,.22)
for x,g in((32.93,.55),(47.0,.8),(49.5,.6),(51.5,.6),(76.86,.6),(94.33,.6)):s('click',x,g)
s('pop',45.97,.3);s('pop',50.02,.16);s('pop',75.88,.22);s('pop',76.0,.18);s('pop',98.02,.25);s('pop',98.14,.22)
# room, pump, mix
t=T(2.4);ir=rng.standard_normal((len(t),2))*np.exp(-t*2.8)[:,None];ir=hp(lp(ir,6500),260);ir/=np.sqrt((ir**2).sum(0))
rv=np.stack([fftconvolve(wet[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1)
m=hp((wet+.42*rv)*side[:,None],110)+bassb*side[:,None]*.9+drum+.16*np.stack([fftconvolve(drum[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1)*.4+fx*.7
g=np.ones(len(m));g[int((D-1.8)*SR):N]*=np.linspace(1,0,N-int((D-1.8)*SR))**1.5;m=(m*g[:,None])[:N]
m=np.tanh(m/np.percentile(abs(m),99.7)*.9)*.8
m.astype(np.float32).tofile(f'score_{VAR}.f32')
subprocess.run(f'ffmpeg -loglevel error -y -f f32le -ar 48000 -ac 2 -i score_{VAR}.f32 -af loudnorm=I=-15:TP=-1.2:LRA=14:linear=true -ar 48000 score_{VAR}.wav',shell=True,check=True)
rms=[20*np.log10(np.sqrt((m[i*SR:(i+1)*SR]**2).mean())+1e-9) for i in range(D)];print(' '.join(f'{r:.0f}' for r in rms))
