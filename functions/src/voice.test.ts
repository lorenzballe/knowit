import assert from 'node:assert/strict';
import { test } from 'node:test';

import { memoryBookLedger, memoryBookShelf } from './books.js';
import { Knobs } from './knobs.js';
import { VoiceRefused, type Voice } from './listen.js';
import { addressGate, memoryMeter } from './meter.js';
import {
  MOST_CLIP,
  MOST_STORIES,
  type NewsStory,
  VOICE_MONTH_CHARS,
  type VoiceListening,
  WEEK_INTRO,
  WEEK_OUTRO,
  deployedLessons,
  deskName,
  fit,
  hearVoice,
  lessonSpoken,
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

const LESSONS = parseCourses(
  JSON.stringify({
    courses: [
      {
        id: 'economics-0',
        title: 'How money works',
        lessons: [{ id: 'economics-0-0', title: 'Where it all starts', paragraphs: ['First, a question.', 'Then 2 × 3 is six.'] }],
      },
    ],
  }),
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
    take: async () => (await meter.take(uid, null, DAY, 'voice', { account: perDay })) === 'ok',
    giveBack: () => meter.giveBack(uid, null, DAY, 'voice', false),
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

test('the deploy carries every lesson of the app', () => {
  const lessons = deployedLessons();
  // Twenty subjects, three courses each, sixteen lessons a course.
  assert.ok(lessons.size >= 900, `only ${lessons.size} lessons in data/courses.json`);
  const first = lessons.get('economics-0-0');
  assert.ok(first && first.title && first.paragraphs.length > 0);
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
