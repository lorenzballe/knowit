// A card at rest, then after each of its window.tappe, side by side:
//   NODE_PATH=$(npm root -g) node tool/cards/venti/scatta.cjs <day> <id> <out.png> [WxH=366x606] [scale=2] [states=0,1,2]
// CALM=1: with motion off. The page is written first by pagina.py.
const fs = require('fs'), path = require('path'), http = require('http'); const pw = require('playwright');
const [,, day, name, out, size = '366x606', scale = '2', only] = process.argv; const [w, h] = size.split('x').map(Number);
const DOCS = path.join(__dirname, '../../../docs/cards'), KIT = path.join(DOCS, 'kit'), DIR = path.join(DOCS, 'venti', day, 'pagine');
const T = {'.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.woff2': 'font/woff2', '.html': 'text/html', '.webp': 'image/webp', '.jpg': 'image/jpeg', '.png': 'image/png', '.json': 'application/json', '.wasm': 'application/wasm'};
const srv = http.createServer((q, r) => { const u = decodeURIComponent(q.url.split('?')[0]); const p = u.startsWith('/kit/') ? path.join(KIT, u.slice(5)) : path.join(DIR, u); fs.readFile(p, (e, b) => { if (e) { r.writeHead(404); return r.end(); } r.writeHead(200, {'content-type': T[path.extname(p)] || 'application/octet-stream'}); r.end(b); }); });
srv.listen(0, async () => {
  const b = await pw.chromium.launch({args: ['--use-gl=swiftshader', '--enable-webgl', '--ignore-gpu-blocklist']}); const p = await b.newPage({viewport: {width: w, height: h}, deviceScaleFactor: +scale});
  p.on('pageerror', e => console.log('ERR', e.message)); p.on('console', m => m.type() === 'error' && console.log('CON', m.text()));
  const env = {mode: 'app', theme: 'dark', lang: 'en', calm: process.env.CALM === '1', sound: false, touch: 'drags', platform: 'ios', shown: true, size: {w, h}, safe: {top: 0, right: 0, bottom: 0, left: 0}, corner: {w: 88, h: 37}, subject: {key: process.env.SUBJ || 'thinking'}, foot: 'line', deeper: 'Go deeper', why: 'Why this card', sure: false};
  const src = fs.readFileSync(path.join(DIR, name + '.html'), 'utf8'); const topic = (src.match(/data-topic="([a-z_]+)"/) || [])[1]; if (topic) env.subject.key = topic;
  await p.addInitScript(([e, br]) => { window.ASTUTE_ENV = e; window.ASTUTE_SEND = () => {}; (0, eval)(br); }, [env, fs.readFileSync(path.join(KIT, 'astute-bridge.js'), 'utf8')]);
  await p.goto(`http://127.0.0.1:${srv.address().port}/${name}.html${process.env.Q||''}`); await p.waitForTimeout(1100);
  // the app's corners and its save and share, as a reader sees them
  await p.addStyleTag({content: `#__c{position:fixed;right:17px;bottom:15px;width:92px;height:44px;z-index:99;pointer-events:none;display:flex;gap:4px}#__c i{flex:1;display:grid;place-items:center}#__c svg{width:22px;height:22px;stroke:var(--kc,#10100c);fill:none;stroke-width:2;stroke-linecap:round;stroke-linejoin:round}`});
  await p.evaluate(() => { const d = document.createElement('div'); d.id = '__c'; const k = getComputedStyle(document.querySelector('.card')).getPropertyValue('--k'); d.style.setProperty('--kc', k); d.innerHTML = '<i><svg viewBox="0 0 24 24"><path d="M6 4h12v16l-6-4.5L6 20z"/></svg></i><i><svg viewBox="0 0 24 24"><path d="M12 15V4M8 7.5L12 3.5l4 4M5 12v8h14v-8"/></svg></i>'; document.body.appendChild(d); });
  const files = []; const snap = async i => { const f = `${out.replace(/\.png$/, '')}-${i}.png`; await p.screenshot({path: f}); files.push(f); };
  await snap(0); const n = await p.evaluate(() => (window.tappe || []).length);
  for (let i = 0; i < n; i++) { const wait = await p.evaluate(async i => { const r = await window.tappe[i](); return typeof r === 'number' ? r : 0; }, i); await p.waitForTimeout(wait || 900); await snap(i + 1); }
  const over = await p.evaluate(() => { const i = document.querySelector('.in'), r = []; if (i.scrollHeight > i.clientHeight + 1) r.push(`column over by ${i.scrollHeight - i.clientHeight}`); return r; }); if (over.length) console.log(over.join('; '));
  await b.close(); srv.close();
  const {execFileSync} = require('child_process'); const pick = only ? only.split(',').map(i => files[+i]) : files;
  execFileSync('python3', ['-I', '-c', `
import sys
from PIL import Image, ImageDraw
fs=sys.argv[2:]; ims=[]
for f in fs:
    im=Image.open(f).convert('RGB'); r=int(im.size[0]*.06); m=Image.new('L',im.size,0); ImageDraw.Draw(m).rounded_rectangle([0,0,im.size[0]-1,im.size[1]-1],r,fill=255); bg=Image.new('RGB',im.size,(0,0,0)); bg.paste(im,(0,0),m); ims.append(bg)
g=24; W=sum(i.size[0] for i in ims)+g*(len(ims)+1); H=max(i.size[1] for i in ims)+2*g; o=Image.new('RGB',(W,H),(0,0,0)); x=g
for i in ims: o.paste(i,(x,g)); x+=i.size[0]+g
o.save(sys.argv[1])`, out, ...pick]);
  console.log(files.length, 'stati'); process.exit(0);
});
