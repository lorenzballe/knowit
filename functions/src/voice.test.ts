import assert from 'node:assert/strict';
import { test } from 'node:test';

import { memoryBookLedger, memoryBookShelf } from './books.js';
import { Knobs } from './knobs.js';
import { VoiceRefused, type Voice } from './listen.js';
import { addressGate, memoryMeter } from './meter.js';
import {
  LEAST_PART,
  MOST_AHEAD,
  MOST_CLIP,
  MOST_PARTED,
  MOST_STORIES,
  ONE_PART,
  PART_CHARS,
  type VoicePart,
  itemOf,
  makeAhead,
  partsOf,
  textOf,
  type NewsStory,
  VOICE_MONTH_CHARS,
  type VoiceListening,
  WEEK_INTRO,
  WEEK_OUTRO,
  COURSES_FRESH_MS,
  COURSES_URL,
  COURSES_VERSION_URL,
  bundledLessons,
  deskName,
  fit,
  hearVoice,
  lessonSpoken,
  lessonsReader,
  newsSpoken,
  nextDayIso,
  parseCourses,
  readVoiceAsk,
  storySpoken,
  voiceClipKey,
} from './voice.js';

const DAY = '2026-12-15';
const NOW = Date.UTC(2026, 11, 15, 18, 30);

function story(id: string, over: Partial<NewsStory> = {}, scene: NewsStory['scene'] = {}): NewsStory {
  return {
    id,
    topic: 'economics',
    answer: `Why ${id} matters, in a sentence.`,
    scene: {
      headline: `Headline of ${id}`,
      summary: `Two lines under ${id}.`,
      points: [`A point of ${id}.`, `Another point of ${id}.`],
      simply: `${id}, simply.`,
      panels: [{ text: `First step of ${id}.` }],
      ...scene,
    },
    ...over,
  };
}

const STORIES = new Map<string, NewsStory>([
  ['news-a', story('news-a')],
  ['news-b', story('news-b', { topic: 'science' })],
  ['news-w', story('news-w', { topic: 'world' })],
]);

/** A document of courses as tool/courses/bundle.py publishes it. */
function coursesDoc(hash: string, lessons: { id: string; title: string; paragraphs: string[] }[]): string {
  return JSON.stringify({
    schema: 1,
    hash,
    courses: [
      {
        id: 'test-economics',
        subject: 'economics',
        title: 'A fixture course',
        line: 'Only in the tests.',
        themes: [],
        parts: [
          {
            title: 'First part',
            lessons: lessons.map((l) => ({ ...l, kind: 'read', minutes: 3, sources: [{ title: 'Fixture' }] })),
          },
        ],
      },
    ],
  });
}

const LESSONS = parseCourses(
  coursesDoc('h1', [{ id: 'economics-0-0', title: 'Where it all starts', paragraphs: ['First, a question.', 'Then 2 × 3 is six.'] }]),
);

function fakeVoice(): Voice & { asked: string[] } {
  const asked: string[] = [];
  return {
    asked,
    async speak(text) {
      asked.push(text);
      return { audio: Buffer.alloc(16_000 * 3), chars: text.length };
    },
  };
}

function refusing(why: 'key' | 'credit'): Voice {
  return {
    async speak() {
      throw new VoiceRefused(why, why === 'key' ? 401 : 402, '{}');
    },
  };
}

type Hearing = VoiceListening & { shelf: ReturnType<typeof memoryBookShelf>; ledger: ReturnType<typeof memoryBookLedger> };

/** A reader on [plan] with [perDay] clips a day, counted in a memory meter. */
function hearing(over: Partial<VoiceListening> = {}, meter = memoryMeter(), uid = 'reader'): Hearing & { meter: ReturnType<typeof memoryMeter> } {
  const perDay = over.perDay ?? 5;
  return {
    configured: true,
    source: { stories: async () => STORIES, lessons: () => LESSONS },
    shelf: memoryBookShelf(),
    ledger: memoryBookLedger(VOICE_MONTH_CHARS),
    voice: fakeVoice(),
    month: DAY.slice(0, 7),
    plan: 'free',
    perDay,
    nowMs: NOW,
    take: async (item: string) => {
      const r = await meter.take(uid, null, DAY, 'voice', { account: perDay }, item);
      return r === 'ok' || r === 'again' ? r : false;
    },
    giveBack: (item: string) => meter.giveBack(uid, null, DAY, 'voice', false, item),
    pause: async () => {},
    ...over,
    meter,
  } as Hearing & { meter: ReturnType<typeof memoryMeter> };
}

test('an ask names a lesson, or one to sixteen distinct stories, never words', () => {
  assert.deepEqual(readVoiceAsk({ kind: 'lesson', lesson: 'economics-0-0' }), { kind: 'lesson', lesson: 'economics-0-0' });
  assert.deepEqual(readVoiceAsk({ kind: 'news', stories: ['news-a'] }), { kind: 'news', stories: ['news-a'], brief: false });
  assert.deepEqual(readVoiceAsk({ kind: 'news', stories: ['news-a', 'news-b'], brief: true }), {
    kind: 'news',
    stories: ['news-a', 'news-b'],
    brief: true,
  });
  assert.equal(readVoiceAsk({ text: 'say anything' }), null);
  assert.equal(readVoiceAsk({ kind: 'lesson', lesson: 'has spaces in it' }), null);
  assert.equal(readVoiceAsk({ kind: 'news', stories: [] }), null);
  assert.equal(readVoiceAsk({ kind: 'news', stories: ['a', 'a'] }), null);
  assert.equal(readVoiceAsk({ kind: 'news', stories: Array.from({ length: MOST_STORIES + 1 }, (_, i) => `s${i}`) }), null);
  assert.equal(readVoiceAsk(null), null);
});

test('a story reads as the phone reads it: headline, lines, points, simply, why', () => {
  assert.deepEqual(storySpoken(STORIES.get('news-a')!), [
    'Headline of news-a',
    'Two lines under news-a.',
    'A point of news-a.',
    'Another point of news-a.',
    'news-a, simply.',
    'Why news-a matters, in a sentence.',
  ]);
  const two = newsSpoken([STORIES.get('news-a')!, STORIES.get('news-b')!], false);
  assert.ok(two.startsWith('Headline of news-a'));
  assert.ok(two.indexOf('Headline of news-b') > two.indexOf('Why news-a matters'));
});

test("the week's briefing names each desk as it comes, with headline and line", () => {
  const text = newsSpoken([STORIES.get('news-w')!, STORIES.get('news-a')!, STORIES.get('news-b')!], true);
  assert.equal(
    text,
    [
      WEEK_INTRO,
      'World.',
      'Headline of news-w. Two lines under news-w.',
      'Economics.',
      'Headline of news-a. Two lines under news-a.',
      'Science.',
      'Headline of news-b. Two lines under news-b.',
      WEEK_OUTRO,
    ].join('\n\n'),
  );
  assert.equal(deskName(story('x', { topic: 'human_body' })), 'Human body');
});

test('a lesson reads as its script, signs said as words; too long is cut at a sentence', () => {
  assert.equal(lessonSpoken(LESSONS.get('economics-0-0')!), 'Where it all starts\n\nFirst, a question.\n\nThen 2 times 3 is six.');
  const long = fit('A sentence here. '.repeat(1000));
  assert.ok(long.length <= MOST_CLIP && long.endsWith('.'));
});

test('the deploy carries the published document of courses, the same bytes as the site', async () => {
  const { readFileSync } = await import('node:fs');
  const deployed = readFileSync(new URL('../data/courses.json', import.meta.url), 'utf8');
  const site = readFileSync(new URL('../../web/courses/courses.json', import.meta.url), 'utf8');
  assert.equal(deployed, site, 'run python3 tool/courses/bundle.py');
  const lessons = bundledLessons();
  const doc = JSON.parse(deployed) as { hash: string; courses: { parts: { lessons: unknown[] }[] }[] };
  assert.equal(lessons.hash, doc.hash);
  const count = doc.courses.reduce((n, c) => n + c.parts.reduce((m, p) => m + p.lessons.length, 0), 0);
  assert.equal(lessons.size, count);
});

test('a document of courses is read part by part; anything else is no lesson', () => {
  assert.equal(LESSONS.hash, 'h1');
  assert.deepEqual(LESSONS.get('economics-0-0'), {
    title: 'Where it all starts',
    paragraphs: ['First, a question.', 'Then 2 × 3 is six.'],
  });
  assert.equal(parseCourses('not json').size, 0);
  assert.equal(parseCourses('{"courses": 3}').size, 0);
  const empty = parseCourses(coursesDoc('h2', [{ id: 'x-1', title: 'No words', paragraphs: ['  '] }]));
  assert.equal(empty.size, 0);
});

/** A site that answers [routes], counting what it was asked. */
function site(routes: Record<string, () => Response>): typeof fetch & { asked: string[] } {
  const asked: string[] = [];
  const f = (async (url: string | URL | Request) => {
    const u = String(url);
    asked.push(u);
    const r = routes[u];
    return r ? r() : new Response('', { status: 404 });
  }) as typeof fetch & { asked: string[] };
  f.asked = asked;
  return f;
}

test('a course published after the deploy is read aloud with no deploy', async () => {
  let now = 0;
  const newer = coursesDoc('h9', [{ id: 'new-course-1', title: 'A new lesson', paragraphs: ['Published today.'] }]);
  const f = site({
    [COURSES_VERSION_URL]: () => Response.json({ schema: 1, hash: 'h9' }),
    [COURSES_URL]: () => new Response(newer),
  });
  const read = lessonsReader(f, () => LESSONS, () => now);
  const got = await read();
  assert.equal(got.hash, 'h9');
  assert.ok(got.get('new-course-1'));
  // Asked again within the ten minutes: the note is not asked.
  now += COURSES_FRESH_MS - 1;
  await read();
  assert.equal(f.asked.length, 2);
  // Past them, the note names the same document: only the note is asked.
  now += 2;
  assert.equal((await read()).hash, 'h9');
  assert.deepEqual(f.asked.slice(2), [COURSES_VERSION_URL]);
});

test('the courses in hand stand when the site is out, or serves a stale copy', async () => {
  const down = lessonsReader(site({}), () => LESSONS, () => 0);
  assert.equal(await down(), LESSONS);
  const stale = lessonsReader(
    site({
      [COURSES_VERSION_URL]: () => Response.json({ hash: 'h9' }),
      [COURSES_URL]: () => new Response(coursesDoc('h8', [])),
    }),
    () => LESSONS,
    () => 0,
  );
  assert.equal(await stale(), LESSONS);
  const throwing = lessonsReader((async () => {
    throw new Error('offline');
  }) as typeof fetch, () => LESSONS, () => 0);
  assert.equal(await throwing(), LESSONS);
});

test('a lesson is read once, then kept for every reader', async () => {
  const meter = memoryMeter();
  const one = hearing({}, meter, 'one');
  const first = await hearVoice({ kind: 'lesson', lesson: 'economics-0-0' }, one);
  assert.ok('url' in first);
  assert.equal(first.seconds, 3);
  const two = hearing({ shelf: one.shelf, ledger: one.ledger, voice: one.voice }, meter, 'two');
  const again = await hearVoice({ kind: 'lesson', lesson: 'economics-0-0' }, two);
  assert.deepEqual(again, first);
  assert.equal((one.voice as ReturnType<typeof fakeVoice>).asked.length, 1);
  assert.equal(one.ledger.spend.get('2026-12')?.clips, 1);
  assert.equal(one.shelf.kept.size, 1);
  assert.ok(one.shelf.kept.has(voiceClipKey(lessonSpoken(LESSONS.get('economics-0-0')!))));
});

test('what the server does not hold is nothing, and costs the reader nothing', async () => {
  const h = hearing();
  assert.deepEqual(await hearVoice({ kind: 'lesson', lesson: 'nope-0-0' }, h), { none: 'nothing' });
  assert.deepEqual(await hearVoice({ kind: 'news', stories: ['news-a', 'gone'], brief: false }, h), { none: 'nothing' });
  assert.equal(h.meter.accounts.get(`reader/${DAY}`)?.voice ?? 0, 0);
});

test('past their clips of the day a reader is told so, with the plan and when it turns', async () => {
  const h = hearing({ perDay: 2 });
  for (const id of ['news-a', 'news-b']) {
    assert.ok('url' in (await hearVoice({ kind: 'news', stories: [id], brief: false }, h)));
  }
  assert.deepEqual(await hearVoice({ kind: 'news', stories: ['news-w'], brief: false }, h), {
    none: 'limit',
    plan: 'free',
    perDay: 2,
    resets: '2026-12-16T00:00:00.000Z',
  });
  const plus = hearing({ perDay: 0, plan: 'plus' });
  const told = await hearVoice({ kind: 'lesson', lesson: 'economics-0-0' }, plus);
  assert.equal('none' in told && told.none, 'limit');
  assert.equal('plan' in told && told.plan, 'plus');
});

test('the default limits: a few on the free plan, plenty on Astute+, tunable remotely', () => {
  const k = Knobs.of({});
  assert.equal(k.number('voice.freePerDay'), 5);
  assert.ok(k.number('voice.freePerDay') < k.number('voice.trialPerDay'));
  assert.ok(k.number('voice.trialPerDay') <= k.number('voice.plusPerDay'));
  assert.equal(k.number('voice.monthChars'), VOICE_MONTH_CHARS);
  const tuned = Knobs.of({ app: { tunables: { 'voice.freePerDay': 2, 'voice.plusPerDay': 100 } } });
  assert.equal(tuned.number('voice.freePerDay'), 2);
  assert.equal(tuned.number('voice.plusPerDay'), 100);
});

test('the month spent: unavailable, nothing read, and the reader given their clip back', async () => {
  const h = hearing({ ledger: memoryBookLedger(10) });
  assert.deepEqual(await hearVoice({ kind: 'lesson', lesson: 'economics-0-0' }, h), { none: 'unavailable', why: 'spent' });
  assert.equal((h.voice as ReturnType<typeof fakeVoice>).asked.length, 0);
  assert.equal(h.meter.accounts.get(`reader/${DAY}`)?.voice, 0);
});

test('an address past its new audio of the day, a missing bucket, a refusing voice, no key', async () => {
  const meter = memoryMeter();
  const gated = hearing({ gate: addressGate(meter, 'addr', DAY, 10) });
  assert.deepEqual(await hearVoice({ kind: 'lesson', lesson: 'economics-0-0' }, gated), {
    none: 'unavailable',
    why: 'address',
    until: 'tomorrow',
  });
  const noBucket = hearing({ shelf: memoryBookShelf('b', false) });
  assert.deepEqual(await hearVoice({ kind: 'lesson', lesson: 'economics-0-0' }, noBucket), { none: 'unavailable', why: 'storage' });
  assert.deepEqual(await hearVoice({ kind: 'lesson', lesson: 'economics-0-0' }, hearing({ voice: refusing('credit') })), {
    none: 'unavailable',
    why: 'credit',
  });
  assert.deepEqual(await hearVoice({ kind: 'lesson', lesson: 'economics-0-0' }, hearing({ voice: refusing('key') })), {
    none: 'not-configured',
  });
  assert.deepEqual(await hearVoice({ kind: 'lesson', lesson: 'economics-0-0' }, hearing({ configured: false })), {
    none: 'not-configured',
  });
});

test('the day turns at UTC midnight', () => {
  assert.equal(nextDayIso(Date.UTC(2026, 11, 31, 23, 59)), '2027-01-01T00:00:00.000Z');
});

// ── A part at a time ─────────────────────────────────────────────────────

/** A long lesson: [n] paragraphs of a few sentences each, every sentence its own. */
function longLesson(n: number): { id: string; title: string; paragraphs: string[] } {
  return {
    id: 'long-0-0',
    title: 'A long lesson',
    paragraphs: Array.from({ length: n }, (_, i) =>
      Array.from({ length: 4 }, (_, j) => `Paragraph ${i} says thing ${j}, at a steady length to read aloud well.`).join(' '),
    ),
  };
}

const LONG = parseCourses(coursesDoc('h3', [longLesson(60), { id: 'short-0-0', title: 'Short', paragraphs: ['One line.'] }]));
const LONG_TEXT = lessonSpoken(LONG.get('long-0-0')!, MOST_PARTED);

test('a long text is cut into parts of about a minute, at the ends of sentences', () => {
  assert.ok(LONG_TEXT.length > MOST_CLIP, 'longer than one clip may read whole');
  const parts = partsOf(LONG_TEXT);
  assert.ok(parts.length > 10);
  for (const [i, p] of parts.entries()) {
    assert.ok(p.length <= PART_CHARS + LEAST_PART, `part ${i} is ${p.length}`);
    assert.ok(/[.!?]$/.test(p), `part ${i} ends a sentence: …${p.slice(-20)}`);
    if (i < parts.length - 1) assert.ok(p.length > PART_CHARS / 2, `part ${i} is not tiny`);
  }
  // Nothing lost, nothing added: the parts are the text, in order.
  assert.equal(parts.join(' ').replace(/\s+/g, ' '), LONG_TEXT.replace(/\s+/g, ' '));
  // The same text is always cut the same way.
  assert.deepEqual(partsOf(LONG_TEXT), parts);
});

test('a short text is one part; a tiny tail joins the part before; a huge sentence is cut at a comma', () => {
  assert.deepEqual(partsOf('One line.'), ['One line.']);
  const short = 'A sentence of a story. '.repeat(Math.floor(ONE_PART / 24)).trim();
  assert.equal(partsOf(short).length, 1);
  const text = `${'A sentence long enough to count for something here. '.repeat(30)}End.`;
  const parts = partsOf(text);
  assert.ok(parts.at(-1)!.endsWith('End.') && parts.at(-1)!.length > LEAST_PART);
  const run = `${'word, '.repeat(400)}end.`;
  const cut = partsOf(run);
  assert.ok(cut.length > 1 && cut.every((p) => p.length <= PART_CHARS));
  assert.deepEqual(partsOf(''), []);
});

test("a long story's first part is the same alone and first among others", () => {
  const long = story('news-long', {}, { summary: 'A line of the summary that goes on for a while. '.repeat(40) });
  const alone = partsOf(newsSpoken([long], false, MOST_PARTED))[0];
  const first = partsOf(newsSpoken([long, STORIES.get('news-a')!, STORIES.get('news-b')!], false, MOST_PARTED))[0];
  assert.equal(first, alone);
});

test('an ask may name a part; a bad part is no ask; an older build names none', () => {
  assert.deepEqual(readVoiceAsk({ kind: 'lesson', lesson: 'long-0-0', part: 3 }), { kind: 'lesson', lesson: 'long-0-0', part: 3 });
  assert.deepEqual(readVoiceAsk({ kind: 'news', stories: ['a'], part: 0 }), { kind: 'news', stories: ['a'], brief: false, part: 0 });
  for (const part of [-1, 1.5, '2', 10_000]) {
    assert.equal(readVoiceAsk({ kind: 'lesson', lesson: 'x', part }), null, String(part));
  }
  assert.equal(readVoiceAsk({ kind: 'lesson', lesson: 'x' })?.part, undefined);
  // One item whichever part.
  assert.equal(itemOf({ kind: 'lesson', lesson: 'x', part: 0 }), itemOf({ kind: 'lesson', lesson: 'x', part: 7 }));
  assert.notEqual(itemOf({ kind: 'news', stories: ['a'], brief: false }), itemOf({ kind: 'news', stories: ['a'], brief: true }));
});

function longHearing(over: Partial<VoiceListening> = {}, meter = memoryMeter(), uid = 'reader') {
  return hearing({ source: { stories: async () => STORIES, lessons: () => LONG }, ...over }, meter, uid);
}

test('a part at a time: only the parts asked for are read, each kept on its own', async () => {
  const h = longHearing();
  const parts = partsOf(LONG_TEXT);
  const first = (await hearVoice({ kind: 'lesson', lesson: 'long-0-0', part: 0 }, h)) as VoicePart;
  assert.equal(first.part, 0);
  assert.equal(first.parts, parts.length);
  assert.deepEqual(first.partChars, parts.map((p) => p.length));
  assert.equal(first.totalChars, parts.reduce((n, p) => n + p.length, 0));
  const voice = h.voice as ReturnType<typeof fakeVoice>;
  assert.deepEqual(voice.asked, [parts[0]]);
  // A jump ahead reads only the part jumped to.
  const fifth = (await hearVoice({ kind: 'lesson', lesson: 'long-0-0', part: 5 }, h)) as VoicePart;
  assert.equal(fifth.part, 5);
  assert.notEqual(fifth.url, first.url);
  assert.deepEqual(voice.asked, [parts[0], parts[5]]);
  assert.equal(h.ledger.spend.get('2026-12')?.chars, parts[0].length + parts[5].length);
  // Each part is kept under the hash of its own words, for every reader.
  assert.ok(h.shelf.kept.has(voiceClipKey(parts[5])));
  const other = longHearing({ shelf: h.shelf, ledger: h.ledger, voice: h.voice }, memoryMeter(), 'other');
  assert.deepEqual(await hearVoice({ kind: 'lesson', lesson: 'long-0-0', part: 5 }, other), fifth);
  assert.equal(voice.asked.length, 2);
  // Past the last part is nothing.
  assert.deepEqual(await hearVoice({ kind: 'lesson', lesson: 'long-0-0', part: parts.length }, h), { none: 'nothing' });
});

test("the parts of one lesson count as one of the day's clips, and only that lesson's", async () => {
  const h = longHearing({ perDay: 1 });
  for (const part of [0, 1, 2]) {
    assert.ok('url' in (await hearVoice({ kind: 'lesson', lesson: 'long-0-0', part }, h)), `part ${part}`);
  }
  assert.equal(h.meter.accounts.get(`reader/${DAY}`)?.voice, 1);
  // The limit reached: another lesson's part, even a later one, is not free.
  const other = await hearVoice({ kind: 'lesson', lesson: 'short-0-0', part: 0 }, h);
  assert.equal('none' in other && other.none, 'limit');
  const skipped = await hearVoice({ kind: 'news', stories: ['news-a'], brief: false, part: 0 }, h);
  assert.equal('none' in skipped && skipped.none, 'limit');
  // The lesson begun goes on.
  assert.ok('url' in (await hearVoice({ kind: 'lesson', lesson: 'long-0-0', part: 3 }, h)));
});

test('a later part asked first counts the item; one that fails gives it back', async () => {
  const h = longHearing({ ledger: memoryBookLedger(10) });
  assert.deepEqual(await hearVoice({ kind: 'lesson', lesson: 'long-0-0', part: 4 }, h), { none: 'unavailable', why: 'spent' });
  assert.equal(h.meter.accounts.get(`reader/${DAY}`)?.voice, 0);
  assert.equal(h.meter.items.get(`reader/${DAY}/voice`)?.size ?? 0, 0);
  // A part that fails after the item was taken does not give the clip back
  // twice: the part before was heard.
  const g = longHearing({ perDay: 3 });
  assert.ok('url' in (await hearVoice({ kind: 'lesson', lesson: 'long-0-0', part: 0 }, g)));
  const failing = longHearing({ shelf: g.shelf, voice: refusing('credit'), perDay: 3 }, g.meter);
  assert.deepEqual(await hearVoice({ kind: 'lesson', lesson: 'long-0-0', part: 1 }, failing), { none: 'unavailable', why: 'credit' });
  assert.equal(g.meter.accounts.get(`reader/${DAY}`)?.voice, 1);
});

test('an older build, asking with no part, still gets the whole clip', async () => {
  const h = hearing();
  const whole = await hearVoice({ kind: 'lesson', lesson: 'economics-0-0' }, h);
  assert.deepEqual(Object.keys(whole).sort(), ['seconds', 'url']);
  // And a short lesson asked as part 0 is the very same clip, kept once.
  const part = (await hearVoice({ kind: 'lesson', lesson: 'economics-0-0', part: 0 }, h)) as VoicePart;
  assert.equal(part.url, (whole as { url: string }).url);
  assert.equal(part.parts, 1);
  assert.equal(h.shelf.kept.size, 1);
  // A long lesson whole is still cut at one clip's length, as before.
  const said = await textOf({ kind: 'lesson', lesson: 'long-0-0' }, { stories: async () => STORIES, lessons: () => LONG });
  assert.ok(said!.text.length <= MOST_CLIP);
});

test("the morning's stories have their first minute made ahead, once", async () => {
  const shelf = memoryBookShelf();
  const ledger = memoryBookLedger(VOICE_MONTH_CHARS);
  const voice = fakeVoice();
  const long = story('news-long', {}, { summary: 'A line of the summary that goes on for a while. '.repeat(40) });
  const stories = [long, ...STORIES.values()];
  const m = { shelf, ledger, voice, month: DAY.slice(0, 7), pause: async () => {} };
  assert.deepEqual(await makeAhead(stories, m), { made: 4, kept: 0, failed: 0, spent: false });
  assert.deepEqual(await makeAhead(stories, m), { made: 0, kept: 4, failed: 0, spent: false });
  assert.equal(voice.asked[0].length <= PART_CHARS, true);
  // What a reader then asks for is the clip made ahead.
  const h = hearing({ shelf, ledger, voice });
  await hearVoice({ kind: 'news', stories: ['news-long'], brief: false, part: 0 }, { ...h, source: { stories: async () => new Map([['news-long', long]]), lessons: () => LESSONS } });
  assert.equal(voice.asked.length, 4);
  // Within the month's characters: spent, it stops.
  const poor = await makeAhead(stories, { ...m, shelf: memoryBookShelf(), ledger: memoryBookLedger(10) });
  assert.equal(poor.spent, true);
  assert.ok(MOST_AHEAD >= 20);
});
