// Draws the courses' pictures: the covers (covers.js), each in its two shapes,
// and what the lessons show (lessons.js):
//
//     node tool/courses/art/covers/draw.cjs <out dir> [id ...]
//
// A course's id writes <course id>-front.webp and <course id>-head.webp; a
// lesson's, its scene; <course id>-check, the four others together; and
// <lesson id>-stop, what stands between its paragraphs. No id writes them all.
// Look at every one, then put them where the site and the app read them:
//
//     python3 tool/courses/pictures.py <out dir>
//     python3 tool/courses/bundle.py
//
// It needs Playwright with its own Chromium (in a cloud session:
// NODE_PATH=$(npm root -g)).
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const FONTS = path.join(__dirname, '../../../../assets/fonts');
// As small as they can be before the grain blurs: pictures.py refuses more
// than 400 KB.
const QUALITY = { front: 0.8, head: 0.74, lesson: 0.62 };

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
  for (const f of ['hand.js', 'covers.js', 'lessons.js']) await page.addScriptTag({ content: fs.readFileSync(path.join(__dirname, f), 'utf8') });
  const known = await page.evaluate(() => ({ courses: Object.keys(SCENE), lessons: Object.keys(LESSON) }));
  known.lessons.push(...await page.evaluate(() => Object.keys(STOP).map(l => `${l}-stop`)));
  known.lessons.push(...known.courses.filter(c => known.lessons.some(l => l.startsWith(c + '-'))).map(c => `${c}-check`));
  const write = (name, url) => {
    const bytes = Buffer.from(url.split(',')[1], 'base64');
    fs.writeFileSync(path.join(out, `${name}.webp`), bytes);
    console.log(`${name}.webp ${Math.round(bytes.length / 1024)} KB`);
  };
  for (const name of names.length ? names : [...known.courses, ...known.lessons]) {
    if (known.courses.includes(name)) {
      for (const kind of ['front', 'head']) write(`${name}-${kind}`, await page.evaluate(([name, kind, q]) => make(name, kind).toDataURL('image/webp', q), [name, kind, QUALITY[kind]]));
    } else if (known.lessons.includes(name)) {
      write(name, await page.evaluate(([name, q]) => makeLesson(name).toDataURL('image/webp', q), [name, QUALITY.lesson]));
    } else { console.error(`no such course or lesson: ${name}`); process.exitCode = 1; }
  }
  await browser.close();
})();
