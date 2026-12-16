// What one account, and one network address, may take in a UTC day, counted
// on the server where no phone can reach the counts: questions to Claude
// (Go deeper's and the coach's together), parts of books asked to hear,
// days dealt again on request, and the characters of new audio made for an
// address. How many each plan may take is a knob (knobs.ts), by the plan
// the server gives the reader (plan.ts).
//
// An account's counts are kept with it, readers/{uid}/meter/{day}, and go
// with it; the address's under the hash of the address and the day
// (addresses/{hash}, address.ts), with the day and the counts and nothing
// else, so a count names no account and no address. Both are taken in one
// transaction, so calls side by side cannot each find the last place free,
// and cleared after a few days (pruneReader, nightly). A question the
// budget then turns away is given back: it was not the reader's doing.
//
// Everybody's questions together are counted too, ai/{day}, as before the
// plans were the server's: a ceiling on calls that sits under the dollars
// the AI may spend (budget.ts), which is what really stops it.

import { FieldValue, type Firestore } from 'firebase-admin/firestore';

/** What is counted. */
export type Measure = 'ai' | 'books' | 'deals' | 'voice';

/** How many of a measure an account, the address and everybody may take in the day; a missing one is not counted against. */
export interface Allowance {
  account: number;
  address?: number;
  everyone?: number;
}

/** Which allowance was spent. */
export type Spent = 'account' | 'address' | 'everyone';

/** Where the day's counts are kept. */
export interface Meter {
  /**
   * Takes one [what] for [uid] on [day], and for the address [addressDay]
   * (its hash for the day, or null when it could not be read): 'ok' and
   * counted, or which allowance is spent, and nothing counted. With an
   * [item], one per item a day: an item the account already took today is
   * 'again', and counts nothing, whatever is left (the next minute of a
   * lesson begun is not cut off by the limit).
   */
  take(uid: string, addressDay: string | null, day: string, what: Measure, allow: Allowance, item?: string): Promise<'ok' | 'again' | Spent>;
  /** Gives back one [what] taken, and the [item] it was taken for. */
  giveBack(uid: string, addressDay: string | null, day: string, what: Measure, everyone: boolean, item?: string): Promise<void>;
  /** Whether [addressDay] may still have [chars] characters of new audio made on [day] within [most]. */
  mayMake(addressDay: string | null, chars: number, most: number): Promise<boolean>;
  /** Counts [chars] characters of new audio made for [addressDay] on [day]. */
  made(addressDay: string | null, day: string, chars: number): Promise<void>;
}

function count(v: unknown): number {
  return typeof v === 'number' && Number.isFinite(v) ? v : 0;
}

/** The counts in Firestore, as the top of this file says. */
export function firestoreMeter(db: Firestore, now: () => number = Date.now): Meter {
  const mine = (uid: string, day: string) => db.collection('readers').doc(uid).collection('meter').doc(day);
  const place = (key: string) => db.collection('addresses').doc(key);
  const everybody = (day: string) => db.collection('ai').doc(day);
  return {
    take: (uid, addressDay, day, what, allow, item) =>
      db.runTransaction(async (t) => {
        const a = mine(uid, day);
        const p = addressDay && allow.address !== undefined ? place(addressDay) : null;
        const e = what === 'ai' && allow.everyone !== undefined ? everybody(day) : null;
        const [am, pm, em] = await Promise.all([t.get(a), p ? t.get(p) : null, e ? t.get(e) : null]);
        const items = am.get(`${what}Items`);
        if (item && Array.isArray(items) && items.includes(item)) return 'again';
        if (count(am.get(what)) >= allow.account) return 'account';
        if (p && pm && count(pm.get(what)) >= (allow.address ?? Infinity)) return 'address';
        if (e && em && count(em.get('n')) >= (allow.everyone ?? Infinity)) return 'everyone';
        t.set(
          a,
          { [what]: FieldValue.increment(1), day, at: now(), ...(item ? { [`${what}Items`]: FieldValue.arrayUnion(item) } : {}) },
          { merge: true },
        );
        if (p) t.set(p, { [what]: FieldValue.increment(1), day }, { merge: true });
        if (e) t.set(e, { n: FieldValue.increment(1) }, { merge: true });
        return 'ok';
      }),
    async giveBack(uid, addressDay, day, what, everyone, item) {
      const batch = db.batch();
      batch.set(
        mine(uid, day),
        { [what]: FieldValue.increment(-1), ...(item ? { [`${what}Items`]: FieldValue.arrayRemove(item) } : {}) },
        { merge: true },
      );
      if (addressDay) batch.set(place(addressDay), { [what]: FieldValue.increment(-1), day }, { merge: true });
      if (everyone && what === 'ai') batch.set(everybody(day), { n: FieldValue.increment(-1) }, { merge: true });
      await batch.commit();
    },
    async mayMake(addressDay, chars, most) {
      if (!addressDay) return true;
      const snap = await place(addressDay).get();
      return count(snap.get('chars')) + chars <= most;
    },
    async made(addressDay, day, chars) {
      if (!addressDay || chars <= 0) return;
      await place(addressDay).set({ chars: FieldValue.increment(chars), day }, { merge: true });
    },
  };
}

/** The counts in memory, for the tests: accounts under uid/day, addresses under their hash, everybody under the day. */
export function memoryMeter(): Meter & {
  accounts: Map<string, Record<string, number>>;
  items: Map<string, Set<string>>;
  places: Map<string, Record<string, number>>;
  everyone: Map<string, number>;
} {
  const accounts = new Map<string, Record<string, number>>();
  const places = new Map<string, Record<string, number>>();
  const everyone = new Map<string, number>();
  const items = new Map<string, Set<string>>();
  const of = (m: Map<string, Record<string, number>>, k: string) => {
    let r = m.get(k);
    if (!r) {
      r = {};
      m.set(k, r);
    }
    return r;
  };
  return {
    accounts,
    items,
    places,
    everyone,
    async take(uid, addressDay, day, what, allow, item) {
      const a = of(accounts, `${uid}/${day}`);
      const had = items.get(`${uid}/${day}/${what}`) ?? new Set<string>();
      if (item && had.has(item)) return 'again';
      const p = addressDay && allow.address !== undefined ? of(places, addressDay) : null;
      const counted = what === 'ai' && allow.everyone !== undefined;
      if ((a[what] ?? 0) >= allow.account) return 'account';
      if (p && (p[what] ?? 0) >= (allow.address ?? Infinity)) return 'address';
      if (counted && (everyone.get(day) ?? 0) >= (allow.everyone ?? Infinity)) return 'everyone';
      a[what] = (a[what] ?? 0) + 1;
      if (p) p[what] = (p[what] ?? 0) + 1;
      if (counted) everyone.set(day, (everyone.get(day) ?? 0) + 1);
      if (item) items.set(`${uid}/${day}/${what}`, had.add(item));
      return 'ok';
    },
    async giveBack(uid, addressDay, day, what, all, item) {
      const a = of(accounts, `${uid}/${day}`);
      a[what] = (a[what] ?? 0) - 1;
      if (item) items.get(`${uid}/${day}/${what}`)?.delete(item);
      if (addressDay) {
        const p = of(places, addressDay);
        p[what] = (p[what] ?? 0) - 1;
      }
      if (all && what === 'ai') everyone.set(day, (everyone.get(day) ?? 0) - 1);
    },
    async mayMake(addressDay, chars, most) {
      if (!addressDay) return true;
      return ((places.get(addressDay)?.chars ?? 0) + chars) <= most;
    },
    async made(addressDay, _day, chars) {
      if (!addressDay || chars <= 0) return;
      const p = of(places, addressDay);
      p.chars = (p.chars ?? 0) + chars;
    },
  };
}

/** What making new audio asks of the address before and tells it after (listen.ts, books.ts). */
export interface Gate {
  /** Whether [chars] more characters may be read aloud for this caller today. */
  mayMake(chars: number): Promise<boolean>;
  /** [chars] characters were read aloud for this caller. */
  made(chars: number): Promise<void>;
}

/** The address's gate on new audio, [most] characters a day (audio.perAddressDayChars). */
export function addressGate(meter: Meter, addressDay: string | null, day: string, most: number): Gate {
  return {
    mayMake: (chars) => meter.mayMake(addressDay, chars, most),
    made: (chars) => meter.made(addressDay, day, chars),
  };
}

/** How long an address's day of counts is kept: today and yesterday, for the clocks on either side of UTC. */
export const KEEP_ADDRESS_DAYS = 2;

/**
 * Clears what counted addresses once it stops nothing: an address's day of
 * counts after [KEEP_ADDRESS_DAYS] (addresses/{hash}), a month's count of the
 * gifts one address opened once the month before last is over
 * (giftAddresses/{hash}), and the salt of every month before last
 * (secrets/address-{month}), after which last month's hashes can never be
 * matched to an address again. A few hundred at a time, every hour.
 */
export async function pruneCounts(db: Firestore, nowMs: number, most = 300): Promise<number> {
  const dayBefore = new Date(nowMs - KEEP_ADDRESS_DAYS * 86_400_000).toISOString().slice(0, 10);
  const now = new Date(nowMs);
  const lastMonth = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth() - 1, 1)).toISOString().slice(0, 7);
  const [days, months, salts] = await Promise.all([
    db.collection('addresses').where('day', '<', dayBefore).limit(most).get(),
    db.collection('giftAddresses').where('month', '<', lastMonth).limit(most).get(),
    db.collection('secrets').where('month', '<', lastMonth).limit(24).get(),
  ]);
  const docs = [...days.docs, ...months.docs, ...salts.docs.filter((d) => d.id.startsWith('address-'))];
  for (let i = 0; i < docs.length; i += 400) {
    const batch = db.batch();
    for (const d of docs.slice(i, i + 400)) batch.delete(d.ref);
    await batch.commit();
  }
  return docs.length;
}

/** Nothing new was read aloud: the caller's address has had its day's characters. */
export class AddressSpent extends Error {
  constructor() {
    super("the address's characters of new audio for the day are spent");
    this.name = 'AddressSpent';
  }
}
