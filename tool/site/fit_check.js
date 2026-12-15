// Nothing the site shows of a card ever scrolls inside it. Run against the
// site as it is put together (the deploy's _site, with five/ from
// tool/todays_five.dart), served locally:
//
//   python3 -m http.server 8790 --directory _site &
//   node tool/site/fit_check.js http://localhost:8790 _site/five
//
// It opens every card of Today's five pool on its own page (/c/<id>), on two
// phones and three wide screens, in English and Italian, and checks the card
// and its answer once opened; then the first screen's phone for forty days
// (every card of the hero pool), each card picked and turned over. Needs
// Playwright (npm i -g playwright; NODE_PATH=$(npm root -g)). Exits 1 on any
// card that would scroll.
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const base = (process.argv[2] || 'http://localhost:8790').replace(/\/$/, '');
const fiveDir = process.argv[3] || '_site/five';
const ids = fs.readdirSync(path.join(fiveDir, 'cards')).map(f => f.replace(/\.json$/, '')).sort();
const SIZES = [[402, 874], [375, 667], [1440, 900], [1280, 720], [1024, 640]];

(async () => {
  const browser = await chromium.launch();
  const bad = [];
  for (const lang of ['en', 'it']) {
    for (const [w, h] of SIZES) {
      const context = await browser.newContext({ viewport: { width: w, height: h }, reducedMotion: 'reduce' });
      const page = await context.newPage();
      for (const id of ids) {
        await page.goto(`${base}/c/${id}.html#${lang}`, { waitUntil: 'domcontentloaded' });
        await page.evaluate(() => document.fonts.ready);
        const r = await page.evaluate(() => {
          const over = e => (e ? e.scrollHeight - e.clientHeight : 0);
          const card = document.querySelector('.card.words');
          const before = over(card);
          const b = document.querySelector('.choices button, .reveal');
          if (b) b.click();
          return { card: Math.max(before, over(card)), answer: over(document.querySelector('.answer')) };
        });
        if (r.card > 1 || r.answer > 1) bad.push(`/c/${id} ${lang} ${w}x${h} card +${r.card} answer +${r.answer}`);
      }
      await context.close();
    }
    // The first screen: forty days of its deal covers the whole pool.
    const context = await browser.newContext({ viewport: { width: 402, height: 874 }, reducedMotion: 'reduce' });
    for (let day = 0; day < 40; day++) {
      const page = await context.newPage();
      await page.addInitScript(d => {
        const Real = Date, at = Real.UTC(2026, 0, 1) + d * 864e5 + 12 * 3600e3;
        window.Date = class extends Real { constructor(...a) { super(...(a.length ? a : [at])); } static now() { return at; } };
      }, day);
      await page.goto(`${base}/${lang === 'it' ? 'it/' : ''}index.html`, { waitUntil: 'load' });
      await page.evaluate(() => document.fonts.ready);
      const r = await page.evaluate(() => [...document.querySelectorAll('.shelf-card')].map(card => {
        const front = card.querySelector('.tcard:not(.tback)');
        const over = [front.scrollHeight - front.clientHeight];
        card.querySelector('.topt').click();
        card.querySelectorAll('.tlevel')[4].click();
        const back = card.querySelector('.tback');
        over.push(back.scrollHeight - back.clientHeight);
        return [card.dataset.id, over];
      }));
      r.forEach(([id, [f, b]]) => { if (f > 1 || b > 1) bad.push(`hero ${id} ${lang} front +${f} back +${b}`); });
      await page.close();
    }
    await context.close();
  }
  await browser.close();
  bad.forEach(x => console.log(x));
  console.log(bad.length ? `${bad.length} cards would scroll` : `every card fits (${ids.length} pages, the hero pool, en and it)`);
  process.exit(bad.length ? 1 : 0);
})();
