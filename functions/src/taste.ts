// What a reader likes, learned from the cards they met.
//
// Every card met is one observation: what the reader did with it, from
// thrown down (-1) to loved (+1), and how much that says (a like says a lot,
// a card passed without a word very little). The liking of each trait — the
// subject, the genre, the strand, the hook, the mood and the rest — is what
// best explains all of them together (a ridge regression, solved exactly in
// the cards' own space, so it costs little however many traits there are).
//
// Counting each trait by itself, as it was done before, gave one like the
// same credit nine times over and believed it a ninth: a month in, the cards
// chosen for a reader pleased them no more than cards at random
// (functions/tools/taste_sim.mjs measures it). Together, a like on a card
// about black holes moves other cards about space a good deal, other
// "how it works" cards a little, and a reader who likes everything leans
// towards nothing.
//
// The phone has the same sums (learnTaste in lib/data/score.dart).

import { Bank, Card, traitsOf } from './bank.js';

/** How far each kind of trait can explain a liking, as a variance: what a card is about first, how it is told after. */
export const TRAIT_VARIANCE: Record<string, number> = {
  topic: 0.25, genre: 0.35, strand: 0.2, hook: 0.1, mood: 0.1, era: 0.03, region: 0.03, numeracy: 0.03, abstraction: 0.03,
};
/** The reader's own habit of liking, or of throwing: explained away, never a taste. */
const HABIT_VARIANCE = 1;
/** How much a card's points (score.dart's currency) are trusted: a like or a throw, a card held or passed over, a card met in silence. */
const NOISE_STRONG = 0.6;
const NOISE_WEAK = 1.8;
const NOISE_SILENT = 5;
/** The most cards learned from: the latest gestures, then the latest cards met. */
export const MOST_LEARNED = 240;

/** A card's traits with its subject among them. */
export const allTraits = (c: Card): string[] => [`topic:${c.topic}`, ...new Set(traitsOf(c))];

/**
 * What each trait of [cards] adds to how each of them did ([y]), all the
 * traits explained together, each card trusted by its [noise]: a ridge
 * regression, solved in the cards' own space (Cholesky).
 */
export function explain(cards: readonly Card[], y: readonly number[], noise: readonly number[]): Record<string, number> {
  const n = cards.length;
  const variance = (t: string): number => TRAIT_VARIANCE[t.slice(0, t.indexOf(':'))] ?? 0.03;
  const traits = cards.map(allTraits);
  const sets = traits.map((t) => new Set(t));
  // The cards against each other: what two of them share, by how much it can explain.
  const l: Float64Array[] = [];
  for (let i = 0; i < n; i++) {
    const row = new Float64Array(i + 1);
    for (let j = 0; j <= i; j++) {
      let k = HABIT_VARIANCE;
      for (const t of traits[i]) if (sets[j].has(t)) k += variance(t);
      // Cholesky as it goes.
      const other = i === j ? row : l[j];
      for (let m = 0; m < j; m++) k -= row[m] * other[m];
      row[j] = i === j ? Math.sqrt(Math.max(1e-9, k + noise[i])) : k / other[j];
    }
    l.push(row);
  }
  const a = new Float64Array(n);
  for (let i = 0; i < n; i++) {
    let v = y[i];
    for (let m = 0; m < i; m++) v -= l[i][m] * a[m];
    a[i] = v / l[i][i];
  }
  for (let i = n - 1; i >= 0; i--) {
    let v = a[i];
    for (let m = i + 1; m < n; m++) v -= l[m][i] * a[m];
    a[i] = v / l[i][i];
  }
  const out: Record<string, number> = {};
  for (let i = 0; i < n; i++) for (const t of traits[i]) out[t] = (out[t] ?? 0) + a[i] * variance(t);
  return out;
}

/** The liking of every trait of the cards in [points] (card id to what its gestures came to, 0 for one met in silence), times [power]. */
export function learnTaste(points: ReadonlyMap<string, number>, bank: Bank, power: number): Record<string, number> {
  const strong: [Card, number][] = [];
  const silent: [Card, number][] = [];
  for (const [id, pts] of points) {
    const card = bank.byId.get(id);
    if (!card) continue;
    (pts === 0 ? silent : strong).push([card, pts]);
  }
  if (strong.length === 0 || power <= 0) return {};
  const told = strong.slice(-MOST_LEARNED);
  const room = MOST_LEARNED - told.length;
  const seen = [...(room > 0 ? silent.slice(-room) : []), ...told];
  const learned = explain(
    seen.map(([c]) => c),
    seen.map(([, p]) => Math.max(-1, Math.min(1, p / 2))),
    seen.map(([, p]) => (p === 0 ? NOISE_SILENT : Math.abs(p) >= 2 ? NOISE_STRONG : NOISE_WEAK)),
  );
  return Object.fromEntries(Object.entries(learned).map(([t, by]) => [t, power * by]));
}
