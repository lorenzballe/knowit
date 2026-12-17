// Astute's own book covers, drawn from a template and photographed.
//
//   node tool/books/covers/render.cjs --out remote/books/<id> --name cover.jpg <id>
//   node tool/books/covers/render.cjs --out <dir> --all          # every book
//   node tool/books/covers/render.cjs --sheet <dir> --out <png>  # a contact sheet
//
// A cover is the app's own: the subject's colour with depth, a bold simple
// drawing of the book's idea in flat shapes (art.cjs), the title in
// Fraunces at the largest size its whole words fit, and the author in
// Figtree. Nothing on it is the publisher's: no artwork, no lettering, no
// layout. 600 x 900 pixels, JPEG, two by three like every cover in the app.
//
// The title and author come from the bank (tool/cards/bank, the `book` of
// a book's cards) or, for a book published from the server, from
// remote/books/<id>/book.json.
'use strict';

const fs = require('fs');
const os = require('os');
const path = require('path');
const { chromium } = require('playwright');
const { ART } = require('./art.cjs');

const ROOT = path.resolve(__dirname, '..', '..', '..');
const FONTS = path.join(ROOT, 'assets', 'fonts');

// The subjects' colours (lib/data/topics.dart).
const COLOURS = {
  space: '#2B5CFF', technology: '#00A6FF', language: '#00D9D9', nature: '#00D451',
  economics: '#FFE600', pop_culture: '#FF3D7F', science: '#00E5A0', maths: '#0E9A70',
  history: '#FFB000', psychology: '#9B5CFF', weird_facts: '#E040FB', human_body: '#FF2D5F',
  thinking: '#F2F1EC', philosophy: '#4C6FFF', sport: '#A6FF00', cinema: '#6E3AFF',
  music: '#C13AFF', art: '#FF00A8', medicine: '#FF3B30', food: '#FF7A1A', life: '#FFC49B',
};

const W = 600;
const H = 900;

function rgb(hex) {
  const n = parseInt(hex.slice(1), 16);
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
}
function hex([r, g, b]) {
  return '#' + [r, g, b].map((v) => Math.round(Math.max(0, Math.min(255, v))).toString(16).padStart(2, '0')).join('');
}
function mix(a, b, t) {
  const x = rgb(a), y = rgb(b);
  return hex(x.map((v, i) => v + (y[i] - v) * t));
}
function luminance(c) {
  const lin = rgb(c).map((v) => {
    v /= 255;
    return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
  });
  return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2];
}

/// The colours of a cover of [topic]: the app's rule for ink (black on a
/// colour lighter than 0.34, white otherwise), and the tones of the drawing.
function palette(topic) {
  const g = COLOURS[topic] || '#6E6AF7';
  const darkInk = luminance(g) > 0.34;
  const [r, gg, b] = rgb(g);
  const paper = luminance(g) > 0.75 && Math.max(r, gg, b) - Math.min(r, gg, b) < 40;
  const k = darkInk ? '#10100C' : '#FFFFFF';
  return {
    g,
    k,
    d: mix(g, '#0B0B14', darkInk ? 0.42 : 0.5),
    m: mix(g, '#0B0B14', darkInk ? 0.2 : 0.25),
    l: paper ? mix(g, '#0B0B14', 0.07) : mix(g, '#FFFFFF', 0.45),
    // On a ground nearly white (Thinking), "white" is a paper grey, so
    // it still reads as a shape.
    w: paper ? mix(g, '#0B0B14', 0.13) : darkInk ? '#FFFDF6' : '#FFFFFF',
    hi: mix(g, '#FFFFFF', darkInk ? 0.35 : 0.22),
    lo: mix(g, '#0B0B14', darkInk ? 0.22 : 0.42),
    darkInk,
  };
}

/// Every book, by id: from the bank, then the server's own.
function books() {
  const out = {};
  const bank = path.join(ROOT, 'tool', 'cards', 'bank');
  for (const dir of fs.readdirSync(bank)) {
    const d = path.join(bank, dir);
    if (!fs.statSync(d).isDirectory()) continue;
    for (const f of fs.readdirSync(d)) {
      if (!f.endsWith('.json')) continue;
      const card = JSON.parse(fs.readFileSync(path.join(d, f), 'utf8'));
      const b = card.book;
      if (!b || out[b.id]) continue;
      out[b.id] = { id: b.id, title: b.title, author: b.author, topic: card.topic };
    }
  }
  for (const root of [path.join(ROOT, 'remote', 'books'), path.join(ROOT, 'remote', 'examples', 'books-new-book')]) {
    if (!fs.existsSync(root)) continue;
    for (const id of fs.readdirSync(root)) {
      const f = path.join(root, id, 'book.json');
      if (!fs.existsSync(f)) continue;
      const b = JSON.parse(fs.readFileSync(f, 'utf8'));
      if (typeof b.title === 'string' && typeof b.subject === 'string') {
        out[b.id || id] = { id: b.id || id, title: b.title, author: b.author, topic: b.subject };
      }
    }
  }
  return out;
}

function esc(s) {
  return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
}

/// The page that is the cover of [book].
function page(book) {
  const p = palette(book.topic);
  const art = ART[book.id];
  if (!art) throw new Error(`no picture for ${book.id} in art.cjs`);
  const fontUrl = (f) => 'file://' + path.join(FONTS, f);
  return `<!doctype html><html><head><meta charset="utf-8"><style>
@font-face{font-family:Fraunces;src:url('${fontUrl('Fraunces.ttf')}');font-weight:100 900}
@font-face{font-family:Figtree;src:url('${fontUrl('Figtree.ttf')}');font-weight:300 900}
html,body{margin:0;padding:0;background:#000}
.cover{position:relative;width:${W}px;height:${H}px;overflow:hidden;
  --g:${p.g};--k:${p.k};--d:${p.d};--m:${p.m};--l:${p.l};--w:${p.w};
  background:
    radial-gradient(120% 80% at 8% 0%, ${p.hi} 0%, transparent 60%),
    radial-gradient(110% 90% at 100% 100%, ${p.lo} 0%, transparent 62%),
    ${p.g};}
.grain{position:absolute;inset:0;opacity:.07;mix-blend-mode:overlay;
  background-image:url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='160' height='160'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='.9' numOctaves='2' stitchTiles='stitch'/></filter><rect width='100%' height='100%' filter='url(%23n)'/></svg>");}
svg.art{position:absolute;left:0;top:0;width:${W}px;height:${H}px}
.d{fill:var(--d)}.m{fill:var(--m)}.l{fill:var(--l)}.w{fill:var(--w)}.k{fill:var(--k)}.g{fill:var(--g)}
.s{fill:#000;opacity:.18}.s2{fill:#06060c}
.words{position:absolute;left:52px;right:52px;top:56px;color:${p.k}}
.author{font-family:Figtree;font-weight:700;font-size:23px;letter-spacing:.12em;text-transform:uppercase;
  opacity:${p.darkInk ? 0.78 : 0.86};margin:0 0 18px}
.title{display:block;overflow:visible;font-family:Fraunces;font-weight:700;font-variation-settings:'opsz' 144, 'SOFT' 30, 'WONK' 0;
  line-height:.98;letter-spacing:-.022em;margin:0;text-wrap:balance;hyphens:none;overflow-wrap:normal;word-break:keep-all}
.rule{width:56px;height:6px;border-radius:3px;background:${p.k};opacity:.9;margin:0 0 22px}
</style></head><body>
<div class="cover" id="cover">
  <svg class="art" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${art}</svg>
  <div class="grain"></div>
  <div class="words" id="words">
    <div class="rule"></div>
    <p class="author">${esc(book.author)}</p>
    <h1 class="title" id="title">${esc(book.title)}</h1>
  </div>
</div>
<script>
// The largest size at which every word of the title fits the width whole
// and the words fit above the picture, at most four lines.
(async () => {
  await document.fonts.ready;
  const t = document.getElementById('title');
  const words = document.getElementById('words');
  const room = ${W - 104};
  const bottom = 440;
  t.style.width = room + 'px';
  for (let size = 112; size >= 44; size -= 2) {
    t.style.fontSize = size + 'px';
    // A word wider than the line spills out of it, never broken.
    const spill = t.scrollWidth > room + 1;
    const lines = Math.round(t.getBoundingClientRect().height / (size * 0.98));
    const end = words.getBoundingClientRect().bottom;
    if (!spill && lines <= 4 && end <= bottom) break;
  }
  document.body.dataset.ready = '1';
})();
</script></body></html>`;
}

function sheet(dir, files) {
  const tiles = files.map((f) => `<figure><img src="file://${path.join(dir, f)}"><figcaption>${esc(f.replace(/\.(jpg|png|webp)$/, ''))}</figcaption></figure>`).join('');
  return `<!doctype html><html><head><meta charset="utf-8"><style>
@font-face{font-family:Figtree;src:url('file://${path.join(FONTS, 'Figtree.ttf')}')}
body{margin:0;padding:32px;background:#111;font-family:Figtree;color:#ccc}
.grid{display:grid;grid-template-columns:repeat(8,180px);gap:22px 18px}
figure{margin:0}img{width:180px;height:270px;border-radius:8px;display:block;box-shadow:0 6px 18px rgba(0,0,0,.5)}
figcaption{font-size:11px;margin-top:6px;line-height:1.25;word-break:break-word}
</style></head><body><div class="grid">${tiles}</div></body></html>`;
}

// A page is opened from a file, so it may load the fonts and pictures
// beside it (a page set from a string may not).
const SCRATCH = fs.mkdtempSync(path.join(os.tmpdir(), 'covers-'));
let pages = 0;
function asFile(html) {
  const f = path.join(SCRATCH, `p${pages++}.html`);
  fs.writeFileSync(f, html);
  return 'file://' + f;
}

async function main() {
  const args = process.argv.slice(2);
  const opt = (name) => {
    const i = args.indexOf(name);
    if (i < 0) return null;
    const v = args[i + 1];
    args.splice(i, 2);
    return v;
  };
  const out = opt('--out');
  const name = opt('--name');
  const sheetDir = opt('--sheet');
  const all = args.includes('--all');
  const ids = args.filter((a) => !a.startsWith('--'));
  const browser = await chromium.launch();
  try {
    if (sheetDir) {
      const files = fs.readdirSync(sheetDir).filter((f) => /\.(jpg|png|webp)$/.test(f)).sort();
      const pg = await browser.newPage({ viewport: { width: 32 * 2 + 8 * 180 + 7 * 18, height: 400 } });
      await pg.goto(asFile(sheet(path.resolve(sheetDir), files)), { waitUntil: 'load' });
      await pg.screenshot({ path: out, fullPage: true });
      console.log(`sheet of ${files.length} covers: ${out}`);
      return;
    }
    const known = books();
    const todo = all ? Object.keys(known).sort() : ids;
    if (!out || todo.length === 0) throw new Error('usage: render.cjs --out <dir> [--name cover.jpg] (--all | <id>...)');
    fs.mkdirSync(out, { recursive: true });
    const pg = await browser.newPage({ viewport: { width: W, height: H }, deviceScaleFactor: 1 });
    for (const id of todo) {
      const book = known[id];
      if (!book) throw new Error(`no book called ${id}`);
      await pg.goto(asFile(page(book)), { waitUntil: 'load' });
      await pg.waitForFunction(() => document.body.dataset.ready === '1');
      const file = path.join(out, name || `${id}.jpg`);
      await pg.locator('#cover').screenshot({ path: file, type: 'jpeg', quality: 86 });
      console.log(file);
    }
  } finally {
    await browser.close();
    fs.rmSync(SCRATCH, { recursive: true, force: true });
  }
}

if (require.main === module) {
  main().catch((e) => {
    console.error(e.message || e);
    process.exit(1);
  });
}

module.exports = { page, palette, books, COLOURS };
