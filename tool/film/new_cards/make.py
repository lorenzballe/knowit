"""The film's own card bank: the app's bank, the six cards drawn for the film, and a
slower gesture for five cards whose own is too quick to be read on a big screen.
Run: python make.py <empty folder>, then BANK=<that folder> node ../cards.cjs <card id>"""
import glob,json,os,re,shutil,sys
HERE=os.path.dirname(os.path.abspath(__file__));OUT=sys.argv[1]
B=os.path.join(HERE,'../../cards/bank')
shutil.copytree(B,OUT,dirs_exist_ok=True)
SHELL='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<title>%(title)s</title>
<link rel="stylesheet" href="kit/fonts.css">
<link rel="stylesheet" href="kit/astute-card.css">
<style>#cv{position:absolute;inset:0;width:100%%;height:100%%;display:block;touch-action:none;cursor:grab;outline:none}.q,.say,.keep,.src{overflow-wrap:break-word}</style>
<article class="card" id="card" data-topic="%(topic)s" data-kind="Drag">
  <div class="in">
    <div class="label"><svg></svg><span class="t"></span><span class="tag">%(tag)s</span></div>
    <h2 class="q">%(q)s</h2>
    <div class="stagebox" id="stage"><canvas id="cv" data-drag tabindex="0" role="slider" aria-valuemin="0" aria-valuemax="100" aria-valuenow="0" aria-label="%(aria)s"></canvas></div>
    <p class="say" id="say">%(say)s</p>
    <p class="say gone" id="why">%(why)s</p>
    <div class="keep gone" id="keep"><b>WHAT TO KEEP</b>%(keep)s</div>
    <div class="foot"><span class="src">Source · %(src)s</span></div>
  </div>
</article>
<script src="kit/astute-card.js"></script>
<script>
(() => {
  const cv = Kit.$('cv'), g = cv.getContext('2d'), VW = 310, VH = %(vh)s, DUR = %(dur)s;
  const cl = (v, a = 0, b = 1) => Math.max(a, Math.min(b, v)), part = (v, a, b) => cl((v - a) / (b - a)), mix = (a, b, u) => a + (b - a) * u, ss = u => u * u * (3 - 2 * u);
  const rnd = s => () => { s = s + 0x6D2B79F5 | 0; let t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; };
  const rgb = (a, b, u) => `rgb(${a.map((v, i) => Math.round(mix(v, b[i], cl(u)))).join()})`;
  const txt = (s, x, y, f, c, al = 'left') => { g.font = f; g.fillStyle = c; g.textAlign = al; g.fillText(s, x, y); };
  let P = 0, T = 0, done = false, down = null;
%(js)s
  function frame(now) {
    T = now / 1000;
    const b = cv.getBoundingClientRect(), d = devicePixelRatio || 1, w = Math.round(b.width * d), h = Math.round(b.height * d);
    if (w > 40 && h > 40) {
      if (cv.width !== w || cv.height !== h) { cv.width = w; cv.height = h; }
      const k = Math.min(w / VW, h / VH);
      g.setTransform(1, 0, 0, 1, 0, 0); g.clearRect(0, 0, w, h);
      g.setTransform(k, 0, 0, k, (w - VW * k) / 2, (h - VH * k) / 2);
      g.lineCap = g.lineJoin = 'round'; draw(P, Kit.calm ? 0 : T);
    }
    requestAnimationFrame(frame);
  }
  const set = p => { P = cl(p); cv.setAttribute('aria-valuenow', Math.round(P * 100)); if (P >= 1 && !done) { done = true; setTimeout(reveal, 900); } };
  function reveal() { Kit.hide('say'); Kit.show('why'); Kit.show('keep'); Kit.haptic('success'); }
  cv.addEventListener('pointerdown', e => { try { cv.setPointerCapture(e.pointerId); } catch (_) {} down = {x: e.clientX, p: P}; });
  cv.addEventListener('pointermove', e => { if (down) set(down.p + (e.clientX - down.x) / (cv.getBoundingClientRect().width * .9)); });
  for (const n of ['pointerup', 'pointercancel']) cv.addEventListener(n, () => { down = null; });
  cv.addEventListener('keydown', e => { const s = {ArrowRight: .05, ArrowLeft: -.05}[e.key]; if (s) { e.preventDefault(); set(P + s); } });
  requestAnimationFrame(frame);
  Kit.play.card = () => new Promise(r => { const t0 = performance.now(); const go = () => { const u = (performance.now() - t0) / 1000 / DUR; set(EASE(cl(u))); u < 1 ? requestAnimationFrame(go) : setTimeout(r, 1200); }; go(); });
  Kit.single();
})();
</script>
</html>
'''
for c in ('art','cinema','music','language','pop','nature'):
    s=open(os.path.join(HERE,c+'.js')).read();head,js=s.split('/*---*/',1);m=json.loads(head)
    m['js']=js;m.setdefault('vh',340);m.setdefault('dur',7)
    os.makedirs(f"{OUT}/{m['topic']}",exist_ok=True)
    open(f"{OUT}/{m['topic']}/{m['id']}.html",'w').write(SHELL%m)
    j=json.load(open(f"{B}/{m['topic']}/{m['base']}.json"));j.update(id=m['id'],question=re.sub('<[^>]+>','',m['q']),move=m['keep'],web={'kit':1,'touch':'drags'})
    json.dump(j,open(f"{OUT}/{m['topic']}/{m['id']}.json",'w'),indent=1)
PLAYS={
 'science-zero-g-smoke': "const wq = ms => new Promise(r => setTimeout(r, ms));S.amp=1;S.route=1;S.bar=1;touched=true;gsap.to(S,{g:.04,duration:1.5,ease:'power2.inOut',overwrite:'auto'});await wq(2600);",
 'economics-resource-curse-flask': 'const wq = ms => new Promise(r => setTimeout(r, ms));start();touched=true;st.fillIn=1;for(let i=0;i<=48;i++){st.tt=4*i/48;await wq(33)}await wq(900);',
 'technology-eshima-rigid-frame': "const wq = ms => new Promise(r => setTimeout(r, ms));FAST=false;Kit.$('go').click();await wq(1350);Kit.$('go').click();await wq(1000);Kit.$('go').click();await wq(2200);",
 'maths-collatz-peak': "const wq = ms => new Promise(r => setTimeout(r, ms));const r=plot.getBoundingClientRect(),o={bubbles:true,cancelable:true,pointerId:7,pointerType:'touch',isPrimary:true,clientX:r.left+r.width*.5};plot.dispatchEvent(new PointerEvent('pointerdown',{...o,clientY:r.top+r.height*.8}));await wq(60);plot.dispatchEvent(new PointerEvent('pointerup',{...o,clientY:r.top+r.height*.75}));await wq(150);Kit.$('go').click();await wq(8200);",
 'nature-longest-straw': "const wq = ms => new Promise(r => setTimeout(r, ms));start();touched=true;const h0=h;for(let i=0;i<=75;i++){const u=i/75;setH(h0+(12-h0)*u*u*(3-2*u));await wq(33)}await wq(900);",
 'space-hundred-billion-galaxies': "const wq = ms => new Promise(r => setTimeout(r, ms));if(!G)layout();killHint();gsap.killTweensOf(S);S.zc=S.z=0;const b=cv.getBoundingClientRect(),X=v=>b.left+G.xr0+(G.xr1-G.xr0)*v/ZMAX,Y=b.top+G.yL,ev=(n,v)=>cv.dispatchEvent(new PointerEvent(n,{bubbles:true,cancelable:true,composed:true,pointerId:7,pointerType:'touch',isPrimary:true,clientX:X(v),clientY:Y}));ev('pointerdown',0);for(let i=1;i<=60;i++){const u=i/60;await wq(33);ev('pointermove',6*u*u*(3-2*u))}ev('pointerup',6);await wq(1000);const l=new Promise(r=>{onLand=r}),q=Kit.$('sure').querySelector('[data-v=\"80\"]');q.click();await Promise.race([l,wq(7000)]);await wq(900);",
 'nature-trees-from-air': "const wq = ms => new Promise(r => setTimeout(r, ms));stopHint();await wq(60);const r=svg.getBoundingClientRect(),y=r.top+L.barM*r.height/L.H,at=p=>r.left+(L.xa+p*(L.xb-L.xa))*r.width/L.W,ev=(n,x)=>svg.dispatchEvent(new PointerEvent(n,{bubbles:true,cancelable:true,pointerId:7,pointerType:'touch',isPrimary:true,clientX:x,clientY:y})),p0=st.p;ev('pointerdown',at(p0));for(let i=1;i<=48;i++){const u=i/48,s=u*u*(3-2*u);await wq(33);ev('pointermove',at(p0+(.8-p0)*s))}ev('pointerup',at(.8));await wq(900);Kit.$('sure').querySelector('[data-v=\"90\"]')?.click();await Promise.race([revealDone,wq(8000)]);await wq(900);",
 'psychology-stranger-distance': "const wq = ms => new Promise(r => setTimeout(r, ms));const r=svg.getBoundingClientRect(),y=r.top+r.height*.6,e=(n,x)=>stage.dispatchEvent(new PointerEvent(n,{clientX:x,clientY:y,bubbles:true,pointerId:1}));e('pointerdown',r.left+geo.X(215));for(let i=0;i<=40;i++){const u=i/40,s=u*u*(3-2*u);e('pointermove',r.left+geo.X(215-150*s));await wq(33)}for(let i=0;i<=14;i++){e('pointermove',r.left+geo.X(65+30*i/14));await wq(33)}e('pointerup',r.left+geo.X(95));await wq(600);",
}
for i,b in PLAYS.items():
    f=glob.glob(f'{OUT}/*/{i}.html')[0];t=open(f).read();a=t.index('Kit.play.card = async');e=re.compile(r'\n\s*\};').search(t,a).end()
    open(f,'w').write(t[:a]+'Kit.play.card = async () => {'+b+'\n};'+t[e:])
