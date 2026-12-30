import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import { DOORS, REGION, checkDoors, knock, letIn, openDoor } from './doors.js';

const token = async () => 'tok';
const noPause = async () => {};

/** What Google says at a shut door: a page, not an answer. */
const PAGE = '<html><head><title>403 Forbidden</title></head><body><h1>Error: Forbidden</h1></body></html>';
const SIGN_IN = JSON.stringify({ error: { message: 'Sign in, even anonymously.', status: 'UNAUTHENTICATED' } });

/** Google, small: the functions' doors in front, and the policies behind. */
function google(shut: string[], { slow = 0, refuses = false } = {}) {
  const policies: Record<string, { bindings: { role: string; members: string[] }[]; etag: string }> = {};
  const closed = new Set(shut);
  const opening: Record<string, number> = {};
  const calls: string[] = [];
  const answer = (status: number, body: string) => new Response(body, { status });
  const fetcher = (async (input: string | URL | Request, init?: RequestInit) => {
    const url = String(input);
    calls.push(`${init?.method ?? 'GET'} ${url}`);
    const door = /cloudfunctions\.net\/(\w+)$/.exec(url);
    if (door) {
      const name = door[1];
      if (opening[name] !== undefined && opening[name]-- <= 0) closed.delete(name);
      return closed.has(name) ? answer(403, PAGE) : answer(401, SIGN_IN);
    }
    assert.equal((init?.headers as Record<string, string>).authorization, 'Bearer tok');
    const fn = /functions\/(\w+)$/.exec(url);
    if (fn) return answer(200, JSON.stringify({ serviceConfig: { service: `projects/p/locations/${REGION}/services/${fn[1].toLowerCase()}` } }));
    const name = shut.find((n) => url.includes(`/services/${n.toLowerCase()}:`));
    assert.ok(name, `nobody asked for ${url}`);
    const kept = (policies[name] ??= { bindings: [{ role: 'roles/run.viewer', members: ['user:a@b.c'] }], etag: 'e1' });
    if (url.includes(':getIamPolicy')) return answer(200, JSON.stringify(kept));
    if (refuses) return answer(403, JSON.stringify({ error: { message: 'Permission run.services.setIamPolicy denied' } }));
    policies[name] = (JSON.parse(String(init?.body)) as { policy: (typeof policies)[string] }).policy;
    opening[name] = slow;
    return answer(200, JSON.stringify(policies[name]));
  }) as typeof fetch;
  return { fetcher, calls, policies };
}

test('every function a phone calls by name has its door looked at', () => {
  const index = readFileSync(new URL('../src/index.ts', import.meta.url), 'utf8');
  const callables = [...index.matchAll(/export const (\w+) = onCall\b/g)].map((m) => m[1]);
  assert.ok(callables.length >= 12);
  assert.deepEqual([...DOORS].sort(), callables.sort());
  assert.ok(index.includes(`region: '${REGION}'`), 'the doors are where the functions are');
});

test('a door is open when the function answers, whatever it says, and shut when Google does', async () => {
  const saying = (status: number, body: string) => (async () => new Response(body, { status })) as unknown as typeof fetch;
  assert.equal(await knock('search', saying(401, SIGN_IN)), 'open');
  assert.equal(await knock('newsToday', saying(200, '{"result":{"cards":[]}}')), 'open');
  assert.equal(await knock('search', saying(403, PAGE)), 'shut');
  // Nobody can tell from these, and nothing is opened on a guess.
  assert.equal(await knock('search', saying(503, 'upstream connect error')), 'silent');
  assert.equal(await knock('search', saying(404, PAGE)), 'silent');
  assert.equal(await knock('search', (async () => { throw new Error('no line'); }) as unknown as typeof fetch), 'silent');
});

test('everybody let through, and what the policy held kept', () => {
  assert.deepEqual(letIn({ etag: 'e' }), { etag: 'e', bindings: [{ role: 'roles/run.invoker', members: ['allUsers'] }] });
  const held = { etag: 'e', bindings: [{ role: 'roles/run.viewer', members: ['user:a@b.c'] }, { role: 'roles/run.invoker', members: ['serviceAccount:x'] }] };
  const now = letIn(held);
  assert.deepEqual(now.bindings, [held.bindings[0], { role: 'roles/run.invoker', members: ['serviceAccount:x', 'allUsers'] }]);
  assert.deepEqual(held.bindings[1].members, ['serviceAccount:x'], 'what was read is not touched');
  assert.deepEqual(letIn(now), now, 'said twice, the same');
  // A rule with a condition stays the rule it was.
  const conditional = { role: 'roles/run.invoker', members: ['user:a@b.c'], condition: { expression: 'false' } };
  assert.deepEqual(letIn({ bindings: [conditional] }).bindings, [conditional, { role: 'roles/run.invoker', members: ['allUsers'] }]);
});

test('open doors are left alone, a shut one is opened and seen open', async () => {
  const g = google(['dealDay', 'search'], { slow: 3 });
  const found = await checkDoors(token, g.fetcher, noPause);
  assert.equal(found.length, DOORS.length);
  assert.deepEqual(found.filter((d) => d.was === 'shut').map((d) => [d.name, d.is, d.said]), [['dealDay', 'open', ''], ['search', 'open', '']]);
  assert.ok(found.filter((d) => d.was !== 'shut').every((d) => d.is === 'open'));
  // Only the two shut ones had their policy read or written.
  const touched = g.calls.filter((c) => !c.includes('cloudfunctions.net'));
  assert.equal(touched.length, 6);
  assert.ok(touched.every((c) => /dealday|search|dealDay/.test(c)));
  assert.deepEqual(g.policies.search, {
    bindings: [{ role: 'roles/run.viewer', members: ['user:a@b.c'] }, { role: 'roles/run.invoker', members: ['allUsers'] }],
    etag: 'e1',
    version: 3,
  });
});

test('a door that cannot be opened is said, and stops nothing', async () => {
  const refused = google(['search'], { refuses: true });
  const [one] = await checkDoors(token, refused.fetcher, noPause, ['search']);
  assert.equal(one.is, 'shut');
  assert.match(one.said, /HTTP 403.*setIamPolicy denied/);
  const never = google(['search'], { slow: 1000 });
  const [other] = await checkDoors(token, never.fetcher, noPause, ['search']);
  assert.deepEqual([other.is, other.said], ['shut', 'opened, and still shut three minutes later']);
  assert.match(await openDoor('search', async () => { throw new Error('no key'); }, never.fetcher), /no key/);
});
