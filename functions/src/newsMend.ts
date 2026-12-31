/**
 * A news story mended by cutting, with no model asked: its long parts
 * brought to length by whole sentences, and the words the checker turned
 * back taken out where they stand.
 *
 * Sent back to the writer, a story came back as another story: it lost one
 * fault and gained the next, and a length it cannot count was over again.
 * On 31 December 2026 two stories of eight were printed: most of the others
 * were turned back for something they did not say, or for one sentence they
 * could do without.
 */

import type { NewsCard } from './news.js';

/** The longest a story's parts may be, in characters (its answer, in words). */
export const LENGTHS = {
  headline: 72,
  summary: 110,
  point: 120,
  who: 28,
  view: 150,
  simply: 220,
  when: 12,
  step: 110,
  label: 24,
  figure: 9,
  panel: 140,
  thenHeadline: 56,
  thenLine: 120,
  answer: { least: 30, most: 55 },
} as const;

export const words = (s: string): number => s.split(/\s+/).filter(Boolean).length;

/** A fault in a story: its own words, the parts they stand in, and why. */
export interface Fault {
  words: string;
  at: string[];
  why: string;
}

// ── Where a story says a thing ──────────────────────────────────────────

/** A story's parts that hold facts, by name, as the checker reads them. */
export function partsOf(card: NewsCard): Array<{ name: string; text: string }> {
  const s = card.scene;
  return [
    { name: 'headline', text: s.headline },
    { name: 'summary', text: s.summary },
    ...s.points.map((text, i) => ({ name: `points[${i}]`, text })),
    ...s.sides.map((x, i) => ({ name: `sides[${i}]`, text: `${x.who}: ${x.view}` })),
    { name: 'simply', text: s.simply ?? '' },
    ...(s.context ?? []).map((x, i) => ({ name: `context[${i}]`, text: `${x.when}: ${x.text}` })),
    { name: 'question', text: card.question },
    { name: 'answer', text: card.answer },
    ...s.panels.map((x, i) => ({ name: `panels[${i}]`, text: `${x.figure ?? ''} ${x.text}` })),
    ...(s.then ? [{ name: 'then', text: `${s.then.year}: ${s.then.headline}. ${s.then.line}` }] : []),
  ].filter((p) => p.text.trim());
}

/** [text] as its bare words, so that a quote with other dashes, capitals or
 * inverted commas is still the same words. */
const bare = (text: string): string[] =>
  text
    .normalize('NFKD')
    .replace(/\p{M}/gu, '')
    .replace(/[’‘]/g, "'")
    .toLowerCase()
    .match(/[\p{L}\p{N}]+(?:[.,'][\p{L}\p{N}]+)*/gu) ?? [];

const run = (list: string[]): string => ` ${list.join(' ')} `;

/** How much of a quote must be found where it is not found word for word: a
 * word left out or changed by the checker's copying hand. */
const NEAR = 0.8;

function near(text: string[], quote: string[]): number {
  if (quote.length < 4) return 0;
  const own = new Set(text);
  return quote.filter((w) => own.has(w)).length / quote.length;
}

/** The parts of [card] where [quote] stands: every one that has it word for
 * word, else the one that has nearly all of it. None when the story does
 * not say it. */
export function placesOf(card: NewsCard, quote: string): string[] {
  const q = bare(quote);
  if (!q.length) return [];
  const parts = partsOf(card).map((p) => ({ name: p.name, words: bare(p.text) }));
  const same = parts.filter((p) => run(p.words).includes(run(q)));
  if (same.length) return same.map((p) => p.name);
  let best = '';
  let most = 0;
  for (const p of parts) {
    const share = near(p.words, q);
    if (share > most) [best, most] = [p.name, share];
  }
  return most >= NEAR ? [best] : [];
}

// ── Sentences ───────────────────────────────────────────────────────────

const SENTENCES = new Intl.Segmenter('en-GB', { granularity: 'sentence' });

/** A full stop that ends no sentence: a title, a month cut short, initials. */
const OPEN_STOP =
  /(?:^|[\s("'“‘])(?:Mr|Mrs|Ms|Dr|Prof|St|Sen|Rep|Gen|Gov|Lt|Sgt|Col|Capt|No|vs|Jr|Sr|Inc|Ltd|Co|Corp|Jan|Feb|Mar|Apr|Jun|Jul|Aug|Sept?|Oct|Nov|Dec|\p{Lu}(?:\.\p{Lu})*)\.$/u;

/** [text], a sentence at a time. */
export function sentencesOf(text: string): string[] {
  const out: string[] = [];
  let open = '';
  for (const { segment } of SENTENCES.segment(text)) {
    open += segment;
    if (OPEN_STOP.test(open.trimEnd())) continue;
    out.push(open.trim());
    open = '';
  }
  out.push(open.trim());
  return out.filter(Boolean);
}

// ── To length ───────────────────────────────────────────────────────────

/** [text] with whole sentences left off its end until it [fits]; as it came
 * when no such cut does. */
function shorter(text: string, fits: (t: string) => boolean): string {
  if (fits(text)) return text;
  const all = sentencesOf(text);
  for (let n = all.length - 1; n > 0; n--) {
    const cut = all.slice(0, n).join(' ');
    if (fits(cut)) return cut;
  }
  return text;
}

/** [card] with everything over its length or its count brought to it, where
 * leaving something off does it: whole sentences, a third side, a fifth
 * point. [slack] is the share a length may run over (cardProblems). What
 * only new words would mend stays as it is, for the writer. */
export function fitted(card: NewsCard, slack = 0): NewsCard {
  const c = structuredClone(card);
  const s = c.scene;
  const room = (max: number): number => Math.floor(max * (1 + slack));
  const within = (text: string, max: number): string => shorter(text, (t) => [...t].length <= room(max));
  const { least, most } = LENGTHS.answer;
  c.answer = shorter(c.answer, (t) => words(t) >= least && words(t) <= room(most));
  c.keywords = c.keywords.filter((k) => words(k) <= 4);
  s.summary = within(s.summary, LENGTHS.summary);
  s.points = s.points.slice(0, 4).map((p) => within(p, LENGTHS.point));
  // The two main sides, as the writer was asked for them; one alone is none.
  s.sides = s.sides.length < 2 ? [] : s.sides.slice(0, 2).map((x) => ({ who: x.who, view: within(x.view, LENGTHS.view) }));
  if (s.simply) s.simply = within(s.simply, LENGTHS.simply);
  // The last steps are the ones that led here.
  if (s.context) s.context = s.context.slice(-4).map((x) => ({ when: x.when, text: within(x.text, LENGTHS.step) }));
  s.panels = s.panels.slice(0, 3);
  if (s.panels.length === 3) delete s.then;
  if (s.then) s.then.line = within(s.then.line, LENGTHS.thenLine);
  let figures = 0;
  for (const panel of s.panels) {
    panel.text = within(panel.text, LENGTHS.panel);
    if (!panel.figure) continue;
    if ([...panel.figure].length > LENGTHS.figure || !/\d/.test(panel.figure) || figures === 2) delete panel.figure;
    else figures++;
  }
  return c;
}

// ── The faults cut out ──────────────────────────────────────────────────

/** How a sentence opens when it leans on the one before it. */
const LEANS =
  /^(?:it|its|this|that|these|those|they|their|he|she|his|her|both|such|but|and|so|yet|then|instead|also|however|still|there|another|other|others|neither|each|the same|(?:in|on|at|by|for|to|with|after|before|since) (?:it|this|that|these|those|them|him|her))\b/i;

/** Whether [text] says [quote], or is a piece of it. */
function says(text: string, quote: string[]): boolean {
  const own = bare(text);
  if (!own.length || !quote.length) return false;
  return run(own).includes(run(quote)) || (own.length >= 3 && run(quote).includes(run(own))) || near(own, quote) >= NEAR;
}

/** [text] without its sentences that say [quote], nor those after them that
 * lean on them. Null when it cannot be done: fewer than [least] words would
 * be left, or the quote runs across two sentences; or, with [opening], when
 * the first sentence is the one at fault, and the rest hangs from it. */
function without(text: string, quote: string[], least: number, opening = false): string | null {
  const all = sentencesOf(text);
  const bad = all.map((x) => says(x, quote));
  if (!bad.includes(true)) return says(text, quote) ? null : text;
  if (opening && bad[0]) return null;
  const kept: string[] = [];
  let gone = false;
  all.forEach((sentence, i) => {
    gone = bad[i] || (gone && LEANS.test(sentence));
    if (!gone) kept.push(sentence);
  });
  const left = kept.join(' ');
  return words(left) >= least ? left : null;
}

/** [card] with the words of [faults] cut out where they stand: a point, a
 * step, both sides, the simple telling, or a sentence of a longer part. It
 * only gets shorter, so it says nothing that was not checked. Null when the
 * story cannot do without them: they are in its headline, its question or
 * its past case, or too little would be left. */
export function cutOut(card: NewsCard, faults: readonly Fault[]): NewsCard | null {
  const c = structuredClone(card);
  const s = c.scene;
  const points = new Set<number>();
  const steps = new Set<number>();
  for (const fault of faults) {
    const quote = bare(fault.words);
    for (const place of fault.at) {
      const [, part, n] = /^([a-z]+)(?:\[(\d+)\])?$/.exec(place) ?? [];
      const i = Number(n);
      if (part === 'points') points.add(i);
      else if (part === 'context') steps.add(i);
      else if (part === 'sides') s.sides = [];
      // A story with no simple telling shows its answer there.
      else if (part === 'simply') s.simply = without(s.simply ?? '', quote, 8, true) ?? '';
      else if (part === 'summary') {
        const left = without(s.summary, quote, 4);
        if (left === null) return null;
        s.summary = left;
      } else if (part === 'answer') {
        const left = without(c.answer, quote, 24, true);
        if (left === null) return null;
        c.answer = left;
      } else if (part === 'panels') {
        const left = without(s.panels[i].text, quote, 4);
        if (left === null) return null;
        s.panels[i].text = left;
      } else return null;
    }
    // The number a panel sets large goes with the words that gave it.
    for (const panel of s.panels) {
      const figure = bare(panel.figure ?? '');
      if (figure.length && run(quote).includes(run(figure))) delete panel.figure;
    }
  }
  if (s.points.length - points.size < 2) return null;
  s.points = s.points.filter((_, i) => !points.has(i));
  if (s.context) s.context = s.context.filter((_, i) => !steps.has(i));
  return JSON.stringify(c) === JSON.stringify(card) ? null : c;
}
