// Whether the cards chosen for a reader please them more than cards at random.
//   cd functions && npm run build && node tools/taste_sim.mjs . [readers]
// Made-up readers with a hidden taste, dealt a month by the compiled dealer.
// What they enjoy is drawn from things the dealer cannot read directly, plus
// a large part of pure luck a card; they react seldom, as people do.
import path from 'node:path';
const dir = path.resolve(process.argv[2]); const N = +(process.argv[3] ?? 60); const DAYS = 30;
const { Bank, asks } = await import(dir + '/lib/bank.js');
const { buildProfile } = await import(dir + '/lib/profile.js');
const { dealDay } = await import(dir + '/lib/deal.js');
const { rng, seedOf, unit } = await import(dir + '/lib/rng.js');
const bank = Bank.bundled(); const cards = bank.live;
const T = [...new Set(cards.map((c) => c.topic))].filter((t) => t !== 'thinking');
const gauss = (k) => { const a = Math.max(1e-9, unit(k + ':a')), b = unit(k + ':b'); return Math.sqrt(-2 * Math.log(a)) * Math.cos(6.283185 * b); };
const sig = (x) => 1 / (1 + Math.exp(-x));
function reader(i) {
  const p = `r${i}`;
  const g = (kind, v, s) => (v ? s * gauss(`${p}:${kind}:${v}`) : 0);
  const u = (c) => -0.4 + g('t', c.topic, 0.7) + g('g', c.genre, 0.8) + g('s', c.strand, 0.4) + g('h', c.hook, 0.45) + g('m', c.mood, 0.45)
    + g('n', c.numeracy, 0.25) + g('a', c.abstraction, 0.25) + 0.35 * (c.pick ?? 0) + g('c', c.id, 0.8);
  return { p, u };
}
const dayStr = (d) => new Date(Date.UTC(2026, 9, 5 + d)).toISOString().slice(0, 10);
async function run(plus) {
  const buckets = { w1: [], w2: [], rest: [], own: [], chance: [], bad: [] }; let rnd = [], best = [], topics = [], top1 = [];
  for (let i = 0; i < N; i++) {
    const { p, u } = reader(i);
    // Said at the start: the three subjects liked best, with some mistake; two more dropped half the time.
    const meanT = T.map((t) => [t, 0.7 * gauss(`${p}:t:${t}`) + 0.5 * gauss(`${p}:err:${t}`)]).sort((a, b) => b[1] - a[1]);
    const w = Object.fromEntries(T.map((t) => [t, 0.5])); for (const [t] of meanT.slice(0, 3)) w[t] = 1;
    if (i % 2) for (const [t] of meanT.slice(-3)) delete w[t];
    const snap = { likedIds: [], dislikedIds: [], savedIds: [], seenIds: [], answers: {}, judgements: [], topicWeights: w, lovedTopics: meanT.slice(0, 3).map((x) => x[0]), lovesSeeded: true, completedDates: [], streak: 0 };
    const act = new Map(); const tc = {};
    if (i < 12) { const all = cards.map((c) => sig(u(c))); rnd.push(all.reduce((a, b) => a + b) / all.length); best.push(all.sort((a, b) => b - a).slice(0, 150).reduce((a, b) => a + b) / 150); }
    for (let d = 0; d < DAYS; d++) {
      const date = dayStr(d); const now = Date.parse(date + 'T08:00:00Z');
      const deal = dealDay(bank, buildProfile(snap, act, { tz: 0, plus }, bank, now), date, p);
      const ev = []; let t = now;
      for (const c of deal.cards) {
        const e = sig(u(c));
        (d < 7 ? buckets.w1 : d < 14 ? buckets.w2 : buckets.rest).push(e);
        if (d >= 7) (deal.own.includes(c.id) ? buckets.own : buckets.chance).push(e);
        if (d >= 14) tc[c.topic] = (tc[c.topic] ?? 0) + 1;
        if (d >= 7) buckets.bad.push(e < 0.25 ? 1 : 0);
        const enjoyed = unit(`${p}:${c.id}:en`) < e; const act1 = unit(`${p}:${c.id}:act`);
        const ms = 9000 * Math.exp(0.6 * gauss(`${p}:${c.id}:ms`)) * (enjoyed ? 1.5 : 0.7);
        ev.push({ t, e: 'view', c: c.id }, { t: t + ms, e: 'next', c: c.id, ms }); t += ms;
        if (enjoyed && act1 < 0.22) { snap.likedIds.push(c.id); ev.push({ t, e: 'like', c: c.id }); }
        else if (enjoyed && act1 < 0.27) { snap.savedIds.push(c.id); ev.push({ t, e: 'save', c: c.id }); }
        else if (!enjoyed && act1 < 0.1) { snap.dislikedIds.push(c.id); ev.push({ t, e: 'skip', c: c.id }); }
        if (!snap.seenIds.includes(c.id)) snap.seenIds.push(c.id);
      }
      act.set(date, ev); snap.completedDates.push(date); snap.lastCompletionDate = date; snap.streak = d + 1;
    }
    topics.push(Object.keys(tc).length / 100); top1.push(Math.max(...Object.values(tc)) / Object.values(tc).reduce((a, b) => a + b));
  }
  const m = (a) => (a.length ? (100 * a.reduce((x, y) => x + y, 0) / a.length).toFixed(1) : '-');
  console.log(plus ? 'PLUS' : 'FREE', Object.fromEntries(Object.entries(buckets).map(([k, v]) => [k, m(v)])), 'random', m(rnd), 'best', m(best), 'topics', m(topics), 'biggest topic %', m(top1));
}
const t0 = Date.now(); await run(false); await run(true); console.log((Date.now() - t0) / 1000 + 's');
