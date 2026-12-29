// Nothing the site shows of a card ever scrolls inside it. Run against the
// site as it is put together (the deploy's _site, with five/ from
// tool/todays_five.dart), served locally:
//
//   python3 -m http.server 8790 --directory _site &
//   node tool/site/fit_check.js http://localhost:8790 _site/five
//
// It opens every card of Today's five pool on its own page (/c/<id>), on two
// phones and three wide screens, in English and Italian, and checks the card
// and its answer once opened; then every card the first screen's phone deals
// (tool/site/hero_pool.py), five at a time, each as it stands once its page is
// drawn. Needs Playwright (npm i -g playwright; NODE_PATH=$(npm root -g)).
// Exits 1 on any card that would scroll.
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
  }
  // The first screen's phone, as wide as its screen is in the app's points.
  const pool = [...fs.readFileSync(path.join(__dirname, '../../site/assets/pile.js'), 'utf8').matchAll(/\{ id: "([^"]+)"/g)].map(m => m[1]);
  const context = await browser.newContext({ viewport: { width: 402, height: 874 }, reducedMotion: 'reduce' });
  for (let i = 0; i < pool.length; i += 5) {
    const five = pool.slice(i, i + 5);
    const page = await context.newPage();
    await page.goto(`${base}/index.html?card=${five.join()}`, { waitUntil: 'load' });
    await page.locator('[data-demo]').scrollIntoViewIfNeeded();
    for (const id of five) {
      const drawn = await page.waitForSelector('.pcard.front.live', { timeout: 15000 }).catch(() => null);
      const over = drawn && await drawn.evaluate(card => {
        const doc = card.querySelector('iframe').contentDocument;
        return Math.max(...[doc.scrollingElement, doc.querySelector('.card')].map(e => (e ? e.scrollHeight - e.clientHeight : 0)));
      });
      if (!drawn || over > 1) bad.push(`hero ${id} ${drawn ? '+' + over : 'never drawn'}`);
      await page.locator('[data-pile-next]').click();
    }
    await page.close();
  }
  await browser.close();
  bad.forEach(x => console.log(x));
  console.log(bad.length ? `${bad.length} cards would scroll` : `every card fits (${ids.length} pages in en and it, ${pool.length} on the phone)`);
  process.exit(bad.length ? 1 : 0);
})();
