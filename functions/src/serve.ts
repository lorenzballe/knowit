// What the server does for one reader, against Firestore.
//
// Thin on purpose: reading the reader, dealing, writing the day. The
// thinking is in profile.ts, deal.ts and explore.ts, which know nothing of
// a database and are tested without one.

import type { Firestore } from 'firebase-admin/firestore';
import { FieldPath, FieldValue } from 'firebase-admin/firestore';
import { Bank, Card, localDate, localHour, shiftDate } from './bank.js';
import { KEEP_MARK_DAYS } from './daily.js';
import { Deal, dealDay } from './deal.js';
import { Event, Presence, Profile, Snapshot, buildProfile, facts } from './profile.js';
import { PersonalExplore, buildPersonalExplore } from './explore.js';
import { Place, placeFromJson } from './place.js';
import { forgetInvites } from './invite.js';

/** How many days of the trace the profile is read from. */
export const TRACE_DAYS = 21;

/** A reader is dealt for while they were here within this many days. */
export const ACTIVE_DAYS = 14;

/** From this local hour on, tomorrow is dealt too, so the evening's prefetch and the morning find it. */
export const PREPARE_TOMORROW_FROM = 17;

export interface Reader {
  uid: string;
  snapshot: Snapshot;
  presence: Presence;
  activity: Map<string, Event[]>;
}

/** Everything the server needs to know about a reader, in three reads and a small query. */
export async function readReader(db: Firestore, uid: string, nowMs: number): Promise<Reader> {
  const ref = db.collection('readers').doc(uid);
  const since = new Date(nowMs - TRACE_DAYS * 86_400_000).toISOString().slice(0, 10);
  const [snap, presence, days] = await Promise.all([
    ref.get(),
    db.collection('presence').doc(uid).get(),
    ref.collection('activity').where('__name__', '>=', since).get(),
  ]);
  const activity = new Map<string, Event[]>();
  for (const d of days.docs) {
    const ev = d.get('ev');
    if (Array.isArray(ev)) activity.set(d.id, ev.filter((e) => e && typeof e.t === 'number' && typeof e.e === 'string'));
  }
  return {
    uid,
    snapshot: (snap.data() as Snapshot | undefined) ?? {},
    presence: (presence.data() as Presence | undefined) ?? {},
    activity,
  };
}

/** The document a phone reads at readers/{uid}/days/{date}. */
export function dayDocument(deal: Deal, bank: Bank, profile: Profile, nowMs: number): Record<string, unknown> {
  return {
    date: deal.date,
    edition: deal.edition,
    cards: deal.cards,
    own: deal.own,
    reviews: deal.reviews,
    // Which of the reader's own was dealt from a strand they had never met,
    // so tomorrow's trace can be read for whether it took.
    explorer: deal.explorer,
    // And the one on trial, which nobody has judged yet (deal.ts).
    trial: deal.trial,
    local: deal.local,
    ownCount: deal.ownCount,
    day: deal.day,
    bank: bank.version,
    dealtAt: nowMs,
    dealtBy: 'server',
    profile: facts(profile),
  };
}

/** Deals [date] for the reader and writes it, unless it is already there ([force] deals it again). */
export async function serveDay(db: Firestore, bank: Bank, reader: Reader, date: string, nowMs: number, force = false): Promise<Record<string, unknown>> {
  const ref = db.collection('readers').doc(reader.uid).collection('days').doc(date);
  if (!force) {
    const had = await ref.get();
    if (had.exists) return had.data() as Record<string, unknown>;
  }
  const profile = buildProfile(reader.snapshot, reader.activity, reader.presence, bank, nowMs);
  const deal = dealDay(bank, profile, date, reader.uid);
  const doc = dayDocument(deal, bank, profile, nowMs);
  await ref.set(doc);
  await db.collection('readers').doc(reader.uid).collection('profile').doc('current').set({
    ...facts(profile),
    levels: profile.levels,
    shape: profile.shape,
    at: nowMs,
  });
  return doc;
}

/** Explore as the reader sees it, written at readers/{uid}/explore/current. */
export async function serveExplore(db: Firestore, bank: Bank, reader: Reader, nowMs: number): Promise<PersonalExplore> {
  const profile = buildProfile(reader.snapshot, reader.activity, reader.presence, bank, nowMs);
  const doc = buildPersonalExplore(bank, profile, localDate(nowMs, profile.tz), nowMs);
  await db.collection('readers').doc(reader.uid).collection('explore').doc('current').set(doc);
  return doc;
}

/**
 * Where the reader lives, and nothing else of their backup: a search needs
 * to know whose cards about a place it may find, and the rest of a reader's
 * document is many times the size of the one field. Null when there is no
 * place, or none that can be read.
 */
export async function readPlace(db: Firestore, uid: string): Promise<Place | null> {
  const snap = await db.collection('readers').where(FieldPath.documentId(), '==', uid).select('place').limit(1).get();
  return snap.empty ? null : placeFromJson(snap.docs[0].get('place'));
}

/** The dates a reader should find dealt at [nowMs]: their today, and their tomorrow from the late afternoon. */
export function datesToPrepare(presence: Presence, nowMs: number): string[] {
  const tz = typeof presence.tz === 'number' ? presence.tz : 0;
  const today = localDate(nowMs, tz);
  return localHour(nowMs, tz) >= PREPARE_TOMORROW_FROM ? [today, shiftDate(today, 1)] : [today];
}

/** How often a reader's own shelf of Explore is made again: once a day, give or take the hour it runs at. */
export const SHELF_EVERY_MS = 20 * 3_600_000;

/**
 * What the hour has to do for a reader (nightly in index.ts): the dates of
 * [datesToPrepare] not yet in [dealt], and whether their shelf, made at
 * [shelfAt], is a day old. When it is nothing, the reader is not read at
 * all: reading them is two dozen documents, and most hours have nothing to
 * deal for most readers.
 */
export function hourFor(presence: Presence, nowMs: number, dealt: ReadonlySet<string>, shelfAt: unknown): { dates: string[]; shelf: boolean } {
  const dates = datesToPrepare(presence, nowMs).filter((d) => !dealt.has(d));
  const shelf = typeof shelfAt !== 'number' || nowMs - shelfAt > SHELF_EVERY_MS;
  return { dates, shelf };
}

/** Whether a date a phone asks for is one the server will deal: their local yesterday to two days on. */
export function askableDate(date: string, tz: number, nowMs: number): boolean {
  const today = localDate(nowMs, tz);
  const allowed = new Set([shiftDate(today, -1), today, shiftDate(today, 1), shiftDate(today, 2)]);
  return allowed.has(date);
}

/** How long the trace is kept: what the profile reads, and nothing older. */
export const KEEP_TRACE_DAYS = TRACE_DAYS;

/**
 * Clears the reader's trace older than [KEEP_TRACE_DAYS], the days dealt
 * more than a month ago, and the marks of the day's games, of the cards
 * asked to hear read aloud and of what the day's allowances counted, once
 * they stop nothing (daily.ts, listen.ts, meter.ts): the profile reads three
 * weeks, so nothing older says anything, and the privacy policy promises it
 * is cleared.
 */
export async function pruneReader(db: Firestore, uid: string, nowMs: number): Promise<number> {
  const ref = db.collection('readers').doc(uid);
  const traceBefore = new Date(nowMs - KEEP_TRACE_DAYS * 86_400_000).toISOString().slice(0, 10);
  const daysBefore = new Date(nowMs - 31 * 86_400_000).toISOString().slice(0, 10);
  // A mark is named from its day, `2026-11-25~five`, so it sorts by it.
  const marksBefore = new Date(nowMs - KEEP_MARK_DAYS * 86_400_000).toISOString().slice(0, 10);
  const [oldTrace, oldDays, oldMarks, oldListens, oldMeters, oldAsked] = await Promise.all([
    ref.collection('activity').where('__name__', '<', traceBefore).limit(60).get(),
    ref.collection('days').where('__name__', '<', daysBefore).limit(60).get(),
    ref.collection('daily').where('__name__', '<', marksBefore).limit(60).get(),
    // The cards asked to hear on a day (listen.ts): named by the day, and
    // nothing once the day is past.
    ref.collection('listen').where('__name__', '<', marksBefore).limit(60).get(),
    // What the day's allowances counted (meter.ts), named by the day too,
    // and the questions counted before them, at readers/{uid}/ai/{day}.
    ref.collection('meter').where('__name__', '<', marksBefore).limit(60).get(),
    ref.collection('ai').where('__name__', '<', marksBefore).limit(60).get(),
  ]);
  const docs = [...oldTrace.docs, ...oldDays.docs, ...oldMarks.docs, ...oldListens.docs, ...oldMeters.docs, ...oldAsked.docs];
  if (docs.length === 0) return 0;
  const batch = db.batch();
  for (const d of docs) batch.delete(d.ref);
  await batch.commit();
  return docs.length;
}

/**
 * The readers who stopped coming, cleared too ([pruneLapsed]): nightly
 * prunes only the readers here in the last fortnight, so without this the
 * trace of someone who left would outlive the three weeks the privacy
 * policy promises. Each lapsed reader is pruned at two ages after they
 * were last seen, each a two-day window so a missed night is caught the
 * next: when their whole trace has passed [KEEP_TRACE_DAYS], and again
 * when the last day dealt for them (dealt while they counted as here, up
 * to [ACTIVE_DAYS] and a day after they were seen) is past the month
 * [pruneReader] keeps. Ages in days, the window from the age on.
 */
export const LAPSED_AGES = [KEEP_TRACE_DAYS + 1, ACTIVE_DAYS + 1 + 31 + 1];
export const LAPSED_WINDOW_DAYS = 2;
/** At most this many readers in each window a night; the rest are logged, not lost silently. */
export const LAPSED_BATCH = 400;

/** The windows of `lastSeen`, `[from, to)` in ms, of the readers [pruneLapsed] clears at [nowMs]. */
export function lapsedWindows(nowMs: number): Array<{ from: number; to: number }> {
  return LAPSED_AGES.map((age) => ({
    from: nowMs - (age + LAPSED_WINDOW_DAYS) * 86_400_000,
    to: nowMs - age * 86_400_000,
  }));
}

/**
 * Prunes ([pruneReader], the same data and nothing more) the readers last
 * seen in [lapsedWindows], a bounded batch of each. Returns how many
 * readers were pruned, how many documents went, and whether a window had
 * more readers than the batch.
 */
export async function pruneLapsed(db: Firestore, nowMs: number): Promise<{ readers: number; cleared: number; full: boolean }> {
  let readers = 0, cleared = 0, full = false;
  for (const w of lapsedWindows(nowMs)) {
    const lapsed = await db.collection('presence')
      .where('lastSeen', '>=', w.from)
      .where('lastSeen', '<', w.to)
      .select()
      .limit(LAPSED_BATCH)
      .get();
    if (lapsed.docs.length >= LAPSED_BATCH) full = true;
    const width = 8;
    for (let i = 0; i < lapsed.docs.length; i += width) {
      const counts = await Promise.all(
        lapsed.docs.slice(i, i + width).map((d) => pruneReader(db, d.id, nowMs).catch(() => 0)),
      );
      for (const n of counts) cleared += n;
      readers += counts.length;
    }
  }
  return { readers, cleared, full };
}

/** Every trace, day, profile and shelf a reader had, when they last
 * listened (listen.ts), and their invitations: gone with their account. */
export async function forgetReader(db: Firestore, uid: string): Promise<void> {
  await db.recursiveDelete(db.collection('readers').doc(uid));
  await db.collection('presence').doc(uid).delete().catch(() => undefined);
  await db.collection('listeners').doc(uid).delete().catch(() => undefined);
  await forgetInvites(db, uid);
}

export { FieldValue };
export type { Card };
