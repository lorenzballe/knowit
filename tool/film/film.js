gsap.registerPlugin(CustomEase,DrawSVGPlugin,MotionPathPlugin);
CustomEase.create('snap','M0,0 C0.16,1 0.3,1 1,1');CustomEase.create('glide','M0,0 C0.2,0 0,1 1,1');
const DUR=73,film=document.getElementById('film'),tl=gsap.timeline({paused:true});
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

const RB='#FFE600,#A6FF00,#00D451,#00E5A0,#00D9D9,#00A6FF,#2B5CFF,#6E3AFF,#C13AFF,#FF00A8,#FF2D5F,#FF3B30,#FF7A1A,#FFB000';
const rainbow=(e,extra='')=>{e.style.cssText+=`;background:linear-gradient(90deg,${RB});-webkit-background-clip:text;background-clip:text;color:transparent;${extra}`};
// a small copy of a filmed card, for when many play at once
const small=(p,id,a,b,map,css)=>{const d=clip(p,id,a,b,map,css,520,861);clips[clips.length-1].id='s_'+id;return d};
// twenty upright bands of colour across the screen; f(t,i) gives [top, height, x shift, width] from 0 to 1
function bands(s,f,a,b,z=50){const d=el(s,'',`position:absolute;inset:0;z-index:${z}`);const e=SUB.map((c,i)=>el(d,'',`position:absolute;left:0;top:0;width:97px;height:1080px;transform-origin:0 0;background:linear-gradient(180deg,rgba(255,255,255,.28),rgba(255,255,255,0) 45%,rgba(0,0,0,.14)),${c[2]}`));d.style.display='none';tick(0,DUR+1,t=>{const on=t>=a&&t<b;d.style.display=on?'block':'none';if(on)e.forEach((x,i)=>{const [y,h,l,w]=f(t,i);x.style.display=h>.001&&w>.001?'block':'none';tr(x,`translate(${l}px,${y*1080}px) scale(${w},${h})`)})});return d}
// one band passes, colour after colour, and the next scene is behind it
const over=el(film,'','position:absolute;inset:0;z-index:5;overflow:hidden');
const sweep=(s,t0,up=1)=>bands(over,(t,i)=>{const o=(up>0?i:19-i)*.012,u=E.io(part(t,t0-.34+o,t0+o)),v=E.io(part(t,t0+.02+o,t0+.36+o));return up>0?[1-u,u-v,i*96,1].map((q,k)=>k===0?(v>0?0:1-u):k===1?(v>0?1-v:u):q):[v>0?v:0,v>0?1-v:u,i*96,1]},t0-.36,t0+.62,90);

/* ═══ 1 · an hour of scrolling: real films, real colours ═══ */
const s1=scene(0,8);
const REEL=[['22732','juniper.the.cat','he knows what he did','412K'],['41859','slowbrew','first pour of the day','88K'],['51757','movesbyk','part 2 is even better','1.2M'],['51500','above.the.sea','take me back','640K'],['44007','sliceclub','wait for the pull','931K'],['4157','nightsky','sound on','2.1M'],['5111','sugarstudio','make a wish','77K'],['1479','biscuit.daily','POV: you said “walk”','1.8M'],['50433','neon.room','who else is still up','356K'],['10434','freshcut','so satisfying','504K'],['63','redline','one day','219K'],['1191','goldenhour','no filter','690K'],['4188','frontrow','I was there','1.4M'],['1168','bloom','colour of the week','45K'],['4447','2am.city','somewhere at 2 a.m.','810K'],['10429','citrus','oddly calming','98K'],['1545','those.eyes','look closer','2.4M'],['830','bpm','wait for the drop','377K'],['5107','sugarstudio','just one slice','1.1M'],['677','powderpaint','in slow motion','602K'],['4067','citylights','30 seconds of peace','143K'],['372','bigbite','rate this out of 10','720K'],['51283','movesbyk','part 47','3.3M'],['4035','northbound','it moved!!','905K'],['1548','goodboys','his name is Oreo','1.6M'],['50800','citrus','you can smell this','64K'],['4127','bpm','the crowd was wild','288K'],['2168','goldenhour','last day of summer','512K'],['371','glossed','the shade though','427K'],['4103','juniper.the.cat','if I fits','2.7M'],['10419','freshcut','market haul','39K'],['41108','sweet.tooth','watch till the end','866K'],['1778','those.eyes','5 more minutes','1.9M'],['4064','nightsky','happy new year','154K'],['10428','freshcut','day 12 of juice','58K'],['44001','sliceclub','last piece, who wants it','333K']];
const heart=(c='#fff')=>`<svg viewBox="0 0 24 24" style="position:static;width:2.9em;height:2.9em"><path d="M12 21C5 15.5 2 12 2 8a5 5 0 0 1 10-1.6A5 5 0 0 1 22 8c0 4-3 7.500-10 13z" fill="${c}"/></svg>`;
function reel(p,k,w,css='',like=0){const [id,who,cap,n]=REEL[((k%36)+36)%36],h=w*16/9;const d=el(p,`<canvas width="576" height="1024" style="position:absolute;left:0;top:0;width:100%;height:100%"></canvas><div style="position:absolute;inset:0;background:linear-gradient(180deg,rgba(0,0,0,.16),transparent 18%,transparent 62%,rgba(0,0,0,.62))"></div>
<div style="position:absolute;right:1em;bottom:9em;display:flex;flex-direction:column;align-items:center;gap:1.5em;filter:drop-shadow(0 .1em .4em rgba(0,0,0,.45))"><div style="text-align:center">${heart(like?'#FF2D5F':'#fff')}<div style="font:700 1.15em Figtree;margin-top:-.1em">${n}</div></div><svg viewBox="0 0 24 24" style="position:static;width:2.7em;height:2.7em"><path d="M12 3C6.500 3 2 6.700 2 11.300c0 2.500 1.300 4.700 3.400 6.200L4.800 21.500l4.400-2.200c.9.200 1.800.3 2.800.3 5.500 0 10-3.700 10-8.300S17.500 3 12 3z" fill="#fff"/></svg><svg viewBox="0 0 24 24" style="position:static;width:2.7em;height:2.7em"><path d="M13.500 4v4.300C6.500 9 3 13.500 2 20c3-4 6.500-5.600 11.500-5.600V19L22 11.500z" fill="#fff"/></svg></div>
<div style="position:absolute;left:1.3em;bottom:1.700em;text-shadow:0 .1em .5em rgba(0,0,0,.5)"><div style="display:flex;align-items:center;gap:.7em"><div style="width:2.500em;height:2.500em;border-radius:50%;background:linear-gradient(135deg,${SUB[(k*7%20+20)%20][2]},${SUB[(k*7%20+26)%20][2]});border:.16em solid #fff"></div><b style="font:700 1.4em Figtree">${who}</b></div><div style="font:500 1.35em Figtree;margin-top:.5em">${cap}</div></div>`,`position:absolute;width:${w}px;height:${h}px;border-radius:${w*.085}px;overflow:hidden;font-size:${w/30}px;color:#fff;background:#111;${css}`);
 d._=[d.firstChild.getContext('2d'),id,-1,(k*37%150+150)%150];return d}
const play=(d,t)=>{const [g,id,last,o]=d._;let n=(Math.floor(t*30)+o)%298;if(n>149)n=298-n;if(n===last)return;d._[2]=n;return rframe(id,n).then(i=>g.drawImage(i,0,0,576,1024))};
const rc=new Map();async function rframe(id,n){const u=`r/${id}/${String(n+1).padStart(3,'0')}.jpg`;if(rc.has(u))return rc.get(u);const i=new Image();i.src=u;await i.decode();rc.set(u,i);if(rc.size>150)rc.delete(rc.keys().next().value);return i}
{// the wall: nine columns, each running its own way
 const TW=300,TH=TW*16/9,G=24,wall=el(s1,'','position:absolute;left:960px;top:540px;width:0;height:0'),cols=[];
 for(let x=-4;x<=4;x++){const n=5,c=[];for(let y=0;y<n;y++)c.push(reel(wall,(x+4)*4+y*7+(x===0?0:3),TW,'left:0;top:0;will-change:transform',(x+y)%4===0));cols.push([x,c])}
 // one phone, drawn by a line of light, then switched on
 const FS=[0,1,2,7,5],ph=el(s1,'','position:absolute;left:744px;top:60px;width:432px;height:960px');
 const scr=el(ph,'','position:absolute;left:10px;top:10px;width:412px;height:940px;border-radius:58px;overflow:hidden;background:#000');const feed=FS.map((k,i)=>{const r=reel(scr,k,529,`left:-58px;top:${i*940}px;border-radius:0`,i%2===0);r.style.height='940px';r.children[2].style.right='7em';r.children[3].style.left='5em';return r});
 el(ph,`<svg width="432" height="960"><rect x="4" y="4" width="424" height="952" rx="66" fill="none" stroke="#2c2c2e" stroke-width="8" class="b"/><rect x="4" y="4" width="424" height="952" rx="66" fill="none" stroke="#fff" stroke-width="5" class="l" style="filter:drop-shadow(0 0 14px #fff)"/><rect x="153" y="24" width="126" height="36" rx="18" fill="#000" class="i"/></svg>`,'position:absolute;inset:0');
 const L=ph.querySelector('.l'),B=ph.querySelector('.b'),I=ph.querySelector('.i');
 const sw=[[1.75,1],[2.375,2],[2.875,3],[3.25,4]];
 tick(0,3.75,async t=>{tl.set(L,{drawSVG:`${50-50*E.io(part(t,.1,1))}% ${50+50*E.io(part(t,.1,1))}%`});const on=E.o3(part(t,.98,1.16));show(L,1-part(t,1,1.5));show(B,on);show(I,on);show(scr,on);let p=0;for(const [a,v] of sw)p=lerp(p,v,E.out(part(t,a,a+.55)));tr(ph,`scale(${lerp(.94,1,E.out(part(t,.9,1.6)))})`);feed.forEach(r=>tr(r,`translateY(${-p*940}px)`));const z=Math.floor(p);await Promise.all(feed.map((r,i)=>i>=z&&i<=z+1&&on?play(r,t):0))});
 const off=t0=>{const t=t0<5.4?t0:5.4+.25*E.o3(part(t0,5.4,6.15));const u=Math.max(0,t-3.5);return 560*u+300*u**2.7};
 tick(3.2,8,async t=>{const z=lerp(1.63,.78,E.io(part(t,3.5,5.3)));tr(wall,`scale(${z}) rotate(${-5*E.io(part(t,3.6,5.4))}deg)`);const H=TH+G,w=[];cols.forEach(([x,c],j)=>{const n=c.length,T=n*H,dir=x%2?-1:1,s=off(t)*(1+.12*Math.sin(x*2.3))*dir;c.forEach((r,i)=>{let y=((i*H-s)%T+T)%T;if(y>T-H*1.6)y-=T;y-=H*1.0-(n-5)*H/2+(x?0:0);const X=x*(TW+G);tr(r,`translate(${X-TW/2}px,${y+TH/2-H*0}px)`);const vis=Math.abs(X*z)<1300&&Math.abs((y+TH)*z)<1150;show(r,vis?(x===0?1:part(t,3.5,3.75)):0);if(vis&&t>3.4)w.push(play(r,t));r._p=[X,(y+TH/2)+TH/2-H*0]})});await Promise.all(w)});
 tick(0,8,t=>{show(ph,t<3.5?1:0);show(wall,t>=3.5?1:0)});
 const l=H(s1,'You opened',150,470,112),r=H(s1,'your phone.',1235,470,112);inn(l,.95,{s:.09});inn(r,1.2,{s:.09});tl.to([l,r],{opacity:0,duration:.2},3.3);
 const shd=el(s1,'','position:absolute;inset:0;background:radial-gradient(760px 330px at 960px 540px,rgba(0,0,0,.80),rgba(0,0,0,.5) 48%,rgba(0,0,0,0) 100%)');tick(0,8,t=>show(shd,part(t,3.6,4.1)));
 const ck=el(s1,'9:04','left:0;width:1920px;text-align:center;top:385px;font-size:270px;font-variant-numeric:tabular-nums;color:#fff','h');
 tick(0,8,t=>{const m=Math.round(60*Math.pow(part(t,4,5.85),1.25)),h=9+Math.floor((4+m)/60),mm=(4+m)%60;ck.textContent=`${h}:${String(mm).padStart(2,'0')}`;show(ck,t<6?E.o3(part(t,3.6,3.95)):0);tr(ck,`scale(${lerp(.8,1,E.out(part(t,3.6,4.3)))+.1*part(t,4,6)})`)});
 // the hour is over: the films go out one by one, like windows at night, the farthest first
 const L2=H(s1,'An hour *went* *by.*',null,455,160,'color:#fff');inn(L2,6.05,{s:.08,d:.5});tl.to(L2,{opacity:0,duration:.25},7.72);
 const rr=rnd(9),all=cols.flatMap(([x,c])=>c.map(r=>[r,rr()]));
 tick(3.2,8,t=>all.forEach(([r,q])=>{const [x,y]=r._p||[0,0];if(t<6.2)r._o=6.35+1.15*cl(1-Math.hypot(x,y)/1500)*.8+q*.28;const v=1-part(t,r._o,r._o+.09);r.style.filter=v<1?`brightness(${v})`:''}));}

/* ═══ 2 · the question that has no answer ═══ */
const s2=scene(8,15.5);
{const a=H(s2,'Name one thing|you learned.',null,230,150);inn(a,8.1,{s:.1});tl.to(a,{opacity:0,y:-30,duration:.3,ease:'power2.in'},12.0);
 // the one thing that comes to mind, in somebody's own hand, and nothing after it
 const an=el(s2,'<span>There was a cat</span><b>.</b><b>.</b><b>.</b>','position:absolute;left:0;width:1920px;top:655px;text-align:center;font:400 132px/1.4 Pen;color:#d8d4ca;white-space:nowrap'),aw=an.firstChild,ad=[...an.querySelectorAll('b')];aw.style.cssText='display:inline-block;padding:0 14px';ad.forEach(d=>d.style.cssText='font-weight:400;padding-left:10px');
 tick(8,15.5,t=>{aw.style.clipPath=`inset(-20% ${100-100*part(t,9.6,10.65)}% -20% 0)`;ad.forEach((d,i)=>show(d,t>=10.85+i*.25?1:0));show(an,1-part(t,12.0,12.3));tr(an,`translateY(${-30*E.in(part(t,12.0,12.3))}px)`)});
 const b=typed(s2,'So we built an app|that makes you *think.*',null,390,150,12.45,14.1,15.5);tick(8,15.5,t=>show(b,t<12.4?0:1-part(t,15.28,15.48)))}

// A tree made of light: grown branch by branch, then given back to the air it came from.
const Tree=(()=>{const r=rnd(11),g=()=>{let u=0;for(let i=0;i<4;i++)u+=r();return(u-2)*.87};const P=[];
 const V=(x,y,z)=>[x,y,z],add=(a,b,k=1)=>[a[0]+b[0]*k,a[1]+b[1]*k,a[2]+b[2]*k],len=a=>Math.hypot(...a),nor=a=>{const l=len(a)||1;return[a[0]/l,a[1]/l,a[2]/l]};
 const tips=[];(function grow(p,d,L,w,t,k){const n=9;let q=p,dir=d;for(let i=0;i<n;i++){dir=nor(add(dir,[g()*.16,g()*.10+.035,g()*.16]));const q2=add(q,dir,L/n),m=Math.max(5,Math.round((k<2?900:k<4?170:k<6?46:15)*L*Math.sqrt(w)*2.2));for(let j=0;j<m;j++){const u=r(),a=r()*6.283,ww=w*(1-.32*(i+u)/n),s=Math.cos(a)*ww,c=Math.sin(a)*ww,b=add(q,add(q2,q,-1),u);P.push([b[0]+s,b[1],b[2]+c,t+(i+u)/n*L*.21,.42+.7*r(),0,k])}q=q2}
   const te=t+L*.21;if(k>=5)tips.push([q,te]);if(k>=7)return;const kids=k<1?4:k<5?3:2,off=r()*6.283;for(let i=0;i<kids;i++){const a=off+i/kids*6.283+g()*.35,sp=k<1?.62:.55+.2*r(),nd=nor([dir[0]*(1-sp*.4)+Math.cos(a)*sp,dir[1]*(1-sp*.4)+.10,dir[2]*(1-sp*.4)+Math.sin(a)*sp]);grow(q,nd,L*(.70+.12*r()),w*.60,te,k+1)}})([0,0,0],[0,1,0],1.25,.125,0,0);
 // roots
 for(let i=0;i<9;i++){let a=i/9*6.283+g()*.3,q=[0,.03,0];for(let j=0;j<46;j++){a+=g()*.13;const st=.032;q=[q[0]+Math.cos(a)*st,q[1]-.006-.012*r(),q[2]+Math.sin(a)*st];for(let e=0;e<8;e++)P.push([q[0]+g()*.018*(1-j/50),q[1]+g()*.014,q[2]+g()*.018,.02+j*.006,.25+.45*r(),0,1])}}
 const nl=Math.min(62000/tips.length,40);for(const [q,t] of tips)for(let j=0;j<nl;j++){const s=.085+.12*r();P.push([q[0]+g()*s*1.25,q[1]+g()*s,q[2]+g()*s*1.25,t+.02+.22*r(),.28+.8*r()*r(),1,8])}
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
function treeLayer(p){const d=el(p,'<canvas width="1920" height="1080" style="position:absolute;left:0;top:0"></canvas>','position:absolute;inset:0'),g=d.firstChild.getContext('2d');const s1=document.createElement('canvas');s1.width=480;s1.height=270;const sg=s1.getContext('2d');const st={grow:0,air:0,ring:0,rot:0,cx:1330,cy:545,H:960,lum:.5,hue:0,spin:0,RR:285,a:1};
 return{d,st,put(){const c=Tree.draw(st);g.globalCompositeOperation='source-over';g.globalAlpha=1;g.filter='none';g.drawImage(c,0,0);sg.filter='blur(3px)';sg.globalCompositeOperation='copy';sg.drawImage(c,0,0,480,270);g.globalCompositeOperation='lighter';g.globalAlpha=.55;g.imageSmoothingQuality='high';g.drawImage(s1,0,0,1920,1080);sg.filter='blur(14px)';sg.drawImage(c,0,0,480,270);g.globalAlpha=.5;g.drawImage(s1,0,0,1920,1080);d.style.opacity=st.a}}}

const LEN={"space-hundred-billion-galaxies": 285, "space-red-moon-eclipse": 250, "food-shark-fin-soup": 223, "life-permanent-time-choice": 244, "human_body-dream-switch": 282, "medicine-eclipse-blind-spot": 260, "technology-yellow-button-anomaly": 273, "food-estimated-weight-mark": 247, "new-cinema": 400, "economics-gulf-idle-fleet": 195, "new-art": 429, "economics-resource-curse-flask": 158, "new-pop": 400, "weird_facts-air-holds-you-up": 264, "science-knotted-molecule": 247, "new-music": 414, "weird_facts-covered-ferris-wheel": 116, "history-franklin-cannon-shutters": 214, "science-glass-fused-rock": 206, "nature-nacre-two-components": 194, "science-blue-aerogel": 202, "psychology-stroop-other-way": 264, "economics-hormuz-oil-cut": 117, "maths-collatz-peak": 331, "technology-sky-airspace-blocks": 211, "new-language": 400, "space-frozen-horizon-light": 178, "space-corona-outshone": 262, "language-lost-scripts-3": 247, "science-zero-g-smoke": 160, "life-jerks-dont-climb": 286, "music-piano-1": 316, "cinema-cgi-7": 250, "space-bones-in-orbit": 368, "nature-longest-straw": 184, "maths-mercator-russia": 239, "new-nature": 400, "history-atmosphere-fusion-fire": 183, "psychology-stranger-distance": 155, "art-florence-5": 231, "human_body-radiation-breaks-dna": 286, "pop_culture-denim-6": 291, "philosophy-zeno-4": 523, "sport-ancient-2": 244, "technology-eshima-rigid-frame": 217, "new-huh": 325, "nature-mariana-trench-depth": 188, "maths-knot-tricolorability": 220, "life-48-hour-shelter": 263, "technology-centrifugal-clutch": 186, "weird_facts-skin-of-aerogel": 214};
const WALL=["economics", "economics", "economics", "economics", "sport", "sport", "nature", "nature", "science", "science", "science", "science", "science", "science", "science", "science", "maths", "maths", "maths", "maths", "language", "language", "technology", "technology", "technology", "technology", "space", "space", "space", "space", "space", "space", "space", "space", "philosophy", "cinema", "cinema", "psychology", "psychology", "psychology", "music", "music", "weird_facts", "weird_facts", "weird_facts", "art", "art", "pop_culture", "pop_culture", "human_body", "human_body", "human_body", "human_body", "medicine", "medicine", "medicine", "medicine", "food", "food", "history", "history", "history", "life", "life", "thinking", "thinking", "thinking", "thinking", "thinking", "thinking"];
const mapOf=(x,a)=>t=>Math.min(LEN[x[0]],keys(...x[1])(t-a));
// one card a subject, in the order of the colour wheel
const TW=[['economics-hormuz-oil-cut',[[0,69],[.9,80],[1.4,90]]],['sport-ancient-2',[[0,78],[1.4,134]]],['nature-longest-straw',[[0,76],[1.4,150]]],['science-zero-g-smoke',[[0,69],[.2,76],[.9,112],[1.4,150]]],['maths-knot-tricolorability',[[0,62],[.5,66],[1.1,86],[1.5,100]]],['new-huh',[[0,96],[.9,205],[1.1,212],[1.45,240]]],['technology-eshima-rigid-frame',[[0,56],[.4,64],[1.5,190]]],['space-corona-outshone',[[0,66],[1.4,128]]],['philosophy-zeno-4',[[0,292],[1.4,402]]],['new-cinema',[[0,110],[1.3,280]]],['psychology-stranger-distance',[[0,76],[1.3,111]]],['new-music',[[0,76],[1.4,280]]],['weird_facts-covered-ferris-wheel',[[0,58],[.6,74],[1.4,100]]],['new-art',[[0,80],[1.3,300]]],['new-pop',[[0,80],[1.3,266]]],['human_body-dream-switch',[[0,60],[1.4,104]]],['medicine-eclipse-blind-spot',[[0,56],[1.4,120]]],['food-shark-fin-soup',[[0,58],[1.5,110]]],['history-franklin-cannon-shutters',[[0,62],[.6,72],[1.2,100]]],['life-jerks-dont-climb',[[0,72],[1.4,140]]]];

/* ═══ 3 · Astute: the app's own mark, a hand of twenty cards, made of the real ones ═══ */
const s3=scene(15.5,21.5);
{const O=el(s3,'','position:absolute;left:960px;top:1215px;width:0;height:0');
 const cs=TW.map((x,i)=>small(O,x[0],15.5,21.5,mapOf(x,16.6+i*.09),'left:-150px;top:-1130px;width:300px;height:497px;border-radius:30px;transform-origin:150px 1130px;box-shadow:-14px 0 40px rgba(0,0,0,.45)'));
 const fl=el(s3,'','position:absolute;inset:0;background:radial-gradient(760px 430px at 960px 1010px,#000 52%,rgba(0,0,0,0))');
 tick(15.5,21.5,t=>{const e=E.glide(part(t,15.6,17.5)),u=t-15.5,x=E.in(part(t,20.9,21.45));cs.forEach((d,i)=>{const a=(i-9.5)*lerp(.25,8.6,e)+lerp(-10,0,e)+(u-2)*1.1+x*70,k=E.out(part(t,15.5+i*.012,16.2+i*.012));tr(d,`rotate(${a}deg) translateY(${(1-k)*900}px)`);show(d,k)})});
 const ii=H(s3,'Introducing',null,672,54,'font-family:Figtree;font-weight:500;letter-spacing:-.01em;color:#c9c8c3');inn(ii,16.3);
 const n=el(s3,[...'Astute'].map(c=>`<span class="w" style="margin:0">${c}</span>`).join(''),'left:0;width:1920px;text-align:center;top:715px;font-size:290px;letter-spacing:-.045em;color:#fff','h');tl.fromTo(n.querySelectorAll('.w'),{y:150,opacity:0,filter:'blur(18px)'},{y:0,opacity:1,filter:'blur(0px)',duration:1,ease:'snap',stagger:.06},16.75);
 tl.to([...ws(ii),...n.querySelectorAll('.w')],{opacity:0,y:-40,duration:.3,ease:'power2.in',stagger:.01},21.0)}

// the same scenes at another time: every clock in them moves by d seconds
const moved=d=>[(a,b,f)=>tick(a+d,b+d,t=>f(t-d)),(a,b)=>scene(a+d,b+d),(e,t,o)=>inn(e,t+d,o),(e,t,o)=>out(e,t+d,o),{to:(e,v,p)=>tl.to(e,v,p+d),fromTo:(e,a,b,p)=>tl.fromTo(e,a,b,p+d),set:(e,v)=>tl.set(e,v)},(p,id,a,b,m,...r)=>clip(p,id,a+d,b+d,t=>m(t-d),...r),(p,id,a,b,m,...r)=>small(p,id,a+d,b+d,t=>m(t-d),...r)];
((tick,scene,inn,out,tl,clip,small)=>{
/* ═══ 7 · twenty subjects, one long ribbon ═══ */
const s7=scene(38,46);
{const O=el(s7,'','position:absolute;inset:0;perspective:1500px;overflow:hidden'),g=el(O,'','position:absolute;left:960px;top:412px;width:0;height:0;transform-style:preserve-3d');
 const U=t=>lerp(-1.1,18.9,.5*part(t,38,46)+.5*gsap.parseEase('sine.inOut')(part(t,38,46)));const at=i=>{let a=38,b=46;for(let k=0;k<30;k++){const m=(a+b)/2;U(m)<i?a=m:b=m}return a};
 const cs=TW.map((x,i)=>{const a=at(i);return clip(g,x[0],a-1.2,a+1.2,mapOf([x[0],x[1]],a-.75),'left:-214px;top:-354px;width:428px;height:708px;border-radius:44px;backface-visibility:hidden')});
 tick(38,46,t=>{const u=U(t),e=E.out(part(t,38,38.8));cs.forEach((d,i)=>{const q=i-u;if(Math.abs(q)>3.2){d.style.display='none';return}d.style.display='block';tr(d,`translateZ(${1500+lerp(-500,0,e)}px) rotateY(${-q*17.7}deg) translateZ(-1500px) scale(.98)`)});show(O,e)});
 const q1=H(s7,'*Five* cards a day.',null,872,130);inn(q1,38.5,{s:.07});tl.to(q1,{opacity:0,y:-30,duration:.22},41.9);const q2=H(s7,'New ones *tomorrow.*',null,872,130);inn(q2,42.15,{s:.07});tl.to(q2,{opacity:0,y:-30,duration:.22},45.4)}

})(...moved(-16.5));
((tick,scene,inn,out,tl,clip,small)=>{
/* ═══ 8 · the ribbon doubles, and the words stand between the two ═══ */
const s8=scene(46,52);
{const O=el(s8,'','position:absolute;inset:0;perspective:2000px;overflow:hidden'),g=el(O,'','position:absolute;left:960px;top:540px;width:0;height:0;transform-style:preserve-3d');
 const W=196,HH=325,AN=6.1,R=2000,row=[[],[]];
 const DB=[["000", null], ["h02", "#FFE600"], ["001", null], ["002", null], ["h01", "#FFE600"], ["003", null], ["004", null], ["005", null], ["006", null], ["007", null], ["008", null], ["h24", "#00E093"], ["009", null], ["010", null], ["011", null], ["h26", "#00E093"], ["012", null], ["013", null], ["014", null], ["h32", "#00E093"], ["015", null], ["016", null], ["h13", "#0FA06E"], ["017", null], ["018", null], ["019", null], ["020", null], ["021", null], ["022", null], ["h41", "#00A3FF"], ["023", null], ["024", null], ["h43", "#00A3FF"], ["025", null], ["026", null], ["h40", "#5B84FF"], ["027", null], ["028", null], ["029", null], ["030", null], ["031", null], ["032", null], ["033", null], ["034", null], ["035", null], ["h00", "#8B5CFF"], ["036", null], ["037", null], ["038", null], ["039", null], ["040", null], ["041", null], ["042", null], ["043", null], ["044", null], ["045", null], ["046", null], ["047", null], ["048", null], ["049", null], ["050", null], ["051", null], ["052", null], ["053", null], ["h19", "#FF3B30"], ["054", null], ["055", null], ["056", null], ["057", null], ["058", null], ["059", null], ["h04", "#FFB400"], ["060", null], ["061", null], ["062", null], ["063", null], ["064", null], ["065", null], ["066", null], ["067", null], ["068", null], ["069", null]];DB.forEach(([f,c],i)=>row[i%2].push(el(g,`<img src="a/x/${f}.jpg" style="display:block;width:${W}px;height:${HH}px">${c?`<u style="position:absolute;inset:0;border:5px solid ${c};border-radius:22px"></u>`:''}`,`position:absolute;left:${-W/2}px;top:${-HH/2}px;border-radius:22px;overflow:hidden;backface-visibility:hidden`)));
 tick(46,52,t=>{const e=E.out(part(t,46,46.9)),x=E.in(part(t,51.4,51.95)),u=t-46;row.forEach((c,k)=>{const s=k?1:-1,o=k?25-u*2.1-(1-e)*6:9+u*2.1+(1-e)*6;c.forEach((d,i)=>{const q=i-o;if(Math.abs(q)>8.8){d.style.display='none';return}d.style.display='block';tr(d,`translateY(${s*(352+(1-e)*420+x*520)}px) translateZ(${R}px) rotateY(${-q*AN}deg) translateZ(${-R}px)`)})})});
 const a=H(s8,'Twenty subjects.|*One* sharp mind.',null,398,136);inn(a,46.75,{s:.12});tl.to(a,{opacity:0,duration:.25},51.45)}


})(...moved(-16.5));
/* ═══ 6 · two questions, seen from inside the card ═══ */
const s6=scene(35.5,56.5);
{const YE='#FFC21A',RE='#FF4B3E',GR='#00D451',fmt=n=>Math.round(n).toLocaleString('en-US');
 const span=(d,a,b)=>{d.style.display='none';tick(35.5,56.5,t=>d.style.display=t>=a&&t<b?'block':'none')};
 const ss=x=>x*x*x*(x*(6*x-15)+10);
 // a camera on a card: at each time, the point of the card it looks at (x, y, the card being 366 wide), how large, where on the screen, and how it is turned
 const cam=(d,K)=>t=>{let i=0;while(i<K.length-2&&t>=K[i+1][0])i++;const a=K[i],b=K[i+1],u=ss(part(t,a[0],b[0])),v=a.map((x,j)=>lerp(x,b[j],u)),w=Math.sin(t*1.3)*.9,z=Math.cos(t*1.05)*.7;tr(d,`translate3d(${960+v[4]}px,${540+v[5]}px,0) rotateX(${v[6]+z}deg) rotateY(${v[7]+w}deg) rotateZ(${v[8]}deg) scale(${v[3]/2.5}) translate(${-v[1]*2.5}px,${-v[2]*2.5}px)`)};
 const xcard=(p,id,a,b,map,r)=>{const d=el(p,'<canvas width="1830" height="3030" style="width:915px;height:1515px;display:block"></canvas>',`position:absolute;left:0;top:0;width:915px;height:1515px;transform-origin:0 0;border-radius:${r}px;overflow:hidden`,'card'),c=d.firstChild;clips.push({c,g:c.getContext('2d'),id:'x_'+id,a,b,map,w:1830,h:3030,last:-1});return d};
 const finger=d=>el(d,'','position:absolute;left:-55px;top:-55px;width:110px;height:110px;border-radius:50%;background:rgba(255,255,255,.34);box-shadow:0 0 0 6px rgba(255,255,255,.9),0 5px 25px rgba(0,0,0,.25)');
 const sm=x=>x*x*(3-2*x);
 // how many galaxies
 const A=el(s6,'','position:absolute;inset:0;perspective:2200px;overflow:hidden');span(A,35.5,42.15);
 const nA=keys([35.5,68],[37.95,70],[40,130],[40.3,137],[40.8,152],[41,164],[41.6,172],[42.15,190]),ca=xcard(A,'space-hundred-billion-galaxies',35.5,42.15,nA,60),fa=finger(ca);
 const cA=cam(ca,[[35.5,183,303,1.6,500,1150,18,-30,8],[36.4,183,303,1.66,480,0,5,-17,3],[37.3,183,303,1.7,470,0,4,-14,2.5],[38.1,92,318,4.5,0,40,12,14,-3],[40,165,330,4.5,0,40,10,-7,1],[40.65,188,440,5.3,0,0,20,-10,2],[41.55,186,446,5.25,0,0,15,-4,1],[42.15,183,235,15,0,0,0,0,0]]);
 const on=el(ca,'80%','position:absolute;left:543.5px;top:1107.8px;width:143.7px;height:94.4px;border-radius:48px;background:#fff;color:#2B5CFF;font:800 34px/94.4px Figtree;text-align:center;box-sizing:border-box');tick(35.5,42.15,t=>{const p=part(t,41,41.1);show(on,p);tr(on,`scale(${1-.07*Math.sin(Math.PI*part(t,40.92,41.25))})`)});
 const qa=H(A,'How many|galaxies|are there?',170,300,170);inn(qa,35.75,{s:.08});tl.to(qa,{x:-1100,opacity:0,duration:.5,ease:'power3.in'},37.35);
 const bk=el(s6,'','position:absolute;inset:0;background:#000;opacity:0');
 tick(35.5,56.5,t=>{show(bk,t<43?part(t,41.8,42.1):0)});
 tick(35.5,42.15,t=>{cA(t);const p=sm(part(nA(t),70,130));tr(fa,`translate(${(43+118*p)*2.5}px,${384*2.5}px) scale(${1-.15*part(t,37.8,37.95)+.2*part(t,40,40.2)})`);show(fa,part(t,37.4,37.8)*(1-part(t,40,40.25)))});
((tick,scene,inn,out,tl,clip,small)=>{
 const span=(d,a,b)=>{d.style.display='none';tick(36.5,57.5,t=>d.style.display=t>=a&&t<b?'block':'none')};
 // the answer: the camera goes back until all of them are in
 const C=el(s6,'<canvas width="1920" height="1080" style="position:absolute;left:0;top:0"></canvas>','position:absolute;inset:0');span(C,43,47);const cx=C.firstChild.getContext('2d'),rr=rnd(21),ST=[...Array(5200)].map(()=>{const a=rr()*6.2832,q=Math.sqrt(rr());return[Math.cos(a)*q,Math.sin(a)*q,Math.pow(rr(),.55),rr(),rr()]});
 const ca=el(C,'You said','left:0;width:1920px;text-align:center;top:310px;font-size:72px;color:#c9c8c3','h'),cn=el(C,'','left:0;width:1920px;text-align:center;top:415px;font-size:215px;color:#fff;font-variant-numeric:tabular-nums','h');
 const cm=H(C,'*100,000* times more.',null,690,96);cm.querySelector('.k').style.color=RE;inn(cm,45.45,{s:.08});
 tick(43,47,t=>{const u=E.io(part(t,43.55,45.05)),z=.12+.88*u;cx.clearRect(0,0,1920,1080);for(const [x,y,b,s,c] of ST){if(z<b)continue;const k=Math.exp(-(z-b)*1.15)*1500*(1-.12*part(t,45,47)),X=960+x*k,Y=540+y*k;if(X<-9||X>1929||Y<-9||Y>1089)continue;const d=Math.hypot((X-960)/900,(Y-545)/230),q=(.5+s*s*2.2)*(1.5-z*.5);cx.globalAlpha=Math.min(1,(z-b)*14)*(.3+.6*s)*cl(d*d*.75-.32);cx.fillStyle=c<.55?'#fff':c<.85?'#8FAAFF':'#FFD98A';cx.beginPath();cx.ellipse(X,Y,q*1.5,q*.85,c*6,0,7);cx.fill()}
  cn.textContent=fmt(Math.pow(10,6+5*u));ca.textContent=t<43.6?'You said':t<45?'':'There are about';show(C,part(t,43,43.2)*(1-part(t,46.75,46.98)));tr(cn,`scale(${1+.06*Math.sin(Math.PI*part(t,45,45.3))})`)});
 // what that says about you
 const D=el(s6,'','position:absolute;inset:0');span(D,47,50.1);const d1=H(D,'You were *80%* *sure.*',null,330,172),d2=H(D,'And *100,000* *times* *off.*',null,550,172);d1.querySelectorAll('.k').forEach(e=>e.style.color=YE);d2.querySelectorAll('.k').forEach(e=>e.style.color=RE);inn(d1,47.05,{s:.08});inn(d2,48.1,{s:.1});tl.to([d1,d2],{opacity:0,y:-40,duration:.28,ease:'power2.in'},49.75);
})(...moved(-1));
 // what a tree is made of: it grows out of a seed, and goes back to the air it came from
 const T=el(s6,'','position:absolute;inset:0');span(T,48.4,56.5);const TR=treeLayer(T);Object.assign(TR.st,{cx:1405,cy:545,H:900,lum:.36});
 const qt=H(T,'Where does|a tree’s mass|come from?',170,300,160);inn(qt,49.1,{s:.1});tl.to(qt,{opacity:0,y:-40,duration:.25,ease:'power2.in'},51.3);
 const g1=H(T,'“The soil.”',170,360,170),g2=el(T,'90% sure',`left:170px;top:610px;font:800 74px/140px Figtree;color:#10100c;background:${YE};border-radius:70px;padding:0 58px;position:absolute;white-space:nowrap`);inn(g1,51.55,{s:.1});tick(48.4,56.5,t=>{const p=part(t,52.25,52.5);show(g2,p*(1-part(t,53.4,53.6)));tr(g2,`scale(${lerp(.7,1,E.out(p))})`)});tl.to(g1,{opacity:0,duration:.2},53.4);
 const r1=H(T,'It’s 95%',170,300,150),r2=H(T,'*air.*',160,440,400);r2.querySelectorAll('.k').forEach(e=>e.style.color='#9FE8FF');inn(r1,53.75,{s:.1});inn(r2,54.1,{s:.1});tl.to([r1,r2],{opacity:0,y:-40,duration:.3,ease:'power2.in'},56.1);
 tick(48.4,56.5,t=>{const s=TR.st;s.grow=Math.pow(part(t,48.5,51.6),.8);s.air=.98*ss(part(t,53.5,56.6))+0;s.rot=1.2+(t-48.5)*.16;s.a=1-part(t,56.2,56.48);TR.put()})}

/* ═══ 7 · sure, and right: the size of each word is the size of the thing ═══ */
const s11=scene(56.5,63);
{const YE='#FFC21A',GR='#1FD68F',RE='#FF4B3E',big=(w,y,c)=>{const d=el(s11,w,`left:830px;top:${y}px;font-size:420px;line-height:420px;color:${c};transform-origin:0 78%;white-space:nowrap`,'h');return d};
 const w1=big('sure.',70,YE),w2=big('right.',510,GR);
 const a1=H(s11,'You felt this',170,345,96),a2=H(s11,'You were this',170,785,96);inn(a1,56.6,{s:.07});inn(a2,57.95,{s:.07});tl.to([a1,a2],{opacity:0,x:-60,duration:.25,ease:'power2.in'},59.4);
 const h1=H(s11,'Astute shows|you *the* *gap.*',170,430,96),h2=H(s11,'*You*|close it.',170,400,130);h1.querySelectorAll('.k').forEach(e=>e.style.color=RE);inn(h1,59.55,{s:.07});tl.to(h1,{opacity:0,x:-60,duration:.25,ease:'power2.in'},60.8);inn(h2,61.02,{s:.08});
 const G=keys([58.5,.2],[60.98,.2],[61.0,.2]);
 tick(56.5,63,t=>{const s=E.out(part(t,57.05,57.7)),x=E.in(part(t,62.65,62.98));tr(w1,`translateX(${x*1300}px) scale(${lerp(.2,1,s)})`);show(w1,part(t,57.05,57.15));
  const g=.2+.27*E.out(part(t,61,61.4))+.26*E.out(part(t,61.5,61.9))+.27*E.out(part(t,62,62.4));tr(w2,`translateX(${x*1300}px) scale(${g*lerp(.6,1,E.out(part(t,58.45,58.75)))})`);show(w2,part(t,58.45,58.55));show(s11,1-part(t,62.8,62.98))})}

((tick,scene,inn,out,tl,clip,small)=>{
/* ═══ 9 · tomorrow: the same phone, the same swipe ═══ */
const s9=scene(52,56);
{const A=H(s9,'Next time,',170,470,112),B=H(s9,'open *this.*',1250,470,112);inn(A,52.15);inn(B,53.45,{s:.12});tl.to([A,B],{opacity:0,duration:.25},55.8);
 const ph=el(s9,'','position:absolute;left:744px;top:60px;width:432px;height:960px');
 const scr=el(ph,'','position:absolute;left:10px;top:10px;width:412px;height:940px;border-radius:58px;overflow:hidden;background:#000');const SC=['day-done'],C=['#00D451','#F2F1EC','#2B5CFF','#8b8980','#8b8980'];const im=SC.map((n,i)=>el(scr,`<img src="a/app-${n}.webp" style="position:absolute;left:0;top:14px;width:412px;height:auto">`,`position:absolute;left:0;top:${i*940}px;width:412px;height:940px;background:#000`));
 small(im[0],'nature-longest-straw',52,56,t=>keys([0,72],[.35,84],[1.3,148])(t-53.45),'left:25px;top:87px;width:362px;height:548px;border-radius:26px;overflow:hidden').firstChild.style.cssText='width:362px;height:599px';
 el(ph,`<svg width="432" height="960"><rect x="4" y="4" width="424" height="952" rx="66" fill="none" stroke="#2c2c2e" stroke-width="8" class="b"/><rect x="4" y="4" width="424" height="952" rx="66" fill="none" stroke="#fff" stroke-width="5" class="l" style="filter:drop-shadow(0 0 14px #fff)"/><rect x="153" y="24" width="126" height="36" rx="18" fill="#000"/></svg>`,'position:absolute;inset:0');const L=ph.querySelector('.l'),Bz=ph.querySelector('.b');
 const sw=[];
 tick(52,61,t=>{const k=50*E.io(part(t,52.5,53.4));tl.set(L,{drawSVG:`${50-k}% ${50+k}%`});const on=E.o3(part(t,53.38,53.6)),off=E.in(part(t,55.6,55.98));let p=0;sw.forEach(a=>p+=E.glide(part(t,a-.08,a+.46)));show(L,(1-part(t,53.4,53.9))*(t<52.5?0:1));show(Bz,on);show(scr,on);im.forEach(d=>tr(d,`translateY(${-p*940}px)`));tr(ph,`translateY(${off*-1150}px) scale(${lerp(.95,1,E.out(part(t,53.3,54)))})`)});
}


})(...moved(11));
((tick,scene,inn,out,tl,clip,small)=>{
/* ═══ 10 · the name ═══ */
const s10=scene(61,DUR+1);
{const w=wheel(s10);tick(61,DUR+1,t=>{Object.assign(w.st,{open:part(t,61,62.2),ring:part(t,61.9,63.1),spin:.22*Math.max(0,t-62.3),s:1.8,R:212,A:part(t,61,61.3)});w.d.style.top='340px';w.put()});
 const n=H(s10,'Astute',null,585,180);inn(n,61.9);const l=H(s10,'Don’t just be sure. *Be* *astute.*',null,800,56,'color:#c9c8c3');inn(l,62.6,{s:.05});
 const g=el(s10,'<svg width="38" height="42" viewBox="0 0 38 42" style="position:static"><path d="M3 2.5v37L22 21z" fill="#00D2FF"/><path d="M3 2.5L22 21l6-6z" fill="#00F076"/><path d="M3 39.5L22 21l6 6z" fill="#FF3A44"/><path d="M28 15l7 4.3c1.4.9 1.4 2.5 0 3.4L28 27l-6-6z" fill="#FFD500"/></svg><span>Free on Google Play</span>','position:absolute;left:750px;top:922px;width:420px;height:90px;gap:18px;background:#F2F1EC;color:#10100c;font-size:34px','pill');tl.fromTo(g,{y:60,opacity:0,scale:.9},{y:0,opacity:1,scale:1,duration:.7,ease:'snap'},63.2);
 const k=el(s10,'','position:absolute;inset:0;background:#000;z-index:99');tick(61,DUR+1,t=>show(k,part(t,66.3,66.95)))}

})(...moved(6));

/* ═══ grain, and the clock ═══ */
{const c=document.createElement('canvas');c.id='grain';c.width=1200;c.height=750;const g=c.getContext('2d'),d=g.createImageData(1200,750),r=rnd(1);for(let i=0;i<d.data.length;i+=4){const v=r()*255;d.data[i]=d.data[i+1]=d.data[i+2]=v;d.data[i+3]=255}g.putImageData(d,0,0);film.appendChild(c)}
window.DUR=DUR;
window.seek=async t=>{const wait=[];tl.seek(Math.min(t,DUR-.001),false);for(const [d,a,b] of scenes)d.style.display=t>=a&&t<b?'block':'none';for(const k of ticks){const [a,b,f]=k,w=t<a?-1:t<b?0:1;if(w&&k.at===w)continue;k.at=w;const r=f(w<0?a:w?b-1e-4:t);if(r)wait.push(r)}
  const fr=Math.floor(t*30+.001);document.getElementById('grain').style.transform=`translate(${(fr*97)%200-100}px,${(fr*61)%200-100}px)`;
  await Promise.all(wait);await Promise.all(clips.map(async c=>{if(t<c.a||t>=c.b)return;const n=Math.round(c.map(t));if(c.last===n)return;c.g.imageSmoothingQuality='high';c.g.drawImage(await frame(c.src?c.src(t):c.id,n),0,0,c.w,c.h);c.last=n}))};
window.ready=Promise.all([document.fonts.load('600 40px Fraunces'),document.fonts.load('40px Pen'),document.fonts.load('600 40px Figtree'),...[...document.images].map(i=>i.decode().catch(()=>{}))]);
