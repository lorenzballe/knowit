import { test } from 'node:test';
import assert from 'node:assert/strict';

import { Bank, asks, graded, traitsOf } from './bank.js';
import { TRIAL_CARDS, TRIAL_A_SUBJECT, WORKS_CARDS, addFared, crowdDocOf, crowdFrom, crowdKept, crowdRight, faredOf, promise, trialCards, trialsFor, whatWorks } from './crowd.js';
import { drawn } from './deal.js';
import { MIN_ANSWERS, MIN_EXPOSURES, PublicCard, QUALITY_SWING, assess, emptyTally, qualityOf } from './scorecard.js';

const bank = Bank.bundled();
const met = (exposures: number, kept = 0, thrown = 0, answers = 0, right = 0): PublicCard => ({ exposures, answers, right, sure: 0, sureWrong: 0, kept, thrown, dwellMs: 9000 });

test('a card readers keep is good and one they throw down is not; one they do both with stays as it was judged', () => {
  const [a, b, c, d] = bank.live;
  const tally = (likes: number, dislikes: number) => ({ tally: { ...emptyTally(), readers: 60, exposures: 60, likes, dislikes }, picks: [] });
  const night = assess(bank, new Map([[a.id, tally(30, 0)], [b.id, tally(0, 20)], [c.id, tally(30, 20)], [d.id, tally(3, 1)]]), []);
  assert.deepEqual(crowdKept(night), { kept: [a.id], thrown: [b.id] });
});

test('how often a question is answered right is said from thirty answers, and only of a card that marks one', () => {
  const question = bank.live.find((c) => graded(c))!, other = bank.live.filter((c) => graded(c))[1], read = bank.live.find((c) => !asks(c))!;
  const right = crowdRight(bank, { [question.id]: met(80, 0, 0, 60, 45), [other.id]: met(80, 0, 0, MIN_ANSWERS - 1, 3), [read.id]: met(80, 0, 0, 60, 60) });
  assert.deepEqual(right, { [question.id]: 0.75 });
});

test('what works is learned across the cards, and only once enough of them are known', () => {
  // Readers who keep what opens with a paradox twice as often, whatever it is about.
  const hook = [...new Set(bank.live.map((c) => c.hook))].find((h) => bank.live.filter((c) => c.hook === h).length > 200) as string;
  const some = bank.live.filter((c, i) => i % 18 === 0).slice(0, 200);
  const cards = Object.fromEntries(some.map((c) => [c.id, met(100, c.hook === hook ? 24 : 12, 3)]));
  const works = whatWorks(bank, cards);
  const hooks = Object.entries(works).filter(([t]) => t.startsWith('hook:')).sort((a, b) => b[1] - a[1]);
  assert.equal(hooks[0][0], `hook:${hook}`);
  assert.ok(works[`hook:${hook}`] > 0.2, `${works[`hook:${hook}`]}`);
  assert.ok(!Object.keys(works).some((t) => t.startsWith('topic:')), 'which subjects is the reader\'s to say');
  // A card nobody has met starts from how cards like it do, no further than readers can move it.
  const fresh = bank.live.filter((c) => !(c.id in cards));
  const mean = (list: typeof fresh) => list.reduce((n, c) => n + promise(c, works), 0) / list.length;
  assert.ok(mean(fresh.filter((c) => c.hook === hook)) > mean(fresh.filter((c) => c.hook !== hook)) + 0.1);
  for (const c of fresh) assert.ok(Math.abs(promise(c, works) - 1) <= QUALITY_SWING + 1e-9);
  assert.equal(promise({ ...fresh[0] }, Object.fromEntries(traitsOf(fresh[0]).map((t) => [t, 9]))), 1 + QUALITY_SWING);
  // Nothing from a handful of cards, nor from cards few readers met.
  assert.deepEqual(whatWorks(bank, Object.fromEntries(some.slice(0, WORKS_CARDS - 1).map((c) => [c.id, met(100, 20)]))), {});
  assert.deepEqual(whatWorks(bank, Object.fromEntries(some.map((c) => [c.id, met(MIN_EXPOSURES - 1, 20)]))), {});
});

test('the cards on trial: reads nobody has judged, two of a subject, the ones already on their way first', () => {
  const trial = trialCards(bank, {}, new Set(), {});
  assert.ok(trial.length <= TRIAL_CARDS && trial.length >= 30, `${trial.length}`);
  const by = new Map<string, number>();
  for (const id of trial) {
    const c = bank.byId.get(id)!;
    assert.ok(!asks(c) && !c.pick && !c.disabled, id);
    by.set(c.topic, (by.get(c.topic) ?? 0) + 1);
  }
  assert.ok([...by.values()].every((n) => n <= TRIAL_A_SUBJECT));
  assert.deepEqual(trialCards(bank, {}, new Set(), {}), trial, 'the same every night until readers meet them');
  // One half way is finished before another begins; one readers have met enough, or judged, is done.
  const waiting = bank.live.filter((c) => !asks(c) && !c.pick && !c.expires && !c.book && !drawn(c) && !trial.includes(c.id));
  const [half, done, judged] = waiting.filter((c) => c.topic === waiting[0].topic);
  const next = trialCards(bank, { [half.id]: met(12), [done.id]: met(MIN_EXPOSURES) }, new Set([judged.id]), {});
  assert.ok(next.includes(half.id));
  assert.ok(!next.includes(done.id) && !next.includes(judged.id));
});

test('few readers have few cards on trial, or none: one whose numbers never come is only a worse card', () => {
  assert.equal(trialsFor(0, 4), 0);
  assert.equal(trialsFor(8, 4), 0, 'eight readers a day judge nothing in two weeks');
  assert.equal(trialsFor(20, 4), 2);
  assert.equal(trialsFor(100, 4), 11);
  assert.equal(trialsFor(10_000, 4), TRIAL_CARDS);
  assert.equal(trialsFor(10_000, 0), 0, 'switched off');
  assert.equal(crowdDocOf(bank, assess(bank, new Map(), []), trialsFor(8, 4)).trial.length, 0);
  assert.equal(crowdDocOf(bank, assess(bank, new Map(), []), trialsFor(20, 4)).trial.length, 2);
});

test('how a day fared, by how each card came to be dealt and by its mark', () => {
  const reads = bank.live.filter((c) => !asks(c)), questions = bank.live.filter(asks);
  const [q1, q2] = questions.filter((c) => c.pick === 1);
  const chosen = reads.find((c) => c.pick === 2)!, random = reads.find((c) => !c.pick)!, unseen = reads.filter((c) => !c.pick)[1];
  const day = { cards: [{ id: q1.id }, { id: q2.id }, { id: chosen.id }, { id: random.id }, { id: unseen.id }], own: [q1.id, q2.id, chosen.id], reviews: [q2.id], explorer: null, trial: null, local: null };
  const fared = faredOf(day, [
    { t: 1, e: 'view', c: q1.id }, { t: 2, e: 'view', c: q2.id }, { t: 3, e: 'view', c: chosen.id }, { t: 4, e: 'like', c: chosen.id },
    { t: 5, e: 'view', c: random.id }, { t: 6, e: 'skip', c: random.id }, { t: 7, e: 'like', c: 'gone-1' },
  ], bank);
  assert.deepEqual(fared, { 'own:ask': [1, 0, 0], review: [1, 0, 0], 'own:read': [1, 1, 0], 'random:read': [1, 0, 1], good: [2, 0, 0], loved: [1, 1, 0], other: [1, 0, 1] });
  // Taken back is not kept, nor thrown.
  assert.deepEqual(faredOf({ cards: [{ id: random.id }], own: [] }, [{ t: 1, e: 'view', c: random.id }, { t: 2, e: 'like', c: random.id }, { t: 3, e: 'unlike', c: random.id }], bank)['random:read'], [1, 0, 0]);
  assert.deepEqual(addFared({ good: [1, 1, 0] }, { good: [2, 0, 1], loved: [1, 1, 0], broken: 'x' }), { good: [3, 1, 1], loved: [1, 1, 0] });
});

test('with no readers there is nothing to say, and the dealer is told nothing', () => {
  const doc = crowdDocOf(bank, assess(bank, new Map(), []));
  assert.deepEqual([doc.kept, doc.thrown, doc.right, doc.works], [[], [], {}, {}]);
  const crowd = crowdFrom(bank, doc, {});
  assert.equal(crowd.quality.size, 0);
  assert.equal(crowd.marks.trial.size, doc.trial.length);
  // A document that is not there, or not what it should be, is nothing too.
  assert.equal(crowdFrom(bank, {}, {}).marks.kept.size, 0);
  assert.equal(crowdFrom(bank, { kept: 'x', right: [] } as never, {}).marks.kept.size, 0);
});

test('a card weighs what its readers say, and until they have, what cards like it would', () => {
  const [a, b] = bank.live;
  const works = Object.fromEntries(traitsOf(a).map((t) => [t, 0.2]));
  const { quality } = crowdFrom(bank, { works }, { [a.id]: met(5, 0, 0), [b.id]: met(3000, 900, 0) });
  assert.ok((quality.get(a.id) as number) > 1.2, 'expected good, hardly met');
  assert.equal(quality.get(b.id), qualityOf(met(3000, 900, 0), promise(b, works)));
  assert.ok(Math.abs((quality.get(b.id) as number) - (1 + QUALITY_SWING)) < 0.02, 'what readers did is what counts in the end');
});
