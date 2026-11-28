import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  type Customers,
  HELD_FRESH_MS,
  type Held,
  NOT_HELD_FRESH_MS,
  type Planning,
  WINDOW_MS,
  heldFrom,
  memoryPlans,
  planOf,
  revenueCatCustomers,
} from './plan.js';

const NOW = Date.parse('2026-11-28T10:00:00Z');
const DAY = 86_400_000;

/** RevenueCat as a test answers it: what each account holds, counting the asks. */
function store(held: Record<string, Held> = {}): Customers & { asked: string[]; down: boolean } {
  const s = {
    asked: [] as string[],
    down: false,
    async held(uid: string) {
      s.asked.push(uid);
      if (s.down) throw new Error('RevenueCat is down');
      return held[uid] ?? { held: false, trial: false, until: null };
    },
  };
  return s;
}

const paid: Held = { held: true, trial: false, until: NOW + 30 * DAY };

function planning(customers: Customers | null, over: Partial<Omit<Planning, 'plans' | 'customers'>> = {}) {
  return { customers, plans: memoryPlans(), addressMonth: 'place-a' as string | null, perMonth: 5, nowMs: NOW, ...over };
}

test('a phone that says nothing is held is on the free plan, and RevenueCat is not asked', async () => {
  const s = store();
  assert.deepEqual(await planOf('ana', false, planning(s)), { plan: 'free', why: 'free' });
  assert.deepEqual(s.asked, []);
});

test("without RevenueCat's key nothing can be checked, and the phone is taken at its word, as it always was", async () => {
  assert.deepEqual(await planOf('ana', true, planning(null)), { plan: 'plus', why: 'unchecked' });
});

test('Astute+ bought is "plus"; the store\'s free trial and a week given are a trial', async () => {
  const s = store({
    bought: paid,
    trying: { held: true, trial: true, until: NOW + 3 * DAY },
    forever: { held: true, trial: false, until: null },
  });
  assert.deepEqual(await planOf('bought', true, planning(s)), { plan: 'plus', why: 'paid' });
  assert.deepEqual(await planOf('trying', true, planning(s)), { plan: 'trial', why: 'store-trial' });
  assert.deepEqual(await planOf('forever', true, planning(s)), { plan: 'plus', why: 'paid' });
});

test("what RevenueCat holds, read from its customer: running or for life, the store's trial and a promotional week told apart from a plan bought", () => {
  const customer = (entitlement: unknown, subscriptions: Record<string, unknown> = {}) => ({
    subscriber: { entitlements: entitlement === undefined ? {} : { astuto_pro: entitlement }, subscriptions },
  });
  assert.deepEqual(heldFrom(customer(undefined), NOW), { held: false, trial: false, until: null });
  assert.deepEqual(heldFrom(null, NOW), { held: false, trial: false, until: null });
  const ends = '2026-12-28T10:00:00Z';
  assert.deepEqual(
    heldFrom(customer({ expires_date: ends, product_identifier: 'astuto_annual' }, { astuto_annual: { period_type: 'normal', store: 'app_store' } }), NOW),
    { held: true, trial: false, until: Date.parse(ends) },
  );
  assert.deepEqual(
    heldFrom(customer({ expires_date: ends, product_identifier: 'astuto_annual' }, { astuto_annual: { period_type: 'trial', store: 'play_store' } }), NOW),
    { held: true, trial: true, until: Date.parse(ends) },
  );
  assert.equal(
    heldFrom(customer({ expires_date: ends, product_identifier: 'rc_promo_astuto_pro_custom' }, { rc_promo_astuto_pro_custom: { store: 'promotional' } }), NOW).trial,
    true,
  );
  // Run out: nothing held, unless the store's grace period still runs.
  assert.equal(heldFrom(customer({ expires_date: '2026-11-01T00:00:00Z' }), NOW).held, false);
  assert.equal(heldFrom(customer({ expires_date: '2026-11-01T00:00:00Z', grace_period_expires_date: '2026-11-30T00:00:00Z' }), NOW).held, true);
  assert.deepEqual(heldFrom(customer({ expires_date: null, product_identifier: 'astuto_life' }), NOW), { held: true, trial: false, until: null });
});

test('the gift, or a phone that only says Astute+: a window of fourteen days and a day, opened the first time it is seen, then the free plan whatever the phone says', async () => {
  const s = store();
  const p = planning(s);
  assert.deepEqual(await planOf('gift', true, p), { plan: 'trial', why: 'window' });
  assert.equal(p.plans.windows.get('gift')!.until, NOW + WINDOW_MS);
  assert.equal(WINDOW_MS, 15 * DAY);
  // Still open on its last day, and the same window, not a new one.
  assert.deepEqual(await planOf('gift', true, { ...p, nowMs: NOW + WINDOW_MS - 1 }), { plan: 'trial', why: 'window' });
  assert.equal(p.plans.places.get('place-a'), 1);
  assert.deepEqual(await planOf('gift', true, { ...p, nowMs: NOW + WINDOW_MS }), { plan: 'free', why: 'window-over' });
  // Bought after the gift: Astute+, whatever the window says.
  const later = store({ gift: { held: true, trial: false, until: NOW + 400 * DAY } });
  assert.deepEqual(await planOf('gift', true, { ...p, customers: later, nowMs: NOW + 20 * DAY }), { plan: 'plus', why: 'paid' });
});

test('one network address opens so many windows a month, and an account first seen past them never has one', async () => {
  const s = store();
  const p = planning(s, { perMonth: 2 });
  assert.equal((await planOf('one', true, p)).plan, 'trial');
  assert.equal((await planOf('two', true, p)).plan, 'trial');
  assert.deepEqual(await planOf('three', true, p), { plan: 'free', why: 'window-refused' });
  // Refused for good: another address later does not open it.
  assert.deepEqual(await planOf('three', true, { ...p, addressMonth: 'place-b', nowMs: NOW + DAY }), { plan: 'free', why: 'window-refused' });
  // Another address has windows of its own, and a month the address could not be read in counts nowhere.
  assert.equal((await planOf('four', true, { ...p, addressMonth: 'place-b' })).plan, 'trial');
  assert.equal((await planOf('five', true, { ...p, addressMonth: null })).plan, 'trial');
  assert.equal(p.plans.places.get('place-a'), 2);
  // Nought windows: the gift's AI and audio are the free plan's everywhere.
  assert.equal((await planOf('six', true, { ...p, addressMonth: 'place-c', perMonth: 0 })).plan, 'free');
});

test("RevenueCat's answer is trusted for hours while Astute+ is held, and for a minute while it is not, so a purchase is heard of on the next ask", async () => {
  const held: Record<string, Held> = { reader: paid };
  const s = store(held);
  const p = planning(s);
  await planOf('reader', true, p);
  await planOf('reader', true, { ...p, nowMs: NOW + HELD_FRESH_MS - 1 });
  assert.equal(s.asked.length, 1);
  await planOf('reader', true, { ...p, nowMs: NOW + HELD_FRESH_MS });
  assert.equal(s.asked.length, 2);

  const q = planning(store());
  const fresh = q.customers as ReturnType<typeof store>;
  assert.equal((await planOf('buyer', true, q)).why, 'window');
  assert.equal((await planOf('buyer', true, { ...q, nowMs: NOW + NOT_HELD_FRESH_MS - 1 })).why, 'window');
  assert.equal(fresh.asked.length, 1);
  // Bought a minute later: heard of at once.
  const bought = store({ buyer: paid });
  assert.deepEqual(await planOf('buyer', true, { ...q, customers: bought, nowMs: NOW + NOT_HELD_FRESH_MS }), { plan: 'plus', why: 'paid' });
});

test('RevenueCat not answering leaves its last answer standing; with none, the call is a trial\'s and nothing is kept or opened', async () => {
  const s = store({ reader: paid });
  const p = planning(s);
  assert.equal((await planOf('reader', true, p)).plan, 'plus');
  s.down = true;
  assert.deepEqual(await planOf('reader', true, { ...p, nowMs: NOW + HELD_FRESH_MS + 1 }), { plan: 'plus', why: 'paid' });
  assert.deepEqual(await planOf('stranger', true, p), { plan: 'trial', why: 'unanswered' });
  assert.equal(p.plans.verdicts.has('stranger'), false);
  assert.equal(p.plans.windows.has('stranger'), false);
});

test("RevenueCat is asked with the project's secret key for the account, and the deploy's stand-in is no key at all", async () => {
  assert.equal(revenueCatCustomers('not-configured'), null);
  assert.equal(revenueCatCustomers(undefined), null);
  const calls: { url: string; init?: RequestInit }[] = [];
  const fetcher = (async (url: string, init?: RequestInit) => {
    calls.push({ url, init });
    return new Response(JSON.stringify({ subscriber: { entitlements: {} } }), { status: 200 });
  }) as typeof fetch;
  const c = revenueCatCustomers('sk_abcdefghijkl', fetcher)!;
  assert.deepEqual(await c.held('uid/1', NOW), { held: false, trial: false, until: null });
  assert.equal(calls[0].url, 'https://api.revenuecat.com/v1/subscribers/uid%2F1');
  assert.equal((calls[0].init?.headers as Record<string, string>).Authorization, 'Bearer sk_abcdefghijkl');
  const failing = revenueCatCustomers('sk_abcdefghijkl', (async () => new Response('no', { status: 500 })) as typeof fetch)!;
  await assert.rejects(failing.held('x', NOW), /RevenueCat answered 500/);
});
