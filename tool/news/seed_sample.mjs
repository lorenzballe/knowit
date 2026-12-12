// TEMPORARY (2026-12-12): puts the sample paper (tool/news/paper.json, real
// reports of 26 November 2026) on the server as today's paper, so the owner
// can see the news pages on a phone while the morning pipeline makes none.
// Run only by hand through .github/workflows/news-seed.yml. It never
// overwrites a day that already has cards. Remove with the workflow once
// the pipeline is fixed.
import { readFileSync } from 'node:fs';
import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';

const paper = JSON.parse(readFileSync(new URL('./paper.json', import.meta.url), 'utf8'));
const now = new Date();
const day = new Intl.DateTimeFormat('en-CA', { timeZone: 'Europe/Rome' }).format(now);
const plus = (d, n) => new Date(Date.parse(d + 'T12:00:00Z') + n * 864e5).toISOString().slice(0, 10);
const cards = paper.cards.map((c, i) => ({
  ...c,
  id: c.id.replace(paper.date, day),
  written: day,
  scene: {
    ...c.scene,
    date: day,
    expires: plus(day, 2),
    at: new Date(now.getTime() - (i + 1) * 3600e3).toISOString(),
  },
}));

initializeApp({ credential: applicationDefault(), projectId: 'astuto-3d398' });
const db = getFirestore();
const ref = db.collection('news').doc(day);
const before = await ref.get();
const made = before.get('cards');
if (Array.isArray(made) && made.length > 0) {
  console.log(`news/${day} already has ${made.length} cards: left as it is`);
} else {
  await ref.set({ date: day, cards, model: 'sample', sample: true, log: ['TEMPORARY sample paper'] }, { merge: true });
  console.log(`news/${day}: ${cards.length} sample cards written`);
}
