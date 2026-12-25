# One real, scanned object to a subject, photographed on a seamless paper of the subject's own colour.
# python objects.py <subject> <out dir> [still]
import bpy,sys,os,math,time,random
from mathutils import Vector,Euler,Matrix
key,out=sys.argv[1],sys.argv[2];still='still' in sys.argv;H=os.path.dirname(os.path.abspath(__file__));e=os.environ.get
COL=dict(economics='FFE600',sport='A6FF00',nature='00D451',science='00E5A0',maths='0E9A70',language='00D9D9',technology='00A6FF',space='2B5CFF',philosophy='4C6FFF',cinema='6E3AFF',psychology='9B5CFF',music='C13AFF',weird_facts='E040FB',art='FF00A8',pop_culture='FF3D7F',human_body='FF2D5F',medicine='FF3B30',food='FF7A1A',history='FFB000',life='FFC49B')
LEN=dict(space=46,food=16,philosophy=16,medicine=16,pop_culture=16,life=16,weird_facts=16)
# model, height it fills, turn about z (degrees, start and end), camera height angle, tilt (x,y), lift off the paper
P=dict(nature=('lambis_shell',2.6,-24,14,8,(62,0),.05),maths=('chess_set',.95,196,206,27,(0,0),0),technology=('circuit_board',2.9,-30,-14,30,(0,0),0),
 music=('Ukulele_01',3.3,-20,16,4,(0,-16),.1),human_body=('lemon',2.2,-40,10,12,(8,62),0),economics=('CashRegister_01',2.45,-34,-18,14,(0,0),0),
 psychology=('magnifying_glass_01',2.8,-20,14,6,(0,24),.06),sport=('baseball_01',2.3,-60,30,8,(20,18),0),language=('Megaphone_01',2.1,4,28,4,(0,8),.45),
 history=('pocket_watch',2.9,-24,8,3,(-6,8),.12),art=('marble_bust_01',2.8,-34,-8,3,(0,0),0),science=('lightbulb_01',2.8,-30,30,6,(0,0),0),
 cinema=('filmstrip_projector_8mm',2.75,28,46,8,(0,0),0),food=('yellow_onion',2.35,-30,-4,10,(0,0),0),philosophy=('horse_statue_01',2.85,-14,8,4,(0,0),0),
 medicine=('food_lime_01',2.2,-40,-10,12,(6,70),0),pop_culture=('book_encyclopedia_set_01',1.95,-34,-20,10,(0,0),0),life=('alarm_clock_01',2.75,-24,-6,6,(0,0),0),
 weird_facts=('measuring_tape_01',2.2,18,38,12,(0,0),0),space=(None,3.1,-104,-86,0,(0,0),0))
if e('SET'):P[key]=eval(e('SET'))
name,size,a0,a1,el,tilt,lift=P[key];N=LEN.get(key,31);random.seed(4)
def lin(h):
    c=[int(h[i:i+2],16)/255 for i in(0,2,4)];return tuple(x/12.92 if x<.04045 else((x+.055)/1.055)**2.4 for x in c)
bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene;C=bpy.context.collection;S.frame_start=0;S.frame_end=N-1;S.render.fps=30
bg=lin(COL[key])
def link(o):C.objects.link(o);return o
# ── the object
root=link(bpy.data.objects.new('root',None));turn=link(bpy.data.objects.new('turn',None));root.parent=turn;D={}
if name:
    with bpy.data.libraries.load(f'{H}/m/{name}/{name}.blend',link=False) as(a,b):b.objects=[o for o in a.objects if not o.startswith(('wdg','Sphere_stash','WGT'))]
    for o in b.objects:
        if o.type in('CAMERA','LIGHT') or any(x in o.name for x in('_cable','_schuko','_connector')) or o.hide_render or(key=='pop_culture' and int(o.name[-2:] if o.name[-2:].isdigit() else 0)>11):continue
        link(o);D[o.name]=o
        if key=='maths' and('white' in o.name or 'pawn' in o.name):o.hide_render=True
    bpy.context.view_layer.update();pts=[]
    for o in D.values():
        if o.type=='MESH' and not(key=='maths' and 'board' not in o.name) and 'strap' not in o.name and 'schuko' not in o.name and 'cable' not in o.name:pts+=[o.matrix_world@Vector(c) for c in o.bound_box]
    lo=Vector([min(p[i] for p in pts) for i in range(3)]);hi=Vector([max(p[i] for p in pts) for i in range(3)])
    s=size/((hi-lo).z if key not in('maths','pop_culture','psychology') else (hi-lo).z);W=hi.x-lo.x;s={'maths':4.3/W,'nature':3.1/W,'technology':3.3/W}.get(key,s)
    top=[o for o in D.values() if o.parent is None or o.parent.name not in D]
    W_={o:o.matrix_world.copy() for o in top}
    for o in top:
        for q in list(o.constraints):o.constraints.remove(q)
        w=W_[o];o.parent=root;o.matrix_parent_inverse=Matrix();o.matrix_world=w
    c=(lo+hi)/2;root.scale=(s,)*3;root.location=(-c.x*s,-c.y*s,-c.z*s);h=(hi-lo).z*s
    for o in D.values():
        if o.type=='MESH':
            for m in o.data.materials:
                if m and m.use_nodes:
                    for n in m.node_tree.nodes:
                        if n.type=='TEX_IMAGE':n.interpolation='Cubic'
else:
    import numpy as np
    bpy.ops.mesh.primitive_uv_sphere_add(segments=360,ring_count=180,radius=size/2);o=bpy.context.object;o.parent=root;o.data.polygons.foreach_set('use_smooth',[True]*len(o.data.polygons));h=size
    m=bpy.data.materials.new('moon');m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF'];b.inputs['Roughness'].default_value=1;b.inputs['Specular IOR Level'].default_value=0
    i=t.nodes.new('ShaderNodeTexImage');i.image=bpy.data.images.load(H+'/moon.png');i.interpolation='Cubic';g=t.nodes.new('ShaderNodeHueSaturation');g.inputs['Saturation'].default_value=.55;g.inputs['Value'].default_value=1.5;t.links.new(i.outputs[0],g.inputs['Color']);t.links.new(g.outputs[0],b.inputs['Base Color'])
    d=t.nodes.new('ShaderNodeTexImage');d.image=bpy.data.images.load(H+'/ldem.png');d.image.colorspace_settings.name='Non-Color';d.interpolation='Cubic';u=t.nodes.new('ShaderNodeBump');u.inputs['Strength'].default_value=1;u.inputs['Distance'].default_value=.085;t.links.new(d.outputs[0],u.inputs['Height']);t.links.new(u.outputs[0],b.inputs['Normal']);o.data.materials.append(m)
bpy.context.view_layer.update()
turn.rotation_euler=(math.radians(tilt[0]),math.radians(tilt[1]),0);tt=link(bpy.data.objects.new('tt',None));turn.parent=tt;bpy.context.view_layer.update()
zs=[(o.matrix_world@v.co).z for o in D.values() if o.type=='MESH' and not o.hide_render and 'strap' not in o.name and 'schuko' not in o.name for v in list(o.data.vertices)[::3]];zmin=min(zs) if zs else -h/2;tt.location.z=-zmin+lift;mid=tt.location.z
# ── grains of rice, twice as many on every square
if key=='maths':
    rm=bpy.data.materials.new('rice');rm.use_nodes=True;b=rm.node_tree.nodes['Principled BSDF'];b.inputs['Base Color'].default_value=(.9,.84,.7,1);b.inputs['Roughness'].default_value=.35;b.inputs['Subsurface Weight'].default_value=.12;b.inputs['Subsurface Scale'].default_value=.03
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=10,radius=1);g=bpy.context.object;g.scale=(.062,.021,.019);bpy.ops.object.transform_apply(scale=True);g.data.polygons.foreach_set('use_smooth',[True]*len(g.data.polygons));g.data.materials.append(rm);g.hide_render=True
    bd=[o for o in D.values() if 'board' in o.name][0];tp=max(v.co.z for v in bd.data.vertices)*s;q=float(e('SQ','.0575'))*s;tz=tp+root.location.z
    for r in range(2):
        for k in range(8):
            n=min(2**(k+8*r),900);x0=(3.5-k)*q;y0=(3.5-r)*q;R=min(.42*q,.05*n**.42)
            for _ in range(n):
                rr=R*math.sqrt(random.random());th=random.random()*6.283;pile=max(0,(1-rr/R))*R*.75 if n>8 else 0
                z=tz+.02+pile*(random.random()**.5 if n>8 else 0);p=link(g.copy());p.hide_render=False;p.parent=turn;p.location=(x0+(rr*math.cos(th) if n>1 else 0),y0+(rr*math.sin(th) if n>1 else 0),z);p.rotation_euler=(random.gauss(0,.18),random.gauss(0,.22 if n>8 else .02),random.random()*6.28)
# ── a black stage: a dark gloss floor, the subject's colour only as a glow behind the object and a light along its edge
def nd(x):return t.nodes.new('ShaderNode'+x)
m=bpy.data.materials.new('floor');m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF'];b.inputs['Base Color'].default_value=(.004,.004,.005,1);b.inputs['Roughness'].default_value=.42;b.inputs['Specular IOR Level'].default_value=.3
if key!='space':bpy.ops.mesh.primitive_plane_add(size=60);bpy.context.object.data.materials.append(m)
m=bpy.data.materials.new('glow');m.use_nodes=True;t=m.node_tree;L=t.links.new;tc=nd('TexCoord');mp=nd('Mapping');mp.inputs['Location'].default_value=(0,0,0);ln=nd('VectorMath');ln.operation='LENGTH';mr=nd('MapRange');mr.interpolation_type='SMOOTHERSTEP';mr.inputs[1].default_value=0;mr.inputs[2].default_value=1;mr.inputs[3].default_value=1;mr.inputs[4].default_value=0;pw=nd('Math');pw.operation='POWER';pw.inputs[1].default_value=2.7;GL=nd('Math');GL.operation='MULTIPLY';em=nd('Emission');em.inputs[0].default_value=(*bg,1)
L(tc.outputs['Object'],ln.inputs[0]);L(ln.outputs['Value'],mr.inputs[0]);L(mr.outputs[0],pw.inputs[0]);L(pw.outputs[0],GL.inputs[0]);L(GL.outputs[0],em.inputs[1]);L(em.outputs[0],t.nodes['Material Output'].inputs[0])
bpy.ops.mesh.primitive_circle_add(radius=9,vertices=96,fill_type='NGON');gl=bpy.context.object;gl.data.materials.append(m);gl.scale=(5.6,4.4,1);gl.rotation_euler=(math.pi/2,0,0);gl.location=(.3,6.5,2.2);gl.visible_diffuse=False;gl.visible_shadow=False
w=bpy.data.worlds.new('w');S.world=w;w.use_nodes=True;t=w.node_tree;L=t.links.new;env=nd('TexEnvironment');env.image=bpy.data.images.load(f"{H}/h/{e('HDR','studio_small_09')}.hdr");tc=nd('TexCoord');mp=nd('Mapping');mp.inputs['Rotation'].default_value=(0,0,math.radians(float(e('HR','120'))));b1=t.nodes['Background'];b1.inputs[1].default_value=0 if key=='space' else float(e('HS','.16'));b2=nd('Background');b2.inputs[0].default_value=(0,0,0,1);lp=nd('LightPath');mx=nd('MixShader')
L(tc.outputs['Generated'],mp.inputs[0]);L(mp.outputs[0],env.inputs[0]);L(env.outputs[0],b1.inputs[0]);mm=nd('Math');mm.operation='MAXIMUM';L(lp.outputs['Is Camera Ray'],mm.inputs[0]);L(lp.outputs['Is Transmission Ray'],mm.inputs[1]);L(mm.outputs[0],mx.inputs[0]);L(b1.outputs[0],mx.inputs[1]);L(b2.outputs[0],mx.inputs[2]);L(mx.outputs[0],t.nodes['World Output'].inputs[0])
aim=Vector((0,0,mid if key!='maths' else mid-.1))
def area(loc,sz,p,col=(1,1,1),sy=None):
    l=bpy.data.lights.new('l','AREA');l.size=sz;l.energy=p;l.color=col
    if sy:l.shape='RECTANGLE';l.size_y=sy
    o=link(bpy.data.objects.new('l',l));o.visible_camera=False;o.location=loc;o.rotation_euler=(aim-Vector(loc)).to_track_quat('-Z','Y').to_euler();return o
rc=bpy.data.collections.new('only');[rc.objects.link(o) for o in bpy.data.objects if o.type=='MESH' and o.name not in('Plane','Circle') and not o.hide_render]
mxc=max(bg);tint=tuple(.12+.88*c/mxc for c in bg)
if key=='space':LI=[(area((-9,-6,4),1.2,1150),1),(area((7,8,2),4,900,tint),1)]
else:LI=[(area((-3.6,-3.8,6.4),2.2,float(e('KEY','620')),(1,.97,.93)),1),(area((5.2,3.4,3.2),.9,float(e('RIM','300' if key=='maths' else '850')),tint,4.6),0),(area((-4.6,4.6,4.6),1.0,(200 if key=='maths' else 700),tint,3.6),2),(area((2.5,-6,1.2),3,45),1)]
for q_ in LI[1:3]:
    if key!='space':q_[0].light_linking.receiver_collection=rc
cam=bpy.data.cameras.new('c');cam.lens=85;cam.shift_x={'weird_facts':-.13,'nature':-.21,'maths':-.27}.get(key,-.2);co=link(bpy.data.objects.new('c',cam));S.camera=co;dist={'space':11.6}.get(key,float(e('DIST','12.2')))
fo=link(bpy.data.objects.new('f',None));fo.location=aim+Vector((0,-size*.22,0)) if key not in('maths',) else Vector((-1,-1.4,mid));cam.dof.use_dof=key!='space';cam.dof.focus_object=fo;cam.dof.aperture_fstop=float(e('FST','.45'))
B0={}
E_=lambda u:1-(1-u)**3
GV=float(e('GLOW','.34'));SP=float(e('SPIN','70')) if key!='space' else 26
for f in range(-1,N+1):
    x=max(0,f)/30;T=(N-1)/30;arr=math.exp(-x*9.5);lv=max(0,x-(T-.13))/.13;ang=a1+(a0-a1)*(1-x/T)-SP*arr+SP*.45*lv*lv
    if key=='maths':ang=a1+(a0-a1)*(1-x/T)-16*arr+8*lv*lv
    tt.rotation_euler=(0,0,math.radians(ang));tt.keyframe_insert('rotation_euler',frame=f)
    k=1-math.exp(-x*3.2);a=math.radians(el+3*(1-k));d=dist*(1.0+.16*math.exp(-x*7)-.045*x/T);co.location=aim+Vector((0,-d*math.cos(a),d*math.sin(a)));co.rotation_euler=(aim-co.location).to_track_quat('-Z','Y').to_euler();co.keyframe_insert('location',frame=f);co.keyframe_insert('rotation_euler',frame=f)
    for o_,dl in LI:
        if f<=0:o_['w']=o_.data.energy if 'w' not in o_ else o_['w']
        q=min(1,max(0,(f+1.5-dl*1.5)/3));o_.data.energy=o_['w']*q*q*(3-2*q);o_.data.keyframe_insert('energy',frame=f)
    q=min(1,max(0,(f+1)/4));GL.inputs[1].default_value=GV*q;GL.inputs[1].keyframe_insert('default_value',frame=f)
    for n,o in D.items():
        if key=='cinema' and 'spool_' in n and 'arm' not in n:
            o.rotation_euler.x=-f*.12;o.keyframe_insert('rotation_euler',frame=f)
        if key=='life' and f>=0 and n.startswith('alarm_clock_01') and o.parent==root and False:pass
R=S.render;R.engine='CYCLES';c=S.cycles;c.samples=int(e('SPP','24'));c.use_adaptive_sampling=True;c.adaptive_threshold=float(e('AT','.06'));c.use_denoising=True;c.denoiser='OPENIMAGEDENOISE';c.denoising_quality=e('DQ','BALANCED');c.denoising_prefilter='FAST';c.max_bounces=8;c.transmission_bounces=8;c.transparent_max_bounces=12;c.diffuse_bounces=2;c.glossy_bounces=4;c.caustics_refractive=False;c.caustics_reflective=False;c.sample_clamp_indirect=6
R.resolution_x,R.resolution_y=1920,1080;R.resolution_percentage=int(e('RES','50' if still else '100'));R.use_motion_blur=not still;R.motion_blur_shutter=.5;R.use_persistent_data=True;S.view_settings.view_transform='Khronos PBR Neutral';R.image_settings.file_format='JPEG';R.image_settings.quality=98;os.makedirs(out,exist_ok=True)
for fr in([int(N*.6)] if still else range(N)):
    p=f'{out}/{key}.jpg' if still else f'{out}/f{fr:05d}.jpg'
    if not still and os.path.exists(p):continue
    if e('MAXF') and fr>=int(e('MAXF')):break
    t0=time.time();S.frame_set(fr);R.filepath=os.path.abspath(p);bpy.ops.render.render(write_still=True);print('@',key,fr,round(time.time()-t0,1),flush=True)
