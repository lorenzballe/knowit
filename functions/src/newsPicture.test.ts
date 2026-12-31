import assert from 'node:assert/strict';
import { test } from 'node:test';

import { LOOKED_AT } from './newsPhotos.js';
import { findPictures, licenceAllowed, makerOf, plainCredit, standIns, SUBJECT_PICTURES, wikiReader } from './newsPicture.js';

/** What Commons says of [file], with [over] and [meta] in place of its own. */
const about = (file: string, over: Record<string, unknown> = {}, meta: Record<string, unknown> = {}) => ({
  mime: 'image/jpeg',
  width: 3000,
  height: 2000,
  thumburl: `https://upload.wikimedia.org/wikipedia/commons/thumb/a/ab/${file}/1200px-${file}`,
  descriptionurl: `https://commons.wikimedia.org/wiki/File:${file}`,
  extmetadata: {
    LicenseShortName: { value: 'CC BY-SA 4.0' },
    Artist: { value: '<a href="//commons.wikimedia.org/wiki/User:J">Jane &amp; Co</a>' },
    ...meta,
  },
  ...over,
});

/** A Wikipedia in small: each article is led by the file [leads] says, each
 * file is as [files] says; every question is kept in [asked]. */
const wikipedia =
  (
    leads: (title: string) => string | null = (title) => `${title.replace(/\W+/g, '_')}.jpg`,
    files: (file: string) => Record<string, unknown> = about,
    asked: URL[] = [],
  ) =>
  async (url: string): Promise<string> => {
    const u = new URL(url);
    asked.push(u);
    const pages = (u.searchParams.get('titles') ?? '').split('|').map((title, i) => [
      i,
      u.hostname === 'en.wikipedia.org'
        ? { title, pageimage: leads(title) ?? undefined }
        : { title, imageinfo: [files(title.replace(/^File:/, ''))] },
    ]);
    return JSON.stringify({ query: { pages: Object.fromEntries(pages) } });
  };

const picture = async (get: (url: string) => Promise<string | null>, title: string) =>
  (await findPictures(get, [title])).get(title) ?? null;

test('licences: free to show and crop, never non-commercial or no-derivatives', () => {
  for (const ok of ['CC BY 4.0', 'CC BY-SA 3.0', 'CC0', 'Public domain', 'Attribution', 'Copyrighted free use']) assert.ok(licenceAllowed(ok), ok);
  for (const no of ['CC BY-NC 4.0', 'CC BY-ND 2.0', 'CC BY-NC-SA 4.0', 'Fair use', '', 'Copyrighted']) {
    assert.ok(!licenceAllowed(no), no);
  }
});

test('a credit is plain words, said once, with no address', () => {
  assert.equal(plainCredit('<a href="x">Jane &amp; Co</a>'), 'Jane & Co');
  assert.equal(plainCredit('Unknown author<span style="display: none;">Unknown author</span>'), 'Unknown author');
  assert.equal(plainCredit('Richard Ling &lt;wikipedia@example.com&gt;'), 'Richard Ling');
  assert.equal(plainCredit('Photograph by Mike Peel ( <a href="x">www.example.net</a> ).'), 'Photograph by Mike Peel (www.example.net).');
});

test("a credit is its maker's name, not what the maker has to say", () => {
  assert.equal(
    makerOf('This photo was taken by Roman Bonnefoy (Romanceor [parlons-en]) . Feel free to use it, and tell me where.'),
    'Roman Bonnefoy (Romanceor [parlons-en])',
  );
  assert.equal(makerOf('St. James Photo Co.'), 'St. James Photo Co.');
  assert.equal(makerOf('ESO/G. Hüdepohl (atacamaphoto.com)'), 'ESO/G. Hüdepohl (atacamaphoto.com)');
  assert.ok(makerOf('x'.repeat(200)).length <= 80);
});

test('a free photograph with its maker is kept, with its page', async () => {
  assert.deepEqual(await picture(wikipedia(() => 'X.jpg'), 'European Central Bank'), {
    url: 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/ab/X.jpg/1200px-X.jpg',
    credit: 'Jane & Co',
    licence: 'CC BY-SA 4.0',
    page: 'https://commons.wikimedia.org/wiki/File:X.jpg',
  });
});

test('no picture when in doubt', async () => {
  const one = (over: Record<string, unknown> = {}, meta: Record<string, unknown> = {}) =>
    picture(wikipedia(() => 'X.jpg', (file) => about(file, over, meta)), 'T');
  assert.ok(await one());
  assert.equal(await picture(wikipedia(), ''), null);
  assert.equal(await picture(wikipedia(), 'Two|titles'), null);
  assert.equal(await picture(wikipedia(() => null), 'T'), null);
  assert.equal(await picture(wikipedia(() => 'Logo.svg'), 'T'), null);
  assert.equal(await one({ width: 400 }), null);
  assert.equal(await one({ mime: 'image/png' }), null);
  assert.equal(await one({}, { Artist: { value: '' } }), null);
  assert.equal(await one({}, { LicenseShortName: { value: 'CC BY-NC 2.0' } }), null);
  assert.equal(await one({ thumburl: 'https://evil.test/x.jpg' }), null);
  for (const answer of [null, 'not json', '{}', '{"query":{"pages":null}}']) {
    assert.equal(await picture(async () => answer, 'T'), null);
    const half = wikipedia(() => 'X.jpg');
    assert.equal(await picture(async (url) => (url.includes('en.wikipedia.org') ? half(url) : answer), 'T'), null);
  }
  assert.equal(
    await picture(async () => {
      throw new Error('down');
    }, 'T'),
    null,
  );
});

test("a paper's photographs are asked for together, each found by the title it was asked by", async () => {
  const asked: URL[] = [];
  const titles = Array.from({ length: 24 }, (_, i) => `Story ${i}`);
  const found = await findPictures(wikipedia(undefined, undefined, asked), [...titles, 'Story 3']);
  assert.deepEqual([...found.keys()], titles);
  assert.match(found.get('Story 7')!.url, /Story_7\.jpg$/);
  assert.equal(asked.length, 2, 'one question to Wikipedia, one to Commons');
  // No question names more than Wikipedia answers.
  const many = await findPictures(wikipedia(undefined, undefined, asked), Array.from({ length: 60 }, (_, i) => `Of many ${i}`));
  assert.equal(many.size, 60);
  for (const u of asked) assert.ok(u.searchParams.get('titles')!.split('|').length <= 50);
});

test('a name Wikipedia puts right still finds its photograph', async () => {
  const get = async (url: string): Promise<string> =>
    JSON.stringify({
      query: url.includes('en.wikipedia.org')
        ? {
            normalized: [{ from: 'the louvre', to: 'The louvre' }],
            redirects: [{ from: 'The louvre', to: 'Louvre' }],
            pages: { 1: { title: 'Louvre', pageimage: 'Louvre_at_night.jpg' }, '-1': { title: 'No such thing', missing: '' } },
          }
        : {
            normalized: [{ from: 'File:Louvre_at_night.jpg', to: 'File:Louvre at night.jpg' }],
            pages: { 2: { title: 'File:Louvre at night.jpg', imageinfo: [about('Louvre_at_night.jpg')] } },
          },
    });
  const found = await findPictures(get, ['the louvre', 'No such thing']);
  assert.deepEqual([...found.keys()], ['the louvre']);
});

test('the photographs a subject falls back on are kept here, each one the paper may show', () => {
  for (const titles of Object.values(SUBJECT_PICTURES)) assert.ok(titles.length >= 2);
  const named = [...new Set(Object.values(SUBJECT_PICTURES).flat())].sort();
  assert.deepEqual(Object.keys(LOOKED_AT).sort(), named, 'node tool/news/photos.mjs writes them');
  for (const [title, p] of Object.entries(LOOKED_AT)) {
    assert.match(p.url, /^https:\/\/[a-z]+\.wikimedia\.org\/.+\.jpe?g/i, title);
    assert.ok(p.page.startsWith('https://commons.wikimedia.org/wiki/File:'), title);
    assert.ok(licenceAllowed(p.licence) && p.credit === plainCredit(p.credit) && p.credit, title);
  }
});

test("a story without a photograph stands under one of its subject's, and not its neighbours', with nothing asked", async () => {
  const never = async (): Promise<string | null> => assert.fail('what is known is not asked for');
  type Told = { topic: string; scene: { picture?: { url: string } } };
  const told = (topic: string, n: number): Told[] => Array.from({ length: n }, () => ({ topic, scene: {} }));
  for (const [topic, titles] of Object.entries(SUBJECT_PICTURES)) {
    const cards = told(topic, titles.length + 1);
    await standIns(never, cards);
    const urls = cards.map((c) => c.scene.picture!.url);
    assert.deepEqual(urls.slice(0, -1), titles.map((t) => LOOKED_AT[t].url));
    assert.equal(urls.at(-1), urls[0], 'all taken: the first again');
  }
  const stray = told('no-such-subject', 1);
  await standIns(never, stray);
  assert.equal(stray[0].scene.picture!.url, LOOKED_AT[SUBJECT_PICTURES.world[0]].url);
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
  // No answer at all is asked for again, and the time it was listened for is
  // patience spent: it ends, however long the silence.
  let calls = 0;
  const silent = (times: number) =>
    (async () => {
      if (calls++ < times) throw new Error('timeout');
      return new Response('{"ok":1}');
    }) as typeof fetch;
  assert.equal(await wikiReader(60_000, silent(1), rest)('u'), '{"ok":1}');
  calls = 0;
  assert.equal(await wikiReader(60_000, silent(99), rest)('u'), null);
  assert.equal(calls, 5);
  calls = 0;
  assert.equal(await wikiReader(0, silent(99), rest)('u'), null);
  assert.equal(calls, 1);
});

test("a story's own photograph is kept, and the rest are the ones the document names, asked for once", async () => {
  const asked: URL[] = [];
  const get = wikipedia(undefined, undefined, asked);
  const mine = { url: 'https://upload.wikimedia.org/mine.jpg', credit: 'J', licence: 'CC0', page: 'https://commons.wikimedia.org/wiki/File:M.jpg' };
  const paper = () => [
    { topic: 'nature', scene: { picture: mine } },
    { topic: 'nature', scene: {} as { picture?: typeof mine } },
    { topic: 'nature', scene: {} as { picture?: typeof mine } },
    null,
    { topic: 'nature' },
  ];
  const cards = paper();
  const of = { ...SUBJECT_PICTURES, nature: ['Snowplow', 'Glacier'] };
  await standIns(get, cards, of);
  assert.equal(cards[0]!.scene!.picture, mine);
  assert.match(cards[1]!.scene!.picture!.url, /Snowplow/);
  assert.match(cards[2]!.scene!.picture!.url, /Glacier/);
  assert.equal(asked.length, 2);
  await standIns(get, paper(), of);
  assert.equal(asked.length, 2, 'a picture found is not looked for again');
});
