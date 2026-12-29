// Draws the paths' pictures: a road for every subject (subjects.js) and every
// skill (skills.js), each made of its own thing and going up to its own sun:
//
//     node tool/paths/art/draw.cjs <out dir> [id ...]
//
// writes <id>.webp ("economics", "skill.money"); no id writes them all, and
// road.json, where the road is in them (the app sets a path's chapters on it).
// Look at every one, then put them where the site and the app read them:
//
//     python3 tool/paths/pictures.py <out dir>
//     python3 tool/remote/bundle.py
//
// It needs Playwright with its own Chromium (in a cloud session:
// NODE_PATH=$(npm root -g)).
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const FONTS = path.join(__dirname, '../../../assets/fonts');
// 960 by 1560: a phone's width at three pixels to the point, nearly. As small
// as they can be before the grain blurs: pictures.py refuses more than 400 KB.
const SCALE = 1.2, QUALITY = 0.55;

(async () => {
  const [out, ...names] = process.argv.slice(2);
  if (!out) { console.error('node draw.cjs <out dir> [id ...]'); process.exit(2); }
  fs.mkdirSync(out, { recursive: true });
  const browser = await chromium.launch();
  const page = await browser.newPage();
  page.on('pageerror', e => { console.error(e.message); process.exitCode = 1; });
  const font = f => `data:font/ttf;base64,${fs.readFileSync(path.join(FONTS, f)).toString('base64')}`;
  await page.setContent(`<style>
    @font-face{font-family:Fraunces;src:url(${font('Fraunces.ttf')});font-weight:100 900}
    @font-face{font-family:Figtree;src:url(${font('Figtree.ttf')});font-weight:300 900}
    </style><p style="font:600 20px Fraunces">a<b style="font:700 20px Figtree">b</b></p>`);
  await page.evaluate(() => document.fonts.ready);
  // The hand is the one the courses' covers are drawn with.
  for (const f of ['../../courses/art/covers/hand.js', 'road.js', 'land.js', 'figures.js', 'earth.js', 'subjects.js', 'skills.js']) await page.addScriptTag({ content: fs.readFileSync(path.join(__dirname, f), 'utf8') });
  const known = await page.evaluate(() => Object.keys(VIA));
  fs.writeFileSync(path.join(out, 'road.json'), JSON.stringify(await page.evaluate(() => whereRoad())));
  for (const name of names.length ? names : known) {
    if (!known.includes(name)) { console.error(`no such path: ${name}`); process.exitCode = 1; continue; }
    const url = await page.evaluate(([name, k, q]) => makeRoad(name, k).toDataURL('image/webp', q), [name, SCALE, QUALITY]);
    const bytes = Buffer.from(url.split(',')[1], 'base64');
    fs.writeFileSync(path.join(out, `${name}.webp`), bytes);
    console.log(`${name}.webp ${Math.round(bytes.length / 1024)} KB`);
  }
  await browser.close();
})();
