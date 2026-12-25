# Twenty studio shots, one object to a subject, rendered with Cycles.
# python w3d.py <key> <out dir> [still] : frames f00000.jpg ... at 1920x1080
import bpy,sys,math,numpy as np,random,os
from mathutils import Vector,Euler
key,out=sys.argv[1],sys.argv[2];still='still' in sys.argv
F=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../assets/fonts/')
COL=dict(economics='FFE600',sport='A6FF00',nature='00D451',science='00E5A0',maths='0E9A70',language='00D9D9',technology='00A6FF',space='2B5CFF',philosophy='4C6FFF',cinema='6E3AFF',psychology='9B5CFF',music='C13AFF',weird_facts='E040FB',art='FF00A8',pop_culture='FF3D7F',human_body='FF2D5F',medicine='FF3B30',food='FF7A1A',history='FFB000',life='FFC49B')
LEN=dict(space=46,food=16,philosophy=16,medicine=16,pop_culture=16,life=16,weird_facts=16)
def lin(h):
    c=[int(h[i:i+2],16)/255 for i in(0,2,4)];return tuple(x/12.92 if x<.04045 else((x+.055)/1.055)**2.4 for x in c)
bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene;C=bpy.context.collection
rng=np.random.default_rng(3);random.seed(3);N=LEN.get(key,31);S.frame_start=0;S.frame_end=N-1;S.render.fps=30
def mat(c,rough=.4,metal=0,sss=0,trans=0,coat=0,ior=1.45,bump=None,emit=0,alpha=1,sheen=0,aniso=0):
    m=bpy.data.materials.new('m');m.use_nodes=True;b=m.node_tree.nodes['Principled BSDF'];i=b.inputs
    i['Base Color'].default_value=(*(lin(c) if isinstance(c,str) else c),1);i['Roughness'].default_value=rough;i['Metallic'].default_value=metal;i['IOR'].default_value=ior
    i['Transmission Weight'].default_value=trans;i['Coat Weight'].default_value=coat;i['Coat Roughness'].default_value=.05;i['Sheen Weight'].default_value=sheen;i['Anisotropic'].default_value=aniso
    if sss:i['Subsurface Weight'].default_value=sss;i['Subsurface Radius'].default_value=(.5,.3,.18);i['Subsurface Scale'].default_value=.25
    if emit:i['Emission Color'].default_value=(*(lin(c) if isinstance(c,str) else c),1);i['Emission Strength'].default_value=emit
    if bump:
        t=m.node_tree;n=t.nodes.new('ShaderNodeTexNoise');n.inputs['Scale'].default_value=bump[0];n.inputs['Detail'].default_value=8;u=t.nodes.new('ShaderNodeBump');u.inputs['Strength'].default_value=bump[1];u.inputs['Distance'].default_value=bump[2] if len(bump)>2 else .02
        co=t.nodes.new('ShaderNodeTexCoord');t.links.new(co.outputs['Object'],n.inputs['Vector']);t.links.new(n.outputs['Fac'],u.inputs['Height']);t.links.new(u.outputs['Normal'],i['Normal'])
    return m
def obj(me,m=None,smooth=True,loc=(0,0,0),rot=(0,0,0),par=None):
    o=bpy.data.objects.new('o',me);C.objects.link(o)
    if m:me.materials.append(m) if not me.materials else None
    if smooth and hasattr(me,'polygons'):me.polygons.foreach_set('use_smooth',[True]*len(me.polygons))
    o.location=loc;o.rotation_euler=rot;o.parent=par;return o
def mesh(v,f):
    me=bpy.data.meshes.new('m');me.from_pydata([tuple(x) for x in v],[],[tuple(int(k) for k in x) for x in f]);me.update();return me
def prim(op,m,smooth=True,loc=(0,0,0),rot=(0,0,0),bev=0,seg=4,par=None,scale=None,**k):
    getattr(bpy.ops.mesh,'primitive_'+op+'_add')(**k);o=bpy.context.object;o.data.materials.append(m)
    if scale:o.scale=scale;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if bev:b=o.modifiers.new('b','BEVEL');b.width=bev;b.segments=seg;b.limit_method='ANGLE';b.angle_limit=.6
    if smooth:o.data.polygons.foreach_set('use_smooth',[True]*len(o.data.polygons))
    if bev:w=o.modifiers.new('w','WEIGHTED_NORMAL')
    o.location=loc;o.rotation_euler=rot;o.parent=par;return o
def box(sz,m,bev=.03,**k):return prim('cube',m,bev=bev,size=1,scale=sz,**k)
def lathe(pr,m,n=128,**k):
    pr=np.array(pr,float);a=np.linspace(0,2*np.pi,n,endpoint=False);v=np.concatenate([np.stack([r*np.cos(a),r*np.sin(a),np.full(n,z)],1) for r,z in pr]);f=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(len(pr)-1) for j in range(n)];return obj(mesh(v,f),m,**k)
def tube(p,r,m,closed=True,n=32,**k):
    p=np.array(p,float);c=bpy.data.curves.new('c','CURVE');c.dimensions='3D';c.bevel_depth=r;c.bevel_resolution=n//4;c.use_fill_caps=True;s=c.splines.new('POLY');s.points.add(len(p)-1);s.points.foreach_set('co',np.concatenate([p,np.ones((len(p),1))],1).ravel());s.use_cyclic_u=closed;s.use_smooth=True;c.materials.append(m);return obj(c,None,False,**k)
def text(t,sz,m,font='Figtree',ext=.004,**k):
    c=bpy.data.curves.new('t','FONT');c.body=t;c.size=sz;c.extrude=ext;c.align_x='CENTER';c.align_y='CENTER';fs=[x for x in sorted(os.listdir(F)) if x.startswith(font) and x.endswith('.ttf')];
    if fs:c.font=bpy.data.fonts.load(F+fs[0],check_existing=True)
    c.materials.append(m);return obj(c,None,False,**k)
def blades(P,Nm,ln,wd,m,lean=.35,seg=4):
    n=len(P);r=rng.normal(size=(n,3));t=np.cross(Nm,r);t/=np.linalg.norm(t,axis=1)[:,None];b=np.cross(Nm,t);ln=ln*rng.uniform(.6,1.2,(n,1));L=lean*rng.uniform(.2,1.4,(n,1));V=[]
    for i in range(seg+1):
        u=i/seg;c=P+Nm*ln*u*(1-.35*L*u)+t*ln*L*u*u;w=wd*(1-u**1.6)+1e-5;V+=[c-b*w,c+b*w]
    V=np.stack(V,1).reshape(-1,3);k=2*(seg+1);f=np.array([[2*i,2*i+1,2*i+3,2*i+2] for i in range(seg)]);f=(np.arange(n)[:,None,None]*k+f[None]).reshape(-1,4)
    me=bpy.data.meshes.new('b');me.vertices.add(len(V));me.vertices.foreach_set('co',V.ravel());me.loops.add(f.size);me.loops.foreach_set('vertex_index',f.ravel());me.polygons.add(len(f));me.polygons.foreach_set('loop_start',np.arange(0,f.size,4));me.update(calc_edges=True);return obj(me,m)
def anim(o,path,vals,idx=-1,ease='BEZIER'):
    for fr,v in vals:
        if idx<0:setattr(o,path,v)
        else:getattr(o,path)[idx]=v
        o.keyframe_insert(path,index=idx,frame=fr)
def E(u):return 1-(1-u)**3
def bake(o,path,fn):
    for fr in range(-1,N+1):setattr(o,path,fn(max(0,fr)/30));o.keyframe_insert(path,frame=fr)
def empty(**k):o=bpy.data.objects.new('e',None);C.objects.link(o);return o
def ramp(m,fac,stops,inp='Base Color'):
    t=m.node_tree;r=t.nodes.new('ShaderNodeValToRGB');e=r.color_ramp.elements
    while len(e)<len(stops):e.new(.5)
    for x,(p,c) in zip(e,stops):x.position=p;x.color=(*lin(c),1)
    t.links.new(fac,r.inputs[0]);t.links.new(r.outputs[0],t.nodes['Principled BSDF'].inputs[inp]);return r
def image(a,cs='sRGB'):
    h,w=a.shape[:2];im=bpy.data.images.new('i',w,h,float_buffer=cs!='sRGB');im.colorspace_settings.name=cs;p=np.ones((h,w,4),np.float32);p[...,:3]=a if a.ndim==3 else a[...,None];im.pixels.foreach_set(p[::-1].ravel());im.pack() if cs=='sRGB' else None;return im
ZOOM=dict(nature=1.3,technology=1.5,music=1.3,space=1.3,psychology=1.25,philosophy=1.6,life=1.65,maths=1.5,language=1.55,pop_culture=1.6,sport=1.5,human_body=1.6,art=1.55,food=1.5)
# ── studio
bgc=lin(COL[key]);bm=mat(bgc,.8)
# the floor melts into the backdrop, so the set has no horizon
t=bm.node_tree;gg=t.nodes.new('ShaderNodeNewGeometry');ln=t.nodes.new('ShaderNodeVectorMath');ln.operation='LENGTH';mr=t.nodes.new('ShaderNodeMapRange');mr.interpolation_type='SMOOTHERSTEP';mr.inputs[1].default_value=2.4;mr.inputs[2].default_value=9.5;em=t.nodes.new('ShaderNodeEmission');em.inputs[0].default_value=(*bgc,1);mx_=t.nodes.new('ShaderNodeMixShader')
t.links.new(gg.outputs['Position'],ln.inputs[0]);t.links.new(ln.outputs['Value'],mr.inputs[0]);t.links.new(mr.outputs[0],mx_.inputs[0]);t.links.new(t.nodes['Principled BSDF'].outputs[0],mx_.inputs[1]);t.links.new(em.outputs[0],mx_.inputs[2]);t.links.new(mx_.outputs[0],t.nodes['Material Output'].inputs[0])
cam=bpy.data.cameras.new('c');cam.lens=70;cam.shift_x=dict(technology=-.26,music=-.31,pop_culture=-.24,language=-.25,maths=-.225,sport=-.225,life=-.215).get(key,-.2);co=bpy.data.objects.new('c',cam);C.objects.link(co);S.camera=co
def studio(dist=9,el=14,a0=-34,a1=-20,z=1,floor=True,key_e=900,fst=4.,lens=70,rim=700,tz=None):
    dist*=ZOOM.get(key,1.42);key_e*=.8;cam.lens=lens;cam.dof.use_dof=True;cam.dof.focus_distance=dist-.7;cam.dof.aperture_fstop=fst
    def pose(t):
        u=E(min(1,t/(N/30)));a=math.radians(a0+(a1-a0)*u);e=math.radians(el);d=dist*(1.12-.12*u);T=Vector((0,0,z));p=T+Vector((d*math.cos(e)*math.sin(a),-d*math.cos(e)*math.cos(a),d*math.sin(e)));return p,(T-p).to_track_quat('-Z','Y')
    co.rotation_mode='QUATERNION';bake(co,'location',lambda t:pose(t)[0]);bake(co,'rotation_quaternion',lambda t:pose(t)[1])
    if floor:prim('plane',bm,size=400)
    W=bpy.data.worlds.new('w');S.world=W;W.use_nodes=True;nt=W.node_tree;b=nt.nodes['Background'];lp=nt.nodes.new('ShaderNodeLightPath');b2=nt.nodes.new('ShaderNodeBackground');mx=nt.nodes.new('ShaderNodeMixShader')
    b.inputs[0].default_value=(.75+.25*bgc[0],.75+.25*bgc[1],.75+.25*bgc[2],1);b.inputs[1].default_value=.55;b2.inputs[0].default_value=(*bgc,1);b2.inputs[1].default_value=1.0
    nt.links.new(lp.outputs['Is Camera Ray'],mx.inputs[0]);nt.links.new(b.outputs[0],mx.inputs[1]);nt.links.new(b2.outputs[0],mx.inputs[2]);nt.links.new(mx.outputs[0],nt.nodes['World Output'].inputs[0])
    def area(loc,e,s,s2=None,c=(1,1,1)):
        l=bpy.data.lights.new('l','AREA');l.energy=e;l.size=s;l.color=c
        if s2:l.shape='RECTANGLE';l.size_y=s2
        o=bpy.data.objects.new('l',l);C.objects.link(o);o.location=loc;o.rotation_euler=(Vector((0,0,z))-Vector(loc)).to_track_quat('-Z','Y').to_euler();o.visible_camera=False
    area((-5,-3,6.5),key_e,3.2);area((5,3.5,4),rim,1.0,5);area((-4.5,4.5,2.5),rim*.6,.8,5)
def trefoil(n=400,s=1):
    t=np.linspace(0,2*np.pi,n,endpoint=False);return np.stack([(np.sin(t)+2*np.sin(2*t)),(np.cos(t)-2*np.cos(2*t)),-np.sin(3*t)*.9],1)*s
def heap(R,H,m,n=260,noise=.05):
    g=np.linspace(-1.5,1.5,n);X,Y=np.meshgrid(g,g);r=np.hypot(X,Y);z=H*np.clip(1-r,0,None)
    z=H*(np.sqrt((1-r)**2+.004)+(1-r))/2*1.0;nz=sum(rng.uniform(.6,1)*np.sin(X*k*np.cos(a)+Y*k*np.sin(a)+p)/k for k,a,p in[(q,rng.uniform(0,6),rng.uniform(0,6)) for q in(3,5,8,11,17,23,31,47)]);z=z+nz*noise*np.clip(1.15-r,0,1)-.012
    v=np.stack([X*R,Y*R,z],-1).reshape(-1,3);i=np.arange(n*n).reshape(n,n);f=np.stack([i[:-1,:-1],i[:-1,1:],i[1:,1:],i[1:,:-1]],-1).reshape(-1,4);return obj(mesh(v,f),m)
ink=mat('0b0b0c',.35);white=mat('f4f2ec',.35)
# ── the objects
def nature():
    n=95000;P=np.stack([rng.uniform(-7,7,n),rng.uniform(-5,7,n),np.zeros(n)],1);g=mat('1f7a22',.45);nt=g.node_tree;oi=nt.nodes.new('ShaderNodeNewGeometry');ramp(g,oi.outputs['Random Per Island'],[(0,'0f5a1c'),(.5,'2c9a2e'),(1,'79c843')]);nt.nodes['Principled BSDF'].inputs['Subsurface Weight'].default_value=.0
    blades(P,np.tile([0,0,1.],(n,1)),.62,.013,g,.7);b=prim('uv_sphere',mat('e0140f',.32,coat=.5,bump=(60,.12)),segments=128,ring_count=64,radius=.95)
    w=prim('torus',mat('f6f1e6',.35),major_radius=.953,minor_radius=.022,major_segments=160,rot=(.5,.3,0),par=b)
    bake(b,'location',lambda t:(-3.2*(1-E(min(1,t/.85))),0,.95+.9*abs(math.cos(min(t/.6,1)*math.pi*1.5))*(1-min(1,t/.6))**1.5));bake(b,'rotation_euler',lambda t:(0,-3.3*(1-E(min(1,t/.85))),.4));studio(8.5,13,-30,-18,1.0,fst=2.2)
def maths():
    p=trefoil(600,.62);k=[]
    e=empty()
    for i,c in enumerate(['ff3b4e','ffd21f','f4f2ec']):
        a=np.roll(p,-i*200-0,0)[:201];tube(a,.27,mat(c,.16,coat=1),False,64,par=e)
    e.location=(0,0,2.05);bake(e,'rotation_euler',lambda t:(math.radians(82),0,math.radians(-70+90*E(min(1,t)))));studio(10,8,-8,0,2.0)
def technology():
    base=mat('dfe6ec',.45,bump=(300,.05));b2=mat('ffd400',.45,bump=(300,.05));plate=mat('10151a',.35,.8);box((9.6,4.1,.34),plate,.12,loc=(2.05,0,.17))
    for j,r in enumerate(['QWERTYU','ASDFGHJ','ZXCVBNM']):
        for i,c in enumerate(r):
            x=-1.75+i*1.16+j*.32;y=1.16-j*1.16;m=b2 if c in'QWERTY' and j==0 else base
            q=np.array([[1.02,0],[1.0,.12],[.80,.56],[.77,.6]]);o=box((1.04,1.04,.62),m,.09,seg=5,loc=(x,y,.8))
            for v in o.data.vertices:
                if v.co.z>0:v.co.x*=.8;v.co.y*=.8;v.co.y+=.03
            text(c,.4,ink,par=o,loc=(-.0,.03,.312))
            if j==0 and i<6:bake(o,'location',lambda t,x=x,y=y,i=i:(x,y,.8-.26*math.exp(-((t-.3-i*.09)/.05)**2)))
    studio(10.5,40,-24,-14,.6,fst=3.2)
def moon():
    fn='moon.npy'
    if os.path.exists(fn):h=np.load(fn)
    else:
        H,W=1400,2800;la=(np.arange(H)+.5)/H*np.pi;lo=(np.arange(W)+.5)/W*2*np.pi;sx=np.sin(la)[:,None]*np.cos(lo);sy=np.sin(la)[:,None]*np.sin(lo);sz=np.cos(la)[:,None]*np.ones(W);h=np.zeros((H,W),np.float32)
        for i in range(5200):
            r=.0035*(rng.random()**(-.62));r=min(r,.16);d=rng.normal(size=3);d/=np.linalg.norm(d);t=math.acos(d[2]);a,b=max(0,int((t-r*1.8)/np.pi*H)),min(H,int((t+r*1.8)/np.pi*H)+1)
            c=sx[a:b]*d[0]+sy[a:b]*d[1]+sz[a:b]*d[2];x=np.sqrt(np.clip(2-2*c,0,None))/r;q=np.where(x<1,(x**2-1)*.9+.35*x**6,.35*np.exp(-((x-1)/.28)**1.0*1.0*np.clip(x-1,0,None)/(np.clip(x-1,1e-6,None))));q=np.where(x<1,np.maximum(q,-.62),.35*np.exp(-np.clip(x-1,0,None)/.25));q[x>1.8]=0;h[a:b]+=(q*r).astype(np.float32)
        np.save(fn,h)
    return h
def space():
    h=moon();yy,xx=np.mgrid[0:h.shape[0],0:h.shape[1]];h=np.where(h>0,h*.5,h);h=h+sum(np.sin(xx*k*2*np.pi/2800+p)*np.sin(yy*k*np.pi/1400*1.3+q)*.0035/k**.8 for k,p,q in[(int(j),rng.uniform(0,6),rng.uniform(0,6)) for j in(9,17,31,57,97,151,233)]);h=(h-h.min())/(h.max()-h.min());m=mat('9d9a94',.95);t=m.node_tree;tc=t.nodes.new('ShaderNodeTexCoord');im=t.nodes.new('ShaderNodeTexImage');im.image=image(h,'Non-Color');bu=t.nodes.new('ShaderNodeBump');bu.inputs['Strength'].default_value=1;bu.inputs['Distance'].default_value=.62
    t.links.new(tc.outputs['UV'],im.inputs[0]);t.links.new(im.outputs[0],bu.inputs['Height']);t.links.new(bu.outputs[0],t.nodes['Principled BSDF'].inputs['Normal']);n=t.nodes.new('ShaderNodeTexNoise');n.inputs['Scale'].default_value=1.1;n.inputs['Detail'].default_value=12;n.inputs['Roughness'].default_value=.62;t.links.new(tc.outputs['Object'],n.inputs['Vector']);ramp(m,n.outputs['Fac'],[(.40,'5b5a5a'),(.52,'a9a69f'),(.72,'d8d5cd')])
    o=prim('uv_sphere',m,segments=256,ring_count=128,radius=2.05,loc=(0,0,2));bake(o,'rotation_euler',lambda t:(.25,.1,2.2+.42*t));studio(10.5,2,-6,0,2,False,20,16)
    for l in[x for x in C.objects if x.type=='LIGHT']:bpy.data.objects.remove(l)
    s=bpy.data.lights.new('s','SUN');s.energy=6.5;s.angle=.01;so=obj(s,None,False,rot=(math.radians(62),0,math.radians(-62)));W=S.world.node_tree.nodes['Background'];W.inputs[1].default_value=.08
def music():
    iv=mat('f3efe4',.12,coat=1);bl=mat('08080a',.14,coat=1);wood=mat('0a0a0c',.08,coat=1);box((14,.5,1.5),wood,.05,loc=(5.1,2.3,.75));box((14,.12,.08),mat('a3122a',.9,sheen=1),.01,loc=(5.1,2.02,1.0));box((14,.5,.5),wood,.05,loc=(5.1,-2.35,.0));box((.7,5.1,1.5),wood,.12,loc=(-2.05,0,.6))
    for i in range(5,18):
        x=(i-6.25)*.94;o=box((.915,4.2,.9),iv,.035,loc=(x,0,.45));pr=[5,7,9,12,10,8,6]
        if i in pr:
            k=pr.index(i);bake(o,'rotation_euler',lambda t,k=k:(math.radians(3.4)*math.exp(-((t-.12-k*.13)/.08)**2),0,0))
        if i%7 not in(2,6):
            b=box((.5,2.6,.75),bl,.07,loc=(x+.47,.78,1.17));
            for v in b.data.vertices:
                if v.co.z>0:v.co.x*=.82;v.co.y=v.co.y*.96+.04
    studio(10,30,-38,-26,.8,fst=2.4,floor=True)
def human_body():
    n=300;a=np.linspace(0,np.pi,n);r=1.0*np.sin(a)**.86;z=-1.28*np.cos(a);z=z+.2*np.exp(-((a-np.pi)/.22)**2)+-.1*np.exp(-(a/.2)**2);r=r+.10*np.exp(-((a-np.pi+.25)/.2)**2)*np.sin(a)
    sk=mat('ffdc00',.36,sss=.08,coat=.35);t=sk.node_tree;vo=t.nodes.new('ShaderNodeTexVoronoi');vo.inputs['Scale'].default_value=11;vo.feature='SMOOTH_F1';co_=t.nodes.new('ShaderNodeTexCoord');b=t.nodes.new('ShaderNodeBump');b.inputs['Strength'].default_value=.3;b.inputs['Distance'].default_value=.03;t.links.new(co_.outputs['Object'],vo.inputs['Vector']);t.links.new(vo.outputs['Distance'],b.inputs['Height']);t.links.new(b.outputs[0],t.nodes['Principled BSDF'].inputs['Normal'])
    l=lathe(np.stack([r,z],1),sk,256);l.scale=(1.15,)*3;bake(l,'location',lambda t:(-.55-1.6*(1-E(min(1,t/.7))),.2,1.17));bake(l,'rotation_euler',lambda t:(math.radians(90),math.radians(-60*(1-E(min(1,t/.7)))),math.radians(62)))
    red=mat('b00a18',.16,sss=.35,coat=1)
    for i,(x,y,s) in enumerate([(1.35,-.75,.3),(1.9,-.2,.27),(1.75,-1.05,.25),(.85,-1.35,.27),(2.45,-.75,.28)]):
        o=prim('uv_sphere',red,segments=64,ring_count=32,radius=1);o.scale=(s*.86,s*.86,s*1.2);o.rotation_euler=(1.35,.2*i,i*1.3);d=i*.05;bake(o,'location',lambda t,x=x,y=y,s=s,d=d:(x,y,s*.88+2.8*max(0,1-((t-d)/.34)**2 if t>d else 1) if t<d+.34 else s*.88+.35*abs(math.sin((t-d-.34)*8))*math.exp(-(t-d-.34)*7)))
    studio(8.6,16,-28,-16,.95,fst=3)
def economics():
    def cont(c,loc,ry=0):
        m=mat(c,.42,.0,coat=.15,bump=(9,.10));e=empty();L,W_,H=2.9,1.18,1.25
        def corr(l,axis,off,sgn):
            n=int(l/.0225);u=np.linspace(-l/2,l/2,n);w=np.clip(np.sin(u*2*np.pi/.19)*2.2,-1,1)*.026-.03;v=[]
            for zz in(-H/2+.06,H/2-.06):
                for a,d in zip(u,w):v.append((a,sgn*(off+d),zz) if axis=='x' else (sgn*(off+d),a,zz))
            obj(mesh(v,[(i,i+1,n+i+1,n+i) for i in range(n-1)]),m,False,par=e)
        corr(L-.1,'x',W_/2,1);corr(L-.1,'x',W_/2,-1);corr(W_-.1,'y',L/2,1);box((L-.08,W_-.08,.03),m,.0,par=e,loc=(0,0,H/2+.0))
        for sy in(-1,1):
            for sz in(-1,1):box((L,.09,.1),m,.012,par=e,loc=(0,sy*(W_/2-.045),sz*(H/2-.05)))
        for sx in(-1,1):
            for sz in(-1,1):box((.09,W_,.1),m,.012,par=e,loc=(sx*(L/2-.045),0,sz*(H/2-.05)))
            for sy in(-1,1):
                box((.1,.1,H),m,.012,par=e,loc=(sx*(L/2-.05),sy*(W_/2-.05),0))
                for sz in(-1,1):box((.15,.13,.12),mat('8b8f93',.35,1),.012,par=e,loc=(sx*(L/2-.07),sy*(W_/2-.06),sz*(H/2-.055)))
        st=mat('c9ccd0',.3,1);dx=-L/2-.005;box((.03,W_-.2,H-.2),m,.01,par=e,loc=(dx+.03,0,0));box((.012,.015,H-.2),ink,0,par=e,loc=(dx+.008,0,0))
        for y in(-.4,-.18,.18,.4):
            prim('cylinder',st,radius=.017,depth=H-.12,loc=(dx-.012,y,0),par=e);box((.035,.13,.03),st,.006,par=e,loc=(dx-.03,y+.05,-.12))
        e.rotation_euler=(0,0,ry);return e
    g=['d6261c','0b4bd0','f2f0ea','0c8f56','ff6a00','0b4bd0','d6261c','f2f0ea'];k=0
    for z,row in enumerate([[(0,-.65),(0,.6)],[(0,-.65),(0,.6)],[(0,-.65)]]):
        for x,y in row:
            e=cont(g[k%8],None,[.0,.02,-.03,.015,.05][k]);d=.02+k*.075;zz=.64+z*1.275;bake(e,'location',lambda t,x=x,y=y,zz=zz,d=d:(x,y,zz+5*(1-min(1,max(0,(t-d)/.28))**2)));k+=1
    studio(12,17,40,54,1.85,fst=5)
def psychology():
    fr=mat('c9c6d2',.22,1);gl=mat('050507',.04,coat=1);e=empty();box((2.35,4.8,.34),fr,.16,par=e);o=box((2.27,4.72,.04),gl,.02,par=e,loc=(0,0,.17));
    for ob in list(e.children):
        ob.modifiers.clear()
        me=ob.data
    # rounded slab
    def slab(w,l,h,r,m,z,bev):
        c=bpy.data.curves.new('s','CURVE');c.dimensions='2D';c.fill_mode='BOTH';c.extrude=h/2-bev;c.bevel_depth=bev;c.bevel_resolution=6;pts=[]
        for cx,cy,a0 in[(w/2-r,l/2-r,0),(-w/2+r,l/2-r,90),(-w/2+r,-l/2+r,180),(w/2-r,-l/2+r,270)]:
            for i in range(17):a=math.radians(a0+i*90/16);pts.append((cx+(r-bev)*math.cos(a),cy+(r-bev)*math.sin(a)))
        s=c.splines.new('POLY');s.points.add(len(pts)-1);s.points.foreach_set('co',[q for x,y in pts for q in(x,y,0,1)]);s.use_cyclic_u=True;c.materials.append(m);return obj(c,None,False,par=e,loc=(0,0,z))
    for ob in list(e.children):bpy.data.objects.remove(ob)
    slab(2.4,5,.34,.42,fr,0,.05);slab(2.3,4.9,.05,.38,gl,.165,.02);slab(.7,.19,.02,.095,mat('000000',.1),.195,.002);t=text('9:41',.62,mat('ffffff',.5,emit=1.6),'Fraunces',0,par=e,loc=(0,1.35,.197))
    n=slab(2.05,.62,.02,.17,mat('3a3842',.35),.196,.003);n.location=(0,.35,.196);sq=slab(.36,.36,.02,.09,mat('9B5CFF',.4,emit=1),.21,.003);sq.location=(-.76,.35,.21)
    for y,w in((.45,.9),(.25,1.2)):q=slab(w,.075,.01,.037,mat('e8e6ee',.5,emit=.9 if y>.4 else .35),.212,.001);q.location=(-.45+w/2,y,.212)
    bake(e,'rotation_euler',lambda t:(0,0,math.radians(24)+.035*math.sin(t*2*math.pi*13)*(1 if .1<t<.38 or .5<t<.78 else 0)));e.location=(0,0,.2);bake(e,'location',lambda t:(.03*math.sin(t*2*math.pi*11)*(1 if .1<t<.38 or .5<t<.78 else 0),0,.2));studio(11,47,-24,-14,.0,fst=6)
def sport():
    R=1.45;t=np.linspace(0,2*np.pi,500,endpoint=False);a=.44*np.pi/2*1.0;s=np.stack([R*((1-.0)*(.75*np.cos(t)+.25*np.cos(3*t))),R*((.75*np.sin(t)-.25*np.sin(3*t))),R*2*math.sqrt(.75*.25)*np.sin(2*t)],1)
    e=empty();prim('uv_sphere',mat('c9e01c',.9),segments=128,ring_count=64,radius=R-.01,par=e);tube(s*1.006,.045,mat('f1f1ea',.7),True,16,par=e)
    n=90000;P=rng.normal(size=(n,3));P/=np.linalg.norm(P,axis=1)[:,None];from scipy.spatial import cKDTree
    d,_=cKDTree(s/R).query(P);P=P[d>.05];b=blades(P*(R-.01),P,.10,.0035,mat('dcf02a',.85,sheen=.5),1.5,3);b.parent=e
    bake(e,'location',lambda t:(0,0,R+.0+2.6*max(0,1-(t/.30)**2) if t<.30 else R+1.15*max(0,1-((t-.56)/.26)**2) if t<.82 else R));bake(e,'rotation_euler',lambda t:(.5+2.6*t,.4,1.2*t));studio(8.8,9,-24,-12,1.6,fst=3)
def language():
    bt=mat('ffdc5a',.30,sss=.6,coat=.3,bump=(3,.12,.05));lathe([(0,.10),(2.35,.10),(2.6,.17),(2.95,.32),(3.02,.36),(2.98,.38),(2.6,.24),(2.3,.17),(0,.17)][::1],mat('cfccc4',.12,coat=1))
    b=box((2.3,1.25,1.05),bt,.10,seg=8,loc=(0,0,.72),rot=(0,0,.35));bpy.context.view_layer.objects.active=b
    sd=b.modifiers.new('s','SUBSURF');sd.subdivision_type='SIMPLE';sd.levels=sd.render_levels=4;tx=bpy.data.textures.new('n','CLOUDS');tx.noise_scale=.7;dm=b.modifiers.new('d','DISPLACE');dm.texture=tx;dm.strength=.10
    mb=bpy.data.metaballs.new('p');mb.resolution=mb.render_resolution=.05;mb.materials.append(mat('ffc72e',.06,sss=.4,trans=.25,coat=1));po=obj(mb,None,False,loc=(0,0,.19))
    for i in range(26):
        q=mb.elements.new();a=i*2.4;r=.35+1.15*math.sqrt(i/26);q.co=(1.25*r*math.cos(a),.85*r*math.sin(a),0);q.radius=.62+.2*rng.random()
    po.scale=(1,1,.17);bake(po,'scale',lambda t:(.72+.28*E(min(1,t)),)*2+(.16,));bake(b,'scale',lambda t:(1+.05*t,1+.05*t,1-.16*t));bake(b,'location',lambda t:(0,0,.72-.08*t))
    sl=box((.46,1.2,1.0),bt,.09,seg=8);sd=sl.modifiers.new('s','SUBSURF');sd.subdivision_type='SIMPLE';sd.levels=sd.render_levels=3;bake(sl,'location',lambda t:(-1.55,-.55,.75-.33*E(min(1,t/.4))));bake(sl,'rotation_euler',lambda t:(0,-1.35*E(min(1,t/.4)),.35));studio(8.6,24,-30,-18,.75,fst=3.4)
def history():
    br=mat('d79a3a',.16,1);en=mat('f8f5ec',.22,coat=1);e=empty();e.location=(0,0,2.05);e.rotation_euler=(math.radians(90),0,0)
    lathe([(0,-.25),(1.95,-.25),(2.05,-.18),(2.08,0),(2.02,.12),(1.95,.2),(1.86,.17),(1.82,.06)],br,192,par=e);lathe([(0,.04),(1.84,.04)],en,192,par=e)
    for i in range(100):
        a=i/100*2*math.pi;L=.13 if i%10==0 else .06;w=.03 if i%10==0 else .010;box((w,L,.012),ink,0,par=e,loc=((1.72-L/2)*math.sin(a),(1.72-L/2)*math.cos(a),.048),rot=(0,0,-a))
    for i in range(1,11):a=i/10*2*math.pi;text(str(i),.40,ink,'Fraunces',.004,par=e,loc=(1.33*math.sin(a),1.33*math.cos(a),.05))
    def hand(L,w,z,f):
        h=obj(mesh([(-w*.5,-.3,0),(w*.5,-.3,0),(w,.0,0),(w*.75,L*.72,0),(0,L,0),(-w*.75,L*.72,0),(-w,0,0)],[(0,1,2,3,4,5,6)]),mat('10131f',.18,.6,coat=1),False,par=e,loc=(0,0,z));sm=h.modifiers.new('s','SOLIDIFY');sm.thickness=.02;bake(h,'rotation_euler',lambda t:(0,0,-f(t)))
    hand(.95,.06,.09,lambda t:1.0+.5*E(min(1,t)));hand(1.5,.04,.12,lambda t:.4+5.4*E(min(1,t)));lathe([(0,.18),(.07,.17),(.10,.1),(.10,.04)],br,64,par=e)
    lathe([(0,0),(1.0,0),(1.0,.14),(.9,.2),(0,.2)],br,128);gg=lathe([(0,.27),(1.0,.25),(1.86,.16)],mat('ffffff',0,trans=1,ior=1.12),128,par=e);gg.visible_shadow=False;studio(9.6,7,-34,-22,2,fst=5)
def art():
    u=mat('0b1ab8',.95,bump=(70,1,.03));heap(1.75,1.25,u,420,.17)
    n=1500;P=rng.normal(size=(n,2))*1.6;me=bpy.data.meshes.new('g');o=[]
    s=prim('ico_sphere',u,subdivisions=2,radius=1)
    for i in range(900):
        a=rng.uniform(0,6.28);r=1.45+1.3*rng.random()**2;z=.02;c=obj(s.data,None);q=.012+.045*rng.random()**3;c.scale=(q,q*.8,q*.7);c.location=(r*math.cos(a),r*math.sin(a),q*.5)
    s.location=(0,0,-9);gl=mat('ffffff',0,trans=1,ior=1.46);e=empty()
    j=lathe([(0,0),(.52,0),(.6,.05),(.62,.12),(.62,1.35),(.55,1.5),(.44,1.58),(.44,1.8),(.5,1.82),(.5,1.88),(.38,1.88),(.38,1.55),(.5,1.46),(.565,1.33),(.565,.14),(.53,.09),(0,.09)],gl,128,par=e);lathe([(0,.1),(.53,.1),(.56,.15),(.56,.92),(.2,1.0),(0,1.02)],u,96,par=e);prim('cylinder',mat('b98a5a',.8,bump=(30,.4)),radius=.375,depth=.42,loc=(0,0,1.86),par=e,bev=.03)
    e.location=(1.75,-1.2,0);bake(e,'rotation_euler',lambda t:(0,0,t));studio(8.4,20,-32,-14,.75,fst=3)
def science():
    sa=mat('e8d5ad',.95,bump=(120,.7,.02));t=sa.node_tree;heap(2.9,.75,sa,320,.16);s=prim('uv_sphere',mat('ffffff',0,trans=1,ior=1.5),segments=256,ring_count=128,radius=1.18);bake(s,'location',lambda t:(0,0,1.62+2.4*(1-E(min(1,t/.6)))))
    g=prim('ico_sphere',mat('f3e6c6',.3,trans=.35),subdivisions=1,radius=1);g.location=(0,0,-9)
    for i in range(3500):
        a=rng.uniform(0,6.28);r=3.1*math.sqrt(rng.random())+.3;z=max(0,.75*(1-r/2.9));q=.010+.02*rng.random();c=obj(g.data,None);c.scale=(q,)*3;c.location=(r*math.cos(a),r*math.sin(a),z+q*.4)
    studio(8.6,12,-30,-14,1.35,fst=3.5)
def cinema():
    bk=mat('0c0c0f',.38,.6);rb=mat('08080a',.75);rg=mat('ff6a1a',.25,.9);e=empty();e.location=(0,0,2.0);e.rotation_euler=(math.radians(90),0,0)
    lathe([(1.55,-1.7),(1.62,-1.65),(1.62,-.9),(1.72,-.85),(1.72,.55),(1.78,.6),(1.78,1.0),(1.72,1.06),(1.58,1.06),(1.52,.85),(1.36,.55),(1.30,.2),(1.1,-.2),(1.0,-1.2),(0,-1.25)],bk,192,par=e)
    lathe([(1.785,.62),(1.80,.64),(1.80,.70),(1.785,.72)],rg,192,par=e)
    f=empty();f.parent=e
    for i in range(90):a=i/90*2*math.pi;box((.075,.05,.85),rb,.012,seg=2,par=f,loc=(1.735*math.cos(a),1.735*math.sin(a),-.2),rot=(0,0,a+math.pi/2))
    bake(f,'rotation_euler',lambda t:(0,0,1.5*E(min(1,t))));gl=mat('ffffff',0,trans=1,ior=1.52,coat=1)
    def lens(R,z,c,th):
        r=np.linspace(0,R,40);u=z+c*(1-(r/R)**2);d=z-th*(1-(r/R)**2)-.03;return lathe(np.concatenate([np.stack([r,u],1),np.stack([r,d],1)[::-1]]),gl,192,par=e)
    lens(1.36,.55,.34,.05);lens(.98,-.15,.2,.14);lens(.8,-.7,.16,.1)
    for k in range(9):
        a=k/9*2*math.pi;o=obj(mesh([(.36,0,0),(.98,-.42,0),(1.02,.45,0),(.42,.34,0)],[(0,1,2,3)]),mat('16161b',.3,.8),False,par=e,loc=(0,0,-.95+k*.004));bake(o,'rotation_euler',lambda t,a=a:(0,0,a+.35*E(min(1,t))))
    for i in range(1,8):text(['1.4','2','2.8','4','5.6','8','11'][i-1],.15,white,par=e,loc=(0,0,0)).hide_render=True
    studio(9.2,6,-34,-20,2,fst=6)
    def cl(loc,c,en):l=bpy.data.lights.new('l','AREA');l.energy=en;l.size=2.6;l.color=lin(c);o=obj(l,None,False,loc=loc);o.rotation_euler=(Vector((0,0,2))-Vector(loc)).to_track_quat('-Z','Y').to_euler();o.visible_camera=False
    cl((-6.5,-6,3.6),'ff7a1a',900);cl((2.2,-7.5,.9),'00c8c0',900)
def food():
    b=mat('4a2512',.32,coat=.35,bump=(14,.25,.02));n,k=48,40;V=[];
    for i in range(k+1):
        th=math.pi*i/k
        for j in range(n):
            ph=2*math.pi*j/n;x=math.cos(th);y=math.sin(th)*math.cos(ph)*.70;z=math.sin(th)*math.sin(ph)*.52
            if z<0:z*=.55
            else:z=z
            if z<=0:z+=.16*math.exp(-((y+.05*math.sin(x*2.5))/.055)**2)*math.sin(th)
            V.append((x,y,-z))
    f=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(k) for j in range(n)];me=mesh(V,f);first=obj(me,b,loc=(0,0,-20));P=[]
    for L in range(5):
        R=2.3-L*.48;m=int(3+R*R*7)
        for i in range(m):a=i*2.399+L;r=R*math.sqrt((i+.5)/m);P.append((r*math.cos(a),r*math.sin(a),.2+L*.34))
    for i,p in enumerate(P):
        o=obj(me,None);s=.36*rng.uniform(.9,1.1);o.scale=(s,)*3;ro=rng.uniform(0,6.28,3);d=.012*p[2]/.3+.1*rng.random();q=ro*np.array([.35,.35,1])+np.array([(math.pi if rng.random()<.5 else 0),0,0])
        bake(o,'location',lambda t,p=p,d=d:(p[0],p[1],p[2]+4*(1-min(1,(t+.12)/(d+.26)))));bake(o,'rotation_euler',lambda t,q=q,d=d:tuple(q+1.4*(1-min(1,(t+.12)/(d+.26)))))
    studio(8.6,26,-26,-16,.75,fst=2.8)
def philosophy():
    cs=[mat(c,.1,coat=1) for c in('f4f2ec','ffd21f','ff6a3a','0f1a5c')]+[mat('ffffff',0,trans=1,ior=1.45)];s=.44;me=None;L=6
    b=prim('uv_sphere',cs[0],segments=64,ring_count=32,radius=s,loc=(0,0,-9));i=0
    for l in range(L):
        n=L-l
        for a in range(n):
            for c in range(n-a):
                x=(a+c*.5-(n-1)/2+(n-1)*.0)*2*s+0;y=(c*.866-(n-1)*.2887)*2*s;z=s+l*s*1.633;x=(a+c/2-(n-1)/2)*2*s
                o=bpy.data.objects.new('s',b.data.copy());C.objects.link(o);o.data.materials[0]=cs[(i*7+l*3)%5];i+=1;top=l==L-1
                if top:bake(o,'location',lambda t,x=x,y=y,z=z:(x+1.7*max(0,t-.16)*3.1,y-.9*max(0,t-.16)*3,z+max(-z+s,2.1*max(0,t-.16)-16*max(0,t-.16)**2)))
                else:
                    d=.0+.018*l;bake(o,'location',lambda t,x=x,y=y,z=z,d=d:(x,y,z+3.0*(1-min(1,(t+.1)/(d+.15)))))
    studio(9.6,15,-34,-22,1.7,fst=4)
def medicine():
    e=empty();R=.62;L=1.5;h=lambda s,r:[(r*math.sin(a),s*(L/2+.35+r*math.cos(a))) for a in np.linspace(0,math.pi/2,24)]
    top=lathe([*[(R*math.sin(a),1.05+R*math.cos(a)) for a in np.linspace(.0001,math.pi/2,28)],(R,0),(R*.96,0)],mat('f7f5f0',.08,coat=1),128,par=e);bot=lathe([*[(R*.95*math.sin(a),-1.05-R*.95*math.cos(a)) for a in np.linspace(.0001,math.pi/2,28)],(R*.95,.0)],mat('ffffff',.0,trans=1,ior=1.2),128,par=e);bot.visible_shadow=False
    sg=mat('fffdf6',.5,sss=.4);s=prim('ico_sphere',sg,subdivisions=3,radius=.088,loc=(0,0,-20));i=0
    while i<210:
        p=rng.uniform(-1,1,3)*np.array([R,R,.95])*.86+np.array([0,0,-.72]);
        rr=math.hypot(p[0],p[1]);z=p[2]
        if rr<R*.82 and (z>-1.05 or math.dist(p,(0,0,-1.05))<R*.82):o=obj(s.data,None,loc=tuple(p),par=e);i+=1
    bake(top,'location',lambda t:(0,0,.75*E(min(1,max(0,t-.08)/.3))))
    for k in range(26):
        o=obj(s.data,None,par=e);d=rng.normal(size=3);bake(o,'location',lambda t,d=d:tuple(np.array([d[0]*.12,d[1]*.12,.1])+np.array([d[0]*.8,d[1]*.8,.45+.25*d[2]])*E(min(1,max(0,t-.1)/.4))))
    e.location=(0,0,2.1);bake(e,'rotation_euler',lambda t:(math.radians(8),math.radians(38),math.radians(-40+60*t)));studio(8.6,8,-16,-6,2.15,fst=5)
def pop_culture():
    vi=mat('070708',.22,coat=.6,aniso=.6);t=vi.node_tree;co_=t.nodes.new('ShaderNodeTexCoord');w=t.nodes.new('ShaderNodeTexWave');w.wave_type='RINGS';w.rings_direction='Z';w.inputs['Scale'].default_value=9;w.inputs['Distortion'].default_value=.0;b=t.nodes.new('ShaderNodeBump');b.inputs['Strength'].default_value=.35;b.inputs['Distance'].default_value=.012;t.links.new(co_.outputs['Object'],w.inputs['Vector']);t.links.new(w.outputs['Fac'],b.inputs['Height']);t.links.new(b.outputs[0],t.nodes['Principled BSDF'].inputs['Normal'])
    e=empty();pr=[(.05,.05),(.9,.05),(.92,.035)];
    for r in np.linspace(1.0,2.38,9):pr+=[(r,.04),(r+.012,.03),(r+.024,.04)]
    pr+=[(2.45,.05),(2.5,.03),(2.5,-.03),(2.45,-.05),(.05,-.05)];lathe(pr,vi,256,par=e);lathe([(.05,.056),(.86,.056),(.87,.05)],mat('ffd21f',.55),128,par=e);lathe([(.05,.058),(.30,.058)],mat('f4f2ec',.5),96,par=e)
    text('ASTUTE',.17,ink,'Fraunces',0,par=e,loc=(0,.55,.06));text('SIDE A',.09,ink,'Figtree',0,par=e,loc=(0,-.55,.06));box((.36,.05,.004),ink,0,par=e,loc=(0,.0,.0));e.location=(0,0,2.25);x=empty();e.parent=x;e.location=(0,0,0);x.location=(0,0,2.3);x.rotation_euler=(math.radians(58),math.radians(8),0);bake(e,'rotation_euler',lambda t:(0,0,-4.2*t));studio(9,10,-14,-6,2.25,fst=6)
def life():
    m=mat('f3efe8',.28,coat=.4);e=empty();e.rotation_euler=(math.radians(78),0,0);e.location=(0,0,2)
    def pill(w,h,d,b,mt,z,par=e):
        c=bpy.data.curves.new('s','CURVE');c.dimensions='2D';c.fill_mode='BOTH';c.extrude=d/2-b;c.bevel_depth=b;c.bevel_resolution=8;r=h/2-b;pts=[(sx*(w/2-h/2)+r*math.cos(a),r*math.sin(a)) for sx,a0 in((1,-90),(-1,90)) for a in np.radians(np.linspace(a0,a0+180,40))];s=c.splines.new('POLY');s.points.add(len(pts)-1);s.points.foreach_set('co',[q for x,y in pts for q in(x,y,0,1)]);s.use_cyclic_u=True;c.materials.append(mt);return obj(c,None,False,par=par,loc=(0,0,z))
    pill(4.7,2.55,.5,.2,m,0);tr=mat('ffb000',.35);pill(4.1,1.95,.1,.03,tr,.23);i=tr.node_tree.nodes['Principled BSDF'].inputs['Base Color']
    for fr,c in((4,'ffa21f'),(9,'141a3f')):i.default_value=(*lin(c),1);i.keyframe_insert('default_value',frame=fr)
    k=lathe([(0,.62),(.5,.615),(.74,.57),(.83,.46),(.84,.2),(.84,.0)],mat('e9e9ee',.14,1),160,par=e);bake(k,'location',lambda t:(1.07-2.14*E(min(1,max(0,t-.1)/.24)),0,.28));studio(9,8,-30,-20,1.95,fst=6)
def weird_facts():
    W=2048;n=1400;H=400;a=np.ones((n*2,H,3))*np.array([1,.80,.02]);a=np.ones((4096,320,3))*np.array([1.,.78,.02])
    for i in range(0,4096,16):
        L=200 if i%128==0 else 130 if i%64==0 else 70;a[i:i+(5 if i%128==0 else 3),:L]=.03
    m=mat('ffffff',.3,coat=.6);t=m.node_tree;tc=t.nodes.new('ShaderNodeTexCoord');im=t.nodes.new('ShaderNodeTexImage');im.image=image(a);t.links.new(tc.outputs['UV'],im.inputs[0]);t.links.new(im.outputs[0],t.nodes['Principled BSDF'].inputs['Base Color'])
    e=empty();hh=6.2;nx=17;x=np.linspace(-1,1,nx);nz=120;v=[(q*.46,-.10*(1-q*q),z*hh/nz) for z in range(nz+1) for q in x];f=[(i*nx+j,i*nx+j+1,(i+1)*nx+j+1,(i+1)*nx+j) for i in range(nz) for j in range(nx-1)];me=mesh(v,f);uv=me.uv_layers.new();li=np.array([l.vertex_index for l in me.loops]);uv.data.foreach_set('uv',np.stack([(li%nx)/(nx-1),(li//nx)/nz],1).ravel());b=obj(me,m,par=e);sm=b.modifiers.new('s','SOLIDIFY');sm.thickness=.012
    for k in range(1,16):text(str(k+185) if False else str(k*10),.24,ink,'Figtree',.0,par=b,loc=(.22,-.105,k*hh/16+.13),rot=(math.radians(90),0,.0))
    box((.98,.12,.16),mat('c9ccd0',.25,1),.02,par=b,loc=(0,-.05,hh+.03));bake(b,'location',lambda t:(-.55,-.15,-5.4+5.0*E(min(1,(t+.03)/.42))))
    bd=box((2.5,1.0,2.0),mat('15151a',.5),.28,seg=8,loc=(.25,.1,1.0));box((2.52,.92,.5),mat('ffd400',.4),.1,loc=(.25,.1,.95));lathe([(0,.02),(.62,.02),(.66,0),(.66,-.02)],mat('c9ccd0',.25,1),96,loc=(.35,-.42,1.02),rot=(math.radians(90),0,0));studio(10.5,8,-26,-16,2.45,fst=6)
globals()[key]()
R=S.render;R.engine='CYCLES';cy=S.cycles;cy.samples=20 if still else int(os.environ.get('SPP',26));cy.use_adaptive_sampling=True;cy.adaptive_threshold=.08;cy.use_denoising=True;cy.denoiser='OPENIMAGEDENOISE';cy.max_bounces=7;cy.transmission_bounces=7;cy.diffuse_bounces=2;cy.glossy_bounces=4;cy.caustics_refractive=False;cy.caustics_reflective=False;cy.sample_clamp_indirect=4
R.resolution_x,R.resolution_y=1920,1080;R.resolution_percentage=50 if still else int(os.environ.get('RES',75));R.use_motion_blur=not still;R.motion_blur_shutter=.5;R.use_persistent_data=True;S.view_settings.view_transform='Khronos PBR Neutral';R.image_settings.file_format='JPEG';R.image_settings.quality=97
os.makedirs(out,exist_ok=True)
if os.environ.get('QD'):cy.denoising_quality=os.environ['QD'];cy.denoising_prefilter='FAST'
R.threads_mode='AUTO'
import time
for fr in([int(N*.62)] if still else range(N)):
    p=f'{out}/{key}.jpg' if still else f'{out}/f{fr:05d}.jpg'
    if not still and os.path.exists(p):continue
    if os.environ.get('MAXF') and fr>=int(os.environ['MAXF']):break
    t0=time.time();S.frame_set(fr);R.filepath=os.path.abspath(p);bpy.ops.render.render(write_still=True);print(key,fr,round(time.time()-t0,1),flush=True)
