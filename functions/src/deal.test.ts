import { test } from 'node:test';
import assert from 'node:assert/strict';

import { Bank, Card, asks, graded, editionOf, expiredOn, isSunday, localDate, localHour, shiftDate } from './bank.js';
import { keyed, unit } from './rng.js';
import { buildProfile, readOnboarding, readTrace, weightsOn, dayNumberOf, Event, Snapshot } from './profile.js';
import { NO_CROWD, RULES, TRIAL_FROM_DAY, arrangeDay, besides, comingBack, commonOfEdition, dealDay, dealOwn, drawn, cardWeights, explorerDay, fit, goodToday, markOf, ownCardsFor, questionOfEdition, recipeOf, setCrowd, setRules, stockOf, EXPLORER_SHARE, OWN_FREE, OWN_REWARDED, OWN_SUNDAY, PILLS_PER_DAY, SHOWCASE_DAYS, SHOWCASE_DRAWN, SHOWCASE_WORDS, BEST_WEIGHT, DRAWN_WEIGHT, GOOD_WEIGHT } from './deal.js';
import { ALL_TIME_SEED, LIST_CARDS, LIST_READERS, Tallies, allTime, askingCards, buildGlobalExplore, buildPersonalExplore, pickedCards, topList, worthShowing } from './explore.js';
import { search } from './search.js';
import { ACTIVE_DAYS, KEEP_TRACE_DAYS, LAPSED_WINDOW_DAYS, SHELF_EVERY_MS, askableDate, datesToPrepare, dayDocument, hourFor, lapsedWindows } from './serve.js';

const bank = Bank.bundled();
const PARITY = new Map<string, number>([['space-landing-sites-3', 2], ['sport-streaks-2', -2], ['economics-anchoring-6', 0], ['technology-charging-4', 1], ['thinking-h2', 0], ['medicine-symptoms-9', 2], ['language-spin-2', -1]]);
const PARITY_TASTE: Record<string, number> = {
  'topic:economics': -0.075170206,
  'genre:economics.pricing_tricks': -0.105238288,
  'era:recent': 0.024510449,
  'hook:practical': -0.030068082,
  'mood:practical': -0.145618057,
  'topic:thinking': -0.067914318,
  'era:timeless': -0.091803921,
  'hook:number': -0.310856056,
  'mood:wonder': -0.027165727,
  'topic:space': 1.755022330,
  'genre:space.the_moon': 2.457031261,
  'era:twentieth': 0.125495581,
  'hook:puzzle': -0.227319553,
  'topic:sport': -2.323321211,
};
const NOW = Date.UTC(2026, 9, 3, 9, 30);
const DAY = '2026-10-03';

function even(at = 1): Record<string, number> {
  return Object.fromEntries(Object.keys(bank.live.reduce((m, c) => ({ ...m, [c.topic]: 1 }), {})).filter((t) => t !== 'thinking').map((t) => [t, at]));
}

function profileOf(snapshot: Snapshot, events: Event[] = [], plus = false) {
  const activity = new Map<string, Event[]>();
  for (const e of events) {
    const day = new Date(e.t).toISOString().slice(0, 10);
    activity.set(day, [...(activity.get(day) ?? []), e]);
  }
  return buildProfile(snapshot, activity, { tz: 120, plus }, bank, NOW);
}

// ── The same numbers as the phone ────────────────────────────────────────

test('the hashes are the phone\'s, bit for bit', () => {
  // Reference values printed by the phone's betUnit (lib/explore/blocks/bets/answers.dart),
  // the same function: the dealer's seeds (seedOf) rest on them.
  assert.equal(unit('seed:science-1'), 0.9956654456909746);
  assert.equal(unit('2026-10:space-2'), 0.31467695790342987);
  assert.equal(unit('2026-10-03:space-2'), 0.5869718969333917);
  assert.equal(unit('seed:thinking-4'), 0.10241766786202788);
  assert.equal(keyed('astuto-all-time') >= 0, true);
});

test('the shelves that turn over are the phone\'s, card for card', () => {
  assert.deepEqual(pickedCards(bank, DAY, 6).map((c) => c.id), [
    'space-gps-relativity-clocks', 'sport-ancient-2', 'economics-slot-payback', 'weird_facts-marble-football-fields', 'technology-messina-record-span', 'thinking-the-blame-trap',
  ]);
  assert.deepEqual(pickedCards(bank, ALL_TIME_SEED, 6).map((c) => c.id), [
    'language-internet-slang-7', 'economics-slot-payback', 'nature-glass-co2-savings', 'technology-messina-record-span', 'thinking-the-blame-trap', 'medicine-headline-18-percent',
  ]);
  // Reference values printed by askingPills (lib/data/pills_repository.dart).
  assert.deepEqual(askingCards(bank, ALL_TIME_SEED, 6).map((c) => c.id), [
    'language-language-change-3', 'economics-averages-that-mislead-2', 'nature-bees-1', 'technology-messina-record-span', 'thinking-h10', 'medicine-headline-18-percent',
  ]);
});

test('a question from every subject: each one with an answer, one subject after another, not the hardest again', () => {
  const asking = askingCards(bank, ALL_TIME_SEED, 40);
  assert.equal(asking.length, 40);
  assert.ok(asking.every(graded));
  // A round of the subjects before any comes back.
  const subjects = new Set(bank.live.map((c) => c.topic)).size;
  assert.equal(new Set(asking.slice(0, subjects).map((c) => c.topic)).size, subjects);
  // Not ranked hardest first: that is For the sharpest, further down the phone's Explore.
  assert.ok(asking.filter((c) => c.difficulty !== 'hard').length > asking.length / 2);
  // And it holds still: the same list every time it is asked for.
  assert.deepEqual(askingCards(bank, ALL_TIME_SEED, 40).map((c) => c.id), asking.map((c) => c.id));
  assert.deepEqual(buildGlobalExplore(bank, new Map(), new Map(), DAY, NOW).asking.map((c) => c.id), asking.map((c) => c.id));
});

test('the calendar is read, and chained past its end', () => {
  const e = editionOf(DAY);
  assert.equal(e, 33);
  assert.equal(questionOfEdition(bank, e)?.id, bank.editions.get(e));
  assert.deepEqual(commonOfEdition(bank, e).map((c) => c.id), bank.commons.get(e));
  const beyond = Math.max(...bank.editions.keys()) + 1;
  const q = questionOfEdition(bank, beyond);
  assert.ok(q && graded(q) && q.topic === 'thinking');
  const c = commonOfEdition(bank, beyond);
  assert.equal(c.length, 8);
  assert.equal(new Set(c.map((x) => x.topic)).size, 8);
  assert.ok(c.every((x) => !asks(x)));
});

// ── Reading the reader ───────────────────────────────────────────────────

test('the onboarding is read as the phone reads it', () => {
  const untold = readOnboarding(even(), new Set(), new Set());
  assert.equal(untold.shape, 'untold');
  assert.ok(Object.values(untold.levels).every((l) => l === 1));
  const fan = readOnboarding({ ...even(0.4), space: 1, history: 0.9 }, new Set(), new Set());
  assert.equal(fan.shape, 'generalist');
  assert.deepEqual(fan.claimed.sort(), ['history', 'space']);
  assert.equal(fan.levels.space, 2);
  assert.equal(fan.levels.economics, 1);
  const pruned = readOnboarding(even(0.8), new Set(), new Set(['space.the_moon.moon_dust']));
  assert.ok(pruned.claimed.includes('space'));
  assert.equal(pruned.lean['strand:space.the_moon.tides'], 0.9);
  const w = weightsOn(fan, 0, fan.weights);
  assert.ok(w.space / w.economics > fan.weights.space / fan.weights.economics);
  assert.deepEqual(weightsOn(fan, 3, fan.weights), fan.weights);
});

test('the subjects a reader loves are claimed, start solid and are dealt twice as much, as the phone has it', () => {
  // Loved with the mix walked past: no longer a reader who said nothing.
  const walked = readOnboarding({}, new Set(), new Set(), ['music', 'space']);
  assert.notEqual(walked.shape, 'untold');
  assert.deepEqual(walked.claimed.sort(), ['music', 'space']);
  assert.equal(walked.levels.music, 2);
  assert.equal(walked.levels.economics, 1);
  // With a mix left as it starts, the same; the mix as said is kept as said.
  const even1 = readOnboarding(even(), new Set(), new Set(), ['history']);
  assert.deepEqual(even1.claimed, ['history']);
  assert.deepEqual(even1.weights, even());
  // A love out of the mix, a subject the bank lacks, a fourth and a twice-said one do not count.
  const mix = { ...even(), sport: 0 };
  delete (mix as Record<string, number>).sport;
  const odd = readOnboarding(mix, new Set(), new Set(), ['sport', 'astrology', 'art', 'art', 'cinema', 'music', 'food']);
  assert.deepEqual(odd.claimed.sort(), ['art', 'cinema', 'music']);
  // And what is dealt of the reader's own leans to them, twice over.
  const p = profileOf({ topicWeights: even(), lovedTopics: ['music'] });
  assert.equal(p.weights.music / p.weights.economics, 2);
  assert.ok(p.claimed.includes('music'));
  const none = profileOf({ topicWeights: even() });
  assert.equal(none.weights.music, none.weights.economics);
  assert.equal(none.shape, 'untold');
});

test('loves the phone already put on the wheel are not leaned twice', () => {
  // The phone's seeded wheel: music at full, every other subject at half.
  const seeded = { ...even(0.5), music: 1 };
  const p = profileOf({ topicWeights: seeded, lovedTopics: ['music'], lovesSeeded: true });
  assert.equal(p.weights.music / p.weights.economics, 2);
  assert.ok(p.claimed.includes('music'));
  // A backup from before the seeding still has its loves leaned here.
  const old = profileOf({ topicWeights: even(), lovedTopics: ['music'] });
  assert.equal(old.weights.music / old.weights.economics, 2);
});

test('the first days are sharpened by the shape read with the loves, as the phone has it', () => {
  // An even mix with a love: the phone reads it as told (the love says
  // something), so the first morning sharpens the mix, the love on top,
  // rather than leaning to the hooks as for a reader who said nothing.
  const p = profileOf({ topicWeights: even(), lovedTopics: ['music'] });
  assert.notEqual(p.shape, 'untold');
  const w = weightsOn(p, 0, p.weights);
  assert.equal(w.music / w.economics, Math.pow(2, 3));
  assert.equal(w.psychology, w.economics);
});

test('the trace moves the taste: what held the reader, what they threw on, what they never opened', () => {
  const slow = bank.live.find((c) => c.strand === 'space.black_holes.event_horizons' && !asks(c)) as typeof bank.live[0];
  const fast = bank.live.find((c) => c.strand === 'sport.rules_and_why.offside' && !asks(c)) as typeof bank.live[0];
  const shown = bank.live.find((c) => c.strand === 'food.spices.chilli') as typeof bank.live[0];
  const events: Event[] = [
    ...Array.from({ length: 6 }, (_, i) => ({ t: NOW - 3_600_000 * (i + 1), e: 'next', c: 'science-1', ms: 8000 })),
    { t: NOW - 1000, e: 'next', c: slow.id, ms: 30_000 },
    { t: NOW - 2000, e: 'next', c: fast.id, ms: 900 },
    { t: NOW - 3000, e: 'seen', c: shown.id, sh: 'today' },
    { t: NOW - 4000, e: 'like', c: slow.id },
  ];
  const activity = new Map<string, Event[]>([[DAY, events]]);
  const read = readTrace(activity, bank, NOW);
  assert.equal(read.medianMs, 8000);
  assert.equal(read.points.get(slow.id), 2);
  assert.equal(read.points.get(fast.id), -1);
  assert.equal(read.points.has(shown.id), false);
  const p = profileOf({ seenIds: [slow.id, fast.id] }, events);
  assert.ok(p.taste['strand:space.black_holes.event_horizons'] > 0.2);
  assert.ok(p.taste['strand:sport.rules_and_why.offside'] < 0);
  // The strands looked at this week, and every card met, for the day to steer round.
  assert.ok(read.recentStrands.has('space.black_holes.event_horizons'));
  assert.ok(read.met.has(shown.id));
  // Under five timed cards, the median means nothing yet.
  const few = readTrace(new Map([[DAY, events.slice(4)]]), bank, NOW);
  assert.equal(few.medianMs, 0);
});

test('a card opened by choice is a word for it, and one tap told twice is one', () => {
  const [a, b, c] = bank.live;
  const points = (events: Event[]) => readTrace(new Map([[DAY, events]]), bank, NOW).points;
  // Opened from a shelf: the reader's own choice among many.
  assert.equal(points([{ t: NOW - 9000, e: 'open', c: a.id }]).get(a.id), 1);
  // From the ranking a build says it both ways, moments apart; an older one only the second.
  assert.equal(points([{ t: NOW - 9000, e: 'xo', c: b.id }, { t: NOW - 8990, e: 'open', c: b.id }]).get(b.id), 1);
  assert.equal(points([{ t: NOW - 9000, e: 'xo', c: b.id }]).get(b.id), 1);
  // Come back to later, it is said again.
  assert.equal(points([{ t: NOW - 900_000, e: 'open', c: c.id }, { t: NOW - 9000, e: 'open', c: c.id }]).get(c.id), 2);
});

test('a strand looked at this week comes round less; every other day one read explores a strand never met', () => {
  // On Astute+, where the reader's own are five and three of them reads:
  // a free day's two own are both questions, drawn from a pool the level
  // has already narrowed, and the lean shows in the reads.
  const p = profileOf({ topicWeights: { space: 1 }, pickedTopics: ['space', 'thinking'] }, [], true);
  const first = dealDay(bank, p, DAY, 'r');
  const strand = bank.byId.get(first.own[0])?.strand as string;
  const viewed = profileOf({ topicWeights: { space: 1 }, pickedTopics: ['space', 'thinking'] }, [{ t: NOW - 1000, e: 'view', c: first.own[0] }], true);
  assert.ok(viewed.recentStrands.has(strand));
  assert.ok(viewed.metStrands.has(strand));
  let withView = 0, without = 0;
  for (let i = 0; i < 200; i++) {
    const date = shiftDate(DAY, i);
    withView += dealDay(bank, viewed, date, 'r').own.filter((id) => bank.byId.get(id)?.strand === strand).length;
    without += dealDay(bank, p, date, 'r').own.filter((id) => bank.byId.get(id)?.strand === strand).length;
  }
  assert.ok(withView < without, `${withView} < ${without}`);
  // The explorer: seeded, about half the days, and never a strand the reader has met.
  const days = Array.from({ length: 60 }, (_, i) => shiftDate(DAY, i));
  const exploring = days.filter((d) => explorerDay('r', d)).length;
  assert.ok(exploring > 60 * EXPLORER_SHARE * 0.5 && exploring < 60 * EXPLORER_SHARE * 1.5, `${exploring}`);
  assert.deepEqual(days.map((d) => explorerDay('r', d)), days.map((d) => explorerDay('r', d)));
  const metAll = profileOf({ topicWeights: { space: 1 }, pickedTopics: ['space', 'thinking'], seenIds: bank.live.filter((c) => c.topic === 'space').slice(0, 40).map((c) => c.id) });
  for (const d of days) {
    const dealt = dealDay(bank, metAll, d, 'r');
    if (!explorerDay('r', d)) { assert.equal(dealt.explorer, null); continue; }
    if (!dealt.explorer) continue;
    const card = bank.byId.get(dealt.explorer)!;
    assert.ok(!asks(card));
    assert.ok(!metAll.metStrands.has(card.strand as string), card.id);
    assert.ok(dealt.own.includes(card.id));
  }
  // The explorer is one of the reader's own reads. A free day's own are two
  // questions and an Astute+ day is all the reader's own, so in a day it
  // comes the morning after a week kept, when the third of their own is a
  // read, and its three at random do the exploring the rest of the time.
  // Given reads to fill, it always finds a strand never met.
  const found = days
    .map((d) => dealOwn(bank, metAll, { space: 1 }, { seed: `r:${d}`, explore: true, count: OWN_REWARDED, asking: 2, exclude: new Set(metAll.seen), strandsDealt: new Set() }))
    .filter((o) => o.explorer);
  assert.ok(found.length > days.length / 2, `${found.length}`);
  for (const o of found) {
    const card = o.explorer!;
    assert.ok(!asks(card));
    assert.ok(!metAll.metStrands.has(card.strand as string), card.id);
    assert.ok(o.cards.includes(card));
  }
});

test('the level is measured once there is something to measure', () => {
  const ids = bank.live.filter((c) => c.topic === 'history' && graded(c)).slice(0, 8).map((c) => c.id);
  const p = profileOf({ topicWeights: even(), judgements: ids.map((id, i) => ({ c: 80, k: i < 7, p: id, d: DAY })) });
  assert.equal(p.levels.history, 2);
  const q = profileOf({ topicWeights: even(), judgements: ids.map((id) => ({ c: 80, k: false, p: id, d: DAY })) });
  assert.equal(q.levels.history, 0);
  assert.equal(profileOf({ topicWeights: even() }).levels.history, 1);
});

// ── The day ──────────────────────────────────────────────────────────────

test('a free reader\'s first day is like every free day: two of their own and three at random', () => {
  const p = profileOf({ topicWeights: { space: 1, science: 0.5 }, pickedTopics: ['space', 'science', 'thinking'] });
  const d = dealDay(bank, p, DAY, 'reader-1');
  assert.equal(d.cards.length, PILLS_PER_DAY);
  assert.equal(new Set(d.cards.map((c) => c.id)).size, PILLS_PER_DAY);
  assert.equal(OWN_FREE, 2);
  assert.equal(d.own.length, OWN_FREE);
  assert.equal(d.ownCount, OWN_FREE);
  assert.equal('welcome' in d, false, 'no welcome is dealt any more');
  const chance = d.cards.filter((c) => !d.own.includes(c.id));
  assert.equal(chance.length, 3);
  for (const c of chance) {
    assert.equal(asks(c), false, `${c.id} at random tells`);
    assert.ok(['space', 'science'].includes(c.topic), `${c.id} is on the mix`);
  }
  assert.equal(d.cards.filter(asks).length, 2);
  assert.equal(asks(d.cards[0]), false, 'opens on a read');
  for (const id of d.own) {
    const c = bank.byId.get(id) as typeof bank.live[0];
    assert.ok(['space', 'science', 'thinking'].includes(c.topic), `${id} is on the mix`);
  }
  // The same again: deterministic in the reader and the date.
  assert.deepEqual(dealDay(bank, p, DAY, 'reader-1').cards.map((c) => c.id), d.cards.map((c) => c.id));
  assert.notDeepEqual(dealDay(bank, p, DAY, 'reader-2').own, d.own);
});

test('a Thinking card that only tells is not dealt at random while the mix has cards to read', () => {
  // Thinking is on every deck for its cards that ask; with no mix set, every subject is even.
  const p = profileOf({ topicWeights: {}, pickedTopics: ['space', 'thinking'] });
  for (let i = 0; i < 20; i++) {
    const day = shiftDate(DAY, i);
    const d = dealDay(bank, p, day, 'reader-1');
    for (const c of d.cards.filter((x) => !d.own.includes(x.id))) {
      assert.ok(c.topic !== 'thinking' || asks(c), `${c.id} on ${day}: a Thinking card that only tells, at random`);
    }
  }
});

test('weeks in, still two of their own, and three at random from the mix as it was set', () => {
  // Twenty days read, the last of them yesterday.
  const done = Array.from({ length: 20 }, (_, i) => shiftDate(DAY, i - 20));
  const snapshot = { topicWeights: { space: 1, science: 0.5 }, pickedTopics: ['space', 'science', 'thinking'], completedDates: done, seenIds: ['space-2'] };
  const p = profileOf(snapshot);
  assert.equal(dayNumberOf(p, DAY), 20);
  const d = dealDay(bank, p, DAY, 'reader-1');
  assert.equal(d.own.length, OWN_FREE);
  // The reader's own hold the questions; the three at random tell.
  assert.ok(d.own.every((id) => asks(bank.byId.get(id) as typeof bank.live[0])));
  const chance = d.cards.filter((c) => !d.own.includes(c.id));
  assert.equal(chance.length, 3);
  for (const c of chance) {
    assert.equal(asks(c), false, c.id);
    assert.ok(['space', 'science'].includes(c.topic), `${c.id} is on the mix`);
    assert.notEqual(c.id, 'space-2', 'never one already read');
  }
  // Nothing is the calendar's, and nothing is everybody's: another reader is dealt other cards.
  assert.ok(!d.cards.some((c) => c.id === questionOfEdition(bank, editionOf(DAY))?.id));
  const other = dealDay(bank, profileOf(snapshot), DAY, 'reader-2');
  assert.notDeepEqual(other.cards.filter((c) => !other.own.includes(c.id)).map((c) => c.id), chance.map((c) => c.id));
  // The same again: deterministic in the reader and the date.
  assert.deepEqual(dealDay(bank, profileOf(snapshot), DAY, 'reader-1').cards.map((c) => c.id), d.cards.map((c) => c.id));
});

test('a week kept is rewarded, the first week too; Astute+ has five own and a review', () => {
  const done = Array.from({ length: 14 }, (_, i) => shiftDate('2026-09-19', i));
  const kept = profileOf({ topicWeights: even(), completedDates: done, streak: 14, lastCompletionDate: '2026-10-02' });
  assert.equal(dealDay(bank, kept, DAY, 'r').own.length, OWN_REWARDED);
  assert.equal(OWN_REWARDED, 3);
  // The first week kept counts the same: there is no welcome in front of it.
  const week = Array.from({ length: 7 }, (_, i) => shiftDate('2026-09-26', i));
  const first = profileOf({ topicWeights: even(), completedDates: week, streak: 7, lastCompletionDate: '2026-10-02' });
  assert.equal(dealDay(bank, first, DAY, 'r').own.length, OWN_REWARDED);
  const due = bank.live.find((c) => c.topic === 'thinking' && graded(c)) as typeof bank.live[0];
  const plus = profileOf({ topicWeights: even(), completedDates: done, answers: { [due.id]: { r: '1', c: 60, s: 0, d: '2026-10-01' } } }, [], true);
  const d = dealDay(bank, plus, DAY, 'r');
  assert.equal(d.own.length, 5);
  assert.deepEqual(d.cards.map((c) => c.id).sort(), [...d.own].sort(), 'nothing at random');
  assert.equal(d.reviews.length, 1);
  const review = bank.byId.get(d.reviews[0]) as typeof bank.live[0];
  assert.equal(review.principle, due.principle, 'a fresh card of the same principle');
});

test('what was seen is never dealt again; the taste leans the draw', () => {
  const p = profileOf({ topicWeights: { space: 1 }, pickedTopics: ['space', 'thinking'] });
  const first = dealDay(bank, p, DAY, 'r');
  const seen = profileOf({ topicWeights: { space: 1 }, pickedTopics: ['space', 'thinking'], seenIds: first.own });
  const second = dealDay(bank, seen, DAY, 'r');
  for (const id of second.own) assert.ok(!first.own.includes(id));
  // A reader who loves black holes gets them first.
  const holes = Object.fromEntries(['strand:space.black_holes.event_horizons', 'strand:space.black_holes.hawking_radiation', 'strand:space.black_holes.supermassive_ones', 'genre:space.black_holes'].map((k) => [k, 0.6]));
  // Over four readers and thirty days each: a lean shows in what readers get
  // over weeks, and over one's a handful of cards either way is the luck of
  // the draw, the more so as the best cards of any genre come first.
  const plain = profileOf({ topicWeights: { space: 1 }, pickedTopics: ['space', 'thinking'] });
  const lover = { ...plain, taste: holes };
  const held = (ids: string[]) => ids.filter((id) => bank.byId.get(id)?.genre === 'space.black_holes').length;
  let withHoles = 0, without = 0;
  for (let i = 0; i < 120; i++) {
    const date = shiftDate(DAY, i % 30);
    const reader = `r${Math.floor(i / 30)}`;
    withHoles += held(dealDay(bank, lover, date, reader).own);
    without += held(dealDay(bank, plain, date, reader).own);
  }
  assert.ok(withHoles > without, `${withHoles} > ${without}`);
});

test('a day has a shape: never two debates, the debate last', () => {
  const debate = bank.live.filter((c) => c.kind === 'debate').slice(0, 2);
  const out = arrangeDay([...debate, ...bank.live.filter((c) => !asks(c)).slice(0, 3)]);
  assert.equal(out[out.length - 1].kind, 'debate');
  for (let i = 0; i < 40; i++) {
    const d = dealDay(bank, profileOf({ topicWeights: even() }, [], true), shiftDate(DAY, i), 'r');
    assert.ok(d.cards.filter((c) => c.kind === 'debate').length <= 1);
    assert.ok(d.cards.filter((c) => graded(c)).length >= 1);
  }
});

// ── Sunday ───────────────────────────────────────────────────────────────

const SUNDAY_MIX: Snapshot = { topicWeights: { space: 1, science: 0.5 }, pickedTopics: ['space', 'science', 'thinking'] };

test('on the reader\'s Sunday one card at random becomes one of their own', () => {
  assert.equal(isSunday('2026-10-04'), true);
  assert.equal(isSunday('2026-10-03'), false);
  assert.equal(isSunday('2026-10-05'), false);
  assert.equal(OWN_SUNDAY, 1);
  assert.equal(ownCardsFor(false, 0, true), OWN_FREE + 1);
  assert.equal(ownCardsFor(false, 7, true), OWN_REWARDED + 1);
  assert.equal(ownCardsFor(false, 0, false), OWN_FREE);
  // Astute+ is all the reader's own every day: a Sunday has nothing to add.
  assert.equal(ownCardsFor(true, 0, true), PILLS_PER_DAY);
  assert.equal(ownCardsFor(true, 0), PILLS_PER_DAY);

  const saturday = dealDay(bank, profileOf(SUNDAY_MIX), '2026-10-03', 'reader-1');
  const sunday = dealDay(bank, profileOf(SUNDAY_MIX), '2026-10-04', 'reader-1');
  const monday = dealDay(bank, profileOf(SUNDAY_MIX), '2026-10-05', 'reader-1');
  assert.equal(saturday.own.length, OWN_FREE);
  assert.equal(sunday.own.length, OWN_FREE + OWN_SUNDAY);
  assert.equal(sunday.ownCount, OWN_FREE + OWN_SUNDAY);
  assert.equal(monday.own.length, OWN_FREE);
  // Still five, two of them asking: the one more of their own is in place
  // of one at random, not on top of the five.
  assert.equal(sunday.cards.length, PILLS_PER_DAY);
  assert.equal(sunday.cards.filter(asks).length, 2);
  assert.equal(sunday.cards.filter((c) => !sunday.own.includes(c.id)).length, PILLS_PER_DAY - OWN_FREE - OWN_SUNDAY);
  // The same again: deterministic in the reader and the date.
  assert.deepEqual(dealDay(bank, profileOf(SUNDAY_MIX), '2026-10-04', 'reader-1').cards.map((c) => c.id), sunday.cards.map((c) => c.id));

  // A week kept up to Saturday: the Sunday after has the week's one more and Sunday's.
  const week = Array.from({ length: 7 }, (_, i) => shiftDate('2026-09-27', i));
  const kept = profileOf({ ...SUNDAY_MIX, completedDates: week, streak: 7, lastCompletionDate: '2026-10-03' });
  assert.equal(dealDay(bank, kept, '2026-10-04', 'r').own.length, OWN_REWARDED + OWN_SUNDAY);
  // Astute+: five of the reader's own on a Sunday, as on every day.
  const plus = dealDay(bank, profileOf(SUNDAY_MIX, [], true), '2026-10-04', 'r');
  assert.equal(plus.own.length, PILLS_PER_DAY);
  assert.equal(plus.ownCount, PILLS_PER_DAY);
});

test('Sunday is the reader\'s own: their clock decides it at the edge of the day', () => {
  const ownAt = (nowMs: number, tz: number) => {
    const p = buildProfile(SUNDAY_MIX, new Map(), { tz }, bank, nowMs);
    const date = localDate(nowMs, tz);
    return { date, own: dealDay(bank, p, date, 'r').own.length };
  };
  // Saturday at 22:30 UTC: already Sunday in Rome, still Saturday in London's
  // UTC and in New York.
  const lateSaturday = Date.UTC(2026, 9, 3, 22, 30);
  assert.deepEqual(ownAt(lateSaturday, 120), { date: '2026-10-04', own: OWN_FREE + 1 });
  assert.deepEqual(ownAt(lateSaturday, 0), { date: '2026-10-03', own: OWN_FREE });
  assert.deepEqual(ownAt(lateSaturday, -240), { date: '2026-10-03', own: OWN_FREE });
  // Sunday afternoon in UTC is Monday in Tokyo; Monday at dawn in UTC is
  // still Sunday evening in Los Angeles.
  assert.deepEqual(ownAt(Date.UTC(2026, 9, 4, 15, 30), 540), { date: '2026-10-05', own: OWN_FREE });
  assert.deepEqual(ownAt(Date.UTC(2026, 9, 5, 5, 0), -420), { date: '2026-10-04', own: OWN_FREE + 1 });
  // A minute either side of the reader's midnight, at both ends of their Sunday.
  assert.deepEqual(ownAt(Date.UTC(2026, 9, 3, 21, 59), 120), { date: '2026-10-03', own: OWN_FREE });
  assert.deepEqual(ownAt(Date.UTC(2026, 9, 3, 22, 0), 120), { date: '2026-10-04', own: OWN_FREE + 1 });
  assert.deepEqual(ownAt(Date.UTC(2026, 9, 4, 21, 59), 120), { date: '2026-10-04', own: OWN_FREE + 1 });
  assert.deepEqual(ownAt(Date.UTC(2026, 9, 4, 22, 0), 120), { date: '2026-10-05', own: OWN_FREE });
  // The evening before, the nightly pass deals the reader's Sunday as a Sunday.
  const saturdayEvening = Date.UTC(2026, 9, 3, 16, 0);
  const [, tomorrow] = datesToPrepare({ tz: 120 }, saturdayEvening);
  assert.equal(tomorrow, '2026-10-04');
  const p = buildProfile(SUNDAY_MIX, new Map(), { tz: 120 }, bank, saturdayEvening);
  assert.equal(dealDay(bank, p, tomorrow, 'r').own.length, OWN_FREE + 1);
});

// ── Explore ──────────────────────────────────────────────────────────────

/** [n] cards of [topic] (any subject when none), each held by [readers]. */
function held(n: number, readers: number, topic?: string, skip = 0): Map<string, number> {
  const cards = bank.live.filter((c) => !topic || c.topic === topic).slice(skip, skip + n);
  return new Map(cards.map((c) => [c.id, readers] as [string, number]));
}

test('Explore for everybody: real readers only, the closed days only, a card whole on every shelf', () => {
  const closed = new Map([['science-cleaning-1', 500], ...held(6, 4, 'history')]);
  const tallies: Tallies = new Map([[shiftDate(DAY, -2), closed], [DAY, new Map([['space-2', 999]])]]);
  const totals = new Map([['thinking-4', 4000], ...held(6, 9, 'art')]);
  const doc = buildGlobalExplore(bank, tallies, totals, DAY, NOW);
  assert.equal(doc.readersOnly, true);
  assert.equal(doc.topWeek[0].id, 'science-cleaning-1');
  assert.equal(doc.topWeek[0].readers, 500, 'the count is the readers\' and nothing else');
  assert.deepEqual(doc.topWeek.map((r) => r.id).sort(), [...closed.keys()].sort(), 'no card nobody held');
  assert.ok(!doc.topWeek.some((r) => r.id === 'space-2'), 'today is still open');
  assert.ok(doc.topWeek.every((r) => typeof r.card.question === 'string'));
  assert.equal(doc.loved[0].id, 'thinking-4');
  assert.equal(doc.loved.length, 7);
  assert.equal(doc.today.length, 24);
  assert.ok(doc.today.every((c) => typeof c.question === 'string'));
  assert.equal(doc.bySubject.history.week.length, 6);
  assert.equal(topList(bank, tallies, DAY, 7, 3).length, 3);
});

test('no readers, no list: nothing is made up to fill one, and the rest of Explore is there', () => {
  const doc = buildGlobalExplore(bank, new Map(), new Map(), DAY, NOW);
  assert.deepEqual(doc.topWeek, []);
  assert.deepEqual(doc.topMonth, []);
  assert.deepEqual(doc.loved, []);
  for (const lists of Object.values(doc.bySubject)) assert.deepEqual(lists, { week: [], month: [], loved: [] });
  assert.equal(doc.today.length, 24);
  assert.equal(doc.asking.length, 40);
  // Still the shape every phone reads: an old one finds the same keys, and a list that is empty.
  assert.deepEqual(Object.keys(doc).sort(), ['asking', 'at', 'bySubject', 'day', 'loved', 'readersOnly', 'today', 'topMonth', 'topWeek', 'version']);
});

test('a list is shown from five cards held by three readers each, and a card fewer readers held is not on it', () => {
  assert.equal(LIST_READERS, 3);
  assert.equal(LIST_CARDS, 5);
  const week = (counts: Map<string, number>) => buildGlobalExplore(bank, new Map([[shiftDate(DAY, -2), counts]]), new Map(), DAY, NOW).topWeek;
  // Four is not a list yet; nor are five cards one or two readers each.
  assert.deepEqual(week(held(4, 3)), []);
  assert.deepEqual(week(held(9, 2)), []);
  // Five is, and cards held by fewer than three stay off it.
  const five = held(5, 3);
  const two = held(4, 2, undefined, 5);
  const got = week(new Map([...five, ...two]));
  assert.deepEqual(got.map((r) => r.id).sort(), [...five.keys()].sort());
  assert.ok(got.every((r) => r.readers >= LIST_READERS));
  // Readers add up over the week's closed days: one each on three days is three readers.
  const ids = [...held(5, 1).keys()];
  const spread: Tallies = new Map([2, 3, 4].map((d) => [shiftDate(DAY, -d), new Map(ids.map((id) => [id, 1] as [string, number]))]));
  assert.equal(buildGlobalExplore(bank, spread, new Map(), DAY, NOW).topWeek.length, 5);
  // The same rule, out of the server's hands.
  assert.deepEqual(worthShowing([{ id: 'a', readers: 9 }, { id: 'b', readers: 2 }]), []);
});

test('the month can carry a list before the week does; loved is held to the same numbers', () => {
  const tallies: Tallies = new Map([[shiftDate(DAY, -12), held(5, 3)]]);
  const doc = buildGlobalExplore(bank, tallies, new Map([...held(4, 50, 'art')]), DAY, NOW);
  assert.deepEqual(doc.topWeek, []);
  assert.equal(doc.topMonth.length, 5);
  assert.deepEqual(doc.loved, [], 'four cards, however loved, are not a list');
  assert.equal(allTime(bank, held(4, 50, 'art')).length, 4, 'the ranking itself is all there');
});

test('a subject\'s list is held to the numbers on its own', () => {
  const tallies: Tallies = new Map([[shiftDate(DAY, -2), new Map([...held(5, 3, 'science'), ...held(2, 40, 'space')])]]);
  const doc = buildGlobalExplore(bank, tallies, new Map(), DAY, NOW);
  assert.equal(doc.bySubject.science.week.length, 5);
  assert.deepEqual(doc.bySubject.space.week, [], 'two cards of Space, however held, are no Top in Space');
  assert.equal(doc.topWeek.length, 7, 'and both on the list for everybody');
});

test('the lists hold only cards dealt to everybody: never one idea of a book', () => {
  const idea = bank.cards.find((c) => c.book && !c.disabled) as Card;
  assert.ok(idea, 'the bank has books');
  const tallies: Tallies = new Map([[shiftDate(DAY, -2), new Map([[idea.id, 900], ...held(5, 3)])]]);
  const doc = buildGlobalExplore(bank, tallies, new Map([[idea.id, 900], ...held(5, 3)]), DAY, NOW);
  assert.ok(!doc.topWeek.some((r) => r.id === idea.id));
  assert.ok(!doc.loved.some((r) => r.id === idea.id));
  assert.equal(doc.topWeek.length, 5);
});

test('Explore for one reader: their subject, and what the profile puts first, unread', () => {
  const p = profileOf({ topicWeights: { ...even(0.4), food: 1 }, seenIds: ['food-salt-1'] });
  const doc = buildPersonalExplore(bank, p, DAY, NOW);
  assert.equal(doc.because, 'food');
  assert.ok(doc.mine.every((c) => c.topic === 'food' && c.id !== 'food-salt-1'));
  assert.equal(doc.forYou.length, 8);
  // Good cards while there are any: a shelf with a reader's name on it is not the place for one nobody has judged.
  assert.ok(doc.forYou.every((c) => markOf(c) > 0));
  const strands = doc.forYou.map((c) => c.strand).filter(Boolean);
  assert.equal(new Set(strands).size, strands.length, 'one per strand');
  assert.ok(Object.values(doc.forYou.reduce((m, c) => ({ ...m, [c.topic]: (m[c.topic] ?? 0) + 1 }), {} as Record<string, number>)).every((n) => n <= 2));
});

test('the search is the phone\'s', () => {
  const hits = search(bank, 'Black Hole');
  assert.ok(hits.length > 0 && hits.length <= 30);
  assert.ok(hits.every((c) => `${c.question} ${c.answer} ${c.topic} ${c.move} ${(c.keywords ?? []).join(' ')}`.toLowerCase().includes('black hole')));
  assert.deepEqual(search(bank, '   '), []);
});

// ── When ─────────────────────────────────────────────────────────────────

test('the reader\'s day is the reader\'s clock\'s', () => {
  const rome = 120, tokyo = 540;
  const late = Date.UTC(2026, 9, 3, 22, 30);
  assert.equal(localDate(late, rome), '2026-10-04');
  assert.equal(localHour(late, rome), 0);
  assert.equal(localDate(late, -300), '2026-10-03');
  assert.deepEqual(datesToPrepare({ tz: tokyo }, Date.UTC(2026, 9, 3, 9, 0)), ['2026-10-03', '2026-10-04']);
  assert.deepEqual(datesToPrepare({ tz: rome }, Date.UTC(2026, 9, 3, 9, 0)), ['2026-10-03']);
  assert.equal(askableDate('2026-10-04', rome, Date.UTC(2026, 9, 3, 9, 0)), true);
  assert.equal(askableDate('2026-10-09', rome, Date.UTC(2026, 9, 3, 9, 0)), false);
});

// ── News goes stale ──────────────────────────────────────────────────────

test('a news card is dealt up to its expiry day and never after', () => {
  const news = (expires: string) => ({ type: 'news', expires });
  const card = { ...bank.live[0], scene: news('2026-10-03') };
  assert.equal(expiredOn(card, '2026-10-02'), false);
  assert.equal(expiredOn(card, '2026-10-03'), false, 'the expiry day is still dealt');
  assert.equal(expiredOn(card, '2026-10-04'), true);
  assert.equal(expiredOn({ ...bank.live[0], scene: { type: 'why', expires: '2000-01-01' } }, DAY), false, 'only news expires');
  assert.equal(expiredOn(bank.live[0], DAY), false);

  // Every space card turned into news that went stale yesterday: a reader
  // who keeps only space is dealt none of it today, and all of it yesterday.
  const stale = new Bank({
    version: 1,
    cards: bank.cards.map((c) => (c.topic === 'space' ? { ...c, scene: news(shiftDate(DAY, -1)) } : c)),
    editions: {},
    commons: {},
  });
  const p = profileOf({ topicWeights: { space: 1 }, pickedTopics: ['space'] });
  for (const plus of [false, true]) {
    const reader = plus ? profileOf({ topicWeights: { space: 1 }, pickedTopics: ['space'] }, [], true) : p;
    const today = dealDay(stale, reader, DAY, 'r');
    assert.equal(today.cards.length, PILLS_PER_DAY, 'the day is still full');
    assert.ok(today.cards.every((c) => c.topic !== 'space'), 'nothing past its expiry');
    const yesterday = dealDay(stale, reader, shiftDate(DAY, -1), 'r');
    assert.ok(yesterday.cards.some((c) => c.topic === 'space'), 'on its last day it is still dealt');
  }
  assert.ok(stale.liveOn(DAY).every((c) => c.topic !== 'space'));
  assert.equal(stale.liveOn(shiftDate(DAY, -1)).length, stale.live.length);
});

test('a free card is dealt like any card, its page marks it, and it is never the question of the day', () => {
  const page = bank.byId.get('maths-mercator-russia');
  assert.ok(page && page.kind === 'page' && page.web?.page?.startsWith('pages/maths-mercator-russia.html?v='), 'the card names its page, which travels alone');
  assert.equal(page.web?.html, undefined, 'the page is not inside the card');
  assert.ok(graded(page) && bank.live.includes(page), 'marked by its page, and dealt');
  assert.equal(graded({ ...page, web: { ...page.web, graded: false } }), false, 'a page that marks nothing');
  // A native kind with a web face keeps its own way of being marked.
  const face = bank.byId.get('philosophy-zeno-4');
  assert.ok(face && face.kind === 'pickOne' && face.web?.page && graded(face));
  // Past the calendar, a Thinking page is passed over for the question of the day.
  const thinking = { ...page, id: 'thinking-page-x', topic: 'thinking' };
  const shelf = new Bank({ version: 1, cards: [thinking, ...bank.cards.filter((c) => c.topic === 'thinking')], editions: {}, commons: {} });
  for (let e = 1; e <= 60; e++) assert.notEqual(questionOfEdition(shelf, e)?.kind, 'page', `edition ${e}`);
});

// ── Drawn cards: the app at its best, first ─────────────────────────────

test('a picked card weighs more inside its subject, and the subject no more than it did', () => {
  const live = bank.live.filter((c) => c.topic === 'science' || c.topic === 'music');
  const page = live.find((c) => c.topic === 'science' && drawn(c)) as typeof live[0];
  const words = live.find((c) => c.topic === 'science' && !drawn(c)) as typeof live[0];
  // One of each kind there is to weigh, whatever the bank holds today: a good
  // drawing, the best words, and a drawing nobody picked.
  const cards = [...live, { ...page, id: 'x-good', pick: 1 }, { ...words, id: 'x-best', pick: 2 }, { ...page, id: 'x-dull', pick: 0 }] as typeof live;
  const pickOf = (c: typeof live[0]) => c.pick ?? 0;
  for (const day of [0, SHOWCASE_DAYS - 1, SHOWCASE_DAYS, undefined]) {
    const early = (day ?? SHOWCASE_DAYS) < SHOWCASE_DAYS;
    const w = cardWeights(cards, day);
    for (const topic of ['science', 'music']) {
      const own = cards.filter((c) => c.topic === topic);
      const total = own.reduce((sum, c) => sum + w(c), 0);
      assert.ok(Math.abs(total - own.length) < 1e-6, `${topic} on day ${day}: weighs ${total}, as its ${own.length} cards did`);
    }
    const science = cards.filter((c) => c.topic === 'science');
    const plain = science.find((c) => pickOf(c) === 0 && !drawn(c)) as typeof cards[0];
    for (const [pick, base] of [[2, BEST_WEIGHT], [1, GOOD_WEIGHT]] as const) {
      const d = science.find((c) => pickOf(c) === pick && drawn(c)) as typeof cards[0];
      assert.ok(Math.abs(w(d) / w(plain) - base * (early ? SHOWCASE_DRAWN : DRAWN_WEIGHT)) < 1e-6, `day ${day}: pick ${pick}`);
    }
    const words = science.find((c) => pickOf(c) === 2 && !drawn(c)) as typeof cards[0];
    assert.ok(Math.abs(w(words) / w(plain) - BEST_WEIGHT * (early ? SHOWCASE_WORDS : 1)) < 1e-6);
    const dull = science.find((c) => pickOf(c) === 0 && drawn(c)) as typeof cards[0];
    assert.equal(w(dull), w(plain), 'a drawing weighs nothing by itself');
  }
});

test('the first week leans to the drawn cards, and every day opens on a drawing when it holds one', () => {
  const snapshot = { topicWeights: { science: 1, space: 0.8, history: 0.6 }, pickedTopics: ['science', 'space', 'history', 'thinking'] };
  // Enough readers for the average to say something: with thirty, a few cards retired from the bank could turn it round.
  const readers = 200;
  const drawnIn = (done: number) => {
    let total = 0;
    for (let r = 0; r < readers; r++) {
      const completed = Array.from({ length: done }, (_, i) => shiftDate(DAY, i - done));
      const d = dealDay(bank, profileOf({ ...snapshot, completedDates: completed }), DAY, `reader-${r}`);
      assert.equal(d.day, done);
      total += d.cards.filter(drawn).length;
      const reads = d.cards.filter((c) => !asks(c));
      if (reads.some(drawn)) assert.ok(drawn(d.cards[0]), `reader-${r} after ${done} days opens on a drawing: ${d.cards.map((c) => c.id).join(', ')}`);
    }
    return total / readers;
  };
  const first = drawnIn(0);
  const later = drawnIn(SHOWCASE_DAYS);
  // Two of five at least, on four subjects: the drawn cards are the few the owner kept, and grow again with the new ones.
  assert.ok(first >= 2, `the first morning holds ${first} drawn cards on average`);
  assert.ok(later >= 1 && later < first, `a week in, ${later} a day: fewer, still more than words alone would leave`);
  // The mix is the reader's: a subject with no drawings is dealt as often in the first week as after it.
  const mixed = { topicWeights: { science: 1, music: 1 }, pickedTopics: ['science', 'music', 'thinking'] };
  const musicIn = (done: number) => {
    let n = 0;
    for (let r = 0; r < readers; r++) {
      const completed = Array.from({ length: done }, (_, i) => shiftDate(DAY, i - done));
      n += dealDay(bank, profileOf({ ...mixed, completedDates: completed }), DAY, `reader-${r}`).cards.filter((c) => c.topic === 'music').length;
    }
    return n;
  };
  const early = musicIn(0), past = musicIn(SHOWCASE_DAYS);
  assert.ok(Math.abs(early - past) <= readers * 0.3, `music cards: ${early} in the first week against ${past} after, of ${readers * 5}`);
});

test("the hour reads a reader only for what it has to do: the days not yet dealt, and a shelf a day old", () => {
  const rome = 60;
  const morning = Date.UTC(2026, 9, 3, 9, 0);
  const evening = Date.UTC(2026, 9, 3, 17, 30);
  // Today dealt and the shelf fresh: nothing, and so nothing is read.
  assert.deepEqual(hourFor({ tz: rome }, morning, new Set(['2026-10-03']), morning - 3_600_000), { dates: [], shelf: false });
  // From the late afternoon, tomorrow too.
  assert.deepEqual(hourFor({ tz: rome }, evening, new Set(['2026-10-03']), evening - 3_600_000), { dates: ['2026-10-04'], shelf: false });
  // A reader never dealt: today, and the shelf they never had.
  assert.deepEqual(hourFor({ tz: rome }, morning, new Set(), undefined), { dates: ['2026-10-03'], shelf: true });
  // A shelf made more than a day's run ago is made again.
  assert.equal(hourFor({ tz: rome }, morning, new Set(['2026-10-03']), morning - SHELF_EVERY_MS - 1).shelf, true);
  assert.equal(hourFor({ tz: rome }, morning, new Set(['2026-10-03']), morning - SHELF_EVERY_MS).shelf, false);
  // The dates are always the ones the day asks for.
  for (const nowMs of [morning, evening]) {
    assert.deepEqual(hourFor({ tz: rome }, nowMs, new Set(), 0).dates, datesToPrepare({ tz: rome }, nowMs));
  }
});

test('a day is arranged with its drawn read first, then the easy before the hard', () => {
  const reads = bank.live.filter((c) => !asks(c));
  const plain = reads.find((c) => !drawn(c) && c.difficulty === 'easy') as typeof reads[0];
  const drawing = reads.find(drawn) as typeof reads[0];
  const question = bank.live.find((c) => asks(c) && c.kind !== 'debate') as typeof reads[0];
  const day = arrangeDay([plain, question, drawing]);
  assert.equal(day[0].id, drawing.id, 'opens on the drawing');
  assert.equal(day[2].id, plain.id);
});

test('the day written down says which card was the explorer', () => {
  const p = profileOf({ topicWeights: even() }, [], true);
  let found = false;
  for (let i = 0; i < 40 && !found; i++) {
    const date = shiftDate(DAY, i);
    const deal = dealDay(bank, p, date, 'r');
    const doc = dayDocument(deal, bank, p, NOW);
    assert.equal(doc.explorer, deal.explorer);
    if (deal.explorer) {
      found = true;
      assert.ok((doc.own as string[]).includes(deal.explorer));
    }
  }
  assert.ok(found, 'no explorer in forty days');
});

test('a reader who stopped coming is pruned twice: after the trace, and after the last day dealt', () => {
  const D = 86_400_000;
  const windows = lapsedWindows(NOW);
  assert.equal(windows.length, 2);
  const lapsedFor = (days: number) => windows.some((w) => NOW - days * D >= w.from && NOW - days * D < w.to);
  // Still here, or the trace not yet all past: left to nightly.
  assert.ok(!lapsedFor(ACTIVE_DAYS - 1));
  assert.ok(!lapsedFor(KEEP_TRACE_DAYS));
  // Every trace day older than the policy's three weeks by the first.
  assert.ok(lapsedFor(KEEP_TRACE_DAYS + 1.5));
  const [trace, days] = windows;
  assert.ok(NOW - trace.to >= (KEEP_TRACE_DAYS + 1) * D);
  // The last day dealt, up to a fortnight and a day after the reader was
  // seen, past the month pruneReader keeps by the second.
  assert.ok((NOW - days.to) / D - (ACTIVE_DAYS + 1) > 31);
  // Each window two days wide, so one missed night is caught the next.
  for (const w of windows) assert.equal(w.to - w.from, LAPSED_WINDOW_DAYS * D);
});

test('a like is learned at once, on what the card is about before how it is told', async () => {
  const { learnTaste } = await import('./taste.js');
  const moon = bank.live.find((c) => c.genre === 'space.black_holes' && c.hook && c.era)!;
  const one = learnTaste(new Map([[moon.id, 2]]), bank, 12);
  assert.ok(one['genre:space.black_holes'] > 0.8 && one['genre:space.black_holes'] < 3, `${one['genre:space.black_holes']}`);
  assert.ok(one['genre:space.black_holes'] > one[`hook:${moon.hook}`] && one[`hook:${moon.hook}`] > one[`era:${moon.era}`]);
  const back = learnTaste(new Map([[moon.id, -2]]), bank, 12);
  assert.ok(Math.abs(back['topic:space'] + one['topic:space']) < 1e-9);
  assert.deepEqual(learnTaste(new Map([[moon.id, 0]]), bank, 12), {});
  assert.deepEqual(learnTaste(new Map([[moon.id, 2]]), bank, 0), {});
  // A reader who likes everything leans less to each than one who likes one thing among many met.
  const many = bank.live.filter((_, i) => i % 40 === 0).slice(0, 60);
  const all = learnTaste(new Map(many.map((c) => [c.id, 2])), bank, 12);
  const picky = learnTaste(new Map(many.map((c) => [c.id, c.topic === many[0].topic ? 2 : 0])), bank, 12);
  assert.ok(picky[`topic:${many[0].topic}`] > 2 * Math.abs(all[`topic:${many[0].topic}`]));
});

test('the sums are the phone\'s, to the last digits', async () => {
  // The same reader as in test/score_test.dart.
  const { learnTaste } = await import('./taste.js');
  const t = learnTaste(PARITY, bank, 12);
  for (const [k, v] of Object.entries(PARITY_TASTE)) assert.ok(Math.abs((t[k] ?? 0) - v) < 1e-6, `${k}: ${t[k]}`);
});

test('a card is worth one until readers have met it, then more or less by how they left it', async () => {
  const { qualityOf, QUALITY_SWING } = await import('./scorecard.js');
  assert.equal(qualityOf({ exposures: 0, kept: 0, thrown: 0 }), 1);
  const loved = qualityOf({ exposures: 600, kept: 80, thrown: 2 });
  const thrown = qualityOf({ exposures: 600, kept: 2, thrown: 80 });
  assert.ok(loved > 1.3 && loved <= 1 + QUALITY_SWING);
  assert.ok(thrown < 0.7 && thrown >= 1 - QUALITY_SWING);
  // Few readers: barely believed.
  assert.ok(Math.abs(qualityOf({ exposures: 3, kept: 3, thrown: 0 }) - 1) < 0.05);
});

// ── Good cards first, day by day ─────────────────────────────────────────

/** A reader who loves three subjects and kept every other one on at half, dealt [days] days: what each held. */
function weeks(days: number, plus = false, id = 'r1', loves = ['space', 'history', 'psychology'], from: Partial<Snapshot> = {}) {
  const snapshot: Snapshot = {
    topicWeights: Object.fromEntries(Object.keys(even()).map((k) => [k, loves.includes(k) ? 1 : 0.5])),
    lovedTopics: loves, lovesSeeded: true, seenIds: [], completedDates: [], streak: 0, ...from,
  };
  return Array.from({ length: days }, (_, i) => {
    const date = shiftDate(DAY, i);
    const deal = dealDay(bank, profileOf(snapshot, [], plus), date, id);
    snapshot.seenIds = [...(snapshot.seenIds ?? []), ...deal.cards.map((c) => c.id)];
    snapshot.completedDates = [...(snapshot.completedDates ?? []), date];
    snapshot.lastCompletionDate = date;
    snapshot.streak = i + 1;
    return deal;
  });
}

test('a card nobody has judged is not dealt while a good one is unread; past the first week one loved card a day', () => {
  for (const plus of [false, true]) {
    const month = weeks(28, plus);
    for (const [i, d] of month.entries()) {
      assert.deepEqual(d.cards.filter((c) => markOf(c) <= 0 && !d.reviews.includes(c.id)).map((c) => c.id), [], `day ${i + 1}, ${plus ? 'Astute+' : 'free'}`);
      assert.ok(d.cards.filter(asks).length === 2 && d.cards.length === PILLS_PER_DAY);
      assert.ok(d.cards.some((c) => ['space', 'history', 'psychology'].includes(c.topic)), `day ${i + 1} holds a subject they love`);
    }
    // The first week spends the loved ones; after it there is one every morning.
    const loved = month.map((d) => d.cards.filter((c) => c.pick === 2).length);
    assert.ok(loved.slice(0, 7).reduce((a, b) => a + b) > 7, `${loved}`);
    for (const n of loved.slice(7)) assert.ok(n >= 1 && n <= 2, `${loved}`);
  }
});

test('the switch puts the old draw back: marks that only weigh', () => {
  setRules({ ...RULES, goodFirst: false });
  try {
    assert.ok(weeks(20).some((d) => d.cards.some((c) => markOf(c) <= 0)));
    assert.equal(recipeOf(profileOf({ completedDates: Array.from({ length: 20 }, (_, i) => shiftDate(DAY, i - 20)) }), DAY, 'r').loved, null);
  } finally {
    setRules(RULES);
  }
});

test('the last good cards of a mix thin out: never all of them, then none', () => {
  assert.deepEqual(goodToday({ asks: 264, reads: 162 }, 2, 3), { asks: 2, reads: 3 });
  assert.deepEqual(goodToday({ asks: 12, reads: 15 }, 2, 3), { asks: 2, reads: 2 });
  assert.deepEqual(goodToday({ asks: 3, reads: 4 }, 2, 3), { asks: 1, reads: 1 });
  // Three subjects and nothing else: good ones run out, a few at a time.
  const narrow = weeks(24, false, 'r1', ['art', 'life', 'maths'], { topicWeights: { art: 1, life: 1, maths: 1 }, pickedTopics: ['art', 'life', 'maths', 'thinking'] });
  const good = narrow.map((d) => d.cards.filter((c) => markOf(c) > 0).length);
  assert.ok(good.slice(0, 2).every((n) => n >= 4), `${good}`);
  const last = good.lastIndexOf(Math.max(...good.slice(-6)));
  assert.ok(last >= 14, `still some two weeks in: ${good}`);
  for (const d of narrow) for (const c of d.cards) assert.ok(['art', 'life', 'maths', 'thinking'].includes(c.topic), `${c.id}: a subject they turned off`);
  const stock = stockOf(bank, profileOf({ topicWeights: { art: 1 }, pickedTopics: ['art', 'thinking'] }), DAY, new Set());
  const mine = bank.live.filter((c) => (c.pick ?? 0) > 0 && (c.topic === 'art' || (c.topic === 'thinking' && asks(c))));
  assert.ok(stock.good.asks + stock.good.reads <= mine.length && stock.good.asks + stock.good.reads > mine.length * 0.7);
});

test('a reader coming back, or whose day went badly, has an easier day', () => {
  const done = Array.from({ length: 20 }, (_, i) => shiftDate(DAY, i - 26));
  const away: Snapshot = { topicWeights: even(), completedDates: done, lovedTopics: ['space'] };
  assert.equal(comingBack({ completedDates: done }, DAY), true, 'seven days away');
  assert.equal(comingBack({ completedDates: [shiftDate(DAY, -3)] }, DAY), false, 'two days missed is life');
  assert.equal(comingBack({ completedDates: [shiftDate(DAY, -4)] }, DAY), true);
  assert.equal(comingBack({ completedDates: [] }, DAY), false, 'a first day is not a return');
  const recipe = recipeOf(profileOf(away), DAY, 'r');
  assert.deepEqual([recipe.gentle, recipe.loved, recipe.trial, recipe.explore], [true, RULES.loved + 1, false, false]);
  let hard = 0, usual = 0, loved = 0;
  const steady: Snapshot = { ...away, completedDates: Array.from({ length: 20 }, (_, i) => shiftDate(DAY, i - 20)) };
  for (let i = 0; i < 40; i++) {
    const back = dealDay(bank, profileOf(away), DAY, `r${i}`), same = dealDay(bank, profileOf(steady), DAY, `r${i}`);
    hard += back.cards.filter((c) => asks(c) && c.difficulty === 'hard').length;
    usual += same.cards.filter((c) => asks(c) && c.difficulty === 'hard').length;
    loved += back.cards.filter((c) => c.pick === 2).length;
  }
  assert.ok(hard < usual / 2, `${hard} against ${usual}`);
  assert.equal(loved, 80, 'two they are sure to like');
  // A bad day: nothing right, or two thrown down and not taken back.
  const ask = bank.live.filter((c) => graded(c)).slice(0, 3), read = bank.live.filter((c) => !asks(c)).slice(0, 2);
  const at = (e: string, c: string, more: Partial<Event> = {}): Event => ({ t: NOW - 86_400_000 + 1000, e, c, ...more });
  assert.equal(profileOf({}, [at('ans', ask[0].id, { ok: false }), at('ans', ask[1].id, { ok: false })]).rough, true);
  assert.equal(profileOf({}, [at('ans', ask[0].id, { ok: false }), at('ans', ask[1].id, { ok: true })]).rough, false);
  assert.equal(profileOf({}, [at('ans', ask[0].id, { ok: false })]).rough, false, 'one wrong answer is one wrong answer');
  assert.equal(profileOf({}, [at('skip', read[0].id), at('skip', read[1].id)]).rough, true);
  assert.equal(profileOf({}, [at('skip', read[0].id), at('skip', read[1].id), { ...at('unskip', read[1].id), t: NOW - 86_000_000 }]).rough, false);
  assert.equal(recipeOf(profileOf(steady, [at('skip', read[0].id), at('skip', read[1].id)]), DAY, 'r').gentle, true);
});

test('a day steers round itself: not one card told twice, nor the same as yesterday\'s', () => {
  const [a, b] = bank.live.filter((c) => c.genre === 'space.the_moon');
  assert.equal(besides(a, b), besides(b, a));
  assert.ok(besides(a, b) <= 0.35, 'of one genre');
  const alike = (days: ReturnType<typeof weeks>) => days.reduce((n, d) => n + d.cards.reduce((m, c, i) => m + d.cards.slice(i + 1).reduce((k, e) => k - Math.log(besides(c, e)), 0), 0), 0);
  // Enough readers for the sum to say something: with three, a few cards more in the bank could turn it round.
  const readers = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'];
  const varied = readers.reduce((n, id) => n + alike(weeks(14, true, id)), 0);
  setRules({ ...RULES, variety: 0 });
  let plain = 0;
  try {
    plain = readers.reduce((n, id) => n + alike(weeks(14, true, id)), 0);
  } finally {
    setRules(RULES);
  }
  assert.ok(varied < plain * 0.85, `${varied} against ${plain}`);
});

test('Thinking asks: its questions are dealt with the reader\'s own, and never crowd the rest out', () => {
  const month = ['a', 'b', 'c', 'd'].flatMap((id) => weeks(14, false, id));
  const thinking = month.flatMap((d) => d.cards).filter((c) => c.topic === 'thinking');
  assert.ok(thinking.length > 3 && thinking.length < month.length / 3, `${thinking.length} in ${month.length} days`);
  assert.ok(thinking.every(asks));
});

test('readers move the marks: what they keep is dealt as good, what they throw down is not dealt', () => {
  const snapshot: Snapshot = { topicWeights: { space: 1 }, pickedTopics: ['space', 'thinking'], completedDates: Array.from({ length: 20 }, (_, i) => shiftDate(DAY, i - 20)) };
  const loved = bank.live.find((c) => c.topic === 'space' && c.pick === 2)!;
  const unknown = bank.live.filter((c) => c.topic === 'space' && !c.pick && !asks(c));
  assert.equal(markOf(loved), 2);
  assert.equal(markOf(unknown[0]), 0);
  // Every good read of space thrown down, and three nobody had judged kept.
  const good = bank.live.filter((c) => c.topic === 'space' && (c.pick ?? 0) > 0 && !asks(c));
  const kept = unknown.slice(0, 3).map((c) => c.id);
  setCrowd({ ...NO_CROWD, kept: new Set(kept), thrown: new Set(good.map((c) => c.id)) });
  try {
    assert.equal(markOf(loved), good.includes(loved) ? -1 : 2);
    assert.equal(markOf(unknown[0]), 1);
    for (let i = 0; i < 12; i++) {
      const d = dealDay(bank, profileOf(snapshot), DAY, `r${i}`);
      assert.ok(!d.cards.some((c) => good.includes(c)), 'nothing readers throw down');
      assert.ok(d.cards.some((c) => kept.includes(c.id)), 'what they keep');
    }
  } finally {
    setCrowd(NO_CROWD);
  }
});

test('a question is pitched by how readers answer it, once they have', () => {
  const card = bank.live.find((c) => graded(c) && c.difficulty === 'medium')!;
  const before = [0, 1, 2].map((l) => fit(card, l));
  setCrowd({ ...NO_CROWD, right: new Map([[card.id, 0.95]]) });
  try {
    // Nearly everybody gets it: for who is starting, and hardly for who is solid.
    assert.ok(fit(card, 0) / before[0] > fit(card, 1) / before[1]);
    assert.ok(fit(card, 2) < before[2] * 0.2, 'a question everybody gets is no question');
    setCrowd({ ...NO_CROWD, right: new Map([[card.id, 0.5]]) });
    assert.equal(fit(card, 2), before[2], 'as often as a solid reader should');
  } finally {
    setCrowd(NO_CROWD);
  }
  const hard = bank.live.find((c) => graded(c) && c.difficulty === 'hard')!;
  assert.ok(fit(hard, 2, true) < fit(card, 2, true), 'a gentle day has no hard question while there is another');
});

test('some days hold a card nobody has judged, for readers to judge: not at first, not on a bad day, and it is written down', () => {
  const trial = bank.live.filter((c) => !asks(c) && !c.pick && c.topic !== 'thinking').filter((_, i) => i % 40 === 0).map((c) => c.id);
  setCrowd({ ...NO_CROWD, trial: new Set(trial) });
  try {
    for (const plus of [false, true]) {
      const days = weeks(TRIAL_FROM_DAY + 20, plus, 'r5');
      const with1 = days.map((d) => d.trial);
      assert.ok(with1.slice(0, TRIAL_FROM_DAY).every((id) => id === null), 'not in the first two weeks');
      const later = with1.slice(TRIAL_FROM_DAY).filter(Boolean) as string[];
      assert.ok(later.length >= 2 && later.length <= 10, `${later.length}`);
      for (const id of later) assert.ok(trial.includes(id));
      for (const [i, d] of days.entries()) if (d.trial) assert.equal(d.cards.filter((c) => markOf(c) <= 0).length, 1, `day ${i + 1}: that one alone`);
    }
  } finally {
    setCrowd(NO_CROWD);
  }
});
