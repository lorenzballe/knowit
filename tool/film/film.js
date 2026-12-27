gsap.registerPlugin(CustomEase,DrawSVGPlugin,MotionPathPlugin);
CustomEase.create('snap','M0,0 C0.16,1 0.3,1 1,1');CustomEase.create('glide','M0,0 C0.2,0 0,1 1,1');
const DUR=71,film=document.getElementById('film'),tl=gsap.timeline({paused:true});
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
async function frame(id,n){const u=`clips/${id}/f${String(n).padStart(5,'0')}.jpg`;if(cache.has(u))return cache.get(u);const i=new Image();i.src=u;await i.decode();cache.set(u,i);if(cache.size>170)cache.delete(cache.keys().next().value);return i}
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
 const off=t=>{const u=Math.max(0,t-3.5);return 560*u+300*u**2.7};
 tick(3.2,6.02,async t=>{const z=lerp(1.63,.78,E.io(part(t,3.5,5.3)));tr(wall,`scale(${z}) rotate(${-5*E.io(part(t,3.6,5.4))}deg)`);const H=TH+G,w=[];cols.forEach(([x,c],j)=>{const n=c.length,T=n*H,dir=x%2?-1:1,s=off(t)*(1+.12*Math.sin(x*2.3))*dir;c.forEach((r,i)=>{let y=((i*H-s)%T+T)%T;if(y>T-H*1.6)y-=T;y-=H*1.0-(n-5)*H/2+(x?0:0);const X=x*(TW+G);tr(r,`translate(${X-TW/2}px,${y+TH/2-H*0}px)`);const vis=Math.abs(X*z)<1300&&Math.abs((y+TH)*z)<1150;show(r,vis?(x===0?1:part(t,3.5,3.75)):0);if(vis&&t>3.4)w.push(play(r,t))})});await Promise.all(w)});
 tick(0,8,t=>{show(ph,t<3.5?1:0);show(wall,t>=3.5&&t<6?1:0);show(glow,t<3.5?+glow.style.opacity:0)});
 const l=H(s1,'You opened',150,470,112),r=H(s1,'your phone.',1235,470,112);inn(l,.95,{s:.09});inn(r,1.2,{s:.09});tl.to([l,r],{opacity:0,duration:.2},3.3);
 const shd=el(s1,'','position:absolute;inset:0;background:radial-gradient(760px 330px at 960px 540px,rgba(0,0,0,.80),rgba(0,0,0,.5) 48%,rgba(0,0,0,0) 100%)');tick(0,8,t=>show(shd,part(t,3.6,4.1)*(t<6?1:0)));
 const ck=el(s1,'9:04','left:0;width:1920px;text-align:center;top:385px;font-size:270px;font-variant-numeric:tabular-nums;color:#fff','h');
 tick(0,8,t=>{const m=Math.round(60*Math.pow(part(t,4,5.85),1.25)),h=9+Math.floor((4+m)/60),mm=(4+m)%60;ck.textContent=`${h}:${String(mm).padStart(2,'0')}`;show(ck,t<6?E.o3(part(t,3.6,3.95)):0);tr(ck,`scale(${lerp(.8,1,E.out(part(t,3.6,4.3)))+.1*part(t,4,6)})`)});
 // two rings of films, turning against each other around the words
 const O=el(s1,'','position:absolute;left:0;top:0;width:1920px;height:1080px;perspective:2300px;opacity:0'),R=[-1,1].map(q=>{const g=el(O,'','position:absolute;left:960px;top:540px;width:0;height:0;transform-style:preserve-3d');return[q,g,[...Array(16)].map((_,i)=>reel(g,i*2+(q>0?17:4),236,'left:-118px;top:-210px;backface-visibility:visible',i%3===0))]});
 tick(5.9,8,async t=>{const w=[],e=E.out(part(t,5.95,7.1)),f=E.in(part(t,7.35,7.98));show(O,t<6?0:1);R.forEach(([q,g,c])=>{tr(g,`translateY(${q*(lerp(150,338,e))}px) rotateX(${-q*5}deg)`);c.forEach((r,i)=>{const a=i/16*360+q*((t-6)*34+90*(1-e)),z=Math.cos(a*Math.PI/180);tr(r,`translateY(${f*(1300+(i*137%500))}px) rotateY(${a}deg) translateZ(${lerp(500,900,e)}px) rotateY(${z<0?180:0}deg) rotateX(${f*60}deg)`);r.style.filter=`brightness(${lerp(.72,1.05,(z+1)/2)})`;if(t>=5.98)w.push(play(r,t))})});await Promise.all(w)});
 const l2=H(s1,'An hour *went* *by.*',null,455,150,'color:#fff');inn(l2,6.0,{s:.07,d:.5});tl.to(l2,{opacity:0,duration:.22},7.7)}

/* ═══ 2 · the question that has no answer ═══ */
const s2=scene(8,15.5);
{const a=H(s2,'Name one thing|you learned.',null,300,132);inn(a,8.1,{s:.1});tl.to(a,{opacity:0,y:-30,duration:.35,ease:'power2.in'},12.05);
 const cu=el(s2,'','position:absolute;left:957px;top:680px;width:6px;height:112px;background:#F2F1EC;border-radius:3px'),ln=el(s2,'','position:absolute;left:560px;top:812px;width:800px;height:3px;background:#3a3936;transform-origin:center');
 tick(8,15.5,t=>{show(cu,t>9.4&&t<12.1&&Math.floor((t-9.4)*1.9)%2===0?1:0);tr(ln,`scaleX(${E.out(part(t,9.2,10.2))*(1-E.io(part(t,11.9,12.4)))})`)});
 const b=typed(s2,'So we built an app|that makes you *think.*',null,400,132,12.4,14.3,15.5);
 // the cursor stays, the words go, and it opens into twenty colours
 tick(8,15.5,t=>show(b,t<12.35?0:1-part(t,15.3,15.48)))}

const SH=[
 ['space-corona-outshone','Space','What can you only see|when the Sun goes *dark?*',70,26,.24,.76],
 ['new-language','Language','Which animal hides|in the letter *A?*',[[0,64],[.3,82],[1.05,260],[1.25,266]],0,.235,.80],
 ['science-zero-g-smoke','Science','What shape is a flame|in *space?*',[[0,69],[.2,76],[.9,112],[1.25,150]],0,.30,.80],
 ['new-pop','Pop culture','Why did records|get *louder?*',[[0,80],[1.05,262],[1.25,270]],0,.235,.725],
 ['new-nature','Nature','How high can|a wave *climb?*',[[0,84],[1.05,266],[1.25,278]],0,.225,.80],
 ['maths-collatz-peak','Maths','How does 27 climb|higher than *Everest?*',[[0,140],[.95,226],[1.25,232]],0,.31,.80],
 ['new-music','Music','Why is a good piano|out of *tune?*',[[0,76],[1.25,280]],0,.235,.80],
 ['new-art','Art','How do oxen build|a *dome?*',[[0,80],[1.05,290],[1.25,306]],0,.235,.80],
 ['new-cinema','Cinema','',[[0,150],[.5,270]],0,.28,.665],
 ['economics-resource-curse-flask','Economics','',[[0,74],[.5,117]],0,.255,.635],
 ['human_body-radiation-breaks-dna','Human body','',[[0,96],[.5,150]],0,.225,.53],
 ['technology-eshima-rigid-frame','Technology','',[[0,154],[.32,176],[.5,186]],0,.33,.72],
 ['history-franklin-cannon-shutters','History','',[[0,64],[.12,67],[.5,78]],0,.22,.465],
 ['food-shark-fin-soup','Food','',58,26,.21,.65],
 ['medicine-eclipse-blind-spot','Medicine','',56,30,.23,.575],
 ['psychology-stranger-distance','Psychology','',[[0,76],[.4,106],[.5,111]],0,.215,.69],
 ['weird_facts-air-holds-you-up','Weird facts','',69,60,.20,.71],
 ['philosophy-zeno-4','Philosophy','',[[0,292],[.5,402]],0,.25,.69],
 ['sport-ancient-2','Sport','',78,40,.30,.74],
 ['life-jerks-dont-climb','Life','',[[0,72],[.5,128]],0,.172,.502]];
const IDS=["sport-ancient-2", "space-corona-outshone", "maths-knot-tricolorability", "medicine-eclipse-blind-spot", "food-shark-fin-soup", "weird_facts-air-holds-you-up", "weird_facts-covered-ferris-wheel", "weird_facts-marble-football-fields", "weird_facts-not-a-flamethrower", "food-estimated-weight-tolerance", "economics-hormuz-oil-cut", "economics-resource-curse-flask", "life-carving-cage-homes", "life-jerks-dont-climb", "space-gravity-delay", "space-graphene-space-elevator", "space-gps-relativity-clocks", "space-spin-magnetic-shield", "thinking-airport-tells", "thinking-eyes-dont-tell", "thinking-one-word", "thinking-random-end-cooperation", "thinking-weight-of-disproof", "psychology-stranger-distance", "psychology-gentle-slope-frame", "psychology-who-holds-wheel", "medicine-heart-period-doubling", "medicine-proton-precession-cone", "human_body-egg-breaks-spell", "human_body-love-survival-mechanism", "human_body-radiation-breaks-dna", "maths-collatz-peak", "maths-mercator-russia", "maths-windows-of-order", "nature-longest-straw", "nature-malaria-smell-trick", "history-ashgabat-carrara-marble", "history-ashgabat-star-symbol", "history-franklin-cannon-shutters", "history-greenland-compact", "history-kgb-pistolero-walk", "technology-centrifugal-clutch", "technology-backlash-pin-hole", "technology-eshima-rigid-frame", "technology-fastest-not-shortest", "technology-micromouse-diagonal-cut-15", "technology-rich-get-linked", "technology-xm42-flamethrower", "science-aseismic-fault-creep", "science-cold-laminar-flow-6", "science-glass-shatters-voice", "science-globe-inertia-tons", "science-globe-spin-inertia", "science-wave-base-depth", "science-zero-g-smoke", "space-bones-in-orbit", "space-frozen-horizon-light", "human_body-dream-switch", "technology-sky-airspace-blocks", "technology-yellow-button-anomaly", "new-art", "new-cinema", "new-music", "new-language", "new-pop", "new-nature"];
/* ═══ 3 · Astute: the cursor opens, and every colour is inside ═══ */
const TW20=SUB.map(s=>SH.find(x=>x[1]===s[1]));
const LEN={"space-red-moon-eclipse": 250, "food-shark-fin-soup": 223, "life-permanent-time-choice": 244, "human_body-dream-switch": 282, "medicine-eclipse-blind-spot": 260, "technology-yellow-button-anomaly": 273, "food-estimated-weight-mark": 247, "new-cinema": 400, "economics-gulf-idle-fleet": 195, "new-art": 429, "economics-resource-curse-flask": 158, "new-pop": 400, "weird_facts-air-holds-you-up": 264, "science-knotted-molecule": 247, "new-music": 414, "history-franklin-cannon-shutters": 214, "science-glass-fused-rock": 206, "nature-nacre-two-components": 194, "science-blue-aerogel": 202, "psychology-stroop-other-way": 264, "maths-collatz-peak": 331, "technology-sky-airspace-blocks": 211, "new-language": 400, "space-frozen-horizon-light": 178, "space-corona-outshone": 262, "language-lost-scripts-3": 247, "science-zero-g-smoke": 160, "life-jerks-dont-climb": 286, "music-piano-1": 316, "cinema-cgi-7": 250, "space-bones-in-orbit": 368, "new-nature": 400, "history-atmosphere-fusion-fire": 183, "psychology-stranger-distance": 155, "art-florence-5": 231, "human_body-radiation-breaks-dna": 286, "pop_culture-denim-6": 291, "philosophy-zeno-4": 523, "sport-ancient-2": 244, "technology-eshima-rigid-frame": 217, "nature-mariana-trench-depth": 188, "maths-knot-tricolorability": 220, "life-48-hour-shelter": 263, "weird_facts-skin-of-aerogel": 214};
const mapOf=(x,a)=>x[4]?t=>Math.min(LEN[x[0]],x[3]+Math.max(0,t-a)*x[4]):t=>keys(...x[3])(t-a);
const s3=scene(15.5,23.5);
{const bar=el(s3,'','position:absolute;left:957px;top:540px;width:6px;height:112px;margin-top:-56px;background:#fff;border-radius:3px;box-shadow:0 0 60px 8px #fff');tick(15.5,16.2,t=>{tr(bar,`scale(${1+2.5*part(t,15.75,15.95)},${lerp(1,11,E.io(part(t,15.5,15.85)))})`);show(bar,t<15.95?1:0)});
 // the bands open from the line, stand as a full rainbow, then turn like blinds
 bands(s3,(t,i)=>{const e=E.io(part(t,15.85,16.4)),c=lerp(960,i*96,e),w=lerp(.02,1,e);const d=16.95+i*.028,v=E.io(part(t,d,d+.42));const wv=.0;return[0,1,c+48*v*1,w*(1-v)]},15.85,18.2,40);
 const O=el(s3,'','position:absolute;left:0;top:0;width:1920px;height:1080px;perspective:3200px'),g=el(O,'','position:absolute;left:960px;top:520px;width:0;height:0;transform-style:preserve-3d');
 const cs=TW20.map((x,i)=>{const d=small(g,x[0],16.9,21.4,t=>mapOf(x,17.2+(i%5)*.2)(t),'left:-130px;top:-215px;width:260px;height:430px;border-radius:26px');return d});
 const nm=el(s3,[...'Astute'].map(c=>`<span class="w" style="margin:0">${c}</span>`).join(''),'left:0;width:1920px;text-align:center;top:345px;font-size:360px;letter-spacing:-.045em;color:#fff;z-index:20','h');
 g.append(nm);nm.style.cssText+=';left:-960px;top:-255px';
 tl.fromTo(nm.querySelectorAll('.w'),{y:200,opacity:0},{y:0,opacity:1,duration:.8,ease:'snap',stagger:.05},17.75);tl.to(nm.querySelectorAll('.w'),{y:-90,opacity:0,duration:.35,ease:'power2.in',stagger:.02},20.15);
 const PICK=[0,4,7,11,16];// the five that come forward
 tick(16.9,23.5,t=>{const e=E.out(part(t,16.9,18.6)),h=E.io(part(t,20.3,21.1));tr(g,`rotateX(${-15*(1-h)}deg)`);nm.style.transform=`rotateX(${15*(1-h)}deg)`;
  cs.forEach((d,i)=>{const a=i/20*360+(t-17)*26+70*(1-e),r=lerp(1700,1040,e),A=a*Math.PI/180,x=Math.sin(A)*r,z=Math.cos(A)*r,p=PICK.indexOf(i);const w=((a+180)%360+360)%360-180;
   if(p<0){tr(d,`translate3d(${x*(1+h*1.6)}px,0,${z}px) rotateY(${w+(z<0&&h<.02?180:0)}deg)`);show(d,1-part(t,20.3,20.7))}
   else tr(d,`translate3d(${lerp(x,(p-2)*368,h)}px,${lerp(0,128,h)}px,${lerp(z,0,h)}px) rotateY(${lerp(w,0,h)+(z<0&&h<.02?180:0)}deg) scale(${lerp(1,1.33,h)})`);
   d.style.filter=`brightness(${lerp(lerp(.5,1,part(z,-900,500)),1,p<0?0:h)})`})});
 // the five keep playing after the ring has gone
 PICK.forEach((i,p)=>{const x=TW20[i],c=clips.find(c=>c.c===cs[i].firstChild);c.b=23.5;c.map=t=>t<20.9?mapOf(x,17.2+(i%5)*.2)(t):Math.max(mapOf(x,17.2+(i%5)*.2)(t),mapOf(x,20.9+p*.12)(t))});
 const ii=H(s3,'Introducing',null,74,60,'font-family:Figtree;letter-spacing:-.01em;z-index:21;color:#fff');inn(ii,17.5);out(ii,20.1);
 const q=H(s3,'*Five* questions a day.',null,72,128,'z-index:22');inn(q,20.65,{s:.06});tl.to(q,{opacity:0,y:-30,duration:.25},22.0);
 const q2=H(s3,'A *sharper* mind for life.',null,72,128,'z-index:22');inn(q2,22.05,{s:.06});sweep(s3,23.5)}

/* ═══ 4 · what a card does to you ═══ */
const DO=[['psychology-stroop-other-way','Take a|*guess.*',[[0,66],[.55,78],[1.5,98]],'#FFE600',INK],['maths-knot-tricolorability','Play|*with* *it.*',[[0,60],[.45,66],[1.15,88],[1.5,100]],'#FF00A8','#fff'],['life-48-hour-shelter','Be|*wrong.*',[[0,86],[1.3,158],[1.5,166]],'#2B5CFF','#fff'],['technology-sky-airspace-blocks','Feel it|*click.*',[[0,58],[.45,69],[1.5,92]],'#FF7A1A',INK]];
const s4=scene(23.5,29.5,DO[0][3]);
DO.forEach(([id,q,m,bg,ink],i)=>{const a=23.5+i*1.5,b=a+1.5,s=el(s4,'',`position:absolute;inset:0;background:${bg};overflow:hidden`);
 tick(23.5,29.5,t=>{s.style.display=t>=a-.02&&t<b+.35?'block':'none';s.style.clipPath=i?`inset(${100*(1-E.io(part(t,a-.02,a+.33)))}% 0 0 0)`:'none'});
 const box=el(s,'','position:absolute;inset:0;perspective:2400px'),c=clip(box,id,a-.05,b+.35,t=>keys(...m)(t-a),'left:1090px;top:42px;width:602px;height:997px;border-radius:58px;box-shadow:0 40px 120px rgba(0,0,0,.35)');
 tick(23.5,29.5,t=>{const e=E.out(part(t,a,a+.75)),u=part(t,a,b);tr(c,`translateY(${(1-e)*900}px) rotateY(${lerp(-38,-9,e)+u*6}deg) rotateZ(${lerp(9,2.500,e)-u*1.5}deg) scale(${1+.03*u})`)});
 const h=H(s,q,130,300,230,`color:${ink};line-height:.98`);inn(h,a+.08,{d:.5,s:.07,y:130})});
sweep(s4,29.5,-1);

/* ═══ 5 · what it is for ═══ */
const s5=scene(29.5,35.5);
{const rows=[...Array(9)].map((_,j)=>{const d=el(s5,'more facts '.repeat(16),`position:absolute;top:${-18+j*124}px;left:0;white-space:nowrap;font:600 118px/1 Fraunces;letter-spacing:-.03em;color:${SUB[(j*2+1)%20][2]}`);tick(29.5,31.1,t=>{tr(d,`translateX(${-900+(j%2?1:-1)*(t-29.5)*520}px)`);show(d,.9-.62*part(t,30.1,30.3))});return d});
 const sh=el(s5,'','position:absolute;inset:0;background:radial-gradient(1000px 380px at 960px 540px,#000 30%,rgba(0,0,0,0))');tick(29.5,31.1,t=>show(sh,part(t,30.1,30.3)));
 const a=H(s5,'Not more facts.',null,435,210);inn(a,30.1,{s:.07,d:.4});tick(29.5,35.5,t=>{const v=t<31;rows.forEach(r=>r.style.display=v?'block':'none');show(a,v?1:0);sh.style.display=v?'block':'none'});
 // clearer: a blur of colour that comes into focus
 const b=el(s5,'','position:absolute;inset:0;background:#000');const r=rnd(5),dots=SUB.map((c,i)=>{const d=el(b,'',`position:absolute;width:420px;height:420px;border-radius:50%;background:${c[2]};mix-blend-mode:screen`);return[d,r()*1900-200,r()*1100-200]});
 const h=H(b,'Think *clearer.*',null,410,250);tick(29.5,35.5,t=>{b.style.display=t>=31&&t<32.25?'block':'none';const e=E.io(part(t,31.05,31.75));dots.forEach(([d,x,y],i)=>{const an=i/20*6.283+t;tr(d,`translate(${lerp(x,750+Math.cos(an)*820,e)}px,${lerp(y,330+Math.sin(an)*470,e)}px) scale(${lerp(1.5,.05,e)})`);d.style.filter=`blur(${lerp(60,0,e)}px)`});h.style.filter=`blur(${lerp(46,0,e)}px)`;tr(h,`scale(${lerp(1.22,1,e)+.03*part(t,31.7,32.25)})`)});
 // better: one side, then the other
 const c=el(s5,'','position:absolute;inset:0'),L=el(c,'','position:absolute;left:0;top:0;width:960px;height:1080px;background:#F2F1EC;overflow:hidden'),R=el(c,'','position:absolute;left:960px;top:0;width:960px;height:1080px;background:#00D451;overflow:hidden');
 el(L,'Decide',`right:34px;top:410px;font-size:250px;color:${INK}`,'h');const bt=el(R,'better.',`left:34px;top:410px;font-size:250px;color:${INK}`,'h');
 tick(29.5,35.5,t=>{c.style.display=t>=32.25&&t<33.5?'block':'none';const e=E.out(part(t,32.25,32.8));tr(L,`translateY(${-(1-e)*1080}px)`);tr(R,`translateY(${(1-e)*1080}px)`);const g=E.io(part(t,33.0,33.5));L.style.width=960*(1-g)+'px';R.style.left=960*(1-g)+'px';R.style.width=960+960*g+'px'});
 // sharper: a cut that closes
 const d=el(s5,'','position:absolute;inset:0;background:#000');const mk=(p,cl)=>{const q=el(p,'A sharper you.','left:0;width:1920px;text-align:center;top:395px;font-size:270px;padding:20px 0 50px','h');rainbow(q,'background-size:1500px 100%;background-position:210px 0;');q.style.clipPath=cl;return q};
 const u1=mk(d,'polygon(0 0,100% 0,100% 30%,0 74%)'),u2=mk(d,'polygon(0 74%,100% 30%,100% 100%,0 100%)');const li=el(d,'','position:absolute;left:-400px;top:556px;width:2720px;height:6px;background:#fff;box-shadow:0 0 40px 6px #fff');
 tick(29.5,35.5,t=>{d.style.display=t>=33.5?'block':'none';const e=E.out(part(t,33.9,34.35)),k=1-part(t,33.5,33.62);tr(u1,`translate(${lerp(-150,0,e)}px,${lerp(-64,0,e)}px)`);tr(u2,`translate(${lerp(150,0,e)}px,${lerp(64,0,e)}px)`);const s=E.io(part(t,33.55,33.95));tr(li,`rotate(-4.400deg) translateX(${lerp(-2700,0,s)}px)`);show(li,1-part(t,33.95,34.3));const m=lerp(0,-900,part(t,33.5,35.5));u1.style.backgroundPosition=u2.style.backgroundPosition=m+'px 0'})
 ;sweep(s5,35.5)}

/* ═══ 6 · twenty subjects, twenty whole cards ═══ */
const s6=scene(35.5,49.5);const CUT=[];
{let T=35.5;const at=SH.map((_,i)=>{const a=T;T+=i<8?1:.5;CUT.push(a);return a});const P=t=>{let v=0;at.forEach((a,i)=>{if(i)v+=E.glide(part(t,a-.16,a+(i<8?.44:.24)))});return v};
 const G=el(s6,'','position:absolute;left:0;top:0;width:1920px;height:1080px');
 const box=el(s6,'','position:absolute;left:0;top:0;width:1920px;height:1080px;perspective:2000px'),g=el(box,'','position:absolute;left:960px;top:462px;width:0;height:0;transform-style:preserve-3d');
 const col=x=>SUB.find(s=>s[1]===x[1])[2];
 const cs=SH.map((x,i)=>{const a=at[i],m=mapOf(x,a),c=clip(g,x[0],a-1.3,a+(i<8?1.9:1.4),m,'left:-256px;top:-424px;width:512px;height:848px;border-radius:50px;box-shadow:0 30px 90px rgba(0,0,0,.6)'),K=clips[clips.length-1];if(i>16)clips.push({...K,a:35.5,b:38.6,map:()=>m(a)});if(i<3)clips.push({...K,a:46.6,b:49.5,map:()=>m(a+1)});return[c,x,K]});
 const lab=SH.map((x,i)=>{const S=SUB.find(s=>s[1]===x[1]);return el(s6,`${icon(x[1],74,S[2],2.1).replace('class="ic"','style="position:static"')}<span>${x[1]}</span>`,'position:absolute;left:0;width:1920px;top:918px;display:flex;justify-content:center;align-items:center;gap:24px;font:600 88px/1.1 Fraunces;letter-spacing:-.03em;color:#fff')});
 const pips=SH.map((x,i)=>el(s6,'',`position:absolute;left:${400+i*56.500}px;top:1042px;width:46px;height:10px;border-radius:5px;background:${col(x)}`));
 tick(35.5,49.5,t=>{const u=P(t),n=Math.round(u);const k=Math.min(18,Math.floor(u)),c=gsap.utils.interpolate(col(SH[k]),col(SH[k+1]),u-k);G.style.background=`radial-gradient(1250px 820px at 960px 470px,${c},transparent)`;show(G,.62);const e=E.out(part(t,35.5,36.3));
  cs.forEach(([d,x,K],i)=>{const q=i-u+(u<3&&i>16?-20:u>16&&i<3?20:0),a=Math.abs(q),s=Math.sign(q);if(a>3.4){d.style.display='none';return}d.style.display='block';const X=s*(Math.min(a,1)*545+Math.max(0,a-1)*330);tr(d,`translate3d(${X}px,${(1-e)*(700+a*200)}px,${-Math.min(a,1)*330-Math.max(0,a-1)*190}px) rotateY(${-s*Math.min(a,1)*36}deg)`);d.style.filter=`brightness(${lerp(1,.62,Math.min(1,a/2))})`;d.style.zIndex=50-Math.round(a*10)});
  lab.forEach((l,i)=>{const q=i-u,a=Math.abs(q);show(l,cl(1-a*2.2));tr(l,`translateX(${q*420}px)`)});pips.forEach((p,i)=>{const o=i<=n?1:.22;show(p,o);tr(p,`scaleY(${i===n?1.8:1})`)})})}

/* ═══ 7 · the wall ═══ */
const s9=scene(49.5,54);
{const ids=IDS.filter(x=>x!=='space-bones-in-orbit');
 const pl=el(s9,'','position:absolute;left:0;top:0;width:1920px;height:1080px;perspective:1900px');const G=el(pl,'','position:absolute;left:960px;top:540px;width:0;height:0;transform-style:preserve-3d');const CW=300,CHH=497,P=28,cols=[];
 for(let x=0;x<9;x++){const col=el(G,'',`position:absolute;left:${(x-4.5)*(CW+P)}px;top:-1600px;width:${CW}px`);for(let y=0;y<7;y++){const id=ids[(x*23+y*7)%ids.length];col.innerHTML+=`<img src="a/w/${id}_${(x+y)%3?'a':'b'}.jpg" style="display:block;width:${CW}px;height:${CHH}px;border-radius:30px;margin-bottom:${P}px">`}cols.push([col,[...col.children]])}
 tick(49.5,54,t=>{const e=E.out(part(t,49.5,51.2)),u=t-49.5;cols.forEach(([c,im],x)=>{tr(c,`translateY(${(x%2?-1:1)*(u*95-200)+(1-e)*(x%2?900:-900)}px)`);im.forEach((q,y)=>{const w=Math.abs((x+y)-(t-50.2)*8.500);q.style.filter=`brightness(${lerp(1.35,lerp(1,.86,part(t,50.1,50.6)),cl(w/2.200))})`})});tr(G,`translateZ(${lerp(900,-220,e)-u*30}px) rotateX(${lerp(46,24,e)}deg) rotateZ(${lerp(-26,-12,e)+u*.8}deg)`)});
 const v=el(s9,'','position:absolute;inset:0;background:radial-gradient(900px 400px at 960px 540px,rgba(0,0,0,.86),rgba(0,0,0,.6) 50%,rgba(0,0,0,0) 100%)');tick(49.5,54,t=>show(v,part(t,50.2,50.7)));
 const a=H(s9,'Twenty subjects.|*One* sharp mind.',null,372,162);inn(a,50.4,{s:.08});sweep(s9,54,-1)}

/* ═══ 8 · the rest of the app, on a real phone, on a full page of colour ═══ */
const PH=[['app-explore','Take today’s|*challenge.*','The same five for everyone.','#FF7A1A',INK],['app-news','Read the news|and the *why.*','Not just what happened.','#2B5CFF','#fff'],['app-journey','Watch your|mind *grow.*','Skill by skill, week by week.','#00D451',INK]];
const s10=scene(54,60.75,PH[0][3]);
PH.forEach(([img,q,sub,bg,ink],i)=>{const a=54+i*2.25,b=a+2.25,s=el(s10,'',`position:absolute;inset:0;overflow:hidden;background:radial-gradient(900px 800px at 1330px 540px,rgba(255,255,255,.3),transparent),${bg}`);
 tick(54,60.75,t=>{s.style.display=t>=a-.02&&t<b+.4?'block':'none';s.style.clipPath=i?`circle(${1500*E.io(part(t,a-.02,a+.4))}px at 1330px 540px)`:'none'});
 const P=phone(s);P.o.style.left='1110px';P.o.style.top='70px';P.sn.innerHTML=`<img src="a/${img}.webp" style="width:412px;height:auto;left:0;top:0">`;P.o.style.transformOrigin='50% 40%';
 tick(54,60.75,t=>{if(t<a-.05||t>b+.4)return;const e=E.out(part(t,a,a+1.0)),u=part(t,a,b);tr(P.o,`translate(${(1-e)*300}px,${lerp(700,250,e)-u*90}px) scale(1.62)`);tr(P.ph,`rotateY(${lerp(-42,-13,e)+u*5}deg) rotateX(${lerp(14,5,e)}deg)`)});
 const h=H(s,q,130,372,136,`color:${ink}`);inn(h,a+.1,{s:.05,d:.6});const z=H(s,sub,138,690,48,`font-family:Figtree;font-weight:600;letter-spacing:-.01em;color:${ink}`);inn(z,a+.4,{s:.03});z.style.opacity=.8});
sweep(s10,60.75);

/* ═══ 9 · the same question, answered ═══ */
const s11=scene(60.75,DUR+1);
{const a=H(s11,'So. Name one thing|you *learned.*',null,190,112,'color:#a5a39a');inn(a,60.95,{s:.06});
 const ln=el(s11,'','position:absolute;left:260px;top:712px;width:1400px;height:4px;background:#3a3936;transform-origin:center');tick(60.75,DUR+1,t=>{const k=E.io(part(t,63.6,64.1));tr(ln,`scaleX(${E.out(part(t,61.3,62))})`);ln.style.background=k?`linear-gradient(90deg,${RB.split(',').map((c,i)=>`${c}`).join(',')})`:'#3a3936';show(ln,t<64.75?1:0)});
 const b=typed(s11,'The letter A was once an ox.',null,578,96,61.9,63.35,66);tick(60.75,DUR+1,t=>show(b,t<61.85||t>64.75?0:1));
 const c=H(s11,'See? *Sharper* already.',null,780,72,'color:#F2F1EC');inn(c,63.7);
 // the rainbow closes over it and opens on the name
 bands(s11,(t,i)=>{const o=Math.abs(i-9.5)*.018,u=E.io(part(t,64.4+(.17-o),64.78+(.17-o))),v=E.io(part(t,65.05+o,65.5+o));return[i%2?(v?0:1-u):(v?v:0),v?1-v:u,i*96,1]},64.4,65.9,80);
 tick(60.75,DUR+1,t=>{const v=t<65?1:0;for(const x of[a,c])x.style.visibility=v?'visible':'hidden'});
 const au=el(s11,'',`position:absolute;left:460px;top:-180px;width:1000px;height:1000px;filter:blur(100px);background:conic-gradient(from 0deg,${RB},#FFE600);border-radius:50%`);tick(60.75,DUR+1,t=>{show(au,t<65?0:.42*E.out(part(t,65.3,66.8)));tr(au,`scale(${lerp(.5,.8,E.out(part(t,65.3,67)))}) rotate(${(t-65)*14}deg)`)});
 const w=wheel(s11);tick(60.75,DUR+1,t=>{w.d.style.display=t<65?'none':'block';Object.assign(w.st,{open:part(t,65.1,66.2),ring:part(t,65.9,67),spin:.3*Math.max(0,t-66.3),s:1.7,R:200,A:part(t,65.05,65.3)});w.d.style.top='320px';w.put()});
 const n=H(s11,'Astute',null,560,170);inn(n,65.75);const l=H(s11,'Don’t just be sure. *Be* *astute.*',null,768,60,'color:#e4e2da');inn(l,66.4,{s:.05});
 const g=el(s11,'<svg width="38" height="42" viewBox="0 0 38 42" style="position:static"><path d="M3 2.500v37L22 21z" fill="#00D2FF"/><path d="M3 2.500L22 21l6-6z" fill="#00F076"/><path d="M3 39.500L22 21l6 6z" fill="#FF3A44"/><path d="M28 15l7 4.300c1.400.9 1.400 2.500 0 3.400L28 27l-6-6z" fill="#FFD500"/></svg><span>Free on Google Play</span>','position:absolute;left:740px;top:894px;width:440px;height:96px;gap:18px;background:#F2F1EC;color:#10100c;font-size:36px','pill');tl.fromTo(g,{y:60,opacity:0,scale:.9},{y:0,opacity:1,scale:1,duration:.7,ease:'snap'},67);
 const k=el(s11,'','position:absolute;inset:0;background:#000;z-index:99');tick(60.75,DUR+1,t=>show(k,part(t,70.4,70.95)))}

/* ═══ grain, and the clock ═══ */
{const c=document.createElement('canvas');c.id='grain';c.width=1200;c.height=750;const g=c.getContext('2d'),d=g.createImageData(1200,750),r=rnd(1);for(let i=0;i<d.data.length;i+=4){const v=r()*255;d.data[i]=d.data[i+1]=d.data[i+2]=v;d.data[i+3]=255}g.putImageData(d,0,0);film.appendChild(c)}
window.DUR=DUR;
window.seek=async t=>{const wait=[];tl.seek(Math.min(t,DUR-.001),false);for(const [d,a,b] of scenes)d.style.display=t>=a&&t<b?'block':'none';for(const k of ticks){const [a,b,f]=k,w=t<a?-1:t<b?0:1;if(w&&k.at===w)continue;k.at=w;const r=f(w<0?a:w?b-1e-4:t);if(r)wait.push(r)}
  const fr=Math.floor(t*30+.001);document.getElementById('grain').style.transform=`translate(${(fr*97)%200-100}px,${(fr*61)%200-100}px)`;
  await Promise.all(wait);await Promise.all(clips.map(async c=>{if(t<c.a||t>=c.b)return;const n=Math.round(c.map(t));if(c.last===n)return;c.g.imageSmoothingQuality='high';c.g.drawImage(await frame(c.src?c.src(t):c.id,n),0,0,c.w,c.h);c.last=n}))};
window.ready=Promise.all([document.fonts.load('600 40px Fraunces'),document.fonts.load('600 40px Figtree'),...[...document.images].map(i=>i.decode().catch(()=>{}))]);
