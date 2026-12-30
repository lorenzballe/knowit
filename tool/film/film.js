gsap.registerPlugin(CustomEase,DrawSVGPlugin,MotionPathPlugin);
CustomEase.create('snap','M0,0 C0.16,1 0.3,1 1,1');CustomEase.create('glide','M0,0 C0.2,0 0,1 1,1');
const DUR=108,film=document.getElementById('film'),tl=gsap.timeline({paused:true});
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
  const e=1-part(t,to,to+.22);show(d,t>=from&&t<to+.22?e:0);tr(c,`translate(${960-w(say)/2+w(say.slice(0,n))+5}px,683px)`);show(c,t>=from&&t<to-.05&&!(hold&&Math.floor((t-last-.32)*2.4)%2===0)?1:0)})}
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
{const a=H(s2,'Name one thing|you learned.',null,230,150);inn(a,8.1,{s:.1});tl.to(a,{opacity:0,y:-30,duration:.3,ease:'power2.in'},12.35);
 // the one thing that comes to mind, typed on a keyboard: white, straight. it is not even sure of that
 {const say='There was a... cat?',at=[],R=rnd(12);let q=9.30;[...say].forEach((ch,i)=>{if(i<11){at.push(q);q+=(.040+.040*R())*(ch===' '?1.5:1)}});at.push(10.10,10.30,10.50,10.95,11.02,11.14,11.24,11.64);window.CATK=at;keyed(s2,say,at,9.0,12.35,8,15.5)}
 const b=typed(s2,'So we built an app|that makes you *think.*',null,390,150,12.75,14.35,15.5);tick(8,15.5,t=>show(b,t<12.7?0:1-part(t,15.28,15.48)))}
const LEN={"economics-4":0,"sport-ancient-2":169,"nature-lemmings":123,"science-cat":127,"maths-stack-the-books":214,"language-boa":127,"technology-rotor-sail":154,"space-krikalev":127,"philosophy-erase-the-dream":288,"cinema-notorious":199,"psychology-rope":127,"music-piano-1":339,"weird_facts-air-holds-you-up":189,"art-daguerre":247,"pop_culture-spaghetti":124,"human_body-knuckles":121,"medicine-headline-18-percent":208,"food-cut-the-farmland":183,"history-caesar-cipher-wheel":213,"life-tail-end":127};
const mapOf=(x,a)=>t=>Math.min(LEN[x[0]],keys(...x[1])(t-a));
// one card a subject, in the order of the colour wheel
const TW=[["economics-4",[[0,0]]],["sport-ancient-2",[[0,84],[1.4,132]]],["nature-lemmings",[[0,6],[0.45,10],[1.25,34],[1.6,44]]],["science-cat",[[0,8],[0.35,12],[1.2,38]]],["maths-stack-the-books",[[0,66],[1.4,118]]],["language-boa",[[0,8],[0.35,12],[1.2,38]]],["technology-rotor-sail",[[0,60],[1.4,112]]],["space-krikalev",[[0,8],[0.35,11],[1.25,38]]],["philosophy-erase-the-dream",[[0,57],[1.4,112]]],["cinema-notorious",[[0,4],[1.4,42]]],["psychology-rope",[[0,8],[0.3,11],[1.25,40]]],["music-piano-1",[[0,76],[1.4,300]]],["weird_facts-air-holds-you-up",[[0,66],[1.4,150]]],["art-daguerre",[[0,8],[1.35,84]]],["pop_culture-spaghetti",[[0,6],[1.4,38]]],["human_body-knuckles",[[0,6],[1.4,50]]],["medicine-headline-18-percent",[[0,50],[0.8,64],[1.4,82]]],["food-cut-the-farmland",[[0,46],[1.4,92]]],["history-caesar-cipher-wheel",[[0,66],[1.4,126]]],["life-tail-end",[[0,7],[0.3,11],[1.3,40]]]];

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
/* ═══ 8 · the ribbon doubles, and the words stand between the two. then the two part, and one card is left ═══ */
const s8=scene(46,52);
{const O=el(s8,'','position:absolute;inset:0;overflow:hidden;z-index:1'),g=el(O,'','position:absolute;left:960px;top:540px;width:0;height:0');
 const W=196,HH=325,AN=6.1,R=2000,row=[[],[]],ONE=33;
 const DB=[["w00",null],["w01",null],["w02",null],["w03",null],["w04",null],["w05",null],["w06",null],["w07",null],["w08",null],["w09",null],["w10",null],["w11",null],["w12",null],["w13",null],["w14",null],["w15",null],["w16",null],["w17",null],["w18",null],["w19",null],["w20",null],["w21",null],["w22",null],["w23",null],["w24",null],["w25",null],["w26",null],["w27",null],["w28",null],["w29","#00E093"],["w30",null],["w31",null],["w32",null],["w33",null],["w34",null],["w35",null],["w36",null],["w37",null],["w38",null],["w39",null],["w40",null],["w41",null],["w42",null],["w43",null],["w44",null],["w45",null],["w46",null],["w47",null],["w48",null],["w49",null],["w50",null],["w51",null],["w52",null],["w53",null],["w54",null],["w55",null],["w56",null],["w57",null],["w58",null],["w59",null],["w60",null],["w61",null],["w62",null],["w63",null],["w64",null],["w65",null],["w66",null],["w67",null],["w68",null],["w69",null],["w70",null],["w71",null],["w72",null],["w73",null],["w74",null],["w75",null],["w76",null],["w77",null],["w78",null],["w79",null]];DB.forEach(([f,c],i)=>row[i%2].push(el(g,`<img src="a/x/${f}.jpg" style="display:block;width:${W}px;height:${HH}px">${c?`<u style="position:absolute;inset:0;border:5px solid ${c};border-radius:22px"></u>`:''}`,`position:absolute;left:${-W/2}px;top:${-HH/2}px;border-radius:22px;overflow:hidden;backface-visibility:hidden`)));
 // the card that stays, drawn four times as big, and on it the pale disc that is all that will be left
 const M=el(g,`<img src="a/q/maths-dots.jpg" style="display:block;width:${W*4}px;height:${HH*4}px;border-radius:88px"><i style="position:absolute;left:10%;top:${(332.5/606-.4*366/606)*100}%;width:80%;height:${.8*366/606*100}%;border-radius:50%;background:#FFF6C9"></i><i style="position:absolute;left:${(183+146.4*Math.cos(.13788)-7.5)/366*100}%;top:${(332.5-146.4*Math.sin(.13788)-7.5)/606*100}%;width:${15/366*100}%;height:${15/606*100}%;border-radius:50%;background:#10100c"></i>`,`position:absolute;left:${-W*2}px;top:${-HH*2}px;width:${W*4}px;height:${HH*4}px;z-index:9`),im=M.querySelector('img');
 const T=f=>46+(f-26.5)/.75;
 tick(46,52,t=>{const e=E.out(part(t,46,46.9)),u=t-46,go=E.in(part(t,T(29.62),T(30.22))),lo=25-u*2.1-(1-e)*6,hi=9+u*2.1+(1-e)*6,out=t>=T(29.62);DB.forEach((_,n)=>{const k=n%2,d=row[k][n>>1],s=k?1:-1,q=(n>>1)-(k?lo:hi);
   if(Math.abs(q)>8.8||go>=1||out&&n===ONE){d.style.display='none';return}d.style.display='block';show(d,1-part(go,.45,1));
   tr(d,`perspective(2000px) translateY(${s*(352+(1-e)*420+go*560)}px) translateZ(${R}px) rotateY(${-q*AN}deg) translateZ(${-R}px)`)});
  M.style.display=out?'block':'none';if(!out)return;const v=E.io(part(t,T(29.62),T(30.36))),d=E.io(part(t,T(30.44),T(30.985))),q=((ONE>>1)-lo)*(1-v);
  tr(M,`perspective(2000px) translate(${lerp(0,-400,d)}px,${lerp(lerp(352,0,v),-116.6,d)}px) translateZ(${R}px) rotateY(${-q*AN}deg) translateZ(${-R}px) rotateY(${-16*Math.sin(Math.PI*v)}deg) scale(${lerp(lerp(1,2.862,v),4.848,d)/4})`);show(im,1-E.sine(part(t,T(30.66),T(30.94))))});
 const a=H(s8,'Twenty subjects.|*One* sharp mind.',null,398,136);inn(a,46.75,{s:.12});tl.to(ws(a),{opacity:0,y:-26,duration:.24,ease:'power2.in',stagger:.02},T(29.56))}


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
/* ═══ the disc: one pale circle. it is cut by its own dots, its pieces are counted, and then it is a road sign ═══ */
const smooth=(...k)=>{// a curve through the points, with no corner in it
 const x=k.map(p=>p[0]),y=k.map(p=>p[1]),n=k.length,d=[],m=[];for(let i=0;i<n-1;i++)d.push((y[i+1]-y[i])/(x[i+1]-x[i]));m.push(d[0]);for(let i=1;i<n-1;i++)m.push(d[i-1]*d[i]<=0?0:2*d[i-1]*d[i]/(d[i-1]+d[i]));m.push(d[n-2]);
 return t=>{if(t<=x[0])return y[0];if(t>=x[n-1])return y[n-1];let i=0;while(t>x[i+1])i++;const h=x[i+1]-x[i],s=(t-x[i])/h,s2=s*s,s3=s2*s;return y[i]*(2*s3-3*s2+1)+m[i]*h*(s3-2*s2+s)+y[i+1]*(3*s2-2*s3)+m[i+1]*h*(s3-s2)}};
// the same, but it starts and stops at rest
const bend=(...k)=>smooth([k[0][0]-1,k[0][1]],...k,[k[k.length-1][0]+1,k[k.length-1][1]]);
const DISC=(()=>{const {g,V,prog,CAM,LIGHT,buf,sheet}=GL,TH=.17,GAP=.0085,BEV=.011;
 const DOT=[7.9,67.8,120.2,187.9,240.2,312.3].map(a=>[Math.cos(a*Math.PI/180),Math.sin(a*Math.PI/180)]);
 // a piece is a ring of corners [x, y, what the edge that leaves it is: 0 the rim, 1-5 the cut made by that dot]
 const cut=(P,a,b,k)=>{const nx=a[1]-b[1],ny=b[0]-a[0],l=Math.hypot(nx,ny),e=1e-7,o=[];for(const q of P){const d=q.map(p=>((p[0]-a[0])*nx+(p[1]-a[1])*ny)/l);if(!(d.some(x=>x>e)&&d.some(x=>x<-e))){o.push(q);continue}
  for(const s of[1,-1]){const A=[];q.forEach((p,i)=>{const n=q[(i+1)%q.length],x=s*d[i],y=s*d[(i+1)%q.length],m=()=>{const u=x/(x-y);return[p[0]+(n[0]-p[0])*u,p[1]+(n[1]-p[1])*u]};
    if(x>e){A.push(p);if(y<-e)A.push([...m(),k])}else if(x>=-e)A.push([p[0],p[1],y<-e?k:p[2]]);else if(y>e)A.push([...m(),p[2]])});o.push(A)}}return o};
 const N=240,rim=[...Array(N)].map((_,i)=>[Math.cos(i/N*2*Math.PI),Math.sin(i/N*2*Math.PI),0]);DOT.forEach(d=>{let b=9,k=0;rim.forEach((p,i)=>{const q=Math.hypot(p[0]-d[0],p[1]-d[1]);if(q<b){b=q;k=i}});rim[k]=[...d,0]});
 let PC=[rim];const COUNT=[1],STAGE=[PC];for(let j=1;j<6;j++){for(let i=0;i<j;i++)PC=cut(PC,DOT[j],DOT[i],j);COUNT.push(PC.length);STAGE.push(PC)}
 if(COUNT.join()!=='1,2,4,8,16,31')throw new Error('the pieces are '+COUNT);
 const mid=q=>{let A=0,x=0,y=0;q.forEach((p,i)=>{const n=q[(i+1)%q.length],c=p[0]*n[1]-n[0]*p[1];A+=c;x+=(p[0]+n[0])*c;y+=(p[1]+n[1])*c});return[x/3/A,y/3/A]},cen=PC.map(mid);
 // part[k][i]: the middle of the piece that number i still belonged to when there were k+1 dots
 const holds=(q,c)=>q.every((p,i)=>{const n=q[(i+1)%q.length];return(n[0]-p[0])*(c[1]-p[1])-(n[1]-p[1])*(c[0]-p[0])>-1e-6}),part=STAGE.map(S=>cen.map(c=>mid(S.find(q=>holds(q,c)))));
 // the order they are counted in: round the edge first, then ring after ring, the small ones of the middle last
 const ring=c=>{const r=Math.hypot(...c);return r>.86?0:r>.62?1:r>.42?2:r>.24?3:4},ord=cen.map((c,i)=>i).sort((a,b)=>ring(cen[a])-ring(cen[b])||((Math.atan2(cen[a][0],cen[a][1])+6.2832)%6.2832-(Math.atan2(cen[b][0],cen[b][1])+6.2832)%6.2832)),rank=[];ord.forEach((p,k)=>rank[p]=k);
 // ── the mesh: every corner knows how it moves when either of its two edges draws back
 const v=[];let nv=0;const put=(p,lev,z,id,mat,n)=>{v.push(p[0],p[1],...p.ab,p.g[0],p.g[1],lev,z,id,mat,...n);nv++};
 PC.forEach((q,id)=>{const n=q.length,nrm=q.map((p,i)=>{const w=q[(i+1)%n],x=w[0]-p[0],y=w[1]-p[1],l=Math.hypot(x,y);return[-y/l,x/l]});
  const C=q.map((p,i)=>{const h=(i+n-1)%n,n1=nrm[h],n2=nrm[i],g1=q[h][2],g2=p[2];let a,b;if(g1===g2){const s=1+n1[0]*n2[0]+n1[1]*n2[1];a=[(n1[0]+n2[0])/s,(n1[1]+n2[1])/s];b=[0,0]}else{const D=n1[0]*n2[1]-n1[1]*n2[0];a=[n2[1]/D,-n2[0]/D];b=[-n1[1]/D,n1[0]/D];for(const w of[a,b]){const l=Math.hypot(...w);if(l>7){w[0]*=7/l;w[1]*=7/l}}}const c=[p[0],p[1]];c.ab=[...a,...b];c.g=[g1,g2];return c});
  for(let i=1;i<n-1;i++){for(const k of[0,i,i+1])put(C[k],1,1,id,0,[0,0,1]);for(const k of[0,i+1,i])put(C[k],1,-1,id,3,[0,0,-1])}
  for(let i=0;i<n;i++){const j=(i+1)%n,t=q[i][2],m=t?2:1,o=k=>t?[-nrm[i][0],-nrm[i][1]]:[C[k][0],C[k][1]],B=(k,z)=>{const w=o(k),l=Math.hypot(w[0],w[1])*1.4142;return[w[0]/l,w[1]/l,z*.7071]};
   const quad=(a,b,c,d)=>{for(const x of[a,b,c,a,c,d])put(...x)};
   quad([C[i],0,1,id,m,B(i,1)],[C[j],0,1,id,m,B(j,1)],[C[j],1,1,id,m,B(j,1)],[C[i],1,1,id,m,B(i,1)]);
   quad([C[i],0,-1,id,m,[...o(i),0]],[C[j],0,-1,id,m,[...o(j),0]],[C[j],0,1,id,m,[...o(j),0]],[C[i],0,1,id,m,[...o(i),0]]);
   quad([C[i],0,-1,id,m,B(i,-1)],[C[j],0,-1,id,m,B(j,-1)],[C[j],1,-1,id,m,B(j,-1)],[C[i],1,-1,id,m,B(i,-1)])}});
 const va=g.createVertexArray();g.bindVertexArray(va);buf(new Float32Array(v));[[4,0],[4,16],[4,32],[3,48]].forEach(([n,o],i)=>{g.enableVertexAttribArray(i);g.vertexAttribPointer(i,n,g.FLOAT,false,60,o)});g.bindVertexArray(null);
 const P=prog(`layout(location=0)in vec4 i0;layout(location=1)in vec4 i1;layout(location=2)in vec4 i2;layout(location=3)in vec3 i3;${CAM}
uniform float op[6];uniform vec4 pc[31],pt[31];uniform vec4 dp,dr;uniform vec3 dx,dy,dn;uniform vec2 rj;out vec3 vP,vN;out vec2 vU;flat out float vM,vL,vE;
void main(){int id=int(i2.z+.5),a=int(i1.z+.5),b=int(i1.w+.5);float ka=a==0?1.:op[a],kb=b==0?1.:op[b];
 vec2 q=i0.xy+i0.zw*((a==0?0.:ka*dr.y)+i2.x*dr.z*ka)+i1.xy*((b==0?0.:kb*dr.y)+i2.x*dr.z*kb);vec4 c=pc[id],t=pt[id];
 vec3 p=vec3(q+c.xy,i2.y*(dr.x*.5-(1.-i2.x)*dr.z)+c.z+dot(q-t.xy,t.zw)),n=normalize(vec3(i3.xy-t.zw*i3.z,i3.z));
 vP=dp.xyz+dp.w*(dx*p.x+dy*p.y+dn*p.z);vN=dx*n.x+dy*n.y+dn*n.z;vU=q;vM=i2.w;vL=c.w;vE=float(max(a,b));vec3 w=vP;if(mir>.5){w.y=-w.y;w.xz+=rj*vP.y;}gl_Position=look(w);}`,
 `${LIGHT}in vec3 vP,vN;in vec2 vU;flat in float vM,vL,vE;uniform sampler2D nt,sa,sb;uniform vec4 sg;uniform float mir,nk,em,gls;out vec4 o;
void main(){if(vP.y<-.002)discard;vec3 pale=vec3(1.,.912,.60),b,e=vec3(0.);float G=gls;
 if(vM<.5||vM>2.5){bool bk=vM>2.5;vec2 u=vU;if(bk)u.x=-u.x;vec2 w=vec2(u.x*.5+.5,.5-u.y*.5);b=pale*vL;float k=texture(nt,w).a*nk*smoothstep(.35,.9,vL);b=mix(b,vec3(.006,.006,.005),k);
  if(sg.x>0.){float s=bk?texture(sb,w).a:texture(sa,w).a;b=mix(b,vec3(.005),s*sg.x);float r=length(u),a=atan(u.x,u.y)/6.2831853;a=a<0.?a+1.:a;float rg=smoothstep(.972,.960,r)*smoothstep(.792,.804,r)*sg.y,on=step(1.-(bk?sg.w:sg.z),a);b=mix(b,mix(vec3(.030,.028,.024),vec3(.86,.022,.016),on),rg);}}
 else if(vM<1.5)b=pale*.92*vL;else{b=vec3(.006,.40,.20)*(.55+.6*vL);e=vec3(.012,.60,.32)*em;}
 vec3 c=lit(b,normalize(vN),vP,G)+e;if(mir>.5)c=floorFade(c,vP);o=vec4(c,1.);}`);
 // a glossy bead that always looks at the lens
 const BALL=prog(`layout(location=0)in vec2 aC;${CAM}uniform vec4 b;uniform vec2 rj;out vec2 q;out vec3 vP;void main(){q=aC*2.-1.;vP=b.xyz+(ri*q.x+up*q.y)*b.w;vec3 w=vP;if(mir>.5){w.y=-w.y;w.xz+=rj*vP.y;}gl_Position=look(w);}`,
 `${LIGHT}in vec2 q;in vec3 vP;uniform vec3 ri,up,fw,col;uniform float mir,glw;out vec4 o;void main(){float r=dot(q,q);if(r>1.||vP.y<-.002)discard;vec3 n=ri*q.x+up*q.y-fw*sqrt(1.-r);vec3 c=lit(col,n,vP,1.)+col*glw;if(mir>.5)c=floorFade(c,vP);o=vec4(c,1.);}`);
 // a blade of light from a to b
 const BLADE=prog(`layout(location=0)in vec2 aC;${CAM}uniform vec3 A,B;uniform vec4 k;uniform vec2 rj;out vec2 q;void main(){vec3 p=mix(A,B,mix(k.y,k.z,aC.x)),r=p+(B-A)*.02;float y=p.y;if(mir>.5){p.y=-p.y;r.y=-r.y;p.xz+=rj*y;r.xz+=rj*y;}vec4 h=look(p),h2=look(r);vec2 d=normalize((h2.xy/h2.w-h.xy/h.w)*vec2(960.,540.)+1e-6);q=vec2(aC.x,aC.y*2.-1.);h.xy+=vec2(-d.y,d.x)*q.y*k.x/vec2(960.,540.)*h.w;gl_Position=h;}`,
 `in vec2 q;uniform vec4 k;uniform vec3 col;out vec4 o;void main(){float y=q.y*q.y,e=smoothstep(0.,.03,q.x)*smoothstep(1.,.97,q.x);o=vec4((vec3(1.)*exp(-y*110.)*1.9+col*exp(-y*9.)*.42)*k.w*e,1.);}`);
 const qv=g.createVertexArray();g.bindVertexArray(qv);buf(new Float32Array([0,0,1,0,0,1,1,1]));g.enableVertexAttribArray(0);g.vertexAttribPointer(0,2,g.FLOAT,false,0,0);g.bindVertexArray(null);
 let NT=null,SG=[],NIL=null;const inr=q=>{let b=0;const c=[0,0];q.forEach(p=>{c[0]+=p[0]/q.length;c[1]+=p[1]/q.length});return Math.min(...q.map((p,i)=>{const n=q[(i+1)%q.length],x=n[0]-p[0],y=n[1]-p[1],l=Math.hypot(x,y);return Math.abs((c[0]-p[0])*y-(c[1]-p[1])*x)/l}))};
 const load=()=>{const S=1024,face=f=>sheet(S,S,x=>{x.fillStyle='#000';x.textAlign='center';x.textBaseline='middle';f(x)});
  // every piece carries its number: whoever doubts can stop the film and count
  NT=face(x=>PC.forEach((q,i)=>{const c=cen[i],z=Math.max(17,Math.min(62,inr(q)*S*.5*.98));x.font=`700 ${z}px Figtree`;x.fillText(rank[i]+1,S/2+c[0]*S/2,S/2-c[1]*S/2+z*.04)}));NIL=face(()=>{});
  const big=(s,z,dy=0)=>face(x=>{x.font=`600 ${z}px Fraunces`;x.letterSpacing=`${-.03*z}px`;x.fillText(s,S/2-.015*z,S/2+z*.045+dy)});
  SG=[big('30',500),big('?',560),big('90',500),big('1,000',300),face(x=>{x.font='600 236px Fraunces';x.letterSpacing='-6px';x.fillText('light',S/2,S/2-96);x.fillText('speed',S/2,S/2+122)}),big('30',500)]};
 // o: x y z r, yaw, roll, open[6], light(i), push(i) -> [x,y,z,tx,ty], glow, numbers, sign {a,b,on,ring,ra,rb}
 const axes=o=>{const c=Math.cos(o.yaw||0),s=Math.sin(o.yaw||0),p=o.pitch||0,cp=Math.cos(p),sp=Math.sin(p);return{x:[c,0,-s],y:[s*sp,cp,c*sp],n:[s*cp,-sp,c*cp]}};
 const at=(o,x,y,z=0)=>{const A=axes(o);return[0,1,2].map(i=>[o.x,o.y,o.z][i]+o.r*(A.x[i]*x+A.y[i]*y+A.n[i]*z))};
 const a31=new Float32Array(124),b31=new Float32Array(124);
 const mesh=(m,o)=>{const A=axes(o);g.useProgram(P.p);GL.cam(P,m);g.uniform1fv(P.u.op,o.open);PC.forEach((_,i)=>{const q=o.push(i),c=cen[i];a31.set([q[0],q[1],q[2],o.light(rank[i])],i*4);b31.set([c[0],c[1],q[3]||0,q[4]||0],i*4)});g.uniform4fv(P.u.pc,a31);g.uniform4fv(P.u.pt,b31);
  g.uniform4f(P.u.dp,o.x,o.y,o.z,o.r);g.uniform4f(P.u.dr,TH,GAP,BEV,0);g.uniform3fv(P.u.dx,A.x);g.uniform3fv(P.u.dy,A.y);g.uniform3fv(P.u.dn,A.n);g.uniform1f(P.u.nk,o.numbers||0);g.uniform1f(P.u.em,o.glow||0);g.uniform1f(P.u.gls,o.gloss??.5);
  const s=o.sign;g.uniform4f(P.u.sg,s?s.on:0,s?s.ring:0,s?s.ra:0,s?s.rb:0);[[NT,'nt'],[s?SG[s.a]:NIL,'sa'],[s?SG[s.b]:NIL,'sb']].forEach(([x,n],i)=>{g.activeTexture(g.TEXTURE0+i);g.bindTexture(g.TEXTURE_2D,x.t);g.uniform1i(P.u[n],i)});g.activeTexture(g.TEXTURE0);g.bindVertexArray(va);g.drawArrays(g.TRIANGLES,0,nv)};
 const ball=(m,p,r,col,glw)=>{g.useProgram(BALL.p);GL.cam(BALL,m);g.uniform4f(BALL.u.b,...p,r);g.uniform3fv(BALL.u.col,col);g.uniform1f(BALL.u.glw,glw);g.bindVertexArray(qv);g.drawArrays(g.TRIANGLE_STRIP,0,4)};
 const blade=(m,a,b,px,t0,t1,k,col=[.05,1,.55])=>{g.useProgram(BLADE.p);GL.cam(BLADE,m);g.uniform3fv(BLADE.u.A,a);g.uniform3fv(BLADE.u.B,b);g.uniform4f(BLADE.u.k,px,t0,t1,k*(m?.35:1));g.uniform3fv(BLADE.u.col,col);g.depthMask(false);g.disable(g.DEPTH_TEST);g.enable(g.BLEND);g.blendFunc(g.ONE,g.ONE);g.bindVertexArray(qv);g.drawArrays(g.TRIANGLE_STRIP,0,4);g.disable(g.BLEND);g.enable(g.DEPTH_TEST);g.depthMask(true)};
 return{load,mesh,ball,blade,at,DOT,COUNT,cen,rank,part,TH}})();
/* ═══ a road at night, made only of its lights. how far it has gone is the sum of its speed, so every second is always the same ═══ */
const ROAD=(()=>{const {g,prog,buf}=GL,ZP=120,T0=45,T1=54;
 const R=rnd(31),I=[],add=(x,y,z,k,len,w)=>I.push(x,y,z,k,len,w,R(),0);
 for(const x of[-5.1,-1.7,1.7,5.1])for(let i=0;i<20;i++)add(x,0,i*6,0,2.4,.085);                       // the paint of the lanes
 for(const x of[-8.6,8.6])for(let i=0;i<30;i++)add(x,.6,i*4,1,0,.075);                                 // the small lights along the edge
 for(const x of[-12,12])for(let i=0;i<8;i++)add(x,7.4,i*15,2,0,.24);                                   // the lamps
 for(let i=0;i<1100;i++){const a=R()*6.28318,r=2.6+30*Math.pow(R(),.75);add(Math.cos(a)*r,1.1+Math.sin(a)*r,R()*ZP,3,0,.018+.05*R()*R())} // what is only seen when nothing else can be
 const n=I.length/8,va=g.createVertexArray();g.bindVertexArray(va);buf(new Float32Array([0,-1,1,-1,0,1,1,1]));g.enableVertexAttribArray(0);g.vertexAttribPointer(0,2,g.FLOAT,false,0,0);buf(new Float32Array(I));for(let i=0;i<2;i++){g.enableVertexAttribArray(1+i);g.vertexAttribPointer(1+i,4,g.FLOAT,false,32,i*16);g.vertexAttribDivisor(1+i,1)}g.bindVertexArray(null);
 const P=prog(`layout(location=0)in vec2 a;layout(location=1)in vec4 i0;layout(location=2)in vec4 i1;uniform vec4 s,e;uniform vec3 w;uniform vec2 jt;out vec2 q;flat out vec4 W;flat out vec3 vC;
vec3 turn(vec3 p){float c=cos(s.w),n=sin(s.w);return vec3(p.x*c+p.z*n,p.y,p.z*c-p.x*n);}vec2 px(vec3 p){return vec2(p.x,p.y)/p.z*s.z+vec2(0.,e.z);}
void main(){int k=int(i0.w+.5);float z=mod(i0.z-s.x,${ZP}.)+.4,m=e.w>.5?-1.:1.,on=k==3?w.x:1.;if(e.w>.5&&(k==0||k==3))on=0.;
 vec3 A=turn(vec3(i0.x-e.x,m*i0.y-e.y,z)),B=turn(vec3(i0.x-e.x,m*i0.y-e.y,z+i1.x+s.y*(k==3?2.2:1.)));const float NZ=.45;
 if(on<.003||(A.z<NZ&&B.z<NZ)){gl_Position=vec4(2.,2.,2.,1.);return;}if(A.z<NZ)A=mix(A,B,(NZ-A.z)/(B.z-A.z));if(B.z<NZ)B=mix(B,A,(NZ-B.z)/(A.z-B.z));
 vec2 p=px(A),r=px(B),d=r-p;float l=length(d);d=l>.001?d/l:vec2(1.,0.);float wa=i1.y/A.z*s.z,wb=i1.y/B.z*s.z,fa=min(1.,wa/.8),h=k==2?5.:1.6;wa=max(.8,wa);wb=max(.8,wb);
 float x=mix(-wa*h,l+wb*h,a.x),y=a.y*mix(wa,wb,a.x)*h;q=vec2(x,y);W=vec4(l,wa,wb,k==2?1.:0.);vec2 c=p+d*x+vec2(-d.y,d.x)*y+jt;gl_Position=vec4(c/vec2(960.,540.),0.,1.);
 float far=exp(-A.z*(k==3?.006:.022))*smoothstep(.45,2.2,A.z);vC=(k==0?vec3(.80,.86,1.)*.75:k==1?(i0.x<0.?vec3(1.,.96,.88):vec3(1.,.42,.06))*1.5:k==2?vec3(1.,.86,.62)*2.4:mix(vec3(.72,.85,1.),vec3(1.),i1.z)*1.5)*far*fa*on*w.y;}`,
 `in vec2 q;flat in vec4 W;flat in vec3 vC;out vec4 o;void main(){float u=clamp(q.x/max(W.x,.001),0.,1.),w=mix(W.y,W.z,u),d=q.x<0.?length(q):q.x>W.x?length(q-vec2(W.x,0.)):abs(q.y);float k=smoothstep(w+.7,w-.7,d)+W.w*.16*exp(-d*d/(w*w*5.));o=vec4(vC*k,1.);}`);
 const GLOW=prog(`layout(location=0)in vec2 a;out vec2 u;void main(){u=a;gl_Position=vec4(a.x*2.-1.,a.y,0.,1.);}`,`in vec2 u;uniform vec4 c;uniform vec3 col;out vec4 o;void main(){vec2 p=vec2(u.x*1920.-960.,u.y*540.)-c.xy;float r=length(p*vec2(.62,1.))/c.z;o=vec4(col*c.w*(exp(-r*r*7.)+.35*exp(-r*2.6)),1.);}`);
 // how fast: there at thirty; a turn; ninety; a thousand; the speed of light; nothing
 const v=t=>keys([45.35,0],[46.0,11],[47.4,11],[47.7,2.5],[49.92,3.5],[50.10,30],[50.58,32],[50.70,120],[51.18,135],[51.31,480],[52.2,2600],[52.25,0])(t);
 const D=[0];for(let i=0;i<(T1-T0)*480;i++)D.push(D[i]+v(T0+(i+.5)/480)/480);const gone=t=>{const x=cl((t-T0)*480,0,D.length-1.001),i=Math.floor(x);return lerp(D[i],D[i+1],x-i)};
 const turn=t=>Math.PI*E.io(part(t,47.46,48.02)),warp=t=>E.in(part(t,51.2,51.95))*(t<52.25?1:0),on=t=>E.sine(part(t,45.25,45.9))*(t<52.25?1:0);
 return{v,gone,warp,on,draw(t,j){const a=on(t);if(a<=0)return;const w=warp(t),fl=lerp(1050,560,w)*lerp(1,.86,part(t,50.66,51.15)),hz=-46,sh=Math.sin(t*61)*5*w,sx=Math.sin(t*47+1)*6*w;
  g.disable(g.DEPTH_TEST);g.depthMask(false);g.enable(g.BLEND);g.blendFunc(g.ONE,g.ONE);
  if(w>0){g.useProgram(GLOW.p);g.uniform4f(GLOW.u.c,sx,hz+sh,lerp(160,620,w*w),w*w*.30);g.uniform3f(GLOW.u.col,.86,.93,1);g.bindVertexArray(va);g.drawArrays(g.TRIANGLE_STRIP,0,4)}
  g.useProgram(P.p);g.uniform2f(P.u.jt,j.ax*1.2+sx,j.ay*1.2+sh);g.bindVertexArray(va);
  // half way round, the road is both on the one side and on the other
  const A=turn(t);for(const an of A<=0?[0]:A>=Math.PI-1e-4?[0]:[A,A-Math.PI]){g.uniform4f(P.u.s,gone(t),v(t)/60,fl,an);for(const m of[0,1]){g.uniform4f(P.u.e,0,1.1,hz,m);g.uniform3f(P.u.w,w,a*(m?.20:lerp(1,1.7,w)),0);g.drawArraysInstanced(g.TRIANGLE_STRIP,0,4,n)}}
  g.disable(g.BLEND);g.enable(g.DEPTH_TEST);g.depthMask(true)}}})();
/* ═══ two questions on one stage. the disc: 1, 2, 4, 8, 16 pieces, and then 31. the sign: there at 30, and no way back that makes 60 ═══ */
const TRAP=(()=>{const {g,V}=GL,f=2330,TH=.030,
 DT=[31,32,32.5,33,33.5,37.5],                 // when each dot is put down
 T32=35.5,T90=36.5,                            // the answer, and how sure
 CK=(()=>{const q=[0];for(let k=2;k<=31;k++)q.push(q[k-2]+(k<6?[.15,.125,.105,.09][k-2]:k<27?.066:[.10,.14,.21,.30,.44][k-27]));const z=3/q[30];return q.map(x=>38.25+x*z)})(),
 CL=44.93,B0=45.5,FLIP=[47.5,50.0,50.625,51.25,52.25],DISC0=[0,.56,0];
 // the lens
 const cx=bend([31,.526],[34.6,.505],[34.8,.505],[35.42,.785],[36.0,.80],[36.45,.83],[36.9,.83],[37.42,.526],[43.18,.505],[43.68,1.80],[44.86,1.785],[45.34,.588],[57,.588]),
  cy=bend([31,.507],[34.8,.507],[35.42,.53],[36.0,.50],[36.45,.40],[36.9,.40],[37.42,.507],[43.18,.507],[43.68,.232],[44.86,.224],[45.34,.472],[57,.472]),
  sc=bend([31,760],[34.8,790],[35.42,1230],[36.0,1270],[36.45,1420],[36.9,1430],[37.42,760],[43.18,800],[43.68,2200],[44.86,2330],[45.34,680],[52.2,700],[57,690]);
 const view=t=>{const d=f/sc(t),w=ROAD.warp(t);return{eye:[cx(t)+Math.sin(t*53)*.006*w,cy(t)+.05*d+Math.sin(t*71)*.006*w,d],at:[cx(t),cy(t),0],f,d}};
 // the card: it turns in where the words were, waits outside, and shows its back
 const CX=bend([34.6,1.105],[36.95,1.105],[37.40,2.60],[43.0,2.30],[43.6,1.80],[44.9,1.80],[45.3,2.2]);
 const card=t=>{if(t<34.72||t>45.4)return null;const e=E.o3(part(t,34.72,35.36)),b=E.io(part(t,43.22,43.90));return[CX(t),.03*Math.sin(Math.PI*b),.16,lerp(1.75,-.10,e)*(1-b)-Math.PI*b+lerp(0,.05,b),0,.604,1,TH,700,701,0,part(t,34.72,34.9),1,1,1,0]};
 const face=t=>t<T32?0:t<T90?1+Math.min(67,Math.floor((t-T32)*60+1e-4)):69+Math.min(29,Math.floor((t-T90)*60+1e-4));
 // the pieces
 const shut=t=>E.io(part(t,CL,CL+.42)),open=t=>[1,...DT.slice(1).map(a=>E.o3(part(t,a+.03,a+.36))*(1-shut(t)))];
 const dark=t=>part(t,37.95,38.20)*(t<CL?1:0),low=t=>E.sine(part(t,34.5,35.1))*(1-E.sine(part(t,37.0,37.4)));
 const light=t=>k=>{const a=dark(t),u=t-CK[k];return(lerp(1,u<0?.075:Math.min(1,.45+u*9)+.85*Math.exp(-u*8),a))*(1-.93*low(t))};
 const push=t=>i=>{const c=DISC.cen[i],k=DISC.rank[i],u=t-CK[k],pop=dark(t)&&u>0?Math.exp(-u*6.5)*Math.min(1,u*24):0,r=1/Math.max(.25,Math.hypot(...c)),z=1-shut(t);let x=c[0]*r*pop*.018,y=c[1]*r*pop*.018;
  DT.forEach((a,j)=>{if(j&&t>a){const w=t-a,s=((j>4?.075:.055)*Math.exp(-w*5)*Math.min(1,w*20)+.009)*z,m=DISC.part[j][i];x+=m[0]*s;y+=m[1]*s}});return[x,y,pop*.20+(dark(t)&&u>0?.02:0)*z,0,0]};
 const flips=t=>{let n=0;FLIP.forEach(a=>{n+=E.io(part(t,a-.17,a+.25))});return n};
 const yaw=t=>t<45.2?bend([31,0],[31.7,-.36],[34.6,-.27],[37.4,-.30],[38.2,-.16],[41.2,-.07],[43.2,-.10],[45.2,0])(t):Math.PI*flips(t)-.20*E.sine(part(t,45.3,45.9))+.05*Math.sin((t-45)*1.1);
 // what is written on the two faces, and how much of its ring is left
 const LEFT=t=>1-part(t,46.0,47.40),AGAIN=t=>1-E.sine(part(t,53.70,54.95));
 const sign=t=>{if(t<45.3)return null;const n=flips(t),i=Math.min(4,Math.floor(n+1e-6)),o=n-i>1e-6?i+1:i,q=k=>k===0?LEFT(t):k===5?AGAIN(t):0,a=i%2?o:i,b=i%2?i:o;return{on:part(t,45.32,45.52),ring:E.o3(part(t,45.30,45.62)),a,b,ra:q(a),rb:q(b)}};
 const disc=t=>({x:DISC0[0],y:DISC0[1]+(t>45?.012*Math.sin(t*2.1):0),z:0,r:.5,yaw:yaw(t),open:open(t),light:light(t),push:push(t),numbers:part(t,38.1,38.3)*(1-part(t,CL,CL+.2)),glow:DT.reduce((s,a,j)=>s+(j&&t>a?1.5*Math.exp(-(t-a)*4.5):0),.10)*(1-shut(t)),sign:sign(t),gloss:t>45.2?.28:.45});
 return{DT,CK,T32,T90,FLIP,CL,view,disc,card,DISC0,
  faces:t=>t<35.3?[[0,'a/ask6/blank.jpg']]:t<43?[[0,`a/ask6/f${String(face(t)).padStart(3,'0')}.jpg`]]:[[0,'a/ask6/f098.jpg'],[1,`a/back6/f${String(Math.max(0,Math.min(45,Math.floor((t-43.48)*60)))).padStart(3,'0')}.jpg`]],
  at:(t,x,y)=>{const c=card(t)||[1.105];return[c[0]+(x-183)/606,1-y/606,.16]},
  count:t=>{let n=0;while(n<31&&t>=CK[n])n++;return n},
  draw(t,j){Object.assign(V,{dust:0,vig:.30,gain:1,near:.03,far:40,glo:.8,ink:0,A:null,expo:1.08,roll:0,upv:[0,1,0],mirF:.95,fog:[9,.1],spot:[0,0,0,0],f});
   const w=view(t),k=card(t),near=k&&t>34.9&&t<37.1||t>43.4&&t<45;V.eye=w.eye;V.at=w.at;V.F=w.d-(near?.16:0);V.ap=t>45.2?.004:.016;if(t>52.25)V.expo=1.08*lerp(.0,.62,E.sine(part(t,53.42,53.8)));if(t>49.4&&t<52.25)V.expo=1.08+.5*ROAD.warp(t);GL.setCam(V.j);
   if(t>45.2)ROAD.draw(t,j);const d=disc(t),m2=V.mirF>0&&V.j.w,
    beads=m=>{if(t>45.35)return;const z=1-part(t,CL,CL+.3);DT.forEach((a,i)=>{const s=E.back(part(t,a-(i?.06:9),a+.26))*z;if(s>.01)DISC.ball(m,DISC.at(d,DISC.DOT[i][0]*1.012,DISC.DOT[i][1]*1.012,.03),.0185*s*(1+.5*Math.exp(-Math.max(0,t-a)*7)),[.012,.50,.25],(t>a?1.4*Math.exp(-(t-a)*5):0)+.12-.10*low(t))})},
    blades=m=>DT.forEach((a,i)=>{if(!i||t<a||t>a+.7)return;for(let q=0;q<i;q++){const u=t-a-.012*q;if(u<=0)continue;DISC.blade(m,DISC.at(d,...DISC.DOT[i],DISC.TH*.5+.01),DISC.at(d,...DISC.DOT[q],DISC.TH*.5+.01),26,E.o3(part(u,.07,.52)),E.out(part(u,0,.16)),1.5*(1-part(u,.25,.6)))}}),
    hide=k&&t>43.75&&t<44.8;
   if(m2&&!hide){DISC.mesh(1,d);beads(1);blades(1)}
   if(k){GL.push(...k);GL.pass([],false)}else g.clear(g.DEPTH_BUFFER_BIT);
   if(!hide){DISC.mesh(0,d);beads(0);blades(0)}}}})();
/* ═══ one wanted man in a crowd of a hundred thousand. they are all there: every light is one person, laid out like the seeds of a sunflower ═══ */
const CROWD=(()=>{const {g,V,prog,CAM,LIGHT,buf}=GL,N=100000,C=.35,GA=Math.PI*(3-Math.sqrt(5)),f=1400,TALL=.80;
 const R=rnd(77),P0=n=>{const r=C*Math.sqrt(n),a=n*GA;return[r*Math.cos(a),r*Math.sin(a)]};
 const HIM=(()=>{let b=0,q=1e9;for(let n=0;n<N;n++){const p=P0(n),d=Math.hypot(p[0]-47,p[1]-36);if(d<q){q=d;b=n}}return b})();
 // right ninety-nine times in a hundred: it is wrong about 999 of the others, and it does find him. a thousand rings. the first is for number 0, in the middle
 const RED=new Set([0]);while(RED.size<999){const n=Math.floor(R()*N);if(n!==HIM)RED.add(n)}
 const D=new Float32Array(N*4),STEP=new Float32Array(N),H=P0(HIM);for(let n=0;n<N;n++){let[x,z]=P0(n);if(n&&n!==HIM){x+=(R()-.5)*.34;z+=(R()-.5)*.34}
  for(const[a,b]of[[0,0],H]){const dx=x-a,dz=z-b;if((n||a)&&n!==HIM&&dz>-.12&&dz<4.6&&Math.abs(dx)<.66)STEP[n]=a+(dx<0?-1:1)*(.66+1.1*R()*(.2+Math.abs(dz)/4))-x}      // nobody stands right in front of these two
  D.set([x,z,R(),n===HIM?2:RED.has(n)?1:0],n*4)}
 const RAD=[...RED].map(n=>C*Math.sqrt(n)).sort((a,b)=>a-b),HR=Math.hypot(...H);
 const va=g.createVertexArray();g.bindVertexArray(va);buf(new Float32Array([0,0,1,0,0,1,1,1]));g.enableVertexAttribArray(0);g.vertexAttribPointer(0,2,g.FLOAT,false,0,0);buf(D);g.enableVertexAttribArray(1);g.vertexAttribPointer(1,4,g.FLOAT,false,0,0);g.vertexAttribDivisor(1,1);buf(STEP);g.enableVertexAttribArray(2);g.vertexAttribPointer(2,1,g.FLOAT,false,0,0);g.vertexAttribDivisor(2,1);g.bindVertexArray(null);
 const P=prog(`layout(location=0)in vec2 aC;layout(location=1)in vec4 i;layout(location=2)in float sd;${CAM}uniform vec4 w,k;uniform vec2 rj,gp;out vec2 q;out vec3 vP;flat out vec3 vC;flat out vec2 vE;
void main(){float r=length(i.xy),him=step(1.5,i.w),bad=step(.5,i.w)*(1.-him),s=mix(.90+.18*i.z,1.,step(.5,i.w)),on=bad*smoothstep(0.,.05,w.z-r);
 vec3 b=vec3(i.x+sd*gp.x+.012*sin(w.w*1.3+i.z*40.),0.,i.y);vec4 c=look(b);float z=c.w;if(z<.35||(mir>.5&&z>16.)){gl_Position=vec4(2.,2.,2.,1.);return;}
 float hw=.32*${TALL.toFixed(2)}*s,px=hw*k.x/z,mn=him>.5?k.w:on>.5?k.z:.8,gr=max(1.,mn/px);hw*=gr;float hh=${TALL.toFixed(2)}*s*gr;
 q=vec2((aC.x*2.-1.)*.32,aC.y);vP=b+ri*(aC.x*2.-1.)*hw+up*aC.y*hh;
 float wv=exp(-pow((r-w.x)/w.y,2.)),sz=mix(.36,i.z*i.z,smoothstep(1.5,6.,px));vec3 grey=mix(vec3(.050,.056,.070),vec3(.21,.215,.225),sz);
 vC=him>.5?vec3(.93,.92,.88):mix(grey*k.y,vec3(.88,.030,.022),on);vE=vec2(him>.5?.34:on*(gp.y+2.2*exp(-(w.z-r)*.10))+wv*3.4*k.y,him);
 vec3 o=vP;if(mir>.5){o.y=-o.y;o.xz+=rj*vP.y;}gl_Position=look(o);}`,
 `${LIGHT}in vec2 q;in vec3 vP;flat in vec3 vC;flat in vec2 vE;uniform vec3 ri,up,fw;uniform float mir,body;out vec4 o;
void main(){if(vP.y<-.002&&mir>.5)discard;vec2 c=(q-vec2(0.,.835))/.152;float r=dot(c,c);vec3 n;if(r<1.)n=vec3(c,sqrt(1.-r));else{float bs=vE.y>.5?body+1e-4:1.;vec2 e=vec2(q.x/.300,max(0.,q.y/bs-.395)/.255);float m=dot(e,e);if(m>1.||bs<.03)discard;n=normalize(vec3(e.x,e.y*.9,sqrt(1.-m)+.02));}
 float sh=mix(vE.y>.5?.42:.10,1.,smoothstep(.0,.60,q.y));vec3 l=lit(vC*sh,normalize(ri*n.x+up*n.y-fw*n.z),vP,.42)+vC*vE.x*sh;if(mir>.5)l=floorFade(l,vP);o=vec4(l,1.);}`);
 // ── the lens: away from him until everybody is in the picture, down on one of them, and away again
 const lg=(...k)=>{const q=bend(...k.map(([a,b])=>[a,Math.log(b)]));return t=>Math.exp(q(t))};
 const dst=lg([64,3.70],[64.35,3.95],[66.3,186],[67.6,178],[68.5,2.30],[69.9,2.12],[71.1,186],[73,200]),pit=bend([64,9],[64.4,10],[65.3,23],[66.3,29],[67.6,29.5],[68.5,15],[69.9,14],[71.1,29],[73,30]),
  ox=bend([64,-339/f],[64.5,-.12],[65.6,0],[67.6,0],[68.45,-.262],[69.9,-.258],[70.7,0],[73,0]),oy=bend([64,255/f],[64.6,.06],[66.3,.150],[67.6,.150],[68.5,.03],[69.9,.03],[71.1,.150],[73,.150]),go=t=>E.io(part(t,64.75,66.4));
 const view=t=>{const d=dst(t),p=pit(t)*Math.PI/180,c=Math.cos(p),s=Math.sin(p),near=cl(1-(d-3)/60),h=.835*TALL*near,x=H[0]*(1-go(t)),z=H[1]*(1-go(t)),X=x+ox(t)*d,Y=h*c+oy(t)*d*c,Z=z-h*s-oy(t)*d*s;return{at:[X,Y,Z],eye:[X,Y+d*s,Z+d*c],f,d,p}};
 const head=(t,n)=>{const p=view(t).p,x=D[n*4],z=D[n*4+1],h=.835*TALL;return[x,h*Math.cos(p),z-h*Math.sin(p)]};
 // the light that looks at everybody, and then the bells
 const look=t=>t>66.55&&t<67.75?lerp(-6,124,part(t,66.6,67.7)):-99,rang=t=>t<68.5?-1:t<69.95?.05:Math.max(.05,.62*dst(t));
 return{view,head,HIM,N,count:t=>{const r=rang(t);let n=0;while(n<999&&RAD[n]<r)n++;return n+(r>HR?1:0)},near:[7,12,15,4,9,20,2,17],
  draw(t){Object.assign(V,{dust:0,vig:.30,gain:1,near:.1,far:700,ink:0,A:null,expo:1.05,roll:0,upv:[0,1,0],mirF:.95,glo:.8*E.sine(part(t,64.0,64.6)),spot:[0,0,0,0],f});const w=view(t),d=w.d;V.eye=w.eye;V.at=w.at;V.F=d;V.fog=[d*1.02,1.5/d];V.ap=d<12?.045*Math.min(1,d/3)*(1-part(d,7,12)):.0;GL.setCam(V.j);
   const lit=E.sine(part(t,64.20,64.9))*(1-E.sine(part(t,72.45,72.86)))*lerp(1,.52,E.sine(part(t,68.05,68.5)));
   const all=m=>{g.useProgram(P.p);GL.cam(P,m);g.uniform4f(P.u.w,look(t),9,rang(t),t);g.uniform4f(P.u.k,f*GL.Q,lit,2.5*GL.Q,lerp(1.2,7,E.sine(part(t,71.2,71.8)))*GL.Q);g.uniform2f(P.u.gp,1-E.sine(part(d,7,34)),lerp(.75,2.0,part(d,10,120))*(1-E.sine(part(t,72.45,72.86))));g.uniform1f(P.u.body,E.back(part(t,64.03,64.42)));g.bindVertexArray(va);g.drawArraysInstanced(g.TRIANGLE_STRIP,0,4,N)};
   if(d<14&&V.j.w){all(1);g.clear(g.DEPTH_BUFFER_BIT)}all(0);
   for(const a of[68.5,68.83,69.16]){const u=t-a;if(u>0&&u<.9)GL.sky.line(.25+2.6*E.o3(u/.9),0,6.2832,4.5,[1,.05,.035,.9*Math.pow(1-u/.9,1.5)],0,.004)}}}})();
/* the paths and the books of the part on the rest of the app: made by prep_rest.py from the app itself */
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
 const FL=[[63.86,488],[64.40,1238],[64.86,2290]],scroll=t=>{let p=-62;for(const[a,b]of FL)p=lerp(p,b,E.out(part(t,a,a+.62)));return p},slide=t=>{const u=Math.max(0,t-64.9);return 1.9*u+1.05*u**2.2};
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

/* ═══ after the belts: everything below is written in the film's own seconds ═══ */
((tick,scene,inn,out,tl,clip,small)=>{
const D1=DUR+1,RE=10;   // RE: how much later the rest of the app comes than when it was first made
// ── the picture in depth: which one, at which second
const FVN={},UP=new Map();const up=async(i,l,u)=>{const k=i+'.'+l;if(FVN[k]===u)return 0;FVN[k]=u;let im=UP.get(u);if(!im){im=await GL.img(u);UP.set(u,im);if(UP.size>12)UP.delete(UP.keys().next().value)}GL.put(GL.FV[i],l,im);return 1};
window.GLS=async(t,k,n,M,shut)=>{
 const on=t>=31&&t<57||t>=64&&t<79+RE;GL.cv.style.display=on?'block':'none';if(!on)return;
 if(t<57){let w=0;for(const[l,u]of TRAP.faces(t))w+=await up(5,l,u);if(w)GL.mips(GL.FV[5]);return GL.frame(t,k,n,M,shut,TRAP.draw)}
 if(t<62.86+RE)return GL.frame(t,k,n,M,shut,CROWD.draw);
 return GL.frame(t,k,n,M,shut,ts=>REST.draw(ts-RE))};
// ── one finger, for every tap
window.FINGER=(s,A,B,TAPS,tk=tick)=>{const f=el(s,'','position:absolute;left:-62px;top:-62px;width:124px;height:124px;border-radius:50%;background:rgba(255,255,255,.36);box-shadow:0 0 0 4px rgba(255,255,255,.95),0 10px 40px rgba(0,0,0,.45)');
 tk(A,B,t=>{const q=TAPS.findLast(a=>t>=a[2]);if(!q||t>q[5]+.18){show(f,0);return}const e=E.io(part(t,q[2],q[3])),a=q[0](t),b=q[1](t),l=q[6];
  tr(f,`translate(${lerp(a[0],b[0],e)}px,${lerp(a[1],b[1],e)}px) scale(${1-.26*Math.sin(Math.PI*part(t,q[4]-.09,q[4]+.13))})`);show(f,(l?1:part(t,q[2],q[2]+.15))*(1-part(t,q[5],q[5]+.18)))})};
const still=(x,y)=>()=>[x,y],gone=(e,t,d=.2)=>tl.to(e,{opacity:0,duration:d},t);

/* ═══ 1, 2, 4, 8, 16. what comes next? ═══ */
{const s=scene(31,45.3,'none'),big='position:absolute;left:1010px;width:850px;text-align:center;white-space:nowrap;color:#fff;font-variant-numeric:lining-nums';
 const pd=el(s,'<i style="position:absolute;left:737px;top:308px;width:39px;height:39px;border-radius:50%;background:#10100c"></i>','position:absolute;left:180px;top:120px;width:760px;height:760px;border-radius:50%;background:#FFF6C9');tick(31,45.3,t=>show(pd,1-part(t,31.0,31.22)));
 // the count beside the disc: one for every cut, then every piece
 const n=el(s,'',big,'h'),c=el(s,'',big+';font:600 50px Figtree;letter-spacing:-.01em;color:#a9a79f');
 tick(31,43.3,t=>{const a=t<34.02,b=t>=TRAP.CK[0]&&t<41.98;show(n,0);show(c,0);if(!a&&!b)return;let q,k;if(a){k=0;TRAP.DT.forEach((d,i)=>{if(i<5&&t>=d-.02)k=i});q=[1,2,4,8,16][k];const u=t-TRAP.DT[k];n.style.fontSize='470px';n.style.top='205px';tr(n,`scale(${1+.10*Math.exp(-u*9)-.55*E.in(part(t,33.86,34.02))}) translateY(${k?0:(1-E.out(part(t,31,31.5)))*60}px)`);show(n,(k?1:part(t,31,31.2))*(1-part(t,33.86,34.0)));show(c,part(t,31.1,31.4)*(1-part(t,33.8,33.95)))}
   else{q=TRAP.count(t);const u=t-TRAP.CK[q-1],z=q>26?.10:.035;n.style.fontSize='470px';n.style.top='205px';tr(n,`scale(${1+z*Math.exp(-u*10)})`);const o=1-part(t,41.80,41.96);show(n,o);show(c,o)}
   if(n._q!==q){n.textContent=q;c.textContent=q===1?'piece':'pieces';n._q=q}c.style.top='760px'});
 // the question, and then the same words on the app's own card
 const Z=150,LH=.98,L=['1, 2, 4, 8, 16.','What comes','next?'],w=el(s,L.map((l,i)=>`<span class="l" style="display:block;height:${Z*LH}px">${l.split(' ').map(x=>`<span class="w">${x}</span>`).join('')}</span>`).join(''),`position:absolute;left:0;top:0;transform-origin:0 0;font-size:${Z}px;line-height:${LH};letter-spacing:-.02em;color:#fff;white-space:nowrap`,'h');
 const W=[...w.querySelectorAll('.w')];tl.fromTo(W.slice(0,5),{opacity:0,y:26},{opacity:1,y:0,duration:.4,ease:'snap',stagger:.02},33.96);tl.fromTo(W.slice(5),{opacity:0,y:60},{opacity:1,y:0,duration:.5,ease:'snap',stagger:.08},34.12);
 const cx=document.createElement('canvas').getContext('2d');let fit=0;
 tick(33.9,35.6,t=>{if(!fit){cx.font=`600 ${Z}px Fraunces`;cx.letterSpacing=`${-.02*Z}px`;fit=cx.measureText('What comes').width}
  const e=E.io(part(t,34.66,35.29)),a=GL.spot(TRAP.at(t,28,84.3),TRAP.view(t)),b=GL.spot(TRAP.at(t,301.9,84.3),TRAP.view(t)),z=(b[0]-a[0])/fit;tr(w,`translate(${lerp(1015,a[0],e)}px,${lerp(300,a[1],e)}px) scale(${lerp(1,z,e)})`);show(w,t<35.30?1:0)});
 const o=H(s,'Obviously.',150,455,140);inn(o,35.72,{s:.05,d:.5});out(o,36.86);
 const card=(x,y)=>t=>GL.spot(TRAP.at(t,x,y),TRAP.view(t));
 FINGER(s,34.8,37.4,[[still(1500,1240),card(150,497),34.98,35.40,35.5,99],[card(150,497),card(302,470),35.98,36.40,36.5,36.80,1]]);
 const v1=H(s,'90% sure.',1040,318,140),v2=H(s,'100% wrong.',1040,478,140);inn(v1,41.98,{s:.08,d:.45});inn(v2,42.48,{s:.08,d:.45});out(v1,43.10);out(v2,43.10)}

/* ═══ there at thirty. how fast back? ═══ */
{const s=scene(45.2,57.3,'none'),X=1010;
 const a=H(s,'You drive there|at *30.*',X,352,108);inn(a,45.72,{s:.06,d:.5});out(a,47.26);
 const b=H(s,'How fast back,|to average *60?*',X,352,112);inn(b,47.56,{s:.07,d:.5});out(b,49.56);
 const sh=el(s,'','position:absolute;left:900px;top:130px;width:1160px;height:620px;background:radial-gradient(closest-side,rgba(0,0,0,.86) 35%,rgba(0,0,0,0))');tick(45.2,57.3,t=>show(sh,t<52.25?part(t,51.32,51.75):0));
 const c=el(s,'Your average',`left:${X}px;top:300px;font:600 50px Figtree;letter-spacing:-.01em;color:#fff;text-shadow:0 0 16px #000,0 0 30px #000;position:absolute`),c2=el(s,'You need 60.',`left:${X}px;top:706px;font:600 50px Figtree;letter-spacing:-.01em;color:#fff;text-shadow:0 0 16px #000,0 0 30px #000;position:absolute`),n=el(s,'',`position:absolute;left:${X}px;top:345px;white-space:nowrap;color:#fff;font-variant-numeric:lining-nums`,'h');
 tick(49.3,52.4,t=>{const on=t>=50&&t<52.25;show(c,on?1:0);show(c2,on?1:0);show(n,on?1:0);if(!on)return;const k=t<50.625?0:t<51.25?1:2,u=t-[50,50.625,51.25][k];
  // there at thirty and back at v: the mean is 2 / (1/30 + 1/v), and it never reaches sixty
  const v=k===0?90:k===1?1000:lerp(1000,2e4,part(t,51.25,51.5))+(t>51.5?670616629:0),m=2/(1/30+1/v),q=m>59.999?'59.99999':m>58.6?m.toFixed(2):String(Math.floor(m));if(n._q!==q){n.textContent=q;n._q=q}
  const z=q.length>5?178:q.length>2?250:330;n.style.fontSize=z+'px';n.style.top=(345+(330-z)*.42)+'px';tr(n,`scale(${1+.09*Math.exp(-u*9)})`)});
 const d=H(s,'You can’t.',null,440,190);inn(d,52.48,{s:.07,d:.4});out(d,53.16);
 const e=H(s,'Getting there|already used up|*all* *the* *time.*',X,290,112);inn(e,53.62,{s:.07,d:.5});out(e,55.24);
 const f=H(s,'It fooled|Einstein too.',X,340,138);inn(f,55.56,{s:.08,d:.5});
 const w=el(s,'','position:absolute;inset:0;background:#fff');tick(45.2,57.3,t=>show(w,t<56.94?0:t<57.02?part(t,56.94,57.0):1))}

/* ═══ the fine. where do you stand? the app's own scale, and its two lights ═══ */
{const s=scene(57.0,64.02,'#000'),NO=[91,140,255],YES=[255,178,62],W=1920,HH=1080,cv=el(s,`<canvas width="1920" height="1080"></canvas>`,'position:absolute;inset:0').firstChild,g=cv.getContext('2d');
 const at=bend([57,0],[58.50,0],[59.16,-.56],[61.62,-.56],[62.30,.58]),mix=(a,b,k)=>a.map((x,i)=>lerp(x,b[i],k)),rgb=(c,a=1)=>`rgba(${c.map(Math.round)},${a})`,BASE=[242,241,236],tone=v=>mix(BASE,v<0?NO:YES,1-Math.pow(1-Math.abs(v),3));
 const X0=330,XW=1260,K=46,YS=795,xs=v=>X0+K+(v+1)/2*(XW-2*K);
 const place=v=>v<-.8?'I completely disagree':v<-.16?'I mostly disagree':v<.16?'I see both sides':v<.8?'I mostly agree':'I completely agree';
 const edge=(side,much,cy)=>{if(much<=0)return;const c=side<0?NO:YES,x=side<0?0:W,rx=W*(.60+.26*much),ry=HH*.62;g.save();g.translate(x,cy);g.scale(rx/ry,1);const q=g.createRadialGradient(0,0,0,0,0,ry);[[0,.62],[.22,.44],[.44,.25],[.66,.10],[.84,.025],[1,0]].forEach(([o,a])=>q.addColorStop(o,rgb(c,a*much)));g.fillStyle=q;g.fillRect(-ry,-ry,2*ry,2*ry);g.restore();};
 const claim=H(s,'The same speeding fine|should cost a rich driver *more.*',null,205,100);inn(claim,57.16,{s:.045,d:.5});
 const cp=el(s,'','position:absolute;left:0;width:1920px;top:668px;text-align:center;font:600 40px Figtree;letter-spacing:-.01em');
 const ends=[['I completely disagree',NO,'left'],['I completely agree',YES,'right']].map(([x,c,l])=>el(s,x,`position:absolute;${l}:${X0}px;top:884px;font:600 30px Figtree;color:${rgb(c)}`));
 const v0=el(s,'The best case for',`position:absolute;left:0;width:1920px;top:262px;text-align:center;font:600 44px Figtree;color:${rgb(YES)}`),v1=H(s,'A flat fine is a *price.*',null,322,150),v2=el(s,'The rich can ignore it. The poor can’t pay it.','position:absolute;left:0;width:1920px;top:520px;text-align:center;font:500 52px Figtree;letter-spacing:-.01em;color:#d9d7cf');
 tl.to(claim,{opacity:0,y:-60,duration:.28,ease:'power2.in'},59.24);tl.fromTo(v0,{opacity:0,y:30},{opacity:1,y:0,duration:.45,ease:'snap'},59.50);inn(v1,59.56,{s:.05,d:.5});tl.fromTo(v2,{opacity:0,y:30},{opacity:1,y:0,duration:.45,ease:'snap'},59.98);
 [v0,v1,v2].forEach(e=>tl.to(e,{opacity:0,y:-50,duration:.26,ease:'power2.in'},62.12));
 const y1=H(s,'You changed your mind.',null,318,168);inn(y1,62.44,{s:.06,d:.45});out(y1,63.66);
 tick(57,64.02,t=>{const v=at(t),heard=part(t,59.42,59.75)*(1-part(t,61.56,61.96)),cy=HH*lerp(.62,.68,heard),q=.92*E.sine(part(t,57.9,58.5)),z=1-E.in(part(t,63.72,64.0));g.clearRect(0,0,W,HH);
  edge(-1,lerp(cl(.34-.66*v)*q,.10,heard)*z,cy);edge(1,lerp(cl(.34+.66*v)*q,1,heard)*z,cy);
  // the scale
  const a=E.out(part(t,57.62,58.1))*(1-part(t,63.7,63.9)),here=xs(v),c=tone(v);g.globalAlpha=a;const l=g.createRadialGradient(here,YS,0,here,YS,310);l.addColorStop(0,rgb(c,.10+.22*Math.abs(v)));l.addColorStop(1,rgb(c,0));g.fillStyle=l;g.fillRect(here-310,YS-310,620,620);
  g.lineCap='round';g.lineWidth=5;for(let i=0;i<49;i++){const m=i/24-1,x=xs(m),near=Math.exp(-Math.pow((x-here)/95,2)),h=14+50*near;g.strokeStyle=rgb(tone(m),.34+.66*near);g.beginPath();g.moveTo(x,YS-h);g.lineTo(x,YS+h);g.stroke()}
  if(t>61.6){const b=xs(-.56),k=part(t,61.76,62.06);g.globalAlpha=a*k;g.fillStyle='#000';g.beginPath();g.arc(b,YS,K*.62,0,7);g.fill();g.fillStyle=rgb(tone(-.56));g.beginPath();g.arc(b,YS,K*.34,0,7);g.fill();g.globalAlpha=a}
  g.globalAlpha=E.out(part(t,57.62,58.1));g.save();g.shadowColor='rgba(0,0,0,.6)';g.shadowBlur=17;g.shadowOffsetY=6;g.fillStyle='#fff';g.beginPath();g.arc(here,YS,K,0,7);g.fill();g.restore();g.globalAlpha=a;g.strokeStyle='#0A0A0C';g.lineWidth=5;g.lineJoin='round';for(const d of[-1,1]){g.beginPath();g.moveTo(here+d*11,YS-10);g.lineTo(here+d*22,YS);g.lineTo(here+d*11,YS+10);g.stroke()}
  g.globalAlpha=1;const w=t<58.5?'Slide to where you stand':place(v);if(cp._q!==w){cp.textContent=w;cp._q=w}cp.style.color=rgb(t<58.5?BASE:c);show(cp,a*(heard>.5?.0:1));ends.forEach(e=>show(e,a))});
 const knob=t=>[xs(at(t)),YS];FINGER(s,57.0,64,[[still(1240,1240),knob,57.98,58.36,58.46,59.28],[still(520,1240),knob,61.16,61.48,61.58,62.46]]);
 const f=el(s,'','position:absolute;inset:0;background:#fff;z-index:9');tick(57,58,t=>show(f,Math.exp(-(t-57)*7.5)*(1-part(t,57.5,57.9))))}

/* ═══ the camera that is right ninety-nine times in a hundred ═══ */
{const s=scene(64.0,72.95,'none');el(s,'','position:absolute;left:0;top:0;width:1920px;height:560px;background:linear-gradient(180deg,rgba(0,0,0,.92) 45%,rgba(0,0,0,0))').id='dk';const dk=s.lastChild;
 const a=H(s,'One wanted man|in a crowd of *100,000.*',null,84,124);inn(a,64.42,{s:.055,d:.5});out(a,66.12);
 const b=H(s,'The camera is right|*99%* of the time.',null,84,124);inn(b,66.42,{s:.055,d:.5});out(b,67.82);
 const c=H(s,'It rings.|Is it him?',150,370,160);inn(c,68.56,{s:.09,d:.45});out(c,69.86);
 // the count stands in its place from the start: only the number moves
 const n=el(s,'<span>It rang </span><span style="display:inline-block;text-align:right"></span><span> times.</span>','position:absolute;left:0;width:1920px;top:84px;text-align:center;font-size:124px;letter-spacing:-.02em;line-height:1.1;color:#fff;white-space:pre;font-variant-numeric:lining-nums tabular-nums','h'),nn=n.children[1];nn.style.width='2.32em';
 tick(69.9,72.95,t=>{const h=CROWD.count(t).toLocaleString('en-US');if(nn._h!==h){nn.textContent=h;nn._h=h}show(n,part(t,70.12,70.35)*(1-part(t,72.42,72.7)))});
 const e=H(s,'One was him.',null,228,124);inn(e,71.42,{s:.08,d:.5});out(e,72.36);
 tick(64,72.95,t=>show(dk,(t<67.75?part(t,64.7,65.6)*(1-part(t,67.75,68.05)):part(t,70.0,70.8))));
 // the frame that every face camera draws: it jumps from one to the next, and stops
 const f=el(s,'<svg viewBox="0 0 100 100" width="100%" height="100%" style="position:static;display:block;overflow:visible"><path d="M0 28V12Q0 0 12 0H28M72 0H88Q100 0 100 12V28M100 72V88Q100 100 88 100H72M28 100H12Q0 100 0 88V72" fill="none" stroke="#fff" stroke-width="6" stroke-linecap="round" vector-effect="non-scaling-stroke"/></svg>','position:absolute;left:0;top:0;width:100px;height:100px;transform-origin:0 0'),p=f.querySelector('path');
 tick(67.9,69.98,t=>{const i=Math.floor((t-67.92)/.0725),lock=t>=68.5,q=GL.spot(CROWD.head(t,lock?0:CROWD.near[Math.max(0,Math.min(7,i))]),CROWD.view(t)),z=.50*q[2]*(lock?1+.30*Math.exp(-(t-68.5)*11):1);tr(f,`translate(${q[0]-z/2}px,${q[1]-z/2}px) scale(${z/100})`);p.setAttribute('stroke',lock?'#FF3B30':'#fff');show(f,part(t,67.92,68.0)*(1-part(t,69.84,69.96)))});
 // him
 const r=el(s,'','position:absolute;left:-46px;top:-46px;width:92px;height:92px;border-radius:50%;border:5px solid #fff');
 tick(71.3,72.95,t=>{const q=GL.spot(CROWD.head(t,CROWD.HIM),CROWD.view(t));tr(r,`translate(${q[0]}px,${q[1]}px) scale(${lerp(3.2,1,E.o3(part(t,71.36,71.72)))})`);show(r,part(t,71.36,71.55)*(1-part(t,72.42,72.7)))})}

/* ═══ your journey: the app's own sun. a ring for every level ═══ */
{const s=scene(90.85,96.02),cv=el(s,'<canvas width="1920" height="1080"></canvas>','position:absolute;inset:0').firstChild,g=cv.getContext('2d'),X=1400,Y=540,W=910;
 const LV=[['Curiosity',0],['Observation',25],['Method',75],['Judgement',150],['Insight',250],['Discernment',375],['Acumen',525]],C=['#FFA62B','#FF6A3D','#F0347F','#B02BD0','#6E3AFF','#2456F5'],rad=i=>W*(.2+.3*i/6),TL=i=>91.5+.5*i;
 const dk=(h,k)=>'rgb('+[1,3,5].map(i=>Math.round(parseInt(h.slice(i,i+2),16)*(1-k)))+')',disc=(r,c)=>{g.fillStyle=c;g.beginPath();g.arc(X,Y,Math.max(0,r),0,7);g.fill()};
 tick(90.85,96.02,t=>{g.clearRect(0,0,1920,1080);const z=E.back(part(t,91.0,91.55))*(1-E.in(part(t,95.5,95.95)));if(z<=0)return;g.save();g.translate(X,Y);g.scale(z,z);g.translate(-X,-Y);
  for(let i=6;i>=1;i--){const wait=E.sine(part(t,91.1+.05*i,91.5+.05*i));if(wait>0){g.globalAlpha=wait;disc(rad(i),dk(C[i-1],i%2?.84:.87));g.globalAlpha=1}}
  for(let i=6;i>=1;i--){const u=t-TL(i);if(u<=0)continue;disc(lerp(rad(i-1),rad(i),E.back(part(u,0,.42))),C[i-1])}
  for(let i=1;i<7;i++){const l=part(t,TL(i)+.06,TL(i)+.78);if(l<=0||l>=1)continue;const e=E.o3(l);g.globalAlpha=.5*(1-e);g.strokeStyle=C[i-1];g.lineWidth=W*.09*(1-e);g.beginPath();g.arc(X,Y,rad(i)+W*.5*e,0,7);g.stroke();g.globalAlpha=1}
  disc(rad(0),'#FFE07A');let sc=0;LV.forEach(([,p],i)=>{if(i)sc=lerp(sc,p,E.o3(part(t,TL(i),TL(i)+.42)))});
  g.fillStyle='#3A0E2E';g.textAlign='center';g.textBaseline='alphabetic';g.font='600 128px Fraunces';g.letterSpacing='-3px';g.fillText(Math.round(sc),X-1,Y+30);g.font='600 31px Figtree';g.letterSpacing='0px';g.fillText('Astute score',X,Y+82);g.restore()});
 const a=H(s,'Your journey.',130,318,72,'color:#a9a79f');inn(a,91.02,{s:.08,d:.5});
 LV.forEach(([n],i)=>{const e=H(s,n+'.',130,418,140);inn(e,TL(i)-.02,{d:.42,y:64});if(i<6)gone(e,TL(i+1)-.10,.09);else gone(e,95.5,.3)});gone(a,95.5,.3)}

/* ═══ the easiest question in the world ═══ */
{const s=scene(96.0,103.02);
 const q=H(s,'1, 2, 3, 4.|What comes next?',null,230,150),w=[...ws(q)];w.slice(0,4).forEach((e,i)=>tl.fromTo(e,{y:70,opacity:0},{y:0,opacity:1,duration:.45,ease:'snap'},96.5+.5*i));tl.fromTo(w.slice(4),{y:70,opacity:0},{y:0,opacity:1,duration:.5,ease:'snap',stagger:.07},98.5);
 // the place for the answer. nobody writes
 const c=el(s,'','position:absolute;left:957px;top:683px;width:6px;height:94px;border-radius:3px;background:#fff');tick(96,103.02,t=>show(c,t>=98.9&&t<100.70&&!(Math.floor((t-98.9)*2.4)%2)?1:0));
 tl.to(q,{opacity:0,duration:.18},100.60);
 const a=H(s,'You hesitated.',null,425,190);inn(a,100.98,{s:.10,d:.5});out(a,102.02);const b=H(s,'Good.',null,405,230);inn(b,102.30,{d:.5});gone(b,102.86,.14)}

/* ═══ the letter, the name ═══ */
{const s=scene(102.98,D1);const m=el(s,'<i style="position:absolute;inset:0;border-radius:23%;background:linear-gradient(180deg,#2b2b2e,#151517 62%);box-shadow:inset 0 3px 1px -1px rgba(255,255,255,.30),inset 0 0 0 2px rgba(255,255,255,.10)"></i><img src="a/mark-a.png" style="position:absolute;left:50%;top:50%;height:64.6%;transform:translate(-50%,-50%)">','position:absolute;left:627px;top:207px;width:666px;height:666px');
 tick(102.98,D1,t=>{const a=E.back(part(t,103.0,103.5)),e=E.io(part(t,103.62,104.32));show(m,part(t,103.0,103.12));tr(m,`translateY(${-250*e}px) scale(${lerp(.62,1,a)*lerp(.80,.45,e)})`)});
 const n=H(s,'Astute',null,475,190,'line-height:1.2');inn(n,104.0);const l=H(s,'Don’t just be sure. Be astute.',null,712,60,'color:#e6e2d8');inn(l,104.9,{s:.06});
 ['app-store','google-play'].forEach((b,i)=>{const d=el(s,`<svg width="100%" height="100%" style="position:static;display:block"><use href="#badge-${b}"/></svg>`,`position:absolute;left:${[624,978][i]}px;top:868px;width:318px;height:94px`);tl.fromTo(d,{y:50,opacity:0},{y:0,opacity:1,duration:.7,ease:'snap'},105.8+i*.12)});
 const z=el(s,'','position:absolute;inset:0;background:#000;z-index:99');tick(102.98,D1,t=>show(z,part(t,DUR-.7,DUR-.1)))}

})(...moved(4.5));

((tick,scene,inn,out,tl,clip,small)=>{
/* ═══ the rest of the app. the first scene again: the same phone, the same words' places, another thing in it ═══ */
{const s=scene(62.86,80.9,'none'),out2=(e,a)=>tl.to(e,{opacity:0,duration:.16},a);
 // the phone. what it shows is the picture in depth itself, cut to its glass; then the glass opens over everything
 const bz=el(s,'<svg width="1920" height="1080"><rect class="b" fill="none" stroke="#2c2c2e"/><rect class="i" x="897" y="84" width="126" height="36" rx="18" fill="#000"/></svg>','position:absolute;inset:0'),b=bz.querySelector('.b'),isl=bz.querySelector('.i');
 const foot=el(s,'<div style="position:absolute;left:0;right:0;bottom:0;height:120px;background:linear-gradient(180deg,rgba(0,0,0,0),rgba(0,0,0,.92) 62%)"></div><img src="a/pg/tabs.png" style="position:absolute;left:17px;bottom:12px;width:378px;border-radius:29px">','position:absolute;left:754px;top:70px;width:412px;height:940px;border-radius:58px;overflow:hidden');
 tick(62.86,79.05,t=>{const p=REST.phone(t),o=p.o,x=lerp(744,-260,o),y=lerp(60,-260,o),w=1920-2*x,h=1080-2*y,r=lerp(66,150,o),q=GL.cv.style;
  const cut=t>62.861&&o<1;q.clipPath=cut?`inset(${Math.max(0,y+10)}px ${Math.max(0,x+10)}px ${Math.max(0,y+10)}px ${Math.max(0,x+10)}px round ${r-8}px)`:'none';q.transform=cut?`translateY(${p.y}px)`:'none';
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
 FINGER(s,75.6,77.4,[[()=>[1180,1240],()=>[760,985],76.24,76.78,76.96,77.06]],tick);
 // the clock of the first scene, from the same minute
 const ck=el(s,'9:04','left:0;width:1920px;text-align:center;top:48px;font-size:196px;font-variant-numeric:tabular-nums;color:#fff','h');
 tick(76,79.2,t=>{const m=Math.round(15*part(t,REST.TO+.16,REST.TC+.04)),e=E.out(part(t,77.05,77.6));ck.textContent=`9:${String(4+m).padStart(2,'0')}`;show(ck,part(t,77.05,77.25)*(1-part(t,79,79.12)));tr(ck,`translateY(${(1-e)*-40}px)`)});
 const w3=H(s,'Fifteen minutes *went* *by.*',null,455,150,'color:#fff');inn(w3,79.0,{s:.08,d:.5});tl.to(w3,{opacity:0,duration:.22},80.66)}

})(...moved(4.5+10));

/* ═══ grain, and the clock ═══ */
{const c=document.createElement('canvas');c.id='grain';c.width=1200;c.height=750;const g=c.getContext('2d'),d=g.createImageData(1200,750),r=rnd(1);for(let i=0;i<d.data.length;i+=4){const v=r()*255;d.data[i]=d.data[i+1]=d.data[i+2]=v;d.data[i+3]=255}g.putImageData(d,0,0);film.appendChild(c)}
window.DUR=DUR;
const WARP=[[0,0],[15.5,15.5],[19.5,21.5],[26.5,29.5],[31,35.5],[999,1003.5]];window.seek=async(t0,k=0,n=1,M=6,shut=1/60)=>{const t=keys(...WARP)(Math.min(t0,DUR-.001)),wait=[];tl.seek(t,false);wait.push(GLS(Math.min(t0,DUR-.001),k,n,M,shut));for(const [d,a,b] of scenes)d.style.display=t>=a&&t<b?'block':'none';for(const q of ticks){const [a,b,f]=q,w=t<a?-1:t<b?0:1;if(w&&q.at===w)continue;q.at=w;const r=f(w<0?a:w?b-1e-4:t);if(r)wait.push(r)}
  const fr=Math.floor(t0*30+.001);document.getElementById('grain').style.transform=`translate(${(fr*97)%200-100}px,${(fr*61)%200-100}px)`;
  await Promise.all(wait);await Promise.all(clips.map(async c=>{if(t<c.a||t>=c.b)return;const n=Math.round(c.map(t));if(c.last===n)return;c.g.imageSmoothingQuality='high';c.g.drawImage(await frame(c.src?c.src(t):c.id,n),0,0,c.w,c.h);c.last=n}))};
window.ready=(async()=>{await Promise.all([document.fonts.load('600 40px Fraunces'),document.fonts.load('600 40px Figtree'),document.fonts.load('800 40px Figtree'),...[...document.images].map(i=>i.decode().catch(()=>{}))]);
 // every picture that is only a style's background or an image inside a scene is in the page already: they are decoded above
 DISC.load();await REST.load();
 const rings=[];for(let t=69.9,n=1;t<71.4;t+=.002){const c=CROWD.count(t);while(n<c){if(n<12||n%7===0)rings.push(+t.toFixed(3));n++}}
 window.TIMES={cat:CATK,dots:TRAP.DT,count:TRAP.CK,flips:TRAP.FLIP,rings}})();
