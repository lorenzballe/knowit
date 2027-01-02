# The film's score: written here, note by note, on the picture's own 120 BPM.
import numpy as np, subprocess, sys, json
from scipy.signal import butter,sosfilt,fftconvolve
SR=48000;D=82;N=SR*D;rng=np.random.default_rng(7);SFX=sys.argv[1];VAR=sys.argv[2]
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
# the chord of each two-second bar. the name falls on 15, the rows on 31, the pages on 37, the road on 41, the books on 50, the journey on 57, the last sign on 77
WHERE={-1:3,1:0,3:1,5:2,7:3,9:0,11:2,13:3,15:0,17:1,19:2,21:3,23:0,25:1,27:5,29:3,31:0,33:4,35:3,37:5,39:2,41:3,43:0,45:1,47:2,49:4,51:5,53:2,55:5,57:0,59:3,61:2,63:3,65:0,67:4,69:5,71:2,73:3,75:5,77:0,79:3,81:0}
STOP={5:.84,69:1.5,75:1.7}                                # bars whose chord is cut short
def chord(t):return WHERE[2*int(np.floor((t+1)/2))-1]
side=np.ones(N+SR*8)
def k(t,g=1):
    put(drum,K,t,.85*g);i=int(t*SR);n=int(.3*SR);side[i:i+n]=np.minimum(side[i:i+n],1-.62*g*np.exp(-np.arange(n)/SR*11))
# one piece from the first second to the last: the same chords and the same tune all the way,
# and a table that says how much of each part is heard
def at(tab,t):
    x=[p for p,_ in tab];y=[v for _,v in tab];return float(np.interp(t,x,y))
# a phone wakes, an hour of films, and it stops dead: then what is left is a cat. after it the sentence, and the cards
OP=dict(
 pad =[(0,0),(.3,.12),(.69,.2),(.72,.6),(3,.66),(3.5,.8),(5.8,.95),(5.86,.3),(7.4,.34),(8,.55),(9.2,.45),(10.8,.45),(11.1,.55),(13,.75),(14.9,.9),(15,.95),(29,.95)],
 cut =[(0,300),(.69,500),(.72,1000),(3.4,1400),(3.5,2300),(5.8,4200),(5.86,700),(7.4,800),(8,1150),(10.8,950),(11.1,1200),(13,1500),(14.9,2800),(15,3000),(17.5,3600),(29,4600)],
 bass=[(0,0),(.99,0),(1,.35),(3.4,.4),(3.5,.95),(5.8,1.05),(5.82,0),(7.95,0),(8,.35),(10.6,.4),(13.4,.5),(13.5,.6),(15,1),(29.4,1.05)],
 kick=[(0,0),(1.4,0),(1.5,.5),(3.4,.55),(3.5,.9),(5.7,1.),(5.74,0),(10.95,0),(11,.4),(13.4,.45),(13.5,.6),(14.4,.7),(15,1),(29.4,1.05)],
 clap=[(0,0),(3.4,0),(3.5,.6),(5.7,.75),(5.74,0),(14.9,0),(15,.8),(29.4,.9)],
 hat =[(0,0),(.7,0),(.74,.12),(1.5,.28),(3.4,.45),(3.5,.8),(5.7,1.),(5.74,0),(10.9,0),(11,.18),(13,.3),(14.9,.75),(15,.85),(29.4,1.05)],
 arp =[(0,0),(.7,0),(.74,.3),(1.5,.5),(3.4,.75),(3.5,.85),(5.7,1.),(5.74,0),(8,0),(8.1,.18),(9.2,.25),(10.8,.25),(11,.4),(13,.55),(14.9,1.),(15,.75),(29.4,.8)],
 tune=[(0,0),(2.9,0),(3,.5),(5.7,.7),(5.74,0),(7.95,0),(8,.5),(10.8,.45),(13.4,.5),(13.5,.4),(14.9,.6),(15,1.),(24,1.1),(29.4,1.1)])
# the middle of the film before this one, in its own seconds
OLD=dict(
 pad =[(27.4,.95),(27.6,.5),(28.9,.7),(29,.9),(31,1.1),(33,1.),(35,.92),(38.9,1.),(39,.42),(40.8,.5),(41,1.1),(43.9,1.05),(44,.62),(47,.6),(48.3,.7),(49,.95),(52.9,1.1),(53,1.15),(55.4,1.),(55.5,.9),(57,.85),(61,1.),(63,1.2),(64.1,.8),(64.9,.7),(65,.3),(66.9,.3),(67,.45),(68.9,.45),(69,.62),(71,.7),(72.7,1.)],
 cut =[(27.4,4300),(27.6,1200),(28.9,2600),(29,1800),(31,3300),(33,4600),(33.4,3000),(35,2600),(38.9,3600),(39,800),(40.8,2400),(41,4600),(43.9,3800),(44,1500),(47,1800),(48.3,2400),(49,3400),(52,3200),(52.9,5000),(53,5200),(55.4,3600),(55.5,1900),(56.9,2000),(57,2600),(61,3800),(63,5200),(64.9,3000),(65,900),(68.9,900),(69,1000),(71,1200),(72.9,3800)],
 bass=[(27.4,1.),(27.5,0),(28.95,0),(29,.4),(29.45,.5),(29.5,.8),(33,1.05),(38.9,1.05),(38.95,0),(40.9,0),(41,1.05),(43.9,1.05),(44,.66),(47.9,.7),(49,.95),(51.9,1.),(52,.5),(52.9,.6),(53,1.1),(55.4,1.05),(55.5,.45),(56.9,.45),(57,.95),(63,1.05),(63.1,.5),(64.9,.5),(65,0),(66.95,0),(67,.4),(70.9,.4),(71,.62),(72.7,.85),(72.75,0)],
 kick=[(27.4,1.),(27.5,0),(29.4,0),(29.5,.7),(33,.95),(33.4,.85),(38.9,.9),(38.95,0),(40.95,0),(41,1.),(43.8,1.),(44,.5),(47.9,.55),(48.4,.7),(49,.9),(51.9,.95),(51.95,0),(52.95,0),(53,1.),(55.4,1.),(55.5,0),(56.95,0),(57,.85),(62.9,1.),(63.1,0),(70.95,0),(71,.5),(72.4,.62),(72.45,0),(72.95,0)],
 clap=[(27.4,.85),(27.5,0),(30.9,0),(31,.5),(33,.8),(38.9,.8),(38.95,0),(40.95,0),(41,.8),(43.8,.85),(43.95,0),(48.95,0),(49,.65),(51.9,.75),(51.95,0),(52.95,0),(53,.7),(55.4,.75),(55.5,0),(56.95,0),(57,.5),(62.9,.8),(63,0),(72.95,0)],
 hat =[(27.4,1.),(27.5,.1),(28.95,.3),(29.5,.4),(33,.95),(34,.7),(38.9,.85),(38.95,0),(39.9,0),(40,.2),(40.9,.5),(41,1.),(43.8,1.),(44,.35),(48.3,.45),(49,.8),(51.9,1.),(52,.4),(52.9,.9),(53,1.),(55.4,1.),(55.5,.1),(56.95,.15),(57,.8),(62.9,.95),(63.1,.08),(65,0),(68.95,0),(69,.1),(70.95,.15),(71,.3),(72.7,.9),(72.75,0)],
 arp =[(27.4,.8),(27.5,.2),(28.95,.3),(29,.35),(33,1.),(33.5,.7),(38.9,.85),(38.95,.1),(40.9,.35),(41,1.),(43.8,1.),(44,.45),(46,.3),(47.1,.5),(49,.8),(52,.9),(53,1.1),(55.4,1.1),(55.6,.35),(56.9,.4),(57,.85),(62.9,.95),(63.2,.35),(64.9,.35),(65,0),(68.95,0),(69,.3),(70.9,.35),(71,.6),(72.7,1.),(72.75,0)],
 tune=[(27.4,1.1),(27.45,0),(30.9,0),(31,.6),(33,.9),(38.8,.85),(38.9,0),(40.95,0),(41,1.1),(43.8,1.1),(43.9,0),(48.95,0),(49,.75),(51.8,.8),(51.9,0),(52.95,0),(53,1.),(55.4,1.),(55.5,.5),(56.9,.5),(57,.85),(61,.8),(63,.95),(64.9,.6),(65,0),(70.95,0),(71,.7),(72.6,.9),(72.65,0)])
# Explore: everything stops for the curtain, comes back with the page, and is whole when the rows come out
NEW=dict(
 pad =[(27.4,.95),(27.6,.6),(28.9,.75),(29,.9),(30.8,1.),(31,1.15),(33,1.1),(34.2,.9),(35.9,.95),(36.9,1.1)],
 cut =[(27.4,4300),(27.6,1300),(28.9,2400),(29,2800),(30.8,4200),(31,5000),(33,4000),(33.9,4000),(34.2,2600),(35.9,3000),(36.9,5000)],
 bass=[(27.4,1.),(27.5,0),(28.95,0),(29,.85),(30.8,.9),(30.85,0),(30.95,0),(31,1.1),(33.9,1.05),(34,.85),(35.9,.9),(36,.5),(36.9,.6)],
 kick=[(27.4,1.),(27.5,0),(28.95,0),(29,.8),(30.8,.85),(30.85,0),(30.95,0),(31,1.),(33.9,1.),(34,.8),(35.9,.85),(35.95,0),(36.95,0)],
 clap=[(27.4,.85),(27.5,0),(28.95,0),(29,.4),(30.8,.5),(30.85,0),(30.95,0),(31,.85),(33.9,.85),(34,.45),(35.9,.5),(35.95,0),(36.95,0)],
 hat =[(27.4,1.),(27.5,.1),(28.4,.2),(29,.6),(30.8,.8),(30.9,.2),(31,1.),(33.9,1.),(34,.55),(35.9,.7),(36,.4),(36.9,.9)],
 arp =[(27.4,.8),(27.5,.25),(28.9,.4),(29,.6),(30.8,.8),(31,1.),(33.9,1.),(34,.75),(35.9,.85),(36,.9),(36.9,1.)],
 tune=[(27.4,1.1),(27.45,0),(30.95,0),(31,1.1),(33.8,1.1),(33.9,0),(34.95,0),(35,.7),(35.85,.75),(35.95,0),(36.95,0)])
# how sure, how right: from there on nothing rises. the phone goes dark, and what is left is quiet
LOW=dict(pad=[(69,.42),(70.8,.35)],cut=[(69,800),(70.8,800)],bass=[(68.95,0)],kick=[(68.95,0)],clap=[(68.95,0)],hat=[(68.95,0)],arp=[(68.95,.1),(70.4,.1),(70.5,0)],tune=[(68.9,0)])
# the wheel comes out of the page and is empty: a breath. it is full again on 67
WHEEL=dict(pad=[(65.4,.95),(65.6,.7),(66.9,1.),(67,1.15),(68.9,1.)],cut=[(65.4,3200),(65.6,1500),(66.9,4200),(67,5000),(68.9,4000)],bass=[(65.35,1.05),(65.45,0),(66.95,0),(67,1.1),(68.9,1.05)],kick=[(65.35,.9),(65.45,0),(66.95,0),(67,1.),(68.9,.95)],
 clap=[(65.35,.8),(65.45,0),(66.95,0),(67,.85),(68.9,.8)],hat=[(65.35,.85),(65.45,.15),(66.9,.7),(67,1.),(68.9,.9)],arp=[(65.35,.85),(65.45,.3),(66.9,.6),(67,1.),(68.9,.9)],tune=[(65.3,.85),(65.4,0),(66.95,0),(67,1.),(68.8,.95)])
cut_=lambda k_,a,b,d:[(round(x_+d,3),v_) for x_,v_ in OLD[k_] if a<=x_<=b]
MID={k_:NEW[k_]+cut_(k_,53,60.99,-16)+cut_(k_,61,66.96,-12)+cut_(k_,27.55,37.3,28)+WHEEL[k_]+LOW[k_]+cut_(k_,67,72.8,4) for k_ in OLD}
HIT=77;TAIL=dict(pad=[(0,1),(4,.9)],cut=[(0,4200),(5,2200)],bass=[(0,1),(4,.8)],kick=[(0,1),(3.9,1),(4.1,0)],clap=[(0,.75),(3.9,.75),(4,0)],hat=[(0,.85),(3.9,.8),(4,0)],arp=[(0,.7),(4,.35),(6,0)],tune=[(0,1.05),(4,.6),(6,0)])
LV={k_:[p for p in OP[k_] if p[0]<27.3]+MID[k_]+[(HIT+x_,v_) for x_,v_ in TAIL[k_]] for k_ in OP}
for k_,v_ in LV.items():assert all(a[0]<=b[0] for a,b in zip(v_,v_[1:])),k_
MEL=[[81,78,76,78,74],[81,78,76,73,76],[78,76,74,76,71],[74,76,78,81,83],[79,76,74,71,74],[81,79,76,74,76]]
t=-1
while t<D:                                            # bars of two seconds: ... 15, 17, 19 ...
    c=chord(t+.5);u=max(t,0)
    put(wet,pad(CH[c],min(t+2-u,D-u,STOP.get(t,9)),at(LV['cut'],u+.02)),u,.42*at(LV['pad'],u+.02))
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
for a,d in((2.5,1.),(4.4,1.4),(13.2,1.8),(29.8,1.1),(35.9,1.1),(39.9,1.1),(47.9,1.1),(51.7,1.25),(55.85,1.15),(65.9,1.1),(75.5,1.2)):put(fx,riser(d),a,.8)
for a in(3.5,5.86,15,24.5,31,37,41,61,67,HIT):put(drum,C,a,.5);put(fx,hp(rng.standard_normal((SR*2,2)),5000)*np.exp(-T(2)*2.6)[:,None]*.16,a,1)
# the picture's own notes, always from the chord that is sounding
def note(t,i,g=.4,pan=0):c=CH[chord(t)];put(wet,bell(c[i%4]+12*(1+i//4),1.6),t,g,pan)
def tone(m,t,g=.4,pan=0,d=1.6):put(wet,bell(m,d),t,g,pan);put(wet,pluck(m,.8,2.6),t,.6*g,pan)
# a card turns: air, then it lands
def turn(g=1):
    t=T(.5);n=rng.standard_normal((len(t),2));a=np.exp(-((t-.11)/.050)**2);b=np.exp(-((t-.20)/.075)**2)*.55
    x=lp(hp(n,900),3200)*a[:,None]+lp(hp(n[::-1],1800),7000)*b[:,None];l=np.where(t>.31,np.exp(-(t-.31)*70),0);return (x*.5+(np.sin(2*np.pi*170*t)*l*.5+lp(n[:,0],2600)*l*.35)[:,None])*g
def drone(ms,d,cut,a,r_):t=T(d);x=pad(ms,d,cut)[:len(t)];return x*env(len(t),a,r_)[:,None]
def boom(d=3.2):t=T(d);return np.sin(2*np.pi*(31*t+3.4*(1-np.exp(-t*7))))*np.exp(-t*1.25)*np.minimum(1,t*300)
def tock(g=1,p=1):t=T(.16);return (np.sin(2*np.pi*(430*p*t+1.6*(1-np.exp(-t*60))))*np.exp(-t*42)+lp(hp(rng.standard_normal(len(t)),1200),6000)*np.exp(-t*160)*.55)*g
def thud():t=T(.7);return np.sin(2*np.pi*(52*t+2.6*(1-np.exp(-t*26))))*np.exp(-t*6.5)+lp(rng.standard_normal(len(t)),900)*np.exp(-t*34)*.5
def leaf(p):t=T(.11);return lp(hp(rng.standard_normal(len(t)),1300*p),7000)*np.exp(-((t-.03)/.016)**2)
def tick(p=1):t=T(.05);return np.sin(2*np.pi*(1500*p*t+.5*(1-np.exp(-t*220))))*np.exp(-t*130)+lp(hp(rng.standard_normal(len(t)),2500),9000)*np.exp(-t*420)*.5
def slice_():t=T(.26);n=rng.standard_normal(len(t));return hp(lp(n,9000),3400)*np.exp(-((t-.07)/.040)**2)+.5*hp(n,6000)*np.exp(-np.maximum(0,t-.09)*22)*(t>.09)
def clock(p=0):x=T(.09);return np.sin(2*np.pi*(1900+500*p)*x)*np.exp(-x*85)*.5+hp(rng.standard_normal(len(x)),4000)*np.exp(-x*220)*.4
def glide(m0,m1,d,a=0,b=1):t=T(d);u=np.clip((t/d-a)/(b-a),0,1);u=u*u*(3-2*u);return np.sin(2*np.pi*np.cumsum(f(m0+(m1-m0)*u))/SR)*np.sin(np.pi*np.clip(t/d,0,1))**.8
def sweep(d,lo,hi):                                                                                            # a band of air that goes up, or down
    t=T(d);x=rng.standard_normal((len(t),2));o=np.zeros_like(x);B=24
    for i in range(B):
        a,b=i*len(t)//B,(i+1)*len(t)//B;c=lo*(hi/lo)**((i+.5)/B);seg=x[max(0,a-3000):b];o[a:b]=hp(lp(seg,c*1.5),c*.6)[-(b-a):]
    return o*np.sin(np.pi*t/d)[:,None]**.7*.5
def wheel(a,d,n,g=.16,p0=1.,p1=1.3):                  # a page that runs under the finger: a small tick for every stretch of it, close together where it is fast
    u=np.linspace(0,1,400);e=GLIDE(u)
    for q in range(1,n):x=float(np.interp(q/n,e,u));put(fx,tick(p0+(p1-p0)*q/n),a+d*x,g,.2*(-1)**q)
def GLIDE(u):q=np.linspace(0,1,2000);return np.interp(u,.6*(1-q)**2*q+q**3,3*(1-q)*q*q+q**3)       # the page's own easing
# a line of light runs along an edge; then the metal catches the lamp
def shine(d=1.5,at_=.38):
    t=T(d);w=np.where(t<at_,(t/at_)**2.6,np.exp(-(t-at_)*3.6));x=sum(np.sin(2*np.pi*q*t+p)*v for q,p,v in((1760,0,.5),(2637,1,.42),(3520,2,.3),(5274,3,.2),(7040,.5,.1)))
    y=hp(rng.standard_normal((len(t),2)),6500)*(np.exp(-((t-at_)/.10)**2)*.5+w*.12)[:,None];return x[:,None]*w[:,None]*.5+y
put(wet,shine(),0,.20);put(fx,sweep(.5,900,7000),.02,.30);put(bassb,boom(1.3),.36,.42);put(drum,thud(),.37,.34)
# it wakes, and buzzes: somebody has posted a cat
put(fx,tock(1.,1.25),.68,.55);tone(74,.70,.24);tone(81,.74,.18)
def buzz(d=.16):t=T(d);return lp(np.sign(np.sin(2*np.pi*158*t))*(1+.3*np.sin(2*np.pi*29*t)),620)*np.minimum(1,t*120)*np.minimum(1,(d-t)*90)*.5
put(fx,buzz(),.88,.42);put(fx,buzz(),1.09,.34);tone(86,.89,.30,.2,1.1);tone(93,1.0,.24,.3,1.1)
# the phone is opened, and then the thumb: every time a little sooner, until it is out of the glass
for i,x in enumerate((1.5,2.,2.5,2.75,3.0,3.25)):note(x,i+1,.34);put(fx,tick(.8+.07*i),x,.30);put(fx,sweep(.26,700+200*i,2600+700*i),x-.07,.34)
# the films pour out of it, from the middle to the two sides
put(fx,sweep(1.1,300,5200),3.1,.55)
for j in range(7):
    for q in((0,)if j==0 else(-1,1)):note(3.36+j*.085,1+j,.20,q*.15*j)
put(wet,glide(57,81,.62),3.02,.09)
# the hour runs: a click for every two minutes, closer and closer
for i in range(30):put(fx,clock(.04*i),4+1.85*((i+.5)/30)**.8,.15+.006*i,.35*(-1)**i)
# the drums are caught one after the other, from the sides to the middle, and there everything stops
for j,x in enumerate(TM['stop']):
    for q in((0,)if j==6 else(-1,1)):put(fx,tock(1.,.62+.07*j),x,.50+.04*j,q*(.9-.14*j));put(drum,thud(),x,.22+.03*j,q*.5)
put(drum,thud(),5.86,1.);put(bassb,boom(1.5),5.87,.85)
# an hour went by: a room, and its clock
put(wet,drone([50,57],2.3,520,.5,.9),5.95,.16)
for i,x in enumerate((6.5,7.,7.5)):put(fx,tock(1.,1.5-.3*(i%2)),x,.34,.25*(-1)**i)
put(fx,sweep(.85,3200,380),7.48,.42)
note(8.12,1,.28);note(8.62,2,.20)
# they go out one by one
n_=len(TM['off'])
for i,x in enumerate(TM['off']):p=.8*np.sin(i*2.4);put(fx,leaf(.8+.5*rng.random()),x,.42,p);i%2==0 and note(x,8-round(8*i/n_),.13,p)
tone(78,9.03,.30);tone(83,9.13,.22)
# it turns on its edge, and it is a line; and the line writes
put(fx,slice_(),10.72,.5);put(wet,glide(74,88,.2),10.72,.10);put(fx,sweep(.2,4200,1200),10.92,.22);put(fx,tick(1.3),11.08,.3)
tone(81,12.46,.26,.2)
# it grows, and there are twenty of them; they turn, and open
put(wet,glide(62,86,.5),12.94,.13);put(fx,sweep(.5,420,5200),12.94,.42);put(fx,tock(1.,.9),13.5,.7);put(drum,thud(),13.5,.6)
for i in range(20):put(wet,pluck(CH[chord(13.5)][i%4]+12*(i//4)-2*(i//12)*0,.35,1.6),13.51+i*.012,.07,(i/10-1)*.7)
put(fx,turn(1.),13.58,.8)
for i in range(20):note(13.96+i*.052,i%8,.17,(i/10-1)*.8);put(fx,leaf(.9+.02*i),13.96+i*.052,.24,(i/10-1)*.8)
note(15.3,7,.45)
for i in range(18):note(17.9+i*.36,2+i%6,.2,.4*(-1)**i)
for j in range(6):note(24.7+j*.07,j+2,.24,(j-2.5)*.3)
for j,x in enumerate((10.,10.25,10.5)):put(wet,pluck(73-2*j,.5,1.2),x,.15,.1)                      # three dots: nothing more comes to mind
# the belts part like a curtain, and there is the phone
for j in range(6):note(27.62+j*.07,j+1,.15+.02*j,(j/2.5-1)*.6)
put(fx,sweep(.8,2600,500),27.55,.35);put(drum,thud(),28.24,.45)
note(28.02,4,.36,-.3);note(28.52,6,.36,.3)                                                            # scroll this - instead
wheel(29,.95,16,.2);put(fx,sweep(.9,600,2800),29,.28)
for a in(30.,30.5):wheel(a,.55,7,.16,1.1,1.4)
# the rows come out of it on both sides, one on every beat, each a little higher than the one before
for r,a in enumerate((31.,31.5,32.)):
    put(drum,thud(),a,.75);put(fx,sweep(.55,400+300*r,3800+900*r),a,.45)
    for j in range(5):
        for q in(-1,1):note(a+.02+j*.055,1+r+j,.17,q*(.15+.2*j))
put(bassb,boom(1.8),31.,.8)
wheel(33,.95,20,.2);put(fx,sweep(.95,500,3400),33.,.4)
for j in range(12):put(fx,tick(.9+.05*j),33.12+j*.075,.16,(j/5.5-1)*.8);note(33.12+j*.075,1+j%7,.12,(j/5.5-1)*.8)
# they go back into the glass, the page goes on and stops at Keep exploring, and then the glass opens over everything
put(fx,sweep(.6,4200,420),34.28,.4)
wheel(34.55,.95,16,.2);put(fx,sweep(.9,500,2600),34.55,.26);note(35.02,3,.32,-.2);note(35.14,5,.30,.2)
put(fx,sweep(1.,260,7000),36.,.75);put(wet,glide(50,81,.96),36.,.09,-.4);put(wet,glide(57,88,.96),36.,.06,.4)
put(bassb,boom(1.8),37.,.8)
# the two dots of the clock run into one, which falls to the middle and opens there: a sun
note(55.02,3,.2);put(fx,tick(1.5),55.21,.4);put(wet,glide(88,76,.33),55.19,.16);put(drum,thud(),55.5,.5);tone(74,55.5,.34)
for j in range(6):note(55.62+j*.07,j+1,.14+.02*j,(j/2.5-1)*.6)
J=28;put(fx,sweep(.75,2400,500),J+28.2,.4);note(J+28.36,2,.26)
# your journey: a ring of light on every beat
for i,m in enumerate((74,76,78,81,83,85,86)):x=J+29+.5*i;tone(m,x,.40+.03*i);tone(m-12,x,.2);put(fx,sweep(.5,700+250*i,2600+500*i),x,.22+.02*i);put(drum,thud(),x,.42+.04*i)
put(fx,sweep(.7,3600,260),J+32.95,.55);put(drum,thud(),J+33.68,.6)
for x,j in((33.6,2),(33.72,4),(35.05,3),(35.17,5),(37.05,1),(37.17,4)):note(J+x,j,.30,.3*(-1)**j)
for a in(34.55,36.5,40.5):wheel(J+a,.95,12);put(fx,sweep(.9,500,2400),J+a,.22)
# how sure, how right: everything stops, two blows, the second one lower. then the phone is put to sleep
for x,m,g in((41.0,81,.5),(41.5,76,.55)):tone(m,J+x,.8*g);tone(m-12,J+x,.45*g);put(drum,thud(),J+x,.62);put(bassb,boom(1.3),J+x,.42)
put(wet,drone([45,52],1.5,520,.05,.4),J+41.0,.30)
put(fx,tock(1.,.8),70.5,.8);put(wet,glide(69,45,.34),70.52,.10)
# every subject's score: the wheel comes out of the page, empties, and fills again: a note and a tick for each of the twenty-one, and the last one falls on the bar
put(fx,sweep(.6,500,3000),65.38,.4);put(wet,glide(81,57,.42),65.42,.10)
for i in range(21):x=66.+.05*i;p=.7*np.sin(i/21*2*np.pi);note(x,round(i*.56),.13+.005*i,p);put(fx,tick(.85+.035*i),x,.17,p)
put(drum,thud(),67.,.7);put(bassb,boom(1.5),67.,.5);[note(67.02+j*.05,4+j,.26,(j-2)*.3) for j in range(5)]
put(fx,sweep(.5,3000,500),67.86,.35);put(fx,tick(1.1),68.34,.3)
# the rest of the app. the pages of all the subjects turn over, from the middle outwards
Z=-28
for i in range(16):put(fx,turn(.34),Z+66.5+i*.085,.95)
# it builds itself, eight hills, three to a half beat, each a step higher, and on each its sign lights up; then its sun
for i in range(8):x=38.98+i/12;note(x,i+1,.22+.012*i,.5*(-1)**i);put(drum,thud(),x,.18+.02*i);put(fx,sweep(.3,400+150*i,1400+360*i),x-.1,.14);put(fx,tick(.8+.07*i),x+.15,.20,.4*(-1)**i)
put(wet,glide(62,81,.42),39.62,.10);tone(81,39.98,.34);tone(86,40.1,.22,.2)
# the sign of the first hill goes up to the top
put(wet,glide(69,86,.38),40.64,.10)
# the world around it changes, six times: the sun turns over
def io(q):return (q/4)**(1/3) if q<.5 else 1-(2*(1-q))**(1/3)/2
for a,m in((41.,78),(42.5,83),(44.,86),(45.,85),(46.5,88),(48.,90)):put(fx,turn(1.),a-.24,.9);put(fx,sweep(.5,300,2600),a-.42,.42);put(drum,thud(),a,.6);put(bassb,boom(1.3 if a%1 or a==41 else .95),a,.5);tone(m,a+.02,.34);[note(a+.06+j*.06,1+j,.18,(j-1.5)*.4) for j in range(4)]
# the hour runs back
for i in range(24):put(fx,clock(.6-.05*i),41.2+io((i+.5)/24),.24,.35*(-1)**i)
put(wet,glide(83,69,.95),41.22,.06)
# the arrow: air, and it is in, and it shakes
def shake():t=T(.5);return np.sin(2*np.pi*132*t)*np.exp(-t*9)*(1+.6*np.sin(2*np.pi*21*t))*.6
put(fx,sweep(.26,1800,6000),42.76,.55);put(fx,tock(1.,.7),43.,1.);put(drum,thud(),43.,.7);put(wet,shake(),43.,.42);tone(74,43.,.26)
# the vault: its wheel goes round and the bolt is home
def steel(d=.5):t=T(d);return sum(np.sin(2*np.pi*q*t)*np.exp(-t*r)*v for q,r,v in((612,9,.5),(1467,15,.32),(2713,24,.2),(4120,38,.12)))*np.minimum(1,t*900)
for i in range(9):put(fx,tick(.55+.03*i),44.02+.48*io((i+.5)/9),.30,-.3+.07*i)
put(fx,steel(),44.5,.42);put(fx,tock(1.,.55),44.5,1.);put(drum,thud(),44.5,.7)
# two people: one says, the other answers
def voice(m,d=.24):t=T(d);v=f(m)*(1+.045*np.sin(np.pi*t/d)*np.linspace(.2,1,len(t)));p=2*np.pi*np.cumsum(v)/SR;return lp(sum(np.sin(h*p)*np.exp(-((h*f(m)-720)/620)**2) for h in range(1,12)),2600)*np.sin(np.pi*t/d)**.6*.5
put(wet,voice(54),45.06,.30,-.5);put(wet,voice(57,.2),45.19,.24,-.5);put(wet,voice(66),45.34,.30,.5);put(wet,voice(69,.26),45.48,.26,.5);put(wet,voice(56,.2),45.76,.24,-.5);put(wet,voice(67,.24),45.94,.26,.5)
# the heart, twice
for x,g in((47.,.95),(47.18,.62),(47.5,.9),(47.68,.58)):put(drum,thud(),x,g);put(bassb,boom(.5),x,.32*g)
# the piece that was missing is in its place
put(wet,glide(74,86,.34),48.66,.09);put(fx,tock(1.,1.9),49.,.8);tone(83,49.,.34);tone(90,49.06,.26,.2)
# and the road is made of books
put(fx,sweep(.75,300,4200),49.4,.5);[note(49.5+j*.06,1+j,.2,(j/3.5-1)*.6) for j in range(8)]
Z=-24
# the books land on the quarters, the last one on the half
for i in range(6):put(drum,thud(),Z+74+.25*i,.55+.05*i);note(Z+74.02+.25*i,1+i,.26,.6*(-1)**i)
put(bassb,boom(1.6),Z+75.5,.9);[note(Z+75.52+j*.06,2+j,.28,(j-1.5)*.4) for j in range(4)]
# it opens: forty-four pages, and a quarter of an hour
put(fx,turn(1.2),Z+76.86,.95)
for j in range(44):put(fx,leaf(.7+.7*rng.random()),Z+77.17+1.24*(j/44)**.86,.30,.5-j/44)
for i in range(15):x=Z+77.16+1.54*(i+.5)/15;put(fx,clock(.05*i),x,.2,.35*(-1)**i);note(x,(0,2,1,3)[i%4]+i//5,.13,.5*(-1)**i)
put(drum,thud(),Z+79.0,.85);put(bassb,boom(1.6),Z+79.0,.45)
# fifteen minutes went by
put(drum,thud(),71.,.6);put(bassb,boom(1.6),71.,.35);note(71.12,1,.26);note(71.62,3,.18);note(72.12,2,.16)
# the question again, somebody types, and it winks
note(73.14,1,.26);note(73.62,2,.18)
tone(81,74.74,.26,-.2);tone(86,74.88,.34,.2)
for j in range(8):note(HIT+.02+j*.05,j%8,.26,(j/4-1)*.7)
tone(86,HIT,.5);note(78.07,5,.34);note(79.0,6,.34);note(79.82,4,.26);note(79.94,7,.30)
# sounds on the things that move
def load(n):
    r=subprocess.run(['ffmpeg','-loglevel','error','-i',f'{SFX}/{n}.mp3','-f','f32le','-ac','2','-ar',str(SR),'-'],capture_output=True);x=np.frombuffer(r.stdout,np.float32).reshape(-1,2).astype(float);x=x/max(1e-6,abs(x).max());i=np.argmax(abs(x).max(1)>.03);return x[i:]
S={n:load(n) for n in['whoosh','whoosh-short','whoosh-cinematic','pop','click','click-soft','key-press','impact-bass-1','impact-bass-2','sparkle']}
def s(n,t,g):put(fx,S[n],t,g)
for i,x in enumerate(TM['cat']+TM['one']):s('key-press',x,.20+.06*(i%3==0))
for i in range(38):s('key-press',11.08+(i+1)*1.22/39,.15+.05*(i%3==0))
for x,g in((.37,.32),(1.5,.28),(3.5,.55),(5.86,.9),(15,.75),(24.5,.4),(31,.65),(33,.4),(37,.65),(39.75,.3),(41,.55),(42.5,.45),(43,.35),(44,.5),(45,.42),(46.5,.42),(48,.5),(49,.4),(51.5,.7),(53,.45),(55,.6),(57,.35),(61,.55),(67,.5),(69,.35),(69.5,.4),(71,.35),(HIT,.9)):s('impact-bass-1',x,g)
for x,g in((3.3,.5),(7.5,.35),(13.6,.5),(17.4,.35),(24.45,.35),(27.5,.4),(30.95,.55),(32.95,.4),(37.,.6),(38.62,.5),(49.5,.5),(60.95,.5),(65.4,.35)):s('whoosh',x,g)
for x in(1.45,1.95,2.45,2.7,2.95,3.2,29.1,30.05,30.55,31.45,31.95,34.6,40.9,42.4,42.74,43.9,44.9,46.4,47.9,62.65,64.6,68.6):s('whoosh-short',x,.22)
for x,g in((44.5,.5),(49.,.5),(52.86,.6),(70.5,.7)):s('click',x,g)
s('pop',55.5,.34);s('pop',51.88,.22);s('pop',52.,.18);s('pop',79.82,.25);s('pop',79.94,.22);s('pop',41.01,.2)
# room, pump, mix
t=T(2.4);ir=rng.standard_normal((len(t),2))*np.exp(-t*2.8)[:,None];ir=hp(lp(ir,6500),260);ir/=np.sqrt((ir**2).sum(0))
rv=np.stack([fftconvolve(wet[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1)
m=hp((wet+.42*rv)*side[:,None],110)+bassb*side[:,None]*.9+drum+.16*np.stack([fftconvolve(drum[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1)*.4+fx*.7
g=np.ones(len(m));g[int((D-1.8)*SR):N]*=np.linspace(1,0,N-int((D-1.8)*SR))**1.5
for a,b,lo in((30.86,30.96,.06),(76.72,76.97,.03)):                                                    # a breath held, before it falls
    g*=np.interp(np.arange(len(m))/SR,(a-.04,a,b,b+.02),(1,lo,lo,1))
m=(m*g[:,None])[:N]
m=np.tanh(m/np.percentile(abs(m),99.7)*.9)*.8
m.astype(np.float32).tofile(f'score_{VAR}.f32')
subprocess.run(f'ffmpeg -loglevel error -y -f f32le -ar 48000 -ac 2 -i score_{VAR}.f32 -af loudnorm=I=-15:TP=-1.2:LRA=14:linear=true -ar 48000 score_{VAR}.wav',shell=True,check=True)
rms=[20*np.log10(np.sqrt((m[i*SR:(i+1)*SR]**2).mean())+1e-9) for i in range(D)];print(' '.join(f'{r:.0f}' for r in rms))
