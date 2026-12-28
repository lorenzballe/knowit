gsap.registerPlugin(CustomEase,DrawSVGPlugin,MotionPathPlugin);
CustomEase.create('snap','M0,0 C0.16,1 0.3,1 1,1');CustomEase.create('glide','M0,0 C0.2,0 0,1 1,1');
const DUR=102,film=document.getElementById('film'),tl=gsap.timeline({paused:true});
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


// a line typed on a keyboard: every letter is already in its place, only the caret moves. at = the second of each key
function keyed(p,say,at,from,to,a,b,tk=tick){const S=96,d=el(p,'',`position:absolute;left:0;width:1920px;top:675px;text-align:center;font:800 ${S}px/110px Figtree;letter-spacing:-1.92px;color:#fff;white-space:pre`),c=el(p,'','position:absolute;top:0;left:0;width:6px;height:94px;border-radius:3px;background:#fff');
 const x=document.createElement('canvas').getContext('2d');const w=s=>{x.font=`800 ${S}px Figtree`;x.letterSpacing='-1.92px';return x.measureText(s).width};
 tk(a,b,t=>{let n=0;while(n<at.length&&at[n]<=t)n++;const last=n?at[n-1]:from,hold=t-last>.32,h=`<span>${say.slice(0,n)}</span><span style="color:transparent">${say.slice(n)}</span>`;if(d._h!==h){d.innerHTML=h;d._h=h}
  const e=1-part(t,to,to+.22);show(d,t>=from&&t<to+.22?(say===TX.answer?(t<to+.05?1:0):e):0);tr(c,`translate(${960-w(say)/2+w(say.slice(0,n))+5}px,683px)`);show(c,t>=from&&t<to-.05&&!(hold&&Math.floor((t-last-.32)*2.4)%2===0)?1:0)})}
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
 // the one thing that comes to mind, typed on a keyboard: white, straight, and it stays there
 {const say='There was a cat...',R=rnd(12),at=[];let q=9.45;[...say].forEach((ch,i)=>{if(i===15)q=10.80;at.push(q);q+=i>=15?.22:(.050+.062*R())*(ch===' '?1.55:1)*(i===5?1.6:1)});window.CATK=at;keyed(s2,say,at,9.0,12.0,8,15.5)}
 const b=typed(s2,'So we built an app|that makes you *think.*',null,390,150,12.45,14.1,15.5);tick(8,15.5,t=>show(b,t<12.4?0:1-part(t,15.28,15.48)))}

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
 // two sparkles, one big and one small, by the end of the name
 [[1432,800,1.02,17.35,0],[1508,722,.50,17.52,1]].forEach(([x,y,z,a,i])=>{const d=el(s3,'<svg viewBox="-50 -50 100 100" width="100" height="100" style="position:static;overflow:visible"><path fill="#fff" d="M0-50C6-15 15-6 50 0C15 6 6 15 0 50C-6 15-15 6-50 0C-15-6-6-15 0-50Z"/></svg>',`position:absolute;left:${x-50}px;top:${y-50}px;width:100px;height:100px`);
  tick(15.5,21.5,t=>{const e=E.back(part(t,a,a+.45)),w=1-.30*Math.pow(Math.max(0,Math.sin((t-a)*2.6+i*2.2)),6),q=1-E.in(part(t,20.95,21.15));tr(d,`rotate(${lerp(-50,0,e)}deg) scale(${Math.max(0,e*z*w*q)})`);show(d,t>a&&q>0?1:0)})});
 tl.to([...ws(ii),...n.querySelectorAll('.w')],{opacity:0,y:-40,duration:.3,ease:'power2.in',stagger:.01},21.0)}

// the same scenes at another time: every clock in them moves by d seconds
const moved=d=>[(a,b,f)=>tick(a+d,b+d,t=>f(t-d)),(a,b,bg)=>scene(a+d,b+d,bg),(e,t,o)=>inn(e,t+d,o),(e,t,o)=>out(e,t+d,o),{to:(e,v,p)=>tl.to(e,v,p+d),fromTo:(e,a,b,p)=>tl.fromTo(e,a,b,p+d),set:(e,v)=>tl.set(e,v)},(p,id,a,b,m,...r)=>clip(p,id,a+d,b+d,t=>m(t-d),...r),(p,id,a,b,m,...r)=>small(p,id,a+d,b+d,t=>m(t-d),...r)];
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
{const O=el(s8,'','position:absolute;inset:0;overflow:hidden;z-index:1'),g=el(O,'','position:absolute;left:960px;top:540px;width:0;height:0');
 const W=196,HH=325,AN=6.1,R=2000,row=[[],[]];
 const DB=[["000", null], ["h02", "#FFE600"], ["001", null], ["002", null], ["h01", "#FFE600"], ["003", null], ["004", null], ["005", null], ["006", null], ["007", null], ["008", null], ["h24", "#00E093"], ["009", null], ["010", null], ["011", null], ["h26", "#00E093"], ["012", null], ["013", null], ["014", null], ["h32", "#00E093"], ["015", null], ["016", null], ["h13", "#0FA06E"], ["017", null], ["018", null], ["019", null], ["020", null], ["021", null], ["022", null], ["h41", "#00A3FF"], ["023", null], ["024", null], ["h43", "#00A3FF"], ["025", null], ["026", null], ["h40", "#5B84FF"], ["027", null], ["028", null], ["029", null], ["030", null], ["031", null], ["032", null], ["033", null], ["034", null], ["035", null], ["h00", "#8B5CFF"], ["036", null], ["037", null], ["038", null], ["039", null], ["040", null], ["041", null], ["042", null], ["043", null], ["044", null], ["045", null], ["046", null], ["047", null], ["048", null], ["049", null], ["050", null], ["051", null], ["052", null], ["053", null], ["h19", "#FF3B30"], ["054", null], ["055", null], ["056", null], ["057", null], ["058", null], ["059", null], ["h04", "#FFB400"], ["060", null], ["061", null], ["062", null], ["063", null], ["064", null], ["065", null], ["066", null], ["067", null], ["068", null], ["069", null]];DB.forEach(([f,c],i)=>row[i%2].push(el(g,`<img src="a/x/${f}.jpg" style="display:block;width:${W}px;height:${HH}px">${c?`<u style="position:absolute;inset:0;border:5px solid ${c};border-radius:22px"></u>`:''}`,`position:absolute;left:${-W/2}px;top:${-HH/2}px;border-radius:22px;overflow:hidden;backface-visibility:hidden`)));
 // twenty become one: from the greens on, all round the wheel of colours, every card falls into the same hand. the last one is the first question
 const T=f=>46+(f-26.5)/.75,N=DB.length,Z=rnd(5),MX=DB.map(()=>[Z()*2-1,Z()*2-1]);
 tick(46,52,t=>{const e=E.out(part(t,46,46.9)),u=t-46,sq=1-part(t,T(30.66),T(30.88));DB.forEach((_,n)=>{const k=n%2,d=row[k][n>>1],s=k?1:-1,o=k?25-u*2.1-(1-e)*6:9+u*2.1+(1-e)*6,r=(n+N-20)%N,a=T(29.60+.78*Math.pow(r/(N-1),.85)),v=E.io(part(t,a,a+.60)),q=Math.max(-9.6,Math.min(9.6,(n>>1)-o));
   if(v<=0&&Math.abs(q)>8.8){d.style.display='none';return}d.style.display='block';
   d.style.zIndex=v>0?r+1:0;
   tr(d,`perspective(2000px) translateY(${lerp(s*(352+(1-e)*420),210,v)}px) translateZ(${R}px) rotateY(${-q*AN*(1-v)}deg) translateZ(${-R}px) rotateY(${-19.48*v}deg) rotateZ(${(MX[n][0]*24*Math.sin(Math.PI*v)+MX[n][1]*3.4*v)*sq}deg) scale(${lerp(1,3.9,v)})`)})});
 // it stands exactly where the picture in depth will find it a moment later: same lens, same edge
 const w=818.2,h=1354.6,P=el(s8,'','position:absolute;inset:0;perspective:2330px;overflow:hidden;z-index:2'),F=el(P,[-20,-12,-4,4,12,19.5].map(z=>`<i style="position:absolute;inset:0;border-radius:84px;background:#acacac;will-change:transform;transform:translateZ(${z}px)"></i>`).join('')+'<img src="a/q/science-zero-g-smoke.jpg" style="position:absolute;inset:0;width:100%;height:100%;border-radius:84px;will-change:transform;transform:translateZ(20.3px);filter:brightness(.945)" decoding="sync">',`position:absolute;left:${960-w/2}px;top:${750-h/2}px;width:${w}px;height:${h}px;transform-style:preserve-3d`);
 tick(46,52,t=>{const v=Math.pow(part(t,T(30.40),T(30.98)),2.6);show(F,v>0?1:.001);tr(F,v<=0?'none':`translate3d(${lerp(-1750,0,v)}px,${lerp(-420,0,v)}px,${lerp(420,0,v)}px) rotateY(${lerp(46,-19.48,v)}deg) rotateZ(${-12*Math.sin(Math.PI*v)}deg) scale(${lerp(.5,1,v)})`)});
 const a=H(s8,'Twenty subjects.|*One* sharp mind.',null,398,136);inn(a,46.75,{s:.12});tl.to([...ws(a)].slice(0,2),{opacity:0,duration:.25},T(29.62));tl.to([...ws(a)].slice(2),{opacity:0,duration:.2},T(29.98))}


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

/* ═══ five impossible things: big living cards on black glass, and words that do what they say ═══ */
const HERO=(()=>{
 const V=GL.V,S=2.7,ST=[31,33,35,37,39],CX=.64,TH=.030,EM=300;
 const A=[
  {id:'science-zero-g-smoke',    t:['Switch off','gravity.'],  map:[[-.6,60],[.15,73],[.95,112],[2,150]]},
  {id:'technology-eshima-rigid-frame',t:['Drive into the sky.'],map:[[-.6,0],[2.2,66]]},
  {id:'space-corona-outshone',   t:['Move','the Moon.'],       map:[[-.6,60],[.2,66],[1.05,99],[1.5,110],[2.2,118]]},
  {id:'new-art',                 t:['Raise','a cathedral.'],   map:[[-.6,66],[.0,70],[1.55,290],[1.9,297]]},
  {id:'human_body-dream-switch', t:['Catch','a dream.'],       map:[[-.6,43],[.25,56],[1.4,104],[2,108]]}];
 const cx=document.createElement('canvas').getContext('2d');const font=px=>{cx.font=`600 ${px}px Fraunces`;cx.letterSpacing='-0.028em'};
 const G=new Map();                                              // every letter is cut once
 const glyph=ch=>{if(G.has(ch))return G.get(ch);font(EM);const w=cx.measureText(ch).width+EM*.16,h=EM*1.3,s=GL.sheet(w,h,x=>{x.font=`600 ${EM}px Fraunces`;x.textBaseline='alphabetic';x.fillStyle='#fff';x.fillText(ch,EM*.08,EM*.98)});s.W=w/EM;s.H=1.3;G.set(ch,s);return s};
 // a line of loose letters: where each one stands, from the left
 const line=(txt,size,x0,y0)=>{const o=[];font(EM);[...txt].forEach((ch,i)=>{if(ch===' ')return;const a=cx.measureText(txt.slice(0,i+1)).width-cx.measureText(ch).width,g=glyph(ch);o.push({ch,i,s:g,sz:size,x:x0+(a/EM-.08+g.W/2)*size,y:y0+.33*size})});o.w=cx.measureText(txt).width/EM*size;o.n=txt.length;return o};
 let L=[],END=null;
 const R=rnd(77),RN=[...Array(200)].map(()=>[R()*2-1,R()*2-1,R()*2-1,R()]);
 async function load(){const LX=-1.055;for(let i=0;i<5;i++)GL.put(GL.FV[i],1,await GL.img('a/q/'+A[i].id+'.jpg'));   // the question is on the other side of the card

  A.forEach((a,i)=>{let sz=.262;if(i===1){sz=.186;L.push(line(a.t[0],sz,0,0));return}const l1=line(a.t[1],sz,LX,.045),l0=line(a.t[0],sz,LX,.045+sz*1.02);l0.forEach(g=>g.up=1);L.push([...l0,...l1])});
  END=line('All before breakfast.',.300,0,.02)}
 // the lens goes from one to the next; the strongest of the move falls on the beat
 const glide=E.glide,camX=t=>{let x=CX;ST.forEach((s,i)=>x=lerp(x,i*S,i?glide(part(t,s-.74,s+.34)):E.io(part(t,s-.12,s+.85))));return x};
 // a turn: from the question to what is behind it. it goes a little past, and comes back
 const TURN=gsap.parseEase('back.out(1.25)'),turn=v=>{const u=part(v,-.06,.66);return u<.36?.5*Math.pow(u/.36,2.2):.5+.5*TURN((u-.36)/.64)};
 const view=t=>{const j=glide(part(t,...GO)),dv=E.in(part(t,...DIVE)),i=Math.max(0,ST.findIndex((s,k)=>t<(ST[k+1]??99)-.4)),u=t-ST[i],o=1-E.io(part(t,30.35,31.7)),o2=E.sine(part(t,29,30.7));
   let x=lerp(camX(t),MID,j),d=lerp(3.02-.035*cl(u,0,2),5.05-.10*part(t,41.75,42.3),j),y=lerp(.50,.80,j),ty=lerp(.485,.745,j),yaw=lerp(-.105+.030*cl(u,-.4,2),0,j);
   if(t<31.75){const e=E.io(part(t,30.15,30.95)),k=E.io(part(t,30.9,31.75));d=lerp(lerp(1.72-.05*o2,2.62,e),d,k);y=lerp(lerp(.655,.50,e),y,k);ty=lerp(lerp(.655,.478,e),ty,k);yaw=lerp(lerp(.16,.02,o2),yaw,k);if(t>29)d*=1-.022*Math.sin((t-29)*24)*Math.exp(-(t-29)*8)}   // it has just landed
   const f=2330,M=[MID,.47+.4705*1,f/3939.4],k=Math.pow(M[2]/5,dv);if(dv>0){d=5*k-.0;const q=cl((1-k)/(1-M[2]/5));y=lerp(.80,M[1]-.0279,q);ty=lerp(.745,M[1]-.0279,q)}
   return{eye:[x+Math.sin(yaw)*d,y,Math.cos(yaw)*d],at:[x,ty,0],f,d,x,j,dv,i,u}};
 const GO=[40.62,41.75],DIVE=[42.16,43.02],MID=2*S;                 // together, then into the Moon
 const put=(o,i,x,y,z,o2={})=>o.push([i.s,{x,z,y,w:i.s.W*i.sz*(o2.k??1),h:i.s.H*i.sz*(o2.k??1),th:.050*(o2.k??1),n:o2.n??12,yaw:o2.yaw||0,pitch:o2.pitch||0,roll:o2.roll||0,piv:.5,dim:o2.dim??1}]);
 // each word in its own way. u = seconds since its beat
 const MOVES=[
  (o,g,k,u,X)=>{const r=RN[k],v=Math.max(0,u-.62-.22*r[3]-(g.up?.10:0)),q=v*v/(v+.35);const c=E.o3(part(u,-.02+g.i*.012,.40+g.i*.012));put(o,g,X+g.x+r[0]*.05*q-.10*(1-c),g.y+q*(.20+.10*r[3]),.03*r[2]*q,{roll:r[0]*q*.75,yaw:r[1]*q*.9,pitch:r[2]*q*.5,dim:c})},
  (o,g,k,u,X,L)=>{// one road: flat, up, and level at the top. every letter drives along it
   const e=E.out(part(u,-.55+g.i*.030,.72+g.i*.030)),s=(g.x-L.w)*1+1.60-(1-e)*2.4+.045*Math.max(0,u),p=road(s);if(p[0]<-1.75)return;
   // over the top the road is level again, first letter first, and the line can be read straight
   const q=(L.length-1-g.i)*.017,c=E.io(part(u,.20+q,.70+q));put(o,g,X+lerp(p[0]+Math.sin(-p[2])*.33*g.sz,g.x-1.055,c),lerp(p[1]+Math.cos(p[2])*.33*g.sz,.40+.33*g.sz,c)+.05*Math.sin(Math.PI*c),0,{roll:p[2]*(1-c)})},
  (o,g,k,u,X,L)=>{const oo=L.filter(q=>q.ch==='o'&&!q.up),me=oo.indexOf(g);let x=X+g.x,z=0;if(me===0){const e=E.io(part(u,.25,.95))-E.io(part(u,1.38,1.85));x+=(oo[1].x-oo[0].x)*e;z=.10*Math.min(1,e*4)}const nt=night(u),e=E.out(part(u,-.55+g.i*.02,.35+g.i*.02));put(o,g,x+(1-e)*.7,g.y,z,{dim:(me===1?1:1-.86*nt)})},
  (o,g,k,u,X)=>{const e=E.out(part(u,-.30+Math.abs(g.x+.45)*.42+(g.up?.18:0),.75+Math.abs(g.x+.45)*.42+(g.up?.18:0)));put(o,g,X+g.x,g.y-(1-e)*.78,0)},
  (o,g,k,u,X)=>{const r=RN[k+40],e=E.io(part(u,-.45,.80+.2*r[3])),w=1-e;put(o,g,X+g.x+r[0]*.55*w+.010*Math.sin(u*2+k),g.y+(.18+.25*r[1])*w+.012*Math.sin(u*2.3+k*1.7),r[2]*.9*w,{roll:r[0]*.9*w+.03*Math.sin(u*1.9+k),yaw:r[1]*1.1*w})}];
 // the bridge: length along it -> x, y, slope
 const RD=(()=>{const P=[],f=x=>{const v=Math.max(0,x+.78);return .95*v*v/(v+.42)};let s=0,x=-3.2,y=0;const h=.004;while(x<1.2){P.push([s,x,y]);const y2=f(x+h);s+=Math.hypot(h,y2-y);x+=h;y=y2}const i0=P.findIndex(p=>p[1]>=-1.16);const o=P[i0][0];P.forEach(p=>p[0]-=o);return P})();
 const road=s=>{const h=(RD[RD.length-1][0]-RD[0][0])/(RD.length-1);let i=Math.max(0,Math.min(RD.length-8,Math.floor((s-RD[0][0])/h)));while(i<RD.length-8&&RD[i+1][0]<s)i++;while(i>0&&RD[i][0]>s)i--;const a=RD[i],b=RD[i+1],f=(s-a[0])/(b[0]-a[0]),c=RD[Math.min(RD.length-1,i+7)],d=RD[Math.max(0,i-6)];return[lerp(a[1],b[1],f),lerp(a[2],b[2],f),Math.atan2(c[2]-d[2],c[1]-d[1])]};
 const night=u=>part(u,.80,1.05)*(1-part(u,1.45,1.85));
 const stations=t=>A.map((a,i)=>i).filter(i=>t>=40.4||Math.abs(i*S-camX(t))<S*1.02);
 return{ST,A,load,DIVE,
  // the pictures the cards need at this second
  view,faces:t=>stations(t).map(i=>[i,'h_'+A[i].id,Math.round(keys(...A[i].map)(t-ST[i]))]),
  draw(t){V.dust=0;V.vig=.35;V.gain=1;V.near=.05;V.far=40;V.glo=.8;V.ink=0;V.A=null;V.expo=1;V.roll=0;V.upv=[0,1,0];V.mirF=.95;V.fog=[7,.12];V.spot=[0,0,0,0];
   const w=view(t),{d,x,j,dv,i,u}=w;V.f=w.f;V.eye=w.eye;V.at=w.at;
   const fz=i===4&&t<40.5?lerp(1.5,0,E.io(part(u,-.35,.75))):0;V.F=Math.max(.3,d-fz);V.ap=lerp(i===4?.050:.020,.010,j)*(1-dv*.999);
   GL.setCam(V.j);const cuts=[],nt=t>=34.6&&t<37.4?night(t-35):0;
   A.forEach((a,n)=>{const v=t-ST[n];if(j<=0&&Math.abs(n*S-x)>S*1.05)return;const lift=n===0?.10*Math.pow(Math.max(0,v-.7),1.6)*(1-part(t,33.2,33.6)):0;
     let cxn=n*S+CX,yw=-.155+.05*cl(v,-.5,2),yy=lift,rl=n===0?.05*Math.pow(Math.max(0,v-.8),1.4)*(1-part(t,33.2,33.6)):0;const g=glide(part(t,GO[0]+.03*Math.abs(n-2),GO[1]+.03*Math.abs(n-2)));cxn=lerp(cxn,MID+(n-2)*.688,g);yw=lerp(yw,0,g);yy=lerp(yy,.47,E.back(g));
     // every card comes with its question to us, and turns on the beat; together they turn once more, one after the other
     const tn=turn(v),sp=E.io(part(t,40.78+n*.075,41.62+n*.075)),lf=Math.sin(Math.PI*cl(tn)),yT=yw-Math.PI*(1-tn)+2*Math.PI*sp;yy+=.035*lf+.05*Math.sin(Math.PI*sp);
     GL.push(cxn,yy,.22*lf,yT,0,.604,1,TH,200+n*100,201+n*100,0,(dv>0?1-(n===2?part(t,42.93,43.10):part(t,42.80,42.90)):1),1,1,1,rl)});
   // the words
   if(t<41.1)L.forEach((l,n)=>{const v=t-ST[n];if(v<-1.1||Math.abs(n*S-x)>S*1.1)return;const sink=n===4?E.in(part(t,40.55,41.0)):E.in(part(t,40.36,40.72));const o=[];l.forEach((g,k)=>MOVES[n](o,g,k+n*22,v,n*S,l));if(sink>0)o.forEach(c=>c[1].y-=sink*.9);cuts.push(...o)});
   if(t>40.9){const w=END.w;END.forEach((g,k)=>{const e=E.out(part(t,41.02+g.i*.022,41.75+g.i*.022));if(e>0)put(cuts,g,MID-w/2+g.x,g.y-(1-e)*.5,.55,{n:14,dim:1-part(t,42.5,42.8)})})}
   V.expoCard=1;GL.pass(cuts,false);
   // night falls while we go in: the drawn Moon becomes the real one
   const s=part(t,42.93,43.10);if(s>0){V.dust=s;V.gain=lerp(1,1.5,s);V.vig=lerp(.35,.15,s);GL.sky.sun([960,430,402,0],[960,430,402*1.035,1],[s,0],t,true)}}}})();

/* ═══ the Sun, and the day it goes out ═══ */
const SKY=(()=>{const V=GL.V,RE=4.2,PH0=.35,W0=.20,D=Math.PI/180;let T=null;
 const TAP=45,GO=51.2,HIT8=55;                                   // the button, the clock starts, the news arrives
 const front=t=>t<GO?0:RE*1.0*part(t,GO,HIT8)+Math.max(0,t-HIT8)*2.4;      // how far the darkness has come
 const phi=t=>PH0+W0*(t-51)*(t<51?.35:1);
 const wide=t=>E.sine(part(t,GO-.12,GO+1.3));
 function cam(t){const u=wide(t),p=phi(t),ep=[Math.cos(p)*RE,0,Math.sin(p)*RE];
  const az0=p,k=(t-46)*.02;                                        // close: riding beside the Earth
  const c=[ep[0]-Math.sin(p)*(2.05-k)-Math.cos(p)*(.30+k*2),.34+k*1.5,ep[2]+Math.cos(p)*(2.05-k)-Math.sin(p)*(.30+k*2)],a=[ep[0]-Math.cos(p)*.10,.02,ep[2]-Math.sin(p)*.10];
  const al=phi(HIT8)+66*D+(t-HIT8)*.02,w=[Math.cos(al)*6.0,6.9-.12*(t-GO),Math.sin(al)*6.0];
  V.eye=c.map((x,i)=>lerp(x,w[i],u));V.eye[1]+=Math.sin(Math.PI*u)*.6;V.at=a.map((x,i)=>lerp(x,[0,-.25,0][i],u));V.upv=[0,1,0];V.f=1600;V.roll=0;
  V.F=lerp(2.05,Math.hypot(...V.eye),u);V.dap=lerp(.050,.012,u);V.ap=.004;V.fog=[1e3,0];V.spot=[0,0,0,0];V.expo=1;V.near=.02;V.far=80}
 return{TAP,GO,HIT8,front,phi,async load(){T=await Promise.all([['day.jpg',1],['night.jpg',1],['clouds.png',0],['water.png',0]].map(async([f,s])=>GL.sky.photo(await GL.img('a/sky/'+f),s)))},
  // the disc, straight on
  sun(t){const on=t<TAP?1:t<TAP+.075?1-(t-TAP)/.075:0,af=0;const m=E.io(part(t,43.12,44.45)),R=402*(1+.045*(1-Math.exp(-(t-43.1)*3.2)));
   V.dust=1;V.vig=.15;V.gain=1.5;GL.sky.sun([960,430,R*(t<TAP?1:lerp(1,.93,part(t,TAP,TAP+.075))),0],[960-m*1040,430-m*120,R*1.035,m<.999?1:0],[on*on,af],t)},
  space(t){V.dust=1;V.vig=.35;V.gain=1.25;cam(t);GL.setCam(V.j);const f=front(t),lum=.42*part(t,45.5,46.6)*(1-part(t,56,57)),p=phi(t),ep=[Math.cos(p)*RE,0,Math.sin(p)*RE],u=wide(t);
   GL.sky.dust(t,f,lum,u);const la=.55*u*(1-part(t,HIT8,HIT8+.3));
   if(la>0){GL.sky.line(RE,p,2*Math.PI,1.1,[.75,.72,.66,la*.55],0);GL.sky.line(RE,p-1.25,1.25,2.3,[1,.98,.92,la*1.5],1)}
   if(f>0)GL.sky.line(f,0,2*Math.PI,1.3,[1,.84,.56,.55*part(t,GO,GO+.3)*(1-part(f,RE*.98,RE*1.12))],0);
   GL.g.enable(GL.g.DEPTH_TEST);const lit=f<RE-.02?1:1-part(f,RE-.02,RE+.10);const day=part(t,45.6,46.7);
   GL.sky.earth(T,[...ep,lerp(.33,.235,u)],[3.93+.10*(t-47),.41,0],{on:lit*day,night:day,cl:.004*(t-46)})},
  // the news has arrived: no pull, no light. straight on, into the dark
  gone(t){V.dust=1;V.vig=.35;V.gain=1.25;const u=t-HIT8,z=Math.pow(Math.max(0,u-.25),1.8)*1.9;V.eye=[0,.1,3.1];V.at=[0,0,0];V.upv=[0,1,0];V.f=1600;V.F=3+z;V.ap=.004;V.fog=[1e3,0];V.near=.02;V.far=200;GL.setCam(V.j);
   const lit=1-part(u,.02,.30),x=.93+z*.16+u*.03,y=-.05+z*.075;GL.g.enable(GL.g.DEPTH_TEST);GL.sky.earth(T,[x,y,-z,.86],[4.40+.085*u,.41,.30],{on:lit,night:part(u,-.3,.45)*(1-part(t,56.35,56.95)),cl:.036,sun:[x-6,y+1.2,2.6-z]})},
  draw(t){if(t<45.75)this.sun(t);else if(t<HIT8)this.space(t);else this.gone(t)}}})();

/* ═══ one thing leads to another: words, then cards. the last one does not fall: it turns over ═══ */
const lin=h=>[1,3,5].map(i=>Math.pow(parseInt(h.slice(i,i+2),16)/255,2.2)),SLIN=SUB.map(s=>lin(s[2]));
const smooth=(...k)=>{// a curve through the points, with no corner in it
 const x=k.map(p=>p[0]),y=k.map(p=>p[1]),n=k.length,d=[],m=[];for(let i=0;i<n-1;i++)d.push((y[i+1]-y[i])/(x[i+1]-x[i]));m.push(d[0]);for(let i=1;i<n-1;i++)m.push(d[i-1]*d[i]<=0?0:2*d[i-1]*d[i]/(d[i-1]+d[i]));m.push(d[n-2]);
 return t=>{if(t<=x[0])return y[0];if(t>=x[n-1])return y[n-1];let i=0;while(t>x[i+1])i++;const h=x[i+1]-x[i],s=(t-x[i])/h,s2=s*s,s3=s2*s;return y[i]*(2*s3-3*s2+1)+m[i]*h*(s3-2*s2+s)+y[i+1]*(3*s2-2*s3)+m[i+1]*h*(s3-s2)}};
const MORE=18;   // seconds given to the rest of the app
const TX={fall:67+MORE,answer:'The Sun could be gone already.'};let DOM=null;const makeDOM=()=>{
 const V=GL.V,CW=.604,TH=.034,DD=.42,X0=TX.fall;       // card width, thickness, gap between two of them
 // the sentence, standing on the glass
 const U=400,word=(txt,desc)=>{const S=U*1.02,w=measure(txt,S),h=S*(desc?1.03:.80);return Object.assign(GL.sheet(w+40,h,x=>{x.font=`600 ${S}px Fraunces`;x.letterSpacing='-0.028em';x.fillStyle='#fff';x.textBaseline='alphabetic';x.fillText(txt,20,S*.785)}),{W:(w+40)/U,H:h/U})};
 const measure=(txt,S)=>{const x=document.createElement('canvas').getContext('2d');x.font=`600 ${S}px Fraunces`;x.letterSpacing='-0.028em';return x.measureText(txt).width};
 const words=[word('One thing',true),word('leads to',false),word('another.',false)];
 const DS=20,lab=(()=>{const S=96,x=document.createElement('canvas').getContext('2d');x.font=`800 ${S}px Figtree`;x.letterSpacing='-1.92px';const w=x.measureText(TX.answer).width+40,h=S*.80+DS;return Object.assign(GL.sheet(w,h,c=>{c.fillStyle='#fff';c.font=`800 ${S}px Figtree`;c.letterSpacing='-1.92px';c.textBaseline='alphabetic';c.fillText(TX.answer,20,S*.80)}),{W:w/U,H:h/U})})();
 // the run: [x,z,heading,height]. one bend, then straight to the last card: the one before it lands at its feet
 const run=[[0,0,0,lab.H,lab],[0,-.36,0,words[0].H,words[0]],[0,-1.43,0,words[1].H,words[1]],[0,-2.29,0,words[2].H,words[2]]],N=28;
 {let x=0,z=-3.12;for(let i=0;i<N;i++){const a=i<3||i>=24?0:.95*Math.sin((i-3)/21*2*Math.PI),d=i===N-2?1.036:DD;run.push([x,z,a,1,null,i]);x-=Math.sin(a)*d;z-=Math.cos(a)*d}}
 const NR=run.length,END=run[NR-1];
 // when each one starts to go: the words on the beat, the cards four a second, then eight. the last one is touched on a beat
 const T=[X0,X0+.5,X0+1.5,X0+2.5,X0+3.5,X0+4];while(T.length<NR-1)T.push(T.at(-1)+(T.at(-1)<X0+6-1e-6?.25:.125));T.push(X0+8.5);
 const FT=X0+9.36,FD=.95,gaps=run.map((r,i)=>i<NR-1?Math.hypot(run[i+1][0]-r[0],run[i+1][1]-r[1]):DD);
 // how far a card can lean on the next one, itself leaning by "next" and turned by D: the first corner that touches stops it
 const lean=(d,h,next,D=0)=>{const A=Math.sin(next),c=Math.cos(next),B=c*Math.cos(D),C=d*B-TH+TH/2*c*(1-Math.cos(D))-CW/2*c*Math.abs(Math.sin(D));return Math.atan2(A,B)+Math.asin(cl(C/(h*Math.hypot(A,B)),0,.999))};
 const kickf=u=>u*(.30+.70*u);
 const TURN=gsap.parseEase('back.out(1.3)'),ICON=.8;
 const DOMf={DS,run,T,FT,FD,END,ICON,lab,words,prog:t=>{let i=0;while(i<T.length-1&&T[i+1]<=t)i++;return i+(i<T.length-1?cl((t-T[i])/(T[i+1]-T[i])):0)}};
 const ang=new Float32Array(NR);
 DOMf.draw=(t,o={})=>{V.A=null;const cuts=[];let m=-1;while(m+1<NR&&T[m+1]<=t)m++;
  // the front card falls freely; every one behind it rests on the one ahead
  ang[NR-1]=0;for(let i=NR-2;i>=0;i--){const d=gaps[i],h=run[i][3],D=run[i+1][2]-run[i][2],rest=lean(d,h,0,D);if(i>m)ang[i]=0;else if(i===m){const u=(t-T[i])/(T[i+1]-T[i]);ang[i]=rest*(i<1||i===NR-2?Math.pow(u,2.1):kickf(u))}else ang[i]=i===NR-2?rest:lean(d,h,ang[i+1],D)}
  const P=o.P,sol=E.io(part(t,X0-.50,X0-.06)),cd=E.sine(part(t,X0+1.7,X0+2.9))*(1-E.sine(part(t,FT+.42,FT+1.10)));for(let i=0;i<NR-1;i++){const r=run[i];if(P!==undefined&&(i<P-22||i>P+34))continue;const nx=ang[i-1]||0,v0=i>4&&nx>.35?Math.cos(nx-ang[i])-DD*Math.sin(Math.max(0,ang[i])):0;
   if(r[4]){const s=r[4];cuts.push([s,{x:r[0],z:r[1]-(i?0:.5*(1-sol)*.11),w:s.W,h:s.H,th:i?.13:lerp(.003,.11,sol),n:i?20:16,pitch:ang[i],dim:(i?part(t,T[i]-.20,T[i]+.03):lerp(1.16,1,sol))*(1-.86*part(t,T[i+1]-.14,T[i+1]+.16))}])}
   else if(cd>.004){const k=r[5],c=SLIN[k%20];GL.push(r[0],0,r[1],r[2],ang[i],CW,1,TH,100+k%40,-1,v0,cd,c[0],c[1],c[2],0)}}
  // the last one. it shivers when it is touched; then it turns, and its back is the app
  {const u=part(t,FT,FT+FD),tn=u<.4?.5*Math.pow(u/.4,2):.5+.5*TURN((u-.4)/.6),v=Math.max(0,t-T[NR-1]),k=E.io(part(tn,.22,.78)),W2=lerp(CW,ICON,k),H2=lerp(1,ICON,k),c=SLIN[(N-1)%20].map(q=>lerp(q,1,k));
   const near=E.sine(part(t,X0+4,X0+8));if(o.last!==0)GL.push(END[0],.5-H2/2+.03*Math.sin(Math.PI*cl(tn)),END[1],Math.PI*tn,-.05*Math.exp(-5*v)*Math.sin(19*v),W2,H2,TH,700,701,t<FT?.05*part(v,0,.02):0,lerp(cd>.004||t>FT?1:0,1.173,k)*(t<FT?E.sine(part(t,X0+1.7,X0+2.9))*lerp(.55,1,near):1),c[0],c[1],c[2],0)}
  GL.pass(cuts,false)};
 return DOMf};
const V_=GL.V;
// the lens runs low behind the wave, and stops in front of the card that is still standing
const camDom=t=>{const D=DOM;let p=0;for(let i=-6;i<=6;i++)p+=D.prog(t+i*.09*part(t,TX.fall+3,TX.fall+4.5))/13;const X=TX.fall,run=D.run;
 const at=q=>{const i=Math.max(0,Math.min(run.length-1.001,q)),k=Math.floor(i),f=i-k;return[lerp(run[k][0],run[k+1][0],f),lerp(run[k][1],run[k+1][1],f)]};
 const avg=(q,w)=>{let x=0,z=0;for(let j=-4;j<=4;j++){const a=at(q+j*w/4);x+=a[0];z+=a[1]}return[x/9,z/9]};
 const back=smooth([X,4],[X+1.2,3.9],[X+2.6,3.7],[X+3.6,2.9],[X+5,2.55],[X+6.5,2.6],[X+8,2.9])(t),hi=smooth([X,.61],[X+.9,.95],[X+2.4,1.25],[X+3.6,1.28],[X+5,1.30],[X+6.5,1.22],[X+8,1.05])(t);
 const W=avg(p,t<X+3.6?.6:3),L=avg(Math.min(run.length-1,p+lerp(.5,4.5,part(t,X+3,X+6))),t<X+4?1:4);
 const B=avg(p-lerp(0,5,part(t,X+4,X+7)),t<X+4.5?.6:6),hx=B[0]-W[0],hz=B[1]-W[1],ang=lerp(0,Math.atan2(hx,Math.max(.4,hz)),part(t,X+4,X+6.5)*.8);
 let eye=[W[0]+Math.sin(ang)*back,hi,W[1]+Math.cos(ang)*back],tgt=[lerp(W[0],L[0],.6),lerp(.61,.42,part(t,X,X+3)),lerp(W[1],L[1],.55)];
 // in front of the last one: straight, level with its middle, and a little nearer all the time
 const b=E.io(part(t,X+7.1,X+8.9)),[ex,ez]=D.END,q=E.sine(part(t,X+8.1,D.FT+D.FD)),e2=[ex,lerp(.95,.5,q),ez+lerp(2.95,2.42,q)];eye=eye.map((v,i)=>lerp(v,e2[i],b));tgt=tgt.map((v,i)=>lerp(v,[ex,.5,ez][i],b));
 const V=V_;V.eye=eye;V.at=tgt;V.upv=[0,1,0];V.f=1600;V.F=lerp(Math.hypot(W[0]-eye[0],.5-eye[1],W[1]-eye[2]),Math.hypot(ex-eye[0],.5-eye[1],ez-eye[2]),b);V.ap=lerp(lerp(.012,.05,part(t,X+3,X+5)),.028,b)*(1-part(t,D.FT+.72,D.FT+.94));
 const r=lerp(lerp(2.7,5.2,E.sine(part(t,X+2.4,X+5.5))),1.5,E.io(part(t,X+7.9,X+9.1)));V.spot=[lerp(W[0],ex,b),lerp(W[1]-.4,ez,b),r,r*2.1];V.fog=[7,.10];V.mirF=.9*E.sine(part(t,X-.55,X))*(1-E.sine(part(t,D.FT+.72,D.FT+1.14)));V.vig=.55*(1-b);V.expo=1;V.glo=lerp(1,.45,part(t,X+3,X+4.4));V.dust=0;V.gain=1;V.near=.05;V.far=220;V.roll=0;V.ink=0;return p};
const drawDom=t=>{const p=camDom(t);GL.setCam(V_.j);DOM.draw(t,{P:p,last:t<DOM.FT+1.12?1:0})};

/* ═══ one question, answered in the app's own card: a pick, how sure, and the card turns over ═══
   The faces are the app's, filmed in the app's own widget (faces.dart), tap by tap. */
const ASK=(()=>{const V=GL.V,f=2330,T1=49.5,T2=51.5,FL=52.42,FE=53.12,BK=58.92,TH=.030;
 // a point of the card, in the app's own pixels (366 x 606)
 const at=(x,y)=>[(x-183)/606,1-y/606,0];
 // the lens: what it looks at on the card, how big one card's height is, how far the card is turned
 const cx=smooth([47.35,.045],[49,.0],[49.42,.135],[50.45,.14],[51.15,.105],[51.95,.10],[52.5,0],[53.6,0]),
  cy=smooth([47.35,.775],[48.9,.715],[49.42,.425],[50.35,.41],[51.1,.268],[51.9,.262],[52.5,.478],[53.6,.5]),
  sc=smooth([47.35,2330],[48.9,1930],[49.5,1880],[50.4,1930],[51.15,2130],[51.9,2200],[52.52,905],[52.80,930],[53.5,3900]),
  yw=smooth([47.35,-.38],[48.95,-.17],[50.4,-.11],[51.9,-.05],[52.4,0]);
 const cx2=smooth([58.8,-.40],[59.65,-.258],[62.9,-.256]),cy2=t=>smooth([58.8,.76],[59.65,.828],[60.80,.818],[61.5,.664],[62.9,.642])(t)-1.25*E.in(part(t,62.60,62.93)),sc2=smooth([58.8,1350],[59.65,1610],[60.80,1670],[61.5,1570],[62.9,1630]);
 const view=t=>{const b=t>58,x=(b?cx2:cx)(t),y=(b?cy2:cy)(t),d=f/(b?sc2:sc)(t);return{eye:[x,y+.03*d*(b?.6:.35),d],at:[x,y,0],f,d}};
 const TURN=gsap.parseEase('back.out(1.2)');
 const face=t=>t<T1?0:t<T2?1+Math.min(67,Math.floor((t-T1)*60+1e-4)):69+Math.min(29,Math.floor((t-T2)*60+1e-4));
 return{T1,T2,FL,FE,BK,view,at,scale:t=>(t>58?sc2:sc)(t),
  // the two sides of the card at this second
  faces:t=>t<58?[[0,`a/ask/f${String(face(t)).padStart(3,'0')}.jpg`]]:[[0,'a/ask/f098.jpg'],[1,`a/back/f${String(Math.max(0,Math.min(45,Math.floor((t-BK-.30)*60)))).padStart(3,'0')}.jpg`]],
  draw(t){V.dust=0;V.vig=.30;V.gain=1;V.near=.03;V.far=40;V.glo=.8;V.ink=0;V.A=null;V.expo=1;V.roll=0;V.upv=[0,1,0];V.mirF=.95;V.fog=[9,.1];V.spot=[0,0,0,0];
   const w=view(t);Object.assign(V,{eye:w.eye,at:w.at,f});V.F=w.d;
   if(t>58){const u=part(t,BK,BK+.62),tn=u<.4?.5*Math.pow(u/.4,2):.5+.5*TURN((u-.4)/.6);V.ap=.020;GL.setCam(V.j);
    GL.push(0,.03*Math.sin(Math.PI*cl(tn)),0,lerp(-.31,-.07,E.sine(part(t,59,62.6)))-Math.PI*(1-tn),0,.604,1,TH,701,700,0,part(t,BK-.05,BK+.12),1,1,1,0);GL.pass([],false);return}
   const tn=E.io(part(t,FL,FE)),y=yw(t)+Math.PI*tn,open=tn>.5;V.ap=lerp(.030,.004,part(t,51.9,52.5));GL.setCam(V.j);
   const card=[0,.02*Math.sin(Math.PI*tn),0,y,0,.604,1,TH,700,-1,0,E.sine(part(t,47.42,47.95)),open?.005:.025,open?.01:.107,open?.03:1,0];
   GL.push(...card);GL.pass([],false);
   // past the edge, the other side is not a side: it is the place itself
   if(open){GL.door(card);SKY.draw(t-2);GL.shut2()}}}})();
/* the paths and the books of the part on the rest of the app: made by rest.py from the app itself */
const ROADS=[["Thinking", "#f2f1ec", 17], ["Cinema", "#6e3aff", 12], ["Psychology", "#9b5cff", 19], ["Music", "#c13aff", 12], ["Weird facts", "#e040fb", 10], ["Art", "#ff00a8", 12], ["Pop culture", "#ff3d7f", 12], ["Human body", "#ff2d5f", 15], ["Medicine", "#ff3b30", 14], ["Food", "#ff7a1a", 12], ["History", "#ffb000", 11], ["Money and saving", "#ffe600", 13], ["Numbers and statistics", "#00d451", 12], ["Thinking like a scientist", "#00e5a0", 15], ["Communication", "#00d9d9", 11], ["General knowledge", "#00a6ff", 16], ["Critical thinking", "#2b5cff", 10], ["Understanding people", "#9b5cff", 11], ["Leadership", "#c13aff", 12], ["Persuasion", "#ff3d7f", 12], ["Spotting fakes", "#ff3b30", 16], ["Better decisions", "#ff7a1a", 14], ["Focus", "#ffb000", 15], ["Life", "#ffc49b", 18], ["Economics", "#ffe600", 19], ["Sport", "#a6ff00", 13], ["Nature", "#00d451", 15], ["Science", "#00e5a0", 14], ["Maths", "#0e9a70", 10], ["Language", "#00d9d9", 10], ["Technology", "#00a6ff", 13], ["Space", "#2b5cff", 15], ["Philosophy", "#4c6fff", 14]],CHAPTERS=[["Catch your own bias", [["Bias", "10 cards · 6 min"], ["Change your mind", "10 cards · 6 min"], ["Check yourself", "5 questions"]]], ["Take an argument apart", [["Arguments", "10 cards · 6 min"], ["Clear thinking", "10 cards · 6 min"], ["Paradoxes", "10 cards · 6 min"], ["Check yourself", "5 questions"]]], ["Check what you’re told", [["Knowledge", "10 cards · 6 min"], ["Learn from the past", "10 cards · 6 min"], ["Check yourself", "5 questions"]]]],BOOKS=[[0.6433, "#cf3c2a", "#f2f1ec", "Humble Pi", "Matt Parker"], [0.6612, "#ee471d", "#f2f1ec", "Thinking in Bets", "Annie Duke"], [0.6572, "#ac7b2b", "#111", "Deep Work", "Cal Newport"], [0.6612, "#fff22d", "#111", "Weapons of Math Destruction", "Cathy O’Neil"], [0.6635, "#8fe4cb", "#111", "Range", "David Epstein"], [0.6663, "#717962", "#f2f1ec", "Silent Spring", "Rachel Carson"], [0.6562, "#273e70", "#f2f1ec", "A Short History of Nearly Everything", "Bill Bryson"], [0.6593, "#7092b8", "#111", "Zero to One", "Peter Thiel"], [0.6356, "#2b348b", "#f2f1ec", "The Structure of Scientific Revolutions", "Thomas S. Kuhn"], [0.6535, "#000000", "#f2f1ec", "Cosmos", "Carl Sagan"], [0.6617, "#fbf8f1", "#111", "Sapiens", "Yuval Noah Harari"], [0.6617, "#fefdf9", "#111", "Thinking, Fast and Slow", "Daniel Kahneman"], [0.6617, "#f50000", "#f2f1ec", "Business Adventures", "John Brooks"], [0.6617, "#ffffff", "#111", "Factfulness", "Hans Rosling"], [0.6617, "#e1bc63", "#111", "The Intelligent Investor", "Benjamin Graham"], [0.6617, "#fff000", "#111", "Because Internet", "Gretchen McCulloch"], [0.6617, "#97a376", "#111", "The Disappearing Spoon", "Sam Kean"], [0.633, "#f6e4ba", "#111", "Gut", "Giulia Enders"], [0.6617, "#ea5c88", "#111", "Influence", "Robert B. Cialdini"], [0.6346, "#89a4a2", "#111", "This Is Your Brain on Music", "Daniel J. Levitin"], [0.6104, "#cfccc1", "#111", "The Psychology of Money", "Morgan Housel"], [0.6626, "#fffde4", "#111", "Nudge", "Thaler, Sunstein"], [0.6617, "#f6f6ea", "#111", "Atomic Habits", "James Clear"], [0.6617, "#fefefe", "#111", "Superforecasting", "Tetlock, Gardner"]],SWAN=[["A bird that should not exist", ["Nassim Nicholas Taleb opens with a simple observation about swans. For centuries, Europeans had seen only white ones, so the sentence \"all swans are white\" carried the weight of a law of nature. Then explorers reached Australia and found black swans there. One sighting ended a belief that no number of white swans could ever have proved. Taleb uses the episode to introduce his central idea, the black swan: an event that lies outside what we expect, carries a massive impact, and is explained afterwards as if it had been predictable all along.", "The book is about how little we know about the events that shape history, and how confidently we pretend otherwise. Taleb's examples range widely. A little-known book becomes a best seller, a handful of firms grow into giants, markets crash and wars break out, and the attacks of September 2001 change the course of politics. In each case the surprise was the event itself, while the explanations that followed sounded far more certain than the forecasts that came before.", "Taleb writes as a former options trader who spent years making money from the things that other people insisted could not happen. That background shapes his tone. He is less interested in the abstract theory of probability than in the practical damage done by people who use it badly, from bankers with risk models to pundits with forecasts. He is blunt about the experts who fill newspapers and conferences, and he does not expect them to thank him.", "The idea rests on three features. A black swan is rare, it has an extreme impact, and, once it has happened, we make it seem predictable. Taleb regards the third feature as the most dangerous. After the event we build a neat account of why it occurred, and that account convinces us that the world is more orderly than it is. The rest of the book is an attack on that comfort, and an argument for living with what cannot be foreseen.", "The chapters that follow move from swans to markets, and from history to the everyday decisions of a person choosing a career or a house. Taleb does not claim that every event is a black swan. Most days are ordinary, and most of what happens can be explained reasonably well. His argument is narrower and more useful: the events that matter most to a society are the ones that routine knowledge handles worst."]], ["The turkey and its confidence", ["To make the problem concrete, Taleb tells the story of a turkey. A farmer feeds it every morning, and each feeding is a small piece of evidence that the farmer is a kind and reliable provider. Day after day the record grows, and so does the turkey's confidence. From the bird's point of view, nothing could look safer. Then comes the day before Thanksgiving. The food does not arrive, and the turkey learns what its data could never have shown it.", "The turkey is not foolish. Its reasoning is sound on everything it has observed, which is exactly the trouble. A long run of past regularity is a weak guide when the process producing it is about to change. Taleb aims the lesson at anyone whose sense of security rests on a quiet record: the trader whose risk model has never seen a crash, the engineer who has never seen a flood large enough to topple a levee, the citizen who assumes that the peace of recent decades will simply continue. A calm history is not evidence that the danger has gone.", "Taleb connects this to the old problem of induction, the philosophical puzzle that no number of observations proves a general rule. The problem bites hardest in practice when the observations are the wrong kind. A sample that contains no extreme events will produce a model that assigns them almost no weight. The model then looks precise and reassuring, and it is most dangerous exactly when the rare event finally arrives, because the people relying on it have no plan for that day.", "The turkey teaches a lesson about the gap between what we have seen and what could happen. Taleb asks his readers to notice how much of their knowledge is built across that gap without their noticing it. The useful question is not how reliable the past has been, but what the day before Thanksgiving would look like in one's own life, and whether anyone would recognise it in time.", "The turkey's error was not in its arithmetic but in its assumptions about the world. A better question for the turkey would have been what kind of world feeds animals on a fixed schedule, and what the farmer's purpose might be. Taleb wants readers to ask that second kind of question about their own sources of comfort."]], ["Mediocristan and Extremistan", ["Taleb draws a distinction between two kinds of world. In Mediocristan, no single item can change the total very much. Gather a thousand adults and add the tallest of them to the group, and the average height barely moves. Human height and weight, and most ordinary measurements, live here. The familiar bell curve describes them well, and the future of such quantities is tame. Few surprises can be large enough to matter.", "In Extremistan, one observation can dominate everything. Wealth is the obvious case. Put a billionaire into a room of ordinary people and the average fortune soars, while the typical person in the room is unchanged. Book sales, the sizes of cities, the number of citations a paper receives and the earnings of authors follow the same pattern. A few enormous winners account for most of the total, and no amount of routine observation tells you when the next giant will appear.", "The mistake Taleb warns against is applying the tools of Mediocristan to the problems of Extremistan. Economists and risk managers often fit bell curves to financial prices, and the curves say that large moves are almost impossible. Yet markets move in jumps and clusters that such curves cannot produce. Taleb argues that the models are most confident where they have the least right to be, and that the costs of their errors fall on everyone except the people who built them.", "He also describes what he calls the ludic fallacy, the habit of treating the real world as if it were a casino. In a casino the odds are known, the outcomes are listed and the dice are fair. Games are useful for teaching probability, but they flatter us. A gambler knows exactly what might come up, whereas a publisher, a doctor or a policymaker usually does not, and the unknown outcomes are the ones that matter most.", "Taleb's point is not that probability is useless. It is that the tools must match the territory. A thermometer is excellent for temperature and poor for judging a novel, and a model built on routine variation is excellent for routine variation and dangerous when extremes dominate. Knowing which kind of world one is in is the first and often the hardest step."]], ["Stories we tell after the fact", ["Humans are storytellers, and Taleb thinks this is both our gift and our weakness. We take a sequence of events and fit it into a tidy account with a cause, a hero and a moral. The story gives us a feeling of understanding, which is comforting and reduces anxiety. But these accounts are usually assembled after the outcome is known, so they mistake luck for design and make the past look more inevitable than it was.", "Taleb calls this the narrative fallacy. Before an event, many outcomes were possible. Afterwards, one of them dominates our memory and our explanations. Ask people why a company succeeded and they will point to its vision and discipline. Those qualities may be real, but many firms with the same vision and discipline failed, and those failures are forgotten because they make no good story. The survivors become the examples, and the rest disappear from view.", "The problem is worst in journalism and history. Newspapers explain each day's market movement with a cause, although the same movement might have had no cause at all. Biographies of successful people present a sequence of wise decisions and leave out the countless gambles that went nowhere. The survivors write the books, and the failures stay unread. Taleb suggests that this filtering makes us systematically overconfident about how much skill and foresight can achieve.", "Taleb's remedy is not to stop telling stories, which would be impossible, but to remember that they are stories. When we hear an explanation of why something happened, we should ask what else might have happened, and how much of the outcome was chance. The question is a small habit of mind. It guards against the most common error the book describes, which is the belief that the past was always going to turn out the way it did.", "Ask any group of people to explain a famous financial crisis and each will offer a tidy account, usually one that fits their existing views. The more confident the explanation, the more it deserves a second look. Taleb would have them test it by asking what the account predicts that they had not already seen."]], ["Black swans, good and bad", ["Black swans are not always disasters. Taleb distinguishes negative black swans, such as wars and financial crashes, from positive ones, such as the printing press, the spread of personal computers and the rise of the internet. Each reshaped the world in ways almost nobody had foreseen, and each arrived as a surprise to the people living through it. Taleb is interested in both kinds, because the same mechanism drives them.", "The mechanism is that a few events produce most of the effects. In a world of extremes, a handful of winners carry the total, and the gains from one important idea can dwarf everything that came before it. Taleb's own career in options rested on this asymmetry. Cheap protection against rare disasters can pay off enormously when a disaster occurs, although in most years it simply costs a little money. He admits that this is a bet on the unexpected, and he sees it as a bet worth making in some form.", "Taleb is hard on forecasters who predict the future in detail. Their predictions tend to be wrong on the events that matter most, and their confidence makes it harder to prepare for the events they missed. He cites evidence that many experts forecast little better than chance within their own fields, while remaining sure of themselves. The lesson is to stop asking for precise predictions and to ask instead which errors would be catastrophic, and how to survive them.", "The approach he recommends is often called the barbell. Keep most of your resources in extremely safe assets, and place a small portion in high-risk bets whose losses are limited and whose gains could be large. Avoid the middle ground, where moderate risks look sensible but a single bad event can ruin you. The barbell accepts that the future will surprise us, and arranges a life so that surprises are survivable and occasionally useful.", "A practical version of the barbell might be a steady job alongside a small venture whose failure would not ruin anyone. The principle is the same in both cases: protect the base thoroughly, and keep the risky part genuinely small. The mistake is to let a moderate risk grow large enough that one bad year decides everything."]], ["Living with what we cannot predict", ["If prediction is weak, what should a sensible person do? Taleb's answer begins with humility. Accept that large parts of the future are unknowable, and build systems that cope with shocks rather than systems that depend on forecasts being right. Buffers, redundancy and margins of safety do more good than a more refined model. A bridge with generous margins survives an unusual load, while a bridge designed to the exact expected load does not.", "He also recommends a change in how we treat our own knowledge. Taleb suggests building what he calls an antilibrary: a home filled with books one has not yet read. The unread books are a reminder of how much remains outside our knowledge, and they counter the vanity of a shelf that displays only what we have already mastered. The aim is to keep curiosity alive in a house full of certainties.", "Another piece of advice concerns our most cherished beliefs. Taleb warns against falling in love with a theory, a model or an identity. The more settled a belief feels, the more likely it is to fail in the one case that matters. Keeping an open mind does not mean holding no views. It is a habit of asking what evidence would change them, and of noticing when we have stopped asking.", "The book ends by asking for a different attitude toward the unforeseen. The next black swan will arrive whether or not we predict it, so the useful response is to become someone who can absorb a surprise, learn from it and resist the urge to pretend afterwards that it was obvious. Taleb's recurring message is that the world is more random than our stories about it. Acknowledging that is the first step toward sound judgement, and perhaps the only one available.", "Taleb's advice is not a call for despair. Most of life is lived in the ordinary middle of the distribution, where planning works well, and the aim is to plan for that middle sensibly while keeping enough reserve to survive the rest."]]];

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
 const NS=30,DOTS=prog(`layout(location=0)in vec2 aC;${CAM}${FAN}uniform vec4 L[33];uniform vec4 st;uniform vec2 rj;uniform float fogk,mirF;out vec2 q;flat out vec3 c;flat out float vR;
float back(float x){x=clamp(x,0.,1.)-1.;return 1.+2.7*x*x*x+1.7*x*x;}
void main(){int l=gl_InstanceID/${NS},n=gl_InstanceID-l*${NS};float i=float(l-16),z=st.x-float(n)*st.y,s=back((turned(z,i)*DU-DU*.70)/.42);
 vec3 p=bent(vec3(i*tw.w,st.w,z));q=aC*2.-1.;vec4 h=look(p);if(l==16||s<=.01||h.w<.4){gl_Position=vec4(2.,2.,2.,1.);return;}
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
  ALL=GL.sky.photo(await img('a/pg/all.jpg'),true);g.bindTexture(g.TEXTURE_2D,ALL);g.texParameteri(g.TEXTURE_2D,g.TEXTURE_WRAP_T,g.REPEAT);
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
 const hgt=lg([64.95,F/412],[65.45,5.2],[66.05,11.6],[66.6,16.6],[67.0,15.2],[67.45,8.4],[67.95,3.4],[68.45,2.05],[69.2,1.62],[70.2,1.46],[73.6,1.46],[75.4,1.5]),
  pit=smooth([65,-90],[65.6,-88],[66.3,-80],[66.85,-70],[67.3,-52],[67.75,-25],[68.15,-10],[68.7,-5.2],[69.6,-4.2],[73.6,-4.2],[75.4,-.6],[76.7,.2],[77.5,5.0],[79,5.2]),
  rol=smooth([65,0],[65.5,-3.2],[66.3,-6.5],[66.9,-5],[67.5,3],[68.1,2.2],[68.9,0],[69.8,-2.6],[70.6,0],[71.6,3.0],[72.7,.4],[73.6,0]),
  bnd=smooth([68.4,0],[69.6,.015],[70.6,0],[71.6,-.018],[72.8,-.003],[73.7,0]),
  xx=smooth([66.6,0],[67.6,.3],[68.7,1.25],[73.4,1.42],[74.6,.35],[75.4,0]),
  fz=smooth([65.2,0],[66.4,.2],[67.1,-.35],[67.7,-1.9],[68.3,-3.7],[69,z1],[70,z1-4],[71,z1-8],[72,z1-12],[73,z1-16],[73.8,z1-19.2],[74.5,ZH+11.0],[75.2,ZH+8.3],[75.9,ZH+7.0],[76.9,ZH+6.65],[77.6,ZH+6.75],[79,ZH+6.45]);
 // where the pages are, in points of the app: the middle one by the finger, the others by themselves
 const FL=[[63.86,560],[64.40,1275],[64.86,2290]],scroll=t=>{let p=-62;for(const[a,b]of FL)p=lerp(p,b,E.out(part(t,a,a+.62)));return p},slide=t=>{const u=Math.max(0,t-64.9);return 1.9*u+1.05*u**2.2};
 const phone=t=>({y:(1-E.out(part(t,62.86,63.62)))*1130,o:E.io(part(t,64.93,65.62))});
 // a big flat thing standing up: it hits the upright, passes it by a hair, and settles
 const stand=(u,q)=>u<q?1.018*Math.pow(u/q,1.7):1+.018*Math.cos((u-q)/(1-q)*Math.PI*3)*Math.pow(1-(u-q)/(1-q),2);
 // ── the book that opens
 const TO=77.0,TC=78.66,TE=79.0,NL=44,BH=3,BW=BH*SWAN_B[0],TH0=.56,BA=k=>73.74+.25*k,HA=75.2;
 return{load,phone,scroll,TK,STEPS,TO,TC,BA,HA,
  draw(t){const p=pit(t)*Math.PI/180,c=Math.cos(p),s=Math.sin(p),eye=[xx(t),hgt(t),fz(t)],y=eye[1];V.near=.05;V.far=160;V.dust=0;V.gain=1;V.ink=0;V.A=null;V.roll=rol(t)*Math.PI/180;V.eye=eye;V.at=[eye[0],y+s*10,eye[2]-c*10];V.upv=[0,c,s];V.f=F;V.expo=1;V.glo=.8;V.spot=[0,0,0,0];V.fog=[9,.085];
   const down=part(t,67.2,68);V.vig=lerp(.10,.42,part(t,65,66));V.mirF=.9;V.F=lerp(y/Math.max(.3,-s),t<74.4?4.6:Math.max(3.4,eye[2]-ZH),down);V.ap=lerp(.022*y*part(t,65,66.3),lerp(.024,.034,part(t,74,75.4)),down);GL.setCam(V.j);
   const m=V.j.w,fogk=.05*part(t,67.7,68.7),tw=[t-TW,ZT,WV,GAP],tex=(P,n,i,k,T)=>{g.activeTexture(g.TEXTURE0+i);g.bindTexture(k,T);g.uniform1i(P.u[n],i);g.activeTexture(g.TEXTURE0)},use=(P,mr)=>{g.useProgram(P.p);GL.cam(P,mr);if(P.u.bd)g.uniform2f(P.u.bd,bnd(t),eye[2]);return P.u};
   // the roads: how bright each one is, at this second; the one we are on is lit as far as we have come
   const pick=E.sine(part(t,68.75,69.5)),low=1-E.sine(part(t,73.7,74.7)),La=new Float32Array(132);for(let i=0;i<33;i++){La.set(LANE[i],i*4);La[i*4+3]=i===16?1-part(t,76.4,77):lerp(1.05,.40,pick)*lerp(.10,1,low)}
   let far=0;STEPS.forEach((_,n)=>far=lerp(far,n,E.io(part(t,TK(n)-.38,TK(n)))));const done=t<TK(9)?t<TK(0)-.4?Z0+30-26*part(t,67.6,68.6):zS(far)+lerp(4,0,part(t,TK(0)-.4,TK(0))):lerp(ZL,ZH+.6,E.sine(part(t,73.55,75.3)));
   const soft=(a,f)=>{g.enable(g.BLEND);g.blendFunc(g.ONE,a?g.ONE:g.ONE_MINUS_SRC_ALPHA);g.depthMask(false);f();g.depthMask(true);g.disable(g.BLEND)};
   const plank=side=>{const u=use(PLANK,0);g.uniform1f(u.side,side);g.uniform1f(u.solo,t<65.3?1:0);g.uniform4fv(u.tw,tw);g.uniform2f(u.zz,eye[2]+(t<67.6?y*.75+3:3),eye[2]-60);g.uniform1f(u.fogk,fogk);
    if(side){g.uniform4fv(u.L,La);g.uniform1f(u.done,done)}else{const r=new Float32Array(33),sl=slide(t);for(let i=0;i<33;i++){const q=i-16;r[i]=q===0?470/412+scroll(t)/PT+sl*.9:(q*3.7+40)%11+(q%2?-1:1)*sl*(1+.16*Math.sin(q*2.3))+(q%2?14:0)}g.uniform1fv(u.run,r);tex(PLANK,'all',1,g.TEXTURE_2D,ALL);tex(PLANK,'pg',0,g.TEXTURE_2D_ARRAY,PG.t)}
    g.bindVertexArray(strip.v);g.drawArraysInstanced(g.TRIANGLE_STRIP,0,strip.n,33)};
   const still=1-E.in(part(t,73.5,74.0));const dots=mr=>still>0&&soft(0,()=>{const u=use(DOTS,mr);g.uniform4fv(u.tw,tw);g.uniform4fv(u.L,La);g.uniform4f(u.st,Z0+2*D,D,.115*still,.16);g.uniform1f(u.fogk,fogk*.8);g.bindVertexArray(quad.v);g.drawArraysInstanced(g.TRIANGLE_STRIP,0,4,33*NS)});
   const signs=mr=>soft(0,()=>{const u=use(SIGN,mr);g.bindVertexArray(quad.v);const one=(x,yy,z,ax,ay,w,h,S,mm,dim,al)=>{g.uniform1f(u.al,al);g.uniform4f(u.b,x,yy,z,0);g.uniform4f(u.c,ax,ay,w,h);g.uniform1f(u.m,mm);g.uniform1f(u.dim,dim);tex(SIGN,'B',1,g.TEXTURE_2D,S[1].t);tex(SIGN,'A',0,g.TEXTURE_2D,S[0].t);g.drawArrays(g.TRIANGLE_STRIP,0,4)};
    for(let n=STEPS.length-1;n>=0;n--){const z=zS(n),dz=eye[2]-z,a=TK(n),b=TW+.7+(ZT-z)/WV*.8,pop=E.back(part(t,b,b+.5));if(dz<1.56||pop<=.01)continue;const w=part(t,a-.03,a+.10),j=Math.max(0,1-Math.abs(t-a-.11)/.16),f=t<a-.03?0:Math.exp(-Math.max(0,t-a)*7),q=Math.exp(-Math.max(0,dz-4.4)*.16),nr=cl((dz-1.55)/1.3);
     one(0,.245,z,.5,.5,.44*pop*(1+.26*j),.44*pop*(1+.26*j),DC[n],w,q*(1+1.1*f),nr);one(.36,.02,z,0,0,1500/333*pop,176/333*pop,SG[n],w,q*(1+.6*f),cl((dz-2.6)/.8)*cl((9.4-dz)/2.2))}});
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
   if(t<69.2)plank(0);if(t<TW)return;const all=t>67.2&&t<76;
   if(m){books(1);dots(1);if(all)signs(1)}soft(1,()=>{plank(1);rings()});books(0);dots(0);if(all)signs(0)}}})();

/* ═══ after the ribbon: everything below is written in the film's own seconds ═══ */
((tick,scene,inn,out,tl,clip,small)=>{
const D1=DUR+1;
// ── the picture in depth: which one, at which second
const FVN={},UP=new Map();const up=async(i,l,u)=>{const k=i+'.'+l;if(FVN[k]===u)return 0;FVN[k]=u;let im=UP.get(u);if(!im){im=await(u[0]==='h'?frame(...u.split('#')):GL.img(u));if(u[0]!=='h'){UP.set(u,im);if(UP.size>12)UP.delete(UP.keys().next().value)}}GL.put(GL.FV[i],l,im);return 1};
const LAST=()=>{const[i,id,f]=HERO.faces(36.9).find(a=>a[0]===2);return id+'#'+f};
window.GLS=async(t,k,n,M,shut)=>{
 const on=t>=31&&t<79||t>=66.35+MORE&&t<DOM.FT+1.2;GL.cv.style.display=on?'block':'none';if(!on)return;
 if(t<45.1){for(const[i,id,f]of HERO.faces(t-2))if(await up(i,0,id+'#'+f))GL.mips(GL.FV[i]);return GL.frame(t,k,n,M,shut,ts=>HERO.draw(ts-2))}
 if(t<47.38)return GL.frame(t,k,n,1,shut,ts=>SKY.draw(ts-2));
 if(t<53.52||t>=58.9&&t<62.9){let w=0;for(const[l,u]of ASK.faces(t))w+=await up(5,l,u);if(w)GL.mips(GL.FV[5]);return GL.frame(t,k,n,M,shut,ASK.draw)}
 if(t<60)return GL.frame(t,k,n,M,shut,ts=>SKY.draw(ts-2));
 if(t<79)return GL.frame(t,k,n,M,shut,REST.draw);
 let w=await up(5,0,LAST());w+=await up(5,1,'a/icon.jpg');if(w)GL.mips(GL.FV[5]);GL.frame(t,k,n,M,shut,drawDom)};

/* ═══ one finger, for every tap ═══ */
const s9=scene(31,62.95,'none'),FINGER=(s,A,B,TAPS)=>{const f=el(s,'','position:absolute;left:-62px;top:-62px;width:124px;height:124px;border-radius:50%;background:rgba(255,255,255,.36);box-shadow:0 0 0 4px rgba(255,255,255,.95),0 10px 40px rgba(0,0,0,.45)');
 tick(A,B,t=>{const q=TAPS.findLast(a=>t>=a[2]);if(!q||t>q[5]+.18){show(f,0);return}const e=E.io(part(t,q[2],q[3])),a=q[0](t),b=q[1](t),l=q[6];
  tr(f,`translate(${lerp(a[0],b[0],e)}px,${lerp(a[1],b[1],e)}px) scale(${1-.26*Math.sin(Math.PI*part(t,q[4]-.09,q[4]+.13))})`);show(f,(l?1:part(t,q[2],q[2]+.15))*(1-part(t,q[5],q[5]+.18)))})};
{const card=(x,y)=>t=>GL.spot(ASK.at(x,y),ASK.view(t)),first=t=>GL.spot([.64+.03,.30,0],HERO.view(t-2)),still=(x,y)=>()=>[x,y];
 // from, to, leaves the screen's edge at, is there at, taps at, goes at, was already there
 FINGER(s9,31,62.95,[[still(1500,1240),first,32.25,32.80,32.93,33.12],[still(1560,1200),still(1090,962),46.30,46.86,47.0,47.02],[still(1500,1260),card(212,369),48.85,49.40,49.5,99],[card(212,369),card(312,475),50.85,51.40,51.5,51.95,1]])}

/* ═══ the Sun: a button. then the answer everybody gives, and the wait ═══ */
{const b=el(s9,'Make the Sun vanish',`left:640px;top:902px;width:640px;height:118px;background:#fff;color:#2B5CFF;font:700 46px Figtree;letter-spacing:-.01em`,'pill');
 tick(45.1,47.2,t=>{const a=E.back(part(t,45.95,46.4));tr(b,`scale(${Math.max(0,a)*(1-.07*Math.sin(Math.PI*part(t,46.88,47.12)))})`);show(b,t>45.95&&t<47?1:0)});
 // it stands beside the answer, and goes where the card goes
 const ob=el(s9,'','position:absolute;left:0;top:0'),o=H(ob,'Obviously.',0,0,110);inn(o,49.72,{s:.05,d:.5});out(o,50.78);
 tick(49.6,51.4,t=>{const c=GL.spot(ASK.at(366,369),ASK.view(t));tr(ob,`translate(${c[0]+66}px,${c[1]-56}px)`)});
 // the count: what is left of the light, and how long it has been
 const c=el(s9,'','left:0;width:1920px;text-align:center;font-variant-numeric:tabular-nums;color:#fff;white-space:nowrap','h');
 tick(31,62.95,t=>{const u=part(t,53.2,57),s=Math.min(500,Math.floor(500*u+1e-6)),z=lerp(34,138,E.sine(part(t,53.5,56)));c.innerHTML=`${Math.floor(s/60)}<span style="font-size:.52em;margin:0 .32em 0 .10em">min</span>${String(s%60).padStart(2,'0')}<span style="font-size:.52em;margin-left:.10em">s</span>`;c.style.fontSize=z+'px';c.style.top=(548-z*.62)+'px';show(c,part(t,54.0,54.4)*(t<57?1:0))});
 const e1=H(s9,'Eight minutes|circling nothing.',120,372,142);inn(e1,57.12,{s:.08,d:.55});out(e1,58.42);
 // the other side of the card says it as the app does
 const v1=H(s9,'90% sure.',110,372,142),v2=H(s9,'100% wrong.',110,526,142);inn(v1,59.12,{s:.08,d:.5});inn(v2,59.98,{s:.08,d:.5});out(v1,60.64);out(v2,60.64);
 const v3=H(s9,'That’s why|it sticks.',110,392,150);inn(v3,61.05,{s:.1,d:.55});tl.to(v3,{y:-1250,duration:.33,ease:'power3.in'},62.60)}

/* ═══ the rest of the app. the first scene again: the same phone, the same words' places, another thing in it ═══ */
{const s=scene(62.86,80.9,'none'),out2=(e,a)=>tl.to(e,{opacity:0,duration:.16},a);
 // the phone. what it shows is the picture in depth itself, cut to its glass; then the glass opens over everything
 const bz=el(s,'<svg width="1920" height="1080"><rect class="b" fill="none" stroke="#2c2c2e"/><rect class="i" x="897" y="84" width="126" height="36" rx="18" fill="#000"/></svg>','position:absolute;inset:0'),b=bz.querySelector('.b'),isl=bz.querySelector('.i');
 const foot=el(s,'<div style="position:absolute;left:0;right:0;bottom:0;height:120px;background:linear-gradient(180deg,rgba(0,0,0,0),rgba(0,0,0,.92) 62%)"></div><img src="a/pg/tabs.png" style="position:absolute;left:17px;bottom:12px;width:378px;border-radius:26px">','position:absolute;left:754px;top:70px;width:412px;height:940px;border-radius:58px;overflow:hidden');
 tick(62.86,79.05,t=>{const p=REST.phone(t),o=p.o,x=lerp(744,-260,o),y=lerp(60,-260,o),w=1920-2*x,h=1080-2*y,r=lerp(66,150,o),q=GL.cv.style;
  const cut=t>=62.9&&o<1;q.clipPath=cut?`inset(${Math.max(0,y+10)}px ${Math.max(0,x+10)}px ${Math.max(0,y+10)}px ${Math.max(0,x+10)}px round ${r-8}px)`:'none';q.transform=cut?`translateY(${p.y}px)`:'none';
  show(bz,o<1&&t<66?1:0);for(const[k,v]of Object.entries({x:x+4,y:y+4,width:w-8,height:h-8,rx:r,'stroke-width':lerp(8,3,o)}))b.setAttribute(k,v);show(b,1-part(t,65.2,65.6));show(isl,1-part(t,64.93,65.05));tr(bz,`translateY(${p.y}px)`);show(foot,1-part(t,64.93,65.08));tr(foot,`translateY(${p.y}px)`)});
 const l=H(s,'Scroll this',178,470,112),r=H(s,'instead.',1235,470,112);inn(l,63.20,{s:.09});inn(r,63.50,{s:.09});out2([l,r],64.94);
 // the paths
 const w1=H(s,'Pick a path.',null,150,170);inn(w1,67.62,{s:.09,d:.6});out2(w1,68.82);
 const nm=el(s,`<svg viewBox="0 0 22 22" width="46" height="46" style="position:static;overflow:visible"><path d="M16.4 9.600A6.800 6.800 0 1 1 2.800 9.600a6.800 6.800 0 0 1 13.600 0zM14.600 14.600L19.600 19.600" fill="none" stroke="${ROADS[16][1]}" stroke-width="2.100"/></svg><span>${ROADS[16][0]}</span>`,'position:absolute;left:0;width:1920px;top:96px;display:flex;justify-content:center;align-items:center;gap:18px;font:600 46px Figtree;letter-spacing:-.01em;color:#F2F1EC');
 tl.fromTo(nm,{y:26,opacity:0},{y:0,opacity:1,duration:.5,ease:'snap'},68.95);out2(nm,73.86);
 let n0=0;CHAPTERS.forEach(([c,st],k)=>{const a=69+.5*n0,z=k<2?a+.5*st.length:74.0;n0+=st.length;const e=H(s,c+'.',null,176,142);inn(e,a-.02,{s:.05,d:.45,y:50});out2(e,z-.14)});
 // the books
 const w2=H(s,'Big books.',null,96,152);inn(w2,74.0,{s:.10,d:.5});out2(w2,75.26);
 const pl=[['read','#f2f1ec',1002],['listen','#1b1b1a',786]].map(([i,c,w],k)=>el(s,`<img src="a/pg/${i}.png" style="height:92px;display:block">`,`left:${k?1000:396}px;top:930px;width:${k?524:568}px;height:92px;background:${c}`,'pill'));
 tick(75.6,77.4,t=>pl.forEach((e,k)=>{const a=75.86+.12*k,u=E.back(part(t,a,a+.42)),d=k?0:.07*Math.sin(Math.PI*part(t,76.86,77.10));tr(e,`translateY(${(1-u)*60}px) scale(${1-d})`);show(e,part(t,a,a+.12)*(1-part(t,77.02,77.18)))}));
 FINGER(s,75.6,77.4,[[()=>[1180,1240],()=>[760,985],76.24,76.78,76.96,77.06]]);
 // the clock of the first scene, from the same minute
 const ck=el(s,'9:04','left:0;width:1920px;text-align:center;top:48px;font-size:196px;font-variant-numeric:tabular-nums;color:#fff','h');
 tick(76,79.2,t=>{const m=Math.round(15*part(t,REST.TO+.16,REST.TC+.04)),e=E.out(part(t,77.05,77.6));ck.textContent=`9:${String(4+m).padStart(2,'0')}`;show(ck,part(t,77.05,77.25)*(1-part(t,79,79.12)));tr(ck,`translateY(${(1-e)*-40}px)`)});
 const w3=H(s,'Fifteen minutes *went* *by.*',null,455,150,'color:#fff');inn(w3,79.0,{s:.08,d:.5});tl.to(w3,{opacity:0,duration:.22},80.66)}

/* ═══ the same question as at the beginning. this time there is something to write ═══ */
const s10=scene(62.9+MORE,67.02+MORE,'none');
{const n=H(s10,'Name one thing|you learned.',null,230,150);inn(n,62.98+MORE,{s:.1});tl.to(n,{opacity:0,duration:.4},66.2+MORE);
 const say=TX.answer,R=rnd(4),at=[];let q=64.0+MORE;for(const ch of say){at.push(q);q+=(.034+.040*R())*(ch===' '?1.7:1)}window.TYPED=at;
 keyed(s10,say,at,63.45+MORE,66.4+MORE,62.9+MORE,67.02+MORE,tick)}

/* ═══ behind the last card there is the letter, and the name ═══ */
const S0=75.6+MORE,s11=scene(S0,D1,'none');
FINGER(s11,S0,77+MORE,[[()=>[1500,1240],t=>{camDom(t);return GL.spot([DOM.END[0]+.05,.30,DOM.END[1]],GL.V)},75.78+MORE,76.22+MORE,76.33+MORE,76.44+MORE]]);
{const m=el(s11,'<i style="position:absolute;inset:0;border-radius:23%;background:linear-gradient(180deg,#2b2b2e,#151517 62%);box-shadow:inset 0 3px 1px -1px rgba(255,255,255,.30),inset 0 0 0 2px rgba(255,255,255,.10)"></i><img src="a/mark-a.png" style="position:absolute;left:50%;top:50%;height:64.6%;transform:translate(-50%,-50%)">','position:absolute;left:627px;top:207px;width:666px;height:666px');
 tick(S0,D1,t=>{const a=DOM.FT+DOM.FD+.02,e=E.io(part(t,77.58+MORE,78.42+MORE)),c=camDom(Math.min(t,a+.2))&&GL.spot([DOM.END[0],.5,DOM.END[1]],GL.V),z=DOM.ICON*c[2]/666;show(m,part(t,a,a+.1));tr(m,`translate(${(c[0]-960)*(1-e)}px,${lerp(c[1]-540,-250,e)}px) scale(${lerp(z,.45,e)})`)});
 const n=H(s11,'Astute',null,475,190,'line-height:1.2');inn(n,78.05+MORE);const l=H(s11,'Don’t just be sure. Be astute.',null,712,60,'color:#e6e2d8');inn(l,79.0+MORE,{s:.06});
 ['app-store','google-play'].forEach((b,i)=>{const d=el(s11,`<svg width="100%" height="100%" style="position:static;display:block"><use href="#badge-${b}"/></svg>`,`position:absolute;left:${[624,978][i]}px;top:868px;width:318px;height:94px`);tl.fromTo(d,{y:50,opacity:0},{y:0,opacity:1,duration:.7,ease:'snap'},80+MORE+i*.12)});
 const z=el(s11,'','position:absolute;inset:0;background:#000;z-index:99');tick(S0,D1,t=>show(z,part(t,DUR-.8,DUR-.1)))}
})(...moved(4.5));

/* ═══ grain, and the clock ═══ */
{const c=document.createElement('canvas');c.id='grain';c.width=1200;c.height=750;const g=c.getContext('2d'),d=g.createImageData(1200,750),r=rnd(1);for(let i=0;i<d.data.length;i+=4){const v=r()*255;d.data[i]=d.data[i+1]=d.data[i+2]=v;d.data[i+3]=255}g.putImageData(d,0,0);film.appendChild(c)}
window.DUR=DUR;
const WARP=[[0,0],[15.5,15.5],[19.5,21.5],[26.5,29.5],[31,35.5],[999,1003.5]];window.seek=async(t0,k=0,n=1,M=6,shut=1/60)=>{const t=keys(...WARP)(Math.min(t0,DUR-.001)),wait=[];tl.seek(t,false);wait.push(GLS(Math.min(t0,DUR-.001),k,n,M,shut));for(const [d,a,b] of scenes)d.style.display=t>=a&&t<b?'block':'none';for(const q of ticks){const [a,b,f]=q,w=t<a?-1:t<b?0:1;if(w&&q.at===w)continue;q.at=w;const r=f(w<0?a:w?b-1e-4:t);if(r)wait.push(r)}
  const fr=Math.floor(t0*30+.001);document.getElementById('grain').style.transform=`translate(${(fr*97)%200-100}px,${(fr*61)%200-100}px)`;
  await Promise.all(wait);await Promise.all(clips.map(async c=>{if(t<c.a||t>=c.b)return;const n=Math.round(c.map(t));if(c.last===n)return;c.g.imageSmoothingQuality='high';c.g.drawImage(await frame(c.src?c.src(t):c.id,n),0,0,c.w,c.h);c.last=n}))};
window.ready=(async()=>{await Promise.all([document.fonts.load('600 40px Fraunces'),document.fonts.load('600 40px Figtree'),document.fonts.load('800 40px Figtree'),...[...document.images].map(i=>i.decode().catch(()=>{}))]);
 const n2=i=>String(i).padStart(2,'0'),load=async(A,n,u)=>{for(let i=0;i<n;i+=10)await Promise.all([...Array(Math.min(10,n-i))].map(async(_,j)=>GL.put(A,i+j,await GL.img(u(i+j)))));GL.mips(A)};
 await load(GL.FB,40,i=>`a/near/${n2(i)}.jpg`);await HERO.load();await SKY.load();await REST.load();DOM=makeDOM();
 window.TIMES={cat:CATK,typed:TYPED,run:DOM.T,turn:DOM.FT}})();
