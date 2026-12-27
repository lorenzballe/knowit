// Photographs every free card's page, its front and its back, as the small pictures the app shows
// where a card is not opened: the day's five once read, the saved and liked shelves, Explore's feed.
//
//   node tool/cards/thumbs.cjs                 every page whose picture is missing or older than it
//   node tool/cards/thumbs.cjs <id> <id> ...   those pages, again
//
// A page is opened as the app opens it (the app's bridge in front, the kit and its fonts served from
// docs/cards/kit, nothing from the network), at the card's size on a 402-wide phone, at night. The
// front is taken once the page says it is ready and its entrance has come to rest, its drawing as it
// ends; the back once Kit.play has played it through and it, too, has come to rest. Each is a WebP under web/cards/thumbs/, and thumbs/index.json
// keeps the hash of the page each was taken from (tool/cards/bundle.py names the pictures with it,
// and leaves a card without pictures until they are taken).
//
// A hard card is read ringed (lib/widgets/hard_ring.dart), so it is also taken ringed: told the colours the app
// tells its page (env.hard, tool/cards/hard_env.cjs), at night (<id>-ringed-front, -back) and on the day paper
// (<id>-ringed-day-front, -back), the ring itself left to the app, which draws it round the picture. Its own pictures
// stay as they were, for the builds that draw it as it was. thumbs/ringed.json keeps the hash those were taken
// under: the page's with the ring's edition (RINGED), so a page changed or a ring changed is taken again, under a
// new name the phones fetch anew.
const path = require('path'), fs = require('fs'), crypto = require('crypto');
let pw; try { pw = require('playwright'); } catch { pw = require('/opt/node22/lib/node_modules/playwright'); }
const hardEnv = require('./hard_env.cjs');

const ROOT = path.join(__dirname, '../..');
const BANK = path.join(ROOT, 'tool/cards/bank');
const KIT = path.join(ROOT, 'docs/cards/kit');
const OUT = path.join(ROOT, 'web/cards/thumbs');
const INDEX = path.join(OUT, 'index.json');
const RINGED_INDEX = path.join(OUT, 'ringed.json');
// The photographs as taken, before tool/cards/thumbs_webp.py makes them small.
const RAW = path.join(require('os').tmpdir(), 'astute-thumbs');
const RAW_SHELF = RAW + '-shelf';
const vendor = path.join(KIT, 'vendor');
const executablePath = fs.existsSync('/opt/pw-browsers/chromium') ? '/opt/pw-browsers/chromium' : undefined;
const local = url => { const base = url.split('?')[0].split('/').pop(); for (const d of [vendor, path.join(vendor, 'gsap-plugins')]) { const p = path.join(d, base); if (fs.existsSync(p)) return p; } return null; };
const TYPES = {'.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.woff2': 'font/woff2', '.wasm': 'application/wasm', '.json': 'application/json', '.html': 'text/html', '.png': 'image/png', '.svg': 'image/svg+xml'};
const typeOf = p => TYPES[path.extname(p)] || 'application/octet-stream';
// The card on Today on a 402-wide phone (card_check.cjs, "medium"), photographed at two and a half
// times its size: the large pictures, for the places that show a card at full width, are these as
// taken; the small ones, for shelves and tiles, are made from them (thumbs_webp.py).
const SIZE = {width: 366, height: 606}, SCALE = 2.5;
// The finished day's shelf sets every card on the proportion of 324 by 452 its cards in words are drawn
// on: a picture taken at the deck's 366 by 606 had to shrink into it, its words smaller and a band of
// ground either side. So each page is also taken at the shelf's proportion, into thumbs/shelf/: 366
// across like the deck's, so the page has nearly the room it has there and its drawing, drawn again
// at that size, is not squashed (taken at 324 by 452 it was, on a card of Space).
// 23 December 2026: as tall as the card stands on the owner's phone (339 by 524), so the picture fills it to the foot.
const SHELF = {width: 366, height: 566};
// How low a poster's content goes: to the line of the app's Tap to flip, 57 of its 566 from the foot, no higher (the
// owner, 23 December 2026: "il limite è il livello di tap to flip").
const low = tall => `html.kit-preview body .card .foot.foot{min-height:${tall}px!important;height:${tall}px}`;
const LOW = low(19);
// On the front the drawing stops higher, clear of Tap to flip (the owner, 24 December 2026: it nearly touched it).
const LOW_FRONT = low(33);
// Two whose drawing, given a little less room, sets itself out small: they keep the room they had.
const ROOMY = new Set(['psychology-pupil-pick', 'science-snow-flips-friction']);
const ORIGIN = 'https://card.astute/';
// What speaks of the answer played: what "you" said, did or guessed, the mark of your guess on a scale ("You: 44%"), your
// bet. The back is shown for a card someone read, with their own answer, which the photographer's is not.
const YOU = String.raw`\b(you (said|were|guessed|picked|chose|put|answered|placed|went|stood|lean|braked|broke|paid|step out)|your (guess|pick|answer|choice|bet|estimate|order|limit|door|tap|first slip))\b|\byou:? ?[−+×x$€£~≈-]? ?\d|^bet:`;
// The pictures' edition, as tool/cards/bundle.py keeps it (PICTURES): bumped when the kit changes how
// every page is drawn, so every picture is taken again under a new name.
const PICTURES = '\n<!-- pictures 5 -->';
const hashOf = html => crypto.createHash('sha256').update(html + PICTURES, 'utf8').digest('hex').slice(0, 12);
// The ring's edition, as tool/cards/bundle.py keeps it (RINGED): bumped when a hard card's look ringed changes (its
// colours in lib/widgets/hard_ring.dart and tool/cards/hard_env.cjs, the kit's ring()), so every hard card's ringed
// pictures are taken again under a new name.
const RINGED = '\n<!-- ringed 1 -->';
const ringedHashOf = html => crypto.createHash('sha256').update(html + PICTURES + RINGED, 'utf8').digest('hex').slice(0, 12);
// A hard card's two looks ringed: the name its pictures carry, the paper, and the colours its page is told.
const LOOKS = [{name: 'ringed', theme: 'dark', day: false}, {name: 'ringed-day', theme: 'light', day: true}];
const hard = card => card.meta.difficulty === 'hard';

function pages() {
  const out = [];
  for (const topic of fs.readdirSync(BANK)) {
    const dir = path.join(BANK, topic);
    if (!fs.statSync(dir).isDirectory()) continue;
    for (const f of fs.readdirSync(dir)) {
      if (!f.endsWith('.html')) continue;
      const json = path.join(dir, f.replace(/\.html$/, '.json'));
      if (!fs.existsSync(json)) continue;
      const html = fs.readFileSync(path.join(dir, f), 'utf8');
      if (!/Kit\.single\(\)/.test(html)) continue;
      out.push({id: f.replace(/\.html$/, ''), html, meta: JSON.parse(fs.readFileSync(json, 'utf8'))});
    }
  }
  return out;
}

// Whether what moves on the page has come to rest: no GSAP animation still to run (one paused, one
// under a paused timeline, or one that repeats forever is waiting, not moving) and no CSS animation
// of a set length still running.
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
  for (const a of document.getAnimations()) {
    if (a.playState === 'running' && a.effect?.getTiming?.().iterations !== Infinity) moving++;
  }
  return moving === 0;
};

// Waits at least [least] ms, then until the page is still, up to [most] ms: a card's picture shows
// its drawing as it ends, not halfway through coming in (the owner: the question side, with its
// animation already finished). A page that keeps moving is taken at [most].
async function settle(page, least, most) {
  await page.waitForTimeout(least);
  for (let waited = least; waited < most; waited += 100) {
    if (await page.evaluate(`(${STILL.toString()})()`)) break;
    await page.waitForTimeout(100);
  }
  // The frame after the last change, drawn.
  await page.waitForTimeout(150);
}

// The shelf's front as a poster. The card has been read: its answers to tap, its How sure and its instructions are dead
// there, and took half the card from its question and its drawing (the owner, 23 December 2026: "lo spazio non è per
// niente ottimizzato"). Read off the page as it stands: the rows that only hold controls, and the largest size the
// question keeps to three lines at. The page is then opened again with those rules in place from the start, so its
// drawing is drawn for the room it now has. A page whose answers are its picture (no drawing of its own) keeps them.
const POSTER = () => {
  const inn = document.querySelector('.card .in'), q = document.querySelector('.card .q'), stage = document.querySelector('.card .stagebox');
  if (!inn || !q || !stage) return '';
  const drawn = [...stage.querySelectorAll('svg,canvas')].filter(e => { const b = e.getBoundingClientRect(); return b.width * b.height > 366 * 566 * .1; });
  const path = el => { const out = []; for (let e = el; e && e !== inn; e = e.parentElement) out.unshift(`:nth-child(${[...e.parentElement.children].indexOf(e) + 1})`); return '.card .in>' + out.join('>'); };
  let css = '';
  if (drawn.length) {
    const gone = new Set();
    for (const c of document.querySelectorAll('.card .in button,.card .in input,.card .in [role="slider"],.card .in [role="button"]')) {
      if (c.closest('svg') || c.querySelector('svg,canvas,img') || !c.getClientRects().length) continue;
      let top = c, inFlow = true;
      for (let e = c; e && e !== stage && e !== inn; e = e.parentElement) {
        if (e.querySelector('svg,canvas,img,.q')) break;
        top = e;
      }
      for (let e = c; e && e !== top.parentElement; e = e.parentElement) if (['absolute', 'fixed'].includes(getComputedStyle(e).position)) inFlow = false;
      if (inFlow) gone.add(top);
    }
    // Lines that only say what to do with what is gone.
    for (const e of document.querySelectorAll('.card .in p,.card .in .hint')) {
      const t = e.textContent.trim();
      if (e.getClientRects().length && !e.closest('svg') && t.length < 90 && /^(pick|tap|choose|drag|slide|guess|press|swipe|place|vote|say|hold|type|set|move)\b/i.test(t)) gone.add(e);
    }
    for (const e of gone) css += `${path(e)}{display:none!important}`;
    css += '.card .in #sure,.card .in>.say,.card .stagebox>.say{display:none!important}';
  }
  const size = parseFloat(getComputedStyle(q).fontSize), most = drawn.length ? 3 : 4;
  let best = size;
  for (let f = 33; f > size; f -= 1) {
    q.style.setProperty('font-size', f + 'px', 'important');
    if (q.getBoundingClientRect().height <= f * 1.13 * most + 2 && q.scrollWidth <= q.clientWidth + 1) { best = f; break; }
  }
  return css + `.card .q{font-size:${best}px!important;line-height:1.1!important}`;
};

// The shelf's pictures: its front as a poster, its back as the page has it.
async function shootShelf(browser, card, look = null, fronts = false) {
  const at = {size: SHELF, raw: RAW_SHELF, look};
  const css = await shoot(browser, card, {...at, poster: true});
  await shoot(browser, card, {...at, only: 'front', css});
  if (!fronts) await shoot(browser, card, {...at, only: 'back'});
}

// Takes a page's front and back at [size] into [raw]: as it is, or, with [look] (one of LOOKS), a hard card ringed,
// its pictures named after the look (<id>-ringed-front.png).
async function shoot(browser, card, {size = SIZE, raw = RAW, look = null, poster = false, only = null, css = ''} = {}) {
  const page = await browser.newPage({viewport: size, deviceScaleFactor: SCALE});
  const heard = [];
  await page.exposeFunction('__astuteHeard', t => heard.push(JSON.parse(t)));
  const web = card.meta.web || {};
  const name = look ? `${card.id}-${look.name}` : card.id;
  const env = {mode: 'app', theme: look ? look.theme : 'dark', lang: 'en', calm: false, sound: false, touch: web.touch || 'taps', platform: 'ios', shown: true,
    size: {w: size.width, h: size.height}, safe: {top: 0, right: 0, bottom: 0, left: 0}, corner: {w: 88, h: 37}, subject: {key: card.meta.topic},
    // A picture, not the card played: no Go deeper and no source at its foot, Tap to flip as a native card's picture has.
    preview: true, flip: 'TAP TO FLIP',
    ...(look ? {hard: hardEnv(card.meta.topic, {day: look.day})} : {})};
  const bridge = fs.readFileSync(path.join(KIT, 'astute-bridge.js'), 'utf8');
  // The shelf's own dress: the app sets Tap to flip itself, level with its save and share, so the picture leaves it out;
  // and, on a poster, what this page was found to need ([css], below).
  if (size === SHELF) await page.addInitScript(c => {
    const put = () => { const el = document.createElement('style'); el.textContent = c; document.documentElement.appendChild(el); };
    if (document.documentElement) put(); else new MutationObserver((_, o) => { if (document.documentElement) { o.disconnect(); put(); } }).observe(document, {childList: true});
  }, 'html.kit-preview .kit-flip{visibility:hidden!important}' + ((poster || only === 'front') && !ROOMY.has(card.id) ? LOW_FRONT : LOW) + css);
  // A number keeps its unit on its line, whatever size the question is set at.
  if (size === SHELF) await page.addInitScript(() => document.addEventListener('DOMContentLoaded', () => {
    const q = document.querySelector('.card .q'); if (!q) return;
    const walk = document.createTreeWalker(q, NodeFilter.SHOW_TEXT);
    while (walk.nextNode()) walk.currentNode.data = walk.currentNode.data.replace(/(\d) (?=(g|kg|mg|m|km|cm|mm|l|ml|℮|%|°|cal|kcal|min|s|h|am|pm)\b|℮|%|°)/g, '$1\u00a0').replace(/ (?=℮)/g, '\u00a0');
  }, true));
  await page.addInitScript(() => { const P = CanvasRenderingContext2D.prototype; for (const f of ['fillText', 'strokeText']) { const draw = P[f]; P[f] = function (t, ...at) { if (!(window.__notMine && window.__notMine.test(String(t)))) draw.call(this, t, ...at); }; } });
  await page.addInitScript(([e, b]) => { window.ASTUTE_ENV = e; window.ASTUTE_SEND = t => window.__astuteHeard(t); (0, eval)(b); }, [env, bridge]);
  await page.route('**/*', r => {
    const url = r.request().url();
    if (url === ORIGIN + 'card.html') return r.fulfill({body: card.html, contentType: 'text/html'});
    if (url.startsWith(ORIGIN + 'kit/')) { const p = path.join(KIT, decodeURIComponent(url.slice(ORIGIN.length + 4).split('?')[0])); return fs.existsSync(p) ? r.fulfill({path: p, contentType: typeOf(p)}) : r.abort(); }
    if (/^https:\/\/(cdn\.jsdelivr\.net|cdnjs\.cloudflare\.com|unpkg\.com)\//.test(url)) { const p = local(url); if (p) return r.fulfill({path: p, contentType: typeOf(p)}); }
    if (/^https:\/\/fonts\.googleapis\.com\/css2/.test(url)) return r.fulfill({body: fs.readFileSync(path.join(KIT, 'fonts.css'), 'utf8').replace(/url\(fonts\//g, `url(${ORIGIN}kit/fonts/`), contentType: 'text/css'});
    if (url.startsWith('data:') || url.startsWith('blob:')) return r.continue();
    return r.abort();
  });
  try {
    await page.goto(ORIGIN + 'card.html');
    for (let t = 0; t < 60 && !heard.some(m => m.t === 'ready'); t++) await page.waitForTimeout(100);
    if (!heard.some(m => m.t === 'ready')) throw new Error('never ready');
    await settle(page, 1500, 8000);
    if (poster) return await page.evaluate(POSTER);
    if (only !== 'back') await page.screenshot({path: path.join(raw, `${name}-front.png`)});
    if (only === 'front') return;
    await page.evaluate(you => { window.__notMine = new RegExp(you, 'i'); window.__tag = document.querySelector('.card .label .tag')?.textContent; }, YOU);
    const played = await page.evaluate(async () => { const f = typeof Kit !== 'undefined' && Kit.play && Kit.play[document.querySelector('.card')?.id]; if (!f) return false; await f(); return true; });
    if (!played) throw new Error('no Kit.play');
    await settle(page, 3200, 9000);
    // What speaks of the answer played (the kit's verdict line, and any line or label YOU finds) is hidden, its room
    // kept, before the picture.
    // A sentence of the reader's own in the midst of others is marked by its page (data-you): the others close up on it,
    // and a drawing given the room it leaves draws itself again, so the labels are looked at after that.
    const marked = await page.evaluate(() => { const own = [...document.querySelectorAll('.card [data-you]')].filter(el => el.getClientRects().length); own.forEach(el => { el.style.display = 'none'; }); return own.length; });
    if (marked) await settle(page, 1200, 6000);
    await page.evaluate(() => {
      const YOU = window.__notMine, SHAPE = /^(line|rect|circle|ellipse|path|polygon)$/;
      document.querySelectorAll('.card [data-you]').forEach(el => { el.style.display = 'none'; });
      document.querySelectorAll('.grade').forEach(el => { el.style.visibility = 'hidden'; });
      // And a tag that turned into the verdict ("NOT QUITE") says again what it said.
      const tag = document.querySelector('.card .label .tag'); if (tag && window.__tag && tag.textContent !== window.__tag) tag.textContent = window.__tag;
      for (const el of document.querySelectorAll('.card *')) {
        // The question, the tag and the line to keep speak to every reader ("a choice you were already making").
        if (el.closest('.keep, .q, .tag, [data-you]')) continue;
        const own = [...el.childNodes].filter(n => n.nodeType === 3).map(n => n.textContent).join(' ').trim();
        // So does a paragraph that comes to "your guess" further on; what it says of this answer, its page marks.
        const at = own.search(YOU); if (at < 0 || (at > 0 && own.length > 60)) continue;
        // A paragraph that opens on it is all about it.
        const p = /^(B|STRONG|SPAN|I|EM)$/.test(el.tagName) ? el.closest('p') : null;
        (p && !p.closest('.keep') && p.textContent.trim().startsWith(own) ? p : el).style.visibility = 'hidden';
        // A label in a drawing goes with its mark (the pin, the line that led from it, the pill it is written on), when
        // the two have a group of their own.
        const g = el.closest('g');
        if (g && g.children.length < 6 && [...g.children].every(c => c === el || SHAPE.test(c.tagName))) g.style.visibility = 'hidden';
        // And a verdict of the page's own with the tick beside it.
        const row = el.parentElement;
        if (!el.closest('svg') && row && row.querySelector(':scope>svg') && [...row.children].every(c => c === el || c.tagName === 'svg')) row.style.visibility = 'hidden';
      }
    });
    await page.waitForTimeout(100);
    await page.screenshot({path: path.join(raw, `${name}-back.png`)});
  } finally {
    await page.close();
  }
}

// Whether a picture of [name] (an id, or an id and a look) is on disk in every size the app asks for.
const taken = name => ['', 'large', 'poster'].every(d => fs.existsSync(path.join(OUT, d, `${name}-back.webp`)));

(async () => {
  fs.mkdirSync(OUT, {recursive: true}); fs.rmSync(RAW, {recursive: true, force: true}); fs.mkdirSync(RAW, {recursive: true});
  fs.rmSync(RAW_SHELF, {recursive: true, force: true}); fs.mkdirSync(RAW_SHELF, {recursive: true});
  const index = fs.existsSync(INDEX) ? JSON.parse(fs.readFileSync(INDEX, 'utf8')) : {};
  const ringed = fs.existsSync(RINGED_INDEX) ? JSON.parse(fs.readFileSync(RINGED_INDEX, 'utf8')) : {};
  const all = pages();
  // --shelf-only takes the shelf's pictures and nothing else: for pages whose others are current.
  const shelfOnly = process.argv.includes('--shelf-only') || process.argv.includes('--shelf-fronts');
  // --shelf-fronts takes the shelf's fronts alone;
  const fronts = process.argv.includes('--shelf-fronts');
  const named = new Set(process.argv.slice(2).filter(a => !a.startsWith('--')));
  // --all-shelf with it takes every one again;
  const everyShelf = process.argv.includes('--all-shelf');
  const shelfMissing = c => everyShelf || !fs.existsSync(path.join(OUT, 'poster', `${c.id}-back.webp`));
  // What each page needs taken: its own pictures, and on a hard card those ringed, each where they are missing or
  // were taken from another page (or another ring) than this.
  const plainStale = c => named.size ? named.has(c.id) : shelfOnly ? shelfMissing(c) : index[c.id] !== hashOf(c.html) || !taken(c.id);
  const ringStale = c => hard(c) && !shelfOnly && (named.size ? named.has(c.id) : shelfOnly ? shelfMissing(c) : ringed[c.id] !== ringedHashOf(c.html) || LOOKS.some(l => !taken(`${c.id}-${l.name}`)));
  const todo = all.filter(c => plainStale(c) || ringStale(c));
  const browser = await pw.chromium.launch({executablePath});
  let done = 0, failed = [];
  const queue = [...todo];
  const save = () => {
    const live = new Set(all.map(c => c.id)), hardLive = new Set(all.filter(hard).map(c => c.id));
    const sorted = (ix, keep) => Object.fromEntries(Object.keys(ix).filter(k => keep.has(k)).sort().map(k => [k, ix[k]]));
    fs.writeFileSync(INDEX, JSON.stringify(sorted(index, live), null, 1) + '\n');
    fs.writeFileSync(RINGED_INDEX, JSON.stringify(sorted(ringed, hardLive), null, 1) + '\n');
  };
  async function worker() {
    for (let c = queue.shift(); c; c = queue.shift()) {
      const plain = plainStale(c), ring = ringStale(c);
      let plainTaken = false;
      try {
        if (plain) {
          if (!shelfOnly) await shoot(browser, c);
          await shootShelf(browser, c, null, fronts);
          index[c.id] = hashOf(c.html); plainTaken = true;
        }
        if (ring) {
          delete ringed[c.id];
          for (const look of LOOKS) { if (!shelfOnly) await shoot(browser, c, {look}); await shootShelf(browser, c, look); }
          ringed[c.id] = ringedHashOf(c.html);
        }
        done++;
      } catch (e) {
        // What was not taken is named nowhere (bundle.py leaves the card without it) and taken again next time.
        failed.push(`${c.id} (${e.message})`); if (plain && !plainTaken) delete index[c.id]; if (ring) delete ringed[c.id];
      }
      if ((done + failed.length) % 20 === 0) { save(); console.log(`${done + failed.length} of ${todo.length}`); }
    }
  }
  // Three pages at once, or as many as THUMBS_WORKERS says: a page spends most of its time waiting.
  await Promise.all(Array.from({length: Number(process.env.THUMBS_WORKERS) || 3}, worker));
  await browser.close();
  // Pictures of pages no longer in the bank go, and the ringed ones of a card no longer hard.
  const live = new Set(all.map(c => c.id)), hardLive = new Set(all.filter(hard).map(c => c.id));
  for (const dir of [OUT, path.join(OUT, 'large'), path.join(OUT, 'poster'), path.join(OUT, 'shelf')]) {
    if (!fs.existsSync(dir)) continue;
    for (const f of fs.readdirSync(dir)) {
      const m = f.match(/^(.*?)(-ringed(?:-day)?)?-(front|back)\.webp$/);
      if (m && (m[2] ? !hardLive.has(m[1]) : !live.has(m[1]))) fs.unlinkSync(path.join(dir, f));
    }
  }
  const made = require('child_process').spawnSync('python3', [path.join(__dirname, 'thumbs_webp.py'), RAW, OUT], {stdio: 'inherit'});
  if (made.status !== 0) { console.error('the pictures could not be made small'); process.exit(1); }
  const shelf = require('child_process').spawnSync('python3', [path.join(__dirname, 'thumbs_webp.py'), RAW_SHELF, path.join(OUT, 'poster'), '--one'], {stdio: 'inherit'});
  if (shelf.status !== 0) { console.error("the shelf's pictures could not be made"); process.exit(1); }
  save();
  console.log(`${done} pages photographed, ${all.length - todo.length} already current${failed.length ? `; failed: ${failed.join(', ')}` : ''}`);
})().catch(e => { console.error(e); process.exit(1); });
