// The numbers the server keeps to, and its one switch, set from the same
// remote document the phones read (remote/app.json, published with the site
// at astutetheapp.com/remote/config.json): so many questions to Claude a day
// on each plan, what all the AI may spend in a day and a month, the
// characters the voice may read, the gifts one network address may open in
// a month, and whether the calls that spend money need App Check. Each is
// declared here with the value the server keeps without a document and the
// range it takes; tool/remote/parts/server_knobs.json lists the same, the
// checker holds every document to that list, and knobs.test.ts holds this
// table to it.
//
// The document is read as the phones read it: its small note first, at most
// every ten minutes, and the document itself only when the note names
// another. The deploy carries the document as it was (data/remote.json,
// copied by `npm run data`), so a server that cannot reach the site keeps
// that one, and a server with neither keeps the values here. A number the
// document gives out of its range, or not as a whole number, is not taken:
// that number keeps its value here, and every other is read as given. The
// phones skip these names, as they skip every knob they do not read.

import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

import {
  BOOK_AUDIO_MONTH_CHARS,
  DAY_BUDGET_USD,
  LISTEN_CARDS_PER_DAY,
  LISTEN_DAY_CHARS,
  LISTEN_MONTH_CHARS,
  MONTH_BUDGET_USD,
  VOICE_FREE_PER_DAY,
  VOICE_MONTH_CHARS,
  VOICE_PLUS_PER_DAY,
  VOICE_TRIAL_PER_DAY,
} from './limits.js';
import { BEST_WEIGHT, DRAWN_WEIGHT, GOOD_WEIGHT, RULES } from './deal.js';
import { SUBJECT_PICTURES, type SubjectPictures } from './newsPicture.js';
import { TASTE_POWER } from './profile.js';
import { type SayKeys, sayKeysOf } from './says.js';

/** A number the server tunes by: what it keeps without a document, and the range a document may set. */
export interface Tunable {
  default: number;
  min: number;
  max: number;
}

/**
 * The server's numbers. The plans, as the server tells them apart
 * (plan.ts): "trial" is the gift, the store's free trial, a friend's week,
 * and an account that says it holds Astute+ with nothing to show for it;
 * "plus" is Astute+ paid for.
 */
export const TUNABLES = {
  /** What all the AI may spend in a UTC day, in US cents: past it the answers say they are back tomorrow. */
  'ai.dayCents': { default: Math.round(DAY_BUDGET_USD * 100), min: 0, max: 100_000 },
  /** What all the AI may spend in a calendar month (UTC), in US cents. */
  'ai.monthCents': { default: Math.round(MONTH_BUDGET_USD * 100), min: 0, max: 1_000_000 },
  /** Questions to Claude a day, Go deeper's and the coach's together, for an account on a trial. */
  'ai.trialPerDay': { default: 10, min: 0, max: 200 },
  /** The same for an account on Astute+ paid for. */
  'ai.plusPerDay': { default: 30, min: 0, max: 500 },
  /** The same for every account on one network address together, whatever their plans. */
  'ai.perAddressDay': { default: 100, min: 0, max: 100_000 },
  /** Characters Listen may have read aloud in a UTC day, for everybody. */
  'listen.dayChars': { default: LISTEN_DAY_CHARS, min: 0, max: 10_000_000 },
  /** Characters Listen may have read aloud in a calendar month: within what the voice's plan holds (Google's free million a month, limits.ts). */
  'listen.monthChars': { default: LISTEN_MONTH_CHARS, min: 0, max: 100_000_000 },
  /** Cards one account on a trial may hear in a day: the day's five. */
  'listen.trialCardsPerDay': { default: 5, min: 1, max: 50 },
  /** Cards one account on Astute+ may hear in a day: today's, tomorrow's and a few more. */
  'listen.plusCardsPerDay': { default: LISTEN_CARDS_PER_DAY, min: 1, max: 100 },
  /** Characters the books may have read aloud in a calendar month: within what the voice's plan holds (Google's free million a month, limits.ts). */
  'books.monthChars': { default: BOOK_AUDIO_MONTH_CHARS, min: 0, max: 100_000_000 },
  /** Parts of books one account on the free plan may ask to hear in a day: the week's books and some first parts. */
  'books.freePartsPerDay': { default: 12, min: 0, max: 200 },
  /** The same on a trial. */
  'books.trialPartsPerDay': { default: 24, min: 0, max: 500 },
  /** The same on Astute+. */
  'books.plusPartsPerDay': { default: 60, min: 0, max: 1000 },
  /** Characters the news and the courses may have read aloud in a calendar month (voice.ts): within what the voice's plan holds (Google's free million a month, limits.ts). */
  'voice.monthChars': { default: VOICE_MONTH_CHARS, min: 0, max: 100_000_000 },
  /** Clips of the news and the courses an account on the free plan may ask to hear in a day. */
  'voice.freePerDay': { default: VOICE_FREE_PER_DAY, min: 0, max: 500 },
  /** The same on a trial. */
  'voice.trialPerDay': { default: VOICE_TRIAL_PER_DAY, min: 0, max: 1000 },
  /** The same on Astute+. */
  'voice.plusPerDay': { default: VOICE_PLUS_PER_DAY, min: 0, max: 2000 },
  /** Fewer stories than this in the morning's paper, and the next hours' runs add to it, three runs a day in all (newsMorning); 1, only an empty one is tried again. */
  'news.least': { default: 5, min: 1, max: 8 },
  /** New characters read aloud in a day, Listen and books together, for every account on one network address. */
  'audio.perAddressDayChars': { default: 30_000, min: 0, max: 10_000_000 },
  /** Gifts the server opens in a calendar month for accounts first seen on one network address. */
  'gift.perAddressMonth': { default: 5, min: 0, max: 10_000 },
  /** How far a reader's liking moves the draw of their own cards (taste.ts), as the phone's `deal.taste` is on the phone: 0 learns nothing. */
  'deal.serverTaste': { default: TASTE_POWER, min: 0, max: 30 },
  /** How many times more one of the best cards, a good one and a drawn one of them are dealt (deal.ts), as the phone's `deal.best`, `deal.good` and `deal.drawn`. */
  'deal.serverBest': { default: BEST_WEIGHT, min: 1, max: 60 },
  'deal.serverGood': { default: GOOD_WEIGHT, min: 1, max: 60 },
  'deal.serverDrawn': { default: DRAWN_WEIGHT, min: 1, max: 10 },
  /** How many of a day's five are loved cards past the first week, while the mix holds one unread; 0 deals them as the draw brings them. */
  'deal.serverLoved': { default: RULES.loved, min: 0, max: 5 },
  /** Over how many days the last good cards of a mix are spread, so they thin out and never stop at once; 0 deals them while there are any. */
  'deal.serverPace': { default: RULES.pace, min: 0, max: 60 },
  /** One day in how many has a card nobody has judged yet, for readers to judge (crowd.ts); 0, never. */
  'deal.serverTrialEvery': { default: RULES.trialEvery, min: 0, max: 60 },
  /** More than this many days away make the next one a day of coming back: a loved card more, nothing hard; 0, never. */
  'deal.serverAway': { default: RULES.away, min: 0, max: 60 },
  /** How far a card like the day's others, and the last days', waits its turn, in percent; 0, not at all. */
  'deal.serverVariety': { default: RULES.variety, min: 0, max: 300 },
} as const satisfies Record<string, Tunable>;

export type TunableName = keyof typeof TUNABLES;

/** The server's switches: plain on or off, with no audience, since the server has no phone to aim at. */
export const SWITCHES = {
  /** The calls that spend money or give Astute+ refuse a phone App Check has not vouched for. */
  'appCheck.enforce': { default: false },
  /** A good card always comes before one nobody has judged (deal.ts); off, it only weighs more. */
  'deal.serverGoodFirst': { default: RULES.goodFirst },
  /** Every clip read by ElevenLabs (with ELEVENLABS_API_KEY) in place of Google Cloud Text-to-Speech (tts.ts), as it was. */
  'audio.elevenlabs': { default: false },
} as const satisfies Record<string, { default: boolean }>;

export type SwitchName = keyof typeof SWITCHES;

function whole(v: unknown): v is number {
  return typeof v === 'number' && Number.isInteger(v);
}

/** The server's own photographs by subject, with those [set] in the document
 * in place of a subject's: a list with anything but titles is not taken. */
function photosOf(set: unknown): SubjectPictures {
  if (!set || typeof set !== 'object') return SUBJECT_PICTURES;
  const good = Object.entries(set).filter(
    ([topic, titles]) =>
      topic in SUBJECT_PICTURES &&
      Array.isArray(titles) &&
      titles.length > 0 &&
      titles.length <= 8 &&
      titles.every((t) => typeof t === 'string' && t.trim() !== '' && t.length <= 120),
  );
  const trimmed = good.map(([topic, titles]) => [topic, (titles as string[]).map((title) => title.trim())]);
  return { ...SUBJECT_PICTURES, ...Object.fromEntries(trimmed) };
}

/** The knobs as one document sets them. */
export class Knobs {
  private constructor(
    private readonly numbers: ReadonlyMap<string, number>,
    private readonly switches: ReadonlyMap<string, boolean>,
    /** What the document asks readers to answer in front of everybody, by key (says.ts). */
    readonly says: SayKeys,
    /**
     * How many parts of any book everybody hears: the app's own number of
     * the parts everybody reads (`books.freeParts`, lib/data/books.dart),
     * followed here, so that raising it is one number and not two.
     */
    readonly freeParts: number,
    /**
     * What a story of the news without a photograph of its own is shown by,
     * a subject at a time: titles of English Wikipedia's articles, tried in
     * order (`news.photos`; newsPicture.ts has the server's own).
     */
    readonly photos: SubjectPictures,
    /** The document's own name (its hash), or null for none. */
    readonly hash: string | null,
  ) {}

  /** Every knob as declared here: no document at all. */
  static readonly built = new Knobs(new Map(), new Map(), new Map(), 1, SUBJECT_PICTURES, null);

  number(name: TunableName): number {
    return this.numbers.get(name) ?? TUNABLES[name].default;
  }

  on(name: SwitchName): boolean {
    return this.switches.get(name) ?? SWITCHES[name].default;
  }

  /**
   * What [doc], a remote document, sets: of its app part's tunables, those
   * the server reads, as whole numbers in their range; of its flags, the
   * server's switches given as true or false, or as {"on": …} without an
   * audience. Anything else is passed over, a knob at a time.
   */
  static of(doc: unknown): Knobs {
    const d = (doc ?? {}) as { hash?: unknown; app?: { tunables?: unknown; flags?: unknown } | null };
    const app = d.app && typeof d.app === 'object' ? d.app : {};
    const numbers = new Map<string, number>();
    const tunables = app.tunables && typeof app.tunables === 'object' ? (app.tunables as Record<string, unknown>) : {};
    for (const [name, spec] of Object.entries(TUNABLES) as [TunableName, Tunable][]) {
      const v = tunables[name];
      if (whole(v) && v >= spec.min && v <= spec.max) numbers.set(name, v);
    }
    const switches = new Map<string, boolean>();
    const flags = app.flags && typeof app.flags === 'object' ? (app.flags as Record<string, unknown>) : {};
    for (const name of Object.keys(SWITCHES)) {
      const v = flags[name];
      if (typeof v === 'boolean') switches.set(name, v);
      else if (v && typeof v === 'object' && !('audience' in v) && typeof (v as { on?: unknown }).on === 'boolean') {
        switches.set(name, (v as { on: boolean }).on);
      }
    }
    const parts = tunables['books.freeParts'];
    const freeParts = whole(parts) && parts >= 1 && parts <= 8 ? parts : 1;
    return new Knobs(numbers, switches, sayKeysOf(doc), freeParts, photosOf(tunables['news.photos']), typeof d.hash === 'string' ? d.hash : null);
  }
}

/** Where the document is published, and the note that names it: the phones' own (lib/remote/remote.dart). */
export const REMOTE_URL = 'https://astutetheapp.com/remote/config.json';
export const REMOTE_VERSION_URL = 'https://astutetheapp.com/remote/version.json';

/** How long the knobs in hand are trusted before the note is asked again. */
export const FRESH_MS = 10 * 60 * 1000;

/** Where the functions find the document they were deployed with. */
const BUNDLED = join(dirname(fileURLToPath(import.meta.url)), '..', 'data', 'remote.json');

/** The document the deploy carries, or no knobs at all when it carries none. */
export function bundledKnobs(path: string = BUNDLED): Knobs {
  try {
    return Knobs.of(JSON.parse(readFileSync(path, 'utf8')));
  } catch {
    return Knobs.built;
  }
}

/**
 * The knobs, kept current: the document in hand until [FRESH_MS] have gone,
 * then the note asked, and the document fetched only when the note names
 * another. A site that does not answer, or a document that is not one,
 * leaves the knobs in hand as they were.
 */
export function knobsReader(
  fetcher: typeof fetch = fetch,
  start: () => Knobs = bundledKnobs,
  now: () => number = Date.now,
): () => Promise<Knobs> {
  let current: Knobs | null = null;
  let checkedAt = Number.NEGATIVE_INFINITY;
  return async () => {
    current ??= start();
    const at = now();
    if (at - checkedAt < FRESH_MS) return current;
    checkedAt = at;
    try {
      const note = await fetcher(REMOTE_VERSION_URL);
      if (!note.ok) return current;
      const { hash } = (await note.json()) as { hash?: unknown };
      if (typeof hash !== 'string' || hash === current.hash) return current;
      const body = await fetcher(REMOTE_URL);
      if (!body.ok) return current;
      const doc = (await body.json()) as { hash?: unknown };
      // A document whose name is not the one the note gave is a cache on the
      // way still holding the last: taken next time.
      if (doc?.hash !== hash) return current;
      current = Knobs.of(doc);
    } catch {
      // The document in hand stands.
    }
    return current;
  };
}
