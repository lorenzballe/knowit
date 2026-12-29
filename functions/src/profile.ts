// What the server knows about a reader, worked out from what they did.
//
// Three sources, in order of how much they say:
//
// 1. **The backup** (`readers/{uid}`): the mix and what was pruned under it,
//    what was liked, thrown down, saved and said, every card seen, every
//    answer with its confidence, the days finished. This is the phone's own
//    copy of the reader, and it is enough to deal a day the way the phone
//    would (lib/data/reader_profile.dart, lib/state/app_state.dart).
// 2. **The trace** (`readers/{uid}/activity/{day}`): every gesture of the
//    last weeks, with how long each card held them — which is what the
//    backup cannot say. A card read slowly is a card that took; a card
//    thrown on in a second, on a subject the reader asked for, is a card
//    that did not; a card shown on a shelf and never opened is a small
//    vote against its kind. The phone never used any of this. The server
//    does, and it is the reason the server deals rather than the phone.
// 3. **Presence**: their clock, and whether they hold Astute+.
//
// Out of it comes the same three things the phone's own reading produces,
// only sharper: a level per subject, a taste over every tag the cards
// carry, and the mix as leaned by what they did — plus what to keep out,
// what came due, and which day of theirs this is.

import { Bank, Card, GENRES, TOPICS, Genre, genreOf, graded, asks, isPlaceCard, traitsOf } from './bank.js';
import { Place, cardPlaceFromJson, placeFit, placeFromJson } from './place.js';
import { seedOf } from './rng.js';
import { learnTaste } from './taste.js';

/** An answer as the phone backs it up (lib/models/pill.dart, Answer.toJson). */
export interface AnswerJson { r: string; c?: number; w?: string; s?: number; d?: string }

/** A judgement as backed up (Judgement.toJson): confidence, correct, card, day. */
export interface JudgementJson { c: number | null; k: boolean; p?: string; d?: string }

/** The backup, as far as the server reads it (lib/sync/reader_snapshot.dart). */
export interface Snapshot {
  likedIds?: string[];
  dislikedIds?: string[];
  savedIds?: string[];
  saidIds?: string[];
  seenIds?: string[];
  answers?: Record<string, AnswerJson>;
  judgements?: JudgementJson[];
  topicWeights?: Record<string, number>;
  topicLevels?: Record<string, number>;
  genresOff?: string[];
  strandsOff?: string[];
  /** The subjects the reader loves, in the order picked, at most three. */
  lovedTopics?: string[];
  /**
   * Whether the phone has put the loves on the wheel itself
   * (AppState._seedLoves): then [topicWeights] already deals them twice,
   * and leaning them again here would make it four times. A backup from a
   * build before that has no such field, and its loves are leaned here.
   */
  lovesSeeded?: boolean;
  pickedTopics?: string[];
  completedDates?: string[];
  streak?: number;
  lastCompletionDate?: string;
  /**
   * Where the reader lives, as the phone keeps it (`Place.toJson()` in
   * lib/models/place.dart): read through `placeFromJson`, so a missing or
   * malformed one is no place and the day has no card about one.
   */
  place?: unknown;
}

/** One event of the trace (lib/sync/trace.dart): the short names. */
export interface Event {
  t: number;
  e: string;
  c?: string;
  ms?: number;
  ok?: boolean;
  cf?: number;
  sh?: string;
  s?: string;
  [key: string]: unknown;
}

export interface Presence { tz?: number; lastSeen?: number; plus?: boolean }

export type Shape = 'untold' | 'specialist' | 'generalist' | 'curious';

export interface Profile {
  /** The reader's level on each subject: 0 curious, 1 some, 2 solid. */
  levels: Record<string, number>;
  /** The lean on every trait: a card is dealt e to their sum times as often (leanOf). */
  taste: Record<string, number>;
  /** The mix as the dealer uses it, leaned by likes and throws. */
  weights: Record<string, number>;
  /** The mix as the reader set it, for the cards a free day deals at random. Empty spreads them evenly. */
  mix: Record<string, number>;
  shape: Shape;
  claimed: string[];
  genresOff: Set<string>;
  strandsOff: Set<string>;
  topics: Set<string>;
  seen: Set<string>;
  answers: Record<string, AnswerJson>;
  completedDates: string[];
  streak: number;
  lastCompletionDate?: string;
  plus: boolean;
  tz: number;
  recentStrands: Set<string>;
  met: Set<string>;
  /** Every strand the reader has met at all, by a card seen on the phone or in the trace: the explorer avoids these. */
  metStrands: Set<string>;
  /** The last cards they met, two days' worth: today's steer round what is like them. */
  lately: Card[];
  /** Whether their last day went badly: nothing answered right, or two cards thrown down. The next is an easier one. */
  rough: boolean;
  /** Where the reader lives, from the backup, or null: what the day's card about a place, and Explore's shelf of them, are dealt from. */
  place: Place | null;
  /** How the trace was read, for the record. */
  signals: { events: number; days: number; medianMs: number };
}

// ── The onboarding, read (lib/data/reader_profile.dart) ─────────────────

const FLOOR = 0.06;
const TOP = 0.85;
const APART = 0.6;
const SPECIALIST_AT = 4;
const GENERALIST_AT = 12;
/** How many subjects the first run lets the reader say they love. */
export const MOST_LOVED = 3;
/** How much more a subject the reader loves is dealt (the phone's kLoveLean). */
export const LOVE_LEAN = 2.0;
export const PICKED_STRAND = 0.9;
export const KEPT_GENRE = 0.3;
export const FOCUS = [3.0, 2.0, 1.5];
export const HOOKS: Record<string, number> = {
  psychology: 1.0, space: 1.0, human_body: 0.95, weird_facts: 0.95, history: 0.9, science: 0.85,
};

export interface Reading {
  shape: Shape;
  levels: Record<string, number>;
  lean: Record<string, number>;
  claimed: string[];
  weights: Record<string, number>;
}

/** The loves that count: subjects the bank has, in the mix as said ([said]; empty is every subject), each once, at most three. */
export function lovesIn(loved: readonly string[], said: Record<string, number>): string[] {
  const out: string[] = [];
  for (const k of loved) {
    if (!(k in GENRES) || out.includes(k)) continue;
    if (Object.keys(said).length > 0 && !(k in said)) continue;
    out.push(k);
    if (out.length === MOST_LOVED) break;
  }
  return out;
}

/** The onboarding's answers, read the way a person would (lib/data/reader_profile.dart). */
export function readOnboarding(weights: Record<string, number>, genresOff: Set<string>, strandsOff: Set<string>, loved: readonly string[] = []): Reading {
  const said: Record<string, number> = {};
  for (const [k, v] of Object.entries(weights)) {
    if (v > FLOOR && k in GENRES) said[k] = v;
  }
  const loves = lovesIn(loved, said);
  const saidKeys = Object.keys(said);
  const pruned = genresOff.size > 0 || strandsOff.size > 0;
  const moved = saidKeys.length < TOPICS.length || saidKeys.some((k) => said[k] < 0.99);
  if (loves.length === 0 && (saidKeys.length === 0 || (!pruned && !moved))) {
    return {
      shape: 'untold',
      levels: Object.fromEntries(TOPICS.map((t) => [t, 1])),
      lean: {},
      claimed: [],
      weights: said,
    };
  }
  // A mix walked past is every subject in, evenly.
  const mix: Record<string, number> = saidKeys.length === 0 ? Object.fromEntries(TOPICS.map((t) => [t, 1])) : said;
  const keys = Object.keys(mix);
  const highest = Math.max(...Object.values(mix));
  const share = (k: string) => (mix[k] ?? 0) / highest;
  const toldApart = keys.some((k) => share(k) <= APART);
  const shape: Shape = keys.length <= SPECIALIST_AT ? 'specialist' : keys.length >= GENERALIST_AT ? 'generalist' : 'curious';

  const strandsOffIn = (key: string): number => {
    let off = 0;
    for (const g of GENRES[key]) {
      if (genresOff.has(g.id)) { off += g.strands.length; continue; }
      off += g.strands.filter((s) => strandsOff.has(s.id)).length;
    }
    return off;
  };

  const claimed: string[] = [];
  const levels: Record<string, number> = {};
  for (const key of keys) {
    const atTop = share(key) >= TOP;
    const curated = strandsOffIn(key) > 0 && share(key) >= APART;
    const claim = loves.includes(key) || curated || (atTop && (toldApart || shape === 'specialist'));
    if (claim) claimed.push(key);
    levels[key] = claim ? 2 : 1;
  }

  const lean: Record<string, number> = {};
  for (const key of keys) {
    const subjectPruned = strandsOffIn(key) > 0;
    for (const g of GENRES[key] as Genre[]) {
      if (genresOff.has(g.id)) continue;
      const on = g.strands.filter((s) => !strandsOff.has(s.id));
      if (on.length < g.strands.length) {
        for (const s of on) lean[`strand:${s.id}`] = PICKED_STRAND;
      } else if (subjectPruned) {
        lean[`genre:${g.id}`] = KEPT_GENRE;
      }
    }
  }
  return { shape, levels, lean, claimed, weights: said };
}

/** The mix for the reader's [day]th day (0 the first): sharpened towards its top on the first three. */
export function weightsOn(reading: Pick<Reading, 'shape'>, day: number, weights: Record<string, number>): Record<string, number> {
  if (day < 0 || day >= FOCUS.length) return weights;
  const power = FOCUS[day];
  if (reading.shape === 'untold') {
    const keys = Object.keys(weights).length === 0 ? TOPICS : Object.keys(weights);
    return Object.fromEntries(keys.map((k) => [k, (Object.keys(weights).length === 0 ? 1 : weights[k]) * Math.pow(HOOKS[k] ?? 0.7, power)]));
  }
  if (Object.keys(weights).length === 0) return weights;
  return Object.fromEntries(Object.entries(weights).map(([k, v]) => [k, Math.pow(v, power)]));
}

// ── The measurement (AppState.measuredLevels, leanedWeights, taste) ──────

const LEVEL_SAMPLE = 8;
const LEVEL_FLOOR = 4;

/** A subject's level from its last eight judgements, once there are four. */
/** How far a liking moves the draw: a card liked by one point is dealt e to this times as often. */
export const TASTE_POWER = 12;
let power: number = TASTE_POWER;
/** The power as the remote document has it (`deal.serverTaste`, knobs.ts); 0 learns nothing. */
export function setTastePower(to: number): void {
  power = to;
}

/** What each gesture kept in the backup is worth (lib/data/score.dart). */
export const LIKED_POINTS = 2;
export const SAVED_POINTS = 2;
export const THROWN_POINTS = -2;

export function measuredLevels(judgements: JudgementJson[], bank: Bank, start: Record<string, number>): Record<string, number> {
  const out = { ...start };
  const recent = new Map<string, boolean[]>();
  for (let i = judgements.length - 1; i >= 0; i--) {
    const j = judgements[i];
    const card = j.p ? bank.byId.get(j.p) : undefined;
    if (!card) continue;
    const list = recent.get(card.topic) ?? [];
    if (list.length < LEVEL_SAMPLE) list.push(j.k);
    recent.set(card.topic, list);
  }
  for (const [topic, list] of recent) {
    if (list.length < LEVEL_FLOOR) continue;
    const share = list.filter(Boolean).length / list.length;
    out[topic] = share >= 0.75 ? 2 : share <= 0.4 ? 0 : 1;
  }
  return out;
}

// ── The trace, read ──────────────────────────────────────────────────────

/** Under this many timed cards, "long" and "short" mean nothing yet: the median of three is a coin. */
const DWELL_FLOOR = 5;
/** A card that held the reader this many times their median took; a read passed over in this fraction did not. */
const HELD = 1.6;
const PASSED = 0.55;

/** A card looked at within the last week: its strand is met again later, not tomorrow. */
export const RECENT_STRAND_DAYS = 7;

/** What a card's gestures in the trace say, in the backup's points (LIKED_POINTS and the rest). */
const TRACE_POINTS: Record<string, number> = { said: 1, share: 2, open: 1, xo: 1 };
/** Two openings of a card closer than this are one tap told twice. */
const ONE_TAP_MS = 5000;

export interface TraceReading {
  /** What the trace says of each card met, 0 for one met in silence: what the taste is learned from (taste.ts). */
  points: Map<string, number>;
  events: number;
  days: number;
  medianMs: number;
  /** The strands of the cards looked at in the last week, for the day to steer round. */
  recentStrands: Set<string>;
  /** Every card the trace shows the reader met, on the day or on a shelf, for the explorer to steer round. */
  met: Set<string>;
}

export function readTrace(days: Map<string, Event[]>, bank: Bank, now: number): TraceReading {
  const all: Event[] = [];
  for (const list of days.values()) all.push(...list);
  all.sort((a, b) => a.t - b.t);

  // How long a card usually holds this reader, so long and short are theirs.
  const dwell = all.filter((e) => e.e === 'next' && typeof e.ms === 'number' && e.ms > 0).map((e) => e.ms as number).sort((a, b) => a - b);
  const medianMs = dwell.length >= DWELL_FLOOR ? dwell[Math.floor(dwell.length / 2)] : 0;

  const recentStrands = new Set<string>();
  const met = new Set<string>();
  const weekAgo = now - RECENT_STRAND_DAYS * 86_400_000;
  for (const e of all) {
    if (!e.c) continue;
    const card = bank.byId.get(e.c);
    if (!card) continue;
    if (e.e === 'view' || e.e === 'open' || e.e === 'read' || e.e === 'seen' || e.e === 'next') met.add(card.id);
    if ((e.e === 'view' || e.e === 'next' || e.e === 'open' || e.e === 'read') && e.t >= weekAgo && card.strand) recentStrands.add(card.strand);
  }

  // The trace card by card: how each was held and what was done with it,
  // and the last word where a like or a throw was taken back.
  const points = new Map<string, number>();
  const verdict = new Map<string, number>();
  const opened = new Map<string, number>();
  for (const e of all) {
    if (!e.c || !bank.byId.has(e.c)) continue;
    const add = (by: number) => points.set(e.c as string, Math.max(-1, Math.min(2, (points.get(e.c as string) ?? 0) + by)));
    if (e.e === 'view' || e.e === 'next' || e.e === 'read') add(0);
    // A card opened from the ranking is said twice, once as a card opened
    // and once as the ranking's: one tap, one word for it.
    if (e.e === 'open' || e.e === 'xo') {
      const last = opened.get(e.c);
      opened.set(e.c, e.t);
      if (last === undefined || e.t - last > ONE_TAP_MS) add(TRACE_POINTS[e.e]);
    } else if (TRACE_POINTS[e.e]) add(TRACE_POINTS[e.e]);
    if (e.e === 'next' && typeof e.ms === 'number' && medianMs > 0) {
      const card = bank.byId.get(e.c) as Card;
      if (e.ms >= medianMs * HELD) add(1);
      else if (!asks(card) && e.ms <= medianMs * PASSED) add(-1);
    }
    if (e.e === 'like' || e.e === 'save') verdict.set(e.c, LIKED_POINTS);
    if (e.e === 'skip') verdict.set(e.c, THROWN_POINTS);
    if (e.e === 'unlike' || e.e === 'unskip' || e.e === 'unsave') verdict.set(e.c, 0);
  }
  for (const [id, v] of verdict) if (v !== 0) points.set(id, v);
  return { points, events: all.length, days: days.size, medianMs, recentStrands, met };
}

/** How many of the cards last met a day steers round: two days of five. */
export const LATELY = 10;

/** Cards thrown down in a day, or answers given and none right, that make it a bad one. */
const ROUGH_THROWS = 2;
const ROUGH_ANSWERS = 2;

/**
 * Whether the last day of the trace went badly: two cards thrown down and
 * not taken back, or two questions answered and none of them right. Not a
 * judgement on the reader: the day was dealt wrong, and the next makes up
 * for it.
 */
export function roughDay(days: Map<string, Event[]>): boolean {
  const last = [...days.keys()].sort().pop();
  if (!last) return false;
  const thrown = new Set<string>();
  let answers = 0, right = 0;
  for (const e of [...(days.get(last) ?? [])].sort((a, b) => a.t - b.t)) {
    if (e.e === 'skip' && e.c) thrown.add(e.c);
    if (e.e === 'unskip' && e.c) thrown.delete(e.c);
    if (e.e === 'ans' && typeof e.ok === 'boolean') {
      answers++;
      if (e.ok) right++;
    }
  }
  return thrown.size >= ROUGH_THROWS || (answers >= ROUGH_ANSWERS && right === 0);
}

// ── The whole ────────────────────────────────────────────────────────────

export function buildProfile(snapshot: Snapshot, activity: Map<string, Event[]>, presence: Presence, bank: Bank, now: number): Profile {
  const weightsSaid = snapshot.topicWeights ?? {};
  const genresOff = new Set(snapshot.genresOff ?? []);
  const strandsOff = new Set(snapshot.strandsOff ?? []);
  const reading = readOnboarding(weightsSaid, genresOff, strandsOff, snapshot.lovedTopics ?? []);
  // What the reader did with every card they met: the cards seen, in
  // silence unless the trace or the backup says otherwise.
  const traced = readTrace(activity, bank, now);
  const points = new Map<string, number>();
  for (const id of snapshot.seenIds ?? []) points.set(id, 0);
  const say = (id: string, by: number) => {
    const had = points.get(id) ?? 0;
    points.delete(id); // To the end: the latest gestures are the ones kept.
    points.set(id, had + by);
  };
  for (const [id, by] of traced.points) if (by !== 0 || !points.has(id)) say(id, by);
  const gesture = (ids: string[] | undefined, by: number) => {
    for (const id of new Set(ids ?? [])) if (Math.abs(points.get(id) ?? 0) < 2 || Math.sign(points.get(id) as number) !== Math.sign(by)) say(id, by);
  };
  gesture(snapshot.likedIds, LIKED_POINTS);
  gesture(snapshot.savedIds, SAVED_POINTS);
  gesture(snapshot.dislikedIds, THROWN_POINTS);
  const learned = learnTaste(points, bank, power);

  // The mix, leaned by each subject's liking (AppState.leanedWeights).
  const base = Object.keys(weightsSaid).length === 0 ? Object.fromEntries(TOPICS.map((t) => [t, 1])) : weightsSaid;
  // And a subject the reader loves twice, unless the wheel already says so
  // (Snapshot.lovesSeeded).
  const loves = snapshot.lovesSeeded === true ? [] : lovesIn(snapshot.lovedTopics ?? [], weightsSaid);
  const weights: Record<string, number> = {};
  for (const [k, v] of Object.entries(base)) {
    weights[k] = Math.max(0.02, Math.min(6, v * Math.exp(learned[`topic:${k}`] ?? 0) * (loves.includes(k) ? LOVE_LEAN : 1)));
  }

  // The taste: the onboarding's hand-picked strands, and what was learned on top.
  const taste: Record<string, number> = { ...reading.lean };
  for (const [trait, by] of Object.entries(learned)) {
    if (!trait.startsWith('topic:')) taste[trait] = (taste[trait] ?? 0) + by;
  }

  // The level: measured where there is something to measure, the reading's
  // start elsewhere, and what the reader said underneath both.
  const levels = measuredLevels(snapshot.judgements ?? [], bank, { ...reading.levels, ...(snapshot.topicLevels ?? {}) });

  const picked = snapshot.pickedTopics ?? [];
  const topics = new Set(picked.length ? picked : [...TOPICS, 'thinking']);
  topics.add('thinking');

  return {
    levels,
    taste,
    weights,
    mix: { ...weightsSaid },
    shape: reading.shape,
    claimed: reading.claimed,
    genresOff,
    strandsOff,
    topics,
    seen: new Set(snapshot.seenIds ?? []),
    answers: snapshot.answers ?? {},
    completedDates: snapshot.completedDates ?? [],
    streak: snapshot.streak ?? 0,
    lastCompletionDate: snapshot.lastCompletionDate,
    plus: presence.plus === true,
    tz: typeof presence.tz === 'number' ? presence.tz : 0,
    recentStrands: traced.recentStrands,
    met: traced.met,
    metStrands: metStrandsOf(bank, [...(snapshot.seenIds ?? []), ...traced.met]),
    lately: (snapshot.seenIds ?? []).slice(-LATELY).map((id) => bank.byId.get(id)).filter((c): c is Card => !!c),
    rough: roughDay(activity),
    place: placeFromJson(snapshot.place),
    signals: { events: traced.events, days: traced.days, medianMs: traced.medianMs },
  };
}

/** Which of the reader's days [date] is: 0 for the first, counted by the days finished before it. */
export function dayNumberOf(profile: Profile, date: string): number {
  return profile.completedDates.filter((d) => d < date).length;
}

/** The streak as a morning sees it: kept if yesterday was finished, else nothing to reward. */
export function streakOn(profile: Profile, date: string): number {
  const last = profile.lastCompletionDate;
  if (!last) return 0;
  const y = new Date(Date.parse(date + 'T00:00:00Z') - 86_400_000).toISOString().slice(0, 10);
  return last === y ? profile.streak : 0;
}

/** What came due by [date], oldest first, each as a fresh card of the same principle where one exists. */
export function reviewsDue(profile: Profile, bank: Bank, date: string): Card[] {
  const due = Object.entries(profile.answers)
    .filter(([, a]) => typeof a.d === 'string' && a.d <= date)
    .sort((a, b) => (a[1].d as string).localeCompare(b[1].d as string));
  const claimed = new Set<string>();
  const out: Card[] = [];
  for (const [id] of due) {
    const original = bank.byId.get(id);
    if (!original) continue;
    const pick = freshInstanceOf(original, claimed, profile, bank, date);
    // A card taken out of the deal — retired, or in quarantine — is not
    // brought back as a review; a sibling of its principle still can be.
    if (pick.disabled) continue;
    // Nor a card about a place to a reader who no longer lives there.
    if (isPlaceCard(pick) && placeFit(cardPlaceFromJson(pick.place), profile.place) === 'none') continue;
    claimed.add(pick.id);
    out.push(pick);
  }
  return out;
}

function freshInstanceOf(original: Card, claimed: Set<string>, profile: Profile, bank: Bank, date: string): Card {
  if (!original.principle || original.principle === 'none' || !graded(original)) return original;
  const siblings = bank.live
    .filter((p) => p.principle === original.principle && p.id !== original.id && !claimed.has(p.id) && !(p.id in profile.answers))
    .sort((a, b) => a.id.localeCompare(b.id));
  if (siblings.length === 0) return original;
  return siblings[seedOf(`${date}:${original.id}`) % siblings.length];
}

/** For the record and the debug section: the reading's shape, never its content. */
export function facts(profile: Profile): Record<string, unknown> {
  return {
    shape: profile.shape,
    claimed: profile.claimed.length,
    solid: Object.values(profile.levels).filter((l) => l >= 2).length,
    traits: Object.keys(profile.taste).length,
    events: profile.signals.events,
    days: profile.signals.days,
    medianMs: profile.signals.medianMs,
  };
}

export { genreOf };

/** The strands of the given cards, for what the reader has met. */
function metStrandsOf(bank: Bank, ids: Iterable<string>): Set<string> {
  const out = new Set<string>();
  for (const id of ids) {
    const strand = bank.byId.get(id)?.strand;
    if (strand) out.add(strand);
  }
  return out;
}
