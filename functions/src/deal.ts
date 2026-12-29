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
import { rng, seedOf, shuffle, unit } from './rng.js';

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

/** On a gentle day (Recipe.gentle) a hard question is dealt at this much of its weight. */
export const GENTLE_HARD = 0.1;

/**
 * How often a question should be answered right by a reader of each level,
 * as the readers who met it answer it: one everybody gets is no question,
 * and one nobody gets is a door shut.
 */
export const RIGHT_WANTED = [0.8, 0.65, 0.5];

/**
 * How well a card suits the reader's level on its subject, pitched a notch
 * above. By its label until enough readers have answered it, and then by how
 * they did too: its label is a guess made before anybody met it.
 */
export function fit(card: Card, level: number | undefined, gentle = false): number {
  const l = level ?? 1;
  if (!asks(card)) return l === 0 ? 1.5 : l === 1 ? 1.0 : 0.7;
  const hard = card.difficulty === 'hard';
  const label = l === 0 ? (hard ? 0.5 : 1.0) : l === 1 ? (hard ? 1.5 : 1.3) : hard ? 3.0 : 1.2;
  const right = crowd.right.get(card.id);
  const off = right === undefined ? 0 : (right - (RIGHT_WANTED[l] ?? RIGHT_WANTED[1])) / 0.3;
  return label * Math.exp(-off * off) * (gentle && hard ? GENTLE_HARD : 1);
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

/** What the readers who met the cards say of them (crowdMarks, scorecard.ts). */
export interface CrowdMarks {
  /** The cards enough of them keep: good, whether or not anybody had judged them. */
  kept: ReadonlySet<string>;
  /** The cards enough of them throw down. */
  thrown: ReadonlySet<string>;
  /** The few cards on trial: nobody has judged them, and readers are asked to. */
  trial: ReadonlySet<string>;
  /** How often each question enough of them answered is answered right, 0 to 1. */
  right: ReadonlyMap<string, number>;
}
export const NO_CROWD: CrowdMarks = { kept: new Set(), thrown: new Set(), trial: new Set(), right: new Map() };
let crowd: CrowdMarks = NO_CROWD;
export function setCrowd(to: CrowdMarks): void {
  crowd = to;
}

/**
 * How good a card is, to the dealer: 2 loved, 1 good, 0 not judged, -1 thrown
 * down. The mark is the bank's (`pick`), given by hand one card at a time;
 * readers move it: a card nobody had judged that enough of them keep is
 * good, and one enough of them throw down is not, whoever loved it.
 */
export function markOf(c: Card): number {
  if (crowd.thrown.has(c.id)) return -1;
  const pick = c.pick ?? 0;
  return pick > 0 ? pick : crowd.kept.has(c.id) ? 1 : 0;
}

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
    const pick = markOf(c);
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

// ── What a day is made of ────────────────────────────────────────────────

/** The rules a day is dealt by, as the remote document has them (knobs.ts). */
export interface DealRules {
  /** Whether a good card always comes before one nobody has judged (`deal.goodFirst`). */
  goodFirst: boolean;
  /** How many loved cards a day holds past the first week (`deal.loved`); 0 deals them as the draw brings them. */
  loved: number;
  /** Over how many days the last good cards of a mix are spread, so they thin out and never stop at once (`deal.pace`); 0, dealt while there are any. */
  pace: number;
  /** One day in how many has a card on trial (`deal.trialEvery`); 0, never. */
  trialEvery: number;
  /** How many days away make the next one a day of coming back (`deal.away`); 0, never. */
  away: number;
  /** How far a card like the day's others, and the last days', waits, in percent (`deal.variety`). */
  variety: number;
}
export const RULES: DealRules = { goodFirst: true, loved: 1, pace: 10, trialEvery: 4, away: 3, variety: 100 };
let rules: DealRules = RULES;
export function setRules(to: DealRules): void {
  rules = to;
}

/** From which of the reader's days on a card may be on trial with them: not while they are still finding out what this is. */
export const TRIAL_FROM_DAY = 14;

/**
 * What is said of a day before a card is drawn: every day is five cards of
 * the same shape, and not every day wants the same five.
 */
export interface Recipe {
  /**
   * How many of the five are loved ones, while the mix holds one unread; the
   * others wait their day. There are few of them, and dealt by weight alone
   * they were gone in a fortnight. Null in the first week, which spends them:
   * a reader who does not stay will never see the rest.
   */
  loved: number | null;
  /**
   * An easier day: no hard question if there is another, nothing tried out.
   * For a morning after days away, and after a day that went badly (nothing
   * answered right, or two cards thrown down).
   */
  gentle: boolean;
  /** Whether one of the cards is on trial. */
  trial: boolean;
  /** Whether one of an Astute+ day's reads is from a strand never met. */
  explore: boolean;
}

/** Whether [date] comes after more than `away` days without a day finished: a reader coming back. */
export function comingBack(profile: Pick<Profile, 'completedDates'>, date: string): boolean {
  if (rules.away <= 0) return false;
  let last = '';
  for (const d of profile.completedDates) if (d < date && d > last) last = d;
  if (!last) return false;
  return (Date.parse(`${date}T00:00:00Z`) - Date.parse(`${last}T00:00:00Z`)) / 86_400_000 > rules.away;
}

/** The recipe of the reader's [date]: the same on every server. */
export function recipeOf(profile: Profile, date: string, uid: string): Recipe {
  const day = dayNumberOf(profile, date);
  const back = comingBack(profile, date);
  const gentle = back || profile.rough;
  return {
    loved: !rules.goodFirst || rules.loved <= 0 || day < SHOWCASE_DAYS ? null : rules.loved + (back ? 1 : 0),
    gentle,
    trial: !gentle && rules.trialEvery > 0 && day >= TRIAL_FROM_DAY && unit(`trial:${uid}:${date}`) < 1 / rules.trialEvery,
    explore: !gentle && explorerDay(uid, date),
  };
}

// ── The draw ─────────────────────────────────────────────────────────────

/** A question of two answers, True and False. */
const trueOrFalse = (c: Card): boolean =>
  c.kind === 'pickOne' && Array.isArray(c.options) && c.options.length === 2 && String(c.options[0]).toLowerCase() === 'true';

/**
 * How much of its weight a card keeps beside another of the day that shares
 * this with it: the genre, the move it trains, being a true or false, how it
 * opens, its mood. Five cards of five subjects can still be one card told
 * five times.
 */
export const ALIKE = { genre: 0.35, principle: 0.6, trueOrFalse: 0.4, hook: 0.8, mood: 0.85 } as const;

/** How alike [c] is to [d], as the share of its weight it keeps beside it. */
export function besides(c: Card, d: Card): number {
  let keep = 1;
  if (c.genre && c.genre === d.genre) keep *= ALIKE.genre;
  if (c.principle && c.principle !== 'none' && c.principle === d.principle) keep *= ALIKE.principle;
  if (trueOrFalse(c) && trueOrFalse(d)) keep *= ALIKE.trueOrFalse;
  if (c.hook && c.hook === d.hook) keep *= ALIKE.hook;
  if (c.mood && c.mood === d.mood) keep *= ALIKE.mood;
  return keep;
}

/** A card in the race: its lot, drawn before anything is weighed, so what is weighed never moves it. */
interface Runner { c: Card; u: number }

/**
 * The exponential race, a card at a time: of the runners still waiting, the
 * one whose lot over its weight is least, its weight less the more it is
 * like the cards the day already holds, and a little less for the last
 * days'. The same draw as a sort by those keys while nothing is alike.
 *
 * A tier is weighed when the draw first comes to it: a day is most often
 * dealt from the first one or two, and the rest is most of the bank.
 */
class Race {
  private readonly left: (Map<Card, { key: number; keep: number }> | undefined)[] = [];
  private readonly power = Math.max(0, rules.variety) / 100;
  private readonly held: Card[];

  constructor(private readonly runners: Runner[][], private readonly weigh: (tier: Card[]) => (c: Card) => number, held: Card[], private readonly lately: Card[]) {
    this.held = [...held];
  }

  get tiers(): number {
    return this.runners.length;
  }

  private at(tier: number): Map<Card, { key: number; keep: number }> {
    const had = this.left[tier];
    if (had) return had;
    const weight = this.weigh(this.runners[tier].map(({ c }) => c));
    const out = new Map<Card, { key: number; keep: number }>();
    for (const { c, u } of this.runners[tier]) {
      if (this.held.includes(c)) continue;
      let keep = 1;
      if (this.power > 0) {
        for (const d of this.lately) keep *= Math.sqrt(besides(c, d));
        for (const d of this.held) keep *= besides(c, d);
        keep = Math.pow(Math.max(1e-6, keep), this.power);
      }
      const w = weight(c);
      out.set(c, { key: -Math.log(u) / (w <= 0 ? 1e-6 : w), keep });
    }
    return (this.left[tier] = out);
  }

  /** The next of [tier] that [may] be taken, or null; it stays in the race until [take]n. */
  best(tier: number, may: (c: Card) => boolean): Card | null {
    let best: Card | null = null;
    let least = Infinity;
    for (const [c, { key, keep }] of this.at(tier)) {
      const k = key / keep;
      if (k < least && may(c)) {
        least = k;
        best = c;
      }
    }
    return best;
  }

  /** Takes [c] out of the race, and makes the ones like it wait. */
  take(c: Card): void {
    this.held.push(c);
    for (const tier of this.left) {
      if (!tier) continue;
      tier.delete(c);
      if (this.power === 0) continue;
      for (const [d, at] of tier) {
        const keep = besides(d, c);
        if (keep !== 1) at.keep *= this.power === 1 ? keep : Math.pow(keep, this.power);
      }
    }
  }

  /** Every card still in the race, tier by tier, in the order it would be drawn. */
  rest(): Card[] {
    return this.runners.flatMap((_, tier) => [...this.at(tier)].sort((a, b) => a[1].key / a[1].keep - b[1].key / b[1].keep).map(([c]) => c));
  }
}

/** The tiers of a draw, best first: see [tierOf]. Those already read come after them all, in the same order. */
const TIERS = 6;

/**
 * Where a card stands before any weight is counted. On the mix, ready and
 * good; on the mix and ready but a loved one whose day this is not; on the
 * mix and ready but judged by nobody; on the mix but waiting for a card it
 * builds on; on a subject of the reader's but under a genre turned off; and
 * last off the subjects altogether, or thrown down by the readers who met
 * it. The last ones are how a day stays full when the mix is narrow.
 */
function tierOf(c: Card, on: { mix: boolean; ready: boolean; topic: boolean }, hold: boolean): number {
  const mark = markOf(c);
  if (mark < 0) return 5;
  if (on.mix && on.ready) {
    if (!rules.goodFirst) return 0;
    return mark >= 2 && hold ? 1 : mark > 0 ? 0 : 2;
  }
  return on.mix ? 3 : on.topic ? 4 : 5;
}

/** What a draw is told beside the profile: the slots, what is out, and what the day already holds. */
interface DrawOptions {
  seed: string;
  count: number;
  asking: number;
  exclude: Set<string>;
  strandsDealt: Set<string>;
  /** The day dealt, `yyyy-mm-dd`: a card past its expiry is left out. */
  date?: string;
  /** Which of the reader's days this is, 0 for the first: a drawn card weighs most in the first week. */
  day?: number;
  /** How many loved cards to deal first, the others waiting their day; null, as the draw brings them (Recipe.loved). */
  loved?: number | null;
  /** Whether one of these is a card on trial (Recipe.trial). */
  trial?: boolean;
  /** An easier day (Recipe.gentle). */
  gentle?: boolean;
  /** How many of these that ask, and that tell, may be good ones (goodToday); left out, as many as there are. */
  good?: Two;
  /** The cards the day already holds, and the ones of the last days: the draw steers round what is like them. */
  held?: Card[];
  lately?: Card[];
}

/** A number for the cards that ask, and one for those that tell. */
export interface Two { asks: number; reads: number }

/** Counts a day's good cards against what it may have of them. */
class Ration {
  private readonly left: Two;

  constructor(good: Two | undefined) {
    this.left = good ? { ...good } : { asks: Infinity, reads: Infinity };
  }

  allows(c: Card): boolean {
    return markOf(c) <= 0 || this.left[asks(c) ? 'asks' : 'reads'] > 0;
  }

  spend(c: Card): void {
    if (markOf(c) > 0) this.left[asks(c) ? 'asks' : 'reads']--;
  }
}

export interface OwnOptions extends DrawOptions {
  /** Whether one read may be an explorer today. */
  explore?: boolean;
  /** Debates the day already holds: a day has one at most, and the card about the reader's place may be it. */
  debates?: number;
}

/** Whether [date] is an explorer's day for the reader: the same coin on every server. */
export function explorerDay(uid: string, date: string): boolean {
  return rng(seedOf(`explore:${uid}:${date}`))() < EXPLORER_SHARE;
}

/** What the mix makes of a card: on the reader's subjects, on the mix, and ready to be read. */
interface Mix {
  on: (c: Card) => { mix: boolean; ready: boolean; topic: boolean };
  /** How much of its subject [weights] ask for. */
  weightOf: (weights: Record<string, number>, c: Card) => number;
}

/**
 * The reader's mix, as every draw of theirs reads it.
 *
 * Thinking is on every deck for its cards that ask, which are the training,
 * and never on the wheel: it weighs what the subject held highest does. One of
 * its cards that only tells is dealt once the mix runs out, as a card of a
 * subject given no weight is.
 */
function mixOf(profile: Profile, exclude: Set<string>): Mix {
  const wanted = profile.topics;
  const even = Object.keys(profile.mix).length === 0;
  const onTopic = (c: Card) => wanted.size === 0 || wanted.has(c.topic);
  const strandOn = (s: string) => !profile.strandsOff.has(s) && !profile.genresOff.has(genreOf(s));
  const training = (c: Card) => c.topic === 'thinking' && profile.mix.thinking === undefined;
  const weighted = (c: Card) => (training(c) ? asks(c) : even || (profile.mix[c.topic] ?? 0) > 0);
  return {
    on: (c) => ({
      topic: onTopic(c),
      mix: onTopic(c) && weighted(c) && (strandsOf(c).length === 0 || strandsOf(c).some(strandOn)),
      ready: (c.builds_on ?? []).every((id) => exclude.has(id)),
    }),
    weightOf: (weights, c) => {
      const said = Object.values(weights);
      if (said.length === 0) return 1;
      return training(c) && weights.thinking === undefined ? (asks(c) ? Math.max(...said) : 0) : weights[c.topic] ?? 0;
    },
  };
}

/** The race of a draw: every card of the pool in its tier, weighed by [weigh] and by how good it is. */
function raceOf(pool: Card[], mix: Mix, weigh: (c: Card) => number, next: () => number, o: DrawOptions): Race {
  const hold = o.loved !== undefined && o.loved !== null;
  const tiers: Runner[][] = Array.from({ length: TIERS * 2 }, () => []);
  for (const c of pool) tiers[(o.exclude.has(c.id) ? TIERS : 0) + tierOf(c, mix.on(c), hold)].push({ c, u: Math.max(1e-12, Math.min(1, next())) });
  return new Race(tiers, (tier) => {
    const drawing = cardWeights(tier, o.day);
    // A subject weighs what the mix asks for it, however many cards it has
    // left here: with a hundred good cards of one and seven of another, the
    // one that has more of them is not the one that was asked for more.
    const left = new Map<string, number>();
    for (const c of tier) left.set(c.topic, (left.get(c.topic) ?? 0) + 1);
    const share = (c: Card): number => (rules.goodFirst ? 100 / (left.get(c.topic) as number) : 1);
    return (c) => weigh(c) * drawing(c) * share(c) * worth(c);
  }, o.held ?? [], o.lately ?? []);
}

/**
 * The reader's own cards for a day: [count] of them, [asking] that ask,
 * from the pool as the profile orders it. The same tiers as the phone's
 * dealer — unread before read, good before what nobody has judged, on the
 * mix before off it, ready before waiting for a card it builds on — and
 * inside a tier the exponential race over subject weight, level fit and
 * taste, a card like the ones before it waiting.
 */
export function ownCards(bank: Bank, profile: Profile, weights: Record<string, number>, o: OwnOptions): Card[] {
  return dealOwn(bank, profile, weights, o).cards;
}

/** The reader's own cards, with the explorer and the one on trial named apart so the day can record them. */
export function dealOwn(bank: Bank, profile: Profile, weights: Record<string, number>, o: OwnOptions): { cards: Card[]; explorer: Card | null; trial: Card | null } {
  const next = rng(seedOf(o.seed));
  const pool = shuffle(o.date ? bank.liveOn(o.date) : [...bank.live], next);
  const mix = mixOf(profile, o.exclude);
  const race = raceOf(pool, mix, (c) => {
    const recent = c.strand && profile.recentStrands.has(c.strand) ? RECENT_STRAND_WEIGHT : 1;
    return mix.weightOf(weights, c) * fit(c, profile.levels[c.topic], o.gentle) * leanOf(c, profile.taste) * recent;
  }, next, o);

  let debates = o.debates ?? 0;
  const ration = new Ration(o.good);
  const strands = new Set(o.strandsDealt);
  const deck: Card[] = [];
  /** Whether there is a place left for a card that asks, or that tells: one of those is the explorer's, or the trial's. */
  const kept = o.explore || o.trial ? 1 : 0;
  const room = (c: Card): boolean => {
    const asked = deck.filter(asks).length;
    return asks(c) ? asked < o.asking : deck.length - asked < o.count - o.asking - kept;
  };
  const admit = (c: Card): void => {
    if (isDebate(c)) debates++;
    ration.spend(c);
    race.take(c);
    deck.push(c);
    if (c.strand) strands.add(c.strand);
  };
  const may = (c: Card): boolean => (!isDebate(c) || debates < 1) && ration.allows(c);
  /** Up to [n] cards that [wants], a tier at a time from [from] to [to]: a second card of a strand only once the tier has no other. */
  const take = (n: number, wants: (c: Card) => boolean, from = 0, to = race.tiers): Card[] => {
    const got: Card[] = [];
    for (let tier = from; tier < to && got.length < n; tier++) {
      for (const again of [false, true]) {
        while (got.length < n) {
          const c = race.best(tier, (x) => wants(x) && may(x) && (again || !x.strand || !strands.has(x.strand)));
          if (!c) break;
          admit(c);
          got.push(c);
        }
      }
    }
    return got;
  };

  // The day's loved card first, where the day has one: it takes a question's
  // place or a read's, whichever it is.
  if (o.loved) take(Math.min(o.loved, o.count), (c) => markOf(c) >= 2 && room(c), 0, 2);
  // Then one from the subjects the reader loves, when the day has none yet: a
  // good one while there is one, any after that. A reader who loves art and
  // has read every good card of it is still a reader who loves art.
  const claimed = new Set(profile.claimed);
  const theirs = (c: Card) => claimed.has(c.topic);
  if (rules.goodFirst && claimed.size > 0 && ![...deck, ...(o.held ?? [])].some(theirs)) take(Math.min(1, o.count - deck.length), (c) => theirs(c) && room(c), 0, 3);
  // The first question the day asks is one the page marks, when there is one: a page
  // that asks and marks nothing is a question, but a day of them only would grade nothing.
  if (!deck.some(graded)) take(Math.min(1, o.asking - deck.filter(asks).length), graded);
  take(o.asking - deck.filter(asks).length, asks);
  // One on trial: judged by nobody yet, and readers are asked to.
  const [trial] = o.trial ? take(Math.min(1, o.count - deck.length), (c) => crowd.trial.has(c.id) && !asks(c), 0, 3) : [];
  // The explorer: one read from a strand the reader has never met, on the
  // mix, taken by level alone — the taste, which would never have chosen
  // it, set aside. It goes last of the reads and is marked, so tomorrow's
  // trace says whether it took.
  const explorer: Card[] = [];
  if (o.explore && !trial && deck.length < o.count) {
    const never = pool.filter((c) => {
      if (asks(c) || deck.includes(c) || o.exclude.has(c.id) || !c.strand || profile.met.has(c.id) || strands.has(c.strand) || profile.metStrands.has(c.strand)) return false;
      return mix.on(c).mix;
    });
    // Among the good ones while there is one.
    const good = rules.goodFirst ? never.filter((c) => markOf(c) > 0 && ration.allows(c)) : [];
    const from = good.length > 0 ? good : never.filter((c) => markOf(c) === 0);
    const drawing = cardWeights(from, o.day);
    const byFit = from.map((c) => ({ c, k: -Math.log(Math.max(1e-12, next())) / Math.max(1e-6, (weights[c.topic] ?? 1) * fit(c, profile.levels[c.topic], o.gentle) * Math.min(1, leanOf(c, profile.taste)) * drawing(c) * worth(c)) })).sort((a, b) => a.k - b.k);
    if (byFit.length) explorer.push(byFit[0].c);
    if (explorer[0]?.strand) strands.add(explorer[0].strand);
    if (explorer[0]) {
      ration.spend(explorer[0]);
      race.take(explorer[0]);
    }
  }
  take(o.count - deck.length - explorer.length, (c) => !asks(c));
  deck.push(...explorer);
  if (deck.length < o.count) {
    for (const c of race.rest()) {
      if (deck.length >= o.count) break;
      deck.push(c);
    }
  }
  return { cards: deck, explorer: explorer[0] ?? null, trial: trial ?? null };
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

export interface RandomOptions extends DrawOptions {
  /** Subjects the day already holds. */
  topicsDealt: Set<string>;
}

/**
 * Cards dealt at random: what is left of a free day once the reader's own
 * are dealt (pillsAtRandom in lib/data/pills_repository.dart). Nothing
 * about the reader goes into them but what the reader set: the subjects
 * kept on, as much of each as the mix asks for, and never a genre or a
 * strand turned off. No level, no taste, no review — the difference with
 * the cards chosen for them. At random among the good ones, while one is
 * unread; never a card already read while one is unread, never a card
 * before the one it builds on, and a subject or a strand the day already
 * holds only when nothing else on the mix will do.
 * Reads, unless [asking] says the day still wants a question; never a
 * debate, because a day has one at most and the reader's own may hold it.
 * Seeded by reader and date, so every server agrees with itself.
 */
export function dealRandom(bank: Bank, profile: Profile, o: RandomOptions): Card[] {
  if (o.count <= 0) return [];
  const next = rng(seedOf(o.seed));
  const pool = shuffle(o.date ? bank.liveOn(o.date) : [...bank.live], next);
  const mix = mixOf(profile, o.exclude);
  // At random, but not at what they keep throwing down: a dislike counts here, a liking does not.
  const unwanted = (c: Card): number => Math.min(1, leanOf(c, profile.taste), (profile.weights[c.topic] ?? 1) / (profile.mix[c.topic] || 1));
  const race = raceOf(pool, mix, (c) => mix.weightOf(profile.mix, c) * unwanted(c), next, o);

  const ration = new Ration(o.good);
  const picked: Card[] = [];
  const topics = new Set(o.topicsDealt);
  const strands = new Set(o.strandsDealt);
  // 0: a subject and a strand the day has not got yet; 1: a strand it has not got; 2: anything.
  const repeatOf = (c: Card): number => (c.strand && strands.has(c.strand) ? 2 : topics.has(c.topic) ? 1 : 0);
  const room = (c: Card): boolean => {
    const asked = picked.filter(asks).length;
    return asks(c) ? asked < o.asking : picked.length - asked < o.count - o.asking;
  };
  // A tier at a time, the freshest first inside it: a reader who kept one
  // subject gets a second card of it before a card of a subject turned off.
  const take = (n: number, wants: (c: Card) => boolean, from = 0, to = race.tiers) => {
    let got = 0;
    for (let tier = from; tier < to && got < n; tier++) {
      for (let allowed = 0; allowed <= 2 && got < n; allowed++) {
        while (got < n) {
          const c = race.best(tier, (x) => wants(x) && !isDebate(x) && ration.allows(x) && repeatOf(x) <= allowed);
          if (!c) break;
          ration.spend(c);
          race.take(c);
          picked.push(c);
          topics.add(c.topic);
          if (c.strand) strands.add(c.strand);
          got++;
        }
      }
    }
    return got;
  };
  if (o.loved) take(Math.min(o.loved, o.count), (c) => markOf(c) >= 2 && room(c), 0, 2);
  if (o.trial) take(Math.min(1, o.count - picked.length), (c) => crowd.trial.has(c.id) && !asks(c) && room(c), 0, 3);
  take(Math.min(o.asking, o.count) - picked.filter(asks).length, asks);
  take(o.count - picked.length, (c) => !asks(c));
  if (picked.length < o.count) {
    for (const c of race.rest()) {
      if (picked.length >= o.count) break;
      if (!isDebate(c)) picked.push(c);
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
  /** The card on trial, or null on most days: its readers say whether it is a good one (scorecard.ts). */
  trial: string | null;
  /** The card about where the reader lives, or null on an ordinary day. Never one of [own]. */
  local: string | null;
  ownCount: number;
  day: number;
}

/** The good cards, and the loved among them, a reader has not read on their mix and is ready for: how many ask, and how many tell. */
export function stockOf(bank: Bank, profile: Profile, date: string, exclude: Set<string>): { good: Two; loved: Two } {
  const mix = mixOf(profile, exclude);
  const out = { good: { asks: 0, reads: 0 }, loved: { asks: 0, reads: 0 } };
  for (const c of bank.liveOn(date)) {
    const mark = markOf(c);
    if (mark <= 0 || exclude.has(c.id)) continue;
    const on = mix.on(c);
    if (!on.mix || !on.ready) continue;
    const side = asks(c) ? 'asks' : 'reads';
    out.good[side]++;
    if (mark >= 2) out.loved[side]++;
  }
  return out;
}

/**
 * How many of a day's five may be good cards, of those that ask and of those
 * that tell: all of them while there are plenty, and fewer a day as the last
 * ones come near (`deal.pace`), one of each at least while there is one. A
 * mix that ran out of good cards from one day to the next would feel, that
 * day, like an app that has got worse.
 */
export function goodToday(good: Two, asking: number, telling: number): Two {
  const part = (left: number, slots: number): number => (rules.pace <= 0 ? slots : Math.min(slots, Math.max(1, Math.ceil(left / rules.pace))));
  return { asks: part(good.asks, asking), reads: part(good.reads, telling) };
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
  // A reader coming back finds what they came for: the mix leaned to its top, as on their second morning.
  const recipe = recipeOf(profile, date, uid);
  const back = comingBack(profile, date);
  const weights = weightsOn(profile, back ? 1 : day, profile.weights);
  const first = local ? [...reviews, local] : reviews;
  // The day's loved card: one of the reader's own when it asks, on a free
  // day, whose own are its two questions, and one of the cards at random
  // when it tells; the stock of each says how often. A second one, the
  // morning of coming back, goes to the other side.
  const loves = recipe.loved ?? 0;
  const stock = recipe.loved === null ? null : stockOf(bank, profile, date, new Set([...taken, ...first.map((c) => c.id)]));
  const lean = stock && stock.loved.asks > 0 ? stock.loved.asks / (stock.loved.asks + stock.loved.reads) : 0;
  const mineFirst = lean > unit(`loved:${uid}:${date}`) ? Math.ceil(loves / 2) : Math.floor(loves / 2);
  const good = stock ? goodToday(stock.good, asking, count - asking) : undefined;
  const { cards: rest, explorer, trial } = dealOwn(bank, profile, weights, {
    seed: `${uid}:${date}`,
    date,
    explore: whole && recipe.explore,
    trial: whole && recipe.trial,
    loved: recipe.loved === null ? null : whole ? loves : mineFirst,
    good,
    gentle: recipe.gentle,
    held: first,
    lately: profile.lately,
    count: Math.max(0, ownSlots - reviews.length),
    asking: Math.max(0, ownAsks - reviews.length),
    exclude: taken,
    strandsDealt: new Set([...reviews, ...(local ? [local] : [])].map((c) => c.strand ?? '').filter(Boolean)),
    debates: local && isDebate(local) ? 1 : 0,
    day,
  });
  const mine = [...reviews, ...rest];
  const held = local ? [...mine, local] : mine;
  const spent = (wants: (c: Card) => boolean): number => rest.filter((c) => markOf(c) > 0 && wants(c)).length;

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
    loved: recipe.loved === null ? null : Math.max(0, loves - spent((c) => markOf(c) >= 2)),
    good: good && { asks: good.asks - spent(asks), reads: good.reads - spent((c) => !asks(c)) },
    trial: !whole && recipe.trial,
    gentle: recipe.gentle,
    held,
    lately: profile.lately,
  });
  return {
    date,
    edition,
    cards: arrangeDay([...held, ...chance]),
    own: mine.map((c) => c.id),
    reviews: reviews.map((c) => c.id),
    explorer: explorer?.id ?? null,
    trial: trial?.id ?? chance.find((c) => crowd.trial.has(c.id))?.id ?? null,
    local: local?.id ?? null,
    ownCount: own,
    day,
  };
}
