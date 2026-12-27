gsap.registerPlugin(CustomEase,DrawSVGPlugin,MotionPathPlugin);
CustomEase.create('snap','M0,0 C0.16,1 0.3,1 1,1');CustomEase.create('glide','M0,0 C0.2,0 0,1 1,1');
const DUR=67,film=document.getElementById('film'),tl=gsap.timeline({paused:true});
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
async function frame(id,n){const u=`clips/${id}/f${String(n).padStart(5,'0')}.jpg`;if(cache.has(u))return cache.get(u);const i=new Image();i.src=u;await i.decode();cache.set(u,i);if(cache.size>90)cache.delete(cache.keys().next().value);return i}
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
 const glow=el(s1,'','position:absolute;left:460px;top:0;width:1000px;height:1080px;background:radial-gradient(closest-side,#7ee08a,transparent)');s1.prepend(glow);
 const sw=[[1.75,1],[2.375,2],[2.875,3],[3.25,4]];
 tick(0,3.75,async t=>{tl.set(L,{drawSVG:`${50-50*E.io(part(t,.1,1))}% ${50+50*E.io(part(t,.1,1))}%`});const on=E.o3(part(t,.98,1.16));show(L,1-part(t,1,1.5));show(B,on);show(I,on);show(scr,on);let p=0;for(const [a,v] of sw)p=lerp(p,v,E.out(part(t,a,a+.55)));tr(ph,`scale(${lerp(.94,1,E.out(part(t,.9,1.6)))})`);feed.forEach(r=>tr(r,`translateY(${-p*940}px)`));show(glow,on*.32);glow.style.background=`radial-gradient(closest-side,${gsap.utils.interpolate(['#6ad14e','#c98a4a','#ff2020','#e2a85c','#59d95f'],p/4)},transparent)`;const z=Math.floor(p);await Promise.all(feed.map((r,i)=>i>=z&&i<=z+1&&on?play(r,t):0))});
 const off=t0=>{const t=t0<5.4?t0:5.4+.25*E.o3(part(t0,5.4,6.15));const u=Math.max(0,t-3.5);return 560*u+300*u**2.7};
 tick(3.2,8,async t=>{const z=lerp(1.63,.78,E.io(part(t,3.5,5.3)));tr(wall,`scale(${z}) rotate(${-5*E.io(part(t,3.6,5.4))}deg)`);const H=TH+G,w=[];cols.forEach(([x,c],j)=>{const n=c.length,T=n*H,dir=x%2?-1:1,s=off(t)*(1+.12*Math.sin(x*2.3))*dir;c.forEach((r,i)=>{let y=((i*H-s)%T+T)%T;if(y>T-H*1.6)y-=T;y-=H*1.0-(n-5)*H/2+(x?0:0);const X=x*(TW+G);tr(r,`translate(${X-TW/2}px,${y+TH/2-H*0}px)`);const vis=Math.abs(X*z)<1300&&Math.abs((y+TH)*z)<1150;show(r,vis?(x===0?1:part(t,3.5,3.75)):0);if(vis&&t>3.4)w.push(play(r,t));r._p=[X,(y+TH/2)+TH/2-H*0]})});await Promise.all(w)});
 tick(0,8,t=>{show(ph,t<3.5?1:0);show(wall,t>=3.5?1:0);show(glow,t<3.5?+glow.style.opacity:0)});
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
{const a=H(s2,'Name one thing|you learned.',null,250,150);inn(a,8.1,{s:.1});tl.to(a,{opacity:0,y:-30,duration:.3,ease:'power2.in'},12.0);
 const ln=el(s2,'','position:absolute;left:510px;top:806px;width:900px;height:3px;background:#3a3936');tick(8,15.5,t=>tr(ln,`scaleX(${E.out(part(t,9.0,9.9))*(1-E.io(part(t,11.9,12.35)))})`));
 // the answer that comes to mind, and goes
 const TX='There was a cat…',an=el(s2,'','position:absolute;left:0;width:1920px;top:690px;text-align:center;font:500 72px/1.3 Figtree;letter-spacing:-.02em;color:#a5a39a');
 tick(8,15.5,t=>{const n=t<11?Math.round(part(t,9.9,10.65)*TX.length):Math.round((1-part(t,11.1,11.4))*TX.length);const on=t>9.4&&t<12&&((t>9.85&&t<10.7)||(t>11.05&&t<11.45)||Math.floor((t-9.4)*2.2)%2===0);an.innerHTML=TX.slice(0,n)+`<b class="cu" style="background:#F2F1EC;opacity:${on?1:0}"></b>`});
 const b=typed(s2,'So we built an app|that makes you *think.*',null,390,150,12.45,14.1,15.5);tick(8,15.5,t=>show(b,t<12.4?0:1-part(t,15.28,15.48)))}

const LEN={"space-red-moon-eclipse": 250, "food-shark-fin-soup": 223, "life-permanent-time-choice": 244, "human_body-dream-switch": 282, "medicine-eclipse-blind-spot": 260, "technology-yellow-button-anomaly": 273, "food-estimated-weight-mark": 247, "new-cinema": 400, "economics-gulf-idle-fleet": 195, "new-art": 429, "economics-resource-curse-flask": 158, "new-pop": 400, "weird_facts-air-holds-you-up": 264, "science-knotted-molecule": 247, "new-music": 414, "weird_facts-covered-ferris-wheel": 116, "history-franklin-cannon-shutters": 214, "science-glass-fused-rock": 206, "nature-nacre-two-components": 194, "science-blue-aerogel": 202, "psychology-stroop-other-way": 264, "economics-hormuz-oil-cut": 117, "maths-collatz-peak": 331, "technology-sky-airspace-blocks": 211, "new-language": 400, "space-frozen-horizon-light": 178, "space-corona-outshone": 262, "language-lost-scripts-3": 247, "science-zero-g-smoke": 160, "life-jerks-dont-climb": 286, "music-piano-1": 316, "cinema-cgi-7": 250, "space-bones-in-orbit": 368, "nature-longest-straw": 184, "maths-mercator-russia": 239, "new-nature": 400, "history-atmosphere-fusion-fire": 183, "psychology-stranger-distance": 155, "art-florence-5": 231, "human_body-radiation-breaks-dna": 286, "pop_culture-denim-6": 291, "philosophy-zeno-4": 523, "sport-ancient-2": 244, "technology-eshima-rigid-frame": 217, "new-huh": 325, "nature-mariana-trench-depth": 188, "maths-knot-tricolorability": 220, "life-48-hour-shelter": 263, "technology-centrifugal-clutch": 186, "weird_facts-skin-of-aerogel": 214};
const WALL=["economics", "economics", "economics", "economics", "sport", "sport", "nature", "nature", "science", "science", "science", "science", "science", "science", "science", "science", "maths", "maths", "maths", "maths", "language", "language", "technology", "technology", "technology", "technology", "space", "space", "space", "space", "space", "space", "space", "space", "philosophy", "cinema", "cinema", "psychology", "psychology", "psychology", "music", "music", "weird_facts", "weird_facts", "weird_facts", "art", "art", "pop_culture", "pop_culture", "human_body", "human_body", "human_body", "human_body", "medicine", "medicine", "medicine", "medicine", "food", "food", "history", "history", "history", "life", "life", "thinking", "thinking", "thinking", "thinking", "thinking", "thinking"];
const mapOf=(x,a)=>t=>Math.min(LEN[x[0]],keys(...x[1])(t-a));
// one card a subject, in the order of the colour wheel
const TW=[['economics-hormuz-oil-cut',[[0,69],[.9,80],[1.4,90]]],['sport-ancient-2',[[0,78],[1.4,134]]],['nature-longest-straw',[[0,76],[1.4,150]]],['science-zero-g-smoke',[[0,69],[.2,76],[.9,112],[1.4,150]]],['maths-knot-tricolorability',[[0,62],[.5,66],[1.1,86],[1.5,100]]],['new-huh',[[0,96],[.9,205],[1.1,212],[1.45,240]]],['technology-eshima-rigid-frame',[[0,56],[.4,64],[1.5,190]]],['space-corona-outshone',[[0,66],[1.4,128]]],['philosophy-zeno-4',[[0,292],[1.4,402]]],['new-cinema',[[0,110],[1.3,280]]],['psychology-stranger-distance',[[0,76],[1.3,111]]],['new-music',[[0,76],[1.4,280]]],['weird_facts-covered-ferris-wheel',[[0,58],[.6,74],[1.4,100]]],['new-art',[[0,80],[1.3,300]]],['new-pop',[[0,80],[1.3,266]]],['human_body-dream-switch',[[0,60],[1.4,104]]],['medicine-eclipse-blind-spot',[[0,56],[1.4,120]]],['food-shark-fin-soup',[[0,58],[1.5,110]]],['history-franklin-cannon-shutters',[[0,62],[.6,72],[1.2,100]]],['life-jerks-dont-climb',[[0,72],[1.4,140]]]];

/* ═══ 3 · Astute: the app's own mark, a hand of twenty cards, made of the real ones ═══ */
const s3=scene(15.5,21.5);
{const O=el(s3,'','position:absolute;left:960px;top:1290px;width:0;height:0');
 const cs=TW.map((x,i)=>small(O,x[0],15.5,21.5,mapOf(x,16.6+i*.09),'left:-150px;top:-1130px;width:300px;height:497px;border-radius:30px;transform-origin:150px 1130px;box-shadow:-14px 0 40px rgba(0,0,0,.45)'));
 const fl=el(s3,'','position:absolute;inset:0;background:radial-gradient(820px 520px at 960px 1010px,#000 52%,rgba(0,0,0,0))');
 tick(15.5,21.5,t=>{const e=E.glide(part(t,15.6,17.5)),u=t-15.5,x=E.in(part(t,20.9,21.45));cs.forEach((d,i)=>{const a=(i-9.5)*lerp(.25,8.6,e)+lerp(-10,0,e)+(u-2)*1.1+x*70,k=E.out(part(t,15.5+i*.012,16.2+i*.012));tr(d,`rotate(${a}deg) translateY(${(1-k)*900}px)`);show(d,k)})});
 const ii=H(s3,'Introducing',null,640,54,'font-family:Figtree;font-weight:500;letter-spacing:-.01em;color:#c9c8c3');inn(ii,16.3);
 const n=el(s3,[...'Astute'].map(c=>`<span class="w" style="margin:0">${c}</span>`).join(''),'left:0;width:1920px;text-align:center;top:690px;font-size:300px;letter-spacing:-.045em;color:#fff','h');tl.fromTo(n.querySelectorAll('.w'),{y:150,opacity:0,filter:'blur(18px)'},{y:0,opacity:1,filter:'blur(0px)',duration:1,ease:'snap',stagger:.06},16.75);
 tl.to([...ws(ii),...n.querySelectorAll('.w')],{opacity:0,y:-40,duration:.3,ease:'power2.in',stagger:.01},21.0)}

/* ═══ 4 · five a day, and never the same five ═══ */
const s4=scene(21.5,26.5);
{const box=el(s4,'','position:absolute;inset:0;-webkit-mask-image:linear-gradient(180deg,transparent 215px,#000 300px,#000 900px,rgba(0,0,0,.15) 1080px)');const N=WALL.length,G=[...Array(5)].map((_,c)=>WALL.map((_,i)=>i).slice(Math.floor(c*N/5),Math.floor((c+1)*N/5)));const HH=606*352/366,ST=HH+26;
 const cols=G.map((g,c)=>{const k=el(box,'',`position:absolute;left:${960+(c-2)*376-176}px;top:0;width:352px`);const im=[...Array(12)].map((_,j)=>{const q=g[(j*5+c*3)%g.length];return el(k,`<img src="a/x/${String(q).padStart(3,'0')}.jpg" style="width:352px;height:${HH}px;display:block">`,`position:absolute;left:0;top:${j*ST}px;border-radius:34px;overflow:hidden`)});return[k,im]});
 const steps=[22.0,22.5,23.0,23.5,24.0,24.5,25.0,25.5];
 tick(21.5,26.5,t=>{const e=E.out(part(t,21.45,22.1));cols.forEach(([k,im],c)=>{let p=0;steps.forEach(a=>p+=E.glide(part(t,a+c*.045-.1,a+c*.045+.34)));const x=E.in(part(t,26.05+c*.03,26.42+c*.03));tr(k,`translateY(${308-p*ST+(1-e)*(700+c*120)-x*1300}px)`)})});
 const q=H(s4,'*Five* questions a day.',null,92,120);inn(q,21.6,{s:.06});tl.to(q,{opacity:0,y:-30,duration:.22},23.9);const q2=H(s4,'New ones *tomorrow.*',null,92,120);inn(q2,24.0,{s:.06});tl.to(q2,{opacity:0,y:-30,duration:.22},26.2)}

/* ═══ 5 · what a card does to you: the same swipe, something better in it ═══ */
const s5=scene(26.5,33);
{const DO=[['maths-collatz-peak',[[0,74],[.25,80],[1.05,150],[1.7,196]],'Take a','guess.','#0E9A70'],['maths-knot-tricolorability',[[0,60],[.55,66],[1.2,88],[1.7,104]],'Play','with it.','#0E9A70'],['maths-mercator-russia',[[0,72],[.3,82],[1.25,150],[1.7,178]],'Be','wrong.','#0E9A70'],['space-corona-outshone',[[0,64],[1.1,106],[1.7,124]],'See it','click.','#2B5CFF']];
 DO[2]=['medicine-eclipse-blind-spot',[[0,56],[.35,64],[1.1,100],[1.6,130]],'Be','wrong.','#FF3B30'];
 DO[0]=['nature-longest-straw',[[0,72],[.2,78],[1.3,148],[1.7,165]],'Take a','guess.','#00D451'];
 const at=[26.5,28.125,29.75,31.375],P=t=>at.reduce((v,a,i)=>i?v+E.glide(part(t,a-.14,a+.42)):v,0);
 const gl=el(s5,'','position:absolute;left:210px;top:-160px;width:1500px;height:1400px'),box=el(s5,'','position:absolute;inset:0;perspective:2400px');
 const cs=DO.map(([id,m],i)=>clip(box,id,at[i]-.3,at[i]+2.1,t=>keys(...m)(t-at[i]),'left:657px;top:38px;width:606px;height:1004px;border-radius:58px'));
 tick(26.5,33,t=>{const p=P(t),e=E.out(part(t,26.45,27.3)),x=E.in(part(t,32.6,33));cs.forEach((d,i)=>{const q=i-p;d.style.display=Math.abs(q)<1.02?'block':'none';tr(d,`translateY(${q*1100+(1-e)*1000-x*1150}px) scale(${1-.06*Math.min(1,Math.abs(q))}) rotateX(${q*-14}deg)`)});const k=Math.min(2,Math.floor(p));gl.style.background=`radial-gradient(closest-side,${gsap.utils.interpolate(DO[k][4],DO[k+1][4],p-k)},transparent)`;show(gl,.3*e*(1-x))});
 DO.forEach(([,,l,r],i)=>{const a=at[i]+.08,b=i<3?at[i+1]-.34:32.55;const L=H(s5,l,0,455,150,'width:600px;text-align:right'),R=H(s5,r,1320,455,150);inn(L,a,{d:.45,y:90});inn(R,a+.14,{d:.45,y:90});out(L,b,{y:-70});out(R,b,{y:-70})})}

/* ═══ 6 · what it is for: each line does what it says ═══ */
const s6=scene(33,38);
{const v=(d,a,b)=>tick(33,38,t=>d.style.display=t>=a&&t<b?'block':'none');
 const h=H(s6,'Think *clearer.*',null,395,270);v(h,33,34.5);tick(33,34.5,t=>{const e=E.io(part(t,33.05,33.8));ws(h).forEach((w,i)=>{w.style.filter=`blur(${lerp(60,0,E.io(part(t,33.02+i*.12,33.75+i*.12)))}px)`});tr(h,`scale(${lerp(1.25,1,e)+.02*part(t,33.8,34.5)})`);show(h,part(t,33,33.25))});
 const c=el(s6,'','position:absolute;inset:0'),L=el(c,'','position:absolute;left:0;top:0;width:960px;height:1080px;background:#F2F1EC;overflow:hidden'),R=el(c,'','position:absolute;left:960px;top:0;width:960px;height:1080px;background:#000;overflow:hidden');v(c,34.5,36);
 el(L,'Decide',`right:36px;top:395px;font-size:270px;color:${INK}`,'h');el(R,'better.','left:36px;top:395px;font-size:270px;color:#F2F1EC','h');
 tick(34.5,36,t=>{const e=E.out(part(t,34.5,35.1)),g=E.io(part(t,35.6,36));tr(L,`translateY(${-(1-e)*1080-g*1080}px)`);tr(R,`translateY(${(1-e)*1080+g*1080}px)`)});
 // a clean cut, that closes to nothing
 const d=el(s6,'','position:absolute;inset:0;background:#000');v(d,36,38);const mk=cp=>{const q=el(d,'A sharper you.','left:0;width:1920px;text-align:center;top:375px;font-size:290px;padding:20px 0 50px;color:#fff','h');q.style.clipPath=cp;return q};
 const u1=mk('polygon(0 0,100% 0,100% 30%,0 74%)'),u2=mk('polygon(0 74%,100% 30%,100% 100%,0 100%)'),li=el(d,'','position:absolute;left:-400px;top:570px;width:2720px;height:3px;background:linear-gradient(90deg,transparent,#fff 30%,#fff 92%,transparent);box-shadow:0 0 30px 2px rgba(255,255,255,.7)');
 tick(36,38,t=>{const s=E.io(part(t,36.35,36.75)),o=E.out(part(t,36.6,36.85)),e=E.glide(part(t,36.9,37.4)),k=o*(1-e),z=E.out(part(t,36,36.6));tr(u1,`translate(${-46*k}px,${-26*k}px)`);tr(u2,`translate(${46*k}px,${26*k}px)`);show(d,1);[u1,u2].forEach(q=>show(q,z*(1-part(t,37.8,37.98))));tr(li,`rotate(-4.6deg) translateX(${lerp(-2700,0,s)}px)`);show(li,1-part(t,36.8,37.2))})}

/* ═══ 7 · twenty subjects, one long ribbon ═══ */
const s7=scene(38,46);
{const O=el(s7,'','position:absolute;inset:0;perspective:1500px;overflow:hidden'),g=el(O,'','position:absolute;left:960px;top:540px;width:0;height:0;transform-style:preserve-3d');
 const U=t=>lerp(-1.1,18.9,.5*part(t,38,46)+.5*gsap.parseEase('sine.inOut')(part(t,38,46)));const at=i=>{let a=38,b=46;for(let k=0;k<30;k++){const m=(a+b)/2;U(m)<i?a=m:b=m}return a};
 const cs=TW.map((x,i)=>{const a=at(i);return clip(g,x[0],a-1.2,a+1.2,mapOf([x[0],x[1]],a-.75),'left:-272px;top:-450px;width:544px;height:900px;border-radius:54px;backface-visibility:hidden')});
 tick(38,46,t=>{const u=U(t),e=E.out(part(t,38,38.8));cs.forEach((d,i)=>{const q=i-u;if(Math.abs(q)>2.7){d.style.display='none';return}d.style.display='block';tr(d,`translateZ(${1500+lerp(-500,0,e)}px) rotateY(${-q*22.5}deg) translateZ(-1500px) scale(.98)`)});show(O,e)})}

/* ═══ 8 · all of them at once, from the first colour to the last ═══ */
const s8=scene(46,52);
{const CW=366,G=28,CX=CW+G,CY=606+G,ROW=5,COL=14;const O=el(s8,'','position:absolute;left:0;top:0;width:0;height:0;transform-origin:0 0'),c=[...Array(70)].map((_,i)=>{const x=Math.floor(i/ROW),y=i%ROW;return[el(O,`<img src="a/x/${String(i).padStart(3,'0')}.jpg" style="display:block;width:366px;height:606px">`,`position:absolute;left:${x*CX}px;top:${y*CY}px;border-radius:34px;overflow:hidden`),x,y]});
 const s1=1040/(ROW*CY-G);
 tick(46,52,t=>{const e=E.io(part(t,46.1,49.2)),s=Math.exp(lerp(Math.log(1.02),Math.log(s1),e)),fx=lerp(11.4*CX,(COL*CX-G)/2,e**.8),fy=lerp(2.5*CY,(ROW*CY-G)/2,e**.8);tr(O,`translate(${960-fx*s}px,${540-fy*s}px) scale(${s})`);const dk=part(t,49.5,50);c.forEach(([d,x,y])=>{const w=1-cl(Math.abs(x+y*.7-(t-48.6)*26)/3),z=part(t,51.45+x*.018,51.7+x*.018);d.style.filter=`brightness(${lerp(1,.34,dk)+w*.45*(1-dk)})`;show(d,1-z)})});
 const a=H(s8,'Twenty subjects.|*One* sharp mind.',null,350,180);inn(a,49.6,{s:.08});tl.to(a,{opacity:0,duration:.25},51.6)}

/* ═══ 9 · tomorrow: the same phone, the same swipe ═══ */
const s9=scene(52,61);
{const A=H(s9,'Tomorrow,',170,470,112),B=H(s9,'open *this.*',1250,470,112);inn(A,52.15);inn(B,53.45,{s:.12});tl.to([A,B],{opacity:0,duration:.25},57.2);
 const ph=el(s9,'','position:absolute;left:744px;top:60px;width:432px;height:960px'),gl=el(s9,'','position:absolute;left:360px;top:-60px;width:1200px;height:1200px');s9.prepend(gl);
 const scr=el(ph,'','position:absolute;left:10px;top:10px;width:412px;height:940px;border-radius:58px;overflow:hidden;background:#000');const SC=['day-done','explore','news','journey','level'],C=['#00D451','#F2F1EC','#2B5CFF','#8b8980','#8b8980'];const im=SC.map((n,i)=>el(scr,`<img src="a/app-${n}.webp" style="position:absolute;left:0;top:14px;width:412px;height:auto">`,`position:absolute;left:0;top:${i*940}px;width:412px;height:940px;background:#000`));
 el(ph,`<svg width="432" height="960"><rect x="4" y="4" width="424" height="952" rx="66" fill="none" stroke="#2c2c2e" stroke-width="8" class="b"/><rect x="4" y="4" width="424" height="952" rx="66" fill="none" stroke="#fff" stroke-width="5" class="l" style="filter:drop-shadow(0 0 14px #fff)"/><rect x="153" y="24" width="126" height="36" rx="18" fill="#000"/></svg>`,'position:absolute;inset:0');const L=ph.querySelector('.l'),Bz=ph.querySelector('.b');
 const sw=[54.5,55.25,56,56.625];
 tick(52,61,t=>{const k=50*E.io(part(t,52.5,53.4));tl.set(L,{drawSVG:`${50-k}% ${50+k}%`});const on=E.o3(part(t,53.38,53.6)),off=E.in(part(t,57.15,57.55));let p=0;sw.forEach(a=>p+=E.glide(part(t,a-.08,a+.46)));show(L,(1-part(t,53.4,53.9))*(t<52.5?0:1));show(Bz,on);show(scr,on);im.forEach(d=>tr(d,`translateY(${-p*940}px)`));const q=Math.min(3,Math.floor(p));gl.style.background=`radial-gradient(closest-side,${gsap.utils.interpolate(C[q],C[q+1],p-q)},transparent)`;show(gl,.26*on*(1-off));tr(ph,`translateY(${off*-1150}px) scale(${lerp(.95,1,E.out(part(t,53.3,54)))})`)});
 const ck=el(s9,'','left:0;width:1920px;text-align:center;top:300px;font-size:270px;font-variant-numeric:tabular-nums;color:#fff','h');tick(52,61,t=>{ck.textContent=t<57.95?'9:04':t<58.3?'9:05':'9:06';show(ck,E.o3(part(t,57.4,57.75))*(1-part(t,60.55,60.8)));tr(ck,`scale(${lerp(.9,1,E.out(part(t,57.4,58.2)))})`)});
 const m=H(s9,'Two minutes went by.',null,640,76,'color:#a5a39a');inn(m,58.35,{s:.06});const n=H(s9,'This time, you were *thinking.*',null,740,76,'color:#fff');inn(n,59.1,{s:.06});tl.to([m,n],{opacity:0,duration:.25},60.55)}

/* ═══ 10 · the name ═══ */
const s10=scene(61,DUR+1);
{const w=wheel(s10);tick(61,DUR+1,t=>{Object.assign(w.st,{open:part(t,61,62.2),ring:part(t,61.9,63.1),spin:.22*Math.max(0,t-62.3),s:1.8,R:212,A:part(t,61,61.3)});w.d.style.top='340px';w.put()});
 const n=H(s10,'Astute',null,585,180);inn(n,61.9);const l=H(s10,'Don’t just be sure. *Be* *astute.*',null,800,56,'color:#c9c8c3');inn(l,62.6,{s:.05});
 const g=el(s10,'<svg width="38" height="42" viewBox="0 0 38 42" style="position:static"><path d="M3 2.5v37L22 21z" fill="#00D2FF"/><path d="M3 2.5L22 21l6-6z" fill="#00F076"/><path d="M3 39.5L22 21l6 6z" fill="#FF3A44"/><path d="M28 15l7 4.3c1.4.9 1.4 2.5 0 3.4L28 27l-6-6z" fill="#FFD500"/></svg><span>Free on Google Play</span>','position:absolute;left:750px;top:922px;width:420px;height:90px;gap:18px;background:#F2F1EC;color:#10100c;font-size:34px','pill');tl.fromTo(g,{y:60,opacity:0,scale:.9},{y:0,opacity:1,scale:1,duration:.7,ease:'snap'},63.2);
 const k=el(s10,'','position:absolute;inset:0;background:#000;z-index:99');tick(61,DUR+1,t=>show(k,part(t,66.3,66.95)))}

/* ═══ grain, and the clock ═══ */
{const c=document.createElement('canvas');c.id='grain';c.width=1200;c.height=750;const g=c.getContext('2d'),d=g.createImageData(1200,750),r=rnd(1);for(let i=0;i<d.data.length;i+=4){const v=r()*255;d.data[i]=d.data[i+1]=d.data[i+2]=v;d.data[i+3]=255}g.putImageData(d,0,0);film.appendChild(c)}
window.DUR=DUR;
window.seek=async t=>{const wait=[];tl.seek(Math.min(t,DUR-.001),false);for(const [d,a,b] of scenes)d.style.display=t>=a&&t<b?'block':'none';for(const k of ticks){const [a,b,f]=k,w=t<a?-1:t<b?0:1;if(w&&k.at===w)continue;k.at=w;const r=f(w<0?a:w?b-1e-4:t);if(r)wait.push(r)}
  const fr=Math.floor(t*30+.001);document.getElementById('grain').style.transform=`translate(${(fr*97)%200-100}px,${(fr*61)%200-100}px)`;
  await Promise.all(wait);await Promise.all(clips.map(async c=>{if(t<c.a||t>=c.b)return;const n=Math.round(c.map(t));if(c.last===n)return;c.g.imageSmoothingQuality='high';c.g.drawImage(await frame(c.src?c.src(t):c.id,n),0,0,c.w,c.h);c.last=n}))};
window.ready=Promise.all([document.fonts.load('600 40px Fraunces'),document.fonts.load('600 40px Figtree'),...[...document.images].map(i=>i.decode().catch(()=>{}))]);
