// Astute's server: what it does for a reader, and when.
//
// What it does, in europe-west1, where the readers are:
//
// - `dealDay` (callable): a phone asks for its day and gets it, dealt from
//   the reader's profile and written to readers/{uid}/days/{date}, so the
//   next open reads it in one document. The evening before, the phone asks
//   for tomorrow, so the morning is instant.
// - `nightly` (every hour): for every reader here in the last fortnight,
//   their local today — and from the late afternoon their tomorrow — dealt
//   if not yet, Explore's shelf of their own refreshed once a day, and the
//   trace older than the profile reads cleared. So a reader who never asks
//   still finds the day waiting. Once a day it also clears the same of the
//   readers who stopped coming (serve.ts, pruneLapsed).
// - `buildExplore` (every hour, at :05): Explore as everybody sees it, from
//   the counts, written to explore/latest. Hourly for the crowd under the
//   top list and today's shelf, which turn with the UTC day.
// - `search` (callable): the whole pool asked a question, so a phone need
//   not hold it; a card about a place answers only a reader who lives there.
// - `onReaderDeleted`: when a reader deletes their account and the phone
//   removes readers/{uid}, everything under it — the trace, the days, the
//   profile, the shelf, the reports — their presence and their
//   invitations go with it.
// - `scorecard` (every day, 04:20 UTC): how every card does with the
//   readers, added up from the trace and the reports (scorecard.ts). Cards
//   enough readers say are untrue go into quarantine, and everything above
//   deals around them until somebody has checked them.
// - `cardStats` (HTTPS GET): the scorecard as JSON, numbers per card and
//   nothing about who, for the tools that write and re-check cards.
// - `askCard` (callable, Astute+): a question about a card answered by
//   Claude (ask.ts): the card said simply, its two sides, the reader's own
//   reasoning looked at, or their question answered; so many a day.
// - `playDaily` (callable): a play of Today's five or a subject's three,
//   judged here and added once to the counts of everybody who played the
//   same cards that day (daily.ts), which the phone shows on the result.
// - `sayDaily` (callable): where a reader stands on a claim of the day, or
//   what they guessed, added once to what everybody said (says.ts), which
//   the card shows the moment they have confirmed.
// - `listenCard` (callable): a card of the reader's day read aloud by
//   Google Cloud Text-to-Speech (tts.ts; ElevenLabs while the server switch
//   `audio.elevenlabs` is on) (listen.ts): its question and its answer as two clips in
//   Storage, made once for everybody and kept under the hash of their
//   words. The first card of a day for everyone, the rest for Astute+.
// - `listenAhead` (twice a day, 03:35 and 18:35 UTC): the next days' cards
//   of the readers who listen, made before they ask, so playing is instant.
// - `countStep` (HTTPS POST): one of the first run's steps — a first
//   open, the welcome left for the first run's questions, each page of
//   those come up, the first run finished, a first card turned over, a
//   first day finished, a return the next day — added to that day's total
//   (steps.ts). Sent with nothing that says
//   who, not even the account, and kept as a number per step per day.
// - `voiceClip` (callable): a story of the news, a desk's stories, the
//   week's briefing or a lesson of a course read aloud (Google Cloud
//   Text-to-Speech, tts.ts, or ElevenLabs with `audio.elevenlabs` on), by
//   their ids, never their words (voice.ts); so many a day by plan.
//   Long ones a minute at a time: a phone asks part by part as it plays,
//   so nothing past where the listener stops is read.
// - `voiceAhead` (06:40 to 10:40, Rome time): the first minute of each of
//   the morning's stories, made before anyone asks.
// - `bookClip` (callable): a part of a book's summary read aloud by the
//   same voice (books.ts), one clip a part in Storage, made once for
//   everybody and kept under the hash of its words. The week's free book and
//   the first part of any book for everyone, the rest for Astute+.
// - `inviteState` and `redeemInvite` (callable): Invita un amico
//   (invite.ts). A reader's code, made when they first send it; a friend's
//   code used, on an account that is new and never held Astute+; and, once
//   that friend has finished a first day, a week of Astute+ each, given
//   through RevenueCat with REVENUECAT_SECRET_KEY. Without the key both
//   answer `{ none: 'unconfigured' }` and the phones hide the invitation.
//
// Every call to the model (the news, the questions, the coach's notes) is
// held to one budget, so much a month and so much a day (the knobs
// `ai.monthCents` and `ai.dayCents`, knobs.ts), counted in ai/spend-{month}
// and ai/spend-{day} (budget.ts): once either is spent, nothing asks the
// model until it turns. What the voice reads is held to characters the same
// way, in listenSpend/{month} and listenSpend/{day}, and the books read aloud
// to their own month, in bookSpend/{month}.
//
// And every call that spends money is held to the reader's plan as the
// server knows it, not as the phone says it (plan.ts: RevenueCat asked, the
// gift's window opened once): so many questions, cards and parts a day for
// each plan, and for each network address whatever accounts it signs in
// with (meter.ts, address.ts, which keeps only a salted hash of the
// address). The numbers are knobs in the remote document the phones read,
// so the owner changes them without a deploy. Once `appCheck.enforce` is
// on, those calls also refuse a phone App Check has not vouched for. See
// docs/COSTS.md.
//
// The rules (firestore.rules) let no phone write a day, a profile,
// Explore or the day's games' counts: what the server dealt is what the
// server dealt, and what it counted is what it judged.

import { fetchWiki, subjectPicture } from './newsPicture.js';
import Anthropic from '@anthropic-ai/sdk';
import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import { defineSecret } from 'firebase-functions/params';
import { setGlobalOptions } from 'firebase-functions/v2';
import { type CallableRequest, HttpsError, onCall, onRequest } from 'firebase-functions/v2/https';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { onDocumentDeleted } from 'firebase-functions/v2/firestore';
import { logger } from 'firebase-functions';

import { type Headers, Window, callerAddress, firestoreSalts, memorySalts, type Where, whereFrom } from './address.js';
import { ALL_PER_DAY, MODEL, answer as answerAsk, askWorst, cacheKey, readAsk, sharedAsk } from './ask.js';
import { Bank, type Card, currentBank, dateKey, localDate, parseDate, shiftDate } from './bank.js';
import { BOOK_MODEL_ID, type BookShelf, firestoreBookLedger, hearBook, readBookAsk, siteLibrary, storageBookShelf } from './books.js';
import { type NewsStory, type VoicePlan, currentLessons, hearVoice, makeAhead as makeVoiceAhead, readVoiceAsk } from './voice.js';
import { BudgetSpent, type Spent, firestoreLedger, spendDay, withinBudget, type Usage } from './budget.js';
import { type Knobs, knobsReader } from './knobs.js';
import { type Allowance, addressGate, firestoreMeter, pruneCounts } from './meter.js';
import { type Plan, firestorePlans, planOf, revenueCatCustomers } from './plan.js';
import { coachNote, coachWorst, readCoach } from './coach.js';
import { countPlay, readPlay } from './daily.js';
import { countSay, readSay } from './says.js';
import { STEPS_PER_ADDRESS_HOUR, countStep as addStep, readStep } from './steps.js';
import { backupHasADay, inviteState as invitesOf, redeem as redeemCode, storeFor, type Reader } from './invite.js';
import { Tallies, buildGlobalExplore, CLOSED_AFTER, MONTH_DAYS } from './explore.js';
import {
  AHEAD_DAYS,
  type Ahead,
  type Shelf,
  MODEL_ID,
  type Voice,
  aheadCards,
  configured,
  elevenLabs,
  firestoreCharLedger,
  firestoreClaims,
  listenTo,
  makeAhead,
  readListen,
  storageShelf,
} from './listen.js';
import { ENABLE_URL, GOOGLE_VOICE, type GoogleLog, adcToken, googleVoice } from './tts.js';
import { NEWS_LATEST_DAYS, NEWS_MODEL, added, askModel, fetchText, makePaper, type NewsCard } from './news.js';
import { search as searchBank } from './search.js';
import { type Presence, setTastePower } from './profile.js';
import { currentCrowd } from './crowd.js';
import { setCrowd, setMarkWeights, setQuality, setRules } from './deal.js';
import { ACTIVE_DAYS, askableDate, datesToPrepare, forgetReader, hourFor, pruneLapsed, pruneReader, readPlace, readReader, serveDay, serveExplore } from './serve.js';
import { currentWithheld, runScorecard, withheld } from './scorecard.js';

initializeApp();
setGlobalOptions({ region: 'europe-west1', maxInstances: 20, memory: '512MiB' });

const db = getFirestore();

// The bank the dealer deals from: the newest, less the cards in quarantine
// (scorecard.ts), built again only when either changes.
let dealing: { bank: Bank; ids: ReadonlySet<string>; out: Bank } | null = null;

async function dealingBank(): Promise<Bank> {
  const [bank, ids, tuned] = await Promise.all([currentBank(), currentWithheld(db), knobs()]);
  const crowd = await currentCrowd(db, bank);
  setQuality(crowd.quality);
  setCrowd(crowd.marks);
  setRules({
    goodFirst: tuned.on('deal.serverGoodFirst'),
    loved: tuned.number('deal.serverLoved'),
    pace: tuned.number('deal.serverPace'),
    trialEvery: tuned.number('deal.serverTrialEvery'),
    away: tuned.number('deal.serverAway'),
    variety: tuned.number('deal.serverVariety'),
  });
  setTastePower(tuned.number('deal.serverTaste'));
  setMarkWeights({ best: tuned.number('deal.serverBest'), good: tuned.number('deal.serverGood'), drawn: tuned.number('deal.serverDrawn') });
  if (!dealing || dealing.bank !== bank || dealing.ids !== ids) dealing = { bank, ids, out: withheld(bank, ids) };
  return dealing.out;
}

function today(nowMs: number): string {
  const t = new Date(nowMs);
  return dateKey(t.getUTCFullYear(), t.getUTCMonth() + 1, t.getUTCDate());
}

// ── What a reader may spend ──────────────────────────────────────────────

/** The server's knobs, from the remote document the phones read (knobs.ts). */
const knobs = knobsReader();

/** What each account and each address took today (meter.ts). */
const meter = firestoreMeter(db);

/** The salts the callers' addresses are hashed with, one a month (address.ts). */
const salts = firestoreSalts(db);

/** RevenueCat's answers and the gift's windows (plan.ts). */
const plans = firestorePlans(db);

/** RevenueCat's secret key, kept in Secret Manager: what tells the server a
 * reader's plan, and gives a friend's week. The deploy keeps a stand-in there
 * until the owner adds the key (.github/workflows/cloud-deploy.yml); with the
 * stand-in, the phone's word for the plan is taken, and invitations are not
 * set up. */
const revenuecatKey = defineSecret('REVENUECAT_SECRET_KEY');

/** Where a call came from, as the hashes of its address for the day and the
 * month (address.ts): never the address itself. */
async function whereOf(raw: { headers?: Headers; ip?: string } | undefined, day: string): Promise<Where> {
  try {
    return await whereFrom(salts, callerAddress(raw?.headers, raw?.ip), day);
  } catch (e) {
    logger.warn('the caller address could not be hashed', { error: String(e) });
    return { day: null, month: null };
  }
}

/** Whether App Check vouched for [request], for the log: what tells, before
 * `appCheck.enforce` is switched on, how many calls would be turned away. */
function appCheckOf(request: CallableRequest): 'vouched' | 'none' {
  return request.app ? 'vouched' : 'none';
}

/** Refuses a call App Check has not vouched for, once the owner has switched
 * `appCheck.enforce` on (the consoles first: docs/COSTS.md). Off, every call
 * is let through as before, with or without a token. */
function vouched(request: CallableRequest, k: Knobs): void {
  if (k.on('appCheck.enforce') && !request.app) {
    throw new HttpsError('failed-precondition', 'This copy of the app could not be checked.');
  }
}

/** The reader's plan as the server knows it (plan.ts): the phone's word,
 * checked with RevenueCat, and the gift's window. */
async function planFor(uid: string, where: Where, k: Knobs, nowMs: number): Promise<Plan> {
  const presence = await db.collection('presence').doc(uid).get();
  const { plan, why } = await planOf(uid, presence.get('plus') === true, {
    customers: revenueCatCustomers(revenuecatKey.value()),
    plans,
    addressMonth: where.month,
    perMonth: k.number('gift.perAddressMonth'),
    nowMs,
  });
  if (why !== 'free' && why !== 'paid') logger.info('plan', { plan, why });
  return plan;
}

/** The questions to Claude a reader on [plan] may ask today, and their address with them. */
function aiAllowance(plan: Plan, k: Knobs): Allowance {
  return {
    account: k.number(plan === 'plus' ? 'ai.plusPerDay' : 'ai.trialPerDay'),
    address: k.number('ai.perAddressDay'),
    everyone: ALL_PER_DAY,
  };
}

/** How many days one reader may have dealt again on request in a day: the
 * phone never asks it, a tool may, and each costs the whole reader read. */
const FORCED_DEALS_PER_DAY = 3;

// ── The reader's day, on request ─────────────────────────────────────────

export const dealDay = onCall({ enforceAppCheck: false }, async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Sign in, even anonymously.');
  const data = (request.data ?? {}) as { date?: unknown; tz?: unknown; force?: unknown };
  const date = typeof data.date === 'string' && parseDate(data.date) ? data.date : null;
  if (!date) throw new HttpsError('invalid-argument', 'A date, yyyy-mm-dd.');
  const nowMs = Date.now();
  const tz = typeof data.tz === 'number' && Math.abs(data.tz) <= 14 * 60 ? data.tz : 0;
  if (!askableDate(date, tz, nowMs)) throw new HttpsError('invalid-argument', 'A day near today.');
  const force = data.force === true;
  if (!force) {
    // A day already dealt is given as it was, in one read, before the
    // reader's two dozen are read for nothing.
    const had = await db.collection('readers').doc(uid).collection('days').doc(date).get();
    if (had.exists) {
      const kept = had.data() as Record<string, unknown>;
      logger.info('dealt', { uid, date, kept: true });
      return kept;
    }
  } else if ((await meter.take(uid, null, today(nowMs), 'deals', { account: FORCED_DEALS_PER_DAY })) !== 'ok') {
    throw new HttpsError('resource-exhausted', 'Enough for today.');
  }
  const bank = await dealingBank();
  const reader = await readReader(db, uid, nowMs);
  if (typeof reader.presence.tz !== 'number') reader.presence.tz = tz;
  const doc = await serveDay(db, bank, reader, date, nowMs, force);
  logger.info('dealt', { uid, date, cards: (doc.cards as unknown[]).length, own: (doc.own as unknown[]).length });
  return doc;
});

// ── A question about a card, for Astute+ ─────────────────────────────────

/** The key the answers are asked with, kept in Secret Manager. */
const anthropicKey = defineSecret('ANTHROPIC_API_KEY');

/** What the AI may spend: one budget, so much a month and a day (the knobs
 * `ai.monthCents` and `ai.dayCents`, in cents, read afresh before each call),
 * for every call to the model, the news, the questions and the coach's notes. */
const ledger = firestoreLedger(db, async () => {
  const k = await knobs();
  return { day: k.number('ai.dayCents') / 100, month: k.number('ai.monthCents') / 100 };
});

/** [call] asked within the budget, if the day and the month have room for
 * [worst], the most the call can cost; when not, nothing is asked, and the
 * answer says which budget was spent. */
async function budgeted<T extends { usage: Usage | null }>(what: string, worst: number, call: () => Promise<T>): Promise<T | { spent: Spent }> {
  try {
    return await withinBudget(ledger, spendDay(Date.now()), worst, what, call);
  } catch (e) {
    if (!(e instanceof BudgetSpent)) throw e;
    logger.warn("the AI's budget is spent", { what, day: e.day, which: e.which });
    return { spent: e.which };
  }
}

/** What the phone is told when the budget is spent: "unavailable", and when
 * it is the day's budget, that the answers are back tomorrow. A build that
 * does not read `until` says "not available right now", which is true too. */
function spentReply(spent: Spent): { none: 'unavailable'; until?: 'tomorrow' } {
  return spent === 'day' ? { none: 'unavailable', until: 'tomorrow' } : { none: 'unavailable' };
}

export const askCard = onCall(
  { enforceAppCheck: false, secrets: [anthropicKey, revenuecatKey], maxInstances: 5, timeoutSeconds: 90 },
  async (request) => {
    const uid = request.auth?.uid;
    if (!uid) throw new HttpsError('unauthenticated', 'Sign in, even anonymously.');
    const ask = readAsk(request.data);
    if (!ask) throw new HttpsError('invalid-argument', 'A card, and what to ask of it.');
    const k = await knobs();
    vouched(request, k);
    const nowMs = Date.now();
    const day = today(nowMs);
    // The plan as the server knows it (plan.ts), and the caller's address:
    // what the day's allowances below are counted by.
    const where = await whereOf(request.rawRequest, day);
    const plan = await planFor(uid, where, k, nowMs);
    if (plan === 'free') throw new HttpsError('permission-denied', 'Astute+ only.');
    // A card of the bank, or a story of the last week's news.
    const card = (await dealingBank()).byId.get(ask.card) ?? ((await newsStories()).get(ask.card) as unknown as Card | undefined);
    if (!card) throw new HttpsError('not-found', 'No such card.');
    // An answer every reader would get alike, asked before: given again, at
    // no cost and outside the day's counts.
    const kept = sharedAsk(ask) ? db.collection('askCache').doc(cacheKey(card, ask)) : null;
    if (kept) {
      const before = (await kept.get()).get('text');
      if (typeof before === 'string' && before) {
        logger.info('asked', { card: ask.card, mode: ask.mode, lang: ask.lang, answered: 'kept', appCheck: appCheckOf(request) });
        return { text: before };
      }
    }
    const taken = await meter.take(uid, where.day, day, 'ai', aiAllowance(plan, k));
    if (taken !== 'ok') {
      logger.info('ask refused', { card: ask.card, plan, spent: taken });
      throw new HttpsError('resource-exhausted', 'Enough for today.');
    }
    try {
      const out = await budgeted('ask', askWorst(card, ask), () =>
        answerAsk(new Anthropic({ apiKey: anthropicKey.value() }), card, ask),
      );
      if ('spent' in out) {
        // Not the reader's doing: the question is given back, and the phone
        // says the answers are back tomorrow, or not available right now.
        await meter.giveBack(uid, where.day, day, 'ai', true);
        return spentReply(out.spent);
      }
      logger.info('asked', { card: ask.card, mode: ask.mode, lang: ask.lang, plan, answered: 'text' in out, cost: out.cost, appCheck: appCheckOf(request) });
      if (kept && 'text' in out) {
        await kept.set({ text: out.text, model: MODEL, at: FieldValue.serverTimestamp() });
      }
      return 'text' in out ? { text: out.text } : { none: out.none };
    } catch (e) {
      logger.error('ask failed', { card: ask.card, mode: ask.mode, error: String(e) });
      throw new HttpsError('unavailable', 'Try again in a moment.');
    }
  },
);

// ── The coach's note, for Astute+ ────────────────────────────────────────

export const coachWeek = onCall(
  { enforceAppCheck: false, secrets: [anthropicKey, revenuecatKey], maxInstances: 5, timeoutSeconds: 60 },
  async (request) => {
    const uid = request.auth?.uid;
    if (!uid) throw new HttpsError('unauthenticated', 'Sign in, even anonymously.');
    const ask = readCoach(request.data);
    if (!ask) throw new HttpsError('invalid-argument', 'A week, and its numbers.');
    const k = await knobs();
    vouched(request, k);
    const nowMs = Date.now();
    const day = today(nowMs);
    const where = await whereOf(request.rawRequest, day);
    const plan = await planFor(uid, where, k, nowMs);
    if (plan === 'free') throw new HttpsError('permission-denied', 'Astute+ only.');
    // Written once a week, then given again as it was.
    const kept = db.collection('readers').doc(uid).collection('coach').doc(`${ask.week}~${ask.lang}`);
    const before = (await kept.get()).get('text');
    if (typeof before === 'string' && before) return { text: before };
    // A note is a question of the day like any other, counted with them.
    const taken = await meter.take(uid, where.day, day, 'ai', aiAllowance(plan, k));
    if (taken !== 'ok') {
      logger.info('coach refused', { plan, spent: taken });
      throw new HttpsError('resource-exhausted', 'Enough for today.');
    }
    try {
      const out = await budgeted('coach', coachWorst(ask), () => coachNote(new Anthropic({ apiKey: anthropicKey.value() }), ask));
      if ('spent' in out) {
        // As with a question: the note is given back, and said to be back
        // tomorrow, or not available right now.
        await meter.giveBack(uid, where.day, day, 'ai', true);
        return spentReply(out.spent);
      }
      logger.info('coached', { week: ask.week, lang: ask.lang, plan, answered: 'text' in out, cost: out.cost, appCheck: appCheckOf(request) });
      if ('text' in out) {
        await kept.set({ text: out.text, model: MODEL, at: FieldValue.serverTimestamp() });
        return { text: out.text };
      }
      return { none: out.none };
    } catch (e) {
      logger.error('coach failed', { week: ask.week, error: String(e) });
      throw new HttpsError('unavailable', 'Try again in a moment.');
    }
  },
);

// ── The news, reasoned ───────────────────────────────────────────────────

/** The day and the hour in Rome, where most readers are: the paper is that
 * morning's. */
function romeNow(nowMs: number): { day: string; hour: number } {
  const parts = new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Europe/Rome',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    hourCycle: 'h23',
  }).formatToParts(new Date(nowMs));
  const part = (type: string) => parts.find((p) => p.type === type)?.value ?? '';
  return { day: `${part('year')}-${part('month')}-${part('day')}`, hour: Number(part('hour')) };
}

// Every hour from six in the morning, Rome time, until the day has its paper
// (news.ts): the first run after six makes it, and a run that fails or
// finds nothing to keep is tried again the next hour, three times at most.
// A day whose paper came out thin (fewer stories than `news.least`) has the
// next hours' runs add to it, within the same three. Otherwise a day's paper
// is made once, whatever the hour.
export const newsMorning = onSchedule(
  { schedule: 'every 60 minutes', timeoutSeconds: 540, memory: '512MiB', maxInstances: 1, secrets: [anthropicKey] },
  async () => {
    const now = Date.now();
    const { day, hour } = romeNow(now);
    if (hour < 6) return;
    const paper = db.collection('news').doc(day);
    const before = await paper.get();
    const made: unknown = before.get('cards');
    const had = Array.isArray(made) ? (made as NewsCard[]) : [];
    if (had.length >= (await knobs()).number('news.least') || (before.get('tries') ?? 0) >= 3) return;
    await paper.set({ date: day, tries: FieldValue.increment(1) }, { merge: true });
    try {
      const client = new Anthropic({ apiKey: anthropicKey.value() });
      // The headlines Explore still shows from the days before.
      const past = await db
        .collection('news')
        .where('date', '<', day)
        .orderBy('date', 'desc')
        .limit(NEWS_LATEST_DAYS - 1)
        .get();
      const lately = past.docs
        .flatMap((d) => (d.get('cards') ?? []) as NewsCard[])
        .map((c) => c?.scene?.headline)
        .filter((h): h is string => typeof h === 'string' && h.length > 0);
      const ask = askModel(client, { ledger, day: spendDay(now) });
      const out = await makePaper(ask, fetchText, now, day, fetchWiki, had, lately);
      const cards = added(had, out.cards);
      await paper.set(
        {
          cards,
          model: NEWS_MODEL,
          cost: FieldValue.increment(out.cost),
          log: out.log,
          at: FieldValue.serverTimestamp(),
          // A morning the AI's budget stopped before any story is not
          // counted: the phones keep yesterday's paper, and the next hour
          // tries again.
          ...(out.spent && out.cards.length === 0 ? { tries: FieldValue.increment(-1) } : {}),
        },
        { merge: true },
      );
      logger.info('news', { day, cards: cards.length, had: had.length, cost: out.cost, spent: out.spent, log: out.log });
    } catch (e) {
      // A key the API turns away spends nothing and says nothing about the
      // day: the hour is not counted, so a key put right makes the day's
      // paper at the next run.
      const status = (e as { status?: unknown }).status;
      if (status === 401 || status === 403) {
        await paper.set({ tries: FieldValue.increment(-1) }, { merge: true });
      }
      logger.error('news failed', { day, status, error: String(e) });
    }
  },
);

/** The latest news, for the phone: the stories of the last week's papers,
 * the newest paper first, each story once, in the bank's own shape, with the
 * day of the newest paper that has any. Explore shows the newest paper's
 * front page as its latest news, each subject's page its own stories; a build
 * that knows only the morning's paper keeps showing the cards still dealt.
 * Open to every reader, and the same for every reader: so it is kept in the
 * instance's memory for a minute, and a phone asking a thousand times reads
 * the papers once. */
let newsHeld: { at: number; value: { date: string | null; cards: unknown[] } } | null = null;

/** How long the latest news is kept in memory before Firestore is read again. */
const NEWS_FRESH_MS = 60_000;

/** A story's scene has three steps: panels plus "then". The writer
 * sometimes gives three panels and a "then"; the app refuses that card,
 * so the extra step goes (the "then") rather than the whole story. */
function fitSteps(card: unknown): unknown {
  const scene = (card as { scene?: { panels?: unknown[]; then?: unknown } })?.scene;
  if (!scene || !Array.isArray(scene.panels)) return card;
  if (scene.panels.length > 3) scene.panels = scene.panels.slice(0, 3);
  if (scene.panels.length === 3 && scene.then != null) delete scene.then;
  return card;
}

export const newsToday = onCall({ enforceAppCheck: false, maxInstances: 10, memory: '256MiB' }, async () => latestNews());

/** The latest news as newsToday hands it out, kept a minute in memory. */
async function latestNews(): Promise<{ date: string | null; cards: unknown[] }> {
  const nowMs = Date.now();
  if (newsHeld && nowMs - newsHeld.at < NEWS_FRESH_MS) return newsHeld.value;
  const recent = await db.collection('news').orderBy('date', 'desc').limit(NEWS_LATEST_DAYS).get();
  let date: string | null = null;
  const seen = new Set<string>();
  const cards: unknown[] = [];
  for (const doc of recent.docs) {
    const list = doc.get('cards');
    if (!Array.isArray(list) || list.length === 0) continue;
    date ??= doc.get('date') ?? null;
    for (const card of list) {
      const id = (card as { id?: unknown })?.id;
      if (typeof id === 'string') {
        if (seen.has(id)) continue;
        seen.add(id);
      }
      cards.push(fitSteps(card));
    }
  }
  // Every story is shown by a photograph: one with none of its own takes
  // one of its subject's (owner, 21 December 2026), another than the
  // stories before it have while there is one.
  const scenes = (cards as Array<{ topic?: unknown; scene?: { picture?: { url?: string } } }>).filter(
    (c) => c?.scene && typeof c.scene === 'object',
  );
  const shown = new Set(scenes.map((c) => c.scene!.picture?.url ?? ''));
  for (const c of scenes) {
    if (c.scene!.picture) continue;
    const picture = await subjectPicture(fetchWiki, typeof c.topic === 'string' ? c.topic : 'world', shown);
    if (!picture) continue;
    c.scene!.picture = picture;
    shown.add(picture.url);
  }
  newsHeld = { at: nowMs, value: { date, cards } };
  return newsHeld.value;
}

// ── The day's games, counted ─────────────────────────────────────────────

export const playDaily = onCall({ enforceAppCheck: false, maxInstances: 10 }, async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Sign in, even anonymously.');
  // The bank as written, quarantine and all: a card held out of the deal
  // since the phone dealt it is judged all the same.
  const play = readPlay(request.data, await currentBank(), Date.now());
  if (typeof play === 'string') {
    logger.warn('daily refused', { why: play });
    throw new HttpsError('invalid-argument', play);
  }
  try {
    const out = await countPlay(db, uid, play);
    logger.info('daily', { day: play.day, game: play.game, subject: play.subject, score: play.score, counted: out.counted, players: out.counts?.players });
    return out;
  } catch (e) {
    logger.error('daily failed', { day: play.day, game: play.game, error: String(e) });
    throw new HttpsError('unavailable', 'Try again in a moment.');
  }
});

// Where a reader stands on a claim, or what they guessed, the moment they
// confirm it; the answer is where everybody else is, with them among it.
export const sayDaily = onCall({ enforceAppCheck: false, maxInstances: 10 }, async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Sign in, even anonymously.');
  const say = readSay(request.data, (await knobs()).says);
  if (typeof say === 'string') {
    logger.warn('say refused', { why: say });
    throw new HttpsError('invalid-argument', say);
  }
  try {
    const out = await countSay(db, uid, say);
    logger.info('say', { key: say.key, counted: out.counted, said: out.counts.n });
    return out;
  } catch (e) {
    logger.error('say failed', { key: say.key, error: String(e) });
    throw new HttpsError('unavailable', 'Try again in a moment.');
  }
});

// ── The first run, counted ───────────────────────────────────────────────

// A plain request rather than a callable: a callable carries the account's
// token, and a step is counted with nothing that says whose it was. The
// phone sends {step, day} and nothing else; the answer says nothing either.
// No CORS: only the app sends it, and a web page elsewhere has no business
// adding to the totals from a visitor's browser. Nobody signs in to send it,
// so one connection is held to so many steps an hour, counted in the
// instance's memory under a hash of its address with a salt that never
// leaves it (address.ts): a phone sends a dozen steps in its life, and a script
// sending thousands is stopped without anything being written down.
const stepSalts = memorySalts();
const stepWindow = new Window(STEPS_PER_ADDRESS_HOUR);

export const countStep = onRequest({ cors: false, invoker: 'public', maxInstances: 2, memory: '256MiB' }, async (req, res) => {
  if (req.method !== 'POST') {
    res.status(405).send('POST only');
    return;
  }
  const nowMs = Date.now();
  const where = await whereFrom(stepSalts, callerAddress(req.headers as Headers, req.ip), today(nowMs));
  if (where.day && !stepWindow.take(where.day, nowMs)) {
    res.status(429).json({ error: 'Enough for now.' });
    return;
  }
  const taken = readStep(req.body, nowMs);
  if (typeof taken === 'string') {
    res.status(400).json({ error: taken });
    return;
  }
  try {
    await addStep(db, taken);
    res.status(204).send('');
  } catch (e) {
    logger.error('step not counted', { step: taken.step, day: taken.day, error: String(e) });
    res.status(503).json({ error: 'Try again in a moment.' });
  }
});

// ── The day's five, read aloud ───────────────────────────────────────────

/** ElevenLabs' key, kept in Secret Manager, read only while the server
 * switch `audio.elevenlabs` is on; Google's voice (tts.ts), the one used
 * otherwise, needs no key. Without one, the deploy keeps a stand-in there
 * (cloud-deploy.yml), and with the switch on Listen says it is not
 * configured. */
const elevenKey = defineSecret('ELEVENLABS_API_KEY');

/** Google's voice (tts.ts), as the functions' own service account: one
 * token source for every call, renewed by the library. A refusal that means
 * the API is not set up is said in the log with where to switch it on. */
const googleToken = adcToken();
const googleLog: GoogleLog = (why, status, said) => {
  if (why === 'key') logger.error(`Google Text-to-Speech is not set up for the functions (HTTP ${status}): switch the API on at ${ENABLE_URL}`, { said });
  else if (why === 'credit') logger.error(`Google Text-to-Speech has no billing or quota (HTTP ${status})`, { said });
  else logger.warn('Google Text-to-Speech would not read', { why, status, said });
};

/**
 * The voice every clip is read with: Google Cloud Text-to-Speech, unless
 * the server switch `audio.elevenlabs` (remote/app.json) says ElevenLabs,
 * read with [model]; null when that switch is on and there is no
 * ElevenLabs key, which the phones are told as "not configured".
 */
function voiceOf(k: Knobs, model: string): Voice | null {
  if (k.on('audio.elevenlabs')) {
    const key = elevenKey.value();
    return configured(key) ? elevenLabs(key, fetch, undefined, model) : null;
  }
  return googleVoice(googleToken, fetch, undefined, GOOGLE_VOICE, googleLog);
}

/** The characters the voice may read, so many a month and a day (the knobs
 * `listen.monthChars` and `listen.dayChars`, read afresh before each clip). */
const listenLedger = firestoreCharLedger(db, async () => {
  const k = await knobs();
  return { day: k.number('listen.dayChars'), month: k.number('listen.monthChars') };
});
const listenClaims = firestoreClaims(db);

/** Where the clips are kept: the project's own bucket, once it is asked for. */
let shelf: Shelf | null = null;
const listenShelf = (): Shelf => (shelf ??= storageShelf(db, getStorage().bucket()));

export const listenCard = onCall(
  { enforceAppCheck: false, secrets: [elevenKey, revenuecatKey], maxInstances: 10, timeoutSeconds: 60, memory: '256MiB' },
  async (request) => {
    const uid = request.auth?.uid;
    if (!uid) throw new HttpsError('unauthenticated', 'Sign in, even anonymously.');
    const ask = readListen(request.data);
    if (!ask) throw new HttpsError('invalid-argument', 'A card, and its day.');
    const k = await knobs();
    vouched(request, k);
    const voice = voiceOf(k, MODEL_ID);
    if (!voice) return { none: 'not-configured' };
    const nowMs = Date.now();
    // The reader's today, give or take a day: the free card is one a day,
    // and a phone may not make up days to hear more.
    if (!askableDate(ask.date, ask.tz, nowMs)) throw new HttpsError('invalid-argument', 'A day near today.');
    const day = spendDay(nowMs);
    const where = await whereOf(request.rawRequest, day);
    // The plan as the server knows it (plan.ts): the cards a reader may hear
    // in a day, and the new audio their address may have made, bound what a
    // phone that lied could cost.
    const [plan, bank] = await Promise.all([planFor(uid, where, k, nowMs), dealingBank()]);
    const plus = plan !== 'free';
    let out: Awaited<ReturnType<typeof listenTo>>;
    try {
      out = await listenTo(uid, plus, bank.byId.get(ask.card), ask, {
        configured: true,
        claims: listenClaims,
        shelf: listenShelf(),
        ledger: listenLedger,
        voice,
        day,
        perDay: k.number(plan === 'plus' ? 'listen.plusCardsPerDay' : 'listen.trialCardsPerDay'),
        gate: addressGate(meter, where.day, day, k.number('audio.perAddressDayChars')),
      });
    } catch (e) {
      logger.error('listen failed', { card: ask.card, error: String(e) });
      throw new HttpsError('unavailable', 'Try again in a moment.');
    }
    if (out === 'plus') throw new HttpsError('permission-denied', 'Astute+ only.');
    if (out === 'enough') throw new HttpsError('resource-exhausted', 'Enough for today.');
    if ('none' in out && out.none !== 'nothing') {
      // Said once in the log with its reason: a key turned away, or an
      // account with no credit yet, is the owner's to put right.
      logger.warn('listen not available', { card: ask.card, none: out.none, why: 'why' in out ? out.why : undefined });
    } else {
      logger.info('listened', { card: ask.card, plan, heard: 'question' in out, appCheck: appCheckOf(request) });
    }
    return out;
  },
);

// Twice a day, after the evening's tomorrows are dealt in Europe (nightly,
// from 17:00 local) and after the Americas': every reader who listened in
// the last week, their days still to come, made before they ask for them.
// A quarter of the day's characters at most, so a reader asking on the spot
// always finds room.
export const listenAhead = onSchedule(
  { schedule: '35 3,18 * * *', timeZone: 'Etc/UTC', timeoutSeconds: 540, maxInstances: 1, memory: '512MiB', secrets: [elevenKey] },
  async () => {
    const voice = voiceOf(await knobs(), MODEL_ID);
    if (!voice) return;
    const nowMs = Date.now();
    const recent = await db.collection('listeners').where('at', '>=', nowMs - AHEAD_DAYS * 86_400_000).get();
    const readers: Ahead[] = [];
    // Each listener's plan as the server last gave it when they listened
    // (listenCard writes it), not as their phone says it now.
    const planned = new Map(recent.docs.map((d) => [d.id, d.get('plus') === true]));
    const uids = recent.docs.map((d) => d.id);
    for (let i = 0; i < uids.length; i += 8) {
      await Promise.all(
        uids.slice(i, i + 8).map(async (uid) => {
          try {
            const presence = await db.collection('presence').doc(uid).get();
            const tz = typeof presence.get('tz') === 'number' ? (presence.get('tz') as number) : 0;
            const today = localDate(nowMs, tz);
            const days = db.collection('readers').doc(uid).collection('days');
            const dealt = await db.getAll(days.doc(today), days.doc(shiftDate(today, 1)));
            readers.push({
              plus: planned.get(uid) === true,
              days: dealt.map((d) => (Array.isArray(d.get('cards')) ? (d.get('cards') as unknown[]).filter((c): c is string => typeof c === 'string') : [])),
            });
          } catch (error) {
            logger.warn('could not read a listener', { uid, error: String(error) });
          }
        }),
      );
    }
    const bank = await dealingBank();
    const cards = aheadCards(readers, bank);
    const run = await makeAhead(cards, { shelf: listenShelf(), ledger: listenLedger, voice, day: spendDay(nowMs) });
    logger.info('listen ahead', { listeners: uids.length, cards: cards.length, ...run });
  },
);

// ── Books read aloud ─────────────────────────────────────────────────────

/** The characters the books may have read, so many a month (the knob
 * `books.monthChars`, read afresh before each clip). */
const bookLedger = firestoreBookLedger(db, async () => (await knobs()).number('books.monthChars'));

/** The parts of books a reader on [plan] may ask to hear today. */
function partsPerDay(plan: Plan, k: Knobs): number {
  return k.number(plan === 'plus' ? 'books.plusPartsPerDay' : plan === 'trial' ? 'books.trialPartsPerDay' : 'books.freePartsPerDay');
}

/** The summaries, as the bank names them: the deploy's copies, and the
 * site's for one revised since. */
const bookLibrary = siteLibrary();

/** Where the books' clips are kept: the project's own bucket, beside Listen's. */
let bookShelfHeld: BookShelf | null = null;
const bookShelf = (): BookShelf => (bookShelfHeld ??= storageBookShelf(db, getStorage().bucket()));

export const bookClip = onCall(
  { enforceAppCheck: false, secrets: [elevenKey, revenuecatKey], maxInstances: 10, timeoutSeconds: 90, memory: '256MiB' },
  async (request) => {
    const uid = request.auth?.uid;
    if (!uid) throw new HttpsError('unauthenticated', 'Sign in, even anonymously.');
    const ask = readBookAsk(request.data);
    if (!ask) throw new HttpsError('invalid-argument', 'A book, one of its parts, and the day.');
    const k = await knobs();
    vouched(request, k);
    const voice = voiceOf(k, BOOK_MODEL_ID);
    if (!voice) return { none: 'not-configured' };
    const nowMs = Date.now();
    // The reader's today, give or take a day: the week's free book is the
    // week's, and a phone may not make up days to hear another for free.
    if (!askableDate(ask.date, ask.tz, nowMs)) throw new HttpsError('invalid-argument', 'A day near today.');
    const day = spendDay(nowMs);
    const where = await whereOf(request.rawRequest, day);
    // The whole bank, as the phones hold it: the week's book is worked out
    // from every book, whatever is held in quarantine for the day's deal.
    // And the plan as the server knows it (plan.ts).
    const [plan, bank] = await Promise.all([planFor(uid, where, k, nowMs), currentBank()]);
    const parts = partsPerDay(plan, k);
    let out: Awaited<ReturnType<typeof hearBook>>;
    try {
      out = await hearBook(plan !== 'free', bank, ask, {
        freeParts: k.freeParts,
        configured: true,
        library: bookLibrary,
        shelf: bookShelf(),
        ledger: bookLedger,
        voice,
        month: day.slice(0, 7),
        gate: addressGate(meter, where.day, day, k.number('audio.perAddressDayChars')),
        take: async () => (await meter.take(uid, where.day, day, 'books', { account: parts })) === 'ok',
      });
    } catch (e) {
      logger.error('book audio failed', { book: ask.book, part: ask.part, error: String(e) });
      throw new HttpsError('unavailable', 'Try again in a moment.');
    }
    if (out === 'plus') throw new HttpsError('permission-denied', 'Astute+ only.');
    if (out === 'enough') throw new HttpsError('resource-exhausted', 'Enough for today.');
    if ('none' in out && out.none !== 'nothing') {
      // Said once in the log with its reason: a key turned away, or an
      // account with no credit yet, is the owner's to put right.
      logger.warn('book audio not available', { book: ask.book, part: ask.part, none: out.none, why: 'why' in out ? out.why : undefined });
    } else {
      logger.info('book heard', { book: ask.book, part: ask.part, plan, heard: 'url' in out, appCheck: appCheckOf(request) });
    }
    return out;
  },
);

// ── The news and the courses read aloud ──────────────────────────────────

/** The characters the news and the courses may have read, so many a month
 * (the knob `voice.monthChars`, read afresh before each clip), counted in
 * voiceSpend/{yyyy-mm}. */
const voiceLedger = firestoreBookLedger(db, async () => (await knobs()).number('voice.monthChars'), 'voiceSpend');

/** Where their clips are kept: voice/{key}.mp3, indexed in voiceClips/{key}. */
let voiceShelfHeld: BookShelf | null = null;
const voiceShelf = (): BookShelf =>
  (voiceShelfHeld ??= storageBookShelf(db, getStorage().bucket(), undefined, undefined, {
    index: 'voiceClips',
    path: (key) => `voice/${key}.mp3`,
    model: BOOK_MODEL_ID,
  }));

/** The stories of the last week's papers, by id, as the phones have them. */
async function newsStories(): Promise<ReadonlyMap<string, NewsStory>> {
  const { cards } = await latestNews();
  const out = new Map<string, NewsStory>();
  for (const c of cards) {
    const id = (c as { id?: unknown })?.id;
    if (typeof id === 'string') out.set(id, c as NewsStory);
  }
  return out;
}

/** The clips of the news and the courses a reader on [plan] may ask for in a day. */
function voicePerDay(plan: Plan, k: Knobs): number {
  return k.number(plan === 'plus' ? 'voice.plusPerDay' : plan === 'trial' ? 'voice.trialPerDay' : 'voice.freePerDay');
}

export const voiceClip = onCall(
  { enforceAppCheck: false, secrets: [elevenKey, revenuecatKey], maxInstances: 10, timeoutSeconds: 120, memory: '256MiB' },
  async (request) => {
    const uid = request.auth?.uid;
    if (!uid) throw new HttpsError('unauthenticated', 'Sign in, even anonymously.');
    const ask = readVoiceAsk(request.data);
    if (!ask) throw new HttpsError('invalid-argument', 'A lesson, or stories of the news.');
    const k = await knobs();
    vouched(request, k);
    const voice = voiceOf(k, BOOK_MODEL_ID);
    if (!voice) return { none: 'not-configured' };
    const nowMs = Date.now();
    const day = spendDay(nowMs);
    const where = await whereOf(request.rawRequest, day);
    // The plan as the server knows it (plan.ts): a reader it cannot tell is
    // on the free plan, and has the free plan's clips.
    const plan = await planFor(uid, where, k, nowMs);
    const perDay = voicePerDay(plan, k);
    let out: Awaited<ReturnType<typeof hearVoice>>;
    try {
      out = await hearVoice(ask, {
        configured: true,
        source: { stories: newsStories, lessons: currentLessons },
        shelf: voiceShelf(),
        ledger: voiceLedger,
        voice,
        month: day.slice(0, 7),
        gate: addressGate(meter, where.day, day, k.number('audio.perAddressDayChars')),
        plan: plan as VoicePlan,
        perDay,
        nowMs,
        // One of the day's clips an item: the next parts of a lesson begun,
        // or a story heard again, take none (meter.ts).
        take: async (item) => {
          const r = await meter.take(uid, where.day, day, 'voice', { account: perDay }, item);
          return r === 'ok' || r === 'again' ? r : false;
        },
        giveBack: (item) => meter.giveBack(uid, where.day, day, 'voice', false, item),
      });
    } catch (e) {
      logger.error('voice failed', { ask, error: String(e) });
      throw new HttpsError('unavailable', 'Try again in a moment.');
    }
    if ('none' in out && out.none !== 'nothing' && out.none !== 'limit') {
      logger.warn('voice not available', { kind: ask.kind, part: ask.part, none: out.none, why: 'why' in out ? out.why : undefined });
    } else {
      logger.info('voice heard', {
        kind: ask.kind,
        part: ask.part,
        parts: 'parts' in out ? out.parts : undefined,
        plan,
        heard: 'url' in out,
        none: 'none' in out ? out.none : undefined,
        appCheck: appCheckOf(request),
      });
    }
    return out;
  },
);

// After the morning's paper (newsMorning, from six, Rome time), and again
// within the morning for a paper that came late: the first minute of each of
// the newest paper's stories read before anyone asks, so the first tap plays
// at once. Kept for every reader alike; a part already made costs nothing,
// so the runs after the first are a look at Storage.
export const voiceAhead = onSchedule(
  { schedule: '40 6-10 * * *', timeZone: 'Europe/Rome', timeoutSeconds: 540, maxInstances: 1, memory: '512MiB', secrets: [elevenKey] },
  async () => {
    const voice = voiceOf(await knobs(), BOOK_MODEL_ID);
    if (!voice) return;
    const nowMs = Date.now();
    const recent = await db.collection('news').orderBy('date', 'desc').limit(2).get();
    const paper = recent.docs.find((d) => Array.isArray(d.get('cards')) && (d.get('cards') as unknown[]).length > 0);
    const cards = paper?.get('cards') as unknown[] | undefined;
    if (!paper || !cards) return;
    const stories = cards.filter((c): c is NewsStory => typeof (c as { id?: unknown })?.id === 'string');
    const run = await makeVoiceAhead(stories, { shelf: voiceShelf(), ledger: voiceLedger, voice, month: spendDay(nowMs).slice(0, 7) });
    logger.info('voice ahead', { date: paper.get('date'), stories: stories.length, ...run });
  },
);

// ── Invita un amico ──────────────────────────────────────────────────────

// RevenueCat's secret key (revenuecatKey, above) is what gives a friend's
// week; with the deploy's stand-in, invitations are not set up.

/** What an invitation needs to know of a reader beyond Firestore: when the
 * account was made, as Firebase Auth has it, and whether their backup has a
 * finished day. */
const invitations: Reader = {
  async madeAt(uid) {
    try {
      const made = Date.parse((await getAuth().getUser(uid)).metadata.creationTime);
      return Number.isFinite(made) ? made : null;
    } catch (e) {
      if ((e as { code?: unknown }).code === 'auth/user-not-found') return null;
      throw e;
    }
  },
  readADay: (uid) => backupHasADay(db, uid),
};

export const inviteState = onCall(
  { enforceAppCheck: false, secrets: [revenuecatKey], maxInstances: 10, memory: '256MiB' },
  async (request) => {
    const uid = request.auth?.uid;
    if (!uid) throw new HttpsError('unauthenticated', 'Sign in, even anonymously.');
    vouched(request, await knobs());
    const store = storeFor(revenuecatKey.value());
    if (!store) return { none: 'unconfigured' };
    const make = (request.data as { make?: unknown } | null)?.make === true;
    try {
      const state = await invitesOf(db, store, uid, Date.now(), invitations, make);
      if (state.granted) logger.info('invite weeks given', { uid, until: state.until });
      return state;
    } catch (e) {
      logger.error('invite state failed', { uid, error: String(e) });
      throw new HttpsError('unavailable', 'Try again in a moment.');
    }
  },
);

export const redeemInvite = onCall(
  { enforceAppCheck: false, secrets: [revenuecatKey], maxInstances: 10, memory: '256MiB' },
  async (request) => {
    const uid = request.auth?.uid;
    if (!uid) throw new HttpsError('unauthenticated', 'Sign in, even anonymously.');
    vouched(request, await knobs());
    const store = storeFor(revenuecatKey.value());
    if (!store) return { none: 'unconfigured' };
    const code = (request.data as { code?: unknown } | null)?.code;
    try {
      const out = await redeemCode(db, store, uid, code, Date.now(), invitations);
      logger.info('invite code used', { uid, ...('refused' in out ? { refused: out.refused } : { state: out.state, granted: out.granted === true }) });
      return out;
    } catch (e) {
      logger.error('invite code failed', { uid, error: String(e) });
      throw new HttpsError('unavailable', 'Try again in a moment.');
    }
  },
);

// ── The pool, asked a question ───────────────────────────────────────────

export const search = onCall({ enforceAppCheck: false }, async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Sign in, even anonymously.');
  const data = (request.data ?? {}) as { q?: unknown };
  const q = typeof data.q === 'string' ? data.q.slice(0, 80) : '';
  // The reader's place, read beside the bank: a card about a place is found
  // only by the readers who live there.
  const [bank, place] = await Promise.all([dealingBank(), readPlace(db, uid).catch(() => null)]);
  const cards = searchBank(bank, q, 30, place);
  return { q, cards, version: bank.version };
});

// ── Every reader's day, ahead of them ────────────────────────────────────

/** The UTC hour whose nightly also clears the lapsed readers: a quiet one. */
const LAPSED_HOUR_UTC = 2;

export const nightly = onSchedule({ schedule: 'every 60 minutes', timeoutSeconds: 540 }, async () => {
  const nowMs = Date.now();
  const bank = await dealingBank();
  const since = nowMs - ACTIVE_DAYS * 86_400_000;
  const active = await db.collection('presence').where('lastSeen', '>=', since).select('tz', 'lastSeen', 'plus').get();
  let dealt = 0, shelves = 0, failed = 0, idle = 0;
  // A handful at a time: the work is reads, and Firestore likes them spread.
  const width = 8;
  for (let i = 0; i < active.docs.length; i += width) {
    await Promise.all(
      active.docs.slice(i, i + width).map(async (doc) => {
        const uid = doc.id;
        try {
          // What the hour has to do, from the presence already in hand, the
          // days already dealt and the shelf's age: the reader themselves
          // is read only when there is something to deal.
          const presence = doc.data() as Presence;
          const wanted = datesToPrepare(presence, nowMs);
          const [had, shelf] = await Promise.all([
            db.collection('readers').doc(uid).collection('days').where('__name__', 'in', wanted).select().get(),
            db.collection('readers').doc(uid).collection('explore').doc('current').get(),
          ]);
          const work = hourFor(presence, nowMs, new Set(had.docs.map((d) => d.id)), shelf.get('at'));
          if (work.dates.length === 0 && !work.shelf) {
            idle++;
            return;
          }
          const reader = await readReader(db, uid, nowMs);
          for (const date of work.dates) {
            await serveDay(db, bank, reader, date, nowMs);
            dealt++;
          }
          // The reader's own shelf, once a day.
          if (work.shelf) {
            await serveExplore(db, bank, reader, nowMs);
            shelves++;
            // Once a day with the shelf: what is older than the profile
            // reads goes, as the privacy policy says it does.
            await pruneReader(db, uid, nowMs);
          }
        } catch (error) {
          failed++;
          logger.warn('could not deal for a reader', { uid, error: String(error) });
        }
      }),
    );
  }
  // And what counted addresses, once it stops nothing (meter.ts).
  let cleared = 0;
  try {
    cleared = await pruneCounts(db, nowMs);
  } catch (error) {
    logger.warn('could not clear the address counts', { error: String(error) });
  }
  // Once a day, the readers who stopped coming: their trace goes too, as
  // the privacy policy says (serve.ts, pruneLapsed).
  let lapsed = { readers: 0, cleared: 0, full: false };
  if (new Date(nowMs).getUTCHours() === LAPSED_HOUR_UTC) {
    try {
      lapsed = await pruneLapsed(db, nowMs);
      if (lapsed.full) logger.warn('more lapsed readers than one night clears', lapsed);
    } catch (error) {
      logger.warn('could not clear the lapsed readers', { error: String(error) });
    }
  }
  logger.info('nightly', { readers: active.docs.length, dealt, shelves, idle, failed, cleared, lapsed: lapsed.readers, lapsedCleared: lapsed.cleared, bank: bank.version });
});

// ── Explore, for everybody ───────────────────────────────────────────────

export async function assembleExplore(bank: Bank, nowMs: number): Promise<void> {
  const day = today(nowMs);
  const days: string[] = [];
  for (let i = CLOSED_AFTER; i < CLOSED_AFTER + MONTH_DAYS; i++) {
    const t = new Date(nowMs - i * 86_400_000);
    days.push(dateKey(t.getUTCFullYear(), t.getUTCMonth() + 1, t.getUTCDate()));
  }
  const tallies: Tallies = new Map();
  for (let i = 0; i < days.length; i += 10) {
    const snap = await db.collection('tallies').where('__name__', 'in', days.slice(i, i + 10)).get();
    for (const d of snap.docs) {
      const n = d.get('n');
      if (n && typeof n === 'object') {
        tallies.set(d.id, new Map(Object.entries(n).filter(([, v]) => typeof v === 'number' && v > 0) as [string, number][]));
      }
    }
  }
  const totals = new Map<string, number>();
  const shards = await db.collection('totals').get();
  for (const d of shards.docs) {
    const n = d.get('n');
    if (n && typeof n === 'object') {
      for (const [id, v] of Object.entries(n)) if (typeof v === 'number' && v > 0) totals.set(id, v);
    }
  }
  const doc = buildGlobalExplore(bank, tallies, totals, day, nowMs);
  // How the crowd answers, as the scorecard last published it (scorecard.ts, crowdOf): counts
  // only, on cards enough readers answered. It rides on the lists every phone already reads.
  const crowd = (await db.collection('explore').doc('crowd').get()).get('cards');
  await db.collection('explore').doc('latest').set({ ...doc, crowd: crowd && typeof crowd === 'object' ? crowd : {} });
  logger.info('explore assembled', { day, bank: bank.version, week: doc.topWeek.length, loved: doc.loved.length });
}

export const buildExplore = onSchedule({ schedule: '5 * * * *', timeoutSeconds: 300 }, async () => {
  await assembleExplore(await dealingBank(), Date.now());
});

// ── How every card does ──────────────────────────────────────────────────

export const scorecard = onSchedule({ schedule: '20 4 * * *', timeZone: 'Etc/UTC', timeoutSeconds: 540, memory: '1GiB' }, async () => {
  const nowMs = Date.now();
  // The bank as written, quarantine and all: the scorecard is what decides it.
  const bank = await currentBank();
  const run = await runScorecard(db, bank, nowMs, (await knobs()).number('deal.serverTrialEvery'));
  logger.info('scorecard', {
    days: run.days,
    readers: run.readers,
    flagged: Object.keys(run.assessment.flags).length,
    reported: Object.keys(run.assessment.reports).length,
    quarantined: run.assessment.quarantined,
    bank: bank.version,
  });
});

// Open to anyone, and written once a day: kept in the instance's memory for
// the ten minutes the answer says it may be kept, so a script asking a
// thousand times reads Firestore once.
let statsHeld: { at: number; data: unknown } | null = null;

/** How long the scorecard is kept in memory, as long as a cache may keep the answer. */
const STATS_FRESH_MS = 600_000;

export const cardStats = onRequest({ invoker: 'public', cors: true, maxInstances: 2, memory: '256MiB' }, async (req, res) => {
  if (req.method !== 'GET') {
    res.status(405).send('GET only');
    return;
  }
  const nowMs = Date.now();
  if (!statsHeld || nowMs - statsHeld.at >= STATS_FRESH_MS) {
    const snap = await db.collection('quality').doc('latest').get();
    statsHeld = { at: nowMs, data: snap.exists ? snap.data() : null };
  }
  res.set('Cache-Control', 'public, max-age=600');
  if (statsHeld.data === null) {
    res.status(404).json({ error: 'no scorecard yet' });
    return;
  }
  res.json(statsHeld.data);
});

// ── Gone with the account ────────────────────────────────────────────────

export const onReaderDeleted = onDocumentDeleted('readers/{uid}', async (event) => {
  const uid = event.params.uid;
  await forgetReader(db, uid);
  logger.info('reader forgotten', { uid });
});
