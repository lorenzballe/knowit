gsap.registerPlugin(CustomEase,DrawSVGPlugin,MotionPathPlugin);
CustomEase.create('snap','M0,0 C0.16,1 0.3,1 1,1');CustomEase.create('glide','M0,0 C0.2,0 0,1 1,1');
const DUR=82,film=document.getElementById('film'),tl=gsap.timeline({paused:true});
const SUB=[['economics','Economics','#FFE600',1],['sport','Sport','#A6FF00',1],['nature','Nature','#00D451',1],['science','Science','#00E5A0',1],['maths','Maths','#0E9A70',0],['language','Language','#00D9D9',1],['technology','Technology','#00A6FF',1],['space','Space','#2B5CFF',0],['philosophy','Philosophy','#4C6FFF',0],['cinema','Cinema','#6E3AFF',0],['psychology','Psychology','#9B5CFF',0],['music','Music','#C13AFF',0],['weird_facts','Weird facts','#E040FB',0],['art','Art','#FF00A8',0],['pop_culture','Pop culture','#FF3D7F',0],['human_body','Human body','#FF2D5F',0],['medicine','Medicine','#FF3B30',0],['food','Food','#FF7A1A',1],['history','History','#FFB000',1],['life','Life','#FFC49B',1]];
const INK='#10100c',CREAM='#F2F1EC';
const icon=(name,size,col,sw=1.9,css='')=>`<svg class="ic" viewBox="0 0 24 24" width="${size}" height="${size}" style="${css}"><path d="${ICONS[name]}" fill="none" stroke="${col}" stroke-width="${sw}" stroke-linecap="round" stroke-linejoin="round"/></svg>`;
const rnd=s=>{let a=s;return()=>{a|=0;a=a+0x6D2B79F5|0;let t=Math.imul(a^a>>>15,1|a);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296}};
const el=(p,html,css='',cls='')=>{const d=document.createElement('div');d.className=cls;d.style.cssText=css;d.innerHTML=html;p.appendChild(d);return d};
const scenes=[];const scene=(a,b,bg='#000')=>{const d=el(film,'',`background:${bg}`,'sc');scenes.push([d,a,b]);return d};
const ticks=[];const tick=(a,b,f)=>ticks.push([a,b,f]);
const cl=(x,a=0,b=1)=>Math.min(b,Math.max(a,x)),lerp=(a,b,t)=>a+(b-a)*t,part=(t,a,b)=>cl((t-a)/(b-a));
const E={out:gsap.parseEase('expo.out'),io:gsap.parseEase('power3.inOut'),glide:gsap.parseEase('glide'),back:gsap.parseEase('back.out(1.6)'),sine:gsap.parseEase('sine.inOut'),in:gsap.parseEase('power3.in'),o3:gsap.parseEase('power3.out')};
// words: "|" breaks a line, *x* is the word that stays bright
function H(p,txt,x,y,size,css='',cls=''){const html=txt.split('|').map(l=>'<span class="l">'+l.split(' ').map(w=>w.startsWith('*')?`<span class="w k">${w.replace(/\*/g,'')}</span>`:`<span class="w">${w}</span>`).join('')+'</span>').join('');
  return el(p,html,`${x===null?'':`left:${x}px;`}top:${y}px;font-size:${size}px;${css}`,'h '+(x===null?'c ':'')+cls)}
const ws=e=>e.querySelectorAll('.w');
function inn(e,t,o={}){tl.fromTo(ws(e),{y:o.y??70,opacity:0,rotationX:-35,transformPerspective:900},{y:0,opacity:1,rotationX:0,duration:o.d??.75,ease:'snap',stagger:o.s??.07},t)}
function out(e,t,o={}){tl.to(ws(e),{y:o.y??-50,opacity:0,duration:.3,ease:'power2.in',stagger:.02},t)}
const dim=(e,t,c='#5c5b57')=>tl.to(e.querySelectorAll('.w:not(.k)'),{color:c,duration:.4},t);
// ── clips
const cache=new Map();const clips=[];
function clip(p,id,a,b,start,rate,css,w=915,h=1515,dir){const d=el(p,`<canvas width="${w}" height="${h}"></canvas>`,css,'card');clips.push({c:d.firstChild,g:d.firstChild.getContext('2d'),id,a,b,start,rate,w,h,last:-1});return d}
function wheel(p){const d=el(p,SUB.map(s=>`<i style="position:absolute;left:0;top:0;width:100px;height:100px;background:linear-gradient(180deg,rgba(255,255,255,.25),rgba(255,255,255,0) 45%),${s[2]}"></i>`).join('')+`<img src="a/launch-a.png" style="position:absolute;left:-270px;top:-270px;width:540px;height:540px">`,'position:absolute;left:960px;top:540px;width:0;height:0');
  const c=[...d.querySelectorAll('i')],A=d.querySelector('img');const st={open:0,ring:0,R:300,spin:0,a:1,A:1,s:2.6,thin:1,cs:1};
  c.forEach((e,i)=>e.style.zIndex=String(20-Math.round(Math.abs(i-9.5))));A.style.zIndex=30;
  return {d,st,put(){const S=180*st.s,cw=S*.3,ch=S*.44;c.forEach((e,i)=>{const o=E.out(cl(st.open*1.9-i*.045)),side=i/19*2-1,an=side*34*Math.PI/180*o,py=S*.3,rc=S*.33;const fx=Math.sin(an)*rc,fy=py-Math.cos(an)*rc;
     const g=E.glide(cl(st.ring*1.12-(19-i)*.006)),a=-Math.PI/2+(i+.5)/20*2*Math.PI+st.spin;const tx=Math.cos(a)*st.R,ty=Math.sin(a)*st.R;let b0=Math.atan2(fy,fx),b1=Math.atan2(ty,tx);while(b1<b0)b1+=2*Math.PI;while(b1-b0>=2*Math.PI)b1-=2*Math.PI;const r=lerp(Math.hypot(fx,fy),st.R,g),b=lerp(b0,b1,g);
     const seg=2*Math.PI*st.R/20*.74,w=lerp(cw,seg,g)*st.cs,h=lerp(ch,lerp(seg*1.25,14,st.thin),g)*st.cs;const tu=lerp(an,b1+Math.PI/2,g);e.style.width=w+'px';e.style.height=h+'px';e.style.borderRadius=lerp(cw*.2,Math.min(w,h)*lerp(.2,.5,st.thin),g)+'px';e.style.transform=`translate(${Math.cos(b)*r-w/2}px,${Math.sin(b)*r-h/2}px) rotate(${tu}rad)`;e.style.opacity=cl(o*2.2)*st.a});
     A.style.opacity=st.A;A.style.transform=`scale(${S/540})`}}}
// ── the phone
function phone(p,w){let pl='';for(let i=1;i<12;i++)pl+=`<div class="pl" style="transform:translateZ(${-i*3.6}px)"></div>`;const o=el(p,`<div class="ph" style="width:432px;height:904px;left:0;top:0">${pl}<div class="fr"></div><div class="gl"></div><div class="sn"></div><div class="is"></div><div class="gr"></div></div>`,'position:absolute;perspective:2200px;width:432px;height:904px');return{o,ph:o.firstChild,sn:o.querySelector('.sn')}}
function aura(s,a,b,cols,x=960,y=560,w=1500,h=1000,o=.42){const g=el(s,'',`position:absolute;left:${x-w/2}px;top:${y-h/2}px;width:${w}px;height:${h}px`);s.prepend(g);const n=cols.length;tick(a,b,t=>{const u=part(t,a,b)*(n-1),i=Math.min(n-2,Math.floor(u)),m=n>1?gsap.utils.interpolate(cols[i],cols[i+1],u-i):cols[0];const p=E.out(part(t,a,a+.8));g.style.background=`radial-gradient(closest-side,${m},transparent)`;g.style.opacity=o*p*(.9+.1*Math.sin(t*3));g.style.transform=`translate(${Math.sin(t*.8)*70}px,${Math.cos(t*.7)*40}px) scale(${.7+.3*p})`})}
// ── a real card, filmed frame by frame. map(t) says which frame shows
function clip(p,id,a,b,map,css,w=1281,h=2121){const d=el(p,`<canvas width="${w}" height="${h}"></canvas>`,css,'card');clips.push({c:d.firstChild,g:d.firstChild.getContext('2d'),id:'h_'+id,a,b,map,w,h,last:-1});return d}
async function frame(id,n){const u=`clips/${id}/f${String(n).padStart(5,'0')}.jpg`;if(cache.has(u))return cache.get(u);const i=new Image();i.src=u;await i.decode();if(id[0]==='x')return i;cache.set(u,i);if(cache.size>90)cache.delete(cache.keys().next().value);return i}
const keys=(...k)=>t=>{if(t<=k[0][0])return k[0][1];for(let i=1;i<k.length;i++)if(t<k[i][0])return lerp(k[i-1][1],k[i][1],(t-k[i-1][0])/(k[i][0]-k[i-1][0]));return k[k.length-1][1]};
const show=(e,o)=>e.style.opacity=o,tr=(e,s)=>e.style.transform=s;
// words typed by hand, with the cursor after them
function typed(p,txt,x,y,size,a,b,end,css='',cur='#fff'){const chars=[...txt];const d=el(p,'',`${x===null?'left:0;width:1920px;text-align:center;':`left:${x}px;`}top:${y}px;font-size:${size}px;${css}`,'h');
  tick(a,end,t=>{const n=Math.round(part(t,a,b)*chars.length);let s='',em=false;chars.forEach((c,i)=>{if(i===n)s+='<b class="cu"></b>';if(c==='*'){em=!em;s+=em?'<i>':'</i>';return}if(c==='|'){s+='<br>';return}s+=i<n?c:`<span style="opacity:0">${c}</span>`});if(n>=chars.length)s+='<b class="cu"></b>';d.innerHTML=s;const c=d.querySelector('.cu');c.style.background=cur;c.style.opacity=t>b+.1&&Math.floor((t-b)*2)%2?0:1});return d}


const smooth=(...k)=>{// a curve through the points, with no corner in it
 const x=k.map(p=>p[0]),y=k.map(p=>p[1]),n=k.length,d=[],m=[];for(let i=0;i<n-1;i++)d.push((y[i+1]-y[i])/(x[i+1]-x[i]));m.push(d[0]);for(let i=1;i<n-1;i++)m.push(d[i-1]*d[i]<=0?0:2*d[i-1]*d[i]/(d[i-1]+d[i]));m.push(d[n-2]);
 return t=>{if(t<=x[0])return y[0];if(t>=x[n-1])return y[n-1];let i=0;while(t>x[i+1])i++;const h=x[i+1]-x[i],s=(t-x[i])/h,s2=s*s,s3=s2*s;return y[i]*(2*s3-3*s2+1)+m[i]*h*(s3-2*s2+s)+y[i+1]*(3*s2-2*s3)+m[i+1]*h*(s3-s2)}};
// the same, but it starts and stops at rest
const bend=(...k)=>smooth([k[0][0]-1,k[0][1]],...k,[k[k.length-1][0]+1,k[k.length-1][1]]);

// the place for an answer: a thin line, as on a form, and what gets typed on it. every letter is already in its place, only the caret moves. at = the second of each key
function answer(p,say,at,from,to,a,b,tk=tick){const S=88,FT=`500 ${S}px Figtree`,LS=-.015*S,d=el(p,'',`position:absolute;left:0;width:1920px;top:600px;text-align:center;font:${FT};line-height:1.2;letter-spacing:${LS}px;color:#C9C6BC;white-space:pre`),l=el(p,'','position:absolute;left:560px;width:800px;top:724px;height:3px;border-radius:2px;background:#4a4944'),c=el(p,'','position:absolute;top:0;left:0;width:5px;height:84px;border-radius:3px;background:#fff');
 const x=document.createElement('canvas').getContext('2d');const w=s=>{x.font=FT;x.letterSpacing=LS+'px';return x.measureText(s).width};
 tk(a,b,t=>{let n=0;while(n<at.length&&at[n]<=t)n++;const last=n?at[n-1]:from,hold=t-last>.32,h=`<span>${say.slice(0,n)}</span><span style="color:transparent">${say.slice(n)}</span>`;if(d._h!==h){d.innerHTML=h;d._h=h}
  const e=1-part(t,to,to+.22),on=t>=from&&t<to+.22;show(d,on?e:0);show(l,on?e*part(t,from,from+.12):0);tr(l,`scaleX(${E.o3(part(t,from,from+.45))})`);tr(c,`translate(${960-w(say)/2+w(say.slice(0,n))+6}px,610px)`);show(c,t>=from+.1&&t<to-.05&&!(hold&&Math.floor((t-last-.32)*2.4)%2===0)?1:0)})}
const typing=(say,a,b,seed)=>{const R=rnd(seed),g=[...say].map((ch,i)=>(.55+R())*(ch===' '?1.35:1)),s=g.slice(1).reduce((x,y)=>x+y,0);let q=0;return g.map((v,i)=>{if(i)q+=v;return a+(b-a)*q/s})};

// ── the phone itself, in points of the app: 440 wide, 956 high, in its metal. at(centre, top of the glass, pixels a point)
const PHW=440,PHH=956;
{const st=document.createElement('style');st.textContent=`
.dv{position:absolute;left:0;top:0;width:468px;height:984px;transform-origin:0 0}
.dv>*{position:absolute}
.dv .bt{border-radius:2px;background:linear-gradient(180deg,#1a1a19,#8f8b84 5%,#5a5853 12%,#4b4945 88%,#8f8b84 95%,#1a1a19)}
.dv .fr{inset:0;border-radius:76px;background:linear-gradient(148deg,#d3cfc7 0%,#8c8880 7%,#5b5954 17%,#3a3936 38%,#33322f 60%,#56534e 84%,#a5a19a 95%,#cfcbc3 100%);box-shadow:inset 0 0 0 .8px rgba(255,255,255,.30),inset 0 0 0 3.2px rgba(0,0,0,.16)}
.dv .gl{inset:3.6px;border-radius:72.4px;background:#020203;box-shadow:inset 0 0 0 .9px #000,inset 0 0 1.6px 1.3px rgba(255,255,255,.13)}
.dv .sn{left:14px;top:14px;width:440px;height:956px;border-radius:62px;overflow:hidden;background:#000}
.dv .re{inset:3.6px;border-radius:72.4px;background:linear-gradient(118deg,rgba(255,255,255,.075) 0%,rgba(255,255,255,.028) 21%,rgba(255,255,255,0) 21.4%,rgba(255,255,255,0) 100%)}
.dv .is{left:171px;top:28px;width:126px;height:37px;border-radius:19px;background:#000}
.dv .is i{position:absolute;right:11px;top:12px;width:13px;height:13px;border-radius:50%;background:radial-gradient(circle at 38% 34%,#3c4a72 0%,#151a2c 38%,#07080d 70%)}
.dv .tm{left:44px;top:33px;width:96px;text-align:center;font:600 17.5px/26px Figtree;letter-spacing:-.01em;color:#fff;font-variant-numeric:tabular-nums}
.dv .ic3{left:326px;top:38px;width:80px;height:15px;overflow:visible}
.tk i{color:#fff}`;document.head.appendChild(st)}
const BARS=`<svg class="ic3" viewBox="0 0 80 15"><g fill="#fff"><rect x="0" y="9" width="3.200" height="5" rx="1"/><rect x="4.900" y="6.500" width="3.200" height="7.500" rx="1"/><rect x="9.800" y="3.800" width="3.200" height="10.200" rx="1"/><rect x="14.700" y="1" width="3.200" height="13" rx="1"/><path d="M34.500 14.200l2.700-3.200a4.200 4.200 0 0 0-5.400 0zM29.600 8.500l1.700 2a5.200 5.200 0 0 1 6.400 0l1.700-2a7.800 7.800 0 0 0-9.800 0zM26.400 4.800l1.700 2a10.200 10.200 0 0 1 12.800 0l1.700-2a12.800 12.800 0 0 0-16.200 0z"/><rect x="52.500" y="3.200" width="19" height="9" rx="2.400"/><path d="M76.300 5.600v4.200a2.300 2.300 0 0 0 0-4.200z" opacity=".55"/></g><rect x="50.500" y="1.200" width="23" height="13" rx="4.200" fill="none" stroke="#fff" stroke-opacity=".45" stroke-width="1.100"/></svg>`;
// o: the body and its screen. ov: what lies over the screen (the island, the hour, the battery): apart, so that something else can come between the two
function device(p,q=p){const bt=(l,y,h)=>`<i class="bt" style="${l?'left':'right'}:-2.600px;top:${y}px;width:5px;height:${h}px"></i>`;
 const o=el(p,bt(1,172,34)+bt(1,236,64)+bt(1,314,64)+bt(0,258,104)+`<div class="fr"></div><div class="gl"></div><div class="sn"></div>`,'','dv'),ov=el(q,`<div class="re"></div><div class="tm">9:04</div>${BARS}<div class="is"><i></i></div>`,'','dv');
 return{o,ov,sn:o.querySelector('.sn'),at(cx,top,s){const m=`translate(${cx-234*s}px,${top-14*s}px) scale(${s})`;tr(o,m);tr(ov,m)}}}
/* ═══ the phone of the first three seconds: a real solid, metal and glass, in a black room with a few lamps.
   Points of the app (468 by 984, 52 thick). It adds up several looks a frame, as gl.js does, in linear light ═══ */
const PH3=(()=>{
 const Q=Math.max(1,window.devicePixelRatio||1),W=Math.round(1920*Q),H=Math.round(1080*Q),cv=document.createElement('canvas');cv.width=W;cv.height=H;cv.style.cssText='position:absolute;left:0;top:0;width:1920px;height:1080px';
 const g=cv.getContext('webgl2',{antialias:false,alpha:false,preserveDrawingBuffer:true});g.getExtension('EXT_color_buffer_float');g.getExtension('EXT_float_blend');const AN=g.getExtension('EXT_texture_filter_anisotropic');
 const sh=(k,s)=>{const o=g.createShader(k);g.shaderSource(o,'#version 300 es\nprecision highp float;\n'+s);g.compileShader(o);if(!g.getShaderParameter(o,g.COMPILE_STATUS))throw new Error(g.getShaderInfoLog(o));return o};
 const prog=(v,f)=>{const p=g.createProgram();g.attachShader(p,sh(g.VERTEX_SHADER,v));g.attachShader(p,sh(g.FRAGMENT_SHADER,f));g.linkProgram(p);if(!g.getProgramParameter(p,g.LINK_STATUS))throw new Error(g.getProgramInfoLog(p));return new Proxy({p},{get:(o,n)=>n==='p'?p:o[n]??(o[n]=g.getUniformLocation(p,n))})};
 const BODY=prog(`layout(location=0)in vec3 a;layout(location=1)in vec3 n;uniform mat3 R;uniform vec3 sc;uniform vec2 at,jit;out vec3 P,N,G;const float D=2600.;
void main(){P=a;N=R*n;G=R*a;float w=(D+26.-G.z)/D;gl_Position=vec4((G.xy*sc.x+at)/vec2(960.,540.)+jit*w,(.5-G.z/1400.)*w,w);}`,
`in vec3 P,N,G;out vec4 o;uniform sampler2D tx;uniform float on,wet;uniform vec4 L[8];uniform vec3 C[4];
float rr(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+r;return min(max(q.x,q.y),0.)+length(max(q,0.))-r;}
float bx(float x,float h,float s){return smoothstep(-h-s,-h+s,x)*(1.-smoothstep(h-s,h+s,x));}
vec3 env(vec3 r,float s){float a=atan(r.x,r.z),e=asin(clamp(r.y,-1.,1.));vec3 c=vec3(0);for(int i=0;i<4;i++){float d=a-L[2*i].x;d-=6.28318*floor(d/6.28318+.5);vec2 h=L[2*i].zw;c+=C[i]*bx(d,h.x,s+L[2*i+1].x)*bx(e-L[2*i].y,h.y,s+L[2*i+1].x);}return c;}
void main(){vec3 V=normalize(vec3(0.,0.,2626.)-G),n=normalize(N);float nv=max(dot(n,V),0.);vec3 r=reflect(-V,n);float d=-rr(P.xy,vec2(234.,492.),76.);
 bool front=P.z>25.9&&d>6.6;vec3 c;
 if(front){float F=.035+.965*pow(1.-nv,5.);c=env(r,.075)*F*wet;float s=rr(P.xy,vec2(220.,478.),62.),px=fwidth(s);vec2 uv=vec2(P.x/440.+.5,.5-P.y/956.);c+=texture(tx,uv).rgb*on*(1.-smoothstep(-px,px,s));}
 else{float band=abs(P.x)>233.&&abs(abs(P.y)-372.)<3.?.35:1.;vec3 T=vec3(.86,.83,.79);c=T*band*(env(r,.06)*.62+env(r,.34)*.30)+T*.006;}
 o=vec4(c,1.);}`);
 const QUAD=`const vec2 q[4]=vec2[4](vec2(-1,-1),vec2(1,-1),vec2(-1,1),vec2(1,1));out vec2 uv;void main(){gl_Position=vec4(q[gl_VertexID],0.,1.);uv=q[gl_VertexID]*.5+.5;}`;
 const ADD=prog(QUAD,`in vec2 uv;out vec4 o;uniform sampler2D tx;uniform float k;void main(){o=vec4(min(texture(tx,uv).rgb,vec3(1.6))*k,1.);}`);
 const SHOW=prog(QUAD,`in vec2 uv;out vec4 o;uniform sampler2D tx;void main(){vec3 c=clamp(texture(tx,uv).rgb,0.,1.);o=vec4(mix(c*12.92,1.055*pow(c,vec3(1./2.4))-.055,step(.0031308,c)),1.);}`);
 // a flat shape with round corners, given a thickness and a round edge
 const solid=(hw,hh,R,T,b,f=p=>p)=>{const ol=[],K=14;for(const [cx,cy,a0] of [[hw-R,hh-R,0],[R-hw,hh-R,90],[R-hw,R-hh,180],[hw-R,R-hh,270]])for(let i=0;i<=K;i++){const a=(a0+90*i/K)*Math.PI/180;ol.push([cx+R*Math.cos(a),cy+R*Math.sin(a),Math.cos(a),Math.sin(a)])}
  const rows=[];for(let i=0;i<=8;i++){const a=Math.PI/2*i/8;rows.push([b*(1-Math.sin(a)),T/2-b+b*Math.cos(a),Math.sin(a),Math.cos(a)])}for(let i=8;i>=0;i--){const a=Math.PI/2*i/8;rows.push([b*(1-Math.sin(a)),-(T/2-b+b*Math.cos(a)),Math.sin(a),-Math.cos(a)])}
  const v=[],ix=[],n=ol.length,add=(p,q)=>{v.push(...f(p),...f(q));return v.length/6-1};
  for(const [d,z,s,c] of rows)for(const [x,y,nx,ny] of ol)add([x-nx*d,y-ny*d,z],[nx*s,ny*s,c]);
  for(let j=0;j<rows.length-1;j++)for(let i=0;i<n;i++){const a=j*n+i,e=j*n+(i+1)%n;ix.push(a,a+n,e,e,a+n,e+n)}
  for(const [j,c] of [[0,1],[rows.length-1,-1]]){const m=add([0,0,c*T/2],[0,0,c]),s=v.length/6;for(let i=0;i<n;i++){const [x,y,nx,ny]=ol[i],d=rows[j][0];add([x-nx*d,y-ny*d,c*T/2],[0,0,c])}for(let i=0;i<n;i++)ix.push(m,s+i,s+(i+1)%n)}
  return[v,ix]};
 const V=[],I=[],join=([v,ix])=>{const o=V.length/6;for(const x of v)V.push(x);for(const x of ix)I.push(x+o)};join(solid(234,492,76,52,7));
 // the keys: four small pills on the sides
 {const mk=(s,top,h)=>{const [v,ix]=solid(h/2,8.5,8.4,6.4,1.3);for(let i=0;i<v.length;i+=6){const [x,y,z,nx,ny,nz]=v.slice(i,i+6);v[i]=s*(z+233.4);v[i+1]=x+492-top-h/2;v[i+2]=-s*y;v[i+3]=s*nz;v[i+4]=nx;v[i+5]=-s*ny}join([v,ix])};mk(-1,172,34);mk(-1,236,64);mk(-1,314,64);mk(1,258,104)}
 const va=g.createVertexArray();g.bindVertexArray(va);g.bindBuffer(g.ARRAY_BUFFER,g.createBuffer());g.bufferData(g.ARRAY_BUFFER,new Float32Array(V),g.STATIC_DRAW);for(const i of[0,1]){g.enableVertexAttribArray(i);g.vertexAttribPointer(i,3,g.FLOAT,false,24,i*12)}g.bindBuffer(g.ELEMENT_ARRAY_BUFFER,g.createBuffer());g.bufferData(g.ELEMENT_ARRAY_BUFFER,new Uint16Array(I),g.STATIC_DRAW);g.bindVertexArray(null);const e0=g.createVertexArray();
 const tgt=dep=>{const t=g.createTexture();g.bindTexture(g.TEXTURE_2D,t);g.texStorage2D(g.TEXTURE_2D,1,g.RGBA16F,W,H);for(const k of[g.TEXTURE_MIN_FILTER,g.TEXTURE_MAG_FILTER])g.texParameteri(g.TEXTURE_2D,k,g.NEAREST);const f=g.createFramebuffer();g.bindFramebuffer(g.FRAMEBUFFER,f);g.framebufferTexture2D(g.FRAMEBUFFER,g.COLOR_ATTACHMENT0,g.TEXTURE_2D,t,0);if(dep){const r=g.createRenderbuffer();g.bindRenderbuffer(g.RENDERBUFFER,r);g.renderbufferStorage(g.RENDERBUFFER,g.DEPTH_COMPONENT24,W,H);g.framebufferRenderbuffer(g.FRAMEBUFFER,g.DEPTH_ATTACHMENT,g.RENDERBUFFER,r)}return{t,f}},S=tgt(true),A=tgt(false);
 // what the glass shows
 const sc=document.createElement('canvas');sc.width=880;sc.height=1912;const x=sc.getContext('2d'),tx=g.createTexture();g.bindTexture(g.TEXTURE_2D,tx);g.texStorage2D(g.TEXTURE_2D,11,g.SRGB8_ALPHA8,880,1912);g.texParameteri(g.TEXTURE_2D,g.TEXTURE_MIN_FILTER,g.LINEAR_MIPMAP_LINEAR);for(const k of[g.TEXTURE_WRAP_S,g.TEXTURE_WRAP_T])g.texParameteri(g.TEXTURE_2D,k,g.CLAMP_TO_EDGE);if(AN)g.texParameterf(g.TEXTURE_2D,AN.TEXTURE_MAX_ANISOTROPY_EXT,8);
 const glass=()=>{g.bindTexture(g.TEXTURE_2D,tx);g.texSubImage2D(g.TEXTURE_2D,0,0,0,880,1912,g.RGBA,g.UNSIGNED_BYTE,sc);g.generateMipmap(g.TEXTURE_2D)};
 const hal=(i,b)=>{let f=1,r=0;i++;while(i>0){f/=b;r+=f*(i%b);i=Math.floor(i/b)}return r};
 // pose(t): {yaw,pitch,roll,s,x,y,on,wet,lamps:[[azimuth,height,half width,half height,softness,light,[r,g,b]]...]}
 function draw(t,k,n,M,shut,pose){g.viewport(0,0,W,H);g.bindFramebuffer(g.FRAMEBUFFER,A.f);g.clearColor(0,0,0,1);g.clear(g.COLOR_BUFFER_BIT);
  for(let m=0;m<M;m++){const i=k*M+m,p=pose(t+(m+.5)/M*shut),[a,b,c]=[p.yaw,p.pitch,p.roll||0].map(v=>v*Math.PI/180),[sa,ca,sb,cb,sc_,cc]=[Math.sin(a),Math.cos(a),Math.sin(b),Math.cos(b),Math.sin(c),Math.cos(c)];
   // turned about its own height, then leaned, then tilted
   const Y=[[ca,0,sa],[0,1,0],[-sa,0,ca]],X=[[1,0,0],[0,cb,-sb],[0,sb,cb]],Z=[[cc,-sc_,0],[sc_,cc,0],[0,0,1]],mul=(p,q)=>p.map((_,i)=>[0,1,2].map(j=>p[i][0]*q[0][j]+p[i][1]*q[1][j]+p[i][2]*q[2][j])),R=mul(Z,mul(X,Y));
   g.bindFramebuffer(g.FRAMEBUFFER,S.f);g.clear(g.COLOR_BUFFER_BIT|g.DEPTH_BUFFER_BIT);g.enable(g.DEPTH_TEST);g.disable(g.BLEND);g.useProgram(BODY.p);g.uniformMatrix3fv(BODY.R,true,R.flat());g.uniform3f(BODY.sc,p.s,0,0);g.uniform2f(BODY.at,p.x||0,p.y||0);g.uniform2f(BODY.jit,(hal(i,5)-.5)*2/W,(hal(i,7)-.5)*2/H);g.uniform1f(BODY.on,p.on);g.uniform1f(BODY.wet,p.wet);
   const l=[],c3=[];for(let q=0;q<4;q++){const e=p.lamps[q]||[0,0,0,0,0,0,[0,0,0]];l.push(e[0]*Math.PI/180,e[1]*Math.PI/180,e[2]*Math.PI/180,e[3]*Math.PI/180,e[4],0,0,0);c3.push(...e[6].map(v=>v*e[5]))}g.uniform4fv(BODY.L,l);g.uniform3fv(BODY.C,c3);
   g.activeTexture(g.TEXTURE0);g.bindTexture(g.TEXTURE_2D,tx);g.uniform1i(BODY.tx,0);g.bindVertexArray(va);g.drawElements(g.TRIANGLES,I.length,g.UNSIGNED_SHORT,0);
   g.disable(g.DEPTH_TEST);g.bindFramebuffer(g.FRAMEBUFFER,A.f);g.enable(g.BLEND);g.blendFunc(g.ONE,g.ONE);g.useProgram(ADD.p);g.bindTexture(g.TEXTURE_2D,S.t);g.uniform1i(ADD.tx,0);g.uniform1f(ADD.k,1/M);g.bindVertexArray(e0);g.drawArrays(g.TRIANGLE_STRIP,0,4);g.disable(g.BLEND)}
  g.bindFramebuffer(g.FRAMEBUFFER,null);g.useProgram(SHOW.p);g.bindTexture(g.TEXTURE_2D,A.t);g.uniform1i(SHOW.tx,0);g.bindVertexArray(e0);g.drawArrays(g.TRIANGLE_STRIP,0,4)}
 return{cv,sc,x,glass,draw}})();
// a small copy of a filmed card, for when many play at once
const small=(p,id,a,b,map,css)=>{const d=clip(p,id,a,b,map,css,520,861);clips[clips.length-1].id='s_'+id;return d};

/* ═══ 1 · an hour of scrolling: real films, real colours ═══ */
const s1=scene(0,10.98);
const REEL=[['cat','juniper.the.cat','he knows what he did','412K'],['41859','slowbrew','first pour of the day','88K'],['51757','movesbyk','part 2 is even better','1.2M'],['51500','above.the.sea','take me back','640K'],['44007','sliceclub','wait for the pull','931K'],['4157','nightsky','sound on','2.1M'],['5111','sugarstudio','make a wish','77K'],['1479','biscuit.daily','POV: you said “walk”','1.8M'],['50433','neon.room','who else is still up','356K'],['10434','freshcut','so satisfying','504K'],['63','redline','one day','219K'],['1191','goldenhour','no filter','690K'],['4188','frontrow','I was there','1.4M'],['1168','bloom','colour of the week','45K'],['4447','2am.city','somewhere at 2 a.m.','810K'],['10429','citrus','oddly calming','98K'],['1545','those.eyes','look closer','2.4M'],['830','bpm','wait for the drop','377K'],['5107','sugarstudio','just one slice','1.1M'],['677','powderpaint','in slow motion','602K'],['4067','citylights','30 seconds of peace','143K'],['372','bigbite','rate this out of 10','720K'],['51283','movesbyk','part 47','3.3M'],['4035','northbound','it moved!!','905K'],['1548','goodboys','his name is Oreo','1.6M'],['50800','citrus','you can smell this','64K'],['4127','bpm','the crowd was wild','288K'],['2168','goldenhour','last day of summer','512K'],['371','glossed','the shade though','427K'],['4103','juniper.the.cat','if I fits','2.7M'],['10419','freshcut','market haul','39K'],['41108','sweet.tooth','watch till the end','866K'],['1778','those.eyes','5 more minutes','1.9M'],['4064','nightsky','happy new year','154K'],['10428','freshcut','day 12 of juice','58K'],['44001','sliceclub','last piece, who wants it','333K']];
const heart=(c='#fff')=>`<svg viewBox="0 0 24 24" style="position:static;width:2.9em;height:2.9em"><path d="M12 21C5 15.5 2 12 2 8a5 5 0 0 1 10-1.6A5 5 0 0 1 22 8c0 4-3 7.500-10 13z" fill="${c}"/></svg>`;
function reel(p,k,w,css='',like=0){const [id,who,cap,n]=REEL[((k%36)+36)%36],h=w*16/9;const d=el(p,`<canvas width="576" height="1024" style="position:absolute;left:0;top:0;width:100%;height:100%"></canvas><div style="position:absolute;inset:0;background:linear-gradient(180deg,rgba(0,0,0,.16),transparent 18%,transparent 62%,rgba(0,0,0,.62))"></div>
<div style="position:absolute;right:1em;bottom:9em;display:flex;flex-direction:column;align-items:center;gap:1.5em;filter:drop-shadow(0 .1em .4em rgba(0,0,0,.45))"><div style="text-align:center">${heart(like?'#FF2D5F':'#fff')}<div style="font:700 1.15em Figtree;margin-top:-.1em">${n}</div></div><svg viewBox="0 0 24 24" style="position:static;width:2.7em;height:2.7em"><path d="M12 3C6.500 3 2 6.700 2 11.300c0 2.500 1.300 4.700 3.400 6.200L4.800 21.500l4.400-2.200c.9.200 1.800.3 2.800.3 5.500 0 10-3.700 10-8.300S17.500 3 12 3z" fill="#fff"/></svg><svg viewBox="0 0 24 24" style="position:static;width:2.7em;height:2.7em"><path d="M13.500 4v4.300C6.500 9 3 13.500 2 20c3-4 6.500-5.600 11.500-5.600V19L22 11.500z" fill="#fff"/></svg></div>
<div style="position:absolute;left:1.3em;bottom:1.700em;text-shadow:0 .1em .5em rgba(0,0,0,.5)"><div style="display:flex;align-items:center;gap:.7em"><div style="width:2.500em;height:2.500em;border-radius:50%;background:linear-gradient(135deg,${SUB[(k*7%20+20)%20][2]},${SUB[(k*7%20+26)%20][2]});border:.16em solid #fff"></div><b style="font:700 1.4em Figtree">${who}</b></div><div style="font:500 1.35em Figtree;margin-top:.5em">${cap}</div></div>`,`position:absolute;width:${w}px;height:${h}px;border-radius:${w*.085}px;overflow:hidden;font-size:${w/30}px;color:#fff;background:#111;${css}`);
 d._=[d.firstChild.getContext('2d'),id,-1,(k*37%150+150)%150];return d}
const play=(d,t)=>{const [g,id,last,o]=d._;let n=(Math.floor(t*30)+o)%298;if(n>149)n=298-n;if(n===last)return;d._[2]=n;return rframe(id,n).then(i=>g.drawImage(i,0,0,576,1024))};
const rc=new Map();async function rframe(id,n){const u=`r/${id}/${String(n+1).padStart(3,'0')}.jpg`;if(rc.has(u))return rc.get(u);const i=new Image();i.src=u;await i.decode();rc.set(u,i);if(rc.size>150)rc.delete(rc.keys().next().value);return i}
{const TW=300,TH=TW*16/9,G=24,H0=TH+G,S0=.9756,Z0=PHH*S0/TH,RW=PHH*9/16,CR=(RW-PHW)/2,SWAP=2.98;s1.style.isolation='isolate';
 // ── the phone: a line of light that turns and is a phone, wakes for a notice, is opened, is swiped. after SWAP its films go on outside the glass
 const SW=[2,2.5,2.75],UP=1.5,imgs={};for(const n of['lock','note','nav','bar','time','r0','r1','r2','r3']){const i=new Image();i.src=`a/ph/${n}.png`;imgs[n]=i;el(s1,'','display:none').appendChild(i)}
 const cv=PH3.cv;s1.appendChild(cv);cv.style.zIndex=1;
 const fno=(k,t)=>{let n=(Math.floor(t*30)+(k*37%150+150)%150)%298;return n>149?298-n:n},feed=t=>{let p=0;for(const [i,a] of SW.entries())p=lerp(p,i+1,E.out(part(t,a,Math.min(a+.42,SW[i+1]||SWAP))));return p};
 const kick=t=>[UP,...SW].reduce((s,a)=>s+Math.sin(Math.PI*part(t,a-.03,a+.24))**2,0);
 const yaw=bend([0,-90],[.10,-89.6],[.46,-60],[.80,-17],[1.10,1],[1.55,6.5],[2.3,-2.5],[2.95,0]),lean=bend([0,0],[.5,5],[1.1,3],[1.9,1],[2.95,0]),far=bend([0,2.5],[.16,2.3],[.55,1.22],[1.05,.985],[1.6,.965],[2.95,S0]),roll=bend([0,-7],[.5,-2.5],[1.05,0],[2.95,0]);
 const zoom=t=>Math.exp(smooth([2.9,Math.log(Z0)],[3.05,Math.log(Z0)],[3.45,Math.log(1.28)],[4.2,Math.log(.86)],[5.3,Math.log(.74)],[5.95,Math.log(.72)],[7.4,Math.log(.69)],[7.55,Math.log(.68)],[8.3,Math.log(.405)],[8.6,Math.log(.40)],[11,Math.log(.395)])(t));
 const pose=t=>{const d=1-E.sine(part(t,3.06,3.4));return{roll:roll(t),yaw:yaw(t),pitch:lean(t)+3.4*kick(t),s:t<3?far(t):S0*zoom(t)/Z0,on:t<SWAP?E.o3(part(t,.66,.84)):0,wet:1.15,
  lamps:[[-112,0,lerp(38,5,E.io(part(t,.14,.46))),lerp(.5,17,E.io(part(t,-.07,.34))),lerp(.02,.05,part(t,0,.4)),lerp(7,3.3,part(t,.2,.45))*d,[1,.99,.97]],[50,3,19,15,.07,1.5*d*part(t,.13,.28),[1,.98,.95]],[113,0,8,17,.05,2.9*part(t,.5,.95)*d,[.97,.985,1]],[180,66,180,13,.16,.5*d,[1,1,1]]]}};
 const look=async t=>{const x=PH3.x,p=feed(t),u=E.out(part(t,UP,UP+.46)),n=Math.floor(p);x.save();x.scale(2,2);x.imageSmoothingQuality='high';x.fillStyle='#000';x.fillRect(0,0,440,956);
  if(u>0)for(const i of[n,n+1]){if(i>3||i<p-1||i>=p+1)continue;const y=(i-p)*956;x.drawImage(await rframe(REEL[i][0],fno(i,t)),-CR,y,RW,956);x.drawImage(imgs['r'+i],0,y,440,956)}
  if(u>0){x.drawImage(imgs.nav,0,0,440,956);x.drawImage(imgs.bar,0,0,440,956);x.drawImage(imgs.time,0,0,440,956)}
  if(u<1){const y=-956*u;x.fillRect(0,y,440,956);x.drawImage(imgs.lock,0,y,440,956);const a=part(t,.86,1.0),e=E.back(part(t,.86,1.16));x.globalAlpha=a;x.translate(220,724+y+26*(1-e));x.scale(.9+.1*e,.9+.1*e);x.drawImage(imgs.note,-220,-724,440,956)}
  x.restore();PH3.glass()};
 window.PHONE=async(t,k,n,M,shut)=>{const on=t<3.42;cv.style.display=on?'block':'none';if(!on)return;if(t>.6&&t<SWAP)await look(t);PH3.draw(t,k,n,M,shut,pose)};
 // the signs of the glass, for the moment the films leave it
 const bars=el(s1,['nav','bar'].map(n=>`<img src="a/ph/${n}.png" style="position:absolute;left:0;top:0;width:440px;height:956px">`).join(''),`position:absolute;left:0;top:0;width:440px;height:956px;border-radius:62px;overflow:hidden;transform-origin:0 0;transform:translate(${960-220*S0}px,${540-478*S0}px) scale(${S0});z-index:3`);tick(0,3.4,t=>show(bars,t<SWAP?0:1-part(t,3.0,3.12)));

 // ── the wall: thirteen drums of short films, spinning as in a slot machine. the middle one is the film that was on the phone
 const COL=[[24,31,13,17,11,34],[20,8,6,4,3,5],[28,21,27,25,14,19],[9,33,12,22,23,1],[2,35,10,18,15,7],[13,30,24,17,34,31],[3,5,4,8,6,0],[26,19,11,25,21,28],[1,27,22,33,12,23],[9,35,20,7,14,2],[18,13,10,34,31,17],[4,3,30,8,5,24],[21,11,15,6,26,19]],RUN=[11,-12,9,-13,10,-14,11,-13,9,-12,8,-11,10],wall=el(s1,'','position:absolute;left:960px;top:540px;width:0;height:0;z-index:2'),all=COL.flatMap((q,j)=>q.map((k,i)=>({x:j-6,i,k,r:reel(wall,k,TW,'left:0;top:0;transform-origin:0 0;will-change:transform',j===6?i===1||k===0:(j+i)%4===0)})));
 const fit=(r,c)=>{const e=c*CR/(RW/30),[,,a,b]=r.children;a.style.right=1+e+'em';a.style.bottom=9+2.6*c+'em';b.style.left=1.3+e+'em';b.style.bottom=1.7+4.4*c+'em'};
 const stop=x=>5.86-.105*Math.abs(x);
 // how many films have gone by on a drum: it gathers speed, is stopped dead and gives a little
 const ran=(x,t)=>{const a=x?3.2:3.5,b=stop(x),S=RUN[x+6],g=Math.sign(S),z=x?0:2;if(!x&&t<a)return E.out(part(t,3,3.3))+E.out(part(t,3.25,3.6));const u=part(t,a,b),q=t-b;return z+(S-z)*u**2.1+(!x&&t<3.6?E.out(part(t,3.25,3.6))-1:0)+(q>0?g*.085*Math.exp(-13*q)*Math.sin(25*q):0)};
 const ry=bend([3.2,0],[4.25,-27],[5.0,-19],[5.9,0]),rx=bend([3.2,0],[4.2,7],[5.0,5],[5.9,0]),rz=bend([3.2,0],[4.3,-5],[5.9,0]),round=t=>E.io(part(t,3.1,3.8))*(1-E.io(part(t,7.5,8.25))),yc=t=>80*E.io(part(t,7.5,8.3));
 // at the question the films turn away one by one, a few at first, then all together; one is left
 const rr=rnd(21);for(const o of all)o.q=rr();const vis=all.filter(o=>{const q=((o.i-RUN[o.x+6])%6+9)%6-3;o.end=q;return Math.abs(q)<1.5&&!(o.x===0&&q===0)}).sort((a,b)=>a.q-b.q);vis.forEach((o,i)=>o.off=8.42+.72*((i+.5)/vis.length)**.55);window.OFFS=vis.map(o=>+o.off.toFixed(3)).sort();window.STOPS=[6,5,4,3,2,1,0].map(stop);const CAT=all.find(o=>o.x===0&&o.end===0);
 tick(0,10.98,t=>show(wall,t>=SWAP?1:0));
 tick(SWAP-.01,10.98,async t=>{const z=zoom(t),c=round(t),w=[],P=2200,RY=ry(t),RX=rx(t),K=Math.PI/180,sy=Math.sin(RY*K),grow=E.io(part(t,8.98,9.32));tr(wall,`translateY(${yc(t)}px) scale(${z}) rotate(${rz(t)}deg)`);
  for(const o of all){const {x,r,i}=o,ax=Math.abs(x),sp=x?E.out(part(t,3.22+.05*ax,4.15+.05*ax)):1,q=(((i-ran(x,t))%6)+9)%6-3,th=30*c,a=-q*th,R=c>.002?H0/(th*K):0,cat=o===CAT;
   const y=R?R*Math.sin(q*th*K):q*H0,zz=(R?R*(Math.cos(q*th*K)-1):0)-120*ax*(1-sp),X=x*(TW+G)*sp,depth=-X*sy,sc=P/(P-depth);
   let o1=x?part(t,3.2+.05*ax,3.34+.05*ax):q===0||Math.abs(q)<.5?1:part(t,3,3.1);o1*=Math.pow(Math.max(0,Math.cos(Math.min(90,Math.abs(q*th))*K)),.9)*cl(1+depth/2300,.22,1);if(c<1&&t>7)o1*=1-part(Math.abs(q),1.2,1.7)*(1-c);
   const f=cat?0:E.in(part(t,o.off||99,(o.off||99)+.2)),turn=cat?90*E.in(part(t,10.72,10.9)):90*f*(x<0?-1:1);
   const on=o1>.01&&f<1&&turn<90&&Math.abs(q*th)<82&&Math.abs(X*z*sc)<1130+TW*z*sc&&Math.abs(y*z)<640+TH*z;r.style.display=on?'block':'none';if(!on)continue;
   r.style.zIndex=cat&&t>8.9?40:20-ax;show(r,o1);const g=cat?1+.98*grow+.06*part(t,9.3,10.7):1;
   tr(r,`perspective(${P}px) rotateX(${RX}deg) rotateY(${RY}deg) translate3d(${X}px,${y}px,${zz}px) rotateX(${a}deg) rotateY(${turn}deg) scale(${g}) translate(${-TW/2}px,${-TH/2}px)`);r.style.filter=f>0||cat&&turn>0?`brightness(${1+.5*(cat?turn/90:f)})`:'';w.push(play(r,t));
   if(!x&&t<4.2){const k=1-E.io(part(t,3.0,3.5));fit(r,k);r.style.clipPath=k>0?`inset(0 ${CR*TW/RW*k}px round ${lerp(TW*.085,62*TW/RW,k)}px)`:'none'}}await Promise.all(w)});
 const l=H(s1,'You opened',0,470,112,'left:auto;right:1258px;z-index:4'),r=H(s1,'your phone.',1258,470,112,'z-index:4');inn(l,.95,{s:.09});inn(r,1.2,{s:.09});tl.to([l,r],{opacity:0,duration:.16},2.98);
 // ── the hour: the little clock of the phone comes out of it and runs
 const shd=el(s1,'','position:absolute;inset:0;z-index:30;background:radial-gradient(760px 330px at 960px 540px,rgba(0,0,0,.84),rgba(0,0,0,.55) 48%,rgba(0,0,0,0) 100%)');tick(0,8.2,t=>show(shd,part(t,3.12,3.5)*(1-part(t,7.5,7.9))));
 const low=el(s1,'','position:absolute;inset:0;z-index:30;background:#000');tick(0,8.4,t=>show(low,.58*E.sine(part(t,5.95,6.4))*(1-E.sine(part(t,7.45,8.0)))));
 const box='left:0;width:1920px;text-align:center;top:385px;font-size:270px;font-variant-numeric:tabular-nums;color:#fff;z-index:31;text-shadow:0 .02em .11em rgba(0,0,0,.34);',ck=el(s1,'9:04',box+'letter-spacing:.012em','h'),ca=el(s1,'9:04',box+'font-family:Figtree;letter-spacing:-.01em;line-height:1.04','h');
 tick(0,8,t=>{const m=Math.round(60*Math.pow(part(t,4,5.85),1.25)),h=9+Math.floor((4+m)/60),mm=(4+m)%60;ck.textContent=`${h}:${String(mm).padStart(2,'0')}`;
  const e=E.glide(part(t,3.0,3.66)),s=Math.exp(lerp(Math.log(17.5*S0/270),0,e))*(1+.1*part(t,4,6)),X=lerp(-142*S0,0,e),Y=lerp(-446*S0,0,e),m2=`translate(${X}px,${Y}px) scale(${s})`,v=t>=SWAP&&t<6?1:0,f=part(e,.04,.22);tr(ck,m2);tr(ca,m2);show(ck,v*f);show(ca,v*(1-f))});
 const L2=H(s1,'An hour *went* *by.*',null,455,160,'color:#fff;z-index:31');inn(L2,6.05,{s:.08,d:.5});tl.to(L2,{opacity:0,duration:.22},7.5);
 // ── the question that has no answer: of a whole hour, one thing is left
 const Q=H(s1,'Name one thing you learned.',null,82,124,'z-index:31');inn(Q,8.05,{s:.07});tl.to(Q,{opacity:0,y:-24,duration:.24,ease:'power2.in'},10.66);
 const say='There was a cat...',n=say.length-3,at=[...typing(say.slice(0,n),9.3,9.86,12),10.0,10.25,10.5];window.CATK=at;answer(el(s1,'','position:absolute;left:0;top:262px;width:1920px;height:0;z-index:31'),say,at,9.2,10.68,8,10.98)}

/* ═══ 2 · so we built an app: the cat has turned into a line, the line writes ═══ */
const s2=scene(10.9,15.5);
{const b=typed(s2,'So we built an app|that makes you *think.*',null,390,150,11.08,12.3,15.5);b.classList.add('tk');window.THINK=b;
 tick(10.9,15.5,t=>{const k=E.sine(part(t,12.42,12.8));b.style.color=`rgb(${[242,241,236].map((v,i)=>Math.round(lerp(v,[92,91,87][i],k)))})`;show(b,t<11.06?0:1-part(t,13.02,13.24));if(t>12.94)show(b.querySelector('.cu'),0)})}
const LEN={"economics-home-or-office":172,"sport-ancient-2":169,"nature-longest-straw":184,"science-quasi-crystal-icosahedrons":148,"maths-knot-tricolorability":220,"language-boa":127,"technology-induction-magnetic-field":122,"space-graphene-space-elevator":216,"philosophy-zeno-4":523,"cinema-notorious":199,"psychology-e-on-forehead":213,"music-piano-1":339,"weird_facts-covered-ferris-wheel":116,"art-turn-the-ambassadors":201,"pop_culture-spaghetti":124,"human_body-dream-switch":207,"medicine-eclipse-blind-spot":185,"food-shark-fin-soup":223,"history-caesar-cipher-wheel":213,"life-jerks-dont-climb":211,
"economics-4":0,"sport-kanakuri":121,"nature-glass-co2-savings":148,"science-knotted-molecule":172,"maths-stack-the-books":214,"new-crisis":296,"technology-rotor-sail":154,"space-gps-relativity-clocks":210,"philosophy-erase-the-dream":288,"new-cinema":400,"psychology-the-open-door":198,"music-koln":121,"weird_facts-air-holds-you-up":189,"art-daguerre":247,"new-pop":400,"human_body-radiation-breaks-dna":211,"medicine-headline-18-percent":208,"food-cut-the-farmland":183,"history-yamaguchi":125,"life-tail-end":127};
const mapOf=(x,a)=>t=>Math.min(LEN[x[0]],keys(...x[1])(t-a));
// one card a subject, in the order of the colour wheel. the fan has twenty, the ribbon twenty others
const FAN=[['economics-home-or-office',[[0,56],[1.4,69]]],['sport-ancient-2',[[0,84],[1.4,132]]],['nature-longest-straw',[[0,76],[1.4,150]]],['science-quasi-crystal-icosahedrons',[[0,56],[0.5,69],[0.7,84],[1.5,146]]],['maths-knot-tricolorability',[[0,62],[0.5,66],[1.1,86],[1.5,100]]],['language-boa',[[0,8],[0.35,12],[1.2,38]]],['technology-induction-magnetic-field',[[0,62],[0.9,82],[1.3,87]]],['space-graphene-space-elevator',[[0,69],[1.4,148]]],['philosophy-zeno-4',[[0,292],[1.4,402]]],['cinema-notorious',[[0,4],[1.4,42]]],['psychology-e-on-forehead',[[0,64],[0.4,84],[0.75,92],[1.4,132]]],['music-piano-1',[[0,76],[1.4,300]]],['weird_facts-covered-ferris-wheel',[[0,58],[0.6,74],[1.4,100]]],['art-turn-the-ambassadors',[[0,66],[1.4,126]]],['pop_culture-spaghetti',[[0,6],[1.4,38]]],['human_body-dream-switch',[[0,60],[1.4,106]]],['medicine-eclipse-blind-spot',[[0,56],[0.6,66],[1.4,73]]],['food-shark-fin-soup',[[0,58],[1.5,110]]],['history-caesar-cipher-wheel',[[0,66],[1.4,126]]],['life-jerks-dont-climb',[[0,72],[1.4,190]]]];
const RIB=[['economics-4',[[0,0]]],['sport-kanakuri',[[0,4],[.45,14],[1.4,60]]],['nature-glass-co2-savings',[[0,56],[1.4,111]]],['science-knotted-molecule',[[0,46],[1.4,138]]],['maths-stack-the-books',[[0,66],[1.4,118]]],['new-crisis',[[0,112],[.35,120],[1.1,205],[1.45,214]]],['technology-rotor-sail',[[0,60],[1.4,112]]],['space-gps-relativity-clocks',[[0,52],[1.4,150]]],['philosophy-erase-the-dream',[[0,57],[1.4,112]]],['new-cinema',[[0,110],[1.3,280]]],['psychology-the-open-door',[[0,44],[1.4,132]]],['music-koln',[[0,4],[.4,14],[1.35,52]]],['weird_facts-air-holds-you-up',[[0,66],[1.4,150]]],['art-daguerre',[[0,8],[1.35,84]]],['new-pop',[[0,80],[1.3,266]]],['human_body-radiation-breaks-dna',[[0,62],[1.4,158]]],['medicine-headline-18-percent',[[0,50],[0.8,64],[1.4,82]]],['food-cut-the-farmland',[[0,46],[1.4,92]]],['history-yamaguchi',[[0,4],[.4,16],[1.35,74]]],['life-tail-end',[[0,7],[0.3,11],[1.3,40]]]];
/* ═══ 3 · Astute: the app's own mark, a hand of twenty cards, made of the real ones ═══ */
const s3=scene(15.5,21.5),H3_=497;
{const O=el(s3,'','position:absolute;left:960px;top:1215px;width:0;height:0'),W3=300,H3=497,CY=1130-H3/2,PP=2200;
 // the pack is seen from its edge first: twenty thin lines, one a subject. it turns, and it opens
 const cs=FAN.map((x,i)=>small(O,x[0],15.5,21.5,mapOf(x,16.6+i*.09),'left:-150px;top:-1130px;width:300px;height:497px;border-radius:30px;transform-origin:150px 1130px;box-shadow:-14px 0 40px rgba(0,0,0,.45)')),ed=FAN.map((x,i)=>el(O,'',`position:absolute;left:0;top:${-1130}px;height:${H3}px;width:1px;transform-origin:0 50%;background:linear-gradient(180deg,rgba(255,255,255,.0),rgba(255,255,255,.28) 12%,rgba(255,255,255,.0) 60%),${SUB[i][2]}`));
 const fl=el(s3,'','position:absolute;inset:0;background:radial-gradient(760px 430px at 960px 1010px,#000 52%,rgba(0,0,0,0))');
 tick(15.5,21.5,t=>{const e=E.glide(part(t,15.94,17.62)),u=t-15.5,x=E.in(part(t,20.9,21.45)),ph=90*(1-E.io(part(t,15.60,16.04))),sp=Math.sin(ph*Math.PI/180),cp=Math.cos(ph*Math.PI/180),th=lerp(.25,3.6,E.out(part(t,15.5,15.78)))*sp,on=ph>.01;
  cs.forEach((d,i)=>{const a=(i-9.5)*8.6*e+(u-2)*1.1*E.sine(part(t,15.94,17.4))+x*70,z=(i-19)*(on?lerp(.25,3.6,E.out(part(t,15.5,15.78))):0);
   tr(d,on?`translateY(${-CY}px) perspective(${PP}px) rotateY(${ph}deg) translateZ(${z}px) translateY(${CY}px)`:`rotate(${a}deg)`);show(d,ph>89.5?0:1);
   const l=ed[i];if(!on){l.style.display='none';return}l.style.display='block';const zl=150*sp+z*cp,k=PP/(PP-zl),xl=(-150*cp+z*sp-th)*k;tr(l,`translateX(${xl}px) scale(${th*k+.7},${k})`)})});
 const ii=H(s3,'Introducing',null,672,54,'font-family:Figtree;font-weight:500;letter-spacing:-.01em;color:#c9c8c3');inn(ii,16.3);
 const n=el(s3,[...'Astute'].map(c=>`<span class="w" style="margin:0">${c}</span>`).join(''),'left:0;width:1920px;text-align:center;top:715px;font-size:290px;letter-spacing:-.045em;color:#fff','h');tl.fromTo(n.querySelectorAll('.w'),{y:150,opacity:0,filter:'blur(18px)'},{y:0,opacity:1,filter:'blur(0px)',duration:1,ease:'snap',stagger:.06},16.75);
 tl.to([...ws(ii),...n.querySelectorAll('.w')],{opacity:0,y:-40,duration:.3,ease:'power2.in',stagger:.01},21.0)}

{const LN=scene(10.8,15.72,'none');LN.style.zIndex=5;const ln=el(LN,'','position:absolute;left:0;top:0;width:100px;height:100px;border-radius:0;background:#fff;transform-origin:50% 50%'),at=()=>{const r=THINK.querySelector('.cu').getBoundingClientRect();return[r.left+r.width/2,r.top+r.height/2,r.height,r.width]};
 tick(10.8,15.72,t=>{let p,o=1;const cat=[960,620,428,6],deck=[960,1215-1130+H3_/2,H3_*2200/2050,6];
  if(t<11.08){const e=E.glide(part(t,10.92,11.08)),q=at();p=cat.map((v,i)=>lerp(v,q[i],e));o=part(t,10.86,10.9)}else if(t<12.95){o=0;p=cat}else{const q=at(),e=E.glide(part(t,12.98,13.42));p=q.map((v,i)=>lerp(v,deck[i],e));o=1-part(t,15.5,15.62)}
  show(ln,o);tr(ln,`translate(${p[0]-50}px,${p[1]-50}px) scale(${p[3]/100},${p[2]/100})`)})}

// the same scenes at another time: every clock in them moves by d seconds
const moved=d=>[(a,b,f)=>tick(a+d,b+d,t=>f(t-d)),(a,b,bg)=>scene(a+d,b+d,bg),(e,t,o)=>inn(e,t+d,o),(e,t,o)=>out(e,t+d,o),{to:(e,v,p)=>tl.to(e,v,p+d),fromTo:(e,a,b,p)=>tl.fromTo(e,a,b,p+d),set:(e,v)=>tl.set(e,v)},(p,id,a,b,m,...r)=>clip(p,id,a+d,b+d,t=>m(t-d),...r),(p,id,a,b,m,...r)=>small(p,id,a+d,b+d,t=>m(t-d),...r)];
((tick,scene,inn,out,tl,clip,small)=>{
/* ═══ 7 · twenty subjects, one long ribbon ═══ */
const s7=scene(38,46);
{const O=el(s7,'','position:absolute;inset:0;perspective:1500px;overflow:hidden'),g=el(O,'','position:absolute;left:960px;top:412px;width:0;height:0;transform-style:preserve-3d');
 const U=t=>lerp(-1.1,18.9,.5*part(t,38,46)+.5*gsap.parseEase('sine.inOut')(part(t,38,46)));const at=i=>{let a=38,b=46;for(let k=0;k<30;k++){const m=(a+b)/2;U(m)<i?a=m:b=m}return a};
 const cs=RIB.map((x,i)=>{const a=at(i);return clip(g,x[0],a-1.2,a+1.2,mapOf([x[0],x[1]],a-.75),'left:-214px;top:-354px;width:428px;height:708px;border-radius:44px;backface-visibility:hidden')});
 tick(38,46,t=>{const u=U(t),e=E.out(part(t,38,38.8));cs.forEach((d,i)=>{const q=i-u;if(Math.abs(q)>3.2){d.style.display='none';return}d.style.display='block';tr(d,`translateZ(${1500+lerp(-500,0,e)}px) rotateY(${-q*17.7}deg) translateZ(-1500px) scale(.98)`)});show(O,e)});
 const q1=H(s7,'*Five* cards a day.',null,872,130);inn(q1,38.5,{s:.07});tl.to(q1,{opacity:0,y:-30,duration:.22},41.9);const q2=H(s7,'New ones *tomorrow.*',null,872,130);inn(q2,42.15,{s:.07});tl.to(q2,{opacity:0,y:-30,duration:.22},45.4)}

})(...moved(-16.5));
((tick,scene,inn,out,tl,clip,small)=>{
/* ═══ 8 · the ribbon doubles, and the words stand between the two. then the two part ═══ */
const s8=scene(46,52);
{const O=el(s8,'','position:absolute;inset:0;overflow:hidden;z-index:3')   /* a curtain: the phone is behind it */,g=el(O,'','position:absolute;left:960px;top:540px;width:0;height:0');
 const W=196,HH=325,AN=6.1,R=2000,row=[[],[]];
 const DB=/*WALL*/[["w00", null], ["w01", null], ["w02", null], ["w03", null], ["w04", null], ["w05", null], ["w06", null], ["w07", null], ["w08", null], ["w09", null], ["w10", null], ["w11", null], ["w12", "#00E093"], ["w13", null], ["w14", null], ["w15", null], ["w16", null], ["w17", null], ["w18", null], ["w19", null], ["w20", null], ["w21", null], ["w22", null], ["w23", null], ["w24", null], ["w25", null], ["w26", null], ["w27", null], ["w28", null], ["w29", null], ["w30", null], ["w31", null], ["w32", null], ["w33", null], ["w34", null], ["w35", null], ["w36", null], ["w37", null], ["w38", null], ["w39", null], ["w40", null], ["w41", null], ["w42", null], ["w43", null], ["w44", null], ["w45", null], ["w46", null], ["w47", null], ["w48", null], ["w49", null], ["w50", null], ["w51", null], ["w52", null], ["w53", null], ["w54", null], ["w55", null], ["w56", null], ["w57", null], ["w58", null], ["w59", null], ["w60", null], ["w61", null], ["w62", null], ["w63", null], ["w64", null], ["w65", null], ["w66", null], ["w67", null], ["w68", null], ["w69", null], ["w70", null], ["w71", null], ["w72", null], ["w73", null], ["w74", null], ["w75", null]]/*END*/;DB.forEach(([f,c],i)=>row[i%2].push(el(g,`<img src="a/xd/${f}.jpg" style="display:block;width:${W}px;height:${HH}px">${c?`<u style="position:absolute;inset:0;border:5px solid ${c};border-radius:22px"></u>`:''}`,`position:absolute;left:${-W/2}px;top:${-HH/2}px;border-radius:22px;overflow:hidden;backface-visibility:hidden`)));
 const T=f=>f<27.5?46+(f-24.5)/.75:50+(f-27.5);   // the film's second f on this scene's own clock
 tick(46,52,t=>{const e=E.out(part(t,46,46.9)),u=t-46,go=E.in(part(t,T(27.58),T(28.24))),lo=25-u*2.1-(1-e)*6,hi=9+u*2.1+(1-e)*6;DB.forEach((_,n)=>{const k=n%2,d=row[k][n>>1],s=k?1:-1,q=(n>>1)-(k?lo:hi);
   if(Math.abs(q)>8.8||go>=1){d.style.display='none';return}d.style.display='block';show(d,1-part(go,.55,1));
   tr(d,`perspective(2000px) translateY(${s*(352+(1-e)*420+go*560)}px) translateZ(${R}px) rotateY(${-q*AN}deg) translateZ(${-R}px)`)})});
 const a=H(s8,'Twenty subjects.|*One* sharp mind.',null,398,136);inn(a,46.75,{s:.12});tl.to(ws(a),{opacity:0,y:-26,duration:.2,ease:'power2.in',stagger:.02},T(27.24))}
})(...moved(-16.5));

/* ═══ the stage in depth: real cards standing on black glass, seen through a lens ═══
   Every frame is the sum of many looks at the scene, each from a slightly different point of the
   lens and of the shutter: that is where the soft background, the motion trail and the clean
   edges come from. Nothing here depends on the clock: the same second always gives the same picture. */
const GL=(()=>{
 const Q=window.devicePixelRatio||1,W=Math.round(1920*Q),HH=Math.round(1080*Q);
 const cv=document.createElement('canvas');cv.width=W;cv.height=HH;cv.style.cssText='position:absolute;left:0;top:0;width:1920px;height:1080px;display:none';film.appendChild(cv);
 const g=cv.getContext('webgl2',{antialias:false,alpha:false,preserveDrawingBuffer:true});
 g.getExtension('EXT_color_buffer_float');g.getExtension('EXT_float_blend');g.getExtension('OES_texture_float_linear');const AN=g.getExtension('EXT_texture_filter_anisotropic');
 const sh=(k,s)=>{const o=g.createShader(k);g.shaderSource(o,'#version 300 es\nprecision highp float;precision highp int;precision highp sampler2DArray;\n'+s);g.compileShader(o);if(!g.getShaderParameter(o,g.COMPILE_STATUS))throw new Error(g.getShaderInfoLog(o)+s.split('\n').map((l,i)=>i+3+' '+l).join('\n'));return o};
 const prog=(v,f)=>{const p=g.createProgram();g.attachShader(p,sh(g.VERTEX_SHADER,v));g.attachShader(p,sh(g.FRAGMENT_SHADER,f));g.linkProgram(p);if(!g.getProgramParameter(p,g.LINK_STATUS))throw new Error(g.getProgramInfoLog(p));const u={},n=g.getProgramParameter(p,g.ACTIVE_UNIFORMS);for(let i=0;i<n;i++){const a=g.getActiveUniform(p,i),m=a.name.replace('[0]','');u[m]=g.getUniformLocation(p,a.name)}return{p,u}};
 const CAM=`uniform vec3 eye,ri,up,fw;uniform vec4 pr;uniform vec2 dz;uniform float mir;
vec4 look(vec3 w){vec3 v=w-eye;v=vec3(dot(v,ri),dot(v,up),dot(v,fw));return vec4(v.x*pr.x+v.z*pr.z,v.y*pr.y+v.z*pr.w,v.z*dz.x+dz.y,v.z);}`;
 // a card turned by its fall (pitch, about its far bottom edge) and by its heading (yaw)
 const POSE=`vec3 pose(vec3 p,float th,float pitch,float yaw,bool dir){float s=sin(pitch),c=cos(pitch);if(!dir)p.z+=th*.5;p=vec3(p.x,p.y*c+p.z*s,p.z*c-p.y*s);if(!dir)p.z-=th*.5;s=sin(yaw);c=cos(yaw);return vec3(p.x*c+p.z*s,p.y,p.z*c-p.x*s);}`;
 const LIGHT=`uniform vec3 eyeR;uniform vec4 spot;uniform vec4 fog;uniform float mirF,expo,glo;
float bell(float x){x=max(0.,1.-x*x*.25);x*=x;return x*x;}
vec3 lit(vec3 b,vec3 N,vec3 P,float gloss){vec3 E=eyeR-P;float d=length(E);vec3 V=E/d;float nv=dot(N,V);N*=sign(nv);nv=abs(nv);float nl=N.x*-.315+N.y*.81+N.z*.495;
 vec3 c=b*(.50+.52*smoothstep(-.25,.95,nl));
 vec3 R=2.*nv*N-V;float q=inversesqrt(R.y*R.y+R.z*R.z+1e-5);
 // two long lamps overhead: how far the mirrored ray passes from each
 float a1=(R.z*.9687-R.y*.2482)*q,a2=(R.z*.8870+R.y*.4618)*q,s1=step(0.,R.y);
 float box=s1*(bell(a1/.17)*smoothstep(.95,.15,abs(R.x+.12))+.35*bell(a2/.10)*smoothstep(.8,.1,abs(R.x-.3)));
 float m=1.-nv,F=.05+.95*m*m*m*m*m;c+=box*gloss*glo*(.30+F)*vec3(1.,.985,.95);
 float k=max(0.,d-fog.x)*fog.y;k=1./(1.+k+.5*k*k+.1667*k*k*k);c*=k;
 c*=mix(1.,smoothstep(spot.w,spot.z,length(P.xz-spot.xy)),step(.001,spot.w));
 return c*expo;}
vec3 floorFade(vec3 c,vec3 P){vec3 V=normalize(eyeR-P);float m=1.-abs(V.y),y=max(0.,1.-P.y*.62);return c*mirF*(.16+.60*m*m)*y*y*y;}`;
 const SLAB=prog(`layout(location=0)in vec4 aC;layout(location=1)in vec2 aZ;layout(location=2)in vec4 i0;layout(location=3)in vec4 i1;layout(location=4)in vec4 i2;layout(location=5)in vec4 i3;
${CAM}${POSE}uniform vec2 rj;uniform vec4 amk;uniform float asn;out vec3 vP,vN,vT;out vec3 vU;out vec2 vM;flat out float vL,vV,vF,vS;
void main(){float w=i1.y,h=i1.z,th=i1.w,rc;vS=smoothstep(.62,.99,w/h);rc=mix(.062,.23,vS)*h;vec2 q=aC.xy*(vec2(w,h)*.5-rc)+aC.zw*rc;bool F=aZ.y<.5,B=aZ.y>.5&&aZ.y<1.5;
 vec3 p=vec3(q.x,q.y+h*.5,aZ.x*th),n=F?vec3(0,0,1):B?vec3(0,0,-1):vec3(aC.zw,0.);
 if(i3.w!=0.){float s=sin(i3.w),c=cos(i3.w);p.y-=h*.5;p=vec3(p.x*c-p.y*s,p.x*s+p.y*c,p.z);p.y+=h*.5;n=vec3(n.x*c-n.y*s,n.x*s+n.y*c,n.z);}
 vP=pose(p,th,i1.x,i0.w,false)+i0.xyz;vN=pose(n,th,i1.x,i0.w,true);vU=vec3(B?.5-q.x/w:q.x/w+.5,.5-q.y/h,aZ.y);vL=F?i2.x:B?i2.y:-1.;vV=i2.z;vF=smoothstep(.45,1.0,i1.x);vT=i3.rgb*i2.w;vM=vec2((i0.x+q.x-amk.x)*amk.z+.5,(i0.z-(q.y+h*.5)*asn-amk.y)*amk.w+.5);
 vec3 w3=vP;if(mir>.5){w3.y=-w3.y;w3.xz+=rj*vP.y;}gl_Position=look(w3);}`,
`${LIGHT}in vec3 vP,vN,vT,vU;in vec2 vM;flat in float vL,vV,vF,vS;uniform sampler2DArray fa;uniform sampler2D amt;uniform float mir,bias,aon,ink,prt;out vec4 o;
void main(){if(vP.y<-.002)discard;if(prt>.5){if(abs(vU.z-1.)>.5)discard;o=vec4(0.,0.,0.,1.);return;}vec3 b;vec2 u=vU.xy;float dim=max(vT.r,max(vT.g,vT.b));
 if(vL<-.5)b=vU.z>1.5?mix(mix(vT,vec3(dim),.55)*.8,vec3(.045,.045,.05)*dim,vS):vT;else b=texture(fa,vec3(u,vL),bias).rgb*dim;
 if(aon>.0&&vM.x>0.&&vM.y>0.&&vM.x<1.&&vM.y<1.){float k=texture(amt,vM).a*aon*vF;b=mix(b*(1.-ink),vec3(.90,.875,.82),k);}else b*=1.-ink;
 // the shade of the card that leans on this one
 float y=1.-u.y;if(vU.z<.5&&vV>0.)b*=1.-.72*(1.-smoothstep(vV-.01,vV+.30,y));
 vec3 c=lit(b,normalize(vN),vP,1.);if(mir>.5)c=floorFade(c,vP);o=vec4(c,1.);}`);
 // letters cut out of a thick sheet: many thin copies, one behind the other
 const CUT=prog(`layout(location=0)in vec2 aC;${CAM}${POSE}uniform vec4 c0,c1;uniform vec2 c2;uniform float nsh;uniform vec2 rj;out vec3 vP,vN;out vec2 vU;flat out float vK;
void main(){float k=float(gl_InstanceID)/max(1.,nsh-1.);vec3 p=vec3((aC.x-.5)*c1.y,(aC.y-c2.y)*c1.z,(.5-k)*c1.w);{float s=sin(c2.x),c=cos(c2.x);p.xy=vec2(p.x*c-p.y*s,p.x*s+p.y*c);}vP=pose(p,c1.w,c1.x,c0.w,false)+c0.xyz;vN=pose(vec3(0,0,1),c1.w,c1.x,c0.w,true);vU=vec2(aC.x,1.-aC.y);vK=k;vec3 w=vP;if(mir>.5){w.y=-w.y;w.xz+=rj*vP.y;}gl_Position=look(w);}`,
`${LIGHT}in vec3 vP,vN;in vec2 vU;flat in float vK;uniform sampler2D tx;uniform float mir,dim;uniform vec3 tint;out vec4 o;
void main(){if(vP.y<-.0005)discard;vec4 t=texture(tx,vU);if(t.a<.5)discard;vec3 b=vK<.001?t.rgb/max(t.a,.01)*tint:tint*mix(.40,.045,sqrt(vK));vec3 c=lit(b*dim,normalize(vN),vP,vK<.001?.8:.0);if(mir>.5)c=floorFade(c,vP);o=vec4(c,1.);}`);
 const QUAD=`layout(location=0)in vec2 aC;out vec2 u;void main(){u=aC;gl_Position=vec4(aC*2.-1.,0.,1.);}`;
 const COPY=prog(QUAD,`in vec2 u;uniform sampler2D tx;uniform float k;out vec4 o;void main(){o=vec4(texture(tx,u).rgb*k,1.);}`);
 const SHOW=prog(QUAD,`in vec2 u;uniform sampler2D tx;uniform float vig,dust,gain;out vec4 o;
void main(){vec3 c=texture(tx,u).rgb*gain;vec3 c1=mix(c,.82+.18*(1.-exp(-(c-.82)/.18)),step(.82,c));float L=max(c.r,max(c.g,c.b));c*=L>1e-5?(1.-exp(-L))/L:1.;c=mix(c,vec3(max(c.r,max(c.g,c.b))),.18*smoothstep(1.2,5.,L));c=mix(c1,c,dust);
 vec2 q=u-.5;c*=1.-vig*smoothstep(.12,.62,dot(q,q)*1.5);c=max(c,0.);c=mix(c*12.92,1.055*pow(c,vec3(1./2.4))-.055,step(.0031308,c));o=vec4(c,1.);}`);
 // meshes
 const buf=(d,t=g.STATIC_DRAW)=>{const b=g.createBuffer();g.bindBuffer(g.ARRAY_BUFFER,b);g.bufferData(g.ARRAY_BUFFER,d,t);return b};
 function slabMesh(n){const v=[],ix=[],P=[];[[1,1],[-1,1],[-1,-1],[1,-1]].forEach(([x,y],k)=>{for(let j=0;j<=n;j++){const a=(k+j/n)*Math.PI/2;P.push([x,y,Math.cos(a),Math.sin(a)])}});const m=P.length;
  P.forEach(p=>v.push(...p,.5,0));P.forEach(p=>v.push(...p,-.5,1));P.forEach(p=>v.push(...p,.5,2));P.forEach(p=>v.push(...p,-.5,2));
  for(let i=1;i<m-1;i++){ix.push(0,i,i+1);ix.push(m,m+i+1,m+i)}for(let i=0;i<m;i++){const j=(i+1)%m;ix.push(2*m+i,3*m+i,2*m+j,2*m+j,3*m+i,3*m+j)}return{v:new Float32Array(v),ix:new Uint16Array(ix)}}
 const IMAX=5200,TR=[0,1,2,3,4,5,6,7].map(i=>({a:new Float32Array((i>1?8:i?700:IMAX)*16),n:0,b:null}));for(const t of TR)t.b=buf(t.a.byteLength,g.DYNAMIC_DRAW);
 const mkSlab=(n,ib)=>{const M=slabMesh(n),va=g.createVertexArray();g.bindVertexArray(va);buf(M.v);g.enableVertexAttribArray(0);g.vertexAttribPointer(0,4,g.FLOAT,false,24,0);g.enableVertexAttribArray(1);g.vertexAttribPointer(1,2,g.FLOAT,false,24,16);
  g.bindBuffer(g.ARRAY_BUFFER,ib);for(let i=0;i<4;i++){g.enableVertexAttribArray(2+i);g.vertexAttribPointer(2+i,4,g.FLOAT,false,64,i*16);g.vertexAttribDivisor(2+i,1)}const e=g.createBuffer();g.bindBuffer(g.ELEMENT_ARRAY_BUFFER,e);g.bufferData(g.ELEMENT_ARRAY_BUFFER,M.ix,g.STATIC_DRAW);g.bindVertexArray(null);return{va,n:M.ix.length}};
 for(const t of TR){t.m6=mkSlab(12,t.b);t.m2=mkSlab(2,t.b)}
 const qv=g.createVertexArray();g.bindVertexArray(qv);buf(new Float32Array([0,0,1,0,0,1,1,1]));g.enableVertexAttribArray(0);g.vertexAttribPointer(0,2,g.FLOAT,false,0,0);g.bindVertexArray(null);
 // targets
 const target=dep=>{const t=g.createTexture();g.bindTexture(g.TEXTURE_2D,t);g.texStorage2D(g.TEXTURE_2D,1,g.RGBA16F,W,HH);for(const k of[g.TEXTURE_MIN_FILTER,g.TEXTURE_MAG_FILTER])g.texParameteri(g.TEXTURE_2D,k,g.NEAREST);const f=g.createFramebuffer();g.bindFramebuffer(g.FRAMEBUFFER,f);g.framebufferTexture2D(g.FRAMEBUFFER,g.COLOR_ATTACHMENT0,g.TEXTURE_2D,t,0);if(dep){const r=g.createRenderbuffer();g.bindRenderbuffer(g.RENDERBUFFER,r);g.renderbufferStorage(g.RENDERBUFFER,g.DEPTH24_STENCIL8,W,HH);g.framebufferRenderbuffer(g.FRAMEBUFFER,g.DEPTH_STENCIL_ATTACHMENT,g.RENDERBUFFER,r)}return{t,f}};
 const SC=target(true),AC=target(false);
 // pictures
 const arr=(n,w,h)=>{const t=g.createTexture();g.bindTexture(g.TEXTURE_2D_ARRAY,t);g.texStorage3D(g.TEXTURE_2D_ARRAY,Math.floor(Math.log2(Math.max(w,h)))+1,g.SRGB8_ALPHA8,w,h,n);g.texParameteri(g.TEXTURE_2D_ARRAY,g.TEXTURE_MIN_FILTER,g.LINEAR_MIPMAP_NEAREST);for(const k of[g.TEXTURE_WRAP_S,g.TEXTURE_WRAP_T])g.texParameteri(g.TEXTURE_2D_ARRAY,k,g.CLAMP_TO_EDGE);return{t,n,w,h}};
 const put=(a,i,im)=>{g.bindTexture(g.TEXTURE_2D_ARRAY,a.t);g.pixelStorei(g.UNPACK_FLIP_Y_WEBGL,false);let s=im;if((im.naturalWidth||im.width)!==a.w||(im.naturalHeight||im.height)!==a.h){const c=document.createElement('canvas');c.width=a.w;c.height=a.h;const x=c.getContext('2d');x.imageSmoothingQuality='high';x.drawImage(im,0,0,a.w,a.h);s=c}g.texSubImage3D(g.TEXTURE_2D_ARRAY,0,0,0,i,a.w,a.h,1,g.RGBA,g.UNSIGNED_BYTE,s)};
 const mips=a=>{g.bindTexture(g.TEXTURE_2D_ARRAY,a.t);g.generateMipmap(g.TEXTURE_2D_ARRAY)};
 const FA=arr(82,320,530),FB=arr(40,640,1060),FV=[0,1,2,3,4,5].map(i=>{const k=Math.max(.6,Math.min(1,Q));return arr(2,Math.round((i>4?1647:1024)*k),Math.round((i>4?2727:1696)*k))});
 const img=u=>new Promise((r,j)=>{const i=new Image();i.onload=()=>r(i);i.onerror=()=>j(new Error(u));i.src=u});
 // a word or a shape drawn on paper, then cut out
 function sheet(w,h,draw){const K=Math.max(1,Q*1.4),c=document.createElement('canvas');c.width=Math.ceil(w*K);c.height=Math.ceil(h*K);const x=c.getContext('2d');x.scale(K,K);draw(x);const t=g.createTexture();g.bindTexture(g.TEXTURE_2D,t);g.pixelStorei(g.UNPACK_PREMULTIPLY_ALPHA_WEBGL,true);g.texImage2D(g.TEXTURE_2D,0,g.SRGB8_ALPHA8,g.RGBA,g.UNSIGNED_BYTE,c);g.pixelStorei(g.UNPACK_PREMULTIPLY_ALPHA_WEBGL,false);g.generateMipmap(g.TEXTURE_2D);g.texParameteri(g.TEXTURE_2D,g.TEXTURE_MIN_FILTER,g.LINEAR_MIPMAP_LINEAR);for(const k of[g.TEXTURE_WRAP_S,g.TEXTURE_WRAP_T])g.texParameteri(g.TEXTURE_2D,k,g.CLAMP_TO_EDGE);if(AN)g.texParameterf(g.TEXTURE_2D,AN.TEXTURE_MAX_ANISOTROPY_EXT,8);return{t,w,h}}

 // ── the Sun, its dust, the Earth
 const NOISE=`float h31(vec3 p){p=fract(p*vec3(.1031,.1030,.0973));p+=dot(p,p.yxz+33.33);return fract((p.x+p.y)*p.z);}
float n3(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*f*(f*(f*6.-15.)+10.);return mix(mix(mix(h31(i),h31(i+vec3(1,0,0)),f.x),mix(h31(i+vec3(0,1,0)),h31(i+vec3(1,1,0)),f.x),f.y),mix(mix(h31(i+vec3(0,0,1)),h31(i+vec3(1,0,1)),f.x),mix(h31(i+vec3(0,1,1)),h31(i+vec3(1,1,1)),f.x),f.y),f.z);}
float fbm(vec3 p,int o){float a=.5,s=0.;for(int i=0;i<o;i++){s+=a*n3(p);p=mat3(.0,.8,.6,-.8,.36,-.48,-.6,-.48,.64)*p*2.04+7.1;a*=.5;}return s;}`;
 const SUNP=prog(QUAD,`${NOISE}in vec2 u;uniform vec4 s;uniform vec4 m;uniform vec2 k;uniform float t,px;out vec4 o;
vec3 heat(float x){x=clamp(x,0.,1.25);return mix(mix(mix(vec3(.030,.0025,.0),vec3(.46,.052,.002),smoothstep(.0,.34,x)),vec3(1.05,.31,.018),smoothstep(.26,.58,x)),vec3(1.9,1.28,.52),smoothstep(.55,1.08,x));}
void main(){vec2 p=(vec2(u.x*1920.,1080.-u.y*1080.)-s.xy)/s.z;float r=length(p),e=px/s.z;vec3 c=vec3(0);
 if(r<1.02){float rr=min(r,.9995);vec3 n=vec3(p.x,-p.y,sqrt(max(0.,1.-rr*rr)));float a=t*.035+.6,ca=cos(a),sa=sin(a);vec3 q=vec3(n.x*ca+n.z*sa,n.y,n.z*ca-n.x*sa);
  vec3 w=vec3(fbm(q*2.6+t*.05,4),fbm(q*2.6+11.3-t*.04,4),fbm(q*2.6+27.7+t*.03,4))-.5;float big=fbm(q*3.1+w*2.6,5);
  float web=1.-abs(2.*fbm(q*7.+w*5.+t*.06,5)-1.);float gr=fbm(q*34.+w*9.+vec3(0,0,t*.22),3);
  float act=smoothstep(.60,.80,fbm(q*vec3(1.7,3.1,1.7)+3.7+w*.6,3))*exp(-pow((abs(q.y)-.34)/.26,2.));
  float web2=1.-abs(2.*fbm(q*17.+w*8.-t*.08,4)-1.);float I=.27+.50*smoothstep(.28,.74,big)+.26*pow(web,5.)+.20*pow(web2,6.)+.42*(gr-.5);I=mix(I,I*.66,smoothstep(.46,.2,fbm(q*4.6+w*3.+40.,4))*.75);I+=act*(.46+.8*pow(web,3.));
  float mu=n.z;I*=.80+.20*mu;I+=.34*pow(1.-mu,3.2)*(.6+.8*web);c=heat(I*1.02);c*=smoothstep(1.+e,1.-e,r);}
 // the edge: a fur of small jets, a few loops, then almost nothing
 float a=atan(p.y,p.x),d=r-1.;if(d>-.02&&d<1.6){vec2 cs=p/r;float f=fbm(vec3(cs*24.,t*.12+d*5.),3),g2=fbm(vec3(cs*4.2,t*.05-d*1.6),4);
  float j=smoothstep(.0,.012,d+.012)*exp(-max(0.,d)/(.006+.022*f*f));c+=vec3(1.1,.30,.03)*j*.55;
  float loop=smoothstep(.55,.80,g2)*exp(-max(0.,d)/.055)*smoothstep(.40,.72,fbm(vec3(cs*15.+d*9.,t*.10-d*14.),4));c+=vec3(1.2,.27,.05)*loop*1.25*smoothstep(-.01,.01,d);
  float ray=fbm(vec3(cs*7.,2.+t*.02),4);c+=vec3(1.,.46,.14)*step(0.,d)*.062*pow(1.+max(0.,d),-7.)*(.35+1.7*ray*ray);}
 c*=k.x;
 // what the eye keeps for a second after the light has gone
 c+=vec3(.05,.012,.030)*k.y*smoothstep(1.06,.86,r)*(.8+.2*r);
 // the Moon in front of it
 if(m.w>0.){float q=length(vec2(u.x*1920.,1080.-u.y*1080.)-m.xy)/m.z;float f=fbm(vec3((vec2(u.x*1920.,1080.-u.y*1080.)-m.xy)/m.z*9.,1.),3)*.004;c*=mix(1.,smoothstep(1.-1.2/m.z,1.+1.2/m.z,q+f),m.w);}
 o=vec4(c,1.);}`);
 const DUSTP=prog(`layout(location=0)in vec4 a;${CAM}uniform float t,fr,lum,F,ap,f,wd;out vec3 vC;out float vB;
void main(){float r=a.x,w=1.15*pow(r,-1.5),th=a.y+w*t;vec3 p=vec3(cos(th)*r,a.z,sin(th)*r);vec4 q=look(p);gl_Position=q;float z=max(.05,q.w);
 float coc=abs(ap*f*(1./F-1./z)),b=(.0030+.0042*a.w*a.w)*f/z*(1.+1.1*wd),S=max(1.15,b);float D=min(64.,sqrt(S*S+coc*coc*1.6));gl_PointSize=D*1.35*SCALE;
 float on=smoothstep(fr-.02,fr+.10,r),edge=1.+mix(2.6,5.,wd)*exp(-pow((r-fr-.10)/.15,2.))*step(.02,fr);
 vec3 c=mix(vec3(1.,.80,.42),vec3(1.,.50,.10),smoothstep(1.2,3.4,r));c=mix(c,vec3(1.,.20,.09),smoothstep(3.2,5.6,r));c=mix(c,vec3(.62,.10,.55),smoothstep(5.2,8.2,r));
 float I=lum*on*edge*(.25+1.1*a.w)*pow(max(.7,r),mix(-.55,-1.05,wd))*mix(1.,7.,wd);vC=c*I*min(1.,(S*S)/(D*D))*(b<1.15?b*b/1.3225:1.);vB=smoothstep(2.5,9.,coc);if(z<.3||on<.002)gl_Position=vec4(2.,2.,2.,1.);}`.replace(/SCALE/g,Q.toFixed(4)),
 `in vec3 vC;in float vB;out vec4 o;void main(){float r=length(gl_PointCoord-.5)*2.;if(r>1.)discard;float g=exp(-r*r*3.2),d=smoothstep(1.,.86,r)*.62;o=vec4(vC*mix(g,d,vB),1.);}`);
 const EARTHP=prog(`layout(location=0)in vec3 a;${CAM}uniform vec4 e;uniform vec3 rot;uniform float sh;out vec3 vN,vP;out vec2 vU;
void main(){float la=a.y,lo=a.x;vec3 n=vec3(cos(la)*cos(lo),sin(la),-cos(la)*sin(lo));vU=vec2(lo/6.2831853+.5,.5-la/3.14159265);
 float s=sin(rot.x),c=cos(rot.x);n=vec3(n.x*c+n.z*s,n.y,n.z*c-n.x*s);s=sin(rot.y);c=cos(rot.y);n=vec3(n.x*c-n.y*s,n.x*s+n.y*c,n.z);s=sin(rot.z);c=cos(rot.z);n=vec3(n.x,n.y*c-n.z*s,n.y*s+n.z*c);
 vN=n;vP=e.xyz+n*e.w*sh;gl_Position=look(vP);}`,
 `in vec3 vN,vP;in vec2 vU;uniform sampler2D td,tn,tc,tw;uniform vec3 eyeR,sun;uniform float on,cl,atm,night;out vec4 o;
void main(){vec3 N=normalize(vN),V=normalize(eyeR-vP),L=normalize(sun-vP);float nl=dot(N,L),nv=max(0.,dot(N,V));
 if(atm>.5){float rim=pow(clamp(1.-abs(dot(N,V)),0.,1.),1.);float g=smoothstep(0.,.42,abs(dot(N,V)));o=vec4(vec3(.16,.42,1.)*g*(1.-g)*2.2*(smoothstep(-.35,.6,nl)*on*1.15+.05),1.);return;}
 vec3 d=texture(td,vU).rgb;vec2 cu=vec2(vU.x+cl,vU.y);float k=texture(tc,cu).a,ks=texture(tc,cu+vec2(.0035,.001)).a,w=texture(tw,vU).r;
 float dl=smoothstep(-.10,.32,nl);dl=dl*(.30+.85*max(0.,nl));vec3 H=normalize(L+V);
 d=pow(d,vec3(1.06))*1.30*(1.-.45*ks);vec3 c=mix(d,vec3(.97),k*.88);c+=w*(1.-k)*vec3(1.,.85,.62)*pow(max(0.,dot(N,H)),46.)*.75;c*=dl*1.55*on;
 float dark=mix(1.,smoothstep(.10,-.16,nl),on);vec3 lt=texture(tn,vU,-.8).rgb;float ct=max(0.,lt.r-lt.b*.55-.006);ct=ct*9./(1.+ct*3.2);c+=ct*vec3(1.,.62,.26)*1.9*dark*(1.-.42*k)*night;
 c+=(mix(d,vec3(.8),k*.8))*vec3(.05,.08,.16)*.26*night;
 float f=pow(1.-nv,3.2);c+=vec3(.20,.48,1.)*f*(smoothstep(-.25,.55,nl)*on*.95+.045*night);o=vec4(c,1.);}`);
 const LINEP=prog(`layout(location=0)in vec2 a;${CAM}uniform vec4 c;uniform float yy;out float vS;out float vE;
void main(){float th=c.y+a.x*c.z;vec3 p=vec3(cos(th)*c.x,yy,sin(th)*c.x);vec4 q=look(p);vec3 p2=vec3(cos(th+.002)*c.x,yy,sin(th+.002)*c.x);vec4 q2=look(p2);vec2 d=normalize((q2.xy/q2.w-q.xy/q.w)*vec2(960.,540.)+1e-6);q.xy+=vec2(-d.y,d.x)*a.y*c.w/vec2(960.,540.)*q.w;gl_Position=q;vS=a.x;vE=a.y;}`,
 `in float vS,vE;uniform vec4 col;uniform float fade;out vec4 o;void main(){float k=mix(1.,vS*vS,fade);o=vec4(col.rgb*col.a*k*smoothstep(1.,.2,abs(vE)),1.);}`);
 const gridV=(()=>{const v=[],ix=[],A=160,B=80;for(let j=0;j<=B;j++)for(let i=0;i<=A;i++)v.push((i/A-.5)*2*Math.PI,(j/B-.5)*Math.PI,0);for(let j=0;j<B;j++)for(let i=0;i<A;i++){const a=j*(A+1)+i;ix.push(a,a+1,a+A+1,a+1,a+A+2,a+A+1)}const va=g.createVertexArray();g.bindVertexArray(va);buf(new Float32Array(v));g.enableVertexAttribArray(0);g.vertexAttribPointer(0,3,g.FLOAT,false,0,0);const e=g.createBuffer();g.bindBuffer(g.ELEMENT_ARRAY_BUFFER,e);g.bufferData(g.ELEMENT_ARRAY_BUFFER,new Uint16Array(ix),g.STATIC_DRAW);g.bindVertexArray(null);return{va,n:ix.length}})();
 const lineV=(()=>{const v=[];for(let i=0;i<=720;i++)v.push(i/720,-1,i/720,1);const va=g.createVertexArray();g.bindVertexArray(va);buf(new Float32Array(v));g.enableVertexAttribArray(0);g.vertexAttribPointer(0,2,g.FLOAT,false,0,0);g.bindVertexArray(null);return{va,n:v.length/2}})();
 const dustV=(()=>{const R=rnd(21),v=[],n=190000;const G=()=>Math.sqrt(-2*Math.log(R()+1e-9))*Math.cos(6.2832*R());const wave=r=>.55+.45*Math.sin(r*7.3+1.2*Math.sin(r*2.9))*Math.sin(r*3.1+.7);let i=0;while(i<n){const r=1.12+8.6*Math.pow(R(),.92);if(R()>wave(r)*(r>8?(9.72-r)/1.72:1))continue;v.push(r,R()*6.28318,G()*(.018+.020*r)*(R()<.12?3:1),R());i++}const va=g.createVertexArray();g.bindVertexArray(va);buf(new Float32Array(v));g.enableVertexAttribArray(0);g.vertexAttribPointer(0,4,g.FLOAT,false,0,0);g.bindVertexArray(null);return{va,n}})();
 function photo(im,srgb,W2=im.width,H2=im.height){const c=document.createElement('canvas');c.width=W2;c.height=H2;c.getContext('2d').drawImage(im,0,0,W2,H2);const t=g.createTexture();g.bindTexture(g.TEXTURE_2D,t);g.texImage2D(g.TEXTURE_2D,0,srgb?g.SRGB8_ALPHA8:g.RGBA8,g.RGBA,g.UNSIGNED_BYTE,c);g.generateMipmap(g.TEXTURE_2D);g.texParameteri(g.TEXTURE_2D,g.TEXTURE_MIN_FILTER,g.LINEAR_MIPMAP_LINEAR);g.texParameteri(g.TEXTURE_2D,g.TEXTURE_WRAP_S,g.REPEAT);g.texParameteri(g.TEXTURE_2D,g.TEXTURE_WRAP_T,g.CLAMP_TO_EDGE);if(AN)g.texParameterf(g.TEXTURE_2D,AN.TEXTURE_MAX_ANISOTROPY_EXT,4);return t}
 const sky={sun(s,m,k,t,add){const P=SUNP;g.disable(g.DEPTH_TEST);if(add){g.enable(g.BLEND);g.blendFunc(g.ONE,g.ONE)}g.useProgram(P.p);g.uniform4fv(P.u.s,s);g.uniform4fv(P.u.m,m);g.uniform2fv(P.u.k,k);g.uniform1f(P.u.t,t);g.uniform1f(P.u.px,1/Q);g.bindVertexArray(qv);g.drawArrays(g.TRIANGLE_STRIP,0,4);g.disable(g.BLEND);g.enable(g.DEPTH_TEST)},
  dust(t,fr,lum,wd=0){const P=DUSTP;g.useProgram(P.p);cam(P,0);g.uniform1f(P.u.t,t);g.uniform1f(P.u.fr,fr);g.uniform1f(P.u.lum,lum);g.uniform1f(P.u.wd,wd);g.uniform1f(P.u.F,V.F);g.uniform1f(P.u.ap,V.dap);g.uniform1f(P.u.f,V.f);g.depthMask(false);g.enable(g.BLEND);g.blendFunc(g.ONE,g.ONE);g.bindVertexArray(dustV.va);g.drawArrays(g.POINTS,0,wd>0?dustV.n:64000);g.disable(g.BLEND);g.depthMask(true)},
  line(R0,th,len,px,col,fade,y=0){const P=LINEP;g.useProgram(P.p);cam(P,0);g.uniform4f(P.u.c,R0,th,len,px);g.uniform1f(P.u.yy,y);g.uniform4fv(P.u.col,col);g.uniform1f(P.u.fade,fade);g.depthMask(false);g.enable(g.BLEND);g.blendFunc(g.ONE,g.ONE);g.bindVertexArray(lineV.va);g.drawArrays(g.TRIANGLE_STRIP,0,lineV.n);g.disable(g.BLEND);g.depthMask(true)},
  earth(T,e,rot,o){const P=EARTHP;g.useProgram(P.p);cam(P,0);['td','tn','tc','tw'].forEach((n,i)=>{g.activeTexture(g.TEXTURE0+i);g.bindTexture(g.TEXTURE_2D,T[i]);g.uniform1i(P.u[n],i)});g.activeTexture(g.TEXTURE0);g.uniform4fv(P.u.e,e);g.uniform3fv(P.u.rot,rot);g.uniform3fv(P.u.sun,o.sun||[0,0,0]);g.uniform1f(P.u.on,o.on);g.uniform1f(P.u.night,o.night??1);g.uniform1f(P.u.cl,o.cl||0);g.enable(g.CULL_FACE);g.bindVertexArray(gridV.va);
   g.cullFace(g.BACK);g.uniform1f(P.u.sh,1);g.uniform1f(P.u.atm,0);g.drawElements(g.TRIANGLES,gridV.n,g.UNSIGNED_SHORT,0);g.cullFace(g.FRONT);g.uniform1f(P.u.sh,1.022);g.uniform1f(P.u.atm,1);g.depthMask(false);g.enable(g.BLEND);g.blendFunc(g.ONE,g.ONE);g.drawElements(g.TRIANGLES,gridV.n,g.UNSIGNED_SHORT,0);g.disable(g.BLEND);g.depthMask(true);g.disable(g.CULL_FACE)},photo};
 // ── drawing one look
 const V={dap:.02,eye:[0,1,4],at:[0,.5,0],f:1600,F:4,ap:.03,roll:0,spot:[0,0,0,0],fog:[6,.12],mirF:.9,expo:1,glo:1,ink:0,A:null,vig:.55,dust:0,gain:1};
 let C=null;const sub3=(a,b)=>[a[0]-b[0],a[1]-b[1],a[2]-b[2]],nrm=a=>{const l=Math.hypot(...a)||1;return a.map(x=>x/l)},crs=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
 function setCam(j){const fw=nrm(sub3(V.at,V.eye));let ri=nrm(crs(fw,V.upv||[0,1,0])),up=crs(ri,fw);if(V.roll){const s=Math.sin(V.roll),c=Math.cos(V.roll),r2=ri.map((x,i)=>x*c+up[i]*s),u2=up.map((x,i)=>x*c-ri[i]*s);ri=r2;up=u2}
  const lx=j.lx*V.ap,ly=j.ly*V.ap,eye=V.eye.map((x,i)=>x+ri[i]*lx+up[i]*ly),fx=V.f/960,fy=V.f/540,n=V.near||.05,f=V.far||220;
  C={eye,ri,up,fw,pr:[fx,fy,fx*lx/V.F+j.ax*2/W,fy*ly/V.F+j.ay*2/HH],dz:[(f+n)/(f-n),-2*f*n/(f-n)]};V.j=j}
 function cam(P,m){const u=P.u;g.uniform3fv(u.eye,C.eye);g.uniform3fv(u.ri,C.ri);g.uniform3fv(u.up,C.up);g.uniform3fv(u.fw,C.fw);g.uniform4fv(u.pr,C.pr);g.uniform2fv(u.dz,C.dz);g.uniform1f(u.mir,m);
  if(u.eyeR)g.uniform3f(u.eyeR,C.eye[0],m?-C.eye[1]:C.eye[1],C.eye[2]);if(u.spot)g.uniform4fv(u.spot,V.spot);if(u.fog)g.uniform4f(u.fog,V.fog[0],V.fog[1],0,0);if(u.mirF)g.uniform1f(u.mirF,V.mirF*(V.j.w||1));if(u.expo)g.uniform1f(u.expo,V.expo);if(u.glo)g.uniform1f(u.glo,V.glo);if(u.amk&&V.A){g.uniform4fv(u.amk,V.A.k);g.uniform1f(u.asn,V.A.s)}if(u.aon)g.uniform1f(u.aon,V.A?V.A.on:0);if(u.ink)g.uniform1f(u.ink,V.ink||0);if(u.rj)g.uniform2f(u.rj,V.j.rx*.10,V.j.ry*.10)}
 const push=(x,y,z,yaw,pitch,w,h,th,lf,lb,v0,dim,r,gg,b,roll)=>{const L=lf>=0?lf:lb,k=L>=200?2+Math.floor(L/100-2):L>=100?1:0,T=TR[k],inst=T.a,o=T.n*16,z0=k*100;inst[o]=x;inst[o+1]=y;inst[o+2]=z;inst[o+3]=yaw;inst[o+4]=pitch;inst[o+5]=w;inst[o+6]=h;inst[o+7]=th;inst[o+8]=lf<0?-1:lf-z0;inst[o+9]=lb<0?-1:lb-z0;inst[o+10]=v0;inst[o+11]=dim;inst[o+12]=r;inst[o+13]=gg;inst[o+14]=b;inst[o+15]=roll||0;T.n++};
 const PIC=()=>[FA,FB,...FV];
 const slabs=(m,lod,prt=0)=>{const P=SLAB;g.useProgram(P.p);cam(P,m);g.uniform1f(P.u.prt,prt);g.uniform1i(P.u.amt,1);if(V.A){g.activeTexture(g.TEXTURE1);g.bindTexture(g.TEXTURE_2D,V.A.t)}g.uniform1i(P.u.fa,0);g.uniform1f(P.u.bias,(m?1.6:-.55)+(V.j.b||0));g.activeTexture(g.TEXTURE0);TR.forEach((T,i)=>{if(!T.n)return;const M=lod?T.m2:T.m6;g.bindTexture(g.TEXTURE_2D_ARRAY,PIC()[i].t);g.bindVertexArray(M.va);g.drawElementsInstanced(g.TRIANGLES,M.n,g.UNSIGNED_SHORT,0,T.n)})};
 const cut=(m,s,o)=>{const P=CUT;g.useProgram(P.p);cam(P,m);g.activeTexture(g.TEXTURE0);g.bindTexture(g.TEXTURE_2D,s.t);g.uniform1i(P.u.tx,0);g.uniform4f(P.u.c0,o.x||0,o.y||0,o.z||0,o.yaw||0);g.uniform4f(P.u.c1,o.pitch||0,o.w,o.h,o.th||.05);const n=o.n||14;g.uniform1f(P.u.nsh,n);g.uniform1f(P.u.dim,o.dim??1);g.uniform2f(P.u.c2,o.roll||0,o.piv||0);g.uniform3fv(P.u.tint,o.tint||[1,1,1]);g.bindVertexArray(qv);g.drawArraysInstanced(g.TRIANGLE_STRIP,0,4,n)};
 // one scene, drawn into the light buffer: things first in the glass, then in the air
 function pass(cuts=[],lod){for(const T of TR)if(T.n){g.bindBuffer(g.ARRAY_BUFFER,T.b);g.bufferSubData(g.ARRAY_BUFFER,0,T.a,0,T.n*16)}
  for(const m of(V.mirF>0&&V.j.w?[1,0]:[0])){if(!m)g.clear(g.DEPTH_BUFFER_BIT);slabs(m,lod);for(const [s,o] of cuts)cut(m,s,o)}}
 // from here on, only what is seen through the back of this one card is drawn
 function door(a){for(const T of TR)T.n=0;push(...a);for(const T of TR)if(T.n){g.bindBuffer(g.ARRAY_BUFFER,T.b);g.bufferSubData(g.ARRAY_BUFFER,0,T.a,0,T.n*16)}
  g.clearStencil(0);g.clear(g.STENCIL_BUFFER_BIT);g.enable(g.STENCIL_TEST);g.stencilFunc(g.ALWAYS,1,255);g.stencilOp(g.KEEP,g.KEEP,g.REPLACE);g.depthFunc(g.LEQUAL);slabs(0,false,1);g.depthFunc(g.LESS);g.stencilFunc(g.EQUAL,1,255);g.stencilOp(g.KEEP,g.KEEP,g.KEEP);g.clear(g.DEPTH_BUFFER_BIT)}
 const shut2=()=>g.disable(g.STENCIL_TEST);
 // where a point of the scene falls on the screen: x, y, pixels for one unit
 const dot3=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2];
 const spot=(p,c)=>{const fw=nrm(sub3(c.at,c.eye)),ri=nrm(crs(fw,[0,1,0])),up=crs(ri,fw),v=sub3(p,c.eye),z=dot3(v,fw);return[960+dot3(v,ri)/z*c.f,540-dot3(v,up)/z*c.f,c.f/z]};
 const hal=(i,b)=>{let f=1,r=0;i++;while(i>0){f/=b;r+=f*(i%b);i=Math.floor(i/b)}return r};
 function frame(t,k,n,M,shut,draw){g.viewport(0,0,W,HH);g.bindFramebuffer(g.FRAMEBUFFER,AC.f);g.clearColor(0,0,0,1);g.clear(g.COLOR_BUFFER_BIT);
  for(let m=0;m<M;m++){const i=k*M+m,a=hal(i,2)*6.28318,r=Math.sqrt(hal(i,3)),j={lx:Math.cos(a)*r,ly:Math.sin(a)*r,ax:hal(i,5)-.5,ay:hal(i,7)-.5,rx:hal(i,11)*2-1,ry:hal(i,13)*2-1,b:hal(i,17)-.5,w:M<2?1:i%2?0:2};
   const ts=t+(m+.5)/M*shut;for(const T of TR)T.n=0;V.j=j;g.bindFramebuffer(g.FRAMEBUFFER,SC.f);g.clear(g.COLOR_BUFFER_BIT|g.DEPTH_BUFFER_BIT);g.enable(g.DEPTH_TEST);g.depthMask(true);g.disable(g.BLEND);draw(ts,j);
   g.disable(g.DEPTH_TEST);g.bindFramebuffer(g.FRAMEBUFFER,AC.f);g.enable(g.BLEND);g.blendFunc(g.ONE,g.ONE);g.useProgram(COPY.p);g.activeTexture(g.TEXTURE0);g.bindTexture(g.TEXTURE_2D,SC.t);g.uniform1i(COPY.u.tx,0);g.uniform1f(COPY.u.k,1/M);g.bindVertexArray(qv);g.drawArrays(g.TRIANGLE_STRIP,0,4);g.disable(g.BLEND)}
  g.bindFramebuffer(g.FRAMEBUFFER,null);g.useProgram(SHOW.p);g.bindTexture(g.TEXTURE_2D,AC.t);g.uniform1i(SHOW.u.tx,0);g.uniform1f(SHOW.u.vig,V.vig);g.uniform1f(SHOW.u.dust,V.dust);g.uniform1f(SHOW.u.gain,V.gain);g.bindVertexArray(qv);g.drawArrays(g.TRIANGLE_STRIP,0,4)}
 return{sky,cv,g,W,HH,Q,V,prog,CAM,LIGHT,AN,arr,buf,setCam,cam,push,pass,door,shut2,spot,frame,sheet,put,mips,img,FA,FB,FV,C:()=>C}})();
/* the paths and the books of the part on the rest of the app: made by prep_rest.py from the app itself */
const ROADS=[["Thinking", "#f2f1ec", 17], ["Cinema", "#6e3aff", 12], ["Psychology", "#9b5cff", 19], ["Music", "#c13aff", 12], ["Weird facts", "#e040fb", 10], ["Art", "#ff00a8", 12], ["Pop culture", "#ff3d7f", 12], ["Human body", "#ff2d5f", 15], ["Medicine", "#ff3b30", 14], ["Food", "#ff7a1a", 12], ["History", "#ffb000", 11], ["Money and saving", "#ffe600", 13], ["Numbers and statistics", "#00d451", 12], ["Thinking like a scientist", "#00e5a0", 15], ["Communication", "#00d9d9", 11], ["General knowledge", "#00a6ff", 16], ["Critical thinking", "#2b5cff", 10], ["Understanding people", "#9b5cff", 11], ["Leadership", "#c13aff", 12], ["Persuasion", "#ff3d7f", 12], ["Spotting fakes", "#ff3b30", 16], ["Better decisions", "#ff7a1a", 14], ["Focus", "#ffb000", 15], ["Life", "#ffc49b", 18], ["Economics", "#ffe600", 19], ["Sport", "#a6ff00", 13], ["Nature", "#00d451", 15], ["Science", "#00e5a0", 14], ["Maths", "#0e9a70", 10], ["Language", "#00d9d9", 10], ["Technology", "#00a6ff", 13], ["Space", "#2b5cff", 15], ["Philosophy", "#4c6fff", 14]],CHAPTERS=[["Catch your own bias", [["Bias", "10 cards · 6 min"], ["Change your mind", "10 cards · 6 min"], ["Check yourself", "5 questions"]]], ["Take an argument apart", [["Arguments", "10 cards · 6 min"], ["Clear thinking", "10 cards · 6 min"], ["Paradoxes", "10 cards · 6 min"], ["Check yourself", "5 questions"]]], ["Check what you’re told", [["Knowledge", "10 cards · 6 min"], ["Learn from the past", "10 cards · 6 min"], ["Check yourself", "5 questions"]]]],BOOKS=[[0.6433, "#cf3c2a", "#f2f1ec", "Humble Pi", "Matt Parker"], [0.6612, "#ee471d", "#f2f1ec", "Thinking in Bets", "Annie Duke"], [0.6572, "#ac7b2b", "#111", "Deep Work", "Cal Newport"], [0.6612, "#fff22d", "#111", "Weapons of Math Destruction", "Cathy O’Neil"], [0.6635, "#8fe4cb", "#111", "Range", "David Epstein"], [0.6663, "#717962", "#f2f1ec", "Silent Spring", "Rachel Carson"], [0.6562, "#273e70", "#f2f1ec", "A Short History of Nearly Everything", "Bill Bryson"], [0.6593, "#7092b8", "#111", "Zero to One", "Peter Thiel"], [0.6356, "#2b348b", "#f2f1ec", "The Structure of Scientific Revolutions", "Thomas S. Kuhn"], [0.6535, "#000000", "#f2f1ec", "Cosmos", "Carl Sagan"], [0.6617, "#fbf8f1", "#111", "Sapiens", "Yuval Noah Harari"], [0.6617, "#fefdf9", "#111", "Thinking, Fast and Slow", "Daniel Kahneman"], [0.6617, "#f50000", "#f2f1ec", "Business Adventures", "John Brooks"], [0.6617, "#ffffff", "#111", "Factfulness", "Hans Rosling"], [0.6617, "#e1bc63", "#111", "The Intelligent Investor", "Benjamin Graham"], [0.6617, "#fff000", "#111", "Because Internet", "Gretchen McCulloch"], [0.6617, "#97a376", "#111", "The Disappearing Spoon", "Sam Kean"], [0.633, "#f6e4ba", "#111", "Gut", "Giulia Enders"], [0.6617, "#ea5c88", "#111", "Influence", "Robert B. Cialdini"], [0.6346, "#89a4a2", "#111", "This Is Your Brain on Music", "Daniel J. Levitin"], [0.6104, "#cfccc1", "#111", "The Psychology of Money", "Morgan Housel"], [0.6626, "#fffde4", "#111", "Nudge", "Thaler, Sunstein"], [0.6617, "#f6f6ea", "#111", "Atomic Habits", "James Clear"], [0.6617, "#fefefe", "#111", "Superforecasting", "Tetlock, Gardner"]],SWAN=[["A bird that should not exist", ["Nassim Nicholas Taleb opens with a simple observation about swans. For centuries, Europeans had seen only white ones, so the sentence \"all swans are white\" carried the weight of a law of nature. Then explorers reached Australia and found black swans there. One sighting ended a belief that no number of white swans could ever have proved. Taleb uses the episode to introduce his central idea, the black swan: an event that lies outside what we expect, carries a massive impact, and is explained afterwards as if it had been predictable all along.", "The book is about how little we know about the events that shape history, and how confidently we pretend otherwise. Taleb's examples range widely. A little-known book becomes a best seller, a handful of firms grow into giants, markets crash and wars break out, and the attacks of September 2001 change the course of politics. In each case the surprise was the event itself, while the explanations that followed sounded far more certain than the forecasts that came before.", "Taleb writes as a former options trader who spent years making money from the things that other people insisted could not happen. That background shapes his tone. He is less interested in the abstract theory of probability than in the practical damage done by people who use it badly, from bankers with risk models to pundits with forecasts. He is blunt about the experts who fill newspapers and conferences, and he does not expect them to thank him.", "The idea rests on three features. A black swan is rare, it has an extreme impact, and, once it has happened, we make it seem predictable. Taleb regards the third feature as the most dangerous. After the event we build a neat account of why it occurred, and that account convinces us that the world is more orderly than it is. The rest of the book is an attack on that comfort, and an argument for living with what cannot be foreseen.", "The chapters that follow move from swans to markets, and from history to the everyday decisions of a person choosing a career or a house. Taleb does not claim that every event is a black swan. Most days are ordinary, and most of what happens can be explained reasonably well. His argument is narrower and more useful: the events that matter most to a society are the ones that routine knowledge handles worst."]], ["The turkey and its confidence", ["To make the problem concrete, Taleb tells the story of a turkey. A farmer feeds it every morning, and each feeding is a small piece of evidence that the farmer is a kind and reliable provider. Day after day the record grows, and so does the turkey's confidence. From the bird's point of view, nothing could look safer. Then comes the day before Thanksgiving. The food does not arrive, and the turkey learns what its data could never have shown it.", "The turkey is not foolish. Its reasoning is sound on everything it has observed, which is exactly the trouble. A long run of past regularity is a weak guide when the process producing it is about to change. Taleb aims the lesson at anyone whose sense of security rests on a quiet record: the trader whose risk model has never seen a crash, the engineer who has never seen a flood large enough to topple a levee, the citizen who assumes that the peace of recent decades will simply continue. A calm history is not evidence that the danger has gone.", "Taleb connects this to the old problem of induction, the philosophical puzzle that no number of observations proves a general rule. The problem bites hardest in practice when the observations are the wrong kind. A sample that contains no extreme events will produce a model that assigns them almost no weight. The model then looks precise and reassuring, and it is most dangerous exactly when the rare event finally arrives, because the people relying on it have no plan for that day.", "The turkey teaches a lesson about the gap between what we have seen and what could happen. Taleb asks his readers to notice how much of their knowledge is built across that gap without their noticing it. The useful question is not how reliable the past has been, but what the day before Thanksgiving would look like in one's own life, and whether anyone would recognise it in time.", "The turkey's error was not in its arithmetic but in its assumptions about the world. A better question for the turkey would have been what kind of world feeds animals on a fixed schedule, and what the farmer's purpose might be. Taleb wants readers to ask that second kind of question about their own sources of comfort."]], ["Mediocristan and Extremistan", ["Taleb draws a distinction between two kinds of world. In Mediocristan, no single item can change the total very much. Gather a thousand adults and add the tallest of them to the group, and the average height barely moves. Human height and weight, and most ordinary measurements, live here. The familiar bell curve describes them well, and the future of such quantities is tame. Few surprises can be large enough to matter.", "In Extremistan, one observation can dominate everything. Wealth is the obvious case. Put a billionaire into a room of ordinary people and the average fortune soars, while the typical person in the room is unchanged. Book sales, the sizes of cities, the number of citations a paper receives and the earnings of authors follow the same pattern. A few enormous winners account for most of the total, and no amount of routine observation tells you when the next giant will appear.", "The mistake Taleb warns against is applying the tools of Mediocristan to the problems of Extremistan. Economists and risk managers often fit bell curves to financial prices, and the curves say that large moves are almost impossible. Yet markets move in jumps and clusters that such curves cannot produce. Taleb argues that the models are most confident where they have the least right to be, and that the costs of their errors fall on everyone except the people who built them.", "He also describes what he calls the ludic fallacy, the habit of treating the real world as if it were a casino. In a casino the odds are known, the outcomes are listed and the dice are fair. Games are useful for teaching probability, but they flatter us. A gambler knows exactly what might come up, whereas a publisher, a doctor or a policymaker usually does not, and the unknown outcomes are the ones that matter most.", "Taleb's point is not that probability is useless. It is that the tools must match the territory. A thermometer is excellent for temperature and poor for judging a novel, and a model built on routine variation is excellent for routine variation and dangerous when extremes dominate. Knowing which kind of world one is in is the first and often the hardest step."]], ["Stories we tell after the fact", ["Humans are storytellers, and Taleb thinks this is both our gift and our weakness. We take a sequence of events and fit it into a tidy account with a cause, a hero and a moral. The story gives us a feeling of understanding, which is comforting and reduces anxiety. But these accounts are usually assembled after the outcome is known, so they mistake luck for design and make the past look more inevitable than it was.", "Taleb calls this the narrative fallacy. Before an event, many outcomes were possible. Afterwards, one of them dominates our memory and our explanations. Ask people why a company succeeded and they will point to its vision and discipline. Those qualities may be real, but many firms with the same vision and discipline failed, and those failures are forgotten because they make no good story. The survivors become the examples, and the rest disappear from view.", "The problem is worst in journalism and history. Newspapers explain each day's market movement with a cause, although the same movement might have had no cause at all. Biographies of successful people present a sequence of wise decisions and leave out the countless gambles that went nowhere. The survivors write the books, and the failures stay unread. Taleb suggests that this filtering makes us systematically overconfident about how much skill and foresight can achieve.", "Taleb's remedy is not to stop telling stories, which would be impossible, but to remember that they are stories. When we hear an explanation of why something happened, we should ask what else might have happened, and how much of the outcome was chance. The question is a small habit of mind. It guards against the most common error the book describes, which is the belief that the past was always going to turn out the way it did.", "Ask any group of people to explain a famous financial crisis and each will offer a tidy account, usually one that fits their existing views. The more confident the explanation, the more it deserves a second look. Taleb would have them test it by asking what the account predicts that they had not already seen."]], ["Black swans, good and bad", ["Black swans are not always disasters. Taleb distinguishes negative black swans, such as wars and financial crashes, from positive ones, such as the printing press, the spread of personal computers and the rise of the internet. Each reshaped the world in ways almost nobody had foreseen, and each arrived as a surprise to the people living through it. Taleb is interested in both kinds, because the same mechanism drives them.", "The mechanism is that a few events produce most of the effects. In a world of extremes, a handful of winners carry the total, and the gains from one important idea can dwarf everything that came before it. Taleb's own career in options rested on this asymmetry. Cheap protection against rare disasters can pay off enormously when a disaster occurs, although in most years it simply costs a little money. He admits that this is a bet on the unexpected, and he sees it as a bet worth making in some form.", "Taleb is hard on forecasters who predict the future in detail. Their predictions tend to be wrong on the events that matter most, and their confidence makes it harder to prepare for the events they missed. He cites evidence that many experts forecast little better than chance within their own fields, while remaining sure of themselves. The lesson is to stop asking for precise predictions and to ask instead which errors would be catastrophic, and how to survive them.", "The approach he recommends is often called the barbell. Keep most of your resources in extremely safe assets, and place a small portion in high-risk bets whose losses are limited and whose gains could be large. Avoid the middle ground, where moderate risks look sensible but a single bad event can ruin you. The barbell accepts that the future will surprise us, and arranges a life so that surprises are survivable and occasionally useful.", "A practical version of the barbell might be a steady job alongside a small venture whose failure would not ruin anyone. The principle is the same in both cases: protect the base thoroughly, and keep the risky part genuinely small. The mistake is to let a moderate risk grow large enough that one bad year decides everything."]], ["Living with what we cannot predict", ["If prediction is weak, what should a sensible person do? Taleb's answer begins with humility. Accept that large parts of the future are unknowable, and build systems that cope with shocks rather than systems that depend on forecasts being right. Buffers, redundancy and margins of safety do more good than a more refined model. A bridge with generous margins survives an unusual load, while a bridge designed to the exact expected load does not.", "He also recommends a change in how we treat our own knowledge. Taleb suggests building what he calls an antilibrary: a home filled with books one has not yet read. The unread books are a reminder of how much remains outside our knowledge, and they counter the vanity of a shelf that displays only what we have already mastered. The aim is to keep curiosity alive in a house full of certainties.", "Another piece of advice concerns our most cherished beliefs. Taleb warns against falling in love with a theory, a model or an identity. The more settled a belief feels, the more likely it is to fail in the one case that matters. Keeping an open mind does not mean holding no views. It is a habit of asking what evidence would change them, and of noticing when we have stopped asking.", "The book ends by asking for a different attitude toward the unforeseen. The next black swan will arrive whether or not we predict it, so the useful response is to become someone who can absorb a surprise, learn from it and resist the urge to pretend afterwards that it was obvious. Taleb's recurring message is that the world is more random than our stories about it. Acknowledging that is the first step toward sound judgement, and perhaps the only one available.", "Taleb's advice is not a call for despair. Most of life is lived in the ordinary middle of the distribution, where planning works well, and the aim is to plan for that middle sensibly while keeping enough reserve to survive the rest."]]];
/* the rows of Explore: where they stand on its page and where every tile of theirs is, in points. made by rows.py */
const ROWS=[{"n": "paths", "y": 542.0, "h": 236.0, "W": 8452.0, "t": [[20, 300], [332, 300], [644, 300], [956, 300], [1268, 300], [1580, 300], [1892, 300], [2204, 300], [2516, 300], [2828, 300], [3140, 300], [3452, 300], [3764, 300], [4076, 300], [4388, 300], [4700, 300], [5012, 300], [5324, 300], [5636, 300], [5948, 300], [6260, 300], [6572, 300], [6884, 300], [7196, 300], [7508, 300], [7820, 300], [8132, 300]], "p": 8424, "r": 24}, {"n": "ten", "y": 866.0, "h": 243.0, "W": 2274.5, "t": [[19, 196.5], [218.0, 220.5], [441.0, 215.5], [659.0, 222.0], [883.5, 217.0], [1103.0, 221.5], [1327.0, 212.0], [1541.5, 219.5], [1763.5, 222.0]], "p": 1969.0, "r": 0}, {"n": "courses", "y": 1175.0, "h": 173.5, "W": 1608.0, "t": [[20, 304], [336, 304], [652, 304], [968, 304], [1284, 304]], "p": 1580, "r": 24}, {"n": "books1", "y": 1701.26, "h": 291.0, "W": 3284.0, "t": [[20, 136], [168, 136], [316, 136], [464, 136], [612, 136], [760, 136], [908, 136], [1056, 136], [1204, 136], [1352, 136], [1500, 136], [1648, 136], [1796, 136], [1944, 136], [2092, 136], [2240, 136], [2388, 136], [2536, 136], [2684, 136], [2832, 136], [2980, 136], [3128, 136]], "p": 3256, "r": 0}, {"n": "books2", "y": 1997.26, "h": 296.0, "W": 3284.0, "t": [[20, 136], [168, 136], [316, 136], [464, 136], [612, 136], [760, 136], [908, 136], [1056, 136], [1204, 136], [1352, 136], [1500, 136], [1648, 136], [1796, 136], [1944, 136], [2092, 136], [2240, 136], [2388, 136], [2536, 136], [2684, 136], [2832, 136], [2980, 136]], "p": 3108, "r": 0}];
/* ═══ "Scroll this instead": the whole of Explore in one phone. then its rows come out of the glass on both sides, one on every beat ═══
   the numbers here are the film's own seconds */
// the middle of the glass, its top, pixels a point: it stands in the middle, comes a little nearer, and at the end opens over everything
const PHS=t=>{const s=Math.exp(lerp(Math.log(.9756*(1+.06*E.sine(part(t,29,35.8)))),Math.log(6.2),E.io(part(t,36.93,37.62))))*lerp(.90,1,E.out(part(t,27.5,28.5)))*PUSH(t);return[960,540-478*s,s]};
// it gives a small push for every row that comes out
const PUSH=t=>[31,31.5,32].reduce((v,a)=>v+.018*Math.sin(Math.PI*E.out(part(t,a,a+.34))),1);
// how far a page has been scrolled, in its own points. fifty of them are under the hour at the start
const via=k=>t=>{let p=-50;for(const[a,d,v,e]of k)p=lerp(p,v,e(part(t,a,a+d)));return p};
const EXP0=via([[29,.95,455,E.glide],[33,.95,1490,E.glide],[34.55,.95,2262,E.glide]]),EXPL=t=>{const u=cl(t-36,0,.9);return EXP0(t)+836*(u-.25*(1-Math.exp(-4*u)))};
// ── one finger, for every tap
window.FINGER=(s,A,B,TAPS,tk=tick)=>{const f=el(s,'','position:absolute;left:-62px;top:-62px;width:124px;height:124px;border-radius:50%;background:rgba(255,255,255,.36);box-shadow:0 0 0 4px rgba(255,255,255,.95),0 10px 40px rgba(0,0,0,.45)');
 tk(A,B,t=>{const q=TAPS.findLast(a=>t>=a[2]);if(!q||t>q[5]+.18){show(f,0);return}const e=E.io(part(t,q[2],q[3])),a=q[0](t),b=q[1](t),l=q[6];
  tr(f,`translate(${lerp(a[0],b[0],e)}px,${lerp(a[1],b[1],e)}px) scale(${1-.26*Math.sin(Math.PI*part(t,q[4]-.09,q[4]+.13))})`);show(f,(l?1:part(t,q[2],q[2]+.15))*(1-part(t,q[5],q[5]+.18)))})};
((tick,scene,inn,out,tl,clip,small)=>{
const s=scene(27.5,37.8,'none'),out_=el(s,'','position:absolute;left:960px;top:540px;width:0;height:0;isolation:isolate'),D=device(s);D.ov.style.zIndex=2;
el(D.o,'','inset:0;border-radius:76px;box-shadow:0 0 130px 34px rgba(0,0,0,.85)');D.o.prepend(D.o.lastChild);
const X=el(D.sn,'<img src="a/pg/explore_E.jpg" style="position:absolute;left:0;top:0;width:440px;height:3800px">','position:absolute;left:0;top:0;width:440px;height:3800px');
// each row: how far it has slid, and how much of it is out of the phone (0 to 1)
const sw=(t,a,v)=>v*E.glide(part(t,a,a+.55)),go=(t,a,v)=>{const u=Math.max(0,t-a);return v*(u-.35*(1-Math.exp(-u/.35)))},pull=(t,a)=>{const x=part(t,a,a+.8)-1;return t<=a?0:1+1.9*x*x*x+.9*x*x},fold=t=>1-E.in(part(t,34.28,34.84)),rest=t=>1-E.o3(part(t,32.9,34.12));
const MOVE={paths:[t=>sw(t,30,312)+go(t,31,210),t=>pull(t,31)],ten:[t=>sw(t,30.5,199)+go(t,31.5,-210),t=>pull(t,31.5)],courses:[t=>go(t,32,210),t=>pull(t,32)],books1:[t=>820*rest(t),t=>t<32.9?0:fold(t)],books2:[t=>-820*rest(t),t=>t<32.9?0:fold(t)]};
const FLAT=250,TURN=1/780,DEEP=1000,HID=70;        // the row is flat behind the phone; past that it bends towards whoever is watching
for(const R of ROWS){const[slide,free]=MOVE[R.n],url=`a/pg/row_${R.n}.jpg`,x0=R.t[0][0],n=R.t.length,
  hole=el(X,'',`position:absolute;left:0;top:${R.y}px;width:440px;height:${R.h}px;overflow:hidden;background:#000`),
  run=el(hole,[-1,0,1].map(q=>`<i style="position:absolute;left:${x0+q*R.p}px;top:0;width:${R.p}px;height:${R.h}px;background:url(${url}) -${x0}px 0/${R.W}px ${R.h}px no-repeat"></i>`).join(''),'position:absolute;left:0;top:0;width:0;height:0'),
  pool=new Map(),tile=m=>{if(pool.has(m))return pool.get(m);const i=((m%n)+n)%n,[x,w]=R.t[i],d=el(out_,'',`position:absolute;left:${-w/2}px;top:${-R.h/2}px;width:${w}px;height:${R.h}px;border-radius:${R.r}px;background:url(${url}) -${x}px 0/${R.W}px ${R.h}px no-repeat;backface-visibility:hidden`);d._c=Math.floor(m/n)*R.p+x+w/2;d._w=w;pool.set(m,d);return d};
 tick(27.5,37.8,t=>{const o=slide(t),e=free(t),[,top,k]=PHS(t),y=(R.y+R.h/2-EXPL(t))*k+top-540,shut=((o%R.p)+R.p)%R.p;tr(run,`translateX(${-shut}px)`);run.firstChild.style.display=Math.abs(o)<.5?'none':'';   // at rest a row starts with its first tile, as in the app
 
  const far=e>0&&t<36.9&&Math.abs(y)<540+R.h*k,m0=Math.floor((o-1150)/R.p*n)-1,m1=m0+Math.ceil(2700/R.p*n)+2;for(const[m,d]of pool)if(!far||m<m0||m>m1)d.style.display='none';if(!far)return;
  for(let m=m0;m<=m1;m++){const d=tile(m),u=d._c-o-220,g=Math.sign(u),v0=Math.abs(u),v=Math.min(v0,HID)+Math.max(0,v0-HID)*e;if(v>1150){d.style.display='none';continue}
   const a=Math.max(0,v-FLAT)*TURN,x=g*(Math.min(v,FLAT)+Math.sin(a)/TURN),z=(1-Math.cos(a))/TURN;if(a>1.25){d.style.display='none';continue}
   d.style.display='block';d.style.zIndex=2000-Math.round(v0);tr(d,`perspective(${DEEP}px) translate3d(${x*k}px,${y}px,${z*k}px) rotateY(${-g*a}rad) scale(${k})`)}})}
el(D.sn,'','position:absolute;left:0;top:0;width:440px;height:74px;background:linear-gradient(180deg,rgba(0,0,0,.94) 46%,rgba(0,0,0,0))');
const tabs=el(D.sn,'<div style="position:absolute;left:0;bottom:0;width:440px;height:128px;background:linear-gradient(180deg,rgba(0,0,0,0),rgba(0,0,0,.92) 62%)"></div><img src="a/pg/tabs.png" style="position:absolute;left:18px;bottom:16px;width:404px">','position:absolute;left:0;bottom:0;width:440px;height:128px');
tick(27.5,37.8,t=>{const p=PHS(t),lit=part(t,27.54,27.76);D.at(...p);tr(X,`translateY(${-EXPL(t)}px)`);tr(tabs,`translateY(${150*E.io(part(t,29.05,29.55))}px)`);
 // the pages in depth come up in the glass while it runs, and then the glass opens over everything
 const q=GL.cv.style,on=t>35.99&&t<37.75;q.zIndex=on?1:'';q.opacity=on?part(t,36.08,36.24):1;q.clipPath=on?`inset(${p[1]}px ${960-220*p[2]}px ${1080-p[1]-956*p[2]}px ${960-220*p[2]}px round ${62*p[2]}px)`:'none';show(D.sn,t<36.3?1:0);show(D.ov,lit*(1-part(t,36.93,37.05)));show(D.o,lit*(1-part(t,37.35,37.62)))});
const l=H(s,'Scroll this',0,470,112,'left:auto;right:1258px'),r=H(s,'instead.',1258,470,112);inn(l,27.96,{s:.09});inn(r,28.46,{s:.09});tl.to([l,r],{opacity:0,duration:.18},30.76);
})(...moved(6));

/* ═══ the rest of the app: all that Explore holds, a path to follow, the big books ═══
   One floor and one flight over it. The twenty subjects' real pages lie side by side, each running its own
   way; they turn over, and are the roads of the app's thirty-three paths; one of them is taken to its end,
   a step on every beat, and there the books stand up. */
const REST=(()=>{const {g,V,prog,CAM,LIGHT,buf,arr,put,mips,img,sheet}=GL;
 const lin=h=>[1,3,5].map(i=>{const v=parseInt(h.slice(i,i+2),16)/255;return v<=.04045?v/12.92:Math.pow((v+.055)/1.055,2.4)});
 const F=1400,PT=440,LA=4000/PT,LP=5120/PT,ST=1.055;                    // pages: one unit is 440 points of the app
 const TW=66.62,DU=.60,KS=.020,WV=26,ZT=.5,GAP=2.2;                      // the turning: when, how long one takes, from the middle outwards, how fast it runs away
 const STEPS=CHAPTERS.flatMap(([c,s],k)=>s.map((x,i)=>[k,i,...x])),D=2,Z0=-10.2,TK=n=>69+.5*n,zS=n=>Z0-D*n,ZL=zS(STEPS.length-1);  // the road's ten steps
 // ── the floor's own programs
 const BEND=`uniform vec2 bd;vec3 bent(vec3 p){float d=max(0.,bd.y-p.z-4.);p.x+=bd.x*d*d;return p;}`;
 const FAN=`${BEND}uniform vec4 tw;const float KS=${KS.toFixed(3)},DU=${DU.toFixed(3)};float turned(float z,float i){return(tw.x-max(0.,tw.y-z)/tw.z-abs(i)*KS)/DU;}`;
 const PLANK=prog(`layout(location=0)in vec2 a;${CAM}${FAN}uniform vec2 zz;out vec2 vU;out float vC,vD;flat out int vI;
void main(){float i=float(gl_InstanceID-16),z=mix(zz.x,zz.y,pow(a.y,2.2)),e=clamp(turned(z,i),0.,1.);e=e<.5?4.*e*e*e:1.-pow(-2.*e+2.,3.)*.5;
 float an=3.14159265*e,ca=cos(an),sa=sin(an);vec3 p=vec3(i*mix(${ST},tw.w,e)+a.x*ca,(a.x+.5)*sa,z);p=bent(p);vC=ca;vI=gl_InstanceID;vU=vec2(a.x,z);vec4 q=look(p);vD=q.w;gl_Position=q;}`,
 `in vec2 vU;in float vC,vD;flat in int vI;uniform sampler2DArray pg;uniform sampler2D all;uniform vec4 L[33];uniform float run[33],side,done,fogk,solo;out vec4 o;
void main(){if(side<.5){if(vC<=0.)discard;float q=vU.y+run[vI];int l=vI-16;l=l<0?l+10:l+9;l=(l+40)%20;
  vec3 c=vI==16?texture(all,vec2(vU.x+.5,q/${LA.toFixed(5)}),-.6).rgb:texture(pg,vec3(vU.x+.5,q/${LP.toFixed(5)},float(l)),-.6).rgb;
  if(solo>.5&&q<0.)c=vec3(0.);float w=smoothstep(.0,.95,vC),gl=max(0.,1.-abs(vC-.72)/.16);c*=mix(.10,1.,w*w);c+=.10*gl*gl;c*=exp(-max(0.,vD-20.)*.05);o=vec4(c,1.);return;}
 if(vC>0.)discard;float x=-vU.x,ax=abs(x),aa=max(fwidth(x),1e-4),w=.0135,k=clamp((min(ax+aa*.5,w)-max(ax-aa*.5,-w))/aa,0.,1.);
 vec4 c=L[vI];vec3 b=c.rgb*c.a;if(vI==16){float t=smoothstep(done-.04,done+.04,vU.y);b=mix(vec3(.022)*step(${ZL.toFixed(3)},vU.y),b,t)+c.rgb*2.2*exp(-pow((vU.y-done)/.35,2.))*step(vU.y,${(Z0+1).toFixed(3)});}
 o=vec4(b*(k+.030*exp(-ax*9.))*exp(-vD*fogk)*smoothstep(0.,-.5,vC),0.);}`);
 // the steps of the other roads: small round lights that stand on the glass
 const NS=30,DOTS=prog(`layout(location=0)in vec2 aC;${CAM}${FAN}uniform vec4 L[33];uniform vec4 st;uniform vec2 rj;uniform float fogk,mirF,clr;out vec2 q;flat out vec3 c;flat out float vR;
float back(float x){x=clamp(x,0.,1.)-1.;return 1.+2.7*x*x*x+1.7*x*x;}
void main(){int l=gl_InstanceID/${NS},n=gl_InstanceID-l*${NS};float i=float(l-16),z=st.x-float(n)*st.y,s=back((turned(z,i)*DU-DU*.70)/.42);
 vec3 p=bent(vec3(i*tw.w,st.w,z));q=aC*2.-1.;vec4 h=look(p);if(l==17)s*=mix(1.,smoothstep(7.5,11.,h.w),clr);if(l==16||s<=.01||h.w<.4){gl_Position=vec4(2.,2.,2.,1.);return;}
 q*=1.25;p+=(ri*q.x+up*q.y)*st.z*s;float y=p.y;if(mir>.5){p.y=-p.y;p.xz+=rj*y*1.2;}vR=st.z*s*pr.x*960./h.w;
 float f=exp(-h.w*fogk);if(mir>.5){vec3 v=normalize(p-eye);float m=1.-abs(v.y);f*=(.12+.55*m*m)*.6*mirF;}c=L[l].rgb*L[l].a*f;gl_Position=look(p);}`,
 `in vec2 q;flat in vec3 c;flat in float vR;uniform float mir;out vec4 o;float seg(vec2 p,vec2 a,vec2 b){p-=a;b-=a;return length(p-b*clamp(dot(p,b)/dot(b,b),0.,1.));}
void main(){float r=length(q),e=1.5/max(vR,1.),k=smoothstep(1.+e,1.-e,r);if(k<.004)discard;float d=min(seg(q,vec2(-.40,-.02),vec2(-.12,-.30)),seg(q,vec2(-.12,-.30),vec2(.42,.28)));
 float t=smoothstep(.075+e,.075-e,d)*smoothstep(9.,20.,vR);o=vec4(mix(c,vec3(0.),t*.92)*k,mir>.5?0.:k);}`);
 // anything flat with soft edges that stands facing the road: a disc, a name. two states, and the way from one to the other
 const SIGN=prog(`layout(location=0)in vec2 aC;${CAM}${BEND}uniform vec4 b,c;uniform vec2 rj;out vec2 u;out float vH;
void main(){vec3 p=vec3(b.x+(aC.x-c.x)*c.z,b.y+(aC.y-c.y)*c.w,b.z);p=bent(p);vH=p.y;u=vec2(aC.x,1.-aC.y);if(mir>.5){p.y=-p.y;p.xz+=rj*vH*1.1;}gl_Position=look(p);}`,
 `in vec2 u;in float vH;uniform sampler2D A,B;uniform float m,dim,al,mir,mirF;out vec4 o;void main(){vec4 c=mix(texture(A,u,-.7),texture(B,u,-.7),m)*al;o=mir>.5?vec4(c.rgb*dim*mirF*.36*pow(max(0.,1.-vH*1.15),2.),0.):vec4(c.rgb*dim,c.a);}`);
 // a ring that opens on the glass when a step is done
 const RING=prog(`layout(location=0)in vec2 aC;${CAM}${BEND}uniform vec4 b;out vec2 q;void main(){q=(aC*2.-1.);gl_Position=look(bent(vec3(b.x+q.x*b.w,.002,b.z+q.y*b.w)));}`,
 `in vec2 q;uniform vec4 c;uniform float r;out vec4 o;void main(){float d=length(q),w=.020+.030*r,k=exp(-pow((d-r)/w,2.))+.16*exp(-pow(d/(.20+r*.5),2.))*(1.-r);o=vec4(c.rgb*c.a*k*smoothstep(1.,.85,d),0.);}`);
 // ── a book: two boards, a back and a block of paper, all boxes. one instance is one box
 const DEEP=`vec3 deep(vec3 c,vec3 P){vec3 v=normalize(eyeR-P);float m=1.-abs(v.y),y=max(0.,1.-P.y*.42);return c*mirF*(.13+.60*m*m)*y*y*y;}`;
 const BOX=prog(`layout(location=0)in vec3 aP;layout(location=1)in vec3 aN;layout(location=2)in vec4 i0;layout(location=3)in vec4 i1;layout(location=4)in vec4 i2;layout(location=5)in vec4 i3;${CAM}uniform vec2 rj;out vec3 vP,vN,vL,vF;flat out vec4 vM;flat out vec3 vS;
vec3 turn(vec3 p){float s=sin(i1.x),c=cos(i1.x);p=vec3(p.x,p.y*c+p.z*s,p.z*c-p.y*s);s=sin(i0.w);c=cos(i0.w);return vec3(p.x*c+p.z*s,p.y,p.z*c-p.x*s);}
void main(){vP=turn(i1.yzw+aP*i2.xyz)+i0.xyz;vN=turn(aN);vL=aP;vF=aN;vM=vec4(i2.w,i3.xyz);vS=i2.xyz;vec3 w=vP;if(mir>.5){w.y=-w.y;w.xz+=rj*vP.y*.5;}gl_Position=look(w);}`,
 `${LIGHT}${DEEP}in vec3 vP,vN,vL,vF;flat in vec4 vM;flat in vec3 vS;uniform sampler2DArray cov,spi;uniform vec3 SC[25];uniform float mir;out vec4 o;
float h1(float n){return fract(sin(n*91.7)*43758.5);}
void main(){if(vP.y<-.002)discard;float k=vM.x,l=vM.y,gls=.55;vec3 b=SC[int(l+.5)];vec2 u=vec2(vL.x+.5,.5-vL.y);
 if(k<.5&&vF.z>.5)b=texture(cov,vec3(u,l),-.7).rgb;else if(k>1.5&&k<2.5&&vF.x<-.5)b=texture(spi,vec3(vL.z+.5,u.y,l),-.7).rgb;
 else if(k>2.5){float n=vL.z*vS.z*150.,f=fwidth(n),s=mix(h1(floor(n)),.5,smoothstep(.25,.9,f));b=vec3(.80,.74,.62)*(.66+.40*s)*(1.-.55*smoothstep(.80,1.,abs(vL.z)*2.));gls=0.;}else b=b*.80+.004;
 vec3 c=lit(b*vM.z,normalize(vN),vP,gls);if(mir>.5)c=deep(c,vP);o=vec4(c,1.);}`);
 // ── one sheet of paper on its way over: held at the back, its free edge is late
 const LEAF=prog(`layout(location=0)in vec2 a;${CAM}uniform vec4 h,l,w;uniform vec2 rj;out vec3 vP,vN;out vec2 vU;
void main(){float s=a.x*w.x,k=l.y/w.x,t=l.x,p1=t+k*s;vec2 d=abs(k)<1e-3?vec2(cos(t),sin(t))*s:vec2(sin(p1)-sin(t),cos(t)-cos(p1))/k;d.y+=l.z;d-=vec2(-sin(t),cos(t))*w.z;vec2 n=vec2(-sin(p1),cos(p1));
 float c=cos(h.w),z=sin(h.w);vP=vec3(h.x+d.x*c+d.y*z,h.y+a.y*w.y,h.z+d.y*c-d.x*z);vN=vec3(n.x*c+n.y*z,0.,n.y*c-n.x*z);vU=vec2(a.x,1.-a.y);vec3 q=vP;if(mir>.5){q.y=-q.y;q.xz+=rj*vP.y*.5;}gl_Position=look(q);}`,
 `${LIGHT}${DEEP}in vec3 vP,vN;in vec2 vU;uniform sampler2DArray tx;uniform vec4 f;uniform float mir;out vec4 o;
void main(){vec3 N=normalize(vN);bool fr=dot(N,eyeR-vP)>0.;vec2 u=vU;if(!fr)u.x=1.-u.x;vec3 b=texture(tx,vec3(u,fr?f.x:f.y),-.6).rgb*f.z*(1.-.62*exp(-vU.x*9.));vec3 c=mix(lit(b,N,vP,0.),b*.95,.55);if(mir>.5)c=deep(c,vP);o=vec4(c,1.);}`);
 // ── meshes
 const va=(d,sz)=>{const v=g.createVertexArray();g.bindVertexArray(v);buf(new Float32Array(d));g.enableVertexAttribArray(0);g.vertexAttribPointer(0,sz,g.FLOAT,false,0,0);g.bindVertexArray(null);return{v,n:d.length/sz}};
 const run=(n,f)=>{const d=[];for(let i=0;i<=n;i++)d.push(...f(i/n));return d};
 const strip=va(run(360,q=>[-.5,q,.5,q]),2),quad=va([0,0,1,0,0,1,1,1],2),leafM=va(run(28,q=>[q,0,q,1]),2);
 const inst=new Float32Array(140*16);let bn=0;const boxM=(()=>{const P=[],ix=[];[[0,0,1],[0,0,-1],[1,0,0],[-1,0,0],[0,1,0],[0,-1,0]].forEach((n,f)=>{const a=n[0]?[0,1,0]:n[1]?[0,0,1]:[1,0,0],b=[n[1]*a[2]-n[2]*a[1],n[2]*a[0]-n[0]*a[2],n[0]*a[1]-n[1]*a[0]];[[-1,-1],[1,-1],[1,1],[-1,1]].forEach(([s,t])=>P.push(...[0,1,2].map(i=>(n[i]+a[i]*s+b[i]*t)/2),...n));ix.push(f*4,f*4+1,f*4+2,f*4,f*4+2,f*4+3)});
  const v=g.createVertexArray();g.bindVertexArray(v);buf(new Float32Array(P));g.enableVertexAttribArray(0);g.vertexAttribPointer(0,3,g.FLOAT,false,24,0);g.enableVertexAttribArray(1);g.vertexAttribPointer(1,3,g.FLOAT,false,24,12);
  const ib=buf(inst.byteLength,g.DYNAMIC_DRAW);for(let i=0;i<4;i++){g.enableVertexAttribArray(2+i);g.vertexAttribPointer(2+i,4,g.FLOAT,false,64,i*16);g.vertexAttribDivisor(2+i,1)}const e=g.createBuffer();g.bindBuffer(g.ELEMENT_ARRAY_BUFFER,e);g.bufferData(g.ELEMENT_ARRAY_BUFFER,new Uint16Array(ix),g.STATIC_DRAW);g.bindVertexArray(null);return{v,ib,n:36}})();
 const box=(...v)=>{inst.set(v,bn++*16)};   // x y z yaw, pitch and middle, size and what it is, which book and how lit
 // ── pictures
 const HL=24,SWAN_B=[.625,'#f4f3ef','#111','The Black Swan','Nassim Nicholas Taleb'],SC=new Float32Array(75),LANE=ROADS.map(r=>lin(r[1]));let PG,ALL,COV,SPI,PAP;const SG=[],DC=[];
 [...BOOKS,SWAN_B].forEach((b,i)=>SC.set(lin(b[1]),i*3));
 const fine=()=>{if(GL.AN)g.texParameterf(g.TEXTURE_2D_ARRAY,GL.AN.TEXTURE_MAX_ANISOTROPY_EXT,4)};
 async function load(){const n2=i=>String(i).padStart(2,'0'),paper=(w,h)=>{const c=document.createElement('canvas');c.width=w;c.height=h;return c};
  PG=arr(20,352,4096);g.texParameteri(g.TEXTURE_2D_ARRAY,g.TEXTURE_WRAP_T,g.REPEAT);fine();for(let i=0;i<20;i++)put(PG,i,await img(`a/pg/${n2(i)}.jpg`));mips(PG);
  ALL=GL.sky.photo(await img('a/pg/all_E.jpg'),true);g.bindTexture(g.TEXTURE_2D,ALL);g.texParameteri(g.TEXTURE_2D,g.TEXTURE_WRAP_T,g.REPEAT);
  COV=arr(25,600,900);fine();for(let i=0;i<24;i++)put(COV,i,await img(`a/bk/${n2(i)}.jpg`));put(COV,HL,await img('a/bk/hero.jpg'));mips(COV);
  SPI=arr(25,128,1024);{const c=paper(128,1024),x=c.getContext('2d');[...BOOKS,SWAN_B].forEach((b,i)=>{x.setTransform(1,0,0,1,0,0);x.fillStyle=b[1];x.fillRect(0,0,128,1024);x.translate(64,0);x.rotate(Math.PI/2);x.fillStyle=b[2];x.textBaseline='middle';x.font='600 62px Fraunces';const w=x.measureText(b[3]).width;if(w>640)x.font=`600 ${62*640/w}px Fraunces`;x.fillText(b[3],70,4);x.font='600 30px Figtree';x.textAlign='right';x.globalAlpha=.75;x.fillText(b[4],964,3);x.textAlign='left';x.globalAlpha=1;put(SPI,i,c)});mips(SPI)}
  // the paper: the app's own summary of that book, set as a book
  PAP=arr(7,560,880);{const c=paper(1120,1760),x=c.getContext('2d');let y;const set=(s,w,lh)=>{let l='';for(const q of[...s.split(' '),null]){const m=l?l+' '+q:q;if(q===null||l&&x.measureText(m).width>w){if(y<1620)x.fillText(l,130,y);y+=lh;l=q}else l=m}};
   for(let p=0;p<7;p++){x.fillStyle='#f3eee1';x.fillRect(0,0,1120,1760);if(p<6){const[t,T]=SWAN[p];x.fillStyle='#8b867a';x.font='600 40px Figtree';x.letterSpacing='0px';x.fillText(String(p+1),130,150);x.fillStyle='#1b1a17';x.font='600 84px Fraunces';x.letterSpacing='-2px';y=262;set(t,860,94);y+=40;x.fillStyle='#34322c';x.font='400 34px Fraunces';x.letterSpacing='0px';for(const s of T){set(s,860,52);y+=30}}put(PAP,p,c)}}mips(PAP);
  // the road's names, before and after
  const row=(t,s,a,b)=>sheet(1500,176,c=>{c.textBaseline='alphabetic';c.font='600 122px Fraunces';c.letterSpacing='-3px';c.fillStyle=a;c.fillText(t,8,98);c.font='500 44px Figtree';c.letterSpacing='0px';c.fillStyle=b;c.fillText(s,12,160)});
  const disc=(col,f)=>sheet(150,150,c=>{c.fillStyle=col;c.beginPath();c.arc(75,75,72,0,7);c.fill();f(c)}),N=[1,2,3,4].map(n=>disc('#232326',c=>{c.fillStyle='#8d8c87';c.font='600 74px Fraunces';c.textAlign='center';c.textBaseline='alphabetic';c.fillText(n,75,100)}));
  const ok=disc(ROADS[16][1],c=>{c.strokeStyle='#fff';c.lineWidth=9;c.lineCap='round';c.lineJoin='round';c.beginPath();c.moveTo(47,77);c.lineTo(66,96);c.lineTo(104,56);c.stroke()});
  STEPS.forEach(([k,i,t,s],n)=>{SG[n]=[row(t,s,'#6f6e6a','#4c4b48'),row(t,s,'#f7f5ee','#a3a19a')];DC[n]=[N[i],ok]})}
 // ── the lens: it falls, runs at two steps a second, and stops in front of the last book
 const ZB=ZL-2.6,ZH=ZB-6.9,lg=(...k)=>{const f=smooth(...k.map(([a,b])=>[a,Math.log(b)]));return t=>Math.exp(f(t))},z1=Z0+4.6;
 const hgt=lg([64.95,F/(440*PHS(36.5)[2])],[65.45,5.2],[66.05,11.6],[66.6,16.6],[67.0,15.2],[67.45,8.4],[67.95,3.4],[68.45,2.05],[69.2,1.62],[70.2,1.46],[73.6,1.46],[75.4,1.5]),
  pit=smooth([65,-90],[65.6,-88],[66.3,-80],[66.85,-70],[67.3,-52],[67.75,-25],[68.15,-10],[68.7,-5.2],[69.6,-4.2],[73.6,-4.2],[75.4,-.6],[76.7,.2],[77.5,5.0],[79,5.2]),
  rol=smooth([65,0],[65.5,-3.2],[66.3,-6.5],[66.9,-5],[67.5,3],[68.1,2.2],[68.9,0],[69.8,-2.6],[70.6,0],[71.6,3.0],[72.7,.4],[73.6,0]),
  bnd=smooth([68.4,0],[69.6,.015],[70.6,0],[71.6,-.018],[72.8,-.003],[73.7,0]),
  xx=smooth([66.6,0],[67.6,.3],[68.7,1.25],[73.4,1.42],[74.6,.35],[75.4,0]),
  fz=smooth([65.2,0],[66.4,.2],[67.1,-.35],[67.7,-1.9],[68.3,-3.7],[69,z1],[70,z1-4],[71,z1-8],[72,z1-12],[73,z1-16],[73.8,z1-19.2],[74.5,ZH+11.0],[75.2,ZH+8.3],[75.9,ZH+7.0],[76.9,ZH+6.65],[77.6,ZH+6.75],[79,ZH+6.45]);
 // where the pages are, in points of the app: the middle one by the finger, the others by themselves
 const scroll=t=>EXPL(t-28),slide=t=>{const u=Math.max(0,t-64.9);return 1.9*u+1.05*u**2.2};
 // a big flat thing standing up: it hits the upright, passes it by a hair, and settles
 const stand=(u,q)=>u<q?1.018*Math.pow(u/q,1.7):1+.018*Math.cos((u-q)/(1-q)*Math.PI*3)*Math.pow(1-(u-q)/(1-q),2);
 // ── the book that opens
 const TO=77.0,TC=78.66,TE=79.0,NL=44,BH=3,BW=BH*SWAN_B[0],TH0=.56,BA=k=>73.74+.25*k,HA=75.2;
 return{load,TK,STEPS,TO,TC,BA,HA,
  draw(t){const p=pit(t)*Math.PI/180,c=Math.cos(p),s=Math.sin(p),eye=[xx(t),hgt(t),fz(t)],y=eye[1];V.near=.05;V.far=160;V.dust=0;V.gain=1;V.ink=0;V.A=null;V.roll=rol(t)*Math.PI/180;V.eye=eye;V.at=[eye[0],y+s*10,eye[2]-c*10];V.upv=[0,c,s];V.f=F;V.expo=1;V.glo=.8;V.spot=[0,0,0,0];V.fog=[9,.085];
   const down=part(t,67.2,68);V.vig=lerp(0,.42,part(t,65,66));V.mirF=.9;V.F=lerp(y/Math.max(.3,-s),t<74.4?4.6:Math.max(3.4,eye[2]-ZH),down);V.ap=lerp(.022*y*part(t,65,66.3),lerp(.024,.034,part(t,74,75.4)),down);GL.setCam(V.j);
   const m=V.j.w,fogk=.05*part(t,67.7,68.7),tw=[t-TW,ZT,WV,GAP],tex=(P,n,i,k,T)=>{g.activeTexture(g.TEXTURE0+i);g.bindTexture(k,T);g.uniform1i(P.u[n],i);g.activeTexture(g.TEXTURE0)},use=(P,mr)=>{g.useProgram(P.p);GL.cam(P,mr);if(P.u.bd)g.uniform2f(P.u.bd,bnd(t),eye[2]);return P.u};
   // the roads: how bright each one is, at this second; the one we are on is lit as far as we have come
   const pick=E.sine(part(t,68.75,69.5)),low=1-E.sine(part(t,73.7,74.7)),La=new Float32Array(132);for(let i=0;i<33;i++){La.set(LANE[i],i*4);La[i*4+3]=i===16?1-part(t,76.4,77):lerp(1.05,.40,pick)*lerp(.10,1,low)}
   let far=0;STEPS.forEach((_,n)=>far=lerp(far,n,E.io(part(t,TK(n)-.38,TK(n)))));const done=t<TK(9)?t<TK(0)-.4?Z0+30-26*part(t,67.6,68.6):zS(far)+lerp(4,0,part(t,TK(0)-.4,TK(0))):lerp(ZL,ZH+.6,E.sine(part(t,73.55,75.3)));
   const soft=(a,f)=>{g.enable(g.BLEND);g.blendFunc(g.ONE,a?g.ONE:g.ONE_MINUS_SRC_ALPHA);g.depthMask(false);f();g.depthMask(true);g.disable(g.BLEND)};
   const plank=side=>{const u=use(PLANK,0);g.uniform1f(u.side,side);g.uniform1f(u.solo,t<65.3?1:0);g.uniform4fv(u.tw,tw);g.uniform2f(u.zz,eye[2]+(t<67.6?y*.75+3:3),eye[2]-60);g.uniform1f(u.fogk,fogk);
    if(side){g.uniform4fv(u.L,La);g.uniform1f(u.done,done)}else{const r=new Float32Array(33),sl=slide(t);for(let i=0;i<33;i++){const q=i-16;r[i]=q===0?478/440+scroll(t)/PT+sl*.9:(q*3.7+40)%11+(q%2?-1:1)*sl*(1+.16*Math.sin(q*2.3))+(q%2?14:0)}g.uniform1fv(u.run,r);tex(PLANK,'all',1,g.TEXTURE_2D,ALL);tex(PLANK,'pg',0,g.TEXTURE_2D_ARRAY,PG.t)}
    g.bindVertexArray(strip.v);g.drawArraysInstanced(g.TRIANGLE_STRIP,0,strip.n,33)};
   const still=0;const dots=mr=>still>0&&soft(0,()=>{const u=use(DOTS,mr);g.uniform4fv(u.tw,tw);g.uniform4fv(u.L,La);g.uniform4f(u.st,Z0+2*D,D,.115*still,.16);g.uniform1f(u.fogk,fogk*.8);g.uniform1f(u.clr,pick);g.bindVertexArray(quad.v);g.drawArraysInstanced(g.TRIANGLE_STRIP,0,4,33*NS)});
   const signs=mr=>soft(0,()=>{const u=use(SIGN,mr);g.bindVertexArray(quad.v);const one=(x,yy,z,ax,ay,w,h,S,mm,dim,al)=>{g.uniform1f(u.al,al);g.uniform4f(u.b,x,yy,z,0);g.uniform4f(u.c,ax,ay,w,h);g.uniform1f(u.m,mm);g.uniform1f(u.dim,dim);tex(SIGN,'B',1,g.TEXTURE_2D,S[1].t);tex(SIGN,'A',0,g.TEXTURE_2D,S[0].t);g.drawArrays(g.TRIANGLE_STRIP,0,4)};
    for(let n=STEPS.length-1;n>=0;n--){const z=zS(n),dz=eye[2]-z,a=TK(n),b=TW+.7+(ZT-z)/WV*.8,pop=E.back(part(t,b,b+.5));if(dz<1.56||pop<=.01)continue;const w=part(t,a-.03,a+.10),j=Math.max(0,1-Math.abs(t-a-.11)/.16),f=t<a-.03?0:Math.exp(-Math.max(0,t-a)*7),q=Math.exp(-Math.max(0,dz-4.4)*.16),nr=cl((dz-1.55)/1.3);
     one(0,.245,z,.5,.5,.44*pop*(1+.26*j),.44*pop*(1+.26*j),DC[n],w,q*(1+1.1*f),nr);one(.36,.02,z,0,0,1500/333*pop,176/333*pop,SG[n],w,q*(1+.6*f),cl((dz-2.6)/.8)*cl((7.4-dz)/2.2))}});
   const rings=()=>{const u=use(RING,0);g.bindVertexArray(quad.v);STEPS.forEach((_,n)=>{const v=part(t,TK(n),TK(n)+.75);if(v<=0||v>=1)return;g.uniform4f(u.b,0,0,zS(n),1.55);g.uniform1f(u.r,.08+.86*E.o3(v));g.uniform4f(u.c,...LANE[16],.9*Math.pow(1-v,1.6));g.drawArrays(g.TRIANGLE_STRIP,0,4)})};
   // the books lie on their backs in the dark, and stand up one pair after the other
   bn=0;const leaves=[],dusk=1-.62*E.sine(part(t,75.9,76.6))-.26*E.sine(part(t,76.9,77.5)),book=(x,z,yaw,lay,a,h,th=.40)=>{const u=part(t,a,a+.62);if(u<=0)return;const pt=(1-stand(u,.42))*1.5708,w=h*BOOKS[lay][0],dm=E.sine(part(t,a,a+.26))*dusk,b=.045,q=(cx,cy,cz,sx,sy,sz,k)=>box(x,0,z,yaw,pt,cx,cy,cz,sx,sy,sz,k,lay,dm,0,0);
     q(0,h/2,th-b/2,w,h,b,0);q(0,h/2,b/2,w,h,b,1);q(-w/2+b/2,h/2,th/2,b,h,th-b*2,2);q(-.015,h/2,th/2,w-.09,h-.10,th-b*2,3)};
   if(t>73.6)for(let k=0;k<6;k++){const z=ZB-1.72*k,a=BA(k);book(-3.4,z,.50,2*k,a,BH);book(3.4,z-.3,-.50,2*k+1,a+.05,BH);book(-6.6,z-1.2,.42,12+2*k,a+.10,3.3);book(6.6,z-.9,-.42,13+2*k,a+.14,3.3)}
   // the last one stands in the middle of the road. it opens, and gets thinner as its pages go by
   if(t>HA){const u=part(t,HA,HA+.7),pt=(1-stand(u,.45))*1.5708,dm=E.sine(part(t,HA,HA+.3)),b=.05,an=2.98*E.io(part(t,TO-.06,TO+.52))*(1-E.in(part(t,TC,TE))),th=lerp(TH0,.13,E.sine(part(t,TO+.15,TC))),
     yw=lerp(lerp(-.42,0,E.io(part(t,TO-.25,TO+.45))),-.30,E.io(part(t,TC-.05,TE))),x0=-BW/2*(1-E.io(part(t,TO-.2,TO+.5))+E.io(part(t,TC-.1,TE))),cy=Math.cos(yw),sy=Math.sin(yw),W=(x,z)=>[(x0+x)*cy+z*sy,ZH+z*cy-x*sy];
    const q=(z,ya,cx,cz,sx,h,sz,k)=>{const o=W(0,z);box(o[0],0,o[1],yw-ya,pt,cx,BH/2,cz,sx,h,sz,k,HL,dm,0,0)};
    q(th-b/2,an,BW/2,0,BW,BH,b,0);q(0,0,BW/2,b/2,BW,BH,b,1);q(0,0,b/2,th/2,b,BH,th-b*2,2);q(0,0,BW/2-.015,th/2,BW-.08,BH-.10,th-b*2,3);
    if(an>.02){const o=W(0,th-b*.6),lid=an-.035,J=j=>{const s0=TO+.10+(TC-TO-.42)*Math.pow(j/NL,.86);return part(t,s0,s0+.34)};let last=-1,next=0;for(let j=0;j<NL;j++){const v=J(j);if(v>=1)last=j;if(v>0)next=j+1}
     const leaf=(a,k,off,l1,l2,in2=.034*cl((a-1.2)/1.6))=>leaves.push([o[0],o[1],yw,Math.min(a,lid),k,off,l1,l2,in2]);leaf(.006,0,.004,next%6,6);leaf(lid,0,0,6,last>=0?(last*5+2)%6:6,.034);
     for(let j=last+1;j<next;j++){const v=J(j);leaf(.006+(lid-.01)*E.sine(v),-1.15*Math.sin(Math.PI*Math.pow(v,.8)),0,j%6,(j*5+2)%6)}}}
   if(bn){g.bindBuffer(g.ARRAY_BUFFER,boxM.ib);g.bufferSubData(g.ARRAY_BUFFER,0,inst,0,bn*16)}
   const books=mr=>{if(!bn)return;const u=use(BOX,mr);g.uniform3fv(u.SC,SC);tex(BOX,'spi',1,g.TEXTURE_2D_ARRAY,SPI.t);tex(BOX,'cov',0,g.TEXTURE_2D_ARRAY,COV.t);g.bindVertexArray(boxM.v);g.drawElementsInstanced(g.TRIANGLES,boxM.n,g.UNSIGNED_SHORT,0,bn);
    if(!leaves.length)return;const l=use(LEAF,mr);tex(LEAF,'tx',0,g.TEXTURE_2D_ARRAY,PAP.t);g.bindVertexArray(leafM.v);for(const[x,z,yw,a,k,off,l1,l2,in2]of leaves){g.uniform4f(l.h,x,.05,z,yw);g.uniform4f(l.l,a,k,off,0);g.uniform4f(l.w,BW-.06,BH-.10,in2,0);g.uniform4f(l.f,l1,l2,1,0);g.drawArrays(g.TRIANGLE_STRIP,0,leafM.n)}};
   if(t<69.2)plank(0);if(t<TW)return;const all=false;
   if(m){books(1);dots(1);if(all)signs(1)}books(0);dots(0);if(all)signs(0)}}})();
/* ═══ one road. it builds itself, hill after hill, up to its sun: first what one can know, and above it what one can do. then the
   world around it changes and the road stays: the hour that comes back, the thing to aim at, the vault, two people who talk,
   a heart, the piece that was missing. the last stretch is made of books ═══
   the numbers here are the film's own seconds. roads.cjs takes the app's own pictures of the paths apart (a/rd) */
const RD=(()=>{const I={},KL=1.1,KS=1.4,FAR=['skill.people','skill.talk','skill.money','skill.focus','life','space','food','sport'],HY=[472,518,572,636,709,780,862,956],HC=[];
 const pic=u=>new Promise((r,x)=>{const i=new Image();i.onload=()=>i.decode().then(()=>r(i),x);i.onerror=()=>x(Error(u));i.src='a/rd/'+u});
 const sheet=(w,h,f)=>{const c=document.createElement('canvas');c.width=w;c.height=h;f(c.getContext('2d'));return c};
 // the line of a hill that stands at y
 const wave=(y,k)=>{const a=(y-400)*.085,p=new Path2D();p.moveTo(-10,1300);for(let i=0;i<=96;i++){const u=i/96*1920,d=(u-960)/960;p.lineTo(u,y+a*(Math.sin(d*3.1+k*2.1)*.9+Math.sin(d*6.3+k*1.3)*.35)-a*(Math.sin(k*2.1)*.9+Math.sin(k*1.3)*.35)+d*d*a*.6)}p.lineTo(1930,1300);p.closePath();return p};
 // whatever f draws, on a hill: it throws a shade on what is behind it, and its edge is lit
 const hill=(g,y,k,f)=>{const p=wave(y,k),q=Math.max(.5,y/700);g.save();g.shadowColor='rgba(0,0,0,.75)';g.shadowBlur=34*q;g.shadowOffsetY=-10*q;g.fillStyle='#000';g.fill(p);g.restore();
  g.save();g.clip(p);f();const l=g.createLinearGradient(0,y-20,0,y+150);l.addColorStop(0,'rgba(255,244,220,.20)');l.addColorStop(.35,'rgba(255,244,220,.05)');l.addColorStop(1,'rgba(0,0,0,.0)');g.fillStyle=l;g.fillRect(0,0,1920,1080);g.restore();
  g.save();g.lineWidth=2.4*q;const e=g.createLinearGradient(0,0,1920,0);e.addColorStop(.1,'rgba(255,246,225,0)');e.addColorStop(.5,'rgba(255,246,225,.6)');e.addColorStop(.9,'rgba(255,246,225,0)');g.strokeStyle=e;g.stroke(p);g.restore()};
 // the same for a ground that arrives: it is cut apart, because above its own hills one must go on seeing the sky
 let O=null;const roll=(g,y,k,f)=>{O??=sheet(1920,1080,()=>{}).getContext('2d');const p=wave(y,k),q=Math.max(.5,y/700);O.setTransform(1,0,0,1,0,0);O.globalCompositeOperation='source-over';O.clearRect(0,0,1920,1080);f(O);O.globalCompositeOperation='destination-in';O.fillStyle='#000';O.fill(p);O.globalCompositeOperation='source-atop';
  const e=O.createLinearGradient(0,0,1920,0);e.addColorStop(.1,'rgba(255,246,225,0)');e.addColorStop(.5,'rgba(255,246,225,.6)');e.addColorStop(.9,'rgba(255,246,225,0)');O.strokeStyle=e;O.lineWidth=5*q;O.stroke(p);g.save();g.shadowColor='rgba(0,0,0,.75)';g.shadowBlur=34*q;g.shadowOffsetY=-10*q;g.drawImage(O.canvas,0,0);g.restore()};
 // the frames of the running road: the second of the first one, and how many there are
 const RUN={life:[40.6,64],focus:[42.1,64],money:[43.6,46],talk:[44.6,60],people:[46.1,60],critical:[47.6,70]},got=new Map(),road=(w,t)=>{const[a,n]=RUN[w],u=`${w}/r${String(Math.round(cl((t-a)*30,0,n-1))).padStart(3,'0')}.webp`;if(!got.has(u)){got.set(u,pic(u));if(got.size>40)got.delete(got.keys().next().value)}return got.get(u)};
 const SV={life:460,focus:446,money:462,talk:442,people:402,critical:468},SKY=['life','focus','money','talk','people','critical'];
 return{async load(){await Promise.all([...SKY.flatMap(w=>['sky.jpg','land.webp','sun.webp'].map(f=>[w,f])),['money','spin.webp'],['talk','him.webp'],['talk','her.webp'],['culture','land.webp'],['culture','road.webp'],['culture','near.webp'],['focus','arrow.webp'],['critical','piece.webp'],...FAR.map(i=>['hero',i+'.jpg'])].map(async([w,f])=>{(I[w]??={})[f.replace(/\.\w+$/,'')]=await pic(w+'/'+f)}));
   FAR.forEach((n,k)=>HC[k]=sheet(1920,1080,g=>hill(g,HY[k],k+1,()=>{const im=I.hero[n];g.drawImage(im,(1920-im.naturalWidth)/2,0);const l=g.createLinearGradient(0,HY[k]-20,0,HY[k]+150);l.addColorStop(0,'rgba(0,0,0,0)');l.addColorStop(1,'rgba(0,0,0,.34)');g.fillStyle=l;g.fillRect(0,0,1920,1080)})));
   const vig=(f)=>sheet(960,540,g=>{g.scale(.5,.5);f(g);g.fillRect(0,0,1920,1080)});
   I.v0=vig(g=>{const v=g.createRadialGradient(960,470,160,960,470,1060);v.addColorStop(0,'rgba(0,0,0,0)');v.addColorStop(.42,'rgba(0,0,0,.18)');v.addColorStop(.75,'rgba(0,0,0,.72)');v.addColorStop(1,'#000');g.fillStyle=v});
   I.v1=vig(g=>{g.save();g.translate(960,454);g.scale(1,929/1152);const v=g.createRadialGradient(0,0,0,0,0,1152);v.addColorStop(0,'rgba(0,0,0,0)');v.addColorStop(.16,'rgba(0,0,0,0)');v.addColorStop(.58,'rgba(0,0,0,.50)');v.addColorStop(.98,'#000');g.fillStyle=v;g.fillRect(-960,-700,1920,1700);g.restore();g.fillStyle='rgba(0,0,0,0)'})},
  I,HC,HY,roll,road,SV,SKY,KL,KS}})();
((tick,scene,inn,out,tl,clip,small)=>{
const A=38.8,Z=50.35,s=scene(A,Z,'none'),cv=el(s,'<canvas width="1920" height="1080" style="display:block"></canvas>','position:absolute;inset:0').firstChild,g=cv.getContext('2d'),{I,HC,HY,roll,road,SV,SKY:W,KL,KS}=RD;
const AT=[41,42.5,44,45,46.5,48],BOOK=49.5,LAST=W.length-1,LIFE=4;                                // the beat on which each world is there
// the small marks, as the app draws them: two hues, the ink, the lines, the dots
const MARK={Focus:['#FFD500','#FF9F0A',1,'M'+[0,1,2,3].map(i=>{const q=a=>[11+8.2*Math.cos(a),11+8.2*Math.sin(a)].map(v=>v.toFixed(2)).join(' ');return q(i*Math.PI/2+.3)+'A8.2 8.2 0 0 1 '+q((i+1)*Math.PI/2-.3)}).join('M'),[[11,11,2.4]]],'Money and saving':['#FFD000','#FF9F0A',1,'M4.3 6H17.7A1.8 1.8 0 0 1 19.5 7.8V14.2A1.8 1.8 0 0 1 17.7 16H4.3A1.8 1.8 0 0 1 2.5 14.2V7.8A1.8 1.8 0 0 1 4.3 6ZM13.4 11A2.4 2.4 0 1 1 8.6 11A2.4 2.4 0 1 1 13.4 11Z',[[5.8,11,.75],[16.2,11,.75]]],Communication:['#00C2E0','#2F7BFF',0,'M3 19.2L4.3 14.9A8.2 8.2 0 1 1 7.6 18.1Z'],'Understanding people':['#8E5CFF','#FF5CB8',0,'M11.7 7.4A3.3 3.3 0 1 1 5.1 7.4A3.3 3.3 0 1 1 11.7 7.4ZM2.2 18.4C2.2 11.8 14.6 11.8 14.6 18.4M14.4 4.12A3.3 3.3 0 0 1 14.4 10.68M16.4 13.9C18.6 14.5 19.8 16 19.8 18.4'],'Critical thinking':['#3A5BFF','#7A4DFF',0,'M16.4 9.6A6.8 6.8 0 1 1 2.8 9.6A6.8 6.8 0 1 1 16.4 9.6ZM14.6 14.6L19.6 19.6'],Life:['#FFC29C','#FFC29C',1],Space:['#2B5CFF','#2B5CFF',0],Food:['#FF7A1A','#FF7A1A',1],Sport:['#AAFF00','#AAFF00',1]};
// beside the road, each on its hill: from the farthest to the nearest, where it stands and how large
const SIGN=[['Understanding people',1052,484,25],['Communication',866,536,28],['Money and saving',1096,592,31],['Focus',786,660,33],['Life',870,730,35],['Space',1220,798,38],['Food',1232,922,41],['Sport',746,999,44]];
const sign=([n,x,y,r],u)=>{if(u<=0)return;const m=MARK[n],q=m[3]?22:24;g.save();g.translate(x,y+r);g.fillStyle='rgba(0,0,0,.38)';g.beginPath();g.ellipse(0,r*.10,r*.95*u,r*.2*u,0,0,7);g.fill();g.translate(0,-r*u);g.scale(u,u);
 const l=g.createLinearGradient(-r,-r,r,r);l.addColorStop(0,m[0]);l.addColorStop(1,m[1]);g.fillStyle=l;g.beginPath();g.arc(0,0,r,0,7);g.fill();const k=r*1.21/q;g.scale(k,k);g.translate(-q/2,-q/2);g.strokeStyle=g.fillStyle=m[2]?'#15130F':'#fff';g.lineWidth=m[3]?1.6:2;g.lineCap=m[3]?'butt':'round';g.lineJoin=m[3]?'miter':'round';g.stroke(new Path2D(m[3]||ICONS[n]));for(const[a,b,c]of m[4]||[]){g.beginPath();g.arc(a,b,c,0,7);g.fill()}g.restore()};
// the lens: u,v of the picture stand at x,y; s pixels a unit. it goes on along the road, and at the end dives on to it
const cs=smooth([39,.83],[40.55,.855],[41.12,1.05],[49.4,1.21]),cy=smooth([39,431],[40.55,431],[41.12,415],[49.4,418]);
const kick=t=>AT.reduce((v,a)=>v+(t>a?.022*Math.exp(-7*(t-a)):0),0);
const cam=t=>{const e=E.io(part(t,BOOK,50.2)),q=e*e*.35+e*.65;return{u:lerp(400,412,q),v:lerp(520,1090,q),x:960,y:lerp(cy(t),600,q),s:cs(t)*(1+kick(t))*Math.pow(2.55,e)}};
const put=(im,c,x0,y0,k,G=g)=>G.drawImage(im,c.x+(x0-c.u)*c.s,c.y+(y0-c.v)*c.s,im.naturalWidth/k*c.s,im.naturalHeight/k*c.s);
// the hour that went by on the phone goes back: one minute to ten, and then nine again
const MIN=t=>lerp(59,0,E.io(part(t,41.2,42.2))),HIT=43,LOCK=44.5,BEAT=[47,47.18,47.5,47.68],CLICK=49,hitAt={focus:HIT,money:LOCK,critical:CLICK},size={life:1,focus:.92,money:.92,talk:.92,people:.80,critical:.94};
const sun=(w,c,t,fx,dy=0)=>{const V=SV[w],hit=hitAt[w],b=(hit&&t>hit?1+.055*Math.exp(-9*(t-hit))*Math.cos(26*(t-hit)):1)+(w==='people'?BEAT.reduce((v,a,i)=>v+(t>a?(i%2?.11:.075)*Math.sin(Math.PI*Math.min(1,(t-a)/.17)):0),0):0);
 g.save();g.translate(c.x+(400-c.u)*c.s,c.y+(V-c.v)*c.s+dy);g.scale(c.s*fx*b*size[w],c.s*b*size[w]);const sp=(im,x0,y0,k=KS)=>g.drawImage(im,x0-400,y0-V,im.naturalWidth/k,im.naturalHeight/k);
 sp(I[w].sun,180,230);
 if(w==='life'){const m=MIN(t),hand=(a,l,wd)=>{g.beginPath();g.moveTo(0,0);g.lineTo(Math.sin(a)*l,-Math.cos(a)*l);g.lineWidth=wd;g.lineCap='round';g.strokeStyle='#3A1018';g.stroke()};hand((9+m/60)/12*2*Math.PI,70,12);hand(m/60*2*Math.PI,106,8);g.fillStyle='#FF5B3A';g.beginPath();g.arc(0,0,13,0,7);g.fill()}
 if(w==='focus'&&t>HIT-.22){const d=1150*(1-part(t,HIT-.22,HIT)),q=t>HIT?.085*Math.exp(-7*(t-HIT))*Math.sin(44*(t-HIT)):0,a=-38*Math.PI/180;g.translate(Math.cos(a)*d,Math.sin(a)*d);g.rotate(q);sp(I.focus.arrow,360,230)}
 if(w==='money'){const q=t>LOCK?.05*Math.exp(-8*(t-LOCK))*Math.sin(40*(t-LOCK)):0;g.rotate(-4.19*(1-E.io(part(t,44.02,LOCK)))+q);sp(I.money.spin,280,340)}
 if(w==='critical'){const e=E.in(part(t,CLICK-.34,CLICK)),f=1-e,bob=7*Math.sin(t*3.1)*f;g.save();g.translate(lerp(196,41.6,e),lerp(-128,-41.6,e)+bob);g.rotate((24+3*Math.sin(t*2.3))*f*Math.PI/180);g.translate(-41.6,41.6);sp(I.critical.piece,360,350);g.restore();
  const l=t>CLICK?Math.exp(-7*(t-CLICK)):0;if(l>.02){const r=g.createRadialGradient(41.6,-41.6,10,41.6,-41.6,250);r.addColorStop(0,`rgba(255,250,232,${.9*l})`);r.addColorStop(1,'rgba(255,250,232,0)');g.fillStyle=r;g.fillRect(-220,-300,520,520)}}
 g.restore();
 // two people come up from behind the hills, one after the other, and look at each other
 if(w==='talk')[['him',20,178,-122,44.96,1],['her',400,604,118,45.2,-1]].forEach(([n,x0,ax,dx,a,d])=>{const u=E.back(part(t,a,a+.34))*(1-E.in(part(t,46.28,46.46))),im=I.talk[n],k=.7*c.s/1.2,nod=.02*Math.sin((t-a)*7)*d;if(u<=0)return;g.save();g.translate(c.x+(400+dx-c.u)*c.s,c.y+(572-c.v)*c.s+(1-u)*330);g.rotate(nod);g.scale(k,k);g.drawImage(im,(x0-ax)*1.2,(180-572)*1.2);g.restore()})};
const sky=(w,c,al=1)=>{if(al<=0)return;g.globalAlpha=al;put(I[w].sky,c,-780,0,KL);g.globalAlpha=1};
// the sun turns over on the beat, as a card does: on its back there is the sun of the next world
const turn=(p,w,c,t,a,dy=0)=>{const b=E.io(part(t,a-.16,a+.20)),f=Math.cos(Math.PI*b);sun(b<.5?p:w,c,t,Math.abs(f),dy)};
tick(A,Z,async t=>{const c=cam(t),first=t<41.3,n=first?0:Math.max(0,AT.findLastIndex(a=>t>=a-.45)),use=first?['critical','life']:n?[W[n-1],W[n]]:['life'],R=Object.fromEntries(await Promise.all(use.map(async w=>[w,await road(w,t)])));
 g.setTransform(1,0,0,1,0,0);g.clearRect(0,0,1920,1080);
 const ground=(w,G=g)=>{put(I[w].land,c,-780,0,KL,G);put(R[w],c,60,500,KL,G)};
 if(first){ // it builds itself: six hills a beat, from the nearest to the farthest, and then the sun. then we go: the near ones run under us
  sky('critical',c,E.sine(part(t,39.62,40.1)));sky('life',c,part(t,40.90,41.14));const r=part(t,39.66,40.16);if(r>0)turn('critical','life',c,t,41,340*(1-E.back(r)));
  const f=part(t,39.60,39.95);if(f>0){g.save();g.translate(0,110*(1-E.back(f)));ground('critical');g.restore()}
  const N=HY.length-1;for(let k=0;k<=N;k++){const a0=38.86+(N-k)/12,a=part(t,a0,a0+.38);if(a<=0||k<LIFE&&t>41.06)continue;if(k===LIFE&&t>40.66){const y=lerp(HY[k],300,E.io(part(t,40.66,41.08)));y<=300?ground('life'):roll(g,y,2,G=>ground('life',G));continue}
   const v=k>LIFE?part(t,40.62+.035*(N-k),40.96+.035*(N-k))**2.2:0;if(v>=1)continue;const z=c.s/.83*(1+1.5*v),dy=((HY[k+1]??1100)-HY[k]+70)*(1-(k===N?E.out(a):E.back(a)))+760*v;
   g.save();g.translate(960,cy(t)+dy);g.scale(z,z);g.translate(-960,-431);g.drawImage(HC[k],0,0);if(k!==LIFE||t<40.64)sign(SIGN[k],E.back(part(t,a0+.15,a0+.43)));g.restore()}}
 else{const w=W[n],p=W[n-1],a=AT[n],y=n?lerp(1180,300,E.io(part(t,a-.40,a+.02))):300;
  // the new ground has run from our feet to the horizon by the time the sky and the sun change
  if(n){sky(p,c);sky(w,c,part(t,a-.10,a+.14));turn(p,w,c,t,a)}else{sky(w,c);sun(w,c,t,1)}
  if(y>300)ground(p);y<=300?ground(w):y<1170&&roll(g,y,n+2,G=>ground(w,G))}
 if(t>BOOK-.1){const y=lerp(1180,240,E.io(part(t,BOOK-.1,BOOK+.34))),f=G=>{put(I.culture.land,c,-780,0,KL,G);put(I.culture.road,c,60,500,KL,G);if(c.s>1.5)put(I.culture.near,c,60,760,2.4,G)};y<=240?f(g):roll(g,y,5,f)}
 const v=part(t,40.7,41.1);g.globalAlpha=1-v;if(v<1)g.drawImage(I.v0,0,0,1920,1080);g.globalAlpha=v;if(v)g.drawImage(I.v1,0,0,1920,1080);g.globalAlpha=1;show(cv,1-E.sine(part(t,49.96,50.3)))});
// what is said on its two sides. only what changes changes
const L=(x,a,b,q=222,d=.5)=>{const e=H(s,x,0,262,112,`left:auto;right:${960+q}px`);inn(e,a,{s:.06,d,y:54});tl.to(e,{opacity:0,duration:.1},b)},Q=(x,a,b,q=222,d=.5)=>{const e=H(s,x,960+q,262,112);inn(e,a,{s:.06,d,y:54});tl.to(e,{opacity:0,duration:.1},b)};
L('Pick',39.55,40.84,262);Q('a path.',39.80,40.84,262);
L('Take back',40.98,44.86);Q('your time.',41.08,42.36);Q('your attention.',42.48,43.86);Q('your money.',43.96,44.86,222,.36);
L('Choose',44.94,46.36,262,.4);Q('your words.',45.04,46.36,262,.4);L('Read',46.44,47.86,222,.4);Q('the room.',46.54,47.86,222,.4);
L('Make up',47.96,49.52);Q('your own mind.',48.06,49.52);
// its name at the top, with its mark
const FLY=[-44.8,674.4];   // from its hill to the top
const mark=n=>{const m=MARK[n];if(!m[3])return`<svg viewBox="0 0 24 24" width="46" height="46" fill="none" stroke="#15130F" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="${ICONS[n]}"/></svg>`;const k=m[2]?'#15130F':'#fff';return`<svg viewBox="0 0 22 22" width="46" height="46" fill="none" stroke="${k}" stroke-width="1.5"><path d="${m[3]}"/>${(m[4]||[]).map(([x,y,r])=>`<circle cx="${x}" cy="${y}" r="${r}" fill="${k}" stroke="none"/>`).join('')}</svg>`};
['Life','Focus','Money and saving','Communication','Understanding people','Critical thinking'].forEach((n,i)=>{const a=AT[i]-.02,b=(AT[i+1]??BOOK)-.1,m=MARK[n],e=el(s,`<span style="display:inline-flex;align-items:center;gap:20px"><i style="width:76px;height:76px;border-radius:50%;display:grid;place-items:center;background:linear-gradient(135deg,${m[0]},${m[1]})">${mark(n)}</i><b style="font-weight:600">${n}</b></span>`,'position:absolute;left:0;width:1920px;top:28px;text-align:center;font:600 46px Figtree;letter-spacing:-.01em;color:#F2F1EC');
 const[d,nm]=e.firstChild.children;tl.to(e,{opacity:0,duration:.08},b);if(i){tl.fromTo(e,{y:18,opacity:0},{y:0,opacity:1,duration:.24,ease:'snap'},a);tl.fromTo(d,{scale:.4},{scale:1,duration:.4,ease:'back.out(2.2)'},a);return}
 // the first one comes from its hill
 tl.fromTo(e,{opacity:0},{opacity:1,duration:.001},40.64);tl.fromTo(d,{x:FLY[0],y:FLY[1],scale:.953},{x:0,y:0,scale:1,duration:.38,ease:'power2.inOut'},40.64);tl.fromTo(nm,{opacity:0,x:-14},{opacity:1,x:0,duration:.24,ease:'snap'},a)});
})(...moved(6));

((tick,scene,inn,out,tl,clip,small)=>{
/* ═══ the books, and the hour again. the numbers here are twenty-four seconds more than the film's ═══ */
{const s=scene(73.9,79.3,'none'),out2=(e,a)=>tl.to(e,{opacity:0,duration:.16},a);
 // the books
 const w2=H(s,'Big books.',null,96,152);inn(w2,74.0,{s:.10,d:.5});out2(w2,75.26);
 const pl=[['read','#f2f1ec',1002],['listen','#1b1b1a',786]].map(([i,c,w],k)=>el(s,`<img src="a/pg/${i}.png" style="height:92px;display:block">`,`left:${k?1000:396}px;top:930px;width:${k?524:568}px;height:92px;background:${c}`,'pill'));
 tick(75.6,77.4,t=>pl.forEach((e,k)=>{const a=75.86+.12*k,u=E.back(part(t,a,a+.42)),d=k?0:.07*Math.sin(Math.PI*part(t,76.86,77.10));tr(e,`translateY(${(1-u)*60}px) scale(${1-d})`);show(e,part(t,a,a+.12)*(1-part(t,77.02,77.18)))}));
 FINGER(s,75.6,77.4,[[()=>[1180,1240],()=>[760,985],76.24,76.78,76.96,77.06]],tick);
 // the clock of the first scene, from the same minute
 const ck=el(s,'9:04','left:0;width:1920px;text-align:center;top:48px;font-size:196px;letter-spacing:.012em;font-variant-numeric:tabular-nums;color:#fff','h');
 tick(76,79.2,t=>{const m=Math.round(15*part(t,REST.TO+.16,REST.TC+.04)),e=E.out(part(t,77.05,77.6));ck.textContent=`9:${String(4+m).padStart(2,'0')}`;show(ck,part(t,77.05,77.25)*(1-part(t,79,79.12)));tr(ck,`translateY(${(1-e)*-40}px)`)});
 }

})(...moved(-18));
/* ═══ your journey: the app's own sun, a ring for every level. it comes out of the book that has just shut, and at the end takes its place on the page.
   the numbers here are twenty-eight seconds less than the film's ═══ */
const SUNF=[.1759,.0019,.0002,.0476,0,0];   // the score in the sun: size, spacing and place of its digits and of its two words, for a sun one wide
((tick,scene,inn,out,tl,clip,small)=>{
const JRN=via([[34.55,.95,494,E.glide],[36.5,.95,1336,E.glide],[40.5,.95,2216,E.glide]]),OFF=42.5;
{const s=scene(32.9,43.02,'none'),D=device(s);D.ov.style.zIndex=2;D.ov.querySelector('.tm').textContent='9:19';
 const J=el(D.sn,'<img src="a/pg/journey.jpg" style="position:absolute;left:0;top:0;width:440px;height:2940px">','position:absolute;left:0;top:0;width:440px;height:2940px'),next=el(J,'','position:absolute;left:0;top:2702px;width:440px;height:238px;background:#000'),hole=el(J,'','position:absolute;left:74px;top:113px;width:292px;height:292px;border-radius:50%;background:#000'),well=el(J,'','position:absolute;left:60px;top:1452px;width:320px;height:308px;background:#000'),AWAY=t=>E.sine(part(t,37.42,37.72))*(1-E.sine(part(t,40.02,40.34)));
 el(D.sn,'','position:absolute;left:0;top:0;width:440px;height:74px;background:linear-gradient(180deg,rgba(0,0,0,.94) 46%,rgba(0,0,0,0))');
 // it is put to sleep, as one does with a phone: the picture goes first, then the metal
 tick(32.9,43.02,t=>{D.at(1400,84+1130*(1-E.out(part(t,33.0,33.75))),800/440);show(hole,t<33.76?1:0);tr(J,`translateY(${-JRN(t)}px)`);const on=1-AWAY(t);show(well,t>37.38&&t<40.36?1:0);show(D.sn,1-part(t,OFF,OFF+.07));show(D.ov,on*part(t,33.42,33.7)*(1-part(t,OFF,OFF+.07)));show(D.o,on*(1-E.sine(part(t,OFF+.12,OFF+.44))))});
 // the phone comes out of the dark at the foot of the picture, instead of being cut by its edge
 const f=el(s,'','position:absolute;left:0;top:1000px;width:1920px;height:80px;background:linear-gradient(180deg,rgba(0,0,0,0),#000 78%);z-index:3');tick(32.9,43.02,t=>show(f,part(t,33.0,33.5)));
 // what the page holds, said beside it
 const w=(x,a,b,Z=124,y=411)=>{const e=H(s,x,130,y,Z);inn(e,a,{s:.06,d:.5});tl.to(e,{opacity:0,y:-26,duration:.2,ease:'power2.in'},b)};
 w('How far|you’ve come.',33.55,34.74);w('What|you’re training.',35.0,36.72);w('What|you know.',37.0,40.66);w('68% sure.',41.0,42.74,152,374);w('56% right.',41.5,42.74,152,540);
 // the app's own wheel of the twenty-one subjects comes out of the page, empties, and fills again one subject after the other
 const cv=el(s,'<canvas width="1920" height="1080"></canvas>','position:absolute;inset:0;z-index:4').firstChild,g=cv.getContext('2d'),N=21,F0=38.0,ST=.05,
  WH=[['Economics','#FFE600',.82,1],['Sport','#AAFF00',.31,1],['Nature','#00D84A',.74,1],['Science','#00E8A0',.45,1],['Maths','#0F9D6E',0,0],['Language','#00DEDE',.39,1],['Technology','#00A6FF',.69,1],['Space','#2B5CFF',1,0],['Philosophy','#4B6BFF',.5,0],['Cinema','#6C35FF',.53,0],['Psychology','#9B5CFF',.9,0],['Music','#BE35FF',.36,0],['Weird facts','#E43CFF',.36,0],['Art','#FF00A8',.42,0],['Pop culture','#FF3C82',.59,0],['Human body','#FF2C60',.78,0],['Medicine','#FF3530',.55,0],['Food','#FF7A1A',.47,0],['History','#FFB000',.95,1],['Life','#FFC29C',.27,1],['Thinking','#F2F1EC',.67,1]],IP=WH.map(w=>new Path2D(ICONS[w[0]]));
 tick(37.36,40.4,t=>{g.clearRect(0,0,1920,1080);if(t<37.38||t>=40.36)return;const e=E.io(part(t,37.4,37.95))*(1-E.io(part(t,39.85,40.36))),X=lerp(1400,1294,e),Y=lerp(84+(1606-1336)*800/440,544,e),R=lerp(206.4,312,e),big=part(e,.8,1);
  const P=(i,r)=>[X+Math.sin(i/N*2*Math.PI)*r,Y-Math.cos(i/N*2*Math.PI)*r],at=i=>F0+ST*i,val=i=>{const b=WH[i][2];return t<F0-.05?b*(1-E.io(part(t,37.42,37.80))):b*E.back(part(t,at(i)-.03,at(i)+.30))},path=f=>{g.beginPath();for(let i=0;i<N;i++){const q=P(i,f(i));i?g.lineTo(...q):g.moveTo(...q)}g.closePath()};
  g.lineWidth=R*.0052;g.strokeStyle='#2b2b28';for(const q of[.25,.5,.75,1]){path(()=>R*q);g.stroke()}for(let i=0;i<N;i++){g.beginPath();g.moveTo(X,Y);g.lineTo(...P(i,R));g.stroke()}
  const c=g.createConicGradient(-Math.PI/2,X,Y);WH.forEach((w,i)=>c.addColorStop(i/N,w[1]));c.addColorStop(1,WH[0][1]);path(i=>Math.max(0,val(i))*R);g.globalAlpha=.72;g.fillStyle=c;g.fill();g.globalAlpha=1;g.strokeStyle='#fff';g.lineWidth=R*.0168;g.lineJoin='round';g.stroke();
  // the hand that goes round
  const u=(t-F0)/ST;if(u>-.5&&u<N+3){const a=Math.min(u,N)/N*2*Math.PI,l=g.createLinearGradient(X,Y,X+Math.sin(a)*R,Y-Math.cos(a)*R),k=.9*part(u,-.5,.5)*(1-part(u,N,N+3));l.addColorStop(0,'rgba(255,255,255,0)');l.addColorStop(1,`rgba(255,255,255,${k})`);g.strokeStyle=l;g.lineWidth=5;g.beginPath();g.moveTo(X,Y);g.lineTo(X+Math.sin(a)*R*1.07,Y-Math.cos(a)*R*1.07);g.stroke()}
  for(let i=0;i<N;i++){const[,col,,dk]=WH[i],[x,y]=P(i,val(i)*R),[a,b]=P(i,R*1.203),on=t<F0-.05?1-.66*part(t,37.5,37.8):lerp(.34,1,part(t,at(i)-.02,at(i)+.06)),pop=t<F0-.05?1:1+.30*Math.sin(Math.PI*part(t,at(i)-.02,at(i)+.24)),r=R*.108*pop;
   g.fillStyle=col;g.beginPath();g.arc(x,y,R*.036,0,7);g.fill();g.globalAlpha=on;g.beginPath();g.arc(a,b,r,0,7);g.fill();g.save();g.translate(a,b);g.scale(r/21.6,r/21.6);g.translate(-12,-12);g.strokeStyle=dk?'#10100c':'#fff';g.lineWidth=1.9;g.lineCap='round';g.stroke(IP[i]);g.restore();
   const nm=big*(t<F0-.05?0:part(t,at(i)-.02,at(i)+.08));if(nm>0){const sn=Math.sin(i/N*2*Math.PI),cs=Math.cos(i/N*2*Math.PI);g.globalAlpha=nm;g.fillStyle='#F2F1EC';g.font='600 30px Figtree';g.textAlign=i?sn>0?'left':'right':'center';g.textBaseline='alphabetic';g.fillText(WH[i][0],a+sn*58,b+10-cs*(54-24*Math.abs(sn)))}g.globalAlpha=1}})}
{const s=scene(27.0,33.9,'none'),dark=el(s,'','position:absolute;inset:0;background:#000'),cv=el(s,'<canvas width="1920" height="1080"></canvas>','position:absolute;inset:0').firstChild,g=cv.getContext('2d'),SW=286*800/440,SY=84+(259+50)*800/440;
 const LV=[['Curiosity',0],['Observation',25],['Method',75],['Judgement',150],['Insight',250],['Discernment',375],['Acumen',536]],C=['#FFA62B','#FF6A3D','#F0347F','#B02BD0','#6E3AFF','#2456F5'],TL=i=>29+.5*i;
 const dk=(h,k)=>'rgb('+[1,3,5].map(i=>Math.round(parseInt(h.slice(i,i+2),16)*(1-k)))+')';
 // the two dots of the clock over the book (where they stand on the stage, and their radius): the minutes that have gone by are what the score is made of
 const DOTS=[920.5,151.75,206.86,14.72],fill=(x,y,r,c)=>{g.fillStyle=c;g.beginPath();g.arc(x,y,Math.max(0,r),0,7);g.fill()};
 tick(27.0,33.9,t=>{show(dark,t<27.5?E.sine(part(t,27.04,27.46)):0);g.clearRect(0,0,1920,1080);if(t>=33.76)return;
  // they stay lit when its figures go, run into one, and fall to the middle on the beat. there they open
  if(t<27.5){const m=E.in(part(t,27.05,27.21)),f=part(t,27.19,27.5)**2,w=part(t,27.1,27.42),c=`rgb(255,${lerp(255,224,w)},${lerp(255,122,w)})`,[x,y0,y1,r]=DOTS,y=(y0+y1)/2;for(const q of[-1,1])fill(lerp(x,960,f),lerp(y,540,f)+q*(y1-y0)/2*(1-m),lerp(r,r*Math.SQRT2,m),c);return}
  const z=lerp(DOTS[3]*Math.SQRT2/120,1,E.back(part(t,27.5,28.08))),a=E.io(part(t,28.2,28.95)),b=E.io(part(t,33.0,33.7)),X=lerp(960,1400,a),Y=lerp(540,SY,b),W=lerp(lerp(600,910,a),SW,b)*z,rad=i=>W*(.2+.3*i/6),disc=(r,c)=>fill(X,Y,r,c);
  for(let i=6;i>=1;i--){const wait=E.sine(part(t,27.72+.06*i,28.12+.06*i));if(wait>0){g.globalAlpha=wait;disc(rad(i),dk(C[i-1],i%2?.84:.87));g.globalAlpha=1}}
  for(let i=6;i>=1;i--){const u=t-TL(i);if(u<=0)continue;disc(lerp(rad(i-1),rad(i),E.back(part(u,0,.42))),C[i-1])}
  for(let i=1;i<7;i++){const l=part(t,TL(i)+.06,TL(i)+.78);if(l<=0||l>=1)continue;const e=E.o3(l);g.globalAlpha=.5*(1-e);g.strokeStyle=C[i-1];g.lineWidth=W*.09*(1-e);g.beginPath();g.arc(X,Y,rad(i)+W*.22*e,0,7);g.stroke();g.globalAlpha=1}
  disc(rad(0),'#FFE07A');let sc=0;LV.forEach(([,p],i)=>{if(i)sc=lerp(sc,p,E.o3(part(t,TL(i),TL(i)+.42)))});
  // set as the page sets it, so that nothing moves when one takes the place of the other
  g.globalAlpha=part(t,27.62,27.8);g.fillStyle='#3A0E2E';g.textAlign='center';g.textBaseline='alphabetic';g.font=`600 ${W*SUNF[0]}px Fraunces`;g.letterSpacing=W*SUNF[1]+'px';g.fillText(Math.round(sc),X+W*SUNF[2],Y+W*.0297);g.font=`600 ${W*SUNF[3]}px Figtree`;g.letterSpacing=W*SUNF[4]+'px';g.fillText('Astute score',X+W*SUNF[5],Y+W*.1014);g.globalAlpha=1});
 const a=H(s,'Your journey.',130,318,72,'color:#a9a79f');inn(a,28.3,{s:.08,d:.5});const gone=(e,t,d=.2)=>tl.to(e,{opacity:0,duration:d},t);
 LV.forEach(([n],i)=>{const e=H(s,n+'.',130,426,122);inn(e,TL(i)-.02,{d:.42,y:64});gone(e,i<6?TL(i+1)-.10:33.0,i<6?.09:.22)});gone(a,33.0,.22)}
})(...moved(34));
((tick,scene,inn,out,tl,clip,small)=>{
/* ═══ the picture in depth: from the moment the glass is about to open, to the last book ═══ */
window.GLS=async(t,k,n,M,shut)=>{await PHONE(t,k,n,M,shut);const on=t>=36&&t<39.72||t>=49.9&&t<55.5;GL.cv.style.display=on?'block':'none';if(on)return GL.frame(t,k,n,M,shut,ts=>REST.draw(ts+(ts<45?28:24)))};
/* ═══ the hour of the start, and what became of a quarter of it. the numbers here are four seconds less than the film's ═══ */
{const s=scene(66.98,69),w=H(s,'Fifteen minutes *went* *by.*',null,455,150,'color:#fff');inn(w,67.0,{s:.08,d:.5});tl.to(w,{opacity:0,duration:.22},68.66)}
/* ═══ the same question as at the start, and another answer ═══ */
{const s=scene(68.9,73.02),a=H(s,'Name one thing|you learned.',null,230,150);inn(a,69.1,{s:.08});tl.to(a,{opacity:0,y:-30,duration:.26,ease:'power2.in'},72.66);
 const say='Which subject?',at=typing(say,69.98,70.5,5);window.ONEK=at.map(x=>x+4);answer(s,say,at,69.6,72.66,68.9,73.02,tick)}
/* ═══ the letter, the name ═══ */
{const s=scene(72.98,DUR-3),D1=DUR-3,m=el(s,'<i style="position:absolute;inset:0;border-radius:23%;background:linear-gradient(180deg,#2b2b2e,#151517 62%);box-shadow:inset 0 3px 1px -1px rgba(255,255,255,.30),inset 0 0 0 2px rgba(255,255,255,.10)"></i><img src="a/mark-a.png" style="position:absolute;left:50%;top:50%;height:64.6%;transform:translate(-50%,-50%)">','position:absolute;left:627px;top:207px;width:666px;height:666px');
 tick(72.98,D1,t=>{const a=E.back(part(t,73.0,73.5)),e=E.io(part(t,73.62,74.32));show(m,part(t,73.0,73.12));tr(m,`translateY(${-250*e}px) scale(${lerp(.62,1,a)*lerp(.80,.45,e)})`)});
 const n=H(s,'Astute',null,475,190,'line-height:1.2');inn(n,74.0);const l=H(s,'Don’t just be sure. Be astute.',null,712,60,'color:#e6e2d8');inn(l,74.9,{s:.06});
 ['app-store','google-play'].forEach((b,i)=>{const d=el(s,`<svg width="100%" height="100%" style="position:static;display:block"><use href="#badge-${b}"/></svg>`,`position:absolute;left:${[624,978][i]}px;top:868px;width:318px;height:94px`);tl.fromTo(d,{y:50,opacity:0},{y:0,opacity:1,duration:.7,ease:'snap'},75.8+i*.12)});
 const z=el(s,'','position:absolute;inset:0;background:#000;z-index:99');tick(72.98,D1,t=>show(z,part(t,DUR-4.6,DUR-4.05)))}
})(...moved(10));

/* ═══ grain, and the clock ═══ */
{const c=document.createElement('canvas');c.id='grain';c.width=1200;c.height=750;const g=c.getContext('2d'),d=g.createImageData(1200,750),r=rnd(1);for(let i=0;i<d.data.length;i+=4){const v=r()*255;d.data[i]=d.data[i+1]=d.data[i+2]=v;d.data[i+3]=255}g.putImageData(d,0,0);film.appendChild(c)}
window.DUR=DUR;
const WARP=[[0,0],[13.5,13.5],[13.5,15.5],[17.5,21.5],[24.5,29.5],[27.5,33.5],[999,1005]];window.seek=async(t0,k=0,n=1,M=6,shut=1/60)=>{const t=keys(...WARP)(Math.min(t0,DUR-.001)),wait=[];tl.seek(t,false);wait.push(GLS(Math.min(t0,DUR-.001),k,n,M,shut));for(const [d,a,b] of scenes)d.style.display=t>=a&&t<b?'block':'none';for(const q of ticks){const [a,b,f]=q,w=t<a?-1:t<b?0:1;if(w&&q.at===w)continue;q.at=w;const r=f(w<0?a:w?b-1e-4:t);if(r)wait.push(r)}
  const fr=Math.floor(t0*30+.001);document.getElementById('grain').style.transform=`translate(${(fr*97)%200-100}px,${(fr*61)%200-100}px)`;
  await Promise.all(wait);await Promise.all(clips.map(async c=>{if(t<c.a||t>=c.b)return;const n=Math.round(c.map(t));if(c.last===n)return;c.g.imageSmoothingQuality='high';c.g.drawImage(await frame(c.src?c.src(t):c.id,n),0,0,c.w,c.h);c.last=n}))};
window.ready=(async()=>{await Promise.all([document.fonts.load('600 40px Fraunces'),document.fonts.load('600 40px Figtree'),document.fonts.load('800 40px Figtree'),...[...document.images].map(i=>i.decode().catch(()=>{}))]);
 // every picture that is only a style's background or an image inside a scene is in the page already: they are decoded above
 await Promise.all([REST.load(),RD.load()]);window.TIMES={cat:CATK,one:ONEK,off:OFFS,stop:STOPS,ps:window.PSK}})();
