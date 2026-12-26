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
async function frame(id,n){const u=`clips/${id}/f${String(n).padStart(5,'0')}.jpg`;if(cache.has(u))return cache.get(u);const i=new Image();i.src=u;await i.decode();cache.set(u,i);if(cache.size>14)cache.delete(cache.keys().next().value);return i}
const keys=(...k)=>t=>{if(t<=k[0][0])return k[0][1];for(let i=1;i<k.length;i++)if(t<k[i][0])return lerp(k[i-1][1],k[i][1],(t-k[i-1][0])/(k[i][0]-k[i-1][0]));return k[k.length-1][1]};
const show=(e,o)=>e.style.opacity=o,tr=(e,s)=>e.style.transform=s;
// words typed by hand, with the cursor after them
function typed(p,txt,x,y,size,a,b,end,css='',cur='#fff'){const chars=[...txt];const d=el(p,'',`${x===null?'left:0;width:1920px;text-align:center;':`left:${x}px;`}top:${y}px;font-size:${size}px;${css}`,'h');
  tick(a,end,t=>{const n=Math.round(part(t,a,b)*chars.length);let s='',em=false;chars.forEach((c,i)=>{if(i===n)s+='<b class="cu"></b>';if(c==='*'){em=!em;s+=em?'<i>':'</i>';return}if(c==='|'){s+='<br>';return}s+=i<n?c:`<span style="opacity:0">${c}</span>`});if(n>=chars.length)s+='<b class="cu"></b>';d.innerHTML=s;const c=d.querySelector('.cu');c.style.background=cur;c.style.opacity=t>b+.1&&Math.floor((t-b)*2)%2?0:1});return d}

/* ═══ 1 · an hour of scrolling, all in grey ═══ */
const s1=scene(0,8);
// posts nobody will remember: soft grey pictures with nothing real in them
const POST=[...Array(18)].map((_,k)=>{const c=document.createElement('canvas');c.width=300;c.height=530;const g=c.getContext('2d'),r=rnd(40+k*7);const L=v=>`rgb(${v},${v},${v+3})`;const bg=g.createLinearGradient(0,0,k%2*200,530),a=30+r()*70,b=20+r()*110;bg.addColorStop(0,L(a|0));bg.addColorStop(1,L(b|0));g.fillStyle=bg;g.fillRect(0,0,300,530);
  const T=k%6;if(T===0){const y=200+r()*80;const q=g.createRadialGradient(150+r()*60,y,4,170,y,150);q.addColorStop(0,'#eee');q.addColorStop(.16,'#cfcfd2');q.addColorStop(.2,'rgba(190,190,195,.35)');q.addColorStop(1,'rgba(120,120,125,0)');g.fillStyle=q;g.fillRect(0,0,300,530);for(let j=0;j<4;j++){g.fillStyle=L(86-j*19);g.beginPath();g.moveTo(0,530);let yy=310+j*46;for(let x=0;x<=300;x+=25){g.lineTo(x,yy+Math.sin(x*.02+j*2+k)*22+r()*24)}g.lineTo(300,530);g.fill()}}
  if(T===1)for(let j=0;j<26;j++){const x=r()*300,y=r()*530,R=12+r()*46,q=g.createRadialGradient(x-R*.3,y-R*.3,1,x,y,R);const v=90+r()*150|0;q.addColorStop(0,L(v));q.addColorStop(1,L(v*.32|0));g.fillStyle=q;g.beginPath();g.arc(x,y,R,0,7);g.fill()}
  if(T===2){for(let j=0;j<34;j++){g.strokeStyle=`rgba(${190-j*4},${190-j*4},${196-j*4},.75)`;g.lineWidth=7;g.beginPath();for(let x=-10;x<=310;x+=8)g.lineTo(x,40+j*15+Math.sin(x*.018+j*.23+k)*34);g.stroke()}}
  if(T===3){for(let j=0;j<9;j++){const w=22+r()*30,x=j*34,h=120+r()*290;g.fillStyle=L(44+r()*70|0);g.fillRect(x,530-h,w+12,h);g.fillStyle='rgba(235,235,238,.55)';for(let y=540-h;y<520;y+=17)for(let xx=x+6;xx<x+w;xx+=11)if(r()>.55)g.fillRect(xx,y,5,8)}}
  if(T===4){const q=g.createRadialGradient(150,235,8,150,235,140);q.addColorStop(0,'#26262a');q.addColorStop(.42,'#3d3d42');q.addColorStop(.46,'#e6e6e8');q.addColorStop(.62,'#b7b7bb');q.addColorStop(.66,'rgba(70,70,74,.7)');q.addColorStop(1,'rgba(20,20,22,0)');g.fillStyle=q;g.fillRect(0,0,300,530)}
  if(T===5){g.strokeStyle='#dcdce0';g.lineWidth=5;g.lineJoin='round';g.beginPath();let y=400;for(let x=0;x<=300;x+=14){y+=(r()-.58)*46;g.lineTo(x,y)}g.stroke();g.lineTo(300,530);g.lineTo(0,530);g.fillStyle='rgba(220,220,225,.14)';g.fill()}
  const sh=g.createLinearGradient(0,360,0,530);sh.addColorStop(0,'rgba(0,0,0,0)');sh.addColorStop(1,'rgba(0,0,0,.75)');g.fillStyle=sh;g.fillRect(0,0,300,530);g.fillStyle='rgba(255,255,255,.8)';g.beginPath();g.arc(30,474,12,0,7);g.fill();g.fillRect(50,464,80+r()*50,7);g.fillStyle='rgba(255,255,255,.4)';g.fillRect(50,480,120+r()*70,6);g.fillRect(18,504,190,6);
  g.fillStyle='rgba(255,255,255,.85)';for(let j=0;j<3;j++){const y=270+j*58;if(j===0){g.beginPath();g.moveTo(273,y+10);g.bezierCurveTo(252,y-4,262,y-16,273,y-6);g.bezierCurveTo(284,y-16,294,y-4,273,y+10);g.fill()}else if(j===1){g.beginPath();g.arc(273,y,10,0,7);g.fill()}else{g.beginPath();g.moveTo(263,y+8);g.lineTo(284,y);g.lineTo(263,y-8);g.fill()}g.fillRect(264,y+17,18,4)}
  return c});
{const c=el(s1,'<canvas width="1920" height="1080" style="position:absolute;left:0;top:0"></canvas>','position:absolute;inset:0').firstChild,g=c.getContext('2d');
 const off=t=>{const u=Math.max(0,t-1.9);return u<.9?0:620*(Math.pow(u-.9,1)*.9+Math.pow(u-.9,3)*.72)};
 tick(0,8,t=>{g.fillStyle='#000';g.fillRect(0,0,1920,1080);if(t<1.7)return;const z=lerp(1.62,.72,E.io(part(t,2.3,6.6))),A=E.o3(part(t,1.7,2.2))*lerp(1,.85,part(t,3,6.4));const W=300*z,gap=26*z,H=530*z,S=off(t),HH=H+gap;
  for(let q=-7;q<=7;q++){const ap=q===0?1:part(t,2.7+Math.abs(q)*.17,3.2+Math.abs(q)*.17);if(!ap)continue;const x=960+q*(W+gap)-W/2;const s=S*(1+.16*Math.sin(q*2.3))+(q?q*q*97:0),first=Math.floor((s-700)/ HH*1),n0=Math.floor((s-540-H)/HH);
   for(let i=n0;i<n0+Math.ceil(1080/HH)+3;i++){const y=540-H/2+i*HH-s;if(y>1100||y<-H-20)continue;g.globalAlpha=A*ap;g.save();g.beginPath();g.roundRect(x,y,W,H,26*z);g.clip();g.drawImage(POST[(((i*7+q*5)%18)+18)%18],x,y,W,H);g.restore()}}
  g.globalAlpha=1;const v=g.createRadialGradient(960,540,120,960,540,1050);v.addColorStop(0,'rgba(0,0,0,'+.6*part(t,2.8,4)+')');v.addColorStop(.55,'rgba(0,0,0,.25)');v.addColorStop(1,'rgba(0,0,0,.85)');g.fillStyle=v;g.fillRect(0,0,1920,1080)});
 const ck=el(s1,'9:04','left:0;width:1920px;text-align:center;top:392px;font-size:240px;font-variant-numeric:tabular-nums','h');
 tick(0,8,t=>{const m=Math.round(60*Math.pow(part(t,2.8,6.7),1.35)),h=9+Math.floor((4+m)/60),mm=(4+m)%60;ck.textContent=`${h}:${String(mm).padStart(2,'0')}`;show(ck,E.o3(part(t,.35,.9)));tr(ck,`scale(${lerp(.9,1,E.out(part(t,.35,1.3)))*lerp(1,1.12,part(t,2.8,7.3))})`)});
 const l=H(s1,'You opened your phone.',null,250,64,'color:#c9c8c3');inn(l,.7,{s:.06});out(l,2.35);
 const l2=H(s1,'An hour *went* *by.*',null,250,64,'color:#fff');inn(l2,5.3,{s:.08});
 const k=el(s1,'','inset:0;position:absolute;background:#000');tick(0,8,t=>show(k,t>7.45?1:0))}

/* ═══ 2 · the question that has no answer ═══ */
const s2=scene(8,17.5);
{const a=H(s2,'Name one thing|you learned.',null,300,132);inn(a,8.1,{s:.1});tl.to(a,{opacity:0,y:-30,duration:.35,ease:'power2.in'},12.05);
 const cu=el(s2,'','position:absolute;left:957px;top:680px;width:6px;height:112px;background:#F2F1EC;border-radius:3px'),ln=el(s2,'','position:absolute;left:560px;top:812px;width:800px;height:3px;background:#3a3936;transform-origin:center');
 tick(8,17.5,t=>{show(cu,t>9.4&&t<12.1&&Math.floor((t-9.4)*1.9)%2===0?1:0);tr(ln,`scaleX(${E.out(part(t,9.2,10.2))*(1-E.io(part(t,11.9,12.4)))})`)});
 const b=typed(s2,'So we built an app|that makes you *think.*',null,400,132,12.4,14.5,17.5);
 // the cursor stays, the words go, and it opens into twenty colours
 tick(8,17.5,t=>show(b,t<12.35?0:1-part(t,15.45,15.75)))}

/* ═══ 3 · Astute ═══ */
const s3=scene(15.8,22.5);
{const w=wheel(s3);tick(15.8,22.5,t=>{Object.assign(w.st,{open:part(t,15.8,17.3),ring:part(t,17.1,18.6),spin:.35*(t-17)*part(t,17,19),s:lerp(2.2,2.6,E.out(part(t,15.8,17))),R:lerp(300,1500,E.io(part(t,19.0,20.1))),A:part(t,15.8,16.1)*(1-part(t,18.95,19.25)),cs:lerp(1,4.4,E.io(part(t,19.0,20.1))),thin:1-part(t,19,19.8)});w.put()});
 const fl=el(s3,'','position:absolute;left:-200px;top:-200px;width:2320px;height:2320px;margin-top:-420px;border-radius:50%;background:#F2F1EC');tick(15.8,22.5,t=>tr(fl,`scale(${1.35*E.io(part(t,19.05,19.85))})`));
 const n=el(s3,[...'Astute'].map(c=>`<span class="w" style="margin:0">${c}</span>`).join(''),`left:0;width:1920px;text-align:center;top:350px;font-size:330px;color:${INK};letter-spacing:-.045em`,'h');tl.fromTo(n.querySelectorAll('.w'),{y:260,opacity:0,rotationX:-60,transformPerspective:1200},{y:0,opacity:1,rotationX:0,duration:.9,ease:'snap',stagger:.055},19.55);
 const i=H(s3,'Introducing',null,268,54,'color:#77756c;font-family:Figtree;letter-spacing:-.01em');inn(i,19.45);
 const u=H(s3,'Five questions a day.|For a *better* mind.',null,770,66,`color:${INK}`);inn(u,20.5,{s:.06})}

/* ═══ 4 · think: the puzzle, played by whoever is watching ═══ */
const s4=scene(22.5,39.5,CREAM);
{const T=(n,x,y,s,bg=INK,fg=CREAM)=>el(s4,`<span style="position:relative;top:-.03em">${n}</span>`,`position:absolute;left:${x-s/2}px;top:${y-s/2}px;width:${s}px;height:${s}px;border-radius:${s*.22}px;background:${bg};color:${fg};display:flex;align-items:center;justify-content:center;font:600 ${s*.52}px Fraunces;letter-spacing:-.04em`);
 const a=H(s4,'Try *one.*',null,440,190,`color:${INK}`);inn(a,22.6,{s:.12});out(a,23.8);
 const big=[2,4,8].map((n,i)=>T(n,600+i*360,560,300));
 big.forEach((d,i)=>tl.fromTo(d,{scale:0,rotation:-14,y:120},{scale:1,rotation:0,y:0,duration:.8,ease:'back.out(1.5)'},24.15+i*.25));
 const q=H(s4,'These three follow a rule.',null,210,78,`color:${INK}`);inn(q,24.2,{s:.05});tl.to(q,{opacity:0,y:-30,duration:.3},26.4);
 const q2=H(s4,'What’s the *rule?*',null,200,96,`color:${INK}`);inn(q2,26.45);
 const ring=el(s4,'<svg width="96" height="96" viewBox="0 0 96 96"><circle cx="48" cy="48" r="40" fill="none" stroke="#d5d3c8" stroke-width="7"/><circle class="r" cx="48" cy="48" r="40" fill="none" stroke="#10100c" stroke-width="7" stroke-linecap="round" transform="rotate(-90 48 48)" stroke-dasharray="251.3"/></svg>','position:absolute;left:912px;top:830px;width:96px;height:96px');
 tick(22.5,39.5,t=>{show(ring,part(t,26.6,26.9)*(1-part(t,28.75,28.95)));ring.querySelector('.r').style.strokeDashoffset=251.3*part(t,26.8,28.8)});
 tl.to(q2,{opacity:0,y:-30,duration:.3},28.85);
 big.forEach((d,i)=>tl.to(d,{x:-(600+i*360)+330+i*150,y:-560+300,scale:.4,duration:.7,ease:'glide'},28.85));
 const g=H(s4,'“They *double.*”',250,430,110,`color:${INK}`);inn(g,29.2);
 const y=H(s4,'So you test it.',250,570,60,'color:#77756c');inn(y,29.7,{s:.05});
 const row=(ns,yy,t,c)=>{const e=ns.map((n,i)=>T(n,1130+i*158,yy,134,c||INK));e.forEach((d,i)=>tl.fromTo(d,{x:160,opacity:0,scale:.8},{x:0,opacity:1,scale:1,duration:.5,ease:'snap'},t+i*.05));
  const v=el(s4,'<svg width="40" height="40" viewBox="0 0 40 40" style="position:static"><path d="M8 21l8 8 16-18" fill="none" stroke="#fff" stroke-width="5.5" stroke-linecap="round" stroke-linejoin="round"/></svg><span>Yes</span>',`position:absolute;left:1560px;top:${yy-42}px;height:84px;padding:0 34px 0 26px;gap:12px;background:#00B862;color:#fff;font-size:38px`,'pill');tl.fromTo(v,{scale:0},{scale:1,duration:.45,ease:'back.out(2)'},t+.38);return[...e,v]};
 const rows=[row([3,6,12],300,30.1),row([10,20,40],462,30.85),row([50,100,200],624,31.6)];
 rows.flat().forEach(d=>{if(/^\s*<span[^>]*>\d{3}/.test(d.innerHTML))d.style.fontSize='50px'});
 const sure=H(s4,'Now you’re *sure.*',250,650,60,`color:${INK}`);tl.to(y,{opacity:0,y:-20,duration:.25},31.9);inn(sure,32.1);sure.style.top='570px';
 const l=row([2,4,7],812,33.5,'#FF3D2E');l.forEach(d=>d);
 const w=H(s4,'Wait.',250,760,110,'color:#FF3D2E');inn(w,34.1,{d:.4});
 // the page turns: what the rule was
 const p=el(s4,'','position:absolute;inset:0;background:#2F5BFF');tick(22.5,39.5,t=>{p.style.clipPath=`inset(${100*(1-E.io(part(t,34.9,35.5)))}% 0 0 0)`});
 const B=[2,4,7].map((n,i)=>el(p,`<span style="position:absolute;left:0;right:0;bottom:22px;text-align:center;font:600 92px Fraunces;color:#2F5BFF">${n}</span>`,`position:absolute;left:${1130+i*200}px;bottom:170px;width:180px;height:${[190,340,565][i]}px;border-radius:34px;background:#fff;transform-origin:bottom`));
 B.forEach((d,i)=>tl.fromTo(d,{scaleY:0},{scaleY:1,duration:.7,ease:'back.out(1.25)'},35.35+i*.13));
 const r1=H(p,'The rule was only|*going* *up.*',130,360,124,'color:#fff');inn(r1,35.45,{s:.07});tl.to(r1,{opacity:0,y:-40,duration:.3},37.05);
 const r2=H(p,'Test what could|prove you *wrong.*',130,360,124,'color:#fff');inn(r2,37.2,{s:.07});
 const r3=H(p,'Not what agrees with you.',134,670,54,'color:#c9d5ff');inn(r3,37.9,{s:.04})}

/* ═══ 5 · what it is for ═══ */
const s5=scene(39.5,43.5);
{aura(s5,39.5,43.5,['#2B5CFF','#C13AFF','#FF3D7F'],960,620,1700,900,.4);
 const a=H(s5,'Not more facts.',null,370,120,'color:#8b897f');inn(a,39.6);['Think *clearer.*','Decide *better.*','A *sharper* you.'].forEach((x,i)=>{const b=H(s5,x,null,500,200),t=[40.5,41.25,42][i];inn(b,t,{s:.05,d:.45,y:110});if(i<2)out(b,t+.55,{y:-110});else tl.to([a,b],{scale:1.14,opacity:0,duration:.3,ease:'power2.in'},43.2)})}

/* ═══ 6 · one real card, played by a real finger ═══ */
const s6=scene(43.5,62);
{const O=43,BL='#2b5cff';aura(s6,43.5,47,['#2B5CFF','#2B5CFF'],960,560,1900,1200,.5);
 const fl=el(s6,'',`position:absolute;inset:0;background:${BL}`);
 const box=el(s6,'','position:absolute;left:0;top:0;width:0;height:0;perspective:2600px');
 const W=1000,HH=W*606/366;const m=keys([43.5,14],[45,68],[46.3,69],[49,150],[49.9,151],[50.75,176],[51.3,186],[52.45,188],[53.7,232],[56.2,299]);
 const c=clip(box,'space-bones-in-orbit',43.5,62,m,`left:0;top:0;width:${W}px;height:${HH}px;transform-origin:0 0;border-radius:92px`,1464,2424);
 // where the camera looks: card width on screen, the point of the card, and where that point sits
 const C={w:560,fx:.5,fy:.5,x:960,y:540,ry:0,rx:0};
 const cam=(t,d,o,e='glide')=>tl.to(C,{...o,duration:d,ease:e},t);
 tl.fromTo(C,{w:300,ry:-65,rx:18,y:900},{w:560,ry:0,rx:0,y:540,duration:1.2,ease:'snap'},43.5);
 tl.to(C,{ry:7,rx:-3,duration:.8,ease:'sine.inOut'},44.65);
 cam(45.45,1,{w:1000,fx:.5,fy:.45,x:1340,y:592,ry:0,rx:0});
 cam(49.0,1.1,{w:1130,fx:.5,fy:.80,x:1385,y:560});
 cam(51.35,.9,{w:1000,fx:.5,fy:.6,x:1340,y:540});
 cam(53.0,1.1,{w:1080,fx:.5,fy:.29,x:1330,y:560});
 cam(55.1,1.0,{w:1230,fx:.60,fy:.40,x:1430,y:560});
 cam(57.3,1.1,{w:1200,fx:.5,fy:.83,x:1345,y:560});
 cam(59.6,1.0,{w:1210,fx:.5,fy:.957,x:1345,y:640});
 tick(43.5,62,t=>{const s=C.w/W;tr(c,`translate(${C.x-C.fx*C.w}px,${C.y-C.fy*C.w*606/366}px) scale(${s}) translate(${W/2}px,${HH/2}px) rotateY(${C.ry}deg) rotateX(${C.rx}deg) translate(${-W/2}px,${-HH/2}px)`);const f=E.io(part(t,45.45,46.2));fl.style.clipPath=`circle(${1250*f}px at 960px 540px)`;show(c,part(t,43.5,43.7)*(1-part(t,61.6,61.9)));
   // away from the camera's subject the card fades into its own colour
   const k=part(t,46.2,47);c.style.webkitMaskImage=k?`linear-gradient(180deg,#000,#000)`:'none'});
 const wip=el(s6,'',`position:absolute;left:0;top:0;width:800px;height:1080px;background:linear-gradient(90deg,${BL} 88%,rgba(43,92,255,0))`);tick(43,62,t=>show(wip,part(t,46,46.3)));
 const L=(txt,a,b,sub)=>{const h=H(s6,txt,130,sub?400:430,122);inn(h,a);tl.to(h,{opacity:0,y:-40,duration:.25,ease:'power2.in'},b);if(sub){const z=H(s6,sub,136,706,44,'font-family:Figtree;font-weight:500;letter-spacing:-.01em;line-height:1.3;color:#c9d6ff');inn(z,a+.35,{s:.025});tl.to(z,{opacity:0,duration:.25},b)}};
 L('Make|a *guess.*',46.2,49.0,'Do it with your hands.');L('Say how|*sure* you are.',49.25,51.35,'50%? 90%? Be honest.');L('Be *wrong.*',51.5,53.1,'It’s the best part.');L('Get the|*answer.*',53.35,55.1);L('See how far|off *you* were.',55.35,57.3);L('Keep the|one *idea.*',57.6,59.6,'It works far beyond bones.');L('And check|the *source.*',59.9,61.55)}

/* ═══ 7 · being sure is not being right ═══ */
const s7=scene(61.8,69);
{aura(s7,61.8,69,['#00E5A0','#00A6FF','#FF3B30'],960,700,1700,900,.3);
 const N=10,w=150,g=18,x0=960-(N*w+(N-1)*g)/2,pick=[2,5,8];
 const cs=[...Array(N)].map((_,i)=>{const s=SUB[(i*7+3)%20];const d=el(s7,`<div class="f" style="background:${s[2]};color:${s[3]?INK:'#fff'}">${icon(s[1],64,s[3]?INK:'#fff',2)}<b>90%</b><small>sure</small></div>`,`position:absolute;left:${x0+i*(w+g)}px;top:560px;width:${w}px;height:236px`,'an');
  tl.fromTo(d,{y:700,rotation:-20+i*4,opacity:0},{y:0,rotation:0,opacity:1,duration:.8,ease:'snap'},61.9+i*.06);return d});
 const a=H(s7,'Ten times, you were|*90%* *sure.*',null,170,124);inn(a,61.95,{s:.06});tl.to(a,{opacity:0,y:-40,duration:.3},64.2);
 const b=H(s7,'You were right *seven* times.',null,250,124);inn(b,64.35);tl.to(b,{opacity:0,y:-40,duration:.3},66.2);
 pick.forEach((k,j)=>{const x=el(cs[k],'<svg width="70" height="70" viewBox="0 0 70 70" style="left:40px;top:83px"><path d="M12 12L58 58M58 12L12 58" stroke="#FF3B30" stroke-width="10" stroke-linecap="round"/></svg>','position:absolute;inset:0;opacity:0');const F=cs[k].querySelector('.f');const t0=64.6+j*.28;tl.to(cs[k],{y:46,rotation:j===1?5:-6,duration:.5,ease:'back.out(2)'},t0);tl.to(F,{backgroundColor:'#1b1b1a',color:'rgba(0,0,0,0)',duration:.18},t0);tl.to(F.querySelector('svg'),{opacity:0,duration:.1},t0);tl.fromTo(x,{opacity:0,scale:2},{opacity:1,scale:1,duration:.3,ease:'back.out(2)'},t0)});
 const c=H(s7,'Astute shows you|the *gap.*',null,170,124);inn(c,66.35);const d=H(s7,'So next time, you know what you really know.',null,890,48,'font-family:Figtree;font-weight:500;letter-spacing:-.01em;color:#a5a39a');inn(d,66.9,{s:.03});
 tl.to([a,b,c,d,...cs],{opacity:0,duration:.25},68.7)}

/* ═══ 8 · twenty subjects: the drawings, as big as the screen ═══ */
// id, subject, question, first frame, frames a second, top and bottom of the drawing on the card, zoom, x
const SH=[
 ['space-corona-outshone','Space','What can you only see|when the Sun goes *dark?*',70,26,.24,.76],
 ['new-language','Language','Which animal hides|in the letter *A?*',[[0,64],[.3,82],[1.05,262],[1.25,276]],0,.235,.80],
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
const s8=scene(69,71);
{const a=H(s8,'Then it does that|for *everything.*',null,390,150);inn(a,69.1,{s:.09});tl.to(a,{scale:1.25,opacity:0,duration:.3,ease:'power2.in'},70.7)}
let T0=71;const CUT=[];
SH.forEach(([id,sub,q,f0,rate,y0,y1,sw],i)=>{const long=!!q,d=long?1.25:.5,a=T0,b=a+d;T0=b;CUT.push(a);const S=SUB.find(s=>s[1]===sub),ink=S[3]?INK:'#fff',s=scene(a,b+.0001,S[2]);
 const H0=(y1-y0),h=long?Math.min(1010/H0,1180*606/366):Math.min(1000/H0,1300*606/366),w=h*366/606,cx=long?1370:1300;
 const box=el(s,'','position:absolute;left:0;top:0;width:1920px;height:1080px');
 const c=clip(box,id,a,b+.0001,rate?t=>f0+(t-a)*rate:t=>keys(...f0)(t-a),`left:${cx-w/2}px;top:${540-(y0+y1)/2*h}px;width:${w}px;height:${h}px;clip-path:inset(${y0*100}% 0 ${100-y1*100}% 0)`);
 if(sw){const[F,b0,b1,h2]=sw,w2=h2*366/606,set=(y,z,hh,ww)=>{c.style.left=cx-ww/2+'px';c.style.width=ww+'px';c.style.height=hh+'px';c.style.top=540-(y+z)/2*hh+'px';c.style.clipPath=`inset(${y*100}% 0 ${100-z*100}% 0)`};const mm=keys(...f0);tick(a,b+.0001,t=>Math.round(mm(t-a))>=F?set(b0,b1,h2,w2):set(y0,y1,h,w))}
 // the Sun's glow reaches the card's edge: let it fade there
 if(id==='space-corona-outshone'){const M='linear-gradient(90deg,transparent,#000 7%,#000 78%,transparent),linear-gradient(180deg,transparent 24%,#000 29%,#000 64%,transparent 76%)';c.style.maskImage=M;c.style.maskComposite='intersect'}
 const dir=i%2?1:-1;tick(a,b+.0001,t=>{const u=part(t,a,b),e=E.out(part(t,a,a+.55));tr(box,`translate(${(1-e)*240*dir}px,${(1-e)*0}px) scale(${lerp(1.12,1,e)+.05*u})`)});
 const lab=el(s,`${icon(sub,long?46:120,ink,2).replace('class="ic"','style="position:static"')}<span>${sub}</span>`,`position:absolute;left:120px;top:${long?300:430}px;display:flex;${long?'gap:18px;align-items:center;font:600 40px Figtree':'flex-direction:column;gap:26px;font:600 116px Fraunces;letter-spacing:-.03em'};color:${ink}`);
 tick(a,b+.0001,t=>{const e=E.out(part(t,a,a+.4));tr(lab,`translateX(${(1-e)*-90}px)`);show(lab,Math.min(1,e*1.3))});
 if(long){const n=H(s,q,120,390,84,`color:${ink};line-height:1.1`);inn(n,a+.02,{d:.5,s:.035,y:60})}
});
// 71 + 8 x 1.25 + 12 x .5 = 87

/* ═══ 9 · the wall ═══ */
const s9=scene(87,91.5);
{const ids=["sport-ancient-2", "space-corona-outshone", "maths-knot-tricolorability", "medicine-eclipse-blind-spot", "food-shark-fin-soup", "weird_facts-air-holds-you-up", "weird_facts-covered-ferris-wheel", "weird_facts-marble-football-fields", "weird_facts-not-a-flamethrower", "food-estimated-weight-tolerance", "economics-hormuz-oil-cut", "economics-resource-curse-flask", "life-carving-cage-homes", "life-jerks-dont-climb", "space-gravity-delay", "space-graphene-space-elevator", "space-gps-relativity-clocks", "space-spin-magnetic-shield", "thinking-airport-tells", "thinking-eyes-dont-tell", "thinking-one-word", "thinking-random-end-cooperation", "thinking-weight-of-disproof", "psychology-stranger-distance", "psychology-gentle-slope-frame", "psychology-who-holds-wheel", "medicine-heart-period-doubling", "medicine-proton-precession-cone", "human_body-egg-breaks-spell", "human_body-love-survival-mechanism", "human_body-radiation-breaks-dna", "maths-collatz-peak", "maths-mercator-russia", "maths-windows-of-order", "nature-longest-straw", "nature-malaria-smell-trick", "history-ashgabat-carrara-marble", "history-ashgabat-star-symbol", "history-franklin-cannon-shutters", "history-greenland-compact", "history-kgb-pistolero-walk", "technology-centrifugal-clutch", "technology-backlash-pin-hole", "technology-eshima-rigid-frame", "technology-fastest-not-shortest", "technology-micromouse-diagonal-cut-15", "technology-rich-get-linked", "technology-xm42-flamethrower", "science-aseismic-fault-creep", "science-cold-laminar-flow-6", "science-glass-shatters-voice", "science-globe-inertia-tons", "science-globe-spin-inertia", "science-wave-base-depth", "science-zero-g-smoke", "space-bones-in-orbit", "space-frozen-horizon-light", "human_body-dream-switch", "technology-sky-airspace-blocks", "technology-yellow-button-anomaly", "new-art", "new-cinema", "new-music", "new-language", "new-pop", "new-nature"];
 const pl=el(s9,'','position:absolute;left:0;top:0;width:1920px;height:1080px;perspective:1900px');const G=el(pl,'','position:absolute;left:960px;top:540px;width:0;height:0;transform-style:preserve-3d');const CW=300,CHH=497,P=28,cols=[];
 for(let x=0;x<9;x++){const col=el(G,'',`position:absolute;left:${(x-4.5)*(CW+P)}px;top:-1600px;width:${CW}px`);for(let y=0;y<7;y++){const id=ids[(x*23+y*7)%ids.length];col.innerHTML+=`<img src="a/w/${id}_${(x+y)%3?'a':'b'}.jpg" style="display:block;width:${CW}px;height:${CHH}px;border-radius:30px;margin-bottom:${P}px">`}cols.push(col)}
 tick(87,91.5,t=>{const e=E.out(part(t,87,88.4)),u=(t-87);cols.forEach((c,x)=>tr(c,`translateY(${(x%2?-1:1)*(u*95-200)+(1-e)*(x%2?900:-900)}px)`));tr(G,`translateZ(${lerp(700,-260,e)-u*30}px) rotateX(${lerp(46,24,e)}deg) rotateZ(${lerp(-26,-12,e)+u*.8}deg)`)});
 const v=el(s9,'','position:absolute;inset:0;background:radial-gradient(1100px 520px at 960px 540px,rgba(0,0,0,.88),rgba(0,0,0,.72) 45%,rgba(0,0,0,.18) 100%)');tick(87,91.5,t=>show(v,part(t,87.7,88.3)));
 const a=H(s9,'Twenty subjects.|*Five* cards a day.',null,390,150);inn(a,87.9,{s:.08});const k=el(s9,'','position:absolute;inset:0;background:#000');tick(87,91.5,t=>show(k,part(t,91.1,91.45)))}

/* ═══ 10 · the rest of the app, on a real phone ═══ */
const PH=[['app-explore','Take today’s|*challenge.*','The same five for everyone.','#FF7A1A',-60],['app-news','Read the news|and the *why.*','Not just what happened.','#2B5CFF',-60],['app-journey','Watch your mind|*grow.*','Skill by skill, week by week.','#00D451',-40]];
PH.forEach(([img,q,sub,col,y0],i)=>{const a=91.5+i*2.25,b=a+2.25,s=scene(a,b+(i<2?0:.25));aura(s,a,b+.3,[col,col],1330,560,1500,1200,.5);
 const P=phone(s);P.o.style.left='1110px';P.o.style.top='70px';P.o.style.zoom=1;P.sn.innerHTML=`<img src="a/${img}.webp" style="width:412px;height:auto;left:0;top:0">`;P.o.style.transformOrigin='50% 40%';
 tick(a,b+.25,t=>{const e=E.out(part(t,a,a+1.0)),u=part(t,a,b);tr(P.o,`translate(${(1-e)*300}px,${lerp(700,250,e)-u*90}px) scale(1.62)`);tr(P.ph,`rotateY(${lerp(-42,-13,e)+u*5}deg) rotateX(${lerp(14,5,e)}deg)`)});
 const h=H(s,q,130,390,120);inn(h,a+.05,{s:.05,d:.6});const z=H(s,sub,136,680,46,'font-family:Figtree;font-weight:500;letter-spacing:-.01em;color:#a5a39a');inn(z,a+.35,{s:.03});});

/* ═══ 11 · the same question, answered ═══ */
const s11=scene(98.25,0+DUR);
{const a=H(s11,'So. Name one thing|you *learned.*',null,210,104,'color:#8b897f');inn(a,98.3,{s:.06});
 const ln=el(s11,'','position:absolute;left:210px;top:708px;width:1500px;height:3px;background:#3a3936;transform-origin:center');tick(98.25,DUR,t=>{tr(ln,`scaleX(${E.out(part(t,98.7,99.5))})`);show(ln,1-part(t,102.6,102.8))});
 const b=typed(s11,'Bones stay strong only where they feel weight.',null,590,72,99.4,101.3,102.95);tick(98.25,DUR,t=>show(b,t<99.3||t>102.9?0:1-part(t,102.6,102.85)));
 tl.to(a,{opacity:0,y:-30,duration:.25},102.6);const c=H(s11,'See? *Sharper* already.',null,770,64,'color:#F2F1EC');inn(c,101.65);tl.to(c,{opacity:0,duration:.25},102.6);
 const w=wheel(s11);tick(98.25,DUR,t=>{w.d.style.display=t<102.8?'none':'block';Object.assign(w.st,{open:part(t,102.8,103.9),ring:part(t,103.6,104.7),spin:.3*Math.max(0,t-104),s:1.7,R:200,A:part(t,102.8,103.05)});w.d.style.top='330px';w.put()});
 const n=H(s11,'Astute',null,580,150);inn(n,103.7);const l=H(s11,'Don’t just be sure. *Be* *astute.*',null,768,56,'color:#c9c8c3');inn(l,104.2,{s:.05});
 const g=el(s11,'<svg width="38" height="42" viewBox="0 0 38 42" style="position:static"><path d="M3 2.5v37L22 21z" fill="#00D2FF"/><path d="M3 2.5L22 21l6-6z" fill="#00F076"/><path d="M3 39.5L22 21l6 6z" fill="#FF3A44"/><path d="M28 15l7 4.3c1.4.9 1.4 2.5 0 3.4L28 27l-6-6z" fill="#FFD500"/></svg><span>Free on Google Play</span>','position:absolute;left:750px;top:890px;width:420px;height:92px;gap:18px;background:#F2F1EC;color:#10100c;font-size:34px','pill');tl.fromTo(g,{y:60,opacity:0,scale:.9},{y:0,opacity:1,scale:1,duration:.7,ease:'snap'},104.7);
 const k=el(s11,'','position:absolute;inset:0;background:#000');tick(98.25,DUR,t=>show(k,part(t,107.3,107.9)))}

/* ═══ grain, and the clock ═══ */
{const c=document.createElement('canvas');c.id='grain';c.width=1200;c.height=750;const g=c.getContext('2d'),d=g.createImageData(1200,750),r=rnd(1);for(let i=0;i<d.data.length;i+=4){const v=r()*255;d.data[i]=d.data[i+1]=d.data[i+2]=v;d.data[i+3]=255}g.putImageData(d,0,0);film.appendChild(c)}
window.DUR=DUR;
window.seek=async t=>{tl.seek(Math.min(t,DUR-.001),false);for(const [d,a,b] of scenes)d.style.display=t>=a&&t<b?'block':'none';for(const [a,b,f] of ticks)if(t>=a&&t<b)f(t);
  const fr=Math.floor(t*30+.001);document.getElementById('grain').style.transform=`translate(${(fr*97)%200-100}px,${(fr*61)%200-100}px)`;
  await Promise.all(clips.map(async c=>{if(t<c.a||t>=c.b)return;const n=Math.round(c.map(t));if(c.last===n)return;c.g.imageSmoothingQuality='high';c.g.drawImage(await frame(c.id,n),0,0,c.w,c.h);c.last=n}))};
window.ready=Promise.all([document.fonts.load('600 40px Fraunces'),document.fonts.load('600 40px Figtree'),...[...document.images].map(i=>i.decode().catch(()=>{}))]);
