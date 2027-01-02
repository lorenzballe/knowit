/* ═══ after the name: the cat of the phone and the cat that was left are not the same colour. did anybody see it?
   the last line is the first one of the film: it can begin again without a cut. the numbers are the film's own seconds ═══ */
((tick,scene,inn,out,tl)=>{const A=81.96,Z=88,s=scene(A,Z),W=322,X=196,Y=624,h=W*16/9;
 const q=H(s,'What colour was the cat?',null,82,124);inn(q,82.1,{s:.07});tl.to(q,{opacity:0,y:-24,duration:.2,ease:'power2.in'},84.42);
 const r=H(s,'Did you *notice?*',null,82,124);inn(r,84.72,{s:.09});tl.to(r,{opacity:0,y:-24,duration:.24,ease:'power2.in'},86.86);
 const say='Orange.',at=typing(say,82.95,83.34,9);window.PSK=at;answer(el(s,'','position:absolute;left:0;top:-96px;width:1920px;height:0'),say,at,82.7,83.8,A,Z,tick);
 // the grey one first, so that it is behind
 const K=[['cat2',-1,'0:02'],['cat',1,'0:09']].map(([id,d,n])=>{const i=REEL.length;REEL.push([id,'juniper.the.cat','he knows what he did','412K']);const c=reel(s,0,W,`left:${960-W/2}px;top:${Y-h/2}px`);c._[1]=id;c._[3]=20;
  const l=el(s,n,`position:absolute;left:${960+d*X-100}px;top:${Y+h/2+22}px;width:200px;text-align:center;font:600 44px Figtree;color:#C9C6BC;font-variant-numeric:tabular-nums`);return[c,d,l]});
 const ln=el(s,'','position:absolute;left:910px;top:490px;width:100px;height:100px;background:#fff');
 tick(A,Z,t=>{const e=E.back(part(t,84.5,84.92)),x=E.in(part(t,86.92,87.24)),z=E.glide(part(t,87.22,87.74)),w=[];
  for(const[c,d,l]of K){const f=d>0?90*(1-E.out(part(t,83.86,84.2))):0,on=d>0?t>83.88:t>84.46;show(c,on&&t<87.25?1:0);tr(c,`translateX(${d*X*e*(1-x)}px) perspective(1700px) rotateY(${d*-f+90*x}deg) scale(${d>0?1:lerp(.86,1,Math.min(1,e))})`);show(l,part(t,84.95,85.15)*(1-part(t,86.8,86.95)));if(on)w.push(play(c,t-84))}
  show(ln,part(t,87.2,87.25)*(1-.3*part(t,87.7,88)));tr(ln,`translate(${lerp(0,-74,z)}px,${lerp(Y-540,0,z)}px) rotate(${7*z}deg) scale(${lerp(.06,.07,z)},${lerp(h/100,11.4,z)})`);return Promise.all(w)})})(...moved(6));
