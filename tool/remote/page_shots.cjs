// Opens a whole screen of ours (remote/pages/<id>/) as the app shows it, presses what it is told to press,
// photographs it after each, and says what is wrong with it.
//
//   node tool/remote/page_shots.cjs <id> <out-dir> [--press "The same;Next;Left"] [--phones small,phone,large]
//        [--themes dark,light] [--step] [--subject psychology] [--others 1240] [--scale 3] [--lang en]
//
// The bridge is in front of the page and the kit's files are served from docs/cards/kit, as on a phone; nothing
// is asked of the network. --step shows it as a step of a path: under the app's own bar, with no room to clear, in
// the colour of --subject. It is told the app's colours (lib/theme.dart), and what it asks the app for is answered
// with a dozen real cards, the subjects, and --others readers' answers, 0 for a phone that cannot reach the server.
// The app's way out is drawn over it where the page leaves that to the app (page.json, "bar"). What is checked,
// on every phone: that it says it is ready and breaks nowhere, that nothing runs off the screen or is cut, that no
// letter is set under 12 points, that what is pressed is large enough for a thumb.
const path = require('path'), fs = require('fs');
let pw; try { pw = require('playwright'); } catch { pw = require('/opt/node22/lib/node_modules/playwright'); }

const ROOT = path.join(__dirname, '../..'), KIT = path.join(ROOT, 'docs/cards/kit'), vendor = path.join(KIT, 'vendor');
const executablePath = fs.existsSync('/opt/pw-browsers/chromium') ? '/opt/pw-browsers/chromium' : undefined;
const TYPES = {'.js': 'text/javascript', '.css': 'text/css', '.woff2': 'font/woff2', '.json': 'application/json', '.html': 'text/html', '.png': 'image/png', '.svg': 'image/svg+xml', '.webp': 'image/webp', '.jpg': 'image/jpeg', '.mp3': 'audio/mpeg'};
const typeOf = p => TYPES[path.extname(p)] || 'application/octet-stream';
const local = url => { const base = url.split('?')[0].split('/').pop(); for (const d of [vendor, path.join(vendor, 'gsap-plugins')]) { const p = path.join(d, base); if (fs.existsSync(p)) return p; } return null; };
const ORIGIN = 'https://card.astute/';
// The phones, with the room their own bars take.
const PHONES = {small: [320, 568, 20, 0], se: [375, 667, 20, 0], phone: [390, 844, 47, 34], large: [430, 932, 59, 34]};

const [id, out] = process.argv.slice(2, 4);
const opt = (name, fallback) => { const i = process.argv.indexOf(`--${name}`); return i > 0 ? process.argv[i + 1] : fallback; };
const press = opt('press', '').split(';').map(s => s.trim()).filter(Boolean), STEP = process.argv.includes('--step');
const phones = opt('phones', 'small,phone,large').split(','), themes = opt('themes', 'dark,light').split(','), SCALE = Number(opt('scale', '2'));
const folder = fs.existsSync(id) && fs.statSync(id).isDirectory() ? id : path.join(ROOT, 'remote/pages', id);

// The app's own colours, and the subjects', as the build has them.
const dart = f => fs.readFileSync(path.join(ROOT, f), 'utf8');
const NAMES = {surface: 'surface', surfaceRaised: 'raised', ink: 'ink', inkMuted: 'muted', inkFaint: 'faint', line: 'line', lineStrong: 'lineStrong', inverse: 'inverse', onInverse: 'onInverse', link: 'link', alert: 'alert'};
const LOOK = theme => Object.fromEntries([...dart('lib/theme.dart').split(`static const _${theme} = Palette(`)[1].split(');')[0].matchAll(/(\w+): Color\(0xFF([0-9A-F]{6})\)/g)].map(m => [NAMES[m[1]], '#' + m[2]]));
const topics = dart('lib/data/topics.dart'), WHEEL = [...topics.split('kSpectrum = [')[1].split('];')[0].matchAll(/0xFF([0-9A-F]{6})/g)].map(m => '#' + m[1]);
const lit = c => { const [r, g, b] = [1, 3, 5].map(i => parseInt(c.slice(i, i + 2), 16) / 255).map(v => v <= .03928 ? v / 12.92 : ((v + .055) / 1.055) ** 2.4); return .2126 * r + .7152 * g + .0722 * b; };
const SUBJECTS = [...topics.matchAll(/'(\w+)': _topic\('([^']+)', (?:kSpectrum\[(\d+)\]|(\w+))/g)].map(m => {
  const own = m[3] ? WHEEL[m[3]] : '#' + ((topics.match(new RegExp(`${m[4]}[^;]*?0xFF([0-9A-F]{6})`)) || [])[1] || 'FFC49B');
  return {id: m[1], name: m[2], colour: own, onColour: lit(own) > .34 ? '#10100C' : '#FFFFFF', mark: '', mine: true, read: 3};
});
const SUBJECT = SUBJECTS.find(s => s.id === opt('subject', 'psychology')) || {colour: '#9B5CFF', onColour: '#FFFFFF'};
const CARDS = () => ['psychology', 'economics', 'space', 'history'].flatMap(t => {
  const dir = path.join(ROOT, 'tool/cards/bank', t), own = SUBJECTS.find(s => s.id === t) || SUBJECT;
  return fs.readdirSync(dir).filter(f => f.endsWith('.json')).map(f => JSON.parse(fs.readFileSync(path.join(dir, f), 'utf8'))).filter(c => c.pick === 2 && !c.disabled).slice(0, 3)
    .map(c => ({id: c.id, subject: t, colour: own.colour, onColour: own.onColour, question: c.question, answer: c.answer, read: true, saved: true, liked: false}));
});
const MANY = Number(opt('others', '1240'));
function answered(m, told) {
  if (m.what === 'cards') return CARDS();
  if (m.what === 'subjects') return SUBJECTS;
  const many = (told.asks || {})[m.id];
  if (m.what !== 'others' || !many || !MANY) return null;
  const at = Array.from({length: many}, (_, i) => Math.round(MANY * (i === many - 1 ? .24 : .76 / (many - 1)))); return {n: at.reduce((a, b) => a + b, 0), at, enough: MANY >= 5};
}

const WRONG = () => {
  const wrong = [], W = innerWidth, H = innerHeight;
  if (document.documentElement.scrollWidth > W + 1) wrong.push(`it is ${document.documentElement.scrollWidth} wide on a screen of ${W}`);
  for (const e of document.querySelectorAll('body *')) {
    const s = getComputedStyle(e), r = e.getBoundingClientRect();
    if (s.visibility === 'hidden' || s.display === 'none' || !r.width || !r.height) continue;
    const own = [...e.childNodes].filter(n => n.nodeType === 3 && n.textContent.trim()).map(n => n.textContent.trim()).join(' ');
    if (own && !['SCRIPT', 'STYLE'].includes(e.tagName)) {
      if (parseFloat(s.fontSize) < 12) wrong.push(`“${own.slice(0, 40)}” is set at ${s.fontSize}`);
      if (r.left < -1 || r.right > W + 1 || r.top < -1 || r.bottom > H + 1) wrong.push(`“${own.slice(0, 40)}” runs off the screen`);
      if (e.scrollWidth > e.clientWidth + 2 && s.overflow !== 'visible' && e.clientWidth) wrong.push(`“${own.slice(0, 40)}” is cut`);
    }
    if (e.tagName === 'BUTTON' && (r.height < 44 || r.width < 44)) wrong.push(`the button “${own.slice(0, 40)}” is ${Math.round(r.width)} by ${Math.round(r.height)}`);
  }
  // Two pieces of text one over the other.
  const said = [...document.querySelectorAll('h1,h2,h3,p,button,.said')].filter(e => e.textContent.trim() && e.getClientRects().length).map(e => [e, e.getBoundingClientRect()]);
  for (let i = 0; i < said.length; i++) for (let j = i + 1; j < said.length; j++) {
    const [a, x] = said[i], [b, y] = said[j];
    if (a.contains(b) || b.contains(a)) continue;
    const w = Math.min(x.right, y.right) - Math.max(x.left, y.left), h = Math.min(x.bottom, y.bottom) - Math.max(x.top, y.top);
    if (w > 2 && h > 2) wrong.push(`“${a.textContent.trim().slice(0, 24)}” and “${b.textContent.trim().slice(0, 24)}” are one over the other`);
  }
  return wrong;
};

(async () => {
  const told = JSON.parse(fs.readFileSync(path.join(folder, 'page.json'), 'utf8')), name = path.basename(folder);
  const html = fs.readFileSync(path.join(folder, 'page.html'), 'utf8'), bridge = fs.readFileSync(path.join(KIT, 'astute-bridge.js'), 'utf8');
  fs.mkdirSync(out, {recursive: true});
  const browser = await pw.chromium.launch({executablePath});
  let bad = 0;
  for (const phone of phones) for (const theme of themes) {
    const [w, h, top, bottom] = PHONES[phone], bar = told.bar !== false && !STEP, room = STEP ? h - top - 60 - bottom : h;
    const page = await browser.newPage({viewport: {width: w, height: room}, deviceScaleFactor: SCALE, hasTouch: true, isMobile: true});
    const heard = [], wrong = [], where = `${name} ${phone} ${theme}`;
    await page.exposeFunction('__astuteHeard', t => {
      const m = JSON.parse(t); heard.push(m);
      if (m.t === 'get') page.evaluate(got => window.Astute.receive(got), {t: 'got', n: m.n, value: answered(m, told)}).catch(() => {});
    });
    page.on('pageerror', e => wrong.push(`broke: ${String(e).slice(0, 160)}`));
    const env = {mode: 'app', theme, lang: opt('lang', 'en'), calm: false, sound: false, touch: 'drags', platform: 'ios', shown: true, size: {w, h: room},
      safe: STEP ? {top: 0, right: 0, bottom: 0, left: 0} : {top: top + (bar ? 52 : 0), right: 0, bottom, left: 0}, corner: null,
      reader: {plus: false, trial: false, days: 12, streak: 4, read: 58, subjects: {economics: 21, psychology: 25, space: 12}},
      place: STEP ? 'step' : 'screen', look: LOOK(theme), text: Number(opt('text', '1')), ...(STEP ? {colour: SUBJECT.colour, onColour: SUBJECT.onColour} : {})};
    await page.addInitScript(([e, b]) => { window.ASTUTE_ENV = e; window.ASTUTE_SEND = t => window.__astuteHeard(t); (0, eval)(b); }, [env, bridge]);
    await page.route('**/*', r => {
      const url = r.request().url();
      if (url === ORIGIN + 'page.html') return r.fulfill({body: html, contentType: 'text/html'});
      if (url.startsWith(ORIGIN + 'kit/')) { const p = path.join(KIT, decodeURIComponent(url.slice(ORIGIN.length + 4).split('?')[0])); return fs.existsSync(p) ? r.fulfill({path: p, contentType: typeOf(p)}) : r.abort(); }
      if (url.startsWith(ORIGIN + 'assets/')) { const p = path.join(folder, 'assets', path.basename(url.split('?')[0])); return fs.existsSync(p) ? r.fulfill({path: p, contentType: typeOf(p)}) : r.abort(); }
      if (/^https:\/\/(cdn\.jsdelivr\.net|cdnjs\.cloudflare\.com|unpkg\.com)\//.test(url)) { const p = local(url); if (p) return r.fulfill({path: p, contentType: typeOf(p)}); }
      if (url.startsWith('data:') || url.startsWith('blob:')) return r.continue();
      wrong.push(`asked the network for ${url.slice(0, 80)}`); return r.abort();
    });
    await page.goto(ORIGIN + 'page.html');
    for (let i = 0; i < 40 && !heard.some(m => m.t === 'ready'); i++) await page.waitForTimeout(50);
    if (!heard.some(m => m.t === 'ready')) wrong.push('never said it was ready');
    // The app's own way out, where the app lays it: a dark disc by night, a light one by day.
    if (bar) await page.evaluate(([y, dark]) => {
      const d = document.createElement('div'); d.setAttribute('aria-hidden', 'true');
      d.style.cssText = `position:fixed;left:16px;top:${y + 4}px;width:44px;height:44px;border-radius:50%;z-index:99;pointer-events:none;background:${dark ? 'rgba(40,40,46,.86)' : 'rgba(255,255,255,.9)'};box-shadow:0 1px 6px rgba(0,0,0,.14)`;
      d.innerHTML = `<svg width="44" height="44" viewBox="0 0 44 44" fill="none" stroke="${dark ? '#F2F1EC' : '#131316'}" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M25 14l-8 8 8 8"/></svg>`;
      document.body.appendChild(d);
    }, [top, theme === 'dark']);
    const shot = async n => { await page.waitForTimeout(1300); wrong.push(...(await page.evaluate(WRONG)).map(x => `${n}: ${x}`)); await page.screenshot({path: path.join(out, `${name}-${n}-${phone}-${theme}${STEP ? '-step' : ''}.png`)}); };
    await shot('0');
    for (let i = 0; i < press.length; i++) {
      const found = page.getByRole('button', {name: press[i], exact: true});
      if (!await found.count()) { wrong.push(`${i + 1}: there is no “${press[i]}” to press`); break; }
      await found.first().tap();
      await shot(String(i + 1));
    }
    wrong.push(...heard.filter(m => m.t === 'error').map(m => `broke: ${m.message}`));
    const said = heard.filter(m => !['ready', 'haptic', 'zones'].includes(m.t)).map(m => JSON.stringify(m)).join(' ');
    console.log(`${where}: ${[...new Set(wrong)].join('; ') || 'all clear'}${said ? `\n   said ${said}` : ''}`);
    bad += wrong.length; await page.close();
  }
  await browser.close();
  process.exit(bad ? 1 : 0);
})().catch(e => { console.error(String(e).slice(0, 400)); process.exit(1); });
