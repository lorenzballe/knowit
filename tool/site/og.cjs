// The picture a link to the site shows (site/assets/og.png, 1200 by 630):
// the first screen's own words beside three cards of the app, the app's mark
// over them.
//
//     node tool/site/og.cjs [card card card]
//
// The cards are named by id, left, middle and right; each is its picture as
// the app shows it (web/cards/thumbs/large/<id>-front.webp). It needs
// Playwright and its Chromium. Made again by hand when the mark, the words or
// the cards change; nothing in the deploy makes it.
const fs = require('fs'), path = require('path');
const { chromium } = require('playwright');
const ROOT = path.resolve(__dirname, '../..');
const ids = process.argv.slice(2);
const [left, middle, right] = ids.length === 3 ? ids
  : ['art-turn-the-ambassadors', 'history-caesar-cipher-wheel', 'philosophy-erase-the-dream'];
const data = (file, type) => `data:${type};base64,` + fs.readFileSync(path.join(ROOT, file)).toString('base64');
const card = id => data(`web/cards/thumbs/large/${id}-front.webp`, 'image/webp');
const face = (name, file, weight) => `@font-face{font-family:${name};src:url(${data('site/assets/fonts/' + file, 'font/woff2')}) format('woff2');font-weight:${weight}}`;

const html = `<!DOCTYPE html><meta charset="utf-8"><style>
${face('Fraunces', 'fraunces-latin.woff2', '100 900')}${face('Figtree', 'figtree-latin.woff2', '300 900')}
*{box-sizing:border-box;margin:0}
body{width:1200px;height:630px;background:#141416;color:#F2F1EC;overflow:hidden;position:relative;font-family:Figtree}
.brand{position:absolute;left:72px;top:112px;display:flex;align-items:center;gap:18px;font:500 38px/1 Fraunces;font-variation-settings:'opsz' 144;letter-spacing:-.02em}
.brand img{width:68px;height:68px;border-radius:16px;display:block}
h1{position:absolute;left:68px;top:222px;font:500 88px/.98 Fraunces;font-variation-settings:'opsz' 144;letter-spacing:-.04em;white-space:nowrap}
h1 em{font-style:normal;background:linear-gradient(90deg,#FFE14D,#2DE0D2 52%,#8B6CFF);-webkit-background-clip:text;color:transparent;padding-bottom:.2em}
p{position:absolute;left:72px;top:436px;font:500 25px/1.4 Figtree;color:rgba(242,241,236,.72)}
.c{position:absolute;width:262px;height:434px;border-radius:26px;overflow:hidden;box-shadow:0 40px 70px -24px rgba(0,0,0,.85)}
.c img{position:absolute;inset:0;width:100%;height:100%;display:block}
.l{left:606px;top:128px;transform:rotate(-12deg)}.r{left:900px;top:128px;transform:rotate(12deg)}.m{left:736px;top:86px;width:282px;height:467px;border-radius:28px}
</style><body>
<div class="brand"><img src="${data('site/icon.png', 'image/png')}">Astute</div>
<h1>Five cards a day.<br>A little <em>sharper.</em></h1>
<p>Answer, say how sure you are, then see why.</p>
<div class="c l"><img src="${card(left)}"></div><div class="c r"><img src="${card(right)}"></div><div class="c m"><img src="${card(middle)}"></div>`;
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1200, height: 630 } });
  await p.setContent(html, { waitUntil: 'load' });
  await p.evaluate(() => document.fonts.ready);
  await p.waitForTimeout(300);
  await p.screenshot({ path: path.join(ROOT, 'site/assets/og.png') });
  await b.close();
  console.log('site/assets/og.png');
})();
