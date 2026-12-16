import assert from 'node:assert/strict';
import { test } from 'node:test';

import { memoryBookLedger, memoryBookShelf, secondsOf } from './books.js';
import { Knobs } from './knobs.js';
import { VoiceRefused, clipKey } from './listen.js';
import {
  DEFAULT_GOOGLE_VOICE,
  GOOGLE_TTS,
  MOST_BYTES,
  checkGoogle,
  chunksOf,
  enableGoogle,
  frameAt,
  googleBody,
  googleMadeWith,
  googleRefusal,
  googleVoice,
  joinMp3,
  languageOf,
  mp3Seconds,
  shorterSentences,
} from './tts.js';
import { voiceClipFor, voiceClipKey } from './voice.js';

const token = async () => 'tok';
const noPause = async () => {};

/** [seconds] of MPEG 2 Layer III, mono, 24 kHz at 32 kbps, as Google sends it. */
function mp3(seconds: number, tag = false): Buffer {
  const frame = Buffer.alloc(96);
  frame.set([0xff, 0xf3, 0x44, 0xc4]);
  const frames = Buffer.concat(Array.from({ length: Math.round((seconds * 4000) / 96) }, () => frame));
  if (!tag) return frames;
  const id3 = Buffer.from([0x49, 0x44, 0x33, 4, 0, 0, 0, 0, 0, 10, ...Buffer.alloc(10)]);
  return Buffer.concat([id3, frames]);
}

type Call = { url: string; auth: string; body: { input: { text: string }; voice: { name: string; languageCode: string }; audioConfig: { audioEncoding: string } } };

/** Google as a fake: each answer in turn, then audio of one second. */
function google(answers: (number | { status: number; body: unknown })[] = []): typeof fetch & { calls: Call[] } {
  const calls: Call[] = [];
  const f = (async (url: string, init: RequestInit) => {
    calls.push({ url, auth: String((init.headers as Record<string, string>).authorization), body: JSON.parse(String(init.body)) });
    const a = answers.shift();
    if (a === undefined || a === 200) return new Response(JSON.stringify({ audioContent: mp3(1).toString('base64') }), { status: 200 });
    const { status, body } = typeof a === 'number' ? { status: a, body: { error: { status: 'X', message: 'no' } } } : a;
    return new Response(JSON.stringify(body), { status });
  }) as typeof fetch & { calls: Call[] };
  f.calls = calls;
  return f;
}

test('the voice is Chirp 3: HD Charon in American English, asked for MP3', () => {
  assert.equal(DEFAULT_GOOGLE_VOICE, 'en-US-Chirp3-HD-Charon');
  assert.equal(languageOf('en-GB-Neural2-B'), 'en-GB');
  assert.equal(languageOf('odd'), 'en-US');
  assert.deepEqual(googleBody('Hi.', 'en-US-Chirp3-HD-Charon'), {
    input: { text: 'Hi.' },
    voice: { languageCode: 'en-US', name: 'en-US-Chirp3-HD-Charon' },
    audioConfig: { audioEncoding: 'MP3' },
  });
});

test('a short text is one piece; a long one is pieces inside Google\'s bytes, by paragraph, then sentence, nothing lost', () => {
  assert.deepEqual(chunksOf('One.\n\nTwo.'), ['One.\n\nTwo.']);
  const para = Array.from({ length: 40 }, (_, i) => `Sentence number ${i} says something fairly ordinary about the world.`).join(' ');
  const text = [para, para, 'The end.'].join('\n\n');
  const pieces = chunksOf(text);
  assert.ok(pieces.length >= 2);
  for (const p of pieces) assert.ok(Buffer.byteLength(p) <= MOST_BYTES, String(Buffer.byteLength(p)));
  assert.equal(pieces.join(' ').replace(/\s+/g, ' '), text.replace(/\s+/g, ' '));
  // A "sentence" longer than a piece is cut at its words.
  const endless = 'word '.repeat(2000).trim();
  for (const p of chunksOf(endless)) assert.ok(Buffer.byteLength(p) <= MOST_BYTES);
  assert.equal(chunksOf(endless).join(' '), endless);
});

test('a sentence Google finds too long is cut at its commas, and a number keeps its point', () => {
  const long = `It costs 3.5 dollars, ${'and then more, '.repeat(30)}and that is all.`;
  const out = shorterSentences(`${long}\n\nShort one.`);
  assert.ok(out.includes('3.5 dollars'));
  assert.ok(out.endsWith('\n\nShort one.'));
  for (const s of out.split(/[.!?] /)) assert.ok(s.length <= 260, String(s.length));
});

test('what Google says is read: the API off or no permission is not set up, billing is credit, quota and 5xx are busy', () => {
  const disabled = JSON.stringify({
    error: { code: 403, status: 'PERMISSION_DENIED', message: 'Cloud Text-to-Speech API has not been used in project 1 before or it is disabled.', details: [{ reason: 'SERVICE_DISABLED' }] },
  });
  assert.equal(googleRefusal(403, disabled), 'key');
  assert.equal(googleRefusal(401, '{}'), 'key');
  assert.equal(googleRefusal(403, JSON.stringify({ error: { status: 'PERMISSION_DENIED', message: 'This API method requires billing to be enabled.', details: [{ reason: 'BILLING_DISABLED' }] } })), 'credit');
  assert.equal(googleRefusal(429, JSON.stringify({ error: { status: 'RESOURCE_EXHAUSTED' } })), 'busy');
  assert.equal(googleRefusal(503, 'down'), 'busy');
  assert.equal(googleRefusal(400, JSON.stringify({ error: { status: 'INVALID_ARGUMENT', message: 'Voice does not exist.' } })), 'refused');
});

test('Google is asked as the service account, with the voice, and its audio comes back with the characters sent', async () => {
  const f = google();
  const voice = googleVoice(token, f, noPause, 'en-US-Chirp3-HD-Charon');
  const read = await voice.speak('Why is the sky blue?');
  assert.equal(f.calls.length, 1);
  assert.equal(f.calls[0].url, GOOGLE_TTS);
  assert.equal(f.calls[0].auth, 'Bearer tok');
  assert.equal(f.calls[0].body.input.text, 'Why is the sky blue?');
  assert.equal(f.calls[0].body.voice.name, 'en-US-Chirp3-HD-Charon');
  assert.equal(read.chars, 'Why is the sky blue?'.length);
  assert.equal(mp3Seconds(read.audio), 1);
  assert.equal(voice.madeWith, googleMadeWith('en-US-Chirp3-HD-Charon'));
});

test('a long text is read in pieces and joined into one MP3', async () => {
  const f = google();
  const para = 'A calm and ordinary sentence about how things work. '.repeat(60).trim();
  const text = [para, para, para].join('\n\n');
  const read = await googleVoice(token, f, noPause).speak(text);
  assert.ok(f.calls.length >= 2);
  assert.equal(read.audio.length, mp3(1).length * f.calls.length);
  assert.equal(mp3Seconds(read.audio), f.calls.length);
  assert.ok(read.chars <= text.length);
});

test('a busy Google is asked once more; twice busy is not available; the API off is said in the log as not set up', async () => {
  const once = google([503]);
  await googleVoice(token, once, noPause).speak('Hello there.');
  assert.equal(once.calls.length, 2);

  const twice = google([429, 503]);
  await assert.rejects(googleVoice(token, twice, noPause).speak('Hello there.'), (e: unknown) => e instanceof VoiceRefused && e.why === 'busy');

  const logged: string[] = [];
  const off = google([{ status: 403, body: { error: { status: 'PERMISSION_DENIED', message: 'API has not been used in project', details: [{ reason: 'SERVICE_DISABLED' }] } } }]);
  await assert.rejects(
    googleVoice(token, off, noPause, undefined, (why) => logged.push(why)).speak('Hello there.'),
    (e: unknown) => e instanceof VoiceRefused && e.why === 'key',
  );
  assert.deepEqual(logged, ['key']);
  assert.equal(off.calls.length, 1);
});

test('a sentence too long is asked again cut shorter, once', async () => {
  const f = google([{ status: 400, body: { error: { status: 'INVALID_ARGUMENT', message: 'This request contains sentences that are too long.' } } }]);
  const long = `First, ${'then this, '.repeat(40)}and done.`;
  await googleVoice(token, f, noPause).speak(long);
  assert.equal(f.calls.length, 2);
  assert.notEqual(f.calls[1].body.input.text, long);
});

test('no credentials at all is not set up; credentials slow to come are tried again', async () => {
  const none = async () => {
    throw new Error('Could not load the default credentials.');
  };
  await assert.rejects(googleVoice(none, google(), noPause).speak('Hi there.'), (e: unknown) => e instanceof VoiceRefused && e.why === 'key');
  let n = 0;
  const slow = async () => {
    if (n++ === 0) throw new Error('metadata timeout');
    return 'tok';
  };
  const read = await googleVoice(slow, google(), noPause).speak('Hi there.');
  assert.ok(read.audio.length > 0);
});

test('MP3: how long it plays from its first frame, tags and Xing frames left out when pieces are joined', () => {
  assert.deepEqual(frameAt(mp3(1), 0), { kbps: 32, length: 96 });
  assert.equal(mp3Seconds(mp3(4)), 4);
  assert.equal(mp3Seconds(mp3(4, true)), 4);
  assert.equal(secondsOf(mp3(5)), 5);
  // No frame: 128 kbps, ElevenLabs' rate, as before.
  assert.equal(mp3Seconds(Buffer.alloc(32_000)), 2);
  const xing = Buffer.from(mp3(1));
  xing.write('Xing', 40, 'latin1');
  const joined = joinMp3([mp3(1, true), xing]);
  assert.equal(joined.length, mp3(1).length * 2 - 96);
  assert.equal(joined.toString('latin1', 0, 3) !== 'ID3', true);
  const alone = mp3(1, true);
  assert.equal(joinMp3([alone]), alone);
});

test('a Google clip is kept under a key of its own: never one of ElevenLabs\', another voice another clip', async () => {
  const text = 'A lesson, read aloud.';
  assert.notEqual(voiceClipKey(text, googleMadeWith()), voiceClipKey(text));
  assert.notEqual(clipKey(text, googleMadeWith('en-US-Chirp3-HD-Charon')), clipKey(text, googleMadeWith('en-US-Neural2-D')));
  const shelf = memoryBookShelf();
  const f = google();
  const out = await voiceClipFor(text, 'lesson:x', { shelf, ledger: memoryBookLedger(10_000), voice: googleVoice(token, f, noPause), month: '2026-12' });
  assert.equal(out.made, true);
  assert.ok(shelf.kept.has(voiceClipKey(text, googleMadeWith())));
  assert.equal(out.clip.seconds, 1);
});

test('the switch audio.elevenlabs is off unless the document turns it on: Google reads', () => {
  assert.equal(Knobs.built.on('audio.elevenlabs'), false);
  const doc = { app: { flags: { 'audio.elevenlabs': true } } };
  assert.equal(Knobs.of(doc).on('audio.elevenlabs'), true);
});

test('the deploy\'s check says whether Google reads, and why not', async () => {
  assert.equal((await checkGoogle(token, google())).verdict, 'works');
  const off = await checkGoogle(token, google([{ status: 403, body: { error: { status: 'PERMISSION_DENIED', message: 'it is disabled', details: [{ reason: 'SERVICE_DISABLED' }] } } }]));
  assert.equal(off.verdict, 'key');
  assert.equal(off.status, 403);
  assert.equal(off.said, 'it is disabled');
  const on = await enableGoogle(token, (async () => new Response('{}', { status: 200 })) as unknown as typeof fetch);
  assert.equal(on.on, true);
  const denied = await enableGoogle(token, (async () => new Response(JSON.stringify({ error: { message: 'Permission denied' } }), { status: 403 })) as unknown as typeof fetch);
  assert.deepEqual(denied, { on: false, status: 403, said: 'Permission denied' });
});
