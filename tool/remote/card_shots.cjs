// Photographs a card's page as the app opens it, its front and its back: for the pictures a card from the
// server is shown by outside the deck (tool/remote/card_thumbs.py), and for the app's own cameras, which set
// the photograph where the page would be (tool/remote_card_shots.dart).
//
//   node tool/remote/card_shots.cjs <page.html> <card.json> <out-dir> [--name n] [--size 366x606]
//        [--scale 2.5] [--theme dark|light] [--preview]
//
// The page is opened with the app's bridge in front of it and the kit and its fonts served from
// docs/cards/kit; nothing is asked of the network. The front is taken once the page says it is ready and
// its entrance has come to rest; the back once Kit.play has played it through and it, too, is at rest.
// --preview takes it as a picture of the card (no Go deeper at its foot, and what the photographer
// answered hidden), as tool/cards/thumbs.cjs takes the bank's.
const path = require('path'), fs = require('fs');
let pw; try { pw = require('playwright'); } catch { pw = require('/opt/node22/lib/node_modules/playwright'); }

const ROOT = path.join(__dirname, '../..');
const KIT = path.join(ROOT, 'docs/cards/kit');
const vendor = path.join(KIT, 'vendor');
const executablePath = fs.existsSync('/opt/pw-browsers/chromium') ? '/opt/pw-browsers/chromium' : undefined;
const local = url => { const base = url.split('?')[0].split('/').pop(); for (const d of [vendor, path.join(vendor, 'gsap-plugins')]) { const p = path.join(d, base); if (fs.existsSync(p)) return p; } return null; };
const TYPES = {'.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.woff2': 'font/woff2', '.wasm': 'application/wasm', '.json': 'application/json', '.html': 'text/html', '.png': 'image/png', '.svg': 'image/svg+xml'};
const typeOf = p => TYPES[path.extname(p)] || 'application/octet-stream';
const ORIGIN = 'https://card.astute/';

const [file, json, out] = process.argv.slice(2, 5);
const opt = (name, fallback) => { const i = process.argv.indexOf(`--${name}`); return i > 0 ? process.argv[i + 1] : fallback; };
const [W, H] = opt('size', '366x606').split('x').map(Number);
const SCALE = Number(opt('scale', '2.5')), THEME = opt('theme', 'dark'), PREVIEW = process.argv.includes('--preview');
const NAME = opt('name', path.basename(file, '.html'));

// Whether what moves on the page has come to rest (tool/cards/thumbs.cjs, STILL).
const STILL = () => {
  let moving = 0;
  if (typeof gsap !== 'undefined') {
    for (const t of gsap.globalTimeline.getChildren(true, true, true)) {
      let held = false;
      for (let a = t; a; a = a.parent) if (a.paused && a.paused()) { held = true; break; }
      if (held || (t.repeat && t.repeat() === -1) || t.totalDuration() > 1e5) continue;
      if (t.progress() < 1) moving++;
    }
  }
  for (const a of document.getAnimations()) if (a.playState === 'running' && a.effect?.getTiming?.().iterations !== Infinity) moving++;
  return moving === 0;
};

async function settle(page, least, most) {
  await page.waitForTimeout(least);
  for (let waited = least; waited < most; waited += 100) {
    if (await page.evaluate(`(${STILL.toString()})()`)) break;
    await page.waitForTimeout(100);
  }
  await page.waitForTimeout(150);
}

(async () => {
  const html = fs.readFileSync(file, 'utf8');
  const meta = JSON.parse(fs.readFileSync(json, 'utf8'));
  const web = meta.web || {};
  fs.mkdirSync(out, {recursive: true});
  const browser = await pw.chromium.launch({executablePath});
  const page = await browser.newPage({viewport: {width: W, height: H}, deviceScaleFactor: SCALE});
  const heard = [];
  await page.exposeFunction('__astuteHeard', t => heard.push(JSON.parse(t)));
  const env = {mode: 'app', theme: THEME, lang: 'en', calm: false, sound: false, touch: web.touch || 'taps', platform: 'ios', shown: true,
    size: {w: W, h: H}, safe: {top: 0, right: 0, bottom: 0, left: 0}, corner: {w: 88, h: 37}, subject: {key: meta.topic},
    ...(PREVIEW ? {preview: true, flip: 'TAP TO FLIP'} : {foot: 'line', deeper: 'Go deeper'})};
  const bridge = fs.readFileSync(path.join(KIT, 'astute-bridge.js'), 'utf8');
  await page.addInitScript(([e, b]) => { window.ASTUTE_ENV = e; window.ASTUTE_SEND = t => window.__astuteHeard(t); (0, eval)(b); }, [env, bridge]);
  const asked = [];
  await page.route('**/*', r => {
    const url = r.request().url();
    if (url === ORIGIN + 'card.html') return r.fulfill({body: html, contentType: 'text/html'});
    if (url.startsWith(ORIGIN + 'kit/')) { const p = path.join(KIT, decodeURIComponent(url.slice(ORIGIN.length + 4).split('?')[0])); return fs.existsSync(p) ? r.fulfill({path: p, contentType: typeOf(p)}) : r.abort(); }
    if (/^https:\/\/(cdn\.jsdelivr\.net|cdnjs\.cloudflare\.com|unpkg\.com)\//.test(url)) { const p = local(url); if (p) return r.fulfill({path: p, contentType: typeOf(p)}); }
    if (/^https:\/\/fonts\.googleapis\.com\/css2/.test(url)) return r.fulfill({body: fs.readFileSync(path.join(KIT, 'fonts.css'), 'utf8').replace(/url\(fonts\//g, `url(${ORIGIN}kit/fonts/`), contentType: 'text/css'});
    if (url.startsWith('data:') || url.startsWith('blob:')) return r.continue();
    asked.push(url); return r.abort();
  });
  try {
    await page.goto(ORIGIN + 'card.html');
    for (let t = 0; t < 60 && !heard.some(m => m.t === 'ready'); t++) await page.waitForTimeout(100);
    if (!heard.some(m => m.t === 'ready')) throw new Error('the page never said it was ready (Kit.single())');
    await settle(page, 1500, 8000);
    await page.screenshot({path: path.join(out, `${NAME}-front.png`)});
    const played = await page.evaluate(async () => { const f = typeof Kit !== 'undefined' && Kit.play && Kit.play[document.querySelector('.card')?.id]; if (!f) return false; await f(); return true; });
    if (!played) throw new Error('no Kit.play: the back cannot be photographed');
    await settle(page, 3200, 9000);
    if (PREVIEW) await page.evaluate(() => {
      const YOU = /\b(you (said|were|guessed|picked|chose|put|answered|placed|went)|your (guess|pick|answer|choice|bet|estimate))\b/i;
      document.querySelectorAll('.grade').forEach(el => { el.style.visibility = 'hidden'; });
      for (const el of document.querySelectorAll('.card *')) {
        const own = [...el.childNodes].filter(n => n.nodeType === 3).map(n => n.textContent).join(' ');
        if (YOU.test(own)) el.style.visibility = 'hidden';
      }
    });
    await page.waitForTimeout(100);
    await page.screenshot({path: path.join(out, `${NAME}-back.png`)});
    if (asked.length) console.log(`the page asked the network for: ${[...new Set(asked)].join(', ')}`);
    console.log(`${NAME}: front and back in ${out}`);
  } finally {
    await browser.close();
  }
})().catch(e => { console.error(String(e)); process.exit(1); });
