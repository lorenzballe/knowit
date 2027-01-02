// the one road of the film: the app's own pictures of the paths taken apart, so that they can move.
// APP=<a checkout of main, where tool/paths/art is> node roads.cjs <working folder>/a/rd [only the files that match this]
// It runs the app's own drawing code and only says which of its strokes are kept: sky, sun and its moving part (hands, arrow,
// piece, spin, him, her, spiral, gloss), land, road.
// A change in that code that moves what is replaced below stops it: `<found> x <text>`
const{chromium}=require('playwright');const fs=require('fs'),path=require('path');
const APP=process.env.APP||path.join(__dirname,'../..'),out=process.argv[2],only=RegExp(process.argv[3]||'');
// what is drawn. k: pixels a unit; ox: units added at each side; box: units; flow: how far the paving has run, in halves of
// the road's width; home: the missing piece is in its place
const jobs=(()=>{const k=1.1,box=[60,500,800,1300],all='sky sun hands arrow piece spin him her spiral gloss land road',J=[],io=u=>{u=Math.min(1,Math.max(0,u));return u<.5?4*u**3:1-(-2*u+2)**3/2},rush=x=>3*(1-Math.exp(-4*x));
const WAY=['life','skill.focus','skill.money','skill.talk','skill.people','skill.persuade','skill.critical'];   // the worlds, in the order they come
for(const id of[...WAY,'skill.culture']){const n=id.split('.').pop();J.push({id,lay:'sky',k,ox:780,out:n+'/sky.jpg'},{id,lay:'land',k,ox:780,out:n+'/land.webp'});if(n!=='culture')J.push({id,lay:'sun',k:1.4,box:[180,230,620,690],out:n+'/sun.webp'})}
J.push({id:'skill.focus',lay:'arrow',k:1.4,box:[360,230,680,500],out:'focus/arrow.webp'},{id:'skill.critical',lay:'piece',home:1,k:1.4,box:[360,350,560,520],out:'critical/piece.webp'},
 {id:'skill.money',lay:'spin',k:1.4,box:[280,340,520,584],out:'money/spin.webp'},{id:'skill.talk',lay:'him',k:1.2,box:[20,180,400,600],out:'talk/him.webp'},{id:'skill.talk',lay:'her',k:1.2,box:[400,180,780,600],out:'talk/her.webp'},
 {id:'skill.persuade',lay:'spiral',k:1.4,box:[210,264,590,644],out:'persuade/spiral.webp'},{id:'skill.persuade',lay:'gloss',k:1.4,box:[210,264,590,644],out:'persuade/gloss.webp'},
 {id:'skill.culture',lay:'road',k,box,out:'culture/road.webp'},{id:'skill.culture',lay:'land road',k:2.4,box:[60,760,800,1300],out:'culture/near.webp'});
for(const id of['sport','cinema','music',...WAY.slice(0,-1)])J.push({id,lay:all,k:.83,ox:780,out:`hero/${id}.jpg`});
// a road for every frame of the film (RUN in film.js), from when its world comes up to when the next has covered it: the days
// go back with the clock, the rest comes towards us
const on=t=>2*t+rush(t);for(const[id,len,f]of WAY.map((id,i)=>[id,[2.1,2.1,1.5,1.5,1.5,1.5,2.3][i],i?on:t=>7.2-.8*t-5.2*io((t-.55)/1.1)]))
 for(let q=0;q<=Math.round(len*30);q++)J.push({id,lay:'road',flow:+f(q/30).toFixed(4),k,box,out:`${id.split('.').pop()}/r${String(q).padStart(3,'0')}.webp`,q:.9});return J.filter(j=>only.test(j.out))})();
const work=async jobs=>{const b=await chromium.launch({args:['--no-sandbox']});const p=await b.newPage();p.on('pageerror',e=>{console.error(e.message);process.exitCode=1});
const font=f=>`data:font/ttf;base64,${fs.readFileSync(path.join(APP,'assets/fonts',f)).toString('base64')}`;
await p.setContent(`<style>@font-face{font-family:Fraunces;src:url(${font('Fraunces.ttf')});font-weight:100 900}@font-face{font-family:Figtree;src:url(${font('Figtree.ttf')});font-weight:300 900}</style><p style="font:600 20px Fraunces">a<b style="font:700 20px Figtree">b</b></p>`);
await p.evaluate(()=>document.fonts.ready);
const rep=(s,a,b,n=1)=>{const c=s.split(a).length-1;if(c!==n)throw Error(`${c} × ${a}`);return s.split(a).join(b)};
const FIX={
 'tool/courses/art/covers/hand.js':s=>{s=rep(s,'this.m = [new DOMMatrix()];',`this.m = [new DOMMatrix().translate(OX, 0)];
    // what is not in the layer asked for goes on a small sheet nobody looks at
    this.real = this.x; const no = document.createElement('canvas'); no.width = no.height = 2; this.no = no.getContext('2d'); this.ph('sky');`);
  s=rep(s,'Math.round(w * k)','Math.round((w + 2 * OX) * k)');s=rep(s,'  at(m, fn) {','  ph(p) { this.x = LAY.includes(p) ? this.real : this.no; }\n  at(m, fn) {');
  s=rep(s,'const { o, ox, x } = this;','if (this.x === this.no) return; const { o, ox, x } = this;');s=rep(s,'const im = this.x.getImageData(0, 0, this.c.width','this.x = this.real; const im = this.x.getImageData(0, 0, this.c.width');return 'let OX = 0, LAY = [], FLOW = 0, HOME = 0;\n'+s},
 'tool/paths/art/road.js':s=>{s=rep(s,'const B = H.rect(0, 0, SW, SH);',"H.ph('sky'); const B = H.rect(-OX, 0, SW + 2 * OX, SH);");s=rep(s,'H.shade(H.rect(0, 0, SW, hy + 60), H.lin(0, 0, 0, hy * .9, [[0, W1(.85)], [1, W1(0)]]), dark, { mix: .6 });',"H.shade(H.rect(-OX, 0, SW + 2 * OX, hy + 60), H.lin(0, 0, 0, hy * .9, [[0, W1(.85)], [1, W1(0)]]), dark, { mix: .6 }); H.ph('sun');");
  s=rep(s,'H.fill(H.circle(x, y, r * 1.9), H.rad(x, y, r * 1.9, [[0, a(halo, .5)], [.5, a(halo, .3)], [1, a(halo, 0)]]));',"{ const q = H.x; H.ph('sky'); H.fill(H.circle(x, y, r * 1.9), H.rad(x, y, r * 1.9, [[0, a(halo, .5)], [.5, a(halo, .3)], [1, a(halo, 0)]])); H.x = q; }");
  // the hills go on: the same heights, mirrored at each side
  s=rep(s,'const n = ys.length - 1, X = i','{ const r = ys.slice().reverse(); ys = [...r.slice(0, -1), ...ys, ...r.slice(1)]; const w = x1 - x0; x0 -= w; x1 += w; } const n = ys.length - 1, X = i');
  s=rep(s,'  const b = R.band(-1, 1);\n',"  H.ph('road'); const b = R.band(-1, 1);\n");
  // the paving runs: a cut keeps its number while it comes down the road
  s=rep(s,'  cuts(len, max = 400) {',`  C(c) { if (!this.T) { this.T = [0]; for (let i = 1; i <= this.n; i++) this.T.push(this.T[i - 1] + (this.S[i] - this.S[i - 1]) / (this.w((this.P[i][1] + this.P[i - 1][1]) / 2) / DEPTH * TILT)); } const T = this.T; let a = 0, b = this.n; if (c <= 0) return 0; if (c >= T[b]) return this.len; while (b - a > 1) { const m = (a + b) >> 1; T[m] <= c ? a = m : b = m; } return this.S[a] + (this.S[b] - this.S[a]) * (c - T[a]) / (T[b] - T[a]); }
  cuts(len, max = 400) { const out = []; for (let n = 0; out.length < max; n++) { const s0 = this.C(n * len - FLOW); if (s0 >= this.len) break; out.push([s0, this.C((n + 1) * len - FLOW)]); } return out; }
  cuts0(len, max = 400) {`);return s},
 'tool/paths/art/land.js':s=>{s=rep(s,'const f1 = hills(',"H.ph('land'); const f1 = hills(");s=rep(s,"const halo = (H, x, y, r, c, al = .8) => H.fill(H.circle(x, y, r), H.rad(x, y, r, [[0, a(c, al)], [.5, a(c, al * .5)], [1, a(c, 0)]]));","const halo = (H, x, y, r, c, al = .8) => { const q = H.x; H.ph('sky'); H.fill(H.circle(x, y, r), H.rad(x, y, r, [[0, a(c, al)], [.5, a(c, al * .5)], [1, a(c, 0)]])); H.x = q; };");return s},
 'tool/paths/art/figures.js':s=>s,'tool/paths/art/earth.js':s=>s,
 'tool/paths/art/subjects.js':s=>{s=rep(s,"H.line(`M${x} ${y}L${x - 54} ${y - 38}`, '#3A1018', 12); H.line(`M${x} ${y}L${x + 42} ${y - 88}`, '#3A1018', 8); H.fill(H.circle(x, y, 13), '#FF5B3A');","H.ph('hands'); H.line(`M${x} ${y}L${x - 54} ${y - 38}`, '#3A1018', 12); H.line(`M${x} ${y}L${x + 42} ${y - 88}`, '#3A1018', 8); H.fill(H.circle(x, y, 13), '#FF5B3A'); H.ph('sun');");s=rep(s,'if (i < 13) word(','if (i < 13 + FLOW / .56 && s1 > s0) word(');return s},
 'tool/paths/art/skills.js':s=>{s=rep(s,'H.at(new DOMMatrix().translate(x + 196, y - 128).rotate(24).translate(-(x + q / 2), -(y - q / 2)), () => {',"H.ph('piece'); H.at(HOME ? new DOMMatrix() : new DOMMatrix().translate(x + 196, y - 128).rotate(24).translate(-(x + q / 2), -(y - q / 2)), () => {");
  s=rep(s,'H.at(new DOMMatrix().translate(x, y).rotate(-38), () => {',"H.ph('arrow'); H.at(new DOMMatrix().translate(x, y).rotate(-38), () => {");
  s=rep(s,'cut.forEach(([s0, s1], i) => { const L = s1 - s0, c','cut.forEach(([s0, s1], i) => { if (s1 <= s0) return; const L = s1 - s0, c');
  s=rep(s,'H.move(x, y, 1, 18, () => { for (let i = 0; i < 3; i++)',"H.ph('spin'); H.move(x, y, 1, 18, () => { for (let i = 0; i < 3; i++)");s=rep(s,'if (i < 40) {','if (i < 40 + FLOW / .33) {');
  s=rep(s,"H.move(10, 16, 1, 0, () => H.fill(R.band(-1.05, 1.05), 'rgba(2,16,10,.55)', { blur: 14 }));","H.ph('road'); H.move(10, 16, 1, 0, () => H.fill(R.band(-1.05, 1.05), 'rgba(2,16,10,.55)', { blur: 14 }));");
  s=rep(s,"head('mister',","H.ph('him'); head('mister',");s=rep(s,"head('miss',","H.ph('her'); head('miss',");s=rep(s,'const rr = rng(8); R.cuts(.7).map((c, i) => [c, i]).reverse().forEach(([[s0, s1], i]) => {','R.cuts(.7).map((c, i) => [c, i]).reverse().forEach(([[s0, s1], i]) => { const rr = rng(8 + i * 7919);');
  s=rep(s,"for (const o of [0, Math.PI]) H.fill(arm(o), '#D90F55', { clip: d }); H.shade(d,","H.ph('spiral'); for (const o of [0, Math.PI]) H.fill(arm(o), '#D90F55', { clip: d }); H.ph('gloss'); H.shade(d,");
  s=rep(s,'at[Math.max(0, Math.min(at.length - 1, Math.round(t)))]','(c => at[c | 0] + (at[(c | 0) + 1] - at[c | 0]) * (c % 1))(Math.max(0, Math.min(at.length - 1.001, t)))');s=rep(s,'for (let i = -20, k = 0; i < at.length; i += 19, k++) chev(','for (let k = Math.floor(FLOW / .76), i; (i = 19 * k - 20 - FLOW / .04) < at.length; k++) chev(');
  s=s.split('if (m > R.len * .985) return;').join('if (m > R.len * .985 || s1 <= s0) return;');
  // the books have no bed: their road starts at its own shadow. and they run like the rest
  s=rep(s,"H.move(10, 16, 1, 0, () => H.fill(R.band(-1.02, 1.02), 'rgba(2,14,34,.55)', { blur: 14 }));","H.ph('road'); H.move(10, 16, 1, 0, () => H.fill(R.band(-1.02, 1.02), 'rgba(2,14,34,.55)', { blur: 14 }));");
  s=rep(s,"while (s < R.len * .985 && L.length < 260) { const [i] = R.i(s), Z = R.P[i][1], un = R.w(Z) / DEPTH * TILT, th = (.15 + .16 * rr()) * un;","let cc = -FLOW; while (s < R.len * .985 && L.length < 400) { const un = 1, tc = .15 + .16 * rr(), th = R.C(cc + tc) - s; cc += tc;");return s}};
for(const f in FIX)await p.addScriptTag({content:FIX[f](fs.readFileSync(path.join(APP,f),'utf8'))});
for(const j of jobs){const u=await p.evaluate(j=>{OX=j.ox||0;LAY=j.lay.split(' ');FLOW=j.flow||0;HOME=j.home||0;const c=makeRoad(j.id,j.k);const[x0,y0,x1,y1]=j.box||[-OX,0,800+OX,1300],o=document.createElement('canvas');o.width=Math.round((x1-x0)*j.k);o.height=Math.round((y1-y0)*j.k);o.getContext('2d').drawImage(c,-Math.round((x0+OX)*j.k),-Math.round(y0*j.k));return /webp$/.test(j.out)?o.toDataURL('image/webp',j.q||.93):/jpg$/.test(j.out)?o.toDataURL('image/jpeg',.93):o.toDataURL('image/png')},j);const o=path.join(out,j.out);fs.mkdirSync(path.dirname(o),{recursive:true});fs.writeFileSync(o,Buffer.from(u.split(',')[1],'base64'))}
await b.close()};
Promise.all([0,1,2,3].map(w=>work(jobs.filter((_,i)=>i%4===w)))).then(()=>console.log(jobs.length,'pictures'));
