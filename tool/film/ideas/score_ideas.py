# the sound of the ideas, and the whole reel of them: the cats, then one title and one idea after the other
import ast,json,os,sys,subprocess,numpy as np
SFX=sys.argv[1];src=ast.parse(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../score.py')).read());keep=[]
for n in src.body:
    if isinstance(n,(ast.Import,ast.ImportFrom,ast.FunctionDef)):keep.append(n)
    elif isinstance(n,ast.Assign) and any(isinstance(x,ast.Name) and x.id in('SR','f') for t in n.targets for x in ast.walk(t)):keep.append(n)
sys.argv=['x',SFX,'H'];exec(compile(ast.Module(keep,[]),'score24','exec'));rng=np.random.default_rng(6);SR=48000
S={n:load(n) for n in('key-press','pop','click-soft')};J=json.loads(json.loads(open('ideas_t.json').read()) if open('ideas_t.json').read().startswith('"') else open('ideas_t.json').read())
ir=None
def scene(a,d,f_,peak=.34):
    global N,wet,drum,fx,ir
    N=int(SR*d);wet,drum,fx=[np.zeros((N+SR*8,2)) for _ in range(3)];f_(lambda t:t-a)
    if ir is None:
        t=T(2.4);ir=rng.standard_normal((len(t),2))*np.exp(-t*2.8)[:,None];ir=hp(lp(ir,6500),260);ir/=np.sqrt((ir**2).sum(0))
    rv=np.stack([fftconvolve(wet[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1);m=(hp(wet+.42*rv,110)+drum+fx*.7)[:N]
    m*=peak/np.percentile(abs(m),99.7);m=.8*np.tanh(m*(2.1 if peak>.3 else 1)/.8);m[-2400:]*=np.linspace(1,0,2400)[:,None];return m
def tone(m,t,g=.4,pan=0,d=1.6):put(wet,bell(m,d),t,g,pan);put(wet,pluck(m,.8,2.6),t,.6*g,pan)
def title(z):tone(62,z(.05),.22);tone(69,z(.16),.16);put(drum,thud(),z(.05),.4)
def two(z):
    tone(74,z(90.1),.2);tone(78,z(90.4),.14)
    for c,m in enumerate([62,64,66,69,71,74,76,78,81,83,86,88,90]):
        put(wet,pluck(m,.5,2.4),z(90.85+c*.115),.40,-.8+c*.13);put(wet,bell(m,.9),z(90.85+c*.115),.10,-.8+c*.13)
        for r in range(3):put(fx,leaf(1+.05*c),z(90.85+c*.115+r*.045),.22,-.8+c*.13)
    put(wet,drone([50,57,62,66,69],2.2,1500,.3,.8),z(92.35),.26);put(drum,thud(),z(92.4),.8);put(fx,sweep(.5,2400,400),z(93.0),.22)
    for i,x in enumerate(J['k']):put(fx,S['key-press'],z(x),.26+.06*(i%3==0))
    tone(69,z(94.3),.2)
def three(z):
    P,Q,V,M=[J['d'][k] for k in('play','turn','back','three')]
    put(fx,sweep(.5,400,3000),z(96.02),.4);put(drum,thud(),z(96.5),.9);tone(69,z(96.5),.2,-.4);tone(73,z(97.02),.2,.4)
    put(fx,S['click-soft'],z(P+18/30),.5)
    u=lambda q:4*q**3 if q<.5 else 1-(-2*q+2)**3/2
    last=0
    for i in range(1,21):
        v=round(8.2*u(i/20))
        if v!=last:put(fx,tock(1,1+.07*v),z(P+(22+i)/30),.5);put(wet,pluck(62+v,.3,2),z(P+(22+i)/30),.2);last=v
    for i,v in enumerate((7,6)):put(fx,tock(1,1+.07*v),z(P+(49+4*i)/30),.5)
    put(fx,S['click-soft'],z(P+75/30),.9);put(fx,turn(1.1),z(Q),1.);put(drum,thud(),z(Q+.5),.7)
    for m,x in((74,V+.52),(78,V+.82),(81,V+1.12)):put(fx,S['pop'],z(x),.5);tone(m,z(x),.3)
    put(wet,drone([50,57,62,66,69],1.9,1300,.2,.8),z(M),.28);put(drum,thud(),z(M+.02),1.);put(fx,sweep(.45,600,5000),z(103.3),.3)
def five(z):
    for g in(0,.22):put(drum,buzz(),z(104.08+g),.5)
    tone(86,z(104.12),.24);tone(93,z(104.22),.16);put(wet,drone([50,57,60,65],2.1,800,.3,.9),z(104.3),.18)
    for i,m in enumerate((62,66,69,74)):put(wet,pluck(m,.9,2),z(106.0+i*.1),.34,-.4+.25*i)
    tone(86,z(107.12),.34);tone(90,z(107.24),.28);tone(93,z(107.36),.2);put(wet,drone([50,57,62,66,69],2.6,1400,.25,1.2),z(107.1),.30);put(drum,thud(),z(107.14),.8)
def last(z):
    for i,m in enumerate((62,66,69,74,78)):tone(m,z(.1+i*.12),.2,-.5+.25*i)
def wav(p,a,d):return np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-ss',str(a),'-t',str(d),'-i',p,'-f','f32le','-ac','2','-ar','48000','-'],capture_output=True).stdout,np.float32).reshape(-1,2).astype(float)[:int(d*SR)].copy()
TT=[102,87,66,69,69,150];four=wav('../invio/idea-per-il-mezzo.mp4',0,3.5);four[-7200:]*=np.linspace(1,0,7200)[:,None]
parts=[('cats',wav('score_P.wav',0,659/30)),('t1',scene(0,TT[0]/30,title,.16)),('t2',scene(0,TT[1]/30,title,.16)),('2',scene(90,6,two)),('t3',scene(0,TT[2]/30,title,.16)),('3',scene(96,8,three)),('t4',scene(0,TT[3]/30,title,.16)),('4',four),('t5',scene(0,TT[4]/30,title,.16)),('5',scene(104,6,five)),('end',scene(0,TT[5]/30,last,.2))]
for n,x in parts:print(n,round(len(x)/SR,3),'rms',round(20*np.log10(np.sqrt((x**2).mean())+1e-9),1),'peak',round(abs(x).max(),2),end=' | ')
o=np.clip(np.concatenate([x for _,x in parts]),-.95,.95);o.astype(np.float32).tofile('ideas.f32');subprocess.run('ffmpeg -loglevel error -y -f f32le -ar 48000 -ac 2 -i ideas.f32 ideas.wav',shell=True,check=True);print('\n',len(o)/SR)
