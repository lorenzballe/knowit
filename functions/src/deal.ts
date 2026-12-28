// The day, dealt on the server.
//
// The same day the phone deals for itself (lib/data/daily.dart and
// lib/data/pills_repository.dart), card for card in its rules — five cards,
// two that ask, one debate at most, a fresh strand before a second card of
// one, the hardest early, a debate to close, and on the
// free plan the reader's own beside cards dealt at random from the mix, one
// more of their own on their Sunday, and at most one card about where they
// live — but dealt from a profile the phone never had: what held the reader
// and what they threw on, read off the trace. Where the phone's draw and
// this one differ, this one is the reader's. Nothing in a day is
// everybody's: the calendar's question and cards are kept, the same on both
// sides, but no day deals them.

import { Bank, Card, GRADED, asks, graded, isDebate, isSunday, editionOf, expiredOn, genreOf, strandsOf, traitsOf } from './bank.js';
import { Place, PlaceFit, cardPlaceFromJson, fitRank, placeFit } from './place.js';
import { Profile, dayNumberOf, reviewsDue, streakOn, weightsOn } from './profile.js';
import { rng, seedOf, shuffle } from './rng.js';

export const PILLS_PER_DAY = 5;
export const ASK_SHARE = 0.4;
export const OWN_FREE = 2;
export const OWN_REWARDED = 3;
/** How many more of the five are the reader's own on their Sunday: one, taken from the cards at random. */
export const OWN_SUNDAY = 1;
export const COMMON_SPARES = 8;

export const asksInADay = (count: number): number => Math.round(count * ASK_SHARE);

/**
 * How many of the five are the reader's own (lib/data/daily.dart): all on
 * Astute+; on the free plan two, three the morning after a week kept, and
 * on the reader's Sunday one more than that day would have had, so one card
 * at random becomes one chosen for them. Astute+ has nothing more to give
 * on a Sunday: its five are all the reader's own every day.
 */
export function ownCardsFor(plus: boolean, streak: number, sunday = false): number {
  if (plus) return PILLS_PER_DAY;
  const base = streak > 0 && streak % 7 === 0 ? OWN_REWARDED : OWN_FREE;
  return Math.min(PILLS_PER_DAY, base + (sunday ? OWN_SUNDAY : 0));
}

// ── The calendar ─────────────────────────────────────────────────────────

/** The question of the day: the calendar's, or chained past its end. No day deals it. */
export function questionOfEdition(bank: Bank, edition: number): Card | null {
  const frozen = bank.editions.get(edition);
  const card = frozen ? bank.byId.get(frozen) : undefined;
  if (card && graded(card) && !card.disabled) return card;
  // A free card's page asks in its own way: never the question of the day, as the calendar has it.
  const pool = bank.live.filter((c) => c.topic === 'thinking' && GRADED.has(c.kind));
  if (pool.length === 0) return null;
  // Past the calendar: a Thinking question clear of the ones the calendar
  // ended on, seeded by the edition so every server agrees with itself.
  const window = Math.floor(pool.length * 0.75);
  const recent = new Set<string>();
  for (let e = edition - window; e < edition; e++) {
    const id = bank.editions.get(e);
    if (id) recent.add(id);
  }
  const fresh = shuffle(pool.filter((c) => !recent.has(c.id)), rng(edition * 7919 + 104729));
  return fresh[0] ?? shuffle([...pool], rng(edition * 7919 + 104729))[0];
}

/** The edition's cards: the calendar's, or chained past its end. No day deals them. */
export function commonOfEdition(bank: Bank, edition: number): Card[] {
  const frozen = bank.commons.get(edition);
  if (frozen) {
    const cards = frozen.map((id) => bank.byId.get(id)).filter((c): c is Card => !!c && !asks(c) && !c.disabled);
    if (cards.length > 0) return cards;
  }
  const pool = bank.live.filter((c) => !asks(c));
  if (pool.length === 0) return [];
  const window = Math.floor((pool.length * 0.75) / COMMON_SPARES);
  const recent = new Set<string>();
  for (let e = edition - window; e < edition; e++) {
    for (const id of bank.commons.get(e) ?? []) recent.add(id);
  }
  const next = rng(edition * 6007 + 91);
  const fresh = shuffle(pool.filter((c) => !recent.has(c.id)), next);
  const stale = shuffle(pool.filter((c) => recent.has(c.id)), next);
  const picked: Card[] = [];
  const topics = new Set<string>();
  for (const c of [...fresh, ...stale]) {
    if (picked.length >= COMMON_SPARES) break;
    if (topics.has(c.topic)) continue;
    topics.add(c.topic);
    picked.push(c);
  }
  return picked;
}

// ── The reader's own ─────────────────────────────────────────────────────

/** The most, and one over the least, a taste moves one card against another. */
export const MOST_LEAN = 500;

/** How much the reader's taste favours a card: e to the sum of their liking for its traits (taste.ts). */
export function leanOf(card: Card, taste: Record<string, number>): number {
  let lean = 0;
  for (const t of traitsOf(card)) lean += taste[t] ?? 0;
  return Math.max(1 / MOST_LEAN, Math.min(MOST_LEAN, Math.exp(lean)));
}

/** How well a card suits the reader's level on its subject, pitched a notch above. */
export function fit(card: Card, level: number | undefined): number {
  const l = level ?? 1;
  if (!asks(card)) return l === 0 ? 1.5 : l === 1 ? 1.0 : 0.7;
  const hard = card.difficulty === 'hard';
  if (l === 0) return hard ? 0.5 : 1.0;
  if (l === 1) return hard ? 1.5 : 1.3;
  return hard ? 3.0 : 1.2;
}

/** A strand looked at within the week is dealt at this much of its weight: met again later, not tomorrow. */
export const RECENT_STRAND_WEIGHT = 0.5;

/**
 * How well each card does with the readers who met it (scorecard.ts,
 * qualityOf): a weight on the draw, 1 for a card nobody has met yet. It is
 * about the card and nothing about the reader, so the cards dealt at random
 * take it too: at random among the cards that work.
 */
let quality: ReadonlyMap<string, number> = new Map();
export function setQuality(by: ReadonlyMap<string, number>): void {
  quality = by;
}
const worth = (c: Card): number => quality.get(c.id) ?? 1;

/**
 * What one of the bank's best cards (`pick` 2) weighs against any other of
 * its subject, every day, and a good one (`pick` 1), as the phone's knobs `deal.best`
 * and `deal.good` have them (lib/data/pills_repository.dart).
 */
export const BEST_WEIGHT = 12;
export const GOOD_WEIGHT = 6;
/** How many times more a picked card with a drawing weighs past the first week than one of words alone (`deal.drawn`). */
export const DRAWN_WEIGHT = 3;

let marks = { best: BEST_WEIGHT, good: GOOD_WEIGHT, drawn: DRAWN_WEIGHT };
/** The three as the remote document has them (`deal.serverBest`, `deal.serverGood`, `deal.serverDrawn`, knobs.ts). */
export function setMarkWeights(to: { best: number; good: number; drawn: number }): void {
  marks = to;
}

/** The reader's first days, counted by the days finished before them: the first impression. */
export const SHOWCASE_DAYS = 7;

/**
 * How many times more a picked card weighs in the reader's first
 * [SHOWCASE_DAYS]: one of words alone, and one with a drawing.
 */
export const SHOWCASE_WORDS = 2;
export const SHOWCASE_DRAWN = 6;

/** Whether a card's face is a page: a drawing, a game, a slider — not words alone. */
export const drawn = (c: Card): boolean => !!c.web && !!(c.web.page || c.web.html);

/**
 * What each of [cards] weighs for how good it is (`pick`), on the reader's
 * [day] (0 for their first), in a race among those cards: the best and the
 * good many times any other of its subject, more in the first week, the
 * drawn ones most — with the subject's cards together weighing what they
 * did, so the good ones come first inside a subject and the mix stays the
 * reader's. A drawing nobody picked weighs nothing by itself.
 */
export function cardWeights(cards: Card[], day: number | undefined): (c: Card) => number {
  const early = (day ?? SHOWCASE_DAYS) < SHOWCASE_DAYS;
  const raw = (c: Card): number => {
    const pick = c.pick ?? 0;
    if (pick <= 0) return 1;
    const w = pick >= 2 ? marks.best : marks.good;
    return early ? w * (drawn(c) ? SHOWCASE_DRAWN : SHOWCASE_WORDS) : w * (drawn(c) ? marks.drawn : 1);
  };
  const sums = new Map<string, { n: number; w: number }>();
  for (const c of cards) {
    const s = sums.get(c.topic) ?? { n: 0, w: 0 };
    s.n++;
    s.w += raw(c);
    sums.set(c.topic, s);
  }
  return (c: Card) => {
    const s = sums.get(c.topic);
    return s && s.w > 0 ? (raw(c) * s.n) / s.w : raw(c);
  };
}

/**
 * How often one of an Astute+ day's reads is an explorer: a card from a
 * strand the reader has never met, dealt on level and on how good it is,
 * a dislike still counting against it and a liking not for it. About every
 * other day. A taste that only ever confirms itself narrows to nothing. On
 * the free plan the three cards at random do the exploring, and the two
 * chosen for the reader are chosen.
 */
export const EXPLORER_SHARE = 0.5;

export interface OwnOptions {
  seed: string;
  count: number;
  asking: number;
  exclude: Set<string>;
  strandsDealt: Set<string>;
  /** Whether one read may be an explorer today. */
  explore?: boolean;
  /** The day dealt, `yyyy-mm-dd`: a card past its expiry is left out. */
  date?: string;
  /** Debates the day already holds: a day has one at most, and the card about the reader's place may be it. */
  debates?: number;
  /** Which of the reader's days this is, 0 for the first: a drawn card weighs most in the first week. */
  day?: number;
}

/** Whether [date] is an explorer's day for the reader: the same coin on every server. */
export function explorerDay(uid: string, date: string): boolean {
  return rng(seedOf(`explore:${uid}:${date}`))() < EXPLORER_SHARE;
}

/**
 * The reader's own cards for a day: [count] of them, [asking] that ask,
 * from the pool as the profile orders it. The same tiers as the phone's
 * dealer — unread before read, on the mix before off it, ready before
 * waiting for a card it builds on — and inside a tier the exponential race
 * over subject weight, level fit and taste.
 */
export function ownCards(bank: Bank, profile: Profile, weights: Record<string, number>, o: OwnOptions): Card[] {
  return dealOwn(bank, profile, weights, o).cards;
}

/** The reader's own cards, with the explorer named apart so the day can record it. */
export function dealOwn(bank: Bank, profile: Profile, weights: Record<string, number>, o: OwnOptions): { cards: Card[]; explorer: Card | null } {
  const next = rng(seedOf(o.seed));
  const pool = shuffle(o.date ? bank.liveOn(o.date) : [...bank.live], next);
  const wanted = new Set(profile.topics);
  const onTopic = (c: Card) => wanted.size === 0 || wanted.has(c.topic);
  const strandOn = (s: string) => !profile.strandsOff.has(s) && !profile.genresOff.has(genreOf(s));
  // A subject the reader picked but gave no weight is drawn only once the weighted ones run
  // out: the cards at random follow the mix as it was set.
  const even0 = Object.keys(profile.mix).length === 0;
  const weighted = (c: Card) => even0 || (profile.mix[c.topic] ?? 0) > 0;
  const onMix = (c: Card) => onTopic(c) && weighted(c) && (strandsOf(c).length === 0 || strandsOf(c).some(strandOn));
  const ready = (c: Card) => (c.builds_on ?? []).every((id) => o.exclude.has(id));
  const tierOf = (c: Card): number => {
    const read = o.exclude.has(c.id) ? 4 : 0;
    if (onMix(c)) return read + (ready(c) ? 0 : 1);
    if (onTopic(c)) return read + 2;
    return read + 3;
  };
  const tiers: Card[][] = Array.from({ length: 8 }, () => []);
  for (const c of pool) tiers[tierOf(c)].push(c);

  const ordered = tiers.map((tier) => {
    const drawing = cardWeights(tier, o.day);
    const keyedCards = tier.map((c) => {
      const recent = c.strand && profile.recentStrands.has(c.strand) ? RECENT_STRAND_WEIGHT : 1;
      const w = (weights[c.topic] ?? (Object.keys(weights).length === 0 ? 1 : 0)) * fit(c, profile.levels[c.topic]) * leanOf(c, profile.taste) * recent * drawing(c) * worth(c);
      const weight = w <= 0 ? 1e-6 : w;
      const u = Math.max(1e-12, Math.min(1, next()));
      return { key: -Math.log(u) / weight, c };
    });
    keyedCards.sort((a, b) => a.key - b.key);
    return keyedCards.map((k) => k.c);
  });

  let debates = o.debates ?? 0;
  const strands = new Set(o.strandsDealt);
  const picked: Card[] = [];
  const take = (n: number, wants: (c: Card) => boolean): Card[] => {
    const got: Card[] = [];
    const admit = (c: Card): boolean => {
      if (isDebate(c)) {
        if (debates >= 1) return false;
        debates++;
      }
      got.push(c);
      picked.push(c);
      if (c.strand) strands.add(c.strand);
      return true;
    };
    for (const tier of ordered) {
      const held: Card[] = [];
      for (const c of tier) {
        if (got.length >= n) break;
        if (!wants(c) || picked.includes(c)) continue;
        if (c.strand && strands.has(c.strand)) { held.push(c); continue; }
        admit(c);
      }
      for (const c of held) {
        if (got.length >= n) break;
        admit(c);
      }
      if (got.length >= n) break;
    }
    return got;
  };
  // The first question the day asks is one the page marks, when there is one: a page
  // that asks and marks nothing is a question, but a day of them only would grade nothing.
  const marked = take(Math.min(1, o.asking), graded);
  const asking = [...marked, ...take(o.asking - marked.length, asks)];
  let wantReads = o.count - asking.length;
  // The explorer: one read from a strand the reader has never met, on the
  // mix, taken by level alone — the taste, which would never have chosen
  // it, set aside. It goes last of the reads and is marked, so tomorrow's
  // trace says whether it took.
  const explorer: Card[] = [];
  if (o.explore && wantReads > 0) {
    const never = ordered.slice(0, 2).flat().filter((c) => !asks(c) && !picked.includes(c) && c.strand && !profile.met.has(c.id) && !strands.has(c.strand) && !profile.metStrands.has(c.strand));
    const drawing = cardWeights(never, o.day);
    const byFit = never.map((c) => ({ c, k: -Math.log(Math.max(1e-12, next())) / Math.max(1e-6, (weights[c.topic] ?? 1) * fit(c, profile.levels[c.topic]) * Math.min(1, leanOf(c, profile.taste)) * drawing(c) * worth(c)) })).sort((a, b) => a.k - b.k);
    if (byFit.length) {
      explorer.push(byFit[0].c);
      picked.push(byFit[0].c);
      if (byFit[0].c.strand) strands.add(byFit[0].c.strand);
      wantReads -= 1;
    }
  }
  const reads = take(wantReads, (c) => !asks(c));
  const deck = [...asking, ...reads, ...explorer];
  if (deck.length < o.count) {
    for (const c of ordered.flat()) {
      if (deck.length >= o.count) break;
      if (!deck.includes(c)) deck.push(c);
    }
  }
  return { cards: deck, explorer: explorer[0] ?? null };
}

// ── Where the reader lives ───────────────────────────────────────────────

/**
 * The cards about where the reader lives, each with how it fits, nearest
 * first: their city's, then their region's, then their country's, in the
 * bank's order inside each. Nothing without a place, and never a card
 * whose place the reader is not in.
 */
export function placeCards(bank: Bank, place: Place | null, date?: string): { card: Card; fit: PlaceFit }[] {
  if (!place) return [];
  const out: { card: Card; fit: PlaceFit }[] = [];
  for (const card of date ? bank.localOn(date) : bank.local) {
    const fit = placeFit(cardPlaceFromJson(card.place), place);
    if (fit !== 'none') out.push({ card, fit });
  }
  // A stable sort, so the bank's order holds inside a fit.
  return out.sort((a, b) => fitRank(b.fit) - fitRank(a.fit));
}

export interface LocalOptions {
  seed: string;
  /** What the reader has read, and the day's reviews: never dealt again. */
  exclude: Set<string>;
  /** The day dealt, `yyyy-mm-dd`: a card past its expiry is left out. */
  date?: string;
}

/**
 * The day's card about where the reader lives, or null for an ordinary
 * day: no place, or nothing left for it (docs/PLACES.md §5). The nearest
 * there is — a card about their city before one about their region, and
 * that before one about their country — and never one they have read.
 * Inside the nearest fit, a card on the mix and ready before one waiting
 * for a card it builds on, before one under a genre turned off, before one
 * off the subjects altogether; among equals the reader and the date
 * decide, the same on every server.
 */
export function localCard(bank: Bank, profile: Profile, o: LocalOptions): Card | null {
  const fitting = placeCards(bank, profile.place, o.date).filter(({ card }) => !o.exclude.has(card.id));
  if (fitting.length === 0) return null;
  const next = rng(seedOf(o.seed));
  const wanted = profile.topics;
  const onTopic = (c: Card) => wanted.size === 0 || wanted.has(c.topic);
  const strandOn = (s: string) => !profile.strandsOff.has(s) && !profile.genresOff.has(genreOf(s));
  // A subject the reader picked but gave no weight is drawn only once the weighted ones run
  // out: the cards at random follow the mix as it was set.
  const even0 = Object.keys(profile.mix).length === 0;
  const weighted = (c: Card) => even0 || (profile.mix[c.topic] ?? 0) > 0;
  const onMix = (c: Card) => onTopic(c) && weighted(c) && (strandsOf(c).length === 0 || strandsOf(c).some(strandOn));
  const ready = (c: Card) => (c.builds_on ?? []).every((id) => o.exclude.has(id));
  const tierOf = (c: Card): number => (onMix(c) ? (ready(c) ? 0 : 1) : onTopic(c) ? 2 : 3);
  const ranked = fitting.map(({ card, fit }) => ({ card, near: fitRank(fit), tier: tierOf(card), u: next() }));
  ranked.sort((a, b) => b.near - a.near || a.tier - b.tier || a.u - b.u);
  return ranked[0].card;
}

// ── The rest, at random ──────────────────────────────────────────────────

export interface RandomOptions {
  seed: string;
  count: number;
  /** How many of [count] should ask: none, unless the reader's own left the day short of questions. */
  asking: number;
  exclude: Set<string>;
  /** Subjects and strands the day already holds. */
  topicsDealt: Set<string>;
  strandsDealt: Set<string>;
  /** The day dealt, `yyyy-mm-dd`: a card past its expiry is left out. */
  date?: string;
  /** Which of the reader's days this is, 0 for the first: a drawn card weighs most in the first week. */
  day?: number;
}

/**
 * Cards dealt at random: what is left of a free day once the reader's own
 * are dealt (pillsAtRandom in lib/data/pills_repository.dart). Nothing
 * about the reader goes into them but what the reader set: the subjects
 * kept on, as much of each as the mix asks for, and never a genre or a
 * strand turned off. No level, no taste, no review — the difference with
 * the cards chosen for them. Never a card already read while one is
 * unread, never a card before the one it builds on, and a subject or a
 * strand the day already holds only when nothing else on the mix will do.
 * Reads, unless [asking] says the day still wants a question; never a
 * debate, because a day has one at most and the reader's own may hold it.
 * Seeded by reader and date, so every server agrees with itself.
 */
export function dealRandom(bank: Bank, profile: Profile, o: RandomOptions): Card[] {
  if (o.count <= 0) return [];
  const next = rng(seedOf(o.seed));
  const pool = shuffle(o.date ? bank.liveOn(o.date) : [...bank.live], next);
  const wanted = profile.topics;
  const onTopic = (c: Card) => wanted.size === 0 || wanted.has(c.topic);
  const strandOn = (s: string) => !profile.strandsOff.has(s) && !profile.genresOff.has(genreOf(s));
  // A subject the reader picked but gave no weight is drawn only once the weighted ones run
  // out: the cards at random follow the mix as it was set.
  const even0 = Object.keys(profile.mix).length === 0;
  const weighted = (c: Card) => even0 || (profile.mix[c.topic] ?? 0) > 0;
  // Thinking is on every deck for its cards that ask: they are the training. One of its cards that
  // only tells is drawn at random only once the mix runs out, as a subject given no weight is.
  const training = (c: Card) => c.topic !== 'thinking' || asks(c);
  const onMix = (c: Card) =>
    onTopic(c) && weighted(c) && training(c) && (strandsOf(c).length === 0 || strandsOf(c).some(strandOn));
  const ready = (c: Card) => (c.builds_on ?? []).every((id) => o.exclude.has(id));
  const tierOf = (c: Card): number => {
    const read = o.exclude.has(c.id) ? 4 : 0;
    if (onMix(c)) return read + (ready(c) ? 0 : 1);
    if (onTopic(c)) return read + 2;
    return read + 3;
  };
  // Inside a tier, the exponential race on the mix alone — and inside a
  // subject a good card ahead of the others, which is the card, not the reader.
  const even = Object.keys(profile.mix).length === 0;
  // At random, but not at what they keep throwing down: a dislike counts here, a liking does not.
  const unwanted = (c: Card): number => Math.min(1, leanOf(c, profile.taste), (profile.weights[c.topic] ?? 1) / (profile.mix[c.topic] || 1));
  const tiers: { key: number; c: Card }[][] = Array.from({ length: 8 }, () => []);
  const tierCards: Card[][] = Array.from({ length: 8 }, () => []);
  for (const c of pool) tierCards[tierOf(c)].push(c);
  const drawing = tierCards.map((cards) => cardWeights(cards, o.day));
  for (const c of pool) {
    const w = (even ? 1 : profile.mix[c.topic] ?? 0) * unwanted(c) * drawing[tierOf(c)](c) * worth(c);
    const u = Math.max(1e-12, Math.min(1, next()));
    tiers[tierOf(c)].push({ key: -Math.log(u) / (w <= 0 ? 1e-6 : w), c });
  }
  const ordered = tiers.map((tier) => tier.sort((a, b) => a.key - b.key).map((k) => k.c));

  const picked: Card[] = [];
  const topics = new Set(o.topicsDealt);
  const strands = new Set(o.strandsDealt);
  // 0: a subject and a strand the day has not got yet; 1: a strand it has not got; 2: anything.
  const repeatOf = (c: Card): number => (c.strand && strands.has(c.strand) ? 2 : topics.has(c.topic) ? 1 : 0);
  const admit = (c: Card) => {
    picked.push(c);
    topics.add(c.topic);
    if (c.strand) strands.add(c.strand);
  };
  // A tier at a time, the freshest first inside it: a reader who kept one
  // subject gets a second card of it before a card of a subject turned off.
  const take = (n: number, wants: (c: Card) => boolean) => {
    let got = 0;
    for (const tier of ordered) {
      for (let allowed = 0; allowed <= 2 && got < n; allowed++) {
        for (const c of tier) {
          if (got >= n) break;
          if (!wants(c) || picked.includes(c) || repeatOf(c) > allowed) continue;
          admit(c);
          got++;
        }
      }
      if (got >= n) break;
    }
  };
  take(Math.min(o.asking, o.count), (c) => asks(c) && !isDebate(c));
  take(o.count - picked.length, (c) => !asks(c));
  if (picked.length < o.count) {
    for (const c of ordered.flat()) {
      if (picked.length >= o.count) break;
      if (!picked.includes(c) && !isDebate(c)) admit(c);
    }
  }
  return picked;
}

/** Gives a day a shape rather than a sort order: opens on a read — a drawn one when there is one — alternates, the hardest early, a debate to close. */
export function arrangeDay(cards: Card[]): Card[] {
  if (cards.length < 3) return cards;
  const ease = (c: Card) => ({ easy: 0, medium: 1, hard: 2 }[c.difficulty] ?? 1);
  const reads = cards.filter((c) => !asks(c)).sort((a, b) => Number(drawn(b)) - Number(drawn(a)) || ease(a) - ease(b));
  const asking = cards.filter(asks).sort((a, b) => ease(a) - ease(b));
  let closer: Card | undefined;
  const debate = asking.findIndex(isDebate);
  if (debate >= 0) closer = asking.splice(debate, 1)[0];
  if (asking.length > 1) asking.unshift(asking.pop() as Card);
  const out: Card[] = [];
  let wantRead = true;
  while (reads.length || asking.length) {
    const from = wantRead ? (reads.length ? reads : asking) : asking.length ? asking : reads;
    out.push(from.shift() as Card);
    wantRead = !wantRead;
  }
  if (closer) out.push(closer);
  return out;
}

// ── The day ──────────────────────────────────────────────────────────────

export interface Deal {
  date: string;
  edition: number;
  cards: Card[];
  own: string[];
  reviews: string[];
  /** The one read dealt from a strand never met, taste set aside, or null: tomorrow's trace says whether it took. */
  explorer: string | null;
  /** The card about where the reader lives, or null on an ordinary day. Never one of [own]. */
  local: string | null;
  ownCount: number;
  day: number;
}

/**
 * A day for the reader, as `dealDay` in daily.dart deals it, from the
 * profile: their own first, one more of them on their Sunday, the card
 * about where they live when there is one, and the rest at random.
 */
export function dealDay(bank: Bank, profile: Profile, date: string, uid: string): Deal {
  const edition = editionOf(date);
  const day = dayNumberOf(profile, date);
  const own = ownCardsFor(profile.plus, streakOn(profile, date), isSunday(date));
  const count = PILLS_PER_DAY;
  const asking = asksInADay(count);
  const ownCount = Math.min(own, count);
  const whole = ownCount >= count;

  // A review is the reader's own, coming back: one at most, so a day always
  // has one question it has never asked. On Astute+ only, as on the phone.
  const reviews = profile.plus
    ? reviewsDue(profile, bank, date).filter((c) => !expiredOn(c, date)).slice(0, Math.max(0, Math.min(ownCount, asking - 1)))
    : [];
  const taken = new Set<string>([...profile.seen, ...reviews.map((c) => c.id)]);

  // The card about where the reader lives, dealt before the rest so the day
  // can make room for it. It takes a slot that would have come at random;
  // a day with none — Astute+, all five the reader's own — gives up the
  // last of the reader's own instead, because a card about home is theirs
  // too. When it asks it is one of the day's two questions, and when it is
  // a debate it is the day's only one.
  const local = localCard(bank, profile, { seed: `local:${uid}:${date}`, date, exclude: taken });
  const ownSlots = local && ownCount >= count ? count - 1 : ownCount;
  const localAsks = local && asks(local) ? 1 : 0;

  // The reader's own: the asking slots are theirs before they are chance's,
  // because a question at the reader's level trains and one at random only quizzes.
  const ownAsks = Math.min(Math.max(0, asking - localAsks), ownSlots);
  // Sharpened by the shape the onboarding was read as, loves and all (the
  // phone's ReaderProfile.weightsOn, read from the mix as said).
  const weights = weightsOn(profile, day, profile.weights);
  const { cards: rest, explorer } = dealOwn(bank, profile, weights, {
    seed: `${uid}:${date}`,
    date,
    explore: whole && explorerDay(uid, date),
    count: Math.max(0, ownSlots - reviews.length),
    asking: Math.max(0, ownAsks - reviews.length),
    exclude: taken,
    strandsDealt: new Set([...reviews, ...(local ? [local] : [])].map((c) => c.strand ?? '').filter(Boolean)),
    debates: local && isDebate(local) ? 1 : 0,
    day,
  });
  const mine = [...reviews, ...rest];
  const held = local ? [...mine, local] : mine;

  // What the reader's own and the card about home leave, at random from the mix as it was set.
  const chance = dealRandom(bank, profile, {
    seed: `random:${uid}:${date}`,
    date,
    count: Math.max(0, count - held.length),
    asking: Math.max(0, asking - held.filter(asks).length),
    exclude: new Set([...taken, ...held.map((c) => c.id)]),
    topicsDealt: new Set(held.map((c) => c.topic)),
    strandsDealt: new Set(held.map((c) => c.strand ?? '').filter(Boolean)),
    day,
  });
  return {
    date,
    edition,
    cards: arrangeDay([...held, ...chance]),
    own: mine.map((c) => c.id),
    reviews: reviews.map((c) => c.id),
    explorer: explorer?.id ?? null,
    local: local?.id ?? null,
    ownCount: own,
    day,
  };
}
