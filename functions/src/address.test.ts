import assert from 'node:assert/strict';
import { test } from 'node:test';

import { Window, addressKey, callerAddress, memorySalts, placeOf, whereFrom } from './address.js';

test("the caller's address is the last of X-Forwarded-For, the one Google's front end added: what a caller writes in front of it is not taken", () => {
  assert.equal(callerAddress({ 'x-forwarded-for': '203.0.113.7' }), '203.0.113.7');
  // A caller who sends the header themselves only adds entries before Google's.
  assert.equal(callerAddress({ 'x-forwarded-for': '1.1.1.1, 198.51.100.2, 203.0.113.7' }), '203.0.113.7');
  assert.equal(callerAddress({ 'x-forwarded-for': ['9.9.9.9', '203.0.113.7'] }), '203.0.113.7');
  assert.equal(callerAddress({ 'x-forwarded-for': ' , 203.0.113.7 ,' }), '203.0.113.7');
  // Without the header, the socket's; with neither, nothing.
  assert.equal(callerAddress({}, '192.0.2.10'), '192.0.2.10');
  assert.equal(callerAddress({ 'x-forwarded-for': '   ' }, '192.0.2.10'), '192.0.2.10');
  assert.equal(callerAddress(undefined, undefined), null);
  assert.equal(callerAddress({}, ''), null);
});

test('an address names one place: an IPv4 address whole, an IPv6 one by the /64 a phone holds, and nothing that is not an address', () => {
  assert.equal(placeOf('203.0.113.7'), '203.0.113.7');
  assert.equal(placeOf('203.0.113.256'), null);
  // A phone's IPv6 addresses change within its /64: one place.
  assert.equal(placeOf('2001:db8:85a3:8d3:1319:8a2e:370:7348'), 'v6:2001:db8:85a3:8d3');
  assert.equal(placeOf('2001:db8:85a3:8d3::1'), 'v6:2001:db8:85a3:8d3');
  assert.equal(placeOf('[2001:DB8:85A3:8D3::ABCD]'), 'v6:2001:db8:85a3:8d3');
  assert.equal(placeOf('2001:db8::1'), 'v6:2001:db8:0:0');
  assert.equal(placeOf('fe80::1%en0'), 'v6:fe80:0:0:0');
  // An IPv4 address as an IPv6 socket writes it is that IPv4 address.
  assert.equal(placeOf('::ffff:203.0.113.7'), '203.0.113.7');
  assert.equal(placeOf('::ffff:cb00:7107'), '203.0.113.7');
  for (const bad of ['', 'unknown', '2001:db8::1::2', '1:2:3:4:5:6:7:8:9', '12345::', 'localhost', null, undefined]) {
    assert.equal(placeOf(bad), null, String(bad));
  }
});

test('what is kept is a salted hash for the day or the month: the same place hashes alike within its day, and otherwise has nothing in common', () => {
  const salt = 'a'.repeat(64);
  const day = addressKey(salt, '2026-11-28', '203.0.113.7');
  assert.match(day, /^[0-9a-f]{32}$/);
  assert.equal(addressKey(salt, '2026-11-28', '203.0.113.7'), day);
  assert.notEqual(addressKey(salt, '2026-11-29', '203.0.113.7'), day);
  assert.notEqual(addressKey(salt, '2026-11', '203.0.113.7'), day);
  assert.notEqual(addressKey('b'.repeat(64), '2026-11-28', '203.0.113.7'), day);
  assert.notEqual(addressKey(salt, '2026-11-28', '203.0.113.8'), day);
  assert.ok(!day.includes('203'));
});

test("a call's hashes for the day and the month come from that month's salt, and an address that cannot be read is counted nowhere", async () => {
  const salts = memorySalts();
  const one = await whereFrom(salts, '203.0.113.7', '2026-11-28');
  assert.ok(one.day && one.month);
  assert.notEqual(one.day, one.month);
  assert.deepEqual(await whereFrom(salts, '203.0.113.7', '2026-11-28'), one);
  const next = await whereFrom(salts, '203.0.113.7', '2026-11-29');
  assert.equal(next.month, one.month, 'the month is the same month');
  assert.notEqual(next.day, one.day);
  // A new month, a new salt: nothing in common with the last.
  const december = await whereFrom(salts, '203.0.113.7', '2026-12-01');
  assert.notEqual(december.month, one.month);
  assert.notEqual(await salts.of('2026-12'), await salts.of('2026-11'));
  assert.deepEqual(await whereFrom(salts, 'not an address', '2026-11-28'), { day: null, month: null });
  assert.deepEqual(await whereFrom(salts, null, '2026-11-28'), { day: null, month: null });
});

test("a window of memory alone holds so many calls an hour from one key, then lets the hour turn; and it never holds more keys than it may", () => {
  const w = new Window(3, 3_600_000, 2);
  assert.deepEqual([1, 2, 3, 4].map(() => w.take('a', 0)), [true, true, true, false]);
  assert.equal(w.take('b', 10), true, 'another key has its own');
  assert.equal(w.take('a', 3_599_999), false);
  assert.equal(w.take('a', 3_600_000), true, 'the hour turned');
  // A third key lets the oldest go, so a script cannot fill the memory.
  w.take('c', 20);
  assert.equal(w.take('b', 30), true);
  assert.equal(new Window(0).take('z', 0), false);
});
