# The music of the short piece for the middle: the film's own instruments (score.py), fifteen seconds
import ast,json,sys
from bisect import bisect_right
KEEP={'SR','D','N','rng','SFX','VAR','dry','wet','bassb','drum','fx','f','K','C','CH','BS','side','MEL','S'};body=[]
SRC=open('score.py').read()
for n in ast.parse(SRC).body:
    if isinstance(n,(ast.Import,ast.ImportFrom,ast.FunctionDef)):body.append(n)
    elif isinstance(n,ast.Assign):
        names={e.id for t in n.targets for e in(t.elts if isinstance(t,ast.Tuple)else[t])if isinstance(e,ast.Name)}
        if names and names<=KEEP:
            if names=={'D'}:n.value=ast.copy_location(ast.Constant(15),n.value)
            body.append(n)
exec(compile(ast.Module(body,[]),'score.py','exec'))
T4=[0,3.5,6.5,9.5,13];SC=[2,3,4,5,0];KEYS=json.load(open('times_M.json'))['keys']
def chord(t):return SC[max(0,min(4,bisect_right(T4,t+1e-6)-1))]
def groove(a,b,c,g=1):
    put(wet,pad(CH[c],b-a-.05,3600),a,.40*g)
    for q in range(round((b-a)/.125)):
        x=a+q*.125
        if q%4==0:k(x,.95*g)
        if q%8==4:put(drum,C,x,.75*g)
        put(drum,hat(.09 if q%4==2 else .035),x,(.8 if q%4==2 else .4)*g,.25*(-1)**q)
        if q%4!=1:put(bassb,bass(BS[c],.2 if q%4 else .11),x,.50*(1 if q%4 else .62)*g)
        put(wet,pluck(CH[c][[0,2,1,3,2,0,3,1][q%8]]+12,.6,2.2),x,.17*g,.5*(-1)**q)
    for q,m in zip((0,.375,.75,1.25,1.5),MEL[c]):
        if a+q<b-.05:put(wet,pluck(m,.9,2.4),a+q,.34*g,.15);put(wet,bell(m+12,1.3),a+q,.12*g,-.2)
# three times: something sure of itself, then hardly anything while somebody asks, then the answer
for a,b in zip(T4[:3],T4[1:4]):
    R=a+1.5;c=chord(a);k(a,.9);put(drum,C,a,.45);put(wet,pad(CH[c],.60,4600),a,.46);put(bassb,bass(BS[c],.5),a,.5)
    put(wet,pad(CH[c],.75,480),a+.62,.17);put(fx,riser(.42),R-.42,.5)
    put(bassb,boom(1.5),R,.75);groove(R,b,c)
# five stars, five notes; then the only two people who gave them
for i in range(5):tone(CH[2][(0,1,2,3,0)[i]]+12*(1+(i==4)),.13+.075*i,.26+.03*i,(i-2)*.25);s('pop',.13+.075*i,.16)
for i,x in enumerate((1.62,1.96)):s('pop',x,.42);tone(74-5*i,x,.42,(-.4,.4)[i]);put(fx,turn(.7),x-.12,.6)
# a price struck out, a price that falls into place; then a year on one note
put(fx,slice_(),3.68,.85);put(drum,thud(),3.90,.75);s('pop',4.06,.3);tone(83,3.92,.3)
put(wet,glide(79,79,.74),5.04,.30);put(fx,tick(.8),5.1,.4);tone(67,5.72,.5);tone(62,5.72,.4);put(drum,thud(),5.72,.7)
# up it goes; and down again
put(wet,glide(59,90,.58),6.58,.26);put(fx,sweep(.6,400,6000),6.58,.5);note(7.12,7,.4)
put(wet,glide(90,59,.86),7.92,.24);put(fx,sweep(.85,5200,300),7.92,.55);tone(71,8.72,.42);tone(64,8.80,.34)
# one man in the light
put(wet,drone([45,52,57],1.7,620,.05,.35),9.5,.34);put(bassb,boom(1.5),9.5,.45);tone(69,9.52,.34,-.3);tone(76,9.84,.38,.3)
# the lights come on, and there is no end to them
put(fx,riser(.5),10.5,.7);k(11,1);put(bassb,boom(2.2),11,1.);put(drum,C,11,.55);put(wet,pad(CH[5]+[81],1.55,5200),11,.55);put(bassb,bass(33,1.5),11,.55);put(fx,sweep(1.5,260,6500),11,.9)
for i in range(64):
    x=11+1.42*(i/64)**.62;put(wet,pluck(CH[5][(i*5)%4]+12*(1+(i*7)%3),.5,2),x,.09+.05*(i/64),((i*37)%21-10)/11)
for q in range(1,12):put(drum,hat(.05),11+q*.125,.3+.05*q,.25*(-1)**q)
k(11.5,.9);k(12,.95);put(drum,C,11.5,.6)
# then they are gone, and he is still there
tone(93,12.62,.34);put(fx,riser(.42),12.56,.45)
# the line
k(13,1);put(drum,C,13,.6);put(bassb,boom(2.4),13,.9);put(wet,pad(CH[0],1.95,4200),13,.62);put(bassb,bass(BS[0],1.6),13,.55)
for j in range(8):note(13.02+j*.05,j%8,.26,(j/4-1)*.7)
for q,m in zip((0,.375,.75,1.25),MEL[0]):put(wet,pluck(m,.9,2.4),13+q,.32,.15);put(wet,bell(m+12,1.3),13+q,.12,-.2)
for i,x in enumerate(sum(KEYS,[])):s('key-press',x,.24+.06*(i%3==0))
for x,g in((0,.6),(1.5,.55),(3.5,.45),(5,.55),(6.5,.45),(8,.55),(9.5,.4),(11,.95),(13,.85)):s('impact-bass-1',x,g)
for x in(1.4,4.88,7.9):s('whoosh-short',x,.3)
s('whoosh',10.9,.6)
mix=SRC[SRC.index('# room, pump, mix'):];a=mix.index('g=np.ones(len(m))');b=mix.index('m=(m*g[:,None])[:N]')
exec(mix[:a]+"g=np.ones(len(m));g[int((D-1.1)*SR):N]*=np.linspace(1,0,N-int((D-1.1)*SR))**1.3\nfor a_,b_,lo in((3.44,3.49,.2),(6.44,6.49,.2),(9.42,9.49,.06),(12.90,12.98,.05)):g*=np.interp(np.arange(len(m))/SR,(a_-.04,a_,b_,b_+.012),(1,lo,lo,1))\n"+mix[b:])
