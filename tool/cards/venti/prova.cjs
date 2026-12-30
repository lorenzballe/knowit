// The voting page of a day tried on a phone, before it goes out: every card
// opens without an error, has its drawing and keeps its words inside, the
// votes are kept, and the page says so where they cannot be.
//
//   NODE_PATH=$(npm root -g) node tool/cards/venti/prova.cjs <day> [folder for the pictures]
//
// Ends with "tutto bene", or says what is wrong and exits with 1.
const pw = require('playwright'), fs = require('fs'), path = require('path'), os = require('os');
const [, , day, out = path.join(os.tmpdir(), 'venti-' + process.argv[2])] = process.argv;
const DIR = path.join(__dirname, '../../../docs/cards/venti', day), cards = JSON.parse(fs.readFileSync(path.join(DIR, 'elenco.json'), 'utf8')).carte;
const wrong = [], say = (...t) => { wrong.push(t.join(' ')); console.log('!!', ...t); };
(async () => {
  const b = await pw.chromium.launch({args: ['--use-gl=swiftshader', '--enable-webgl', '--ignore-gpu-blocklist']}), url = 'file://' + path.join(DIR, 'pub/index.html');
  fs.mkdirSync(out, {recursive: true});
  const open = async withDb => {
    const c = await b.newContext({viewport: {width: 390, height: 763}, deviceScaleFactor: 2, hasTouch: true, isMobile: true}), p = await c.newPage();
    p.on('pageerror', e => say('errore', e.message.slice(0, 200)));
    p.on('console', m => m.type() === 'error' && say('console', m.text().slice(0, 200)));
    await p.addInitScript(d => {
      if (self !== top) return;
      const kept = new Map(); window.__kept = kept;
      const list = {where: () => list, limit: () => list, get: async () => ({docs: []})};
      window.claude = {use: async n => d && n === 'db' ? {doc: k => ({set: async v => { kept.set(k, v); }}), collection: () => list} : null};
    }, withDb);
    await p.goto(url); await p.waitForTimeout(500); return p;
  };
  const p = await open(true); await p.screenshot({path: out + '/0-griglia.png'}); await p.click('#via');
  const seen = [];
  for (let i = 0; i < cards.length; i++) {
    await p.waitForTimeout(700);
    const name = await p.textContent('#nome'); seen.push(name);
    const f = p.frames().find(f => f !== p.mainFrame());
    const [black, over] = await f.evaluate(() => {
      const c = document.getElementById('scene'), d = c.getContext('2d').getImageData(0, 0, c.width, c.height).data; let n = 0;
      for (let i = 0; i < d.length; i += 400) if (d[i] < 40 && d[i + 1] < 40 && d[i + 2] < 40 && d[i + 3] > 200) n++;
      const q = document.querySelector('.in'); return [Math.round(n / (d.length / 400) * 100), q.scrollHeight - q.clientHeight];
    });
    if (black < 2) say(name, 'quasi senza disegno');
    if (over > 1) say(name, 'il testo esce di', over);
    await p.screenshot({path: `${out}/${i + 1}-${cards[i].id}.png`});
    const vote = i % 5 === 3 ? 6 : i % 7 === 6 ? 3 : 9;
    await p.click(`#numeri button[data-v="${vote}"]`); await p.waitForTimeout(480);
    if (vote < 8) { await p.click(`#perche button[data-p="${i % 2 ? 'Il disegno' : 'Non si capisce'}"]`); await p.click('#avanti'); await p.waitForTimeout(200); }
  }
  await p.waitForTimeout(400); await p.screenshot({path: out + '/fine.png'});
  const kept = await p.evaluate(() => [...window.__kept].map(([k, v]) => [k, v.v, v.g]));
  if (new Set(seen).size !== cards.length) say('viste', new Set(seen).size, 'carte su', cards.length);
  if (kept.length !== cards.length || kept.some(k => k[2] !== day)) say('voti salvati:', JSON.stringify(kept).slice(0, 200));
  console.log(await p.textContent('#stato'), '|', await p.textContent('#via'));
  const s = await open(false); await s.click('#via'); await s.waitForTimeout(500); await s.click('#numeri button[data-v="9"]'); await s.waitForTimeout(700); await s.click('#chiudi'); await s.waitForTimeout(300);
  if (!await s.isVisible('#copia')) say('senza il posto dei voti non offre di copiarli');
  const w = await b.newPage({viewport: {width: 1280, height: 860}}); await w.goto(url); await w.waitForTimeout(500); await w.screenshot({path: out + '/largo.png'});
  if (await w.evaluate(() => document.documentElement.scrollWidth) > 1280) say('sul computer esce di lato');
  await b.close();
  console.log(wrong.length ? `${wrong.length} cose da sistemare` : `tutto bene, foto in ${out}`); process.exit(wrong.length ? 1 : 0);
})();
