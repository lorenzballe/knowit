import assert from 'node:assert/strict';
import { test } from 'node:test';

import { findPicture, licenceAllowed, plainCredit, standIns, subjectPicture, SUBJECT_PICTURES, wikiReader } from './newsPicture.js';

const wiki = (name: string | null) =>
  JSON.stringify({ query: { pages: { '1': name ? { pageimage: name } : {} } } });

const commons = (over: Record<string, unknown> = {}, meta: Record<string, unknown> = {}) =>
  JSON.stringify({
    query: {
      pages: {
        '2': {
          imageinfo: [
            {
              mime: 'image/jpeg',
              width: 3000,
              height: 2000,
              thumburl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/ab/X.jpg/1200px-X.jpg',
              descriptionurl: 'https://commons.wikimedia.org/wiki/File:X.jpg',
              extmetadata: {
                LicenseShortName: { value: 'CC BY-SA 4.0' },
                Artist: { value: '<a href="//commons.wikimedia.org/wiki/User:J">Jane &amp; Co</a>' },
                ...meta,
              },
              ...over,
            },
          ],
        },
      },
    },
  });

const get = (w: string | null, c: string | null) => async (url: string) =>
  url.includes('en.wikipedia.org') ? w : c;

test('licences: free to show and crop, never non-commercial or no-derivatives', () => {
  for (const ok of ['CC BY 4.0', 'CC BY-SA 3.0', 'CC0', 'Public domain', 'Attribution']) assert.ok(licenceAllowed(ok), ok);
  for (const no of ['CC BY-NC 4.0', 'CC BY-ND 2.0', 'CC BY-NC-SA 4.0', 'Fair use', '', 'Copyrighted']) {
    assert.ok(!licenceAllowed(no), no);
  }
});

test('a credit is plain words', () => {
  assert.equal(plainCredit('<a href="x">Jane &amp; Co</a>'), 'Jane & Co');
});

test('a free photograph with its maker is kept, with its page', async () => {
  const p = await findPicture(get(wiki('X.jpg'), commons()), 'European Central Bank');
  assert.deepEqual(p, {
    url: 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/ab/X.jpg/1200px-X.jpg',
    credit: 'Jane & Co',
    licence: 'CC BY-SA 4.0',
    page: 'https://commons.wikimedia.org/wiki/File:X.jpg',
  });
});

test('no picture when in doubt', async () => {
  assert.equal(await findPicture(get(wiki('X.jpg'), commons()), ''), null);
  assert.equal(await findPicture(get(wiki(null), commons()), 'T'), null);
  assert.equal(await findPicture(get(wiki('Logo.svg'), commons()), 'T'), null);
  assert.equal(await findPicture(get(wiki('X.jpg'), null), 'T'), null);
  assert.equal(await findPicture(get(wiki('X.jpg'), 'not json'), 'T'), null);
  assert.equal(await findPicture(get(wiki('X.jpg'), commons({ width: 400 })), 'T'), null);
  assert.equal(await findPicture(get(wiki('X.jpg'), commons({}, { Artist: { value: '' } })), 'T'), null);
  assert.equal(
    await findPicture(get(wiki('X.jpg'), commons({}, { LicenseShortName: { value: 'CC BY-NC 2.0' } })), 'T'),
    null,
  );
  assert.equal(await findPicture(get(wiki('X.jpg'), commons({ thumburl: 'https://evil.test/x.jpg' })), 'T'), null);
  assert.equal(
    await findPicture(async () => {
      throw new Error('down');
    }, 'T'),
    null,
  );
});

test('a subject has a picture of its own, and an unknown one the world\'s', async () => {
  const p = await subjectPicture(get(wiki('X.jpg'), commons()), 'economics');
  assert.ok(p && p.credit && p.licence);
  assert.ok(await subjectPicture(get(wiki('X.jpg'), commons()), 'no-such-subject'));
  for (const titles of Object.values(SUBJECT_PICTURES)) assert.ok(titles.length >= 2);
});

test("two stories of one subject stand under two pictures, while it has them", async () => {
  // Each article leads with a photograph of its own.
  const asked: string[] = [];
  const own = async (url: string): Promise<string> => {
    const u = new URL(url);
    if (u.hostname === 'en.wikipedia.org') {
      const name = `${(u.searchParams.get('titles') ?? '').replace(/\W+/g, '_')}.jpg`;
      asked.push(name);
      return wiki(name);
    }
    const file = (u.searchParams.get('titles') ?? '').replace(/^File:/, '');
    return commons({ thumburl: `https://upload.wikimedia.org/wikipedia/commons/thumb/a/ab/${file}/1200px-${file}` });
  };
  const shown = new Set<string>();
  for (let i = 0; i < SUBJECT_PICTURES.space.length; i++) {
    const p = await subjectPicture(own, 'space', shown);
    assert.ok(p && !shown.has(p.url), `the picture of story ${i + 1} is on another story`);
    shown.add(p.url);
  }
  const asks = asked.length;
  assert.ok(shown.has((await subjectPicture(own, 'space', shown))?.url ?? ''), 'all shown: one of them again');
  assert.equal(asked.length, asks, 'a picture found is not looked for again');
});

test('Wikipedia asked too fast is waited for as it says, while there is patience for it, and never by a phone', async () => {
  const waits: number[] = [];
  const busy = (times: number, after: string | null) => {
    let n = 0;
    return (async () =>
      n++ < times
        ? new Response('too many', { status: 429, headers: after ? { 'retry-after': after } : {} })
        : new Response('{"ok":1}')) as typeof fetch;
  };
  const rest = async (ms: number) => void waits.push(ms);
  assert.equal(await wikiReader(60_000, busy(2, '9'), rest)('u'), '{"ok":1}');
  assert.deepEqual(waits.splice(0), [9000, 9000]);
  // Without a number of seconds, five; one far too long is cut to thirty.
  assert.equal(await wikiReader(60_000, busy(1, null), rest)('u'), '{"ok":1}');
  assert.equal(await wikiReader(60_000, busy(1, '900'), rest)('u'), '{"ok":1}');
  assert.deepEqual(waits.splice(0), [5000, 30_000]);
  // The patience is for all that one reader asks, not for each question.
  const once = wikiReader(20_000, busy(99, '8'), rest);
  assert.equal(await once('u'), null);
  assert.equal(await once('v'), null);
  assert.deepEqual(waits.splice(0), [8000, 8000]);
  // A phone's own reader has none, and any other refusal is final.
  assert.equal(await wikiReader(0, busy(1, '1'), rest)('u'), null);
  const gone = (async () => new Response('', { status: 404 })) as typeof fetch;
  assert.equal(await wikiReader(60_000, gone, rest)('u'), null);
  assert.deepEqual(waits, []);
});

test("every story is given a photograph: its own is kept, the rest their subject's, as the document names them", async () => {
  const own = async (url: string): Promise<string> => {
    const u = new URL(url);
    const of = u.searchParams.get('titles') ?? '';
    if (u.hostname === 'en.wikipedia.org') return wiki(`${of.replace(/\W+/g, '_')}.jpg`);
    const file = of.replace(/^File:/, '');
    return commons({ thumburl: `https://upload.wikimedia.org/wikipedia/commons/thumb/a/ab/${file}/1200px-${file}` });
  };
  const mine = { url: 'https://upload.wikimedia.org/mine.jpg', credit: 'J', licence: 'CC0', page: 'https://commons.wikimedia.org/wiki/File:M.jpg' };
  const cards = [
    { topic: 'nature', scene: { picture: mine } },
    { topic: 'nature', scene: {} as { picture?: typeof mine } },
    { topic: 'nature', scene: {} as { picture?: typeof mine } },
    null,
    { topic: 'nature' },
  ];
  await standIns(own, cards, { ...SUBJECT_PICTURES, nature: ['Snowplow', 'Glacier'] });
  assert.equal(cards[0]!.scene!.picture, mine);
  assert.match(cards[1]!.scene!.picture!.url, /Snowplow/);
  assert.match(cards[2]!.scene!.picture!.url, /Glacier/);
});
