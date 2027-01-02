# the sound of the two cats, and the short cut made with it: the first 10.9 s of the film, the name, the cats
import ast,json,os,sys,subprocess,numpy as np
SFX=sys.argv[1];src=ast.parse(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../score.py')).read());keep=[]
for n in src.body:
    if isinstance(n,(ast.Import,ast.ImportFrom,ast.FunctionDef)):keep.append(n)
    elif isinstance(n,ast.Assign) and any(isinstance(x,ast.Name) and x.id in('SR','f') for t in n.targets for x in ast.walk(t)):keep.append(n)
sys.argv=['x',SFX,'H'];exec(compile(ast.Module(keep,[]),'score24','exec'));rng=np.random.default_rng(5)
SR=48000;D=6;N=SR*D;wet,drum,bassb,fx=[np.zeros((N+SR*8,2)) for _ in range(4)];Z=82
def tone(m,t,g=.4,pan=0,d=1.6):put(wet,bell(m,d),t-Z,g,pan);put(wet,pluck(m,.8,2.6),t-Z,.6*g,pan)
S={n:load(n) for n in('key-press','pop')}
tone(74,82.14,.24);tone(78,82.56,.16)
for i,x in enumerate(json.load(open('times_P.json'))['ps']):put(fx,S['key-press'],x-Z,.24+.06*(i%3==0))
put(fx,turn(1.),83.66-Z,.9);tone(81,83.98,.26)
# the grey one comes out from behind: two plucked notes, the second one lower
put(fx,sweep(.4,500,2600),84.44-Z,.35);put(wet,pluck(76,.5,1.8),84.52-Z,.34,-.3);put(wet,pluck(73,.6,1.8),84.70-Z,.34,-.3);put(drum,thud(),84.52-Z,.5)
put(wet,drone([50,57,62,66],2.3,900,.4,.7),84.8-Z,.22)
# they turn on their edge, and the line goes up to where the film begins
put(fx,slice_(),87.0-Z,.45);put(wet,glide(69,86,.72),87.16-Z,.12);put(fx,sweep(.8,700,6500),87.16-Z,.34)
t=T(2.4);ir=rng.standard_normal((len(t),2))*np.exp(-t*2.8)[:,None];ir=hp(lp(ir,6500),260);ir/=np.sqrt((ir**2).sum(0))
rv=np.stack([fftconvolve(wet[:,c],ir[:,c])[:len(wet)] for c in(0,1)],1);m=(hp(wet+.42*rv,110)+drum+bassb+fx*.7)[:N]
H=np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i','score_H.wav','-f','f32le','-ac','2','-ar','48000','-'],capture_output=True).stdout,np.float32).reshape(-1,2).astype(float)
m*=.34/np.percentile(abs(m),99.7);a=H[:int(10.9*SR)].copy();a[-1200:]*=np.linspace(1,0,1200)[:,None];b=H[int(2308/30*SR):int(82*SR)];o=np.concatenate([a,b,m])
o.astype(np.float32).tofile('score_P.f32');subprocess.run('ffmpeg -loglevel error -y -f f32le -ar 48000 -ac 2 -i score_P.f32 score_P.wav',shell=True,check=True);print(len(o)/SR,' '.join(f'{20*np.log10(np.sqrt((o[i*SR:(i+1)*SR]**2).mean())+1e-9):.0f}' for i in range(len(o)//SR)))
