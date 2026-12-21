import assert from 'node:assert/strict';
import { test } from 'node:test';

import { findPicture, licenceAllowed, plainCredit, subjectPicture, SUBJECT_PICTURES } from './newsPicture.js';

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
