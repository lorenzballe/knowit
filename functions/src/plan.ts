// The plan the server gives a reader, whatever the phone says of it: what
// decides how many questions to Claude, cards heard and parts of books an
// account may take in a day (knobs.ts, meter.ts).
//
// The phone says whether the reader holds Astute+ (presence/{uid}.plus),
// and it says the same for Astute+ bought, for the store's free trial, for
// the new reader's gift (trial.reverse, lib/state/gift.dart), which lives on
// the phone alone and which the store knows nothing of, and for a phone that
// only claims it: the presence is the phone's to write. So the server asks
// RevenueCat, which the app tells who the reader is by their account
// (lib/sync/subscription.dart):
//
// - "plus": RevenueCat says the account holds Astute+ bought, now.
// - "trial": RevenueCat says it holds Astute+ on the store's free trial or
//   as a week given (a friend's week, or one the owner granted); or the
//   phone says Astute+ and RevenueCat says nothing is held, which is the
//   gift, a reviewer's code, a developer's build or a phone that lies. That
//   last kind is given a window of its own, once: fourteen days, as long as
//   a gift may be (trial.giftDays), and a day's grace from the first time
//   the server sees it, after which
//   it is the free plan, whatever the phone goes on saying. A window is
//   opened only while the network address it is first seen from has opened
//   fewer than `gift.perAddressMonth` this month (address.ts), so making
//   account after account in one place opens no more of them.
// - "free": the phone says nothing is held, or a window is over or was
//   never opened.
//
// What RevenueCat said is kept with the account (readers/{uid}/plan/store),
// so it is asked at most every few hours while the answer is "held" and
// once a minute while it is "not held" (a purchase is heard of on the next
// ask); when RevenueCat cannot be reached, the last answer stands, and with
// none, the call is a trial's. Without RevenueCat's key (the deploy's
// stand-in), nothing can be checked, and the phone's word is taken as it
// always was.
//
// The window and the answer go with the account (onReaderDeleted). The
// month's count per address stays (giftAddresses/{hash}): it names no
// account, and it is what stops a deleted account from opening another.

import { FieldValue, type Firestore } from 'firebase-admin/firestore';

import { ENTITLEMENT, REVENUECAT_API, RevenueCatError, configured } from './invite.js';

export type Plan = 'free' | 'trial' | 'plus';

/** Why a plan is what it is, for the log. */
export type Why =
  /** The phone says nothing is held. */
  | 'free'
  /** RevenueCat says Astute+ is bought. */
  | 'paid'
  /** RevenueCat says the store's free trial, or a week given. */
  | 'store-trial'
  /** Nothing to check with: no RevenueCat key, so the phone is taken at its word. */
  | 'unchecked'
  /** RevenueCat did not answer, and had never answered for the account: a trial's plan for this call. */
  | 'unanswered'
  /** The phone says Astute+, nothing is held, and the window is open. */
  | 'window'
  /** The window is over. */
  | 'window-over'
  /** No window: too many opened from the address this month. */
  | 'window-refused';

/**
 * The longest gift the server covers, and a day's grace for clocks. The phone gives as many days as
 * `trial.giftDays` says (AppState.kGiftDaysKnob; seven since 28 December 2026): past fourteen, the days
 * after them are the free plan's here, so this must grow with it.
 */
export const GIFT_DAYS = 14;
export const WINDOW_MS = (GIFT_DAYS + 1) * 86_400_000;

/** How long an answer of RevenueCat's is trusted: hours while Astute+ is held, a minute while it is not. */
export const HELD_FRESH_MS = 6 * 3_600_000;
export const NOT_HELD_FRESH_MS = 60_000;

/** What RevenueCat says of an account now. */
export interface Held {
  held: boolean;
  /** Held on the store's free trial, or as a week given rather than bought. */
  trial: boolean;
  /** When what is held runs out; null when nothing is held, or it is held for life. */
  until: number | null;
}

/** An answer of RevenueCat's, as it is kept: and when it was given. */
export interface Verdict extends Held {
  at: number;
}

/**
 * What RevenueCat's customer (GET /subscribers/{id}) holds now: Astute+'s
 * entitlement running, or for life, and whether the subscription behind it
 * is on the store's free trial or was given (a promotional week).
 */
export function heldFrom(body: unknown, nowMs: number): Held {
  const subscriber = (body as { subscriber?: { entitlements?: unknown; subscriptions?: unknown } } | null)?.subscriber;
  const entitlements = subscriber?.entitlements as Record<string, Record<string, unknown> | undefined> | undefined;
  const plus = entitlements && typeof entitlements === 'object' ? entitlements[ENTITLEMENT] : undefined;
  const none: Held = { held: false, trial: false, until: null };
  if (!plus || typeof plus !== 'object') return none;
  let until: number | null = null;
  if (plus.expires_date !== null) {
    const ends = [plus.expires_date, plus.grace_period_expires_date]
      .map((d) => (typeof d === 'string' ? Date.parse(d) : NaN))
      .filter((ms) => Number.isFinite(ms));
    const last = ends.length ? Math.max(...ends) : NaN;
    if (!Number.isFinite(last) || last <= nowMs) return none;
    until = last;
  }
  const product = typeof plus.product_identifier === 'string' ? plus.product_identifier : '';
  const subscriptions = subscriber?.subscriptions as Record<string, Record<string, unknown> | undefined> | undefined;
  const sub = product && subscriptions && typeof subscriptions === 'object' ? subscriptions[product] : undefined;
  const trial = sub?.period_type === 'trial' || sub?.store === 'promotional' || product.startsWith('rc_promo');
  return { held: true, trial, until };
}

/** RevenueCat, as the plan asks it. Replaced in the tests. */
export interface Customers {
  held(uid: string, nowMs: number): Promise<Held>;
}

/** RevenueCat's REST API v1 with the project's secret key, or null when the key is not one (the deploy's stand-in). */
export function revenueCatCustomers(key: string | null | undefined, fetchFn: typeof fetch = fetch): Customers | null {
  if (!configured(key)) return null;
  const headers = { Authorization: `Bearer ${key.trim()}`, Accept: 'application/json' };
  return {
    async held(uid, nowMs) {
      const res = await fetchFn(`${REVENUECAT_API}/subscribers/${encodeURIComponent(uid)}`, { headers });
      if (!res.ok) throw new RevenueCatError(res.status, await res.text().catch(() => ''));
      return heldFrom(await res.json(), nowMs);
    },
  };
}

/** Where the plan's answers and windows are kept. */
export interface Plans {
  /** RevenueCat's last answer for [uid], or null for none. */
  verdict(uid: string): Promise<Verdict | null>;
  keep(uid: string, verdict: Verdict): Promise<void>;
  /**
   * Whether [uid]'s window is open at [nowMs], opening it now if it never
   * was: unless [addressMonth], the hash of the address it is first seen
   * from this month, has opened [perMonth] already, and then it is refused
   * for good. Null [addressMonth] (an address that could not be read)
   * opens it uncounted.
   */
  window(uid: string, addressMonth: string | null, perMonth: number, nowMs: number): Promise<'open' | 'over' | 'refused'>;
}

/** What the window holds once opened, or refused. */
interface Window {
  from?: number;
  until?: number;
  refused?: string;
  at?: number;
}

function windowState(w: Window, nowMs: number): 'open' | 'over' | 'refused' {
  if (w.refused) return 'refused';
  return typeof w.until === 'number' && w.until > nowMs ? 'open' : 'over';
}

/**
 * The plans in Firestore: RevenueCat's answer at readers/{uid}/plan/store,
 * the window at readers/{uid}/plan/gift (both the server's alone, and gone
 * with the account), and the windows opened from an address in a month at
 * giftAddresses/{hash}, a count and the month, naming nobody.
 */
export function firestorePlans(db: Firestore): Plans {
  const plan = (uid: string) => db.collection('readers').doc(uid).collection('plan');
  return {
    async verdict(uid) {
      const snap = await plan(uid).doc('store').get();
      if (!snap.exists) return null;
      const d = snap.data() as Partial<Verdict>;
      if (typeof d.held !== 'boolean' || typeof d.at !== 'number') return null;
      return { held: d.held, trial: d.trial === true, until: typeof d.until === 'number' ? d.until : null, at: d.at };
    },
    async keep(uid, verdict) {
      await plan(uid).doc('store').set(verdict);
    },
    window: (uid, addressMonth, perMonth, nowMs) =>
      db.runTransaction(async (t) => {
        const ref = plan(uid).doc('gift');
        const counted = addressMonth ? db.collection('giftAddresses').doc(addressMonth) : null;
        const [had, place] = await Promise.all([t.get(ref), counted ? t.get(counted) : Promise.resolve(null)]);
        if (had.exists) return windowState(had.data() as Window, nowMs);
        if (counted && place && (Number(place.get('n')) || 0) >= perMonth) {
          t.set(ref, { refused: 'address', at: nowMs });
          return 'refused';
        }
        t.set(ref, { from: nowMs, until: nowMs + WINDOW_MS, at: nowMs });
        if (counted) {
          t.set(counted, { n: FieldValue.increment(1), month: new Date(nowMs).toISOString().slice(0, 7) }, { merge: true });
        }
        return 'open';
      }),
  };
}

/** The plans in memory, for the tests. */
export function memoryPlans(): Plans & { verdicts: Map<string, Verdict>; windows: Map<string, Window>; places: Map<string, number> } {
  const verdicts = new Map<string, Verdict>();
  const windows = new Map<string, Window>();
  const places = new Map<string, number>();
  return {
    verdicts,
    windows,
    places,
    async verdict(uid) {
      return verdicts.get(uid) ?? null;
    },
    async keep(uid, verdict) {
      verdicts.set(uid, verdict);
    },
    async window(uid, addressMonth, perMonth, nowMs) {
      const had = windows.get(uid);
      if (had) return windowState(had, nowMs);
      if (addressMonth && (places.get(addressMonth) ?? 0) >= perMonth) {
        windows.set(uid, { refused: 'address', at: nowMs });
        return 'refused';
      }
      windows.set(uid, { from: nowMs, until: nowMs + WINDOW_MS, at: nowMs });
      if (addressMonth) places.set(addressMonth, (places.get(addressMonth) ?? 0) + 1);
      return 'open';
    },
  };
}

/** What working out a plan needs. */
export interface Planning {
  /** RevenueCat, or null without its key. */
  customers: Customers | null;
  plans: Plans;
  /** The hash of the caller's address for the month (address.ts), or null. */
  addressMonth: string | null;
  /** How many windows one address may open in a month (gift.perAddressMonth). */
  perMonth: number;
  nowMs: number;
}

/** Whether [v], kept at [v.at], can still be taken at [nowMs] without asking again. */
export function fresh(v: Verdict, nowMs: number): boolean {
  if (v.held) return (v.until === null || v.until > nowMs) && nowMs - v.at < HELD_FRESH_MS;
  return nowMs - v.at < NOT_HELD_FRESH_MS;
}

/**
 * The plan of [uid], whose phone says [says] it holds Astute+: see the top
 * of this file. Never throws for RevenueCat: an answer that does not come
 * leaves the last one standing, or a trial's plan for this call.
 */
export async function planOf(uid: string, says: boolean, p: Planning): Promise<{ plan: Plan; why: Why }> {
  if (!says) return { plan: 'free', why: 'free' };
  if (!p.customers) return { plan: 'plus', why: 'unchecked' };
  let verdict = await p.plans.verdict(uid);
  if (!verdict || !fresh(verdict, p.nowMs)) {
    try {
      const held = await p.customers.held(uid, p.nowMs);
      verdict = { ...held, at: p.nowMs };
      await p.plans.keep(uid, verdict);
    } catch {
      // RevenueCat did not answer: the last answer, when there is one, and
      // otherwise a trial's plan for this one call, kept nowhere.
      if (!verdict) return { plan: 'trial', why: 'unanswered' };
    }
  }
  const stillHeld = verdict.held && (verdict.until === null || verdict.until > p.nowMs);
  if (stillHeld) return verdict.trial ? { plan: 'trial', why: 'store-trial' } : { plan: 'plus', why: 'paid' };
  const window = await p.plans.window(uid, p.addressMonth, p.perMonth, p.nowMs);
  if (window === 'open') return { plan: 'trial', why: 'window' };
  return { plan: 'free', why: window === 'over' ? 'window-over' : 'window-refused' };
}
