// What readers say on the things of the day, counted against the Firestore
// emulator (says.ts): each reader once however many say at the same moment,
// a claim thought again moved and not added, the counts in the shape the
// phone reads, nothing in them about who, and what a reader said gone with
// their record.
//
// Skipped unless an emulator is up (FIRESTORE_EMULATOR_HOST), so the plain
// `npm test` stays a test of the thinking. To run it:
//
//   cd tool/rules && npx firebase emulators:exec --only firestore \
//     --project astuto-says-test "node --test ../../functions/lib/says.emulator.test.js"

import { test } from 'node:test';
import assert from 'node:assert/strict';

import { type Say, type SayKind, countSay, sayKey } from './says.js';

const up = !!process.env.FIRESTORE_EMULATOR_HOST;

const say = (kind: SayKind, id: string, at: number): Say => ({ key: sayKey(kind, id), kind, at });

test('what everybody said, counted by the database itself', { skip: !up && 'no emulator' }, async () => {
  const { initializeApp } = await import('firebase-admin/app');
  const { getFirestore } = await import('firebase-admin/firestore');
  initializeApp({ projectId: 'astuto-says-test' });
  const db = getFirestore();
  for (const kept of ['daily', 'readers']) await db.recursiveDelete(db.collection(kept));

  // A claim: said, said the same again, thought again.
  assert.deepEqual(await countSay(db, 'ana', say('side', 'art-1', 80)), { counted: true, counts: { n: 1, at: { '80': 1 } } });
  assert.deepEqual(await countSay(db, 'ana', say('side', 'art-1', 80)), { counted: false, counts: { n: 1, at: { '80': 1 } } });
  assert.deepEqual(await countSay(db, 'ben', say('side', 'art-1', 80)), { counted: true, counts: { n: 2, at: { '80': 2 } } });
  assert.deepEqual(await countSay(db, 'ana', say('side', 'art-1', 0)), { counted: true, counts: { n: 2, at: { '0': 1, '80': 1 } } });

  // A guess and an answer: the first one stands, 0 as well as any other.
  assert.deepEqual(await countSay(db, 'ana', say('guess', 'museum-on-show', 0)), { counted: true, counts: { n: 1, at: { '0': 1 } } });
  assert.deepEqual(await countSay(db, 'ana', say('guess', 'museum-on-show', 12)), { counted: false, counts: { n: 1, at: { '0': 1 } } });
  assert.deepEqual(await countSay(db, 'ana', say('poll', 'page-trust-your-eyes-hat', 2)), { counted: true, counts: { n: 1, at: { '2': 1 } } });

  // Twelve readers at the same moment, and one of them three times over.
  const many = Array.from({ length: 12 }, (_, i) => countSay(db, `r${i}`, say('poll', 'three-doors', i % 3)));
  const eager = Array.from({ length: 3 }, () => countSay(db, 'eva', say('poll', 'three-doors', 0)));
  const outs = await Promise.all([...many, ...eager]);
  assert.equal(outs.filter((o) => o.counted).length, 13);
  assert.deepEqual((await countSay(db, 'eva', say('poll', 'three-doors', 1))).counts, { n: 13, at: { '0': 5, '1': 4, '2': 4 } });

  // The counts' document, and the reader's own, gone with everything of theirs.
  const doc = (await db.doc('daily/poll~three-doors').get()).data() as Record<string, unknown>;
  assert.deepEqual(Object.keys(doc).sort(), ['at', 'kind', 'updated']);
  const mine = (await db.doc('readers/ana/says/said').get()).data() as { said: Record<string, number> };
  assert.deepEqual(mine.said, { 'side~art-1': 0, 'guess~museum-on-show': 0, 'poll~page-trust-your-eyes-hat': 2 });
  await db.recursiveDelete(db.collection('readers').doc('ana'));
  assert.equal((await db.doc('readers/ana/says/said').get()).exists, false);
});
