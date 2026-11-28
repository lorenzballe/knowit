// What one account and one address may take, against the Firestore emulator
// (meter.ts, plan.ts, address.ts, budget.ts, listen.ts): the counts taken in
// transactions, so calls side by side never take more than the allowance;
// the gift's window opened once and counted for its address's month; the
// month's salt made once for every instance; what turned a call away said;
// and what stops nothing cleared.
//
// Skipped unless an emulator is up (FIRESTORE_EMULATOR_HOST), so the plain
// `npm test` stays a test of the thinking. To run it:
//
//   cd tool/rules && npx firebase emulators:exec --only firestore \
//     --project astuto-meter-test "node --test ../../functions/lib/meter.emulator.test.js"

import { test } from 'node:test';
import assert from 'node:assert/strict';

import { firestoreSalts, whereFrom } from './address.js';
import { firestoreLedger } from './budget.js';
import { firestoreCharLedger } from './listen.js';
import { firestoreMeter, pruneCounts } from './meter.js';
import { firestorePlans, planOf, WINDOW_MS } from './plan.js';
import { pruneReader } from './serve.js';

const up = !!process.env.FIRESTORE_EMULATOR_HOST;
const skip = !up && 'no emulator';

const NOW = Date.parse('2026-11-28T10:00:00Z');
const DAY = '2026-11-28';

async function database() {
  const { getApps, initializeApp } = await import('firebase-admin/app');
  const { getFirestore } = await import('firebase-admin/firestore');
  if (!getApps().length) initializeApp({ projectId: 'astuto-meter-test' });
  return getFirestore();
}

test('calls side by side never take more than the allowance, of the account or of the address', { skip }, async () => {
  const db = await database();
  const meter = firestoreMeter(db, () => NOW);
  const said = await Promise.all(Array.from({ length: 8 }, () => meter.take('side', 'place-side', DAY, 'ai', { account: 3, address: 100 })));
  assert.equal(said.filter((s) => s === 'ok').length, 3);
  assert.equal((await db.doc(`readers/side/meter/${DAY}`).get()).get('ai'), 3);
  // Many accounts on one address share its allowance.
  const farm = await Promise.all(Array.from({ length: 6 }, (_, i) => meter.take(`farm-${i}`, 'place-farm', DAY, 'ai', { account: 10, address: 4 })));
  assert.equal(farm.filter((s) => s === 'ok').length, 4);
  const place = (await db.doc('addresses/place-farm').get()).data()!;
  assert.deepEqual(place, { ai: 4, day: DAY }, 'a count, the day, and nothing that names an account');
  // Given back, a question can be asked again.
  await meter.giveBack('side', 'place-side', DAY, 'ai', false);
  assert.equal(await meter.take('side', 'place-side', DAY, 'ai', { account: 3, address: 100 }), 'ok');
  // Everybody's questions are counted where they always were.
  await meter.take('all-1', null, DAY, 'ai', { account: 5, everyone: 1 });
  assert.equal(await meter.take('all-2', null, DAY, 'ai', { account: 5, everyone: 1 }), 'everyone');
  // New audio is counted by the address, in characters.
  await meter.made('place-audio', DAY, 900);
  assert.equal(await meter.mayMake('place-audio', 100, 1000), true);
  assert.equal(await meter.mayMake('place-audio', 101, 1000), false);
});

test("the gift's window is opened once, counted for the month of the address it was first seen from, and refused past the month's windows", { skip }, async () => {
  const db = await database();
  const plans = firestorePlans(db);
  const none = { async held() { return { held: false, trial: false, until: null }; } };
  const p = { customers: none, plans, addressMonth: 'month-place', perMonth: 2, nowMs: NOW };
  assert.equal((await planOf('w1', true, p)).plan, 'trial');
  // Two more side by side for the one window left: one opens, one is refused, whichever comes first.
  const raced = await Promise.all(['w2', 'w3'].map((uid) => planOf(uid, true, p)));
  assert.deepEqual(raced.map((o) => o.plan).sort(), ['free', 'trial']);
  const count = (await db.doc('giftAddresses/month-place').get()).data()!;
  assert.deepEqual(count, { n: 2, month: '2026-11' });
  const gift = (await db.doc('readers/w1/plan/gift').get()).data()!;
  assert.deepEqual(gift, { from: NOW, until: NOW + WINDOW_MS, at: NOW });
  // Asked again, the same window, and nothing counted twice.
  await planOf('w1', true, { ...p, nowMs: NOW + 3_600_000 });
  assert.equal((await db.doc('giftAddresses/month-place').get()).get('n'), 2);
  // RevenueCat's answer is kept with the account.
  assert.deepEqual((await db.doc('readers/w1/plan/store').get()).get('held'), false);
});

test("a month's salt is made once, whichever instance asks first, and every instance hashes an address alike", { skip }, async () => {
  const db = await database();
  const [a, b] = [firestoreSalts(db), firestoreSalts(db)];
  const [one, two] = await Promise.all([a.of('2026-11'), b.of('2026-11')]);
  assert.equal(one, two);
  assert.match(one, /^[0-9a-f]{64}$/);
  assert.deepEqual(await whereFrom(a, '203.0.113.7', DAY), await whereFrom(b, '203.0.113.7', DAY));
  assert.notEqual(await a.of('2026-12'), one);
});

test("the budgets say which of them turned a call away, the day's or the month's, with the limits read afresh", { skip }, async () => {
  const db = await database();
  let limits = { day: 0.001, month: 1 };
  const ledger = firestoreLedger(db, () => limits);
  assert.equal(await ledger.reserve('2026-10-05', 0.002), 'day');
  // Raised, as the owner raises a knob: the same call now fits.
  limits = { day: 1, month: 1 };
  assert.equal(await ledger.reserve('2026-10-05', 0.002), true);
  limits = { day: 1, month: 0.001 };
  assert.equal(await ledger.reserve('2026-10-06', 0.002), 'month');
  const chars = firestoreCharLedger(db, async () => ({ day: 100, month: 1000 }));
  assert.equal(await chars.reserve('2026-10-07', 101), 'day');
  assert.equal(await chars.reserve('2026-10-07', 100), true);
});

test('what stops nothing is cleared: an address day after two days, a gift month after the next, a salt after the month after, and a reader\'s old counts', { skip }, async () => {
  const db = await database();
  await db.doc('addresses/old-day').set({ ai: 1, day: '2026-11-20' });
  await db.doc('addresses/new-day').set({ ai: 1, day: DAY });
  await db.doc('giftAddresses/old-month').set({ n: 1, month: '2026-09' });
  await db.doc('giftAddresses/last-month').set({ n: 1, month: '2026-10' });
  await db.doc('secrets/address-2026-09').set({ salt: 'x'.repeat(64), month: '2026-09' });
  await db.doc('secrets/address-2026-10').set({ salt: 'y'.repeat(64), month: '2026-10' });
  await pruneCounts(db, NOW);
  assert.equal((await db.doc('addresses/old-day').get()).exists, false);
  assert.equal((await db.doc('addresses/new-day').get()).exists, true);
  assert.equal((await db.doc('giftAddresses/old-month').get()).exists, false);
  assert.equal((await db.doc('giftAddresses/last-month').get()).exists, true);
  assert.equal((await db.doc('secrets/address-2026-09').get()).exists, false);
  assert.equal((await db.doc('secrets/address-2026-10').get()).exists, true);

  await db.doc('readers/old-counts/meter/2026-11-01').set({ ai: 3 });
  await db.doc('readers/old-counts/ai/2026-11-01').set({ n: 3 });
  await db.doc(`readers/old-counts/meter/${DAY}`).set({ ai: 1 });
  await pruneReader(db, 'old-counts', NOW);
  assert.equal((await db.doc('readers/old-counts/meter/2026-11-01').get()).exists, false);
  assert.equal((await db.doc('readers/old-counts/ai/2026-11-01').get()).exists, false);
  assert.equal((await db.doc(`readers/old-counts/meter/${DAY}`).get()).exists, true);
});
