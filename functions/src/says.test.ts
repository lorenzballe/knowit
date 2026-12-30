import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import type { Firestore } from 'firebase-admin/firestore';

import { bundledKnobs } from './knobs.js';
import { countSay, pageAskName, readSay, type Say, sayCountsOf, sayKey, sayKeysOf } from './says.js';

const doc = {
  explore: {
    sections: [
      { id: 'a', block: 'daily-card', kind: 'side', items: [{ card: 'art-1' }, { card: 'Not an id' }, null] },
      { id: 'b', block: 'daily-card', kind: 'estimate', items: [{ card: 'art-2' }, { id: 'sheep' }, {}] },
      { id: 'c', block: 'daily-card', kind: 'person', items: [{ card: 'art-3' }] },
      { id: 'd', block: 'three', kind: 'side', items: [{ card: 'art-4' }] },
      { id: 'e', block: 'daily-card', kind: 'poll', items: [{ id: 'doors', options: ['a', 'b', 'c'] }, { id: 'one', options: ['a'] }, { id: 'none' }] },
      null,
    ],
  },
  // The same two along a path; nothing is said on the other kinds of step.
  steps: {
    words: {},
    steps: {
      'prices-share': { kind: 'guess', items: [{ id: 'rent-share' }, { id: 'No' }, null] },
      'prices-side': { kind: 'side', items: [{ id: 'tipping' }] },
      'prices-first-number': { kind: 'read', pages: [] },
      broken: null,
    },
  },
  // What our own pages ask: each question with so many answers.
  pages: {
    'trust-your-eyes': { title: {}, asks: { hat: 3, earth: 2 } },
    'no-questions': { title: {} },
    'odd-ones': { asks: { one: 1, many: 101, half: 2.5, 'Not a name': 3, words: 'three' } },
    broken: null,
  },
};
const keys = sayKeysOf(doc);

test('what may be said on is what the document asks, and nothing else, each with its last place', () => {
  assert.deepEqual([...keys].sort(), [
    ['guess~art-2', 100],
    ['guess~rent-share', 100],
    ['guess~sheep', 100],
    ['poll~doors', 2],
    ['poll~page-trust-your-eyes-earth', 1],
    ['poll~page-trust-your-eyes-hat', 2],
    ['side~art-1', 100],
    ['side~tipping', 100],
  ]);
  for (const none of [null, {}, { explore: null }, { explore: { sections: 'x' } }, { steps: null }, { steps: { steps: 'x' } }, { pages: null }, { pages: 'x' }, { pages: { a: { asks: 'x' } } }]) {
    assert.equal(sayKeysOf(none).size, 0);
  }
});

test('the document the deploy carries has both games', () => {
  const said = bundledKnobs().says;
  assert.ok([...said.keys()].some((k) => k.startsWith('side~')));
  assert.ok([...said.keys()].some((k) => k.startsWith('guess~')));
});

test('a place is a whole number from 0 to 100, or one of the answers, on something asked', () => {
  assert.deepEqual(readSay({ kind: 'poll', id: 'doors', at: 2 }, keys), { key: 'poll~doors', kind: 'poll', at: 2 });
  const hat = pageAskName('trust-your-eyes', 'hat');
  assert.deepEqual(readSay({ kind: 'poll', id: hat, at: 2 }, keys), { key: `poll~${hat}`, kind: 'poll', at: 2 });
  assert.equal(typeof readSay({ kind: 'poll', id: hat, at: 3 }, keys), 'string');
  assert.equal(typeof readSay({ kind: 'poll', id: pageAskName('trust-your-eyes', 'moon'), at: 0 }, keys), 'string');
  assert.deepEqual(readSay({ kind: 'side', id: 'art-1', at: 80 }, keys), { key: 'side~art-1', kind: 'side', at: 80 });
  assert.deepEqual(readSay({ kind: 'guess', id: 'sheep', at: 0 }, keys), { key: 'guess~sheep', kind: 'guess', at: 0 });
  for (const bad of [
    null,
    {},
    { kind: 'side', id: 'art-2', at: 80 },
    { kind: 'guess', id: 'art-1', at: 80 },
    { kind: 'other', id: 'art-1', at: 80 },
    { kind: 'side', id: 'a/b', at: 80 },
    { kind: 'side', id: 'art-1', at: 101 },
    { kind: 'side', id: 'art-1', at: -1 },
    { kind: 'side', id: 'art-1', at: 3.5 },
    { kind: 'side', id: 'art-1', at: '80' },
    { kind: 'poll', id: 'doors', at: 3 },
    { kind: 'poll', id: 'one', at: 0 },
  ]) {
    assert.equal(typeof readSay(bad, keys), 'string', JSON.stringify(bad));
  }
});

test('counts are read as they are kept, places nobody is at left out', () => {
  assert.deepEqual(sayCountsOf(undefined), { n: 0, at: {} });
  assert.deepEqual(sayCountsOf({ at: { '0': 2, '50': 0, '80': 3, '90': -1, x: 'y' }, kind: 'side' }), { n: 5, at: { '0': 2, '80': 3 } });
  assert.deepEqual(sayCountsOf({ at: [1, 2] }), { n: 0, at: {} });
});

/** A database of one map, with what a transaction and a merge need of it: increments added, nested maps merged. */
function memory(): { db: Firestore; docs: Map<string, Record<string, unknown>> } {
  const docs = new Map<string, Record<string, unknown>>();
  const merge = (into: Record<string, unknown>, from: Record<string, unknown>): Record<string, unknown> => {
    const out = { ...into };
    for (const [k, v] of Object.entries(from)) {
      const operand = (v as { operand?: unknown } | null)?.operand;
      if (typeof operand === 'number') out[k] = ((out[k] as number | undefined) ?? 0) + operand;
      else if (v !== null && typeof v === 'object' && Object.getPrototypeOf(v) === Object.prototype) {
        out[k] = merge((out[k] as Record<string, unknown> | undefined) ?? {}, v as Record<string, unknown>);
      } else out[k] = v;
    }
    return out;
  };
  const ref = (path: string): unknown => ({
    path,
    collection: (name: string) => ({ doc: (id: string) => ref(`${path}/${name}/${id}`) }),
    get: async () => ({ data: () => docs.get(path) }),
  });
  const db = {
    collection: (name: string) => ({ doc: (id: string) => ref(`${name}/${id}`) }),
    runTransaction: async (run: (tx: unknown) => Promise<unknown>) =>
      run({
        get: async (r: { path: string }) => ({ data: () => docs.get(r.path) }),
        set: (r: { path: string }, data: Record<string, unknown>) => docs.set(r.path, merge(docs.get(r.path) ?? {}, data)),
      }),
  };
  return { db: db as unknown as Firestore, docs };
}

const side = (at: number): Say => ({ key: sayKey('side', 'art-1'), kind: 'side', at });
const guess = (at: number): Say => ({ key: sayKey('guess', 'sheep'), kind: 'guess', at });
const poll = (at: number): Say => ({ key: sayKey('poll', 'doors'), kind: 'poll', at });

test('each reader is counted once, and the counts say nothing of who', async () => {
  const { db, docs } = memory();
  assert.deepEqual(await countSay(db, 'u1', side(80)), { counted: true, counts: { n: 1, at: { '80': 1 } } });
  assert.deepEqual(await countSay(db, 'u2', side(80)), { counted: true, counts: { n: 2, at: { '80': 2 } } });
  assert.deepEqual(await countSay(db, 'u2', side(80)), { counted: false, counts: { n: 2, at: { '80': 2 } } });
  assert.deepEqual(Object.keys(docs.get('daily/side~art-1') as object).sort(), ['at', 'kind', 'updated']);
});

test('who thinks again on a claim moves their one count; a guess and an answer are the first', async () => {
  const { db } = memory();
  await countSay(db, 'u1', side(80));
  await countSay(db, 'u2', side(20));
  assert.deepEqual(await countSay(db, 'u1', side(20)), { counted: true, counts: { n: 2, at: { '20': 2 } } });
  await countSay(db, 'u1', guess(30));
  assert.deepEqual(await countSay(db, 'u1', guess(95)), { counted: false, counts: { n: 1, at: { '30': 1 } } });
  await countSay(db, 'u1', poll(0));
  assert.deepEqual(await countSay(db, 'u1', poll(2)), { counted: false, counts: { n: 1, at: { '0': 1 } } });
});

test('the phone names a thing\'s counts as the server does', () => {
  const phone = readFileSync(new URL('../../lib/sync/daily_says.dart', import.meta.url), 'utf8');
  assert.ok(phone.includes("static String keyOf(String kind, String id) => '$kind~$id';"));
  assert.ok(phone.includes("'sayDaily'"));
});
