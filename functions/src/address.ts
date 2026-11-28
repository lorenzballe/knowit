// Where a call comes from, as far as the server lets itself know it: never
// the network address itself, only a salted hash of it, made for one day or
// one month and useless after it.
//
// What the address is for: the allowances one address shares, whatever
// accounts it signs in with (meter.ts), and the gifts one address may open in
// a month (plan.ts). An account costs nothing to make, so a limit per account
// alone is a limit per however many accounts a script makes; the address is
// what such a script cannot change as cheaply.
//
// Which address. Google's front end adds the address it saw the call come
// from at the end of X-Forwarded-For, after anything the caller sent in the
// header itself (a caller can write the header, but only in front of
// Google's entry), so the last entry is the one to trust. Readers on one
// home or office connection share an address; on a phone network, an IPv4
// address is often shared by many strangers, and IPv6 gives each phone a
// block of its own, so an IPv6 address is taken by its first half (the /64),
// which one phone holds whole.
//
// What is kept. The address is hashed with a salt only the server holds
// (secrets/address-{month}, which no phone can read), with the day or the
// month it counts for, so two days' hashes of one address have nothing in
// common; the salt is new each month and the old one is deleted (nightly),
// after which nobody, the owner included, can turn last month's hashes back
// into addresses. The address itself is never written anywhere.

import { createHmac, randomBytes } from 'node:crypto';

import type { Firestore } from 'firebase-admin/firestore';

/** The headers of a request, as Express or a test gives them. */
export type Headers = Record<string, string | string[] | undefined>;

/**
 * The address a call came from: the last entry of X-Forwarded-For, the one
 * Google's front end added, or [fallback] (the socket's) when there is no
 * header. Null when neither says.
 */
export function callerAddress(headers: Headers | undefined, fallback?: string | null): string | null {
  const raw = headers?.['x-forwarded-for'];
  const said = Array.isArray(raw) ? raw.join(',') : raw;
  if (typeof said === 'string' && said.trim()) {
    const entries = said.split(',').map((e) => e.trim()).filter(Boolean);
    const last = entries.at(-1);
    if (last) return last;
  }
  return fallback?.trim() || null;
}

const IPV4 = /^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$/;

function ipv4(s: string): string | null {
  const m = IPV4.exec(s);
  if (!m) return null;
  const parts = m.slice(1).map(Number);
  return parts.every((p) => p <= 255) ? parts.join('.') : null;
}

/** The eight groups of an IPv6 address, or null when [s] is not one. */
function ipv6Groups(s: string): number[] | null {
  let text = s.toLowerCase();
  // A zone (fe80::1%en0) says nothing about the network.
  const zone = text.indexOf('%');
  if (zone >= 0) text = text.slice(0, zone);
  // An IPv4 tail (::ffff:1.2.3.4) is two groups.
  const tail = /(\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})$/.exec(text);
  if (tail) {
    const v4 = ipv4(tail[1]);
    if (!v4) return null;
    const [a, b, c, d] = v4.split('.').map(Number);
    text = `${text.slice(0, tail.index)}${((a << 8) | b).toString(16)}:${((c << 8) | d).toString(16)}`;
  }
  const halves = text.split('::');
  if (halves.length > 2) return null;
  const read = (part: string) => (part ? part.split(':') : []);
  const head = read(halves[0]);
  const rest = halves.length === 2 ? read(halves[1]) : [];
  const fill = 8 - head.length - rest.length;
  if (halves.length === 2 ? fill < 1 : fill !== 0) return null;
  const groups = [...head, ...Array(halves.length === 2 ? fill : 0).fill('0'), ...rest];
  if (groups.length !== 8 || groups.some((g) => !/^[0-9a-f]{1,4}$/.test(g))) return null;
  return groups.map((g) => parseInt(g, 16));
}

/**
 * The part of [address] that names one place: an IPv4 address whole (an
 * IPv6 one that only wraps an IPv4 address is that address), an IPv6
 * address by its /64, as `v6:` and its four groups. Null for anything that
 * is not an address.
 */
export function placeOf(address: string | null | undefined): string | null {
  if (!address) return null;
  const s = address.trim().replace(/^\[|\]$/g, '');
  const v4 = ipv4(s);
  if (v4) return v4;
  const groups = ipv6Groups(s);
  if (!groups) return null;
  // ::ffff:a.b.c.d, an IPv4 address as an IPv6 socket writes it.
  if (groups.slice(0, 5).every((g) => g === 0) && groups[5] === 0xffff) {
    return [groups[6] >> 8, groups[6] & 0xff, groups[7] >> 8, groups[7] & 0xff].join('.');
  }
  return `v6:${groups.slice(0, 4).map((g) => g.toString(16)).join(':')}`;
}

/** The hash an address is counted under for [period] (a day, yyyy-mm-dd, or a month, yyyy-mm): 32 hex characters. */
export function addressKey(salt: string, period: string, place: string): string {
  return createHmac('sha256', salt).update(`${period}|${place}`).digest('hex').slice(0, 32);
}

/** The salts, one a month. */
export interface Salts {
  /** [month]'s salt (yyyy-mm), made the first time it is asked for. */
  of(month: string): Promise<string>;
}

/** The salts in Firestore, secrets/address-{yyyy-mm}, which no phone may read (firestore.rules): made once, kept in memory. */
export function firestoreSalts(db: Firestore): Salts {
  const held = new Map<string, string>();
  return {
    async of(month) {
      const kept = held.get(month);
      if (kept) return kept;
      const ref = db.collection('secrets').doc(`address-${month}`);
      const salt = await db.runTransaction(async (t) => {
        const snap = await t.get(ref);
        const had = snap.get('salt');
        if (typeof had === 'string' && had.length >= 32) return had;
        const made = randomBytes(32).toString('hex');
        t.set(ref, { salt: made, month });
        return made;
      });
      held.set(month, salt);
      return salt;
    },
  };
}

/** The salts in memory, for the tests and for counting that is never written down. */
export function memorySalts(): Salts {
  const held = new Map<string, string>();
  return {
    async of(month) {
      let salt = held.get(month);
      if (!salt) {
        salt = randomBytes(32).toString('hex');
        held.set(month, salt);
      }
      return salt;
    },
  };
}

/** The hashes a call is counted under: its address's for the day and for the month; null for a call whose address could not be read. */
export interface Where {
  day: string | null;
  month: string | null;
}

/** [address]'s hashes for [day] (yyyy-mm-dd) and its month, from that month's salt. */
export async function whereFrom(salts: Salts, address: string | null, day: string): Promise<Where> {
  const place = placeOf(address);
  if (!place) return { day: null, month: null };
  const month = day.slice(0, 7);
  const salt = await salts.of(month);
  return { day: addressKey(salt, day, place), month: addressKey(salt, month, place) };
}

/**
 * So many calls an hour from one key, counted in this instance's memory
 * alone and forgotten after the hour: for the plain requests nobody signs in
 * to make (countStep), where a count kept in Firestore would cost more than
 * the call it guards. Holds at most [most] keys, the oldest let go first.
 */
export class Window {
  private readonly seen = new Map<string, { since: number; n: number }>();

  constructor(
    readonly limit: number,
    readonly ms: number = 3_600_000,
    readonly most: number = 20_000,
  ) {}

  /** Whether one more call from [key] fits in its window, counting it if it does. */
  take(key: string, nowMs: number): boolean {
    const had = this.seen.get(key);
    if (!had || nowMs - had.since >= this.ms) {
      this.seen.delete(key);
      if (this.seen.size >= this.most) {
        const oldest = this.seen.keys().next().value;
        if (oldest !== undefined) this.seen.delete(oldest);
      }
      this.seen.set(key, { since: nowMs, n: 1 });
      return this.limit >= 1;
    }
    if (had.n >= this.limit) return false;
    had.n++;
    return true;
  }
}
