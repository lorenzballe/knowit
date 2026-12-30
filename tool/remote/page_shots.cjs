// Opens a whole screen of ours (remote/pages/<id>/) as the app shows it, presses what it is told to press,
// photographs it after each, and says what is wrong with it.
//
//   node tool/remote/page_shots.cjs <id> <out-dir> [--press "The same;Next;Left;0.4"] [--phones small,phone,large]
//        [--themes dark,light] [--step] [--subject psychology] [--others 1240] [--scale 3] [--lang en]
//
// What is pressed is a button's own words; a number is where the slider in front of the reader is put, 0 to 1, and
// "wait 900" waits and looks again. The bridge is in front of the page and the kit's files are served from docs/cards/kit, as on a phone; nothing
// is asked of the network. --step shows it as a step of a path: under the app's own bar, with no room to clear, in
// the colour of --subject. It is told the app's colours (lib/theme.dart), and what it asks the app for is answered
// as the app would (lib/remote/page_answers.dart), for a made-up reader: a dozen real cards, the subjects, the books,
// the courses, the paths, their pictures, and --others readers' answers, 0 for a phone that cannot reach the server.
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
const MARKS = Object.fromEntries([...dart('lib/data/subject_icons.dart').matchAll(/^  '([^']+)': '([^']+)',/gm)].map(m => [m[1], m[2]]));
const SUBJECTS = [...topics.matchAll(/'(\w+)': _topic\('([^']+)', (?:kSpectrum\[(\d+)\]|(\w+))/g)].map(m => {
  const own = m[3] ? WHEEL[m[3]] : '#' + ((topics.match(new RegExp(`${m[4]}[^;]*?0xFF([0-9A-F]{6})`)) || [])[1] || 'FFC49B');
  return {id: m[1], name: m[2], colour: own, onColour: lit(own) > .34 ? '#10100C' : '#FFFFFF', mark: MARKS[m[2]] || '', mine: true, read: 3};
});
const SUBJECT = SUBJECTS.find(s => s.id === opt('subject', 'psychology')) || {colour: '#9B5CFF', onColour: '#FFFFFF'};
const CARDS = () => ['psychology', 'economics', 'space', 'history'].flatMap(t => {
  const dir = path.join(ROOT, 'tool/cards/bank', t), own = SUBJECTS.find(s => s.id === t) || SUBJECT;
  return fs.readdirSync(dir).filter(f => f.endsWith('.json')).map(f => JSON.parse(fs.readFileSync(path.join(dir, f), 'utf8'))).filter(c => c.pick === 2 && !c.disabled).slice(0, 3)
    .map(c => ({id: c.id, subject: t, colour: own.colour, onColour: own.onColour, question: c.question, answer: c.answer, read: true, saved: true, liked: false}));
});
const MANY = Number(opt('others', '1240'));
const read = f => JSON.parse(fs.readFileSync(path.join(ROOT, f), 'utf8')), en = t => typeof t === 'string' ? t : (t || {}).en || '';
const wears = s => { const own = SUBJECTS.find(x => x.id === s) || {colour: '#F2F1EC', onColour: '#10100C'}; return {subject: s, colour: own.colour, onColour: own.onColour}; };
// Their own list or all of it, `count` of them from the `from`th.
const page = (all, m, many = 60) => all.slice(m.from || 0, (m.from || 0) + (m.count || many));
let books, paths;
const BOOKS = () => books ||= (() => {
  const by = new Map(), dir = path.join(ROOT, 'tool/cards/bank');
  for (const t of fs.readdirSync(dir).filter(d => fs.statSync(path.join(dir, d)).isDirectory())) for (const f of fs.readdirSync(path.join(dir, t)).filter(f => /-book-.*\.json$/.test(f))) {
    const c = JSON.parse(fs.readFileSync(path.join(dir, t, f), 'utf8')); if (!c.book || c.disabled) continue;
    const b = by.get(c.book.id) || {id: c.book.id, title: c.book.title, author: c.book.author, year: c.book.year, ...wears(t), ideas: 0}; b.ideas++; by.set(b.id, b);
  }
  return [...by.values()].map((b, i) => ({...b, read: i < 2 ? 2 : i === 2 ? b.ideas : 0, minutes: 14, parts: 6, part: i < 2 ? 2 : 0, done: i === 2, mine: i % 9 === 0, free: i > 3 && i < 7}));
})();
const COURSES = () => read('web/courses/courses.json').courses.map((c, i) => {
  const lessons = c.parts.flatMap(p => p.lessons).map((l, n) => ({id: l.id, title: l.title, minutes: l.minutes, done: i === 0 && n < 2}));
  return {id: c.id, title: c.title, line: c.line, ...wears(c.subject), ...(c.color ? {colour: c.color} : {}), minutes: lessons.reduce((s, l) => s + l.minutes, 0), lessons, done: i === 0 ? 2 : 0};
});
const PATHS = () => paths ||= (() => { const doc = read('remote/paths.json'); return ['subjects', 'skills'].flatMap((kind, k) => Object.entries(doc[kind] || {}).map(([id, p], i) => {
  const chapters = p.chapters.map((c, n) => { const steps = (c.steps || []).map((s, j) => ({id: typeof s === 'string' ? s : s.id || s.theme || `${c.id}-${j}`, title: en(s.title) || `Step ${j + 1}`, kind: typeof s === 'string' && s.startsWith('step:') ? 'read' : 'cards', done: !i && !n && j < 2, waits: n > 0, locked: n > 0})); return {id: c.id, title: en(c.title), steps, done: steps.filter(s => s.done).length}; });
  return {id: k ? 'skill.' + id : id, name: k ? id[0].toUpperCase() + id.slice(1) : (SUBJECTS.find(s => s.id === id) || {}).name || id, line: en(p.line), ...wears(id), steps: chapters.reduce((s, c) => s + c.steps.length, 0), done: chapters.reduce((s, c) => s + c.done, 0), next: null, chapters};
})); })();
const PEOPLE = () => { const names = Object.fromEntries([...dart('lib/data/founders.dart').matchAll(/id: '([\w-]+)',\s*name: '([^']+)',\s*role: '([^']+)'/g)].map(m => [m[1], [m[2], m[3]]])); return Object.entries(names).map(([id, [name, role]]) => ({id, name, role, books: BOOKS().slice(0, 3).map(b => b.id)})); };
const RECORD = () => ({score: 412, week: 38, days: Array.from({length: 30}, (_, i) => 300 + i * 4), streak: 6, best: 11, finished: ['2026-12-28', '2026-12-29'], read: 143, saved: 12, liked: 7, answered: 96, right: 61, held: 24,
  skills: [...dart('lib/data/skills.dart').split('enum Skill {')[1].split(';')[0].matchAll(/^  (\w+)\(/gm)].map((m, i) => ({id: m[1], name: m[1][0].toUpperCase() + m[1].slice(1), colour: SUBJECTS[i % SUBJECTS.length].colour, score: 80 + i * 21, week: i % 4, mine: i < 3}))});
function picture(m) {
  const course = m.course && read('web/courses/courses.json').courses.find(c => c.id === m.course), own = m.path && (read('remote/paths.json').subjects[m.path] || {});
  const file = m.book ? `covers/${m.book}.jpg` : course ? (m.head && course.head) || course.front : own ? own.art : null;
  const at = m.person ? path.join(ROOT, 'assets/founders', m.person + '.webp') : m.card ? path.join(ROOT, 'web/cards/thumbs/poster', `${m.card}-${m.side === 'back' ? 'back' : 'front'}.webp`) : file && path.join(ROOT, 'web/cards', file);
  return at && fs.existsSync(at) ? `data:${typeOf(at)};base64,${fs.readFileSync(at).toString('base64')}` : null;
}
const of = (all, m, by) => page(all.filter(x => (!m.subject || x.subject === m.subject) && (!m.id || x.id === m.id) && (!by[m.of] || by[m.of](x))), m);
function answered(m, told) {
  if (m.what === 'cards') return page(CARDS().filter(c => !m.subject || c.subject === m.subject), m, 20);
  if (m.what === 'subjects') return SUBJECTS;
  if (m.what === 'books') return of(BOOKS(), m, {week: b => b.free, mine: b => b.mine, begun: b => b.read && !b.done, done: b => b.done});
  if (m.what === 'courses') return of(COURSES(), m, {begun: c => c.done && c.done < c.lessons.length, done: c => c.done === c.lessons.length});
  if (m.what === 'paths') return of(PATHS(), m, {subjects: p => !p.id.startsWith('skill.'), skills: p => p.id.startsWith('skill.'), begun: p => p.done});
  if (m.what === 'people') return PEOPLE();
  if (m.what === 'record') return RECORD();
  if (m.what === 'picture') return picture(m);
  const many = (told.asks || {})[m.id];
  if (m.what !== 'others' || !many || !MANY) return null;
  const at = Array.from({length: many}, (_, i) => Math.round(MANY * (i === many - 1 ? .24 : .76 / (many - 1)))); return {n: at.reduce((a, b) => a + b, 0), at, enough: MANY >= 5};
}

const WRONG = () => {
  const wrong = [], W = innerWidth, H = innerHeight;
  if (document.documentElement.scrollWidth > W + 1) wrong.push(`it is ${document.documentElement.scrollWidth} wide on a screen of ${W}`);
  // A page that goes on is scrolled, and so is a row; one that goes on by a finger's width only does not fit.
  const hides = e => /hidden|clip/.test(getComputedStyle(e).overflowY), more = hides(document.body) || hides(document.documentElement) ? 0 : document.scrollingElement.scrollHeight - H;
  if (more > 1 && more < 120) wrong.push(`it scrolls by ${Math.round(more)}: it all fits, or there is more of it`);
  const row = e => { for (let p = e.parentElement; p; p = p.parentElement) if (/auto|scroll/.test(getComputedStyle(p).overflowX) && p.scrollWidth > p.clientWidth + 1) return true; return false; };
  // Waiting its turn: seen through, or not there yet, itself or what it is in.
  const unseen = e => { if (getComputedStyle(e).visibility === 'hidden') return true; for (let p = e; p && p !== document.body; p = p.parentElement) if (Number(getComputedStyle(p).opacity) < .05) return true; return false; };
  for (const e of document.querySelectorAll('body *')) {
    const s = getComputedStyle(e), r = e.getBoundingClientRect();
    if (s.display === 'none' || !r.width || !r.height || unseen(e)) continue;
    const own = [...e.childNodes].filter(n => n.nodeType === 3 && n.textContent.trim()).map(n => n.textContent.trim()).join(' ');
    if (own && !['SCRIPT', 'STYLE'].includes(e.tagName)) {
      if (parseFloat(s.fontSize) < 12) wrong.push(`“${own.slice(0, 40)}” is set at ${s.fontSize}`);
      if (((r.left < -1 || r.right > W + 1) && !row(e)) || r.top < -1 || (r.bottom > H + 1 && more < 1)) wrong.push(`“${own.slice(0, 40)}” runs off the screen`);
      if (e.scrollWidth > e.clientWidth + 2 && s.overflow !== 'visible' && e.clientWidth) wrong.push(`“${own.slice(0, 40)}” is cut`);
    }
    if (e.tagName === 'BUTTON' && (r.height < 44 || r.width < 44)) wrong.push(`the button “${own.slice(0, 40)}” is ${Math.round(r.width)} by ${Math.round(r.height)}`);
  }
  // Two pieces of text one over the other.
  const said = [...document.querySelectorAll('h1,h2,h3,p,button,.said')].filter(e => e.textContent.trim() && e.getClientRects().length && !unseen(e)).map(e => [e, e.getBoundingClientRect()]);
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
      if (/^wait \d+$/.test(press[i])) { await page.waitForTimeout(Number(press[i].slice(5))); await shot(String(i + 1)); continue; }
      if (/^[01]?\.?\d+$/.test(press[i])) {
        // A finger from the slider's own knob to where it is wanted.
        const to = Number(press[i]), at = await page.evaluate(() => { for (const s of document.querySelectorAll('[role=slider]')) { const r = s.getBoundingClientRect(); if (r.left >= 0 && r.right <= innerWidth + 1 && r.width) return [r.left, r.top + r.height / 2, r.width, Number(s.getAttribute('aria-valuenow')) / 100]; } return null; });
        if (!at) { wrong.push(`${i + 1}: there is no slider to move`); break; }
        const x = v => at[0] + 26 + v * (at[2] - 52);
        await page.mouse.move(x(at[3]), at[1]); await page.mouse.down(); await page.mouse.move(x(to), at[1], {steps: 12}); await page.mouse.up();
        await shot(String(i + 1)); continue;
      }
      const found = page.getByRole('button', {name: press[i], exact: true}).filter({visible: true});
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
