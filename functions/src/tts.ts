// Google Cloud Text-to-Speech: the voice every clip is read with unless the
// server switch `audio.elevenlabs` (knobs.ts, remote/app.json) says
// ElevenLabs. Listen (listen.ts), the books (books.ts), the news and the
// courses (voice.ts) all read through a Voice; this is Google's.
//
// No key: the functions call the API as their own service account
// (Application Default Credentials, google-auth-library). What it takes is
// the API switched on in the project
// (https://console.cloud.google.com/apis/library/texttospeech.googleapis.com?project=astuto-3d398)
// and billing, which the project has already, being on Blaze. With the API
// off, Google answers 403 SERVICE_DISABLED: the voice says `key`, the
// functions answer "not configured", and the log says where to switch it on.
//
// The voice is Chirp 3: HD, Google's most natural, in English: Charon, a
// calm, even man's voice made for explaining (GOOGLE_VOICE; the environment
// variable GOOGLE_TTS_VOICE names another, a Neural2 voice for instance,
// with no change of code). Chirp 3: HD reads plain text (no SSML), up to
// 5,000 bytes a request, and turns away a sentence it finds too long: a
// long text is read a few paragraphs at a time (chunksOf) and the MP3s are
// joined (joinMp3), and a request turned away for a long sentence is asked
// again with its longest sentences cut at their commas.
//
// What it costs (Google's price list, 2026): Chirp 3: HD, the first million
// characters a month free, then $30 a million; Neural2 and WaveNet a million
// free, then $16; Standard four million free, then $4. The knobs keep the
// three months of characters together under the free million
// (limits.ts).

import { GoogleAuth } from 'google-auth-library';

import { type Refusal, type Voice, VoiceRefused } from './listen.js';

/** The project the functions run in. */
export const PROJECT = 'astuto-3d398';

/** Where the owner switches the API on. */
export const ENABLE_URL = `https://console.cloud.google.com/apis/library/texttospeech.googleapis.com?project=${PROJECT}`;

/** Where a text is read aloud. */
export const GOOGLE_TTS = 'https://texttospeech.googleapis.com/v1/text:synthesize';

/** Chirp 3: HD's Charon, American English. */
export const DEFAULT_GOOGLE_VOICE = 'en-US-Chirp3-HD-Charon';

/** The voice read with: the environment's, or Charon. */
export const GOOGLE_VOICE = (process.env.GOOGLE_TTS_VOICE ?? '').trim() || DEFAULT_GOOGLE_VOICE;

/** A voice's language, from its name: `en-US-Chirp3-HD-Charon` is en-US. */
export function languageOf(voice: string): string {
  const m = /^([a-z]{2,3}-[A-Z]{2})-/.exec(voice);
  return m ? m[1] : 'en-US';
}

/** The most bytes of text one request reads: Google takes 5,000, and a
 * margin keeps a chunk well inside it. */
export const MOST_BYTES = 4_000;

/** How many requests one clip has in flight at once. */
const AT_ONCE = 3;

/** Everything a Google clip is read with besides its words: another voice
 * is another clip, and never one of ElevenLabs'. */
export function googleMadeWith(voice: string = GOOGLE_VOICE): string {
  return ['google', voice, languageOf(voice), 'MP3'].join('|');
}

const bytes = (s: string) => Buffer.byteLength(s, 'utf8');

/** [text] as its sentences, each with what ends it. */
function sentences(text: string): string[] {
  return text.split(/(?<=[.!?]["'”’)\]]*)\s+/).map((s) => s.trim()).filter(Boolean);
}

/** [piece] cut at spaces into pieces of at most [most] bytes. */
function byWords(piece: string, most: number): string[] {
  const out: string[] = [];
  let cur = '';
  for (const w of piece.split(/\s+/)) {
    const next = cur ? `${cur} ${w}` : w;
    if (bytes(next) > most && cur) {
      out.push(cur);
      cur = w;
    } else {
      cur = next;
    }
  }
  if (cur) out.push(cur);
  return out;
}

/**
 * [text] in pieces Google reads in one request, each at most [most] bytes:
 * whole paragraphs together while they fit, a paragraph too long by its
 * sentences, a sentence too long by its words. Nothing is lost but the
 * spaces between.
 */
export function chunksOf(text: string, most: number = MOST_BYTES): string[] {
  const units: { s: string; sep: string }[] = [];
  for (const para of text.split(/\n\s*\n/).map((p) => p.trim()).filter(Boolean)) {
    const parts = bytes(para) <= most ? [para] : sentences(para).flatMap((s) => (bytes(s) <= most ? [s] : byWords(s, most)));
    parts.forEach((s, i) => units.push({ s, sep: i === 0 ? '\n\n' : ' ' }));
  }
  const out: string[] = [];
  let cur = '';
  for (const { s, sep } of units) {
    const next = cur ? `${cur}${sep}${s}` : s;
    if (cur && bytes(next) > most) {
      out.push(cur);
      cur = s;
    } else {
      cur = next;
    }
  }
  if (cur) out.push(cur);
  return out;
}

/** The longest a sentence is kept when Google says one is too long. */
const LONG_SENTENCE = 250;

/** [text] with every sentence longer than [LONG_SENTENCE] cut into shorter
 * ones at its semicolons, colons and commas. */
export function shorterSentences(text: string): string {
  return text
    .split(/(\n\s*\n)/)
    .map((para) =>
      /^\n/.test(para)
        ? para
        : sentences(para)
            .map((s) => {
              if (s.length <= LONG_SENTENCE) return s;
              const cut = s.replace(/[;:] +/g, '. ');
              if (cut.split(/[.!?] /).every((x) => x.length <= LONG_SENTENCE)) return cut;
              return cut.replace(/, +/g, '. ');
            })
            .join(' '),
    )
    .join('');
}

/**
 * What a Google answer means, from its status and its error:
 *
 * - `key`: the API is switched off in the project, or the service account
 *   may not call it, or there are no credentials at all: not configured;
 * - `credit`: billing is off or the project's quota is set to nothing;
 * - `busy`: too many requests, or Google down: not available now;
 * - `refused`: anything else (a voice that does not exist, a text it will not read).
 */
export function googleRefusal(status: number, body: string): Refusal {
  let reason = '';
  let words = body;
  try {
    const err = (JSON.parse(body) as { error?: { status?: string; message?: string; details?: { reason?: string }[] } }).error;
    reason = [err?.status, ...(err?.details ?? []).map((d) => d?.reason)].filter(Boolean).join(' ');
    words = err?.message ?? body;
  } catch {
    // Not JSON: the status says it.
  }
  if (/BILLING_DISABLED|billing/i.test(`${reason} ${words}`)) return 'credit';
  if (status === 401 || status === 403 || /SERVICE_DISABLED|ACCESS_TOKEN_SCOPE_INSUFFICIENT|has not been used|is disabled/i.test(`${reason} ${words}`)) return 'key';
  if (status === 429 || status >= 500 || /RESOURCE_EXHAUSTED|UNAVAILABLE/.test(reason)) return 'busy';
  return 'refused';
}

/** Google's own words in [body], for a log line or the deploy's summary. */
export function googleSaid(body: string): string {
  try {
    const msg = (JSON.parse(body) as { error?: { message?: unknown } }).error?.message;
    if (typeof msg === 'string' && msg) return msg.slice(0, 300);
  } catch {
    // As it came.
  }
  return body.slice(0, 300);
}

/** A bearer token for Google's APIs. */
export type TokenSource = () => Promise<string>;

/** The functions' own service account (or, at the deploy, the key in
 * GOOGLE_APPLICATION_CREDENTIALS), asked once and kept by the library,
 * which renews the token before it runs out. */
export function adcToken(): TokenSource {
  let auth: GoogleAuth | null = null;
  return async () => {
    auth ??= new GoogleAuth({ scopes: ['https://www.googleapis.com/auth/cloud-platform'] });
    const t = await auth.getAccessToken();
    if (!t) throw new Error('no access token');
    return t;
  };
}

// ── MP3 ──────────────────────────────────────────────────────────────────

const BITRATES_V1 = [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320];
const BITRATES_V2 = [0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160];
const RATES: Record<number, number[]> = { 3: [44100, 48000, 32000], 2: [22050, 24000, 16000], 0: [11025, 12000, 8000] };

/** Past an ID3v2 tag at the start of [audio], if it has one. */
function afterId3(audio: Buffer): number {
  if (audio.length >= 10 && audio.toString('latin1', 0, 3) === 'ID3') {
    const size = ((audio[6] & 0x7f) << 21) | ((audio[7] & 0x7f) << 14) | ((audio[8] & 0x7f) << 7) | (audio[9] & 0x7f);
    return Math.min(audio.length, 10 + size + (audio[5] & 0x10 ? 10 : 0));
  }
  return 0;
}

/** The MPEG Layer III frame at [at] in [audio]: its bitrate (kbps) and length, or null. */
export function frameAt(audio: Buffer, at: number): { kbps: number; length: number } | null {
  if (at + 4 > audio.length || audio[at] !== 0xff || (audio[at + 1] & 0xe0) !== 0xe0) return null;
  const version = (audio[at + 1] >> 3) & 3; // 3: MPEG 1, 2: MPEG 2, 0: MPEG 2.5
  const layer = (audio[at + 1] >> 1) & 3; // 1: Layer III
  if (version === 1 || layer !== 1) return null;
  const kbps = (version === 3 ? BITRATES_V1 : BITRATES_V2)[audio[at + 2] >> 4];
  const rate = RATES[version]?.[(audio[at + 2] >> 2) & 3];
  if (!kbps || !rate) return null;
  const padding = (audio[at + 2] >> 1) & 1;
  const length = Math.floor(((version === 3 ? 144 : 72) * kbps * 1000) / rate) + padding;
  return { kbps, length };
}

/** About how long [audio] plays, in whole seconds: its bytes at the bitrate
 * of its first frame (Google's and ElevenLabs' MP3 are a steady bitrate),
 * or at 128 kbps when no frame is found. */
export function mp3Seconds(audio: Buffer): number {
  const start = afterId3(audio);
  const frame = frameAt(audio, start);
  const kbps = frame?.kbps ?? 128;
  return Math.round(((audio.length - start) * 8) / (kbps * 1000));
}

/** [audio]'s frames alone: no ID3 tag before them, no ID3v1 tag after, and
 * no Xing or Info frame (which would tell a player the length of this one
 * piece, not of the whole). */
function framesOf(audio: Buffer): Buffer {
  let start = afterId3(audio);
  let end = audio.length;
  if (end - start >= 128 && audio.toString('latin1', end - 128, end - 125) === 'TAG') end -= 128;
  const first = frameAt(audio, start);
  if (first) {
    const head = audio.toString('latin1', start, Math.min(end, start + 64));
    if (head.includes('Xing') || head.includes('Info')) start += first.length;
  }
  return audio.subarray(start, end);
}

/** The MP3s [parts] as one, in order. One part is kept as it came. */
export function joinMp3(parts: Buffer[]): Buffer {
  if (parts.length === 1) return parts[0];
  return Buffer.concat(parts.map(framesOf));
}

// ── The voice ────────────────────────────────────────────────────────────

/** What Google is asked to read [text] with. */
export function googleBody(text: string, voice: string = GOOGLE_VOICE): Record<string, unknown> {
  return {
    input: { text },
    voice: { languageCode: languageOf(voice), name: voice },
    audioConfig: { audioEncoding: 'MP3' },
  };
}

/** What is told when Google will not read: the API off, most of all. */
export type GoogleLog = (why: Refusal, status: number, said: string) => void;

/**
 * Google, reading as [voice] with a token from [token]. A long text is read
 * in pieces, a few at a time, and joined; a busy answer is tried once more
 * after a breath; a sentence too long is asked again cut shorter. What it
 * is charged is the characters sent.
 */
export function googleVoice(
  token: TokenSource = adcToken(),
  fetcher: typeof fetch = fetch,
  pause: (ms: number) => Promise<void> = (ms) => new Promise((done) => setTimeout(done, ms)),
  voice: string = GOOGLE_VOICE,
  log?: GoogleLog,
): Voice & { madeWith: string } {
  const one = async (text: string): Promise<Buffer> => {
    let asked = text;
    let shortened = false;
    for (let attempt = 0; ; attempt++) {
      let bearer: string;
      try {
        bearer = await token();
      } catch (e) {
        const said = String(e).slice(0, 300);
        // No credentials where there should be: not set up. Anything else
        // (the metadata server slow to answer) is a moment's.
        const why: Refusal = /credential|could not load/i.test(said) ? 'key' : 'busy';
        if (why === 'busy' && attempt === 0) {
          await pause(1500);
          continue;
        }
        log?.(why, 0, said);
        throw new VoiceRefused(why, 0, said);
      }
      const res = await fetcher(GOOGLE_TTS, {
        method: 'POST',
        headers: { authorization: `Bearer ${bearer}`, 'content-type': 'application/json; charset=utf-8' },
        body: JSON.stringify(googleBody(asked, voice)),
      });
      if (res.ok) {
        const { audioContent } = (await res.json()) as { audioContent?: unknown };
        if (typeof audioContent !== 'string' || !audioContent) throw new VoiceRefused('refused', res.status, 'no audio came back');
        return Buffer.from(audioContent, 'base64');
      }
      const body = await res.text().catch(() => '');
      const why = googleRefusal(res.status, body);
      if (why === 'busy' && attempt === 0) {
        await pause(1500);
        continue;
      }
      if (why === 'refused' && !shortened && /sentence/i.test(body)) {
        shortened = true;
        asked = shorterSentences(asked);
        continue;
      }
      const said = googleSaid(body);
      log?.(why, res.status, said);
      throw new VoiceRefused(why, res.status, said);
    }
  };
  return {
    madeWith: googleMadeWith(voice),
    async speak(text) {
      const chunks = chunksOf(text);
      const audio: Buffer[] = new Array(chunks.length);
      let next = 0;
      await Promise.all(
        Array.from({ length: Math.min(AT_ONCE, chunks.length) }, async () => {
          while (next < chunks.length) {
            const i = next++;
            audio[i] = await one(chunks[i]);
          }
        }),
      );
      return { audio: joinMp3(audio), chars: chunks.reduce((n, c) => n + c.length, 0) };
    },
  };
}

// ── At the deploy ────────────────────────────────────────────────────────

/** What the deploy's check of Google found. */
export interface GoogleCheck {
  verdict: 'works' | Refusal | 'unreachable';
  status: number;
  said: string;
  bytes?: number;
}

/** Three words read in the functions' own voice (.github/workflows/cloud-deploy.yml). */
export async function checkGoogle(token: TokenSource = adcToken(), fetcher: typeof fetch = fetch, voice: string = GOOGLE_VOICE): Promise<GoogleCheck> {
  try {
    const read = await googleVoice(token, fetcher, async () => {}, voice).speak('Astute is listening.');
    return { verdict: 'works', status: 200, said: '', bytes: read.audio.length };
  } catch (e) {
    if (e instanceof VoiceRefused) return { verdict: e.why, status: e.status, said: e.message };
    return { verdict: 'unreachable', status: 0, said: String(e).slice(0, 300) };
  }
}

/** The API switched on in [project] through Service Usage, as the deploy's
 * account may: true when it is on, or the reason it could not be. */
export async function enableGoogle(token: TokenSource = adcToken(), fetcher: typeof fetch = fetch, project: string = PROJECT): Promise<{ on: boolean; status: number; said: string }> {
  try {
    const res = await fetcher(`https://serviceusage.googleapis.com/v1/projects/${project}/services/texttospeech.googleapis.com:enable`, {
      method: 'POST',
      headers: { authorization: `Bearer ${await token()}`, 'content-type': 'application/json' },
      body: '{}',
    });
    const body = await res.text().catch(() => '');
    return { on: res.ok, status: res.status, said: res.ok ? '' : googleSaid(body) };
  } catch (e) {
    return { on: false, status: 0, said: String(e).slice(0, 300) };
  }
}
