gsap.registerPlugin(CustomEase,DrawSVGPlugin,MotionPathPlugin);
CustomEase.create('snap','M0,0 C0.16,1 0.3,1 1,1');CustomEase.create('glide','M0,0 C0.2,0 0,1 1,1');
const DUR=100,film=document.getElementById('film'),tl=gsap.timeline({paused:true});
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
async function frame(id,n){const u=`clips/${id}/f${String(n).padStart(5,'0')}.jpg`;if(cache.has(u))return cache.get(u);const i=new Image();i.src=u;await i.decode();cache.set(u,i);if(cache.size>40)cache.delete(cache.keys().next().value);return i}
// A tree made of light: grown branch by branch, then given back to the air it came from.
const Tree=(()=>{const r=rnd(11),g=()=>{let u=0;for(let i=0;i<4;i++)u+=r();return(u-2)*.87};const P=[];
 const V=(x,y,z)=>[x,y,z],add=(a,b,k=1)=>[a[0]+b[0]*k,a[1]+b[1]*k,a[2]+b[2]*k],len=a=>Math.hypot(...a),nor=a=>{const l=len(a)||1;return[a[0]/l,a[1]/l,a[2]/l]};
 const tips=[];(function grow(p,d,L,w,t,k){const n=9;let q=p,dir=d;for(let i=0;i<n;i++){dir=nor(add(dir,[g()*.16,g()*.10+.035,g()*.16]));const q2=add(q,dir,L/n),m=Math.max(5,Math.round((k<2?900:k<4?170:k<6?46:15)*L*Math.sqrt(w)*2.2));for(let j=0;j<m;j++){const u=r(),a=r()*6.283,ww=w*(1-.32*(i+u)/n),s=Math.cos(a)*ww,c=Math.sin(a)*ww,b=add(q,add(q2,q,-1),u);P.push([b[0]+s,b[1],b[2]+c,t+(i+u)/n*L*.21,(.42+.7*r())*(k>4?.42:1),0,k])}q=q2}
   const te=t+L*.21;if(k>=5)tips.push([q,te]);if(k>=7)return;const kids=k<1?4:k<5?3:2,off=r()*6.283;for(let i=0;i<kids;i++){const a=off+i/kids*6.283+g()*.35,sp=k<1?.62:.55+.2*r(),nd=nor([dir[0]*(1-sp*.4)+Math.cos(a)*sp,dir[1]*(1-sp*.4)+.10,dir[2]*(1-sp*.4)+Math.sin(a)*sp]);grow(q,nd,L*(.70+.12*r()),w*.60,te,k+1)}})([0,0,0],[0,1,0],1.25,.125,0,0);
 // roots
 for(let i=0;i<9;i++){let a=i/9*6.283+g()*.3,q=[0,.03,0];for(let j=0;j<46;j++){a+=g()*.13;const st=.032;q=[q[0]+Math.cos(a)*st,q[1]-.006-.012*r(),q[2]+Math.sin(a)*st];for(let e=0;e<8;e++)P.push([q[0]+g()*.018*(1-j/50),q[1]+g()*.014,q[2]+g()*.018,.02+j*.006,.25+.45*r(),0,1])}}
 const nl=Math.min(62000/tips.length,40);for(const [q,t] of tips)for(let j=0;j<nl;j++){const s=.10+.14*r();P.push([q[0]+g()*s*1.25,q[1]+g()*s,q[2]+g()*s*1.25,t+.02+.22*r(),.12+.5*r()*r(),1,8])}
 let ym=0,tm=0;for(const p of P){ym=Math.max(ym,p[1]);tm=Math.max(tm,p[3])}
 const N=P.length,F=new Float32Array(N*12);P.forEach((p,i)=>{const o=i*12;F[o]=p[0]/ym;F[o+1]=p[1]/ym;F[o+2]=p[2]/ym;F[o+3]=p[3]/tm;F[o+4]=p[4];F[o+5]=p[5];F[o+6]=r();F[o+7]=r();F[o+8]=g();F[o+9]=g();F[o+10]=g();F[o+11]=p[6]});
 const WW=1920,HH=1080,B=new Float32Array(WW*HH*3),c=document.createElement('canvas');c.width=WW;c.height=HH;const x=c.getContext('2d'),im=x.createImageData(WW,HH),D=im.data;for(let i=3;i<D.length;i+=4)D[i]=255;
 const lin=h=>[1,3,5].map(i=>Math.pow(parseInt(h.slice(i,i+2),16)/255,2.2));const TW=SUB.map(s=>lin(s[2]));
 function draw(s){B.fill(0);const {grow,air,ring,rot,cx,cy,H,lum,hue}=s,cr=Math.cos(rot),sr=Math.sin(rot);
  for(let i=0;i<N;i++){const o=i*12;const b=F[o+3]*.93,gr=(grow-b)/.07;if(gr<=0)continue;const k=Math.min(1,gr),e=1-(1-k)**3,s1=F[o+6],s2=F[o+7];let X=F[o],Y=F[o+1],Z=F[o+2];
   // comes in from the air around it, settles where it belongs
   const fr=(1-e)*.5;X+=F[o+8]*fr;Y+=F[o+9]*fr*.6;Z+=F[o+10]*fr;
   if(air>0){const dl=.45*(1-Y)*.6+s1*.28,a=Math.max(0,Math.min(1,(air-dl)/(1-.55))),q=a*a*(3-2*a)*1.0,sw=3.2*q*(.4+s2),d=q*(1.1+1.5*s1);const ax=X+F[o+8]*d+.35*q*Math.sin(Y*7+s1*6+air*4),az=Z+F[o+10]*d;X=ax*Math.cos(sw*.35)-az*Math.sin(sw*.35);Z=ax*Math.sin(sw*.35)+az*Math.cos(sw*.35);Y+=F[o+9]*d*.55+q*.34*s2}
   const xr=X*cr-Z*sr,zr=X*sr+Z*cr,pz=1/(1+zr*.26);let sx=cx+xr*H*pz,sy=cy-(Y-.5)*H*pz+zr*H*.05;let I=F[o+4]*lum*k*(.55+.75*Math.max(0,.5-zr*.55));
   let R,G,Bl;if(F[o+5]){R=.62;G=1;Bl=.60}else{R=1;G=.86;Bl=.62}if(air>0){const w=Math.min(1,air*1.4);R+=(.75-R)*w;G+=(.95-G)*w;Bl+=(1-Bl)*w}
   if(ring>0){const n=Math.floor(s1*20),u=Math.max(0,Math.min(1,(ring*1.35-s2*.35)));const q=1-(1-u)**3,a=-Math.PI/2+(n+.5+(s2-.5)*.74)/20*2*Math.PI+s.spin+(1-q)*2.2,rr=s.RR+F[o+9]*5+(1-q)*F[o+8]*200;sx+=(960+Math.cos(a)*rr-sx)*q;sy+=(540+Math.sin(a)*rr-sy)*q;const T=TW[n];R+=(T[0]*1.6-R)*q;G+=(T[1]*1.6-G)*q;Bl+=(T[2]*1.6-Bl)*q;I*=1-.45*q}
   else if(hue>0){const T=TW[Math.floor(s1*20)];R+=(T[0]*1.5-R)*hue;G+=(T[1]*1.5-G)*hue;Bl+=(T[2]*1.5-Bl)*hue}
   const xi=Math.floor(sx),yi=Math.floor(sy);if(xi<1||yi<1||xi>=WW-2||yi>=HH-2)continue;const fx=sx-xi,fy=sy-yi;
   for(let m=0;m<4;m++){const wx=m&1?fx:1-fx,wy=m>>1?fy:1-fy,w=wx*wy*I,z=((yi+(m>>1))*WW+xi+(m&1))*3;B[z]+=R*w;B[z+1]+=G*w;B[z+2]+=Bl*w}}
  for(let i=0,j=0;i<B.length;i+=3,j+=4){const a=B[i],b=B[i+1],d=B[i+2];if(a+b+d===0){D[j]=D[j+1]=D[j+2]=0;continue}D[j]=255*Math.pow(1-Math.exp(-a),.4545);D[j+1]=255*Math.pow(1-Math.exp(-b),.4545);D[j+2]=255*Math.pow(1-Math.exp(-d),.4545)}x.putImageData(im,0,0);return c}
 return{N,draw}})();
function treeLayer(p){const d=el(p,'<canvas width="1920" height="1080" style="position:absolute;left:0;top:0"></canvas>','position:absolute;inset:0'),g=d.firstChild.getContext('2d');const s1=document.createElement('canvas');s1.width=480;s1.height=270;const sg=s1.getContext('2d');const st={grow:0,air:0,ring:0,rot:0,cx:1330,cy:505,H:900,lum:.5,hue:0,spin:0,RR:285,a:1};
 return{d,st,put(){const c=Tree.draw(st);g.globalCompositeOperation='source-over';g.globalAlpha=1;g.filter='none';g.drawImage(c,0,0);sg.filter='blur(3px)';sg.globalCompositeOperation='copy';sg.drawImage(c,0,0,480,270);g.globalCompositeOperation='lighter';g.globalAlpha=.55;g.imageSmoothingQuality='high';g.drawImage(s1,0,0,1920,1080);sg.filter='blur(14px)';sg.drawImage(c,0,0,480,270);g.globalAlpha=.5;g.drawImage(s1,0,0,1920,1080);d.style.opacity=st.a}}}
// ── the wheel, as lib/widgets/launch_intro.dart paints it
function wheel(p){const d=el(p,SUB.map(s=>`<i style="position:absolute;left:0;top:0;width:100px;height:100px;background:linear-gradient(180deg,rgba(255,255,255,.25),rgba(255,255,255,0) 45%),${s[2]}"></i>`).join('')+`<img src="a/launch-a.png" style="position:absolute;left:-270px;top:-270px;width:540px;height:540px">`,'position:absolute;left:960px;top:540px;width:0;height:0');
  const c=[...d.querySelectorAll('i')],A=d.querySelector('img');const st={open:0,ring:0,R:300,spin:0,a:1,A:1,s:2.6,thin:1,cs:1};
  c.forEach((e,i)=>e.style.zIndex=String(20-Math.round(Math.abs(i-9.5))));A.style.zIndex=30;
  return {d,st,put(){const S=180*st.s,cw=S*.3,ch=S*.44;c.forEach((e,i)=>{const o=E.out(cl(st.open*1.9-i*.045)),side=i/19*2-1,an=side*34*Math.PI/180*o,py=S*.3,rc=S*.33;const fx=Math.sin(an)*rc,fy=py-Math.cos(an)*rc;
     const g=E.glide(cl(st.ring*1.12-(19-i)*.006)),a=-Math.PI/2+(i+.5)/20*2*Math.PI+st.spin;const tx=Math.cos(a)*st.R,ty=Math.sin(a)*st.R;let b0=Math.atan2(fy,fx),b1=Math.atan2(ty,tx);while(b1<b0)b1+=2*Math.PI;while(b1-b0>=2*Math.PI)b1-=2*Math.PI;const r=lerp(Math.hypot(fx,fy),st.R,g),b=lerp(b0,b1,g);
     const seg=2*Math.PI*st.R/20*.74,w=lerp(cw,seg,g)*st.cs,h=lerp(ch,lerp(seg*1.25,14,st.thin),g)*st.cs;const tu=lerp(an,b1+Math.PI/2,g);e.style.width=w+'px';e.style.height=h+'px';e.style.borderRadius=lerp(cw*.2,Math.min(w,h)*lerp(.2,.5,st.thin),g)+'px';e.style.transform=`translate(${Math.cos(b)*r-w/2}px,${Math.sin(b)*r-h/2}px) rotate(${tu}rad)`;e.style.opacity=cl(o*2.2)*st.a});
     A.style.opacity=st.A;A.style.transform=`scale(${S/540})`}}}
// ── the phone
function phone(p,w){let pl='';for(let i=1;i<12;i++)pl+=`<div class="pl" style="transform:translateZ(${-i*3.6}px)"></div>`;const o=el(p,`<div class="ph" style="width:432px;height:904px;left:0;top:0">${pl}<div class="fr"></div><div class="gl"></div><div class="sn"></div><div class="is"></div><div class="gr"></div></div>`,'position:absolute;perspective:2200px;width:432px;height:904px');return{o,ph:o.firstChild,sn:o.querySelector('.sn')}}

/* ═══ 1 · the question ═══ */
const s1=scene(0,15.5);const TR=treeLayer(s1);
const sd=el(s1,'','position:absolute;left:1325px;top:-55px;width:10px;height:10px;border-radius:50%;background:#fff6dc;box-shadow:0 0 30px 9px rgba(255,214,140,.65),0 0 110px 34px rgba(255,190,90,.28)');
tl.fromTo(sd,{y:-60},{y:1008,duration:.95,ease:'power2.in'},.15).to(sd,{scaleX:26,scaleY:.12,opacity:0,duration:.5,ease:'expo.out'},1.1);
tl.to(TR.st,{grow:1,duration:3.9,ease:'power1.inOut'},1.1).to(TR.st,{rot:1.5,duration:15,ease:'none'},.5);
const t1=H(s1,'A seed|becomes *a* *tree.*',150,400,124);inn(t1,1.15);out(t1,3.4);
const t2=H(s1,'Where does|most of its mass|*come* *from?*',150,340,118);inn(t2,3.8);dim(t2,4.7);out(t2,5.75);
tl.to(TR.st,{cx:960,lum:.10,H:1500,cy:470,duration:.9,ease:'glide'},5.75);
const t3=H(s1,'The soil.',null,360,290,'line-height:1.2');inn(t3,6.1,{y:200});
const t3b=H(s1,'Obviously.',null,720,64,'color:#a8a59d');inn(t3b,6.9);out(t3b,7.7);
tl.to(t3,{y:-240,scale:.46,duration:.7,ease:'glide'},7.8);
const t4=H(s1,'How sure are you?',null,395,170,'line-height:1.2');inn(t4,8);
const pills=[50,60,70,80,90].map((n,i)=>{const d=el(s1,n+'%',`left:${302+i*268}px;top:700px;width:244px;height:122px;font-size:50px;border:2px solid rgba(242,241,236,.32);background:rgba(8,8,9,.6);color:${CREAM}`,'pill');tl.fromTo(d,{y:160,opacity:0,scale:.6},{y:0,opacity:1,scale:1,duration:.6,ease:'back.out(1.8)'},8.5+i*.07);return d});
const sel=el(s1,'90%',`left:${302+4*268}px;top:700px;width:244px;height:122px;font-size:50px;background:${CREAM};color:${INK}`,'pill');
tl.fromTo(sel,{scale:0},{scale:1,duration:.35,ease:'back.out(2.5)'},9.5);
const ring=el(s1,'','position:absolute;left:1396px;top:661px;width:200px;height:200px;border-radius:50%;border:4px solid #F2F1EC');tl.fromTo(ring,{scale:.4,opacity:0},{scale:1.1,opacity:.9,duration:.18},9.38).to(ring,{scale:1.9,opacity:0,duration:.5},9.56);
out(t4,9.95);tl.to(t3,{opacity:0,duration:.25},9.95);tl.to(pills,{opacity:0,y:60,duration:.3,stagger:.02},9.95);
tl.to(sel,{x:-536,y:-220,scale:4.4,duration:.7,ease:'glide'},10.02).to(sel,{scale:0,duration:.4,ease:'power3.in'},10.95);
tl.to(TR.st,{cx:1350,cy:505,H:900,lum:.5,duration:.9,ease:'glide'},11);
tl.to(TR.st,{air:1,duration:3.4,ease:'power1.in'},12).to(TR.st,{H:1250,cx:1150,lum:.42,duration:3.4,ease:'power2.in'},12);
const hw=H(s1,'95% of its|dry mass was|never *in* *the* *ground.*',110,370,104);inn(hw,12.1,{d:.6});dim(hw,13.1);out(hw,14.6);
tick(0,15.5,()=>TR.put());

const s2=scene(15.5,17.5,'#00D451');const two=H(s2,'The air.',null,250,430,`line-height:1.3;color:${INK}`);tl.fromTo(two,{scale:1.5},{scale:1,duration:.5,ease:'snap'},15.5).to(two,{scale:.95,duration:1.5,ease:'none'},16);
const s3=scene(17.5,21);
const u1=H(s3,'You weren’t just wrong.',null,400,118,'line-height:1.2');inn(u1,17.55,{s:.06});tl.to(ws(u1),{color:'#5c5b57',duration:.35},18.7);
const u2=H(s3,'You were *sure.*',null,550,150,'line-height:1.2');inn(u2,18.8,{s:.12});out(u1,20.5);out(u2,20.55);

/* ═══ 2 · the noise ═══ */
const s4=scene(21,28);const say=['Did you know?','10 facts about','Experts say','You won’t believe','Everyone knows','Actually,','Fun fact','Studies show','Read this','It’s simple','Trust me','The truth about'];
const rows=[];for(let r=0;r<9;r++){const a=rnd(r+3);let h='';for(let i=0;i<16;i++)h+=`<span style="margin-right:70px;color:${['#f2f1ec','#8b8983','#55534f','#33322f'][Math.floor(a()*4)]}">${say[(i*5+r*3)%12]}</span>`;
  rows.push(el(s4,h,`left:-1200px;top:${-10+r*122}px;font-size:${[96,104,88][r%3]}px;line-height:122px`,'h'))}
const wrap=el(s4,'','position:absolute;inset:-300px');rows.forEach(r=>wrap.appendChild(r));rows.forEach((r,i)=>r.style.top=300+i*122-10+'px');
tick(21,28,t=>{const k=part(t,21,26.1),d=(k*600+Math.pow(k,3)*5200);rows.forEach((r,i)=>{const dir=i%2?1:-1,ap=E.out(part(t,21+i*.05,21.6+i*.05));r.style.transform=`translateX(${dir*(d*(1+.12*(i%3))%3600)+(1-ap)*dir*-1400}px)`});
  const f=E.in(part(t,25.95,26.45));wrap.style.transform=`perspective(1600px) rotateX(${lerp(22,8,k)}deg) rotateZ(${lerp(-7,-3,k)}deg) scale(${lerp(1.12,1.3,k)}) scaleY(${1-f*.998})`;wrap.style.opacity=t>26.5?0:1});
const nb=el(s4,'','position:absolute;inset:0;background:radial-gradient(ellipse 62% 40% at 50% 50%,rgba(0,0,0,.94) 40%,rgba(0,0,0,0) 100%)');tl.fromTo(nb,{opacity:0},{opacity:1,duration:.5},21.9).to(nb,{opacity:0,duration:.2},26);
const n1=H(s4,'All day, people hand you *answers.*',null,470,96,'line-height:1.3');inn(n1,22);out(n1,23.7);
const n2=H(s4,'How many could you *explain?*',null,470,96,'line-height:1.3');inn(n2,24);out(n2,25.75);
const ln=el(s4,'','position:absolute;left:0;top:539px;width:1920px;height:4px;background:#F2F1EC');tl.fromTo(ln,{opacity:0,scaleX:1},{opacity:1,duration:.05},26.35).to(ln,{scaleX:.0021,duration:.55,ease:'expo.inOut'},26.5).to(ln,{opacity:0,duration:.01},27.1);
const cur=el(s4,'','position:absolute;left:958px;top:480px;width:4px;height:120px;background:#F2F1EC');tl.set(cur,{opacity:0},21).fromTo(cur,{scaleY:.03},{scaleY:1,opacity:1,duration:.3,ease:'back.out(2)',immediateRender:false},27.05).to(cur,{x:-560,duration:.5,ease:'glide'},27.35).to(cur,{opacity:.99,duration:.1},27.9);

/* ═══ 3 · five, then the wheel ═══ */
const s5=scene(28,33.6);
const typed=el(s5,'',`left:410px;top:470px;font-size:104px;line-height:1.25`,'h');const TXT='What if you kept five?';const cur2=el(s5,'','position:absolute;top:480px;width:4px;height:120px;background:#F2F1EC');
typed.innerHTML=[...TXT].map((c,i)=>`<span class="ch" ${i>=17?'data-k':''}>${c}</span>`).join('');
let chx=null;tick(28,33.6,t=>{const ch=[...typed.children];chx??=ch.map(c=>c.offsetLeft+c.offsetWidth);const n=Math.floor(part(t,28,29.15)*TXT.length+.001);ch.forEach((c,i)=>{c.style.opacity=i<n?1:0;c.style.color=t>29.4&&i<17?'#5c5b57':CREAM});cur2.style.left=410+(n?chx[n-1]:-12)+8+'px';cur2.style.opacity=t>29.8?0:(n<TXT.length||Math.floor(t*4)%2?1:0);typed.style.opacity=1-part(t,29.7,29.95)});
const fc=[1,3,7,13,17];const five=fc.map((k,i)=>{const d=el(s5,`<svg width="230" height="330" style="left:0;top:0"><rect x="3" y="3" width="224" height="324" rx="40" fill="${SUB[k][2]}" fill-opacity="0" stroke="${CREAM}" stroke-width="5"/></svg><div style="position:absolute;inset:0;display:flex;align-items:center;justify-content:center">${icon(SUB[k][1],110,SUB[k][3]?INK:'#fff',1.9,'position:static;opacity:0')}</div>`,`position:absolute;left:${845+(i-2)*270}px;top:375px;width:230px;height:330px`);const r=d.querySelector('rect');
  tl.fromTo(r,{drawSVG:'50% 50%'},{drawSVG:'0% 100%',duration:.55,ease:'power2.inOut'},29.85+i*.06);tl.to(r,{fillOpacity:1,stroke:SUB[k][2],duration:.18},30.5+i*.06);tl.fromTo(d.querySelector('.ic'),{scale:0},{scale:1,opacity:1,duration:.4,ease:'back.out(2)'},30.5+i*.06);tl.fromTo(d,{y:0},{y:-26,duration:.16,ease:'power2.out',yoyo:true,repeat:1},30.5+i*.06);
  tl.to(d,{x:-(i-2)*270,y:-12,rotation:(i-2)*10,scale:.55,duration:.42,ease:'power3.in'},31.08).to(d,{opacity:0,duration:.06},31.48);return d});
const W=wheel(s5);W.st.A=0;tl.to(W.st,{A:1,duration:.12},31.42).fromTo(W.d,{scale:.5},{scale:1,duration:.5,ease:'back.out(1.8)'},31.4).to(W.st,{open:1,duration:.75,ease:'none'},31.5).to(W.st,{ring:1,duration:.75,ease:'none'},32.35).to(W.st,{spin:1.4,duration:1.3,ease:'power2.in'},32.3).to(W.st,{R:1500,duration:.6,ease:'power3.in'},32.98).to(W.st,{thin:0,duration:.4},32.6).to(W.st,{A:0,duration:.3},32.9);
const flood=el(s5,'',`position:absolute;left:860px;top:440px;width:200px;height:200px;border-radius:50%;background:${CREAM}`);tl.fromTo(flood,{scale:0},{scale:12,duration:.55,ease:'power3.in'},33.03);
tick(28,33.6,()=>W.put());

const s6=scene(33.55,37,CREAM);
const i1=H(s6,'Introducing',null,330,64,`color:#77756f;line-height:1.3`);inn(i1,33.7,{y:30});
const i2=H(s6,'Astute',null,400,330,`color:${INK};line-height:1.1`);tl.fromTo(ws(i2),{y:330,rotationX:0},{y:0,duration:.95,ease:'snap'},33.95);i2.style.overflow='hidden';
const bar=el(s6,SUB.map(s=>`<i style="flex:1;background:${s[2]}"></i>`).join(''),'position:absolute;left:560px;top:800px;width:800px;height:12px;border-radius:9px;overflow:hidden;display:flex');tl.fromTo(bar,{scaleX:0},{scaleX:1,duration:.9,ease:'glide'},34.2);
tl.to(bar,{scaleX:3,scaleY:120,duration:.6,ease:'power4.in'},36.4);

/* a coloured light behind the subject of a dark scene; it breathes and drifts, so black is never flat */
function aura(s,a,b,cols,x=960,y=560,w=1500,h=1000,o=.42){const g=el(s,'',`position:absolute;left:${x-w/2}px;top:${y-h/2}px;width:${w}px;height:${h}px`);s.prepend(g);const n=cols.length;tick(a,b,t=>{const u=part(t,a,b)*(n-1),i=Math.min(n-2,Math.floor(u)),m=n>1?gsap.utils.interpolate(cols[i],cols[i+1],u-i):cols[0];const p=E.out(part(t,a,a+.8));g.style.background=`radial-gradient(closest-side,${m},transparent)`;g.style.opacity=o*p*(.9+.1*Math.sin(t*3));g.style.transform=`translate(${Math.sin(t*.8)*70}px,${Math.cos(t*.7)*40}px) scale(${.7+.3*p})`})}

/* ═══ 4 · five cards, every morning ═══ */
const s7=scene(37,42,'#050506');aura(s7,37,42,['#00B981','#2B5CFF','#7A3CFF'],960,620);
const m1=H(s7,'Five cards.',null,70,130,`color:${CREAM};line-height:1.2`);inn(m1,37.1);const m2=H(s7,'Every *morning.*',null,70,130,`color:${CREAM};line-height:1.2`);inn(m2,39.75);out(m1,38.05);const m3=H(s7,'Two minutes.',null,70,130,`color:${CREAM};line-height:1.2`);inn(m3,38.35);out(m3,39.45);
const dk=[['maths-knot-tricolorability',58,1],['science-knotted-molecule',52,.9],['space-corona-outshone',72,1],['technology-hoover-dam-blocks',60,1],['thinking-hidden-popcorn',66,.9]];
const deck=dk.map(([id,f,r],i)=>{const w=[330,350,400,350,330][i];const d=el(s7,'',`position:absolute;left:${960-w/2}px;top:${290+(400-w)*.7}px;width:${w}px;height:${w*1515/915}px`);d.style.zIndex=5-Math.abs(i-2);clip(d,id,37,42,f,r,'inset:0;border-radius:'+w*.095+'px;box-shadow:0 40px 70px -20px rgba(0,0,0,.8)');
  const X=(i-2)*365,R=(i-2)*2.2;tl.fromTo(d,{x:0,y:1100,rotation:0,scale:.9},{y:0,duration:.8,ease:'snap'},37.25+Math.abs(i-2)*.02).fromTo(d,{},{x:X,rotation:R,duration:.8,ease:'back.out(1.3)'},37.85+Math.abs(i-2)*.04);
  tl.to(d,{y:-26,duration:1.6,ease:'sine.inOut'},38.9+i*.12);tl.to(d,{y:-1300-i*60,rotation:R*4,duration:.6,ease:'power3.in'},41.1+i*.06);return d});
out(m2,41.2);

/* ═══ 5 · the app's own welcome, on a phone ═══ */
const s8=scene(41.9,47,'#050506');aura(s8,41.9,47,['#7A3CFF','#FF2E8A','#FF8A00'],960,600,1500,1050,.38);
const gl8=el(s8,'','position:absolute;inset:0');
const rib=SUB.map((s,i)=>el(gl8,icon(s[1],96,s[3]?INK:'#fff',1.9,'left:57px;top:97px'),`position:absolute;left:855px;top:395px;width:210px;height:290px;border-radius:38px;background:linear-gradient(180deg,rgba(255,255,255,.25),rgba(255,255,255,0) 45%),${s[2]};box-shadow:0 24px 40px -18px rgba(0,0,0,.8)`));
tick(41.9,47,t=>{const a=E.out(part(t,41.9,43)),ex=E.in(part(t,46.1,46.8));rib.forEach((d,i)=>{let u=((i/20+ (t-41.9)*.045)%1+1)%1;const x=(u-.5)*4000,y=Math.sin(u*Math.PI*4+t*.9)*105+225+(1-a)*(900+i*30)-ex*0;const ro=Math.cos(u*Math.PI*4+t*.9)*9;d.style.transform=`translate(${x*(1+ex*1.5)}px,${y}px) rotate(${ro}deg) scale(${1+ex*.6})`})});
const P=phone(s8);P.o.style.left='744px';P.o.style.top='88px';clip(P.sn,'onb',41.9,47,150,1.05,'inset:0;border-radius:58px',804,1748);
tl.fromTo(P.ph,{y:1150,rotationY:-70,rotationX:18,rotationZ:6},{y:0,rotationY:-16,rotationX:5,rotationZ:1.5,duration:1.25,ease:'snap'},42.05).to(P.ph,{rotationY:14,rotationX:2,rotationZ:-1,duration:2.9,ease:'sine.inOut'},43.3).to(P.ph,{scale:3.2,rotationY:0,rotationX:0,rotationZ:0,opacity:0,duration:.55,ease:'power3.in'},46.35);
const r1=H(s8,'Twenty|subjects.',110,100,120,`color:${CREAM}`);inn(r1,42.6);out(r1,46);
const r2=H(s8,'You pick|the mix.',1330,100,120,`color:${CREAM}`);inn(r2,44.2);out(r2,46);

/* ═══ 6 · twenty worlds ═══ */
let wt=47;const WORLDS=[];const nm=k=>SUB.find(s=>s[0]===k);
function world(k,dur,q,art,sz=92){const [key,name,col,dark]=nm(k),ink='#fff',a=wt,b=wt+dur;wt=b;const s=scene(a,b,'#000');WORLDS.push([k,a]);const cam=el(s,'','position:absolute;inset:0;isolation:isolate');
  const eb=el(cam,icon(name,64,col,2,'position:static')+`<b style="font:700 40px Figtree;margin-left:20px">${name}</b>`,`position:absolute;left:110px;top:110px;display:flex;align-items:center;color:${col}`);tl.fromTo(eb.querySelector('path'),{drawSVG:'0%'},{drawSVG:'100%',duration:.4},a);tl.fromTo(eb.querySelector('b'),{x:-30,opacity:0},{x:0,opacity:1,duration:.3},a+.05);
  const h=H(cam,q,108,q.split('|').length>4?300:370,sz,`color:${ink};line-height:1.06`);inn(h,a-.05,{s:.018,d:.4,y:50});
  art(cam,a,b,ink,col,dur);}
// the photograph, a bloom off its brightest parts, dust adrift in the light, and one beam that crosses as it arrives
const shot=k=>(p,a,b,ink,col)=>{const put=(d,z)=>{d.style.zIndex=z;d.style.inset='0';return d};put(clip(p,'d_'+k,a,b,0,1,'inset:0',1920,1080),-4);
  put(clip(p,'d_'+k,a,b,0,1,'inset:0;mix-blend-mode:screen;opacity:.5;filter:brightness(.72) contrast(2.1) blur(26px)',480,270),-3);
  const be=el(p,'',`position:absolute;left:-500px;top:-500px;width:420px;height:2100px;z-index:-2;mix-blend-mode:screen;background:linear-gradient(90deg,transparent,${col},#fff 50%,${col},transparent);filter:blur(46px)`);tl.fromTo(be,{x:500,rotation:24,opacity:.6},{x:2700,rotation:24,opacity:0,duration:.62,ease:'power2.out'},a);
  const dc=el(p,'<canvas width="1920" height="1080"></canvas>','position:absolute;inset:0;z-index:-1;mix-blend-mode:screen'),g=dc.firstChild.getContext('2d'),r=rnd(k.length*97+k.charCodeAt(0)),M=Array.from({length:80},()=>[r()*1920,r()*1080,r(),r()*6.28,r()]);
  tick(a,b,t=>{const u=t-a,kick=(1-Math.exp(-u*6))*260;g.clearRect(0,0,1920,1080);for(const [x,y,z,ph,m] of M){const X=(x+(kick+u*46)*(.35+z)+1920)%1920,Y=(y-u*30*(.4+z)+Math.sin(ph+u*1.6)*14+1080)%1080,R=z>.9?10+m*22:1+z*2.4,lit=.12+.88*Math.max(0,Math.min(1,(X-560)/900)),A=(z>.9?.10:.6)*lit*(.55+.45*Math.sin(ph+u*4))*Math.min(1,u*5);g.globalAlpha=Math.max(0,A);g.fillStyle=m>.55?'#fff':col;g.beginPath();g.arc(X,Y,R,0,7);g.fill()}})};
[['nature',1,'Some snails|need no males.|Why keep any?'],['maths',1,'One grain,|doubled on|every square.|How much rice?'],['technology',1,'What did|Moore’s law|really say?'],['space',1.5,'Which is wider:|the Moon,|or Australia?'],['music',1,'Two strings,|almost in tune.|Why the wobble?'],['human_body',1,'How can a berry|make lemon|taste sweet?'],['economics',1,'Why do|so many prices|end in 99?'],['psychology',1,'How often can|you really|spot a liar?'],['sport',1,'How do you hit|a ball you|can’t track?'],['language',1,'Where did|“OK”|come from?'],['history',1,'How good must|a clock be|to cross an ocean?'],['art',1,'Were ancient|statues|always white?'],['science',1,'Sand and glass|are both silica.|Why see through|only one?'],['cinema',1,'Why are|blockbusters|orange and teal?'],['food',.5,'Why do onions|go straight|for your eyes?'],['philosophy',.5,'When is|a white horse|not a horse?'],['medicine',.5,'Citrus beat|scurvy. Why did|it come back?'],['pop_culture',.5,'What killed|the printed|encyclopaedia?'],['life',.5,'Why are|Mondays|so hard?'],['weird_facts',.5,'What stopped|the tallest man|growing?']].forEach(([k,d,q])=>world(k,d,q,shot(k),q.split('|').length>3?88:96));
const WE=wt; // 47 + 15.5 + 3 = 64.5

/* ═══ 7 · how sure ═══ */
const s9=scene(WE,72,'#050506');aura(s9,WE,72,['#2B5CFF','#00B981'],960,640,1700,900,.3);
const y1=H(s9,'Say how *sure* you are.',null,300,130,`color:${CREAM};line-height:1.2`);inn(y1,WE+.1);
const PX=i=>260+i*286;const P9=[50,60,70,80,90].map((n,i)=>{const d=el(s9,n+'%',`left:${PX(i)}px;top:560px;width:256px;height:140px;font-size:60px;border:4px solid rgba(255,255,255,.2);color:${CREAM}`,'pill');tl.fromTo(d,{scale:0,opacity:0},{scale:1,opacity:1,duration:.5,ease:'back.out(1.8)'},WE+.45+i*.07);return d});
const ch=el(s9,'50%',`left:${PX(0)}px;top:560px;width:256px;height:140px;font-size:60px;background:${CREAM};color:${INK}`,'pill');tl.fromTo(ch,{scale:0},{scale:1,duration:.35,ease:'back.out(2)'},WE+1.1);
const cs={v:0};for(let i=1;i<5;i++)tl.to(cs,{v:i,duration:.24,ease:'power3.inOut'},WE+1.2+i*.25);
tick(WE,72,t=>{const v=cs.v,sq=Math.sin((v%1)*Math.PI);ch.style.left=PX(0)+v*286+'px';ch.textContent=50+10*Math.round(v)+'%';ch.style.width=256+sq*60+'px';ch.style.marginLeft=-sq*30+'px'});
out(y1,67.4);tl.to(P9,{opacity:0,y:-60,duration:.3,stagger:.02},67.4);
const rx=v=>260+(v-50)/50*1400;const rl=el(s9,`<svg viewBox="0 0 1920 1080" width="1920" height="1080" style="left:0;top:0"><path class="ax" d="M260 600H1660" stroke="${CREAM}" stroke-opacity=".22" stroke-width="8" stroke-linecap="round"/>${[50,60,70,80,90,100].map(v=>`<g class="tk"><path d="M${rx(v)} 585v30" stroke="${CREAM}" stroke-opacity=".4" stroke-width="6" stroke-linecap="round"/><text x="${rx(v)}" y="672" text-anchor="middle" font-family="Figtree" font-weight="600" font-size="34" fill="#8b8983">${v}%</text></g>`).join('')}<path class="gap" d="M${rx(90)} 600H${rx(70)}" stroke="#00B981" stroke-width="22" stroke-linecap="round"/><circle class="m1" cx="${rx(90)}" cy="600" r="30" fill="${CREAM}"/><circle class="m2" cx="${rx(90)}" cy="600" r="34" fill="#00D494" stroke="#050506" stroke-width="10"/></svg>`,'position:absolute;inset:0');const Q9=x=>rl.querySelectorAll(x);
tl.fromTo(Q9('.ax'),{drawSVG:'50% 50%'},{drawSVG:'0% 100%',duration:.6,ease:'glide'},67.6);tl.fromTo(Q9('.tk'),{opacity:0,y:20},{opacity:1,y:0,duration:.3,stagger:.04},67.8);
const cx={};tl.to(ch,{y:-220,scale:.72,duration:.6,ease:'glide'},67.55);tl.to(ch,{x:rx(90)-(PX(4)+128),duration:.6,ease:'glide'},67.55);tl.fromTo(Q9('.m1'),{scale:0,transformOrigin:'50% 50%'},{scale:1,duration:.4,ease:'back.out(2)'},67.95);
const y2=el(s9,'You said',`left:${rx(90)-300}px;top:290px;width:600px;text-align:center;font:600 40px Figtree;color:#9a978f;position:absolute`);tl.fromTo(y2,{opacity:0,y:20},{opacity:1,y:0,duration:.4},68);
tl.fromTo(Q9('.gap'),{drawSVG:'0% 0%'},{drawSVG:'0% 100%',duration:.7,ease:'glide'},68.5);tl.fromTo(Q9('.m2'),{x:0,opacity:0},{x:rx(70)-rx(90),opacity:1,duration:.7,ease:'glide'},68.5);
const y3=el(s9,'<b style="font:600 120px Fraunces;color:#F2F1EC;letter-spacing:-.02em;word-spacing:.16em">7 of 10</b><br>You were right',`left:${rx(70)-350}px;top:360px;width:700px;text-align:center;font:600 40px/1.25 Figtree;color:#9a978f;position:absolute`);tl.fromTo(y3,{opacity:0,y:40,scale:.8},{opacity:1,y:0,scale:1,duration:.5,ease:'back.out(1.6)'},68.9);
const y4=H(s9,'Know what you *really* know.',null,800,104,`color:${CREAM};line-height:1.2`);inn(y4,69.5);tl.to(y4.querySelector('.k'),{color:'#00E59E',duration:.4},70.1);
tl.to([rl,ch,y2,y3,y4],{opacity:0,duration:.3},71.65);

/* ═══ 8 · the why, and its source ═══ */
const s10=scene(72,76.5,'#050506');aura(s10,72,76.5,['#2B5CFF','#2B5CFF'],1400,540,1600,1300,.6);
const z1=H(s10,'Then see|*why.*',130,330,170,'color:#fff');inn(z1,72.1);out(z1,74);const z2=H(s10,'And who|*says* *so.*',130,330,170,'color:#fff');inn(z2,74.2);out(z2,76.1);
const fw=600,fh=fw*1515/915;const fl=el(s10,'',`position:absolute;left:1120px;top:${540-fh/2}px;width:${fw}px;height:${fh}px;transform-style:preserve-3d`);const fa='inset:0;border-radius:56px;clip-path:inset(3px round 54px);backface-visibility:hidden;';
const ff=clip(fl,'space-bones-in-orbit',72,74,84,1,fa),fb=clip(fl,'space-bones-in-orbit',72.9,76.5,118,1.1,fa+'transform:rotateY(180deg)');s10.insertBefore(el(s10,'',`position:absolute;left:1120px;top:${540-fh/2}px;width:${fw}px;height:${fh}px;border-radius:56px;background:#1d46d1`),fl);
const back=s10.children[s10.children.length-2];
[ff,fb].forEach(x=>{const e=el(x,'','position:absolute;inset:0;border-radius:56px;border:3px solid rgba(255,255,255,.35)')});
tl.set(fl,{transformPerspective:2000},72);tl.fromTo(fl,{rotationY:-24,rotationX:8,y:900},{rotationY:-14,rotationX:4,y:0,duration:.8,ease:'snap'},72);tl.to(fl,{rotationY:180,rotationX:0,duration:.9,ease:'glide'},72.95);tl.set(back,{opacity:0},72);
tl.to(fl,{scale:1.75,x:-85,y:-560,duration:.9,ease:'glide'},74.15);
const hl=el(s10,'','position:absolute;left:0;top:0;width:560px;height:62px;border-radius:18px;border:6px solid #FFE600');hl.style.cssText+=`;left:900px;top:0`;
tick(74.5,76.5,t=>{const r=fb.getBoundingClientRect();const p=E.out(part(t,74.9,75.4));hl.style.left=r.left+r.width*.045+'px';hl.style.top=r.top+r.height*.925+'px';hl.style.width=r.width*.66*p+'px';hl.style.height=r.height*.05+'px';hl.style.opacity=p>0?1:0});tl.set(hl,{opacity:0},72);

/* ═══ 9 · the rest, in the dark ═══ */
const s11=scene(76.5,87,'#050506');
const glow=(c)=>s11.insertBefore(el(s11,'',`left:560px;top:-160px;width:1500px;height:1400px;background:radial-gradient(closest-side,${c},transparent);opacity:0`,'glow'),P2.o);
const FE=[['explore','Today’s|*challenge.*','Five questions. The same for everyone.','#8a7a5acc',-20],['news','The news,|with its *why.*','A story to a card.','#2B5CFFcc',18],['learn','Books in|*15* *minutes.*','And paths, ten cards long.','#FF7A1Acc',-16],['journey','Watch your|mind *grow.*','Week by week.','#00C46Acc',18],['level','Level up|for *real.*','','#9B5CFFcc',-10]];
const P2=phone(s11);P2.o.style.left='1190px';P2.o.style.top='88px';
FE.forEach(([f,h,sub,c,ry],i)=>{const a=76.6+i*2.05,g=glow(c);tl.to(g,{opacity:.62,duration:.6},a-.1).to(g,{opacity:0,duration:.5},a+1.95);
  const im=document.createElement('img');im.src=`a/app-${f}.webp`;P2.sn.appendChild(im);if(i)tl.fromTo(im,{yPercent:102},{yPercent:0,duration:.6,ease:'glide'},a-.15);if(i<4)tl.to(im,{yPercent:-30,scale:.94,duration:.6,ease:'glide'},a+1.9);
  const t=H(s11,h,150,i==4?400:360,142);inn(t,a);out(t,a+1.72);if(sub){const s=el(s11,sub,'position:absolute;left:156px;top:700px;font:500 44px Figtree;color:#a8a59d');tl.fromTo(s,{opacity:0,y:24},{opacity:1,y:0,duration:.5},a+.35).to(s,{opacity:0,duration:.25},a+1.72)}
  tl.to(P2.ph,{rotationY:ry,rotationX:i%2?5:-3,rotationZ:i%2?-2:2,y:[70,-50,60,60,90][i],duration:1.3,ease:'glide'},a-.15);});
tl.fromTo(P2.o,{y:1100,scale:1},{y:0,scale:1.24,duration:1,ease:'snap'},76.5);tl.to(P2.o,{y:-1200,duration:.6,ease:'power3.in'},86.4);

/* ═══ 10 · back to the tree ═══ */
const s12=scene(87,94.2);const T2=treeLayer(s12);T2.st.lum=.5;tl.fromTo(T2.st,{grow:0},{grow:1,duration:1.5,ease:'power1.out'},87).fromTo(T2.st,{rot:2},{rot:3.1,duration:7,ease:'none'},87);
const e1=H(s12,'Where does|a tree’s mass|come from?',150,350,118);inn(e1,87.1);out(e1,89.05);
const e2=H(s12,'The *air.*',150,360,190);inn(e2,89.3,{s:.12});out(e2,91.2);
const e3=el(s12,'90%',`left:156px;top:640px;width:244px;height:122px;font-size:54px;background:${CREAM};color:${INK}`,'pill');tl.fromTo(e3,{scale:0},{scale:1,duration:.4,ease:'back.out(2)'},90.4).to(e3,{scale:0,duration:.25},91.2);
tl.to(T2.st,{ring:1,duration:1.5,ease:'power2.inOut'},91.2).to(T2.st,{spin:.8,duration:1.9,ease:'power2.inOut'},91.6).to(T2.st,{a:0,duration:.5},92.95);
tick(87,94.2,()=>T2.put());
const s13=scene(92.2,100,'transparent');
const W2=wheel(s13);Object.assign(W2.st,{open:1,ring:1,R:285,a:0,A:0,spin:0});tl.to(W2.st,{a:1,duration:.4},92.75).to(W2.st,{spin:.8,duration:1.9,ease:'power2.inOut'},91.6).to(W2.st,{ring:0,duration:.85,ease:'none'},93.3).to(W2.st,{A:1,duration:.35},93.5).to(W2.d,{y:-215,scale:.78,duration:.8,ease:'glide'},94.1);
tick(92.2,100,()=>W2.put());
const f1=H(s13,'Astute',null,515,190,'line-height:1.2');inn(f1,94.35,{y:120});
const f2=H(s13,'Don’t just be sure. Be *astute.*',null,755,62,'line-height:1.3');inn(f2,95.2,{y:30});dim(f2,95.9,'#77756f');
const bd=el(s13,`<svg width="270" height="80" style="position:static"><use href="#badge-google-play"/></svg>`,'position:absolute;left:825px;top:890px');tl.fromTo(bd,{opacity:0,y:30},{opacity:1,y:0,duration:.5,ease:'snap'},96.2);
const bl=el(film,'','position:absolute;inset:0;background:#000');tl.fromTo(bl,{opacity:0},{opacity:0,duration:.01},0).to(bl,{opacity:1,duration:.8},99.1);

/* ═══ grain, and the clock ═══ */
{const c=document.createElement('canvas');c.id='grain';c.width=1200;c.height=750;const g=c.getContext('2d'),d=g.createImageData(1200,750),r=rnd(1);for(let i=0;i<d.data.length;i+=4){const v=r()*255;d.data[i]=d.data[i+1]=d.data[i+2]=v;d.data[i+3]=255}g.putImageData(d,0,0);film.appendChild(c)}
window.DUR=DUR;
window.seek=async t=>{tl.seek(Math.min(t,DUR-.001),false);for(const [d,a,b] of scenes)d.style.display=t>=a&&t<b?'block':'none';for(const [a,b,f] of ticks)if(t>=a&&t<b)f(t);
  const fr=Math.floor(t*30+.001);document.getElementById('grain').style.transform=`translate(${(fr*97)%200-100}px,${(fr*61)%200-100}px)`;
  await Promise.all(clips.map(async c=>{if(t<c.a||t>=c.b)return;const n=Math.max(0,Math.min((c.max??330),Math.round(c.start+(t-c.a)*30*c.rate)));if(c.last===n)return;c.g.imageSmoothingQuality='high';c.g.drawImage(await frame(c.id,n),0,0,c.w,c.h);c.last=n}))};
window.ready=Promise.all([document.fonts.load('600 40px Fraunces'),document.fonts.load('600 40px Figtree'),...[...document.images].map(i=>i.decode().catch(()=>{}))]);
