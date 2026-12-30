# The film's score: written here, note by note, on the picture's own 120 BPM.
import numpy as np, subprocess, sys, json
from scipy.signal import butter,sosfilt,fftconvolve
SR=48000;D=108;N=SR*D;rng=np.random.default_rng(7);SFX=sys.argv[1];VAR=sys.argv[2]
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
# the chord of each two-second bar. four, turning, until the first question; then where the picture goes
WHERE={31:0,33:1,35:2,37:3,39:4,41:2,43:3,45:0,47:2,49:3,51:5,53:2,55:3,57:4,59:0,61:5,63:2,65:3,67:1,69:4,71:5,73:0,75:1,77:2,79:3,81:0,83:4,85:5,87:2,89:3,91:0,93:3,95:5,97:2,99:2,101:3,103:0,105:3,107:0}
STOP={37:.45,51:1.22,95:.9}                          # bars whose chord is cut short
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
 pad=[(31.3, 0.75), (33, 0.9), (35, 1.05), (37, 0.9), (38.9, 0.3), (39, 0.32), (41, 0), (42.9, 0), (43, 0.95), (45, 0.5), (47, 0.6), (49, 0.8), (51, 1.2), (52.9, 0.2), (53, 0.28), (55, 0.7), (57, 0.5), (59, 0.85), (61, 1.0), (63, 0.75), (65, 0.85), (67, 0.7), (69, 0.32), (71, 0.95), (72.9, 0.9), (73, 0.7), (75, 0.95), (77, 1.05), (78.9, 0.9), (79, 0.85), (83, 1), (85, 1.2), (86.1, 0.8), (86.9, 0.7), (87, 0.3), (88.9, 0.3), (89, 0.45), (90.9, 0.5), (91, 0.9), (93, 1.1), (95, 1.2), (96.9, 0), (100.9, 0), (101, 0.26), (102.9, 0.3)],
 cut=[(31.3, 1900), (33, 2700), (35, 3800), (37, 2400), (39, 650), (41, 600), (43, 2700), (45, 900), (47, 1300), (49, 2500), (51, 4800), (53, 700), (55, 2500), (57, 1200), (59, 2200), (61, 3300), (63, 1200), (65, 1900), (67, 1500), (69, 700), (71, 3200), (72.9, 2400), (73, 1500), (74.9, 2800), (75, 4000), (77, 4800), (77.5, 1900), (78.9, 2000), (79, 2600), (83, 3800), (85, 5200), (86.9, 3000), (87, 900), (90.9, 900), (91, 1800), (93, 3300), (95, 5000), (97, 700), (101, 800), (102.9, 1500)],
 bass=[(31.3, 0.5), (31.9, 0.55), (32, 0.8), (34, 1.0), (37.4, 1.05), (37.5, 0), (43.2, 0), (43.3, 0.45), (44.9, 0.45), (45, 0), (45.2, 0), (45.3, 0.8), (47.3, 0.8), (47.5, 0.65), (49.9, 0.7), (50.0, 1), (52.2, 1.1), (52.24, 0), (55.4, 0), (55.5, 0.78), (56.9, 0.82), (56.98, 0), (58.9, 0), (59, 0.4), (62.4, 0.5), (62.5, 0.75), (63.6, 0.72), (63.8, 0.3), (64.9, 0.35), (65, 0.5), (67.8, 0.5), (67.9, 0), (69.9, 0), (70, 0.62), (71.1, 0.75), (71.2, 0), (72.9, 0), (73, 0.4), (74.9, 0.55), (75, 1.05), (77.4, 1.05), (77.5, 0.45), (78.9, 0.45), (79, 0.95), (85, 1.05), (85.1, 0.5), (86.9, 0.5), (87, 0), (88.95, 0), (89, 0.4), (90.9, 0.4), (91, 0.4), (91.4, 0.4), (91.5, 0.8), (95.4, 1.05), (95.5, 0.4), (95.9, 0), (102.95, 0)],
 kick=[(31.3, 0.55), (31.9, 0.6), (32, 0.8), (34, 0.95), (37.4, 1), (37.5, 0), (45.2, 0), (45.3, 0.55), (47.4, 0.62), (47.5, 0.45), (49.9, 0.6), (50.0, 0.9), (52.2, 1.05), (52.24, 0), (55.4, 0), (55.5, 0.7), (56.9, 0.75), (56.98, 0), (62.4, 0), (62.5, 0.6), (63.6, 0.6), (63.7, 0), (64.9, 0), (65, 0.45), (67.4, 0.6), (67.5, 0), (69.9, 0), (70, 0.7), (71.1, 0.85), (71.2, 0), (72.9, 0), (73, 0.5), (74.9, 0.66), (75, 1), (77.4, 1), (77.5, 0), (78.95, 0), (79, 0.85), (84.9, 1), (85.1, 0), (90.95, 0), (91, 0), (91.4, 0), (91.5, 0.7), (95.4, 1), (95.5, 0), (102.95, 0)],
 clap=[(31.3, 0), (32.9, 0), (33, 0.5), (37.4, 0.85), (37.5, 0), (49.9, 0), (50.0, 0.5), (52.2, 0.9), (52.24, 0), (55.4, 0), (55.5, 0.5), (56.9, 0.6), (56.98, 0), (72.9, 0), (73, 0), (74.95, 0), (75, 0.7), (77.4, 0.75), (77.5, 0), (78.95, 0), (79, 0.5), (84.9, 0.8), (85, 0), (90.95, 0), (91, 0), (92.9, 0), (93, 0.5), (95.4, 0.85), (95.5, 0), (102.95, 0)],
 hat=[(31.3, 0.2), (33, 0.6), (37.4, 0.95), (37.5, 0), (45.2, 0), (45.3, 0.5), (47.4, 0.6), (47.5, 0.35), (50.0, 0.7), (52.2, 1.1), (52.24, 0), (55.4, 0), (55.5, 0.6), (56.9, 0.7), (56.98, 0), (62.4, 0), (62.5, 0.35), (63.6, 0.35), (63.7, 0), (64.9, 0.05), (65, 0.3), (67.4, 0.4), (67.5, 0.05), (69.9, 0.05), (70, 0.5), (71.1, 0.85), (71.2, 0), (72.9, 0), (73, 0.4), (74.9, 0.7), (75, 1), (77.4, 1), (77.5, 0.1), (78.95, 0.15), (79, 0.6), (84.9, 0.95), (85.1, 0.08), (87, 0), (90.95, 0), (91, 0), (91.4, 0), (91.5, 0.4), (95.4, 1), (95.5, 0.1), (95.85, 0), (102.95, 0)],
 arp=[(31.3, 0.3), (33, 0.7), (35, 0.9), (37.4, 1), (37.5, 0), (43.2, 0), (43.3, 0.5), (44.9, 0.6), (45, 0.15), (45.3, 0.5), (47.4, 0.6), (47.5, 0.4), (50.0, 0.8), (52.2, 1.25), (52.24, 0), (55.4, 0), (55.5, 0.7), (56.9, 0.8), (56.98, 0), (58.9, 0.05), (59, 0.3), (62.4, 0.4), (62.5, 0.75), (63.7, 0.5), (64, 0.08), (65, 0.4), (67.5, 0.6), (67.6, 0.15), (69.9, 0.05), (70, 0.6), (71.1, 1.05), (71.2, 0), (72.9, 0.1), (73, 0.45), (74.9, 0.8), (75, 1.05), (77.4, 1.15), (77.6, 0.35), (78.9, 0.4), (79, 0.6), (84.9, 0.95), (85.2, 0.35), (86.9, 0.35), (87, 0), (90.95, 0), (91, 0.3), (91.5, 0.5), (95.4, 1), (95.5, 0.4), (95.85, 0), (102.95, 0)],
 tune=[(31.3, 0), (33.9, 0), (34, 0.8), (35.4, 0.9), (37.3, 1), (37.4, 0), (43.2, 0), (43.3, 1), (44.9, 1), (45, 0), (49.9, 0), (50.0, 0.5), (52, 0.8), (52.1, 0), (55.4, 0), (55.5, 0.9), (56.9, 0.9), (56.98, 0), (62.4, 0), (62.5, 1), (63.7, 0.95), (63.8, 0), (72.9, 0), (73, 0.45), (75, 1), (77.4, 1), (77.5, 0.5), (78.9, 0.5), (79, 0.35), (83, 0.45), (85, 0.95), (86.9, 0.6), (87, 0), (90.95, 0), (91, 0), (92.9, 0), (93, 0.8), (95.3, 1), (95.35, 0), (102.95, 0)])
HIT=103;TAIL=dict(pad=[(0,1),(4,.9)],cut=[(0,4200),(5,2200)],bass=[(0,1),(4,.8)],kick=[(0,1),(3.9,1),(4.1,0)],clap=[(0,.75),(3.9,.75),(4,0)],hat=[(0,.85),(3.9,.8),(4,0)],arp=[(0,.7),(4,.35),(6,0)],tune=[(0,1.05),(4,.6),(6,0)])
LV={k_:OP[k_]+MID[k_]+[(HIT+x_,v_) for x_,v_ in TAIL[k_]] for k_ in OP}
MEL=[[81,78,76,78,74],[81,78,76,73,76],[78,76,74,76,71],[74,76,78,81,83],[79,76,74,71,74],[81,79,76,74,76]]
t=-1
while t<D:                                            # bars of two seconds: ... 15, 17, 19 ...
    n=int(round((t-17)/2));c=chord(n);u=max(t,0)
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
for a,d in((2.4,1.1),(15.2,1.8),(30.0,1.0),(49.9,2.34),(55.9,1.1),(63.0,1.0),(70.0,1.2),(73.7,1.25),(78.05,.9),(85.7,1.25),(94.2,1.3),(102.25,.75)):put(fx,riser(d),a,.8)
for a in(3.5,17,26.5,34,50,75,HIT):put(drum,C,a,.5);put(fx,hp(rng.standard_normal((SR*2,2)),5000)*np.exp(-T(2)*2.6)[:,None]*.16,a,1)
# the picture's own notes, always from the chord that is sounding
def note(t,i,g=.4,pan=0):c=CH[chord(int(np.floor((t-17)/2)))];put(wet,bell(c[i%4]+12*(1+i//4),1.6),t,g,pan)
def tone(m,t,g=.4,pan=0,d=1.6):put(wet,bell(m,d),t,g,pan);put(wet,pluck(m,.8,2.6),t,.6*g,pan)
for i,x in enumerate((1.75,2.375,2.875,3.25)):note(x,i+1,.35)
for i in range(20):note(15.65+i*.065,i%8,.16,(i/10-1)*.8)
note(17.3,7,.45)
for i in range(18):note(19.9+i*.36,2+i%6,.2,.4*(-1)**i)
for j in range(6):note(26.7+j*.07,j+2,.24,(j-2.5)*.3)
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
# the belts part, one card is left, and we fall into it
for j in range(7):note(30.42+j*.075,j+1,.13+.02*j,(j/3-1)*.6)
put(drum,thud(),30.99,.8);put(bassb,boom(1.1),30.99,.5)
# one, two, four, eight, sixteen: the tune goes up, and everybody knows the next note
for x,m,g in((31,74,.42),(32,76,.46),(32.5,78,.5),(33,81,.54),(33.5,83,.6)):tone(m,x,g);tone(m-12,x,g*.4)
for x in(32,32.5,33,33.5):put(fx,slice_(),x-.03,.42,.15);put(drum,thud(),x+.06,.32)
put(fx,turn(1.),34.72,.95);tone(86,35.5,.62);tone(74,35.5,.3)                                              # thirty-two, of course
for j,m in enumerate((86,83,86)):tone(m,35.74+.125*j,.24,.3,.7)
tone(81,36.5,.4)
# the sixth dot. the lights go down, and somebody counts: a semitone for every piece
for q in range(5):put(fx,slice_(),37.47+.035*q,.34,.4*(q/2-1))
tone(83,37.5,.5);put(drum,thud(),38.0,.9);put(bassb,boom(1.4),38.0,.55);put(wet,drone([38,45],3.1,380,.5,.2),38.1,.38)
for n,x in enumerate(TM['count'],1):
    q=n/31;put(fx,tock(1,.8+.7*q),x,.16+.22*q,.45*np.sin(n*1.3));put(wet,pluck(54+n,.5+.5*q,2.0),x,.15+.22*q,.3*np.sin(n*1.3));put(wet,bell(54+n,.5+q),x,.05+.16*q)
tone(85,TM['count'][-1],.42,0,.9)                                                                             # one short. the next note does not come
for x,g in((42.0,.8),(42.5,1.15)):put(bassb,boom(1.2),x,.7*g);put(drum,C,x,.3*g)
note(42.02,2,.3);note(42.52,1,.3);note(42.58,0,.26)
put(fx,turn(1.15),43.22,.95);[note(43.62+j*.07,j+1,.28,(j-2)*.35) for j in range(5)]
put(drum,thud(),44.98,.55);put(fx,tock(1,.7),44.98,.4)
# the road
x=T(2.3);put(fx,lp(hp(rng.standard_normal((len(x),2)),180),900)*env(len(x),.5,.5)[:,None],45.3,.10)
for i in range(14):put(fx,clock(.2*i/14),46.0+1.4*i/14,.13+.004*i,.35*(-1)**i)                                  # the hour going by
for x,g in zip(TM['flips'],(.95,.9,.9,1.,1.)):put(fx,turn(g),x-.16,.9);put(fx,tock(1,1.3),x+.13,.3)
note(47.62,3,.34);note(47.75,5,.24);tone(81,50.02,.42);tone(83,50.645,.46);tone(85,51.27,.5)
put(fx,sweep(1.0,300,7000),51.24,.75);put(wet,glide(50,86,.96),51.27,.10,-.4);put(wet,glide(57,93,.96),51.27,.07,.4)
put(bassb,boom(),52.5,1.2);put(wet,drone([38,45,50],1.9,480,.02,1.2),52.5,.42);note(52.56,1,.16)
for i in range(15):q=i/14;put(fx,clock(.4+.6*q),53.70+1.25*q,.12+.12*q,.35*(-1)**i)
put(drum,thud(),54.97,.6)
for x,j in((55.54,4),(55.79,2),(55.91,3),(56.16,5),(56.41,4)):note(x,j,.36,.3*(-1)**j)
# the flash of a speed camera
def shutter():t=T(.5);n=rng.standard_normal((len(t),2));return (hp(n,2600)*np.exp(-t*16)[:,None]*.6+np.sin(2*np.pi*2350*t)[:,None]*np.exp(-t*9)[:,None]*.10+lp(n,1400)*(np.exp(-t*160)+np.exp(-np.abs(t-.085)*170))[:,None]*.9)
put(fx,shutter(),56.98,1.);note(57.2,1,.2);note(57.75,3,.16)
# where do you stand: the note goes where the hand goes
put(wet,glide(74,66,.95),58.42,.13,-.4);put(wet,glide(62,54,.95),58.42,.08,-.2);note(59.2,0,.2);[note(59.54+j*.08,j+2,.26,(j-1.5)*.4) for j in range(4)]
put(wet,glide(66,78,1.05),61.52,.14,.4);put(wet,glide(54,66,1.05),61.52,.09,.2);[note(62.44+j*.07,j+2,.28,(j-2)*.35) for j in range(5)]
# a hundred thousand people
put(bassb,boom(1.6),64.0,.6);put(fx,sweep(2.1,2600,240),64.3,.42);put(wet,drone([38,45,50],4.4,620,.8,.6),64.1,.34)
for i in range(26):q=i/25;note(64.45+1.8*q**.8,(0,2,4,3,5,7,6,8)[i%8],.05+.10*q,np.sin(i*2.1)*.9)
put(fx,sweep(1.15,900,5200),66.58,.62);[note(66.62+j*.045,j%10,.07+.004*j,np.sin(j*.7)*.95) for j in range(24)]
put(fx,sweep(.95,3800,300),67.58,.55)
for i in range(8):put(fx,tick(1+.06*i),67.92+.0725*i,.30,.6*(-1)**i)
def ring(a=1):t=T(.55);return sum(np.sin(2*np.pi*fr*t+1.1*np.exp(-t*9)*np.sin(2*np.pi*fr*2.76*t))*np.exp(-(t-o)*np.where(t>o,9.,0))*(t>=o)*np.minimum(1,np.maximum(0,t-o)*900) for fr,o in((1318.5,0),(1108.7,.115)))*a
for x,g in((68.5,1),(68.83,.85),(69.16,.7)):put(wet,ring(),x,.30*g);put(fx,ring(),x,.16*g)
put(bassb,boom(1.5),68.5,.85);put(drum,thud(),69.25,.5);put(drum,thud(),69.55,.6)
# and then all the others
put(fx,sweep(1.3,260,4200),69.92,.55)
for i,x in enumerate(TM['rings']):t=T(.4);fr=(1108.7,1318.5,1480,1760,2217)[i%5];put(wet,np.sin(2*np.pi*fr*t+np.exp(-t*12)*np.sin(2*np.pi*fr*2.76*t))*np.exp(-t*(9 if i<12 else 16))*np.minimum(1,t*900),x+.004*rng.random(),.14 if i<12 else .055,np.sin(i*2.4)*.95)
put(drum,thud(),71.12,.8);tone(86,71.44,.55,.35,2.2);tone(74,71.44,.2,.35,2.2)
# the rest of the app. the pages of all the subjects turn over, from the middle outwards
Z=10
for i in range(16):put(fx,turn(.34),Z+66.5+i*.085,.95)
for j in range(8):note(Z+67.62+j*.07,j,.20,(j/4-1)*.7)
# a path: every step is a note, and each chapter starts a little higher
for n,i in enumerate((1,2,3, 2,3,4,5, 4,6,8)):x=Z+69+.5*n;note(x,i,.42);note(x+.125,i+1,.14,.5);put(fx,tock(.8,1.4),x,.34)
# the books land on the quarters, the last one on the half
for i in range(6):put(drum,thud(),Z+74+.25*i,.55+.05*i);note(Z+74.02+.25*i,1+i,.26,.6*(-1)**i)
put(bassb,boom(1.6),Z+75.5,.9);[note(Z+75.52+j*.06,2+j,.28,(j-1.5)*.4) for j in range(4)]
# it opens: forty-four pages, and a quarter of an hour
put(fx,turn(1.2),Z+76.86,.95)
for j in range(44):put(fx,leaf(.7+.7*rng.random()),Z+77.17+1.24*(j/44)**.86,.30,.5-j/44)
for i in range(15):x=Z+77.16+1.54*(i+.5)/15;put(fx,clock(.05*i),x,.2,.35*(-1)**i);note(x,(0,2,1,3)[i%4]+i//5,.13,.5*(-1)**i)
put(drum,thud(),Z+79.0,.85);put(bassb,boom(1.6),Z+79.0,.45);note(Z+79.12,1,.26);note(Z+79.62,3,.18);note(Z+80.12,2,.16)
# your journey: a ring of light on every beat, and this time the last note is the one you were waiting for
for i,m in enumerate((74,76,78,81,83,85,86)):x=91.5+.5*i;tone(m,x,.40+.03*i);tone(m-12,x,.2);put(fx,sweep(.5,700+250*i,2600+500*i),x,.22+.02*i);put(drum,thud(),x,.42+.04*i)
put(fx,sweep(.5,3600,260),95.48,.6)
# one, two, three, four. nothing else: the room is as quiet as you are
for x,m in((96.5,74),(97,76),(97.5,78),(98,81)):tone(m,x,.40,0,1.1)
put(wet,drone([38],2.4,240,.6,.6),98.6,.10)
put(bassb,boom(1.8),100.98,.7);put(wet,drone([43,50,59],2.0,900,.05,.8),100.98,.30);note(101.02,2,.2)
[note(102.3+j*.05,j+1,.26,(j-1.5)*.4) for j in range(4)]
for j in range(8):note(HIT+.02+j*.05,j%8,.26,(j/4-1)*.7)
tone(86,HIT,.5);note(104.07,5,.34);note(105.0,6,.34);note(105.82,4,.26);note(105.94,7,.30)
# sounds on the things that move
def load(n):
    r=subprocess.run(['ffmpeg','-loglevel','error','-i',f'{SFX}/{n}.mp3','-f','f32le','-ac','2','-ar',str(SR),'-'],capture_output=True);x=np.frombuffer(r.stdout,np.float32).reshape(-1,2).astype(float);x=x/max(1e-6,abs(x).max());i=np.argmax(abs(x).max(1)>.03);return x[i:]
S={n:load(n) for n in['whoosh','whoosh-short','whoosh-cinematic','pop','click','click-soft','key-press','impact-bass-1','impact-bass-2','sparkle']}
def s(n,t,g):put(fx,S[n],t,g)
for i,x in enumerate(TM['cat']):s('key-press',x,.20+.06*(i%3==0))
for i in range(38):s('key-press',12.75+(i+1)*1.6/39,.15+.05*(i%3==0))
for x,g in((1.,.4),(3.5,.45),(17,.7),(26.5,.4),(31,.55),(34,.4),(45.35,.35),(50.0,.4),(50.625,.45),(51.25,.55),(52.5,.8),(57,.8),(64,.4),(71.42,.35),(75,.6),(79,.45),(85.5,.7),(87,.45),(89,.6),(91.5,.45),(94.5,.6),(HIT,.9)):s('impact-bass-1',x,g)
for x,g in((15.5,.5),(19.4,.35),(26.45,.35),(29.6,.4),(30.42,.45),(36.98,.35),(43.18,.5),(44.88,.4),(47.42,.45),(56.85,.3),(64.75,.4),(67.55,.5),(69.9,.5),(72.72,.35),(75.0,.6),(76.62,.5),(83.7,.35),(95.45,.4)):s('whoosh',x,g)
for x in(1.7,2.33,2.83,3.2,73.86,74.40,74.86):s('whoosh-short',x,.22)
for x,g in((35.5,.6),(36.5,.6),(58.44,.5),(61.56,.5),(68.5,.6),(86.86,.6)):s('click',x,g)
s('pop',64.05,.25);s('pop',85.88,.22);s('pop',86.0,.18);s('pop',91.02,.3);s('pop',105.82,.25);s('pop',105.94,.22)
# room, pump, mix
t=T(2.4);ir=rng.standard_normal((len(t),2))*np.exp(-t*2.8)[:,None];ir=hp(lp(ir,6500),260);ir/=np.sqrt((ir**2).sum(0))
rv=np.stack([fftconvolve(wet[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1)
m=hp((wet+.42*rv)*side[:,None],110)+bassb*side[:,None]*.9+drum+.16*np.stack([fftconvolve(drum[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1)*.4+fx*.7
g=np.ones(len(m));g[int((D-1.8)*SR):N]*=np.linspace(1,0,N-int((D-1.8)*SR))**1.5
for a,b,lo in((41.62,41.97,.05),(52.24,52.47,0.),(95.96,96.45,.02)):                                       # and true silence where the picture stops
    q=np.interp(np.arange(len(m))/SR,(a-.04 if a!=41.62 else 41.36,a,b,b+.02),(1,lo,lo,1));g*=q
m=(m*g[:,None])[:N]
m=np.tanh(m/np.percentile(abs(m),99.7)*.9)*.8
m.astype(np.float32).tofile(f'score_{VAR}.f32')
subprocess.run(f'ffmpeg -loglevel error -y -f f32le -ar 48000 -ac 2 -i score_{VAR}.f32 -af loudnorm=I=-15:TP=-1.2:LRA=14:linear=true -ar 48000 score_{VAR}.wav',shell=True,check=True)
rms=[20*np.log10(np.sqrt((m[i*SR:(i+1)*SR]**2).mean())+1e-9) for i in range(D)];print(' '.join(f'{r:.0f}' for r in rms))
