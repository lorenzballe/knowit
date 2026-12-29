// What readers teach the dealer, all of them together.
//
// A reader's own taste says what they like (taste.ts); this says what works,
// whoever is reading. The scorecard counts what readers do with every card
// (scorecard.ts), and once a day this reads those counts for the dealer:
//
// - the marks: a card nobody had judged that enough readers keep is dealt as
//   a good one, and a card enough of them throw down is dealt no more while
//   there is another;
// - how often each question is really answered right, in place of the guess
//   its label was;
// - what works: which openings, moods and strands readers keep, across every
//   card, so a card nobody has met yet starts from how cards like it do;
// - the cards on trial: a few of the many nobody has judged, met by a few
//   readers each day until their numbers say whether they are good;
// - how the dealer is doing: what readers kept and threw down of the cards
//   chosen for them, beside the ones dealt at random. A dealer that does not
//   beat chance is a dealer to mend, and nothing else would tell.
//
// Counts only, and nothing about who. With few readers every one of these is
// empty and the day is dealt by the reader and the bank's own marks alone.
// The thinking is here without a database; the reading is at the bottom.

import type { Firestore } from 'firebase-admin/firestore';
import { Bank, Card, asks, graded, traitsOf } from './bank.js';
import { type CrowdMarks, NO_CROWD, drawn } from './deal.js';
import type { Event } from './profile.js';
import { keyed } from './rng.js';
import { type Assessment, MIN_ANSWERS, MIN_EXPOSURES, type PublicCard, QUALITY_SWING, qualityOf } from './scorecard.js';
import { MOST_LEARNED, explain } from './taste.js';

// ── The marks ────────────────────────────────────────────────────────────

/** The cards readers keep and the ones they throw down: a card they do both with stays as it was judged. */
export function crowdKept(a: Pick<Assessment, 'flags'>): { kept: string[]; thrown: string[] } {
  const kept: string[] = [], thrown: string[] = [];
  for (const [id, flags] of Object.entries(a.flags)) {
    const up = flags.includes('kept'), down = flags.includes('thrown');
    if (up && !down) kept.push(id);
    if (down && !up) thrown.push(id);
  }
  return { kept: kept.sort(), thrown: thrown.sort() };
}

/** How often each question that marks an answer is answered right, from [MIN_ANSWERS] readers. */
export function crowdRight(bank: Bank, cards: Record<string, PublicCard>): Record<string, number> {
  const out: Record<string, number> = {};
  for (const [id, c] of Object.entries(cards).sort(([a], [b]) => (a < b ? -1 : 1))) {
    const card = bank.byId.get(id);
    if (!card || !graded(card) || c.answers < MIN_ANSWERS) continue;
    out[id] = Math.round((Math.min(c.right, c.answers) / c.answers) * 100) / 100;
  }
  return out;
}

// ── What works ───────────────────────────────────────────────────────────

/** Under this many cards met by [MIN_EXPOSURES] readers each, what works is not known. */
export const WORKS_CARDS = 40;
/** The readers a rate is held back by: a card three of five keep is not one kept by 60%. */
const HELD_BACK = 20;

/**
 * What works, trait by trait, whatever its subject: the natural logarithm of
 * how many times more than usual a card with it is kept, less how many times
 * more it is thrown down. All the traits are explained together, as a
 * reader's taste is, so a good card does not credit each of its nine traits
 * with the whole of it.
 */
export function whatWorks(bank: Bank, cards: Record<string, PublicCard>): Record<string, number> {
  const met = Object.entries(cards)
    .map(([id, c]) => ({ card: bank.byId.get(id), c }))
    .filter((m): m is { card: Card; c: PublicCard } => !!m.card && m.c.exposures >= MIN_EXPOSURES)
    .sort((a, b) => b.c.exposures - a.c.exposures || (a.card.id < b.card.id ? -1 : 1))
    .slice(0, MOST_LEARNED);
  if (met.length < WORKS_CARDS) return {};
  const sum = (of: (c: PublicCard) => number) => met.reduce((n, m) => n + of(m.c), 0);
  const shown = sum((c) => c.exposures);
  const kept = Math.max(0.01, sum((c) => c.kept) / shown), thrown = Math.max(0.01, sum((c) => c.thrown) / shown);
  const lift = (n: number, of: number, usual: number) => Math.log((n + HELD_BACK * usual) / (of + HELD_BACK) / usual);
  const learned = explain(
    met.map((m) => m.card),
    met.map(({ c }) => Math.max(-2, Math.min(2, lift(c.kept, c.exposures, kept) - lift(c.thrown, c.exposures, thrown)))),
    met.map(({ c }) => 0.2 + HELD_BACK / c.exposures),
  );
  return Object.fromEntries(Object.entries(learned)
    .filter(([t, v]) => !t.startsWith('topic:') && Math.abs(v) >= 0.01)
    .map(([t, v]) => [t, Math.round(v * 1000) / 1000]));
}

/** How a card nobody has met may be expected to do: a weight on its draw, never further from 1 than readers themselves can move it. */
export function promise(card: Card, works: Record<string, number>): number {
  let lean = 0;
  for (const t of traitsOf(card)) lean += works[t] ?? 0;
  return Math.max(1 - QUALITY_SWING, Math.min(1 + QUALITY_SWING, Math.exp(lean)));
}

// ── On trial ─────────────────────────────────────────────────────────────

/** How many cards are on trial at a time, at most: few, so each is soon met by enough readers to say. */
export const TRIAL_CARDS = 40;
/** The days a trial is given to end in. */
export const TRIAL_DAYS = 14;
/** And how many of one subject. */
export const TRIAL_A_SUBJECT = 2;

/**
 * How many cards [readers] a day can judge in [TRIAL_DAYS]: one day of theirs
 * in [every] has one, and a card takes [MIN_EXPOSURES] of them. With few
 * readers there are few cards on trial, or none: a card nobody has judged,
 * dealt where its numbers would never come to say anything, is only a worse
 * card.
 */
export function trialsFor(readers: number, every: number): number {
  if (!(readers > 0) || !(every > 0)) return 0;
  return Math.min(TRIAL_CARDS, Math.floor(((readers / every) * TRIAL_DAYS) / MIN_EXPOSURES));
}

/**
 * The cards on trial: live reads nobody has judged and fewer than
 * [MIN_EXPOSURES] readers have met. The ones already on their way first, so
 * a trial ends before another begins; then the most promising, a drawn one
 * before one of words alone; two of a subject at most, so every mix has one.
 */
export function trialCards(bank: Bank, cards: Record<string, PublicCard>, judged: ReadonlySet<string>, works: Record<string, number>, count = TRIAL_CARDS): string[] {
  const met = (c: Card) => cards[c.id]?.exposures ?? 0;
  const from = bank.live
    .filter((c) => !asks(c) && !c.pick && !c.expires && !c.book && !judged.has(c.id) && met(c) < MIN_EXPOSURES)
    .map((c) => ({ c, met: met(c), promise: promise(c, works) * (drawn(c) ? 1.2 : 1), k: keyed(`trial:${c.id}`) }))
    .sort((a, b) => b.met - a.met || b.promise - a.promise || a.k - b.k);
  const out: string[] = [];
  const by = new Map<string, number>();
  for (const { c } of from) {
    if (out.length >= count) break;
    const n = by.get(c.topic) ?? 0;
    if (n >= TRIAL_A_SUBJECT) continue;
    by.set(c.topic, n + 1);
    out.push(c.id);
  }
  return out.sort();
}

// ── How the dealer is doing ──────────────────────────────────────────────

/** A day as the server dealt it, as far as this asks (dayDocument, serve.ts). */
export interface DealtDay {
  cards?: unknown;
  own?: unknown;
  reviews?: unknown;
  explorer?: unknown;
  trial?: unknown;
  local?: unknown;
}

/** Of the cards dealt one way: how many came up, were kept (liked, saved, shared, told) and were thrown down. */
export type Fared = [shown: number, kept: number, thrown: number];

/**
 * How one reader's five fared, by how each came to be dealt and by its mark:
 * `own:read` beside `random:read` is the reader's taste against chance, like
 * for like, and `loved`, `good` and `other` are the marks against what
 * readers do.
 */
export function faredOf(day: DealtDay, events: Event[], bank: Bank): Record<string, Fared> {
  const ids = (v: unknown): Set<string> => new Set(Array.isArray(v) ? v.filter((x): x is string => typeof x === 'string') : []);
  const own = ids(day.own), reviews = ids(day.reviews);
  const did = new Map<string, Set<string>>();
  for (const e of events) if (typeof e.c === 'string') did.set(e.c, (did.get(e.c) ?? new Set()).add(e.e));
  const out: Record<string, Fared> = {};
  const add = (key: string, kept: boolean, thrown: boolean) => {
    const f = (out[key] ??= [0, 0, 0]);
    f[0]++;
    if (kept) f[1]++;
    if (thrown) f[2]++;
  };
  for (const c of Array.isArray(day.cards) ? day.cards : []) {
    const id = (c as { id?: unknown } | null)?.id;
    const card = typeof id === 'string' ? bank.byId.get(id) : undefined;
    const g = card && did.get(card.id);
    if (!card || !g || !(g.has('view') || g.has('next') || g.has('open') || g.has('read'))) continue;
    const kept = (g.has('like') && !g.has('unlike')) || (g.has('save') && !g.has('unsave')) || g.has('share') || g.has('said');
    const thrown = g.has('skip') && !g.has('unskip');
    const way = card.id === day.explorer ? 'explorer' : card.id === day.trial ? 'trial' : card.id === day.local ? 'local' : reviews.has(card.id) ? 'review' : `${own.has(card.id) ? 'own' : 'random'}:${asks(card) ? 'ask' : 'read'}`;
    add(way, kept, thrown);
    add(card.pick === 2 ? 'loved' : card.pick === 1 ? 'good' : 'other', kept, thrown);
  }
  return out;
}

/** [from] added into [into], way by way. */
export function addFared(into: Record<string, Fared>, from: Record<string, unknown> | undefined): Record<string, Fared> {
  for (const [key, f] of Object.entries(from ?? {})) {
    if (!Array.isArray(f)) continue;
    const to = (into[key] ??= [0, 0, 0]);
    for (let i = 0; i < 3; i++) to[i] += typeof f[i] === 'number' ? (f[i] as number) : 0;
  }
  return into;
}

// ── Against Firestore ────────────────────────────────────────────────────

/** What the nightly run writes at quality/crowd, and the dealer reads. */
export interface CrowdDoc {
  kept: string[];
  thrown: string[];
  trial: string[];
  right: Record<string, number>;
  works: Record<string, number>;
}

/** The whole of it, from a night's assessment, with [trials] cards on trial at most (trialsFor). */
export function crowdDocOf(bank: Bank, a: Assessment, trials = TRIAL_CARDS): CrowdDoc {
  const { kept, thrown } = crowdKept(a);
  const works = whatWorks(bank, a.cards);
  return { kept, thrown, works, right: crowdRight(bank, a.cards), trial: trialCards(bank, a.cards, new Set([...kept, ...thrown]), works, trials) };
}

/** What the dealer takes of it: the marks, and what every card weighs for how readers left it or cards like it. */
export interface Crowd {
  marks: CrowdMarks;
  quality: ReadonlyMap<string, number>;
}

export function crowdFrom(bank: Bank, doc: Partial<CrowdDoc>, cards: Record<string, PublicCard>): Crowd {
  const list = (v: unknown): Set<string> => new Set(Array.isArray(v) ? v.filter((x): x is string => typeof x === 'string') : []);
  const numbers = (v: unknown): [string, number][] => Object.entries(v && typeof v === 'object' ? v : {}).filter((e): e is [string, number] => typeof e[1] === 'number' && Number.isFinite(e[1]));
  const works = Object.fromEntries(numbers(doc.works));
  const known = Object.keys(works).length > 0;
  const quality = new Map<string, number>();
  for (const card of bank.live) {
    const c = cards[card.id];
    const expected = known ? promise(card, works) : 1;
    if (c && typeof c === 'object') quality.set(card.id, qualityOf(c, expected));
    else if (expected !== 1) quality.set(card.id, expected);
  }
  return { marks: { kept: list(doc.kept), thrown: list(doc.thrown), trial: list(doc.trial), right: new Map(numbers(doc.right)) }, quality };
}

let held: Crowd = { marks: NO_CROWD, quality: new Map() };
let heldFor: Bank | null = null;
let heldAt = 0;
const FRESH_MS = 60 * 60 * 1000;

/** What readers say of [bank], read at most every hour. Never throws: the last read stands. */
export async function currentCrowd(db: Firestore, bank: Bank, nowMs = Date.now()): Promise<Crowd> {
  if (heldFor === bank && nowMs - heldAt < FRESH_MS) return held;
  heldFor = bank;
  heldAt = nowMs;
  try {
    const quality = db.collection('quality');
    const [[latest], crowd] = await Promise.all([db.getAll(quality.doc('latest'), { fieldMask: ['cards'] }), quality.doc('crowd').get()]);
    held = crowdFrom(bank, (crowd.data() ?? {}) as Partial<CrowdDoc>, (latest.get('cards') ?? {}) as Record<string, PublicCard>);
  } catch {
    // What was read last stands.
  }
  return held;
}
