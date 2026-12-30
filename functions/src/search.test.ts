import assert from 'node:assert/strict';
import { test } from 'node:test';

import type { Bank, Card } from './bank.js';
import { search } from './search.js';

const card = (id: string, question: string, more: Partial<Card> = {}): Card =>
  ({ id, topic: 'science', question, answer: '', ...more }) as Card;

const bankOf = (...cards: Card[]): Bank => ({ cards, byId: new Map(cards.map((c) => [c.id, c])), version: 't' }) as unknown as Bank;
const ids = (bank: Bank, asked: string, limit?: number) => search(bank, asked, limit).map((c) => c.id);

test('a word is found where one begins, never inside another', () => {
  const bank = bankOf(
    card('price', 'Why does the price of coffee rise twice a year?'),
    card('ice', 'Why does ice float?'),
    card('iceberg', 'How much of an iceberg is under the sea?'),
    card('fridge', 'What does a fridge do?', { answer: 'It keeps the ice.' }),
  );
  assert.deepEqual(ids(bank, 'ice'), ['ice', 'fridge', 'iceberg']);
  assert.deepEqual(ids(bank, 'ICE '), ['ice', 'fridge', 'iceberg']);
  // What stands only inside other words is nothing: the phone shows it, last,
  // from its own cards, and only where nothing else is found.
  assert.deepEqual(ids(bank, 'offee'), []);
});

test('every word typed, wherever it stands, the question before the rest', () => {
  const bank = bankOf(
    card('tells', 'What does a bank do at night?', { answer: 'It lends your money. Saving it is dull.' }),
    card('asks', 'Is saving money worth it?'),
    card('half', 'Where does money come from?'),
    card('key', 'Why do we wait?', { keywords: ['money', 'savings'] }),
  );
  assert.deepEqual(ids(bank, 'money saving'), ['asks', 'tells', 'key']);
});

test('a plural finds the one, and one finds its plural', () => {
  const bank = bankOf(card('one', 'What makes a habit stick?'), card('many', 'How many habits can you hold?'), card('dress', 'Why did he dress up?'));
  assert.deepEqual(ids(bank, 'habits'), ['one', 'many']);
  assert.deepEqual(ids(bank, 'habit'), ['one', 'many']);
  assert.deepEqual(ids(bank, 'dress'), ['dress']);
});

test('no more than asked for, the best kept, and nothing a phone would not deal', () => {
  const bank = bankOf(
    ...Array.from({ length: 40 }, (_, i) => card(`says-${i}`, 'What is this?', { answer: 'A brain.' })),
    card('asks', 'What does a brain weigh?'),
    card('gone', 'What does a brain cost?', { disabled: true }),
    card('part', 'What does a brain want?', { book: 'a-book' } as Partial<Card>),
  );
  const found = ids(bank, 'brain');
  assert.equal(found.length, 30);
  assert.equal(found[0], 'asks', 'the last in the bank, and the first to be shown');
  assert.ok(!found.includes('gone') && !found.includes('part'));
  assert.deepEqual(ids(bank, '  '), []);
});
