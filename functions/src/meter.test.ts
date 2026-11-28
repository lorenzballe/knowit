import assert from 'node:assert/strict';
import { test } from 'node:test';

import { addressGate, memoryMeter } from './meter.js';

const DAY = '2026-11-28';

test("an account takes so many questions a day; once they are taken nothing more is counted, and the next day has its own", async () => {
  const m = memoryMeter();
  const said = [];
  for (let i = 0; i < 4; i++) said.push(await m.take('ana', 'place-a', DAY, 'ai', { account: 3, address: 100 }));
  assert.deepEqual(said, ['ok', 'ok', 'ok', 'account']);
  assert.equal(m.accounts.get(`ana/${DAY}`)!.ai, 3);
  assert.equal(m.places.get('place-a')!.ai, 3);
  assert.equal(await m.take('ana', 'place-a', '2026-11-29', 'ai', { account: 3, address: 100 }), 'ok');
  // Questions and parts of books are counted apart.
  assert.equal(await m.take('ana', 'place-a', DAY, 'books', { account: 3 }), 'ok');
});

test('one address shares its allowance among every account on it: a script making accounts in one place gets no more', async () => {
  const m = memoryMeter();
  const said = [];
  for (let i = 0; i < 5; i++) said.push(await m.take(`farm-${i}`, 'place-a', DAY, 'ai', { account: 10, address: 3 }));
  assert.deepEqual(said, ['ok', 'ok', 'ok', 'address', 'address']);
  // Another place, another allowance; an address that could not be read is counted against nobody.
  assert.equal(await m.take('farm-9', 'place-b', DAY, 'ai', { account: 10, address: 3 }), 'ok');
  assert.equal(await m.take('farm-9', null, DAY, 'ai', { account: 10, address: 3 }), 'ok');
  // Refused, nothing was counted for the account.
  assert.equal(m.accounts.get(`farm-4/${DAY}`)?.ai ?? 0, 0);
});

test("everybody's questions together have a ceiling of their own, and a question given back is everyone's to ask again", async () => {
  const m = memoryMeter();
  assert.equal(await m.take('a', null, DAY, 'ai', { account: 5, everyone: 2 }), 'ok');
  assert.equal(await m.take('b', null, DAY, 'ai', { account: 5, everyone: 2 }), 'ok');
  assert.equal(await m.take('c', null, DAY, 'ai', { account: 5, everyone: 2 }), 'everyone');
  await m.giveBack('b', null, DAY, 'ai', true);
  assert.equal(m.everyone.get(DAY), 1);
  assert.equal(m.accounts.get(`b/${DAY}`)!.ai, 0);
  assert.equal(await m.take('c', null, DAY, 'ai', { account: 5, everyone: 2 }), 'ok');
  // Nought is an allowance like any other: nothing at all.
  assert.equal(await m.take('d', null, DAY, 'ai', { account: 0 }), 'account');
});

test("an address has so many characters of new audio a day, asked before a clip is read and counted after", async () => {
  const m = memoryMeter();
  const gate = addressGate(m, 'place-a', DAY, 1000);
  assert.equal(await gate.mayMake(600), true);
  await gate.made(600);
  assert.equal(await gate.mayMake(400), true);
  assert.equal(await gate.mayMake(401), false);
  await gate.made(400);
  assert.equal(await gate.mayMake(1), false);
  assert.equal(m.places.get('place-a')!.chars, 1000);
  // A caller whose address could not be read is held by the other limits alone.
  assert.equal(await addressGate(m, null, DAY, 0).mayMake(5000), true);
});
