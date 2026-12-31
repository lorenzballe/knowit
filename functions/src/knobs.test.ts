import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { test } from 'node:test';
import { fileURLToPath } from 'node:url';

import { FRESH_MS, Knobs, REMOTE_URL, REMOTE_VERSION_URL, SWITCHES, TUNABLES, bundledKnobs, knobsReader } from './knobs.js';
import { SUBJECT_PICTURES } from './newsPicture.js';
import { BOOK_AUDIO_MONTH_CHARS, DAY_BUDGET_USD, LISTEN_CARDS_PER_DAY, LISTEN_DAY_CHARS, LISTEN_MONTH_CHARS, MONTH_BUDGET_USD } from './limits.js';

const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..', '..');

/** The server's knobs as the checker lists them (tool/remote/parts/server_knobs.json). */
function listed(): { flags: Record<string, { default: boolean }>; tunables: Record<string, { type: string; default: number; min: number; max: number }> } {
  return JSON.parse(readFileSync(join(ROOT, 'tool', 'remote', 'parts', 'server_knobs.json'), 'utf8'));
}

const doc = (app: unknown, hash = 'h1') => ({ schema: 1, hash, app, strings: {}, explore: null, looks: null });

test('every knob the server reads is the one the checker holds documents to: the same names, values and ranges', () => {
  const list = listed();
  // The photographs of the news by subject are the one list among numbers.
  const { 'news.photos': photos, ...numbers } = list.tunables;
  assert.deepEqual(photos, { type: 'photos', default: SUBJECT_PICTURES });
  list.tunables = numbers;
  assert.deepEqual(Object.keys(TUNABLES).sort(), Object.keys(list.tunables).sort());
  for (const [name, spec] of Object.entries(TUNABLES)) {
    assert.deepEqual({ type: 'count', ...spec }, list.tunables[name], name);
    assert.ok(spec.min <= spec.default && spec.default <= spec.max, name);
  }
  assert.deepEqual(Object.keys(SWITCHES).sort(), Object.keys(list.flags).sort());
  for (const [name, spec] of Object.entries(SWITCHES)) assert.deepEqual(spec, list.flags[name], name);
  // And none is a knob the phones read.
  const app = JSON.parse(readFileSync(join(ROOT, 'tool', 'remote', 'parts', 'app_knobs.json'), 'utf8'));
  for (const name of [...Object.keys(TUNABLES), ...Object.keys(SWITCHES)]) {
    assert.ok(!(name in app.tunables) && !(name in app.flags), name);
  }
});

test('without a document the server keeps what it kept before the knobs: $1 a day, $15 a month, the same characters, App Check not asked', () => {
  const k = Knobs.built;
  assert.equal(k.number('ai.dayCents'), DAY_BUDGET_USD * 100);
  assert.equal(k.number('ai.monthCents'), MONTH_BUDGET_USD * 100);
  assert.equal(k.number('listen.dayChars'), LISTEN_DAY_CHARS);
  assert.equal(k.number('listen.monthChars'), LISTEN_MONTH_CHARS);
  assert.equal(k.number('listen.plusCardsPerDay'), LISTEN_CARDS_PER_DAY);
  assert.equal(k.number('books.monthChars'), BOOK_AUDIO_MONTH_CHARS);
  assert.equal(k.on('appCheck.enforce'), false);
  // A trial asks fewer questions a day than Astute+, and the address more than either.
  assert.ok(k.number('ai.trialPerDay') < k.number('ai.plusPerDay'));
  assert.ok(k.number('ai.perAddressDay') > k.number('ai.plusPerDay'));
  assert.ok(k.number('listen.trialCardsPerDay') < k.number('listen.plusCardsPerDay'));
  assert.ok(k.number('books.freePartsPerDay') < k.number('books.trialPartsPerDay'));
  assert.ok(k.number('books.trialPartsPerDay') < k.number('books.plusPartsPerDay'));
});

test('a document sets a number in its range as a whole number, and anything else leaves that number as it was, one at a time', () => {
  const k = Knobs.of(doc({ tunables: { 'ai.dayCents': 300, 'ai.trialPerDay': 0, 'ai.plusPerDay': 2.5, 'ai.perAddressDay': -1, 'gift.perAddressMonth': '2', 'push.askGapDays': 5 } }));
  assert.equal(k.number('ai.dayCents'), 300);
  assert.equal(k.number('ai.trialPerDay'), 0, 'nought is a number like any other: no questions on a trial');
  assert.equal(k.number('ai.plusPerDay'), TUNABLES['ai.plusPerDay'].default);
  assert.equal(k.number('ai.perAddressDay'), TUNABLES['ai.perAddressDay'].default);
  assert.equal(k.number('gift.perAddressMonth'), TUNABLES['gift.perAddressMonth'].default);
  assert.equal(k.hash, 'h1');
  // Past the top of its range it is not taken either.
  assert.equal(Knobs.of(doc({ tunables: { 'ai.dayCents': 100_001 } })).number('ai.dayCents'), 100);
  assert.equal(Knobs.of(doc({ tunables: { 'ai.dayCents': 100_000 } })).number('ai.dayCents'), 100_000);
});

test("a document names the photographs a subject's news stands under, one subject at a time", () => {
  assert.equal(Knobs.built.photos, SUBJECT_PICTURES);
  const set = Knobs.of(doc({ tunables: { 'news.photos': { nature: ['Snow', 'Iceberg'], sport: [], art: ['Louvre', 3], gossip: ['Crown'] } } })).photos;
  assert.deepEqual(set.nature, ['Snow', 'Iceberg']);
  assert.deepEqual(set.sport, SUBJECT_PICTURES.sport, 'an empty list is no list');
  assert.deepEqual(set.art, SUBJECT_PICTURES.art, 'nor is one with anything but titles');
  assert.ok(!('gossip' in set));
  assert.deepEqual(Knobs.of(doc({ tunables: { 'news.photos': 'Snow' } })).photos, SUBJECT_PICTURES);
});

test("the parts of a book everybody hears are the app's own number of those everybody reads", () => {
  assert.equal(Knobs.built.freeParts, 1);
  assert.equal(Knobs.of(doc({ tunables: { 'books.freeParts': 3 } })).freeParts, 3);
  for (const odd of [0, 9, 2.5, '3', null]) assert.equal(Knobs.of(doc({ tunables: { 'books.freeParts': odd } })).freeParts, 1, String(odd));
});

test("a server switch is true or false, or {on} with no audience: the server has no phone to aim one at", () => {
  assert.equal(Knobs.of(doc({ flags: { 'appCheck.enforce': true } })).on('appCheck.enforce'), true);
  assert.equal(Knobs.of(doc({ flags: { 'appCheck.enforce': { on: true } } })).on('appCheck.enforce'), true);
  assert.equal(Knobs.of(doc({ flags: { 'appCheck.enforce': { on: true, audience: { rollout: 50 } } } })).on('appCheck.enforce'), false);
  assert.equal(Knobs.of(doc({ flags: { 'appCheck.enforce': 'yes' } })).on('appCheck.enforce'), false);
  assert.equal(Knobs.of(null).on('appCheck.enforce'), false);
  assert.equal(Knobs.of({ app: null }).number('ai.dayCents'), 100);
});

test('the deploy carries the document as the site publishes it, and the knobs are read from it', () => {
  const published = JSON.parse(readFileSync(join(ROOT, 'web', 'remote', 'config.json'), 'utf8'));
  const k = bundledKnobs();
  assert.equal(k.hash, published.hash);
  assert.equal(bundledKnobs('/nowhere/remote.json'), Knobs.built);
});

/** A site that answers the note and the document, counting what it was asked. */
function site(note: unknown, body: unknown, ok = true) {
  const asked: string[] = [];
  const fetcher = (async (url: string) => {
    asked.push(url);
    if (!ok) return new Response('down', { status: 503 });
    return new Response(JSON.stringify(url === REMOTE_VERSION_URL ? note : body), { status: 200 });
  }) as typeof fetch;
  return { asked, fetcher };
}

test('the knobs are kept current as the phones keep the document: the note at most every ten minutes, the document only when the note names another', async () => {
  let now = 1_000_000;
  const raised = doc({ tunables: { 'ai.dayCents': 500 } }, 'h2');
  const s = site({ schema: 1, hash: 'h2' }, raised);
  const read = knobsReader(s.fetcher, () => Knobs.of(doc({}, 'h1')), () => now);
  assert.equal((await read()).number('ai.dayCents'), 500);
  assert.deepEqual(s.asked, [REMOTE_VERSION_URL, REMOTE_URL]);
  // Within ten minutes, nothing is asked.
  now += FRESH_MS - 1;
  assert.equal((await read()).number('ai.dayCents'), 500);
  assert.equal(s.asked.length, 2);
  // After them the note is asked, and the same name fetches nothing more.
  now += 1;
  await read();
  assert.deepEqual(s.asked, [REMOTE_VERSION_URL, REMOTE_URL, REMOTE_VERSION_URL]);
});

test('a site that does not answer, or a document that is not the one the note named, leaves the knobs as they were', async () => {
  const start = () => Knobs.of(doc({ tunables: { 'ai.dayCents': 200 } }, 'h1'));
  const down = site(null, null, false);
  assert.equal((await knobsReader(down.fetcher, start, () => 0)()).number('ai.dayCents'), 200);
  const stale = site({ hash: 'h3' }, doc({ tunables: { 'ai.dayCents': 900 } }, 'h2'));
  assert.equal((await knobsReader(stale.fetcher, start, () => 0)()).number('ai.dayCents'), 200);
  const broken = { fetcher: (async () => new Response('{not json', { status: 200 })) as typeof fetch };
  assert.equal((await knobsReader(broken.fetcher, start, () => 0)()).number('ai.dayCents'), 200);
});
