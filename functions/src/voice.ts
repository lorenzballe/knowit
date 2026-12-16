// The voice of the news and the courses (voiceClip in index.ts; the phone's
// side is lib/courses/voice.dart): a story of the news, a desk's stories, the
// week's briefing, or a lesson of a course, read aloud by ElevenLabs.
//
// What is read is the server's own: a story by its id in the papers of the
// last week (news/{date}, as newsToday hands them to the phones), a lesson by
// its id in the courses as the site publishes them (courses/courses.json,
// written by tool/courses/bundle.py, the very document the phones read): the
// copy the functions were deployed with (data/courses.json, the same bytes),
// and the site's whenever its note names a newer one, so a course published
// after the deploy is read aloud with no deploy (currentLessons). What the
// phone sends is ids, never words.
//
// Each text is read once for every reader alike, and kept in Storage under
// the hash of its words and how they were read (voiceClipKey): a story or a
// lesson heard by a thousand readers is paid for once. The voice is the
// books' (books.ts): Google Cloud Text-to-Speech (tts.ts), or with the
// server switch `audio.elevenlabs` on, Finley on Eleven v4 Turbo.
//
// What it may cost. The voice keeps to its own month of characters
// (`voice.monthChars`, VOICE_MONTH_CHARS in limits.ts), counted in
// voiceSpend/{yyyy-mm} as the books count theirs: once the month is spent
// nothing new is read until it turns, and what was read before still plays.
// The caller's network address has a day's characters of new audio of its
// own, shared with Listen and the books (`audio.perAddressDayChars`).
//
// Who hears how much. Every reader may ask for so many clips a day, by the
// plan the server gives them (plan.ts): `voice.freePerDay`,
// `voice.trialPerDay`, `voice.plusPerDay` (knobs.ts, tunable from
// remote/app.json without a build), counted with the account (meter.ts). A
// reader past theirs is told so with their plan and when the day turns
// (UTC midnight), and the phone says it: Astute+ offered on the free plan,
// the hour it comes back on Astute+.

import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

import { BOOK_MODEL_ID, type BookClip, type BookLedger, type BookShelf, WAIT_MS, secondsOf } from './books.js';
import { VOICE_MONTH_CHARS } from './limits.js';
import { AddressSpent, type Gate } from './meter.js';
import { OUTPUT_FORMAT, ShelfMissing, VOICE_ID, VOICE_SETTINGS, type Voice, VoiceRefused, asWords } from './listen.js';

export { VOICE_MONTH_CHARS };

// ── How it is read ───────────────────────────────────────────────────────

/** Everything a clip is read with besides its words. */
const MADE_WITH = [
  BOOK_MODEL_ID,
  VOICE_ID,
  OUTPUT_FORMAT,
  `stability ${VOICE_SETTINGS.stability}`,
  `similarity ${VOICE_SETTINGS.similarity_boost}`,
  'en',
  'voice',
].join('|');

/** The name a clip is kept under: the hash of how it is read and what. */
export function voiceClipKey(text: string, madeWith: string = MADE_WITH): string {
  return createHash('sha256').update(`${madeWith}\n${text}`).digest('hex');
}

/** The most one clip reads: a desk of the day's stories, a lesson, the
 * week's briefing, well inside what ElevenLabs reads in one request. */
export const MOST_CLIP = 9000;

/** The most stories one ask may name: a desk's day, or the week's briefing. */
export const MOST_STORIES = 16;

/** [text] cut to [MOST_CLIP], at the end of a sentence. */
export function fit(text: string): string {
  if (text.length <= MOST_CLIP) return text;
  const cut = text.slice(0, MOST_CLIP);
  const end = Math.max(cut.lastIndexOf('. '), cut.lastIndexOf('.\n'));
  return end > 0 ? cut.slice(0, end + 1) : cut;
}

/** [parts] as one text to read: a pause between each, signs said as words. */
function spoken(parts: string[]): string {
  return fit(
    asWords(parts.map((p) => p.trim()).filter(Boolean).join('\n\n'))
      .replace(/ *\n */g, '\n')
      .replace(/\n{3,}/g, '\n\n'),
  );
}

// ── The news ─────────────────────────────────────────────────────────────

/** A story as the papers keep it (news.ts, NewsCard): what of it is read. */
export interface NewsStory {
  id: string;
  topic?: string;
  answer?: string;
  scene?: {
    headline?: string;
    summary?: string;
    points?: string[];
    simply?: string;
    panels?: { text?: string }[];
  };
}

function str(v: unknown): string {
  return typeof v === 'string' ? v.trim() : '';
}

/** What a story says aloud, as the phone's newsSpoken has it
 * (lib/widgets/news/news_field.dart): the headline, its lines, its points,
 * the story told simply, and the reasoning behind it. */
export function storySpoken(s: NewsStory): string[] {
  const sc = s.scene ?? {};
  return [
    str(sc.headline),
    str(sc.summary),
    ...(Array.isArray(sc.points) ? sc.points.map(str) : []),
    str(sc.simply),
    str(s.answer),
  ].filter(Boolean);
}

/** A story's own line in the briefing: its summary, or its first step. */
function lineOf(s: NewsStory): string {
  const sum = str(s.scene?.summary);
  if (sum) return sum;
  const first = s.scene?.panels?.[0];
  return str(first?.text);
}

/** The desk a story is filed at, by name, as the phone files it
 * (NewsPaper.deskOf): the world's for the topic "world", else its subject's. */
export function deskName(s: NewsStory): string {
  if (!s.topic || s.topic === 'world') return 'World';
  const t = s.topic.replace(/_/g, ' ');
  return t.charAt(0).toUpperCase() + t.slice(1);
}

/** The words the week's briefing is framed with, as the app says them in
 * English (newsWeekIntro, newsWeekOutro): the stories are English. */
export const WEEK_INTRO = 'Your week in the news.';
export const WEEK_OUTRO = 'That was your week. Every story is in the app whenever you want more.';

/**
 * What [stories] say aloud: each whole, one after another; or, as the
 * week's [brief]ing, the intro, each desk by name as it comes with its
 * stories' headlines and lines, and the outro (NewsWeek.spoken in
 * lib/data/news_week.dart).
 */
export function newsSpoken(stories: NewsStory[], brief: boolean): string {
  if (!brief) return spoken(stories.flatMap((s) => [storySpoken(s).join('\n\n')]));
  const parts = [WEEK_INTRO];
  let desk: string | null = null;
  for (const s of stories) {
    const d = deskName(s);
    if (d !== desk) {
      parts.push(`${d}.`);
      desk = d;
    }
    parts.push([str(s.scene?.headline), lineOf(s)].filter(Boolean).join('. '));
  }
  parts.push(WEEK_OUTRO);
  return spoken(parts);
}

// ── The courses ──────────────────────────────────────────────────────────

/** Where the functions find the courses they were deployed with. */
const COURSES = join(dirname(fileURLToPath(import.meta.url)), '..', 'data', 'courses.json');

/** Where the site publishes the courses, and the note that names them: the
 * phones' own (lib/courses/course_catalog.dart). */
export const COURSES_URL = 'https://astutetheapp.com/courses/courses.json';
export const COURSES_VERSION_URL = 'https://astutetheapp.com/courses/version.json';

/** How long the courses in hand are trusted before the note is asked again. */
export const COURSES_FRESH_MS = 10 * 60 * 1000;

/** A lesson as the app has it: its title and its paragraphs. */
export interface LessonText {
  title: string;
  paragraphs: string[];
}

/** The courses' lessons by id, and the hash of the document they came in. */
export type Lessons = ReadonlyMap<string, LessonText> & { hash?: string };

function lessonsOf(list: unknown, out: Map<string, LessonText>): void {
  if (!Array.isArray(list)) return;
  for (const l of list as { id?: unknown; title?: unknown; paragraphs?: unknown }[]) {
    if (typeof l?.id !== 'string' || typeof l.title !== 'string' || !Array.isArray(l.paragraphs)) continue;
    const paragraphs = l.paragraphs.filter((p): p is string => typeof p === 'string' && p.trim().length > 0);
    if (paragraphs.length === 0) continue;
    out.set(l.id, { title: l.title, paragraphs });
  }
}

/** [text] read as a document of courses (tool/courses/bundle.py: courses,
 * each in parts, each part its lessons), or an empty map for anything else. */
export function parseCourses(text: string): Lessons {
  const out = new Map<string, LessonText>() as Map<string, LessonText> & { hash?: string };
  try {
    const doc = JSON.parse(text) as { hash?: unknown; courses?: unknown };
    if (!Array.isArray(doc.courses)) return out;
    if (typeof doc.hash === 'string') out.hash = doc.hash;
    for (const c of doc.courses as { parts?: unknown; lessons?: unknown }[]) {
      if (Array.isArray(c?.parts)) {
        for (const p of c.parts as { lessons?: unknown }[]) lessonsOf(p?.lessons, out);
      }
      // A course written as one list of lessons, with no parts.
      lessonsOf(c?.lessons, out);
    }
  } catch {
    // Not the courses: nothing to read.
  }
  return out;
}

/** The courses the deploy carries. */
export function bundledLessons(path: string = COURSES): Lessons {
  try {
    return parseCourses(readFileSync(path, 'utf8'));
  } catch {
    return new Map();
  }
}

/**
 * The courses, kept current as the knobs are (knobs.ts, knobsReader): the
 * deploy's copy to begin with; then, at most every [COURSES_FRESH_MS], the
 * site's note asked, and the document fetched only when the note names
 * another. A document whose hash is not the note's (a cache on the way) is
 * taken next time; a site that does not answer leaves the courses in hand.
 */
export function lessonsReader(
  fetcher: typeof fetch = fetch,
  start: () => Lessons = bundledLessons,
  now: () => number = Date.now,
): () => Promise<Lessons> {
  let current: Lessons | null = null;
  let checkedAt = Number.NEGATIVE_INFINITY;
  return async () => {
    current ??= start();
    const at = now();
    if (at - checkedAt < COURSES_FRESH_MS) return current;
    checkedAt = at;
    try {
      const note = await fetcher(COURSES_VERSION_URL);
      if (!note.ok) return current;
      const { hash } = (await note.json()) as { hash?: unknown };
      if (typeof hash !== 'string' || hash === current.hash) return current;
      const body = await fetcher(COURSES_URL);
      if (!body.ok) return current;
      const got = parseCourses(await body.text());
      if (got.hash !== hash) return current;
      current = got;
    } catch {
      // The courses in hand stand.
    }
    return current;
  };
}

/** The courses the functions read aloud from: the deploy's, then the site's. */
export const currentLessons = lessonsReader();

/** What a lesson says aloud, as the phone's Lesson.script has it: its title,
 * then its paragraphs. */
export function lessonSpoken(l: LessonText): string {
  return spoken([l.title, ...l.paragraphs]);
}

// ── The ask ──────────────────────────────────────────────────────────────

/** What a phone asks for: a lesson, or stories of the news. */
export type VoiceAsk = { kind: 'lesson'; lesson: string } | { kind: 'news'; stories: string[]; brief: boolean };

const ID = /^[A-Za-z0-9_.:-]{1,160}$/;

export function readVoiceAsk(data: unknown): VoiceAsk | null {
  const d = (data ?? {}) as { kind?: unknown; lesson?: unknown; stories?: unknown; brief?: unknown };
  if (d.kind === 'lesson') {
    return typeof d.lesson === 'string' && ID.test(d.lesson) ? { kind: 'lesson', lesson: d.lesson } : null;
  }
  if (d.kind === 'news') {
    if (!Array.isArray(d.stories) || d.stories.length === 0 || d.stories.length > MOST_STORIES) return null;
    if (!d.stories.every((s): s is string => typeof s === 'string' && ID.test(s))) return null;
    if (new Set(d.stories).size !== d.stories.length) return null;
    return { kind: 'news', stories: d.stories, brief: d.brief === true };
  }
  return null;
}

/** Where the server finds what an ask names. */
export interface VoiceSource {
  /** The stories of the last week's papers by id. */
  stories(): Promise<ReadonlyMap<string, NewsStory>>;
  /** The courses' lessons by id. */
  lessons(): Lessons | Promise<Lessons>;
}

/** The words [ask] names, or null when any of them is not the server's. */
export async function textOf(ask: VoiceAsk, source: VoiceSource): Promise<{ text: string; label: string } | null> {
  if (ask.kind === 'lesson') {
    const l = (await source.lessons()).get(ask.lesson);
    if (!l) return null;
    const text = lessonSpoken(l);
    return text ? { text, label: `lesson:${ask.lesson}` } : null;
  }
  const all = await source.stories();
  const found: NewsStory[] = [];
  for (const id of ask.stories) {
    const s = all.get(id);
    if (!s) return null;
    found.push(s);
  }
  const text = newsSpoken(found, ask.brief);
  return text ? { text, label: ask.brief ? `week:${ask.stories[0]}` : `news:${ask.stories[0]}` } : null;
}

// ── A clip, made once ────────────────────────────────────────────────────

/** Nothing was read: the month's characters for the voice are spent. */
export class VoiceSpent extends Error {
  constructor(readonly month: string) {
    super(`the voice's characters of ${month} are spent`);
    this.name = 'VoiceSpent';
  }
}

/** Nothing was read: another ask is making this clip, and it did not come in time. */
export class VoiceBusy extends Error {
  constructor() {
    super('another ask is making this clip');
    this.name = 'VoiceBusy';
  }
}

/** What making a clip needs, as for the books (books.ts, BookMaking). */
export interface VoiceMaking {
  shelf: BookShelf;
  ledger: BookLedger;
  voice: Voice;
  month: string;
  pause?: (ms: number) => Promise<void>;
  gate?: Gate;
}

const WAIT_STEP_MS = 1_500;

/** [text]'s clip: the one kept, at no cost; else one read now, within the
 * month's characters, and kept for every reader after. */
export async function voiceClipFor(text: string, label: string, m: VoiceMaking): Promise<{ clip: BookClip; made: boolean }> {
  const key = voiceClipKey(text, m.voice.madeWith);
  const kept = await m.shelf.find(key);
  if (kept) return { clip: kept, made: false };
  if (!(await m.shelf.ready())) throw new ShelfMissing();
  if (m.gate && !(await m.gate.mayMake(text.length))) throw new AddressSpent();
  if (!(await m.shelf.claim(key))) {
    const pause = m.pause ?? ((ms: number) => new Promise<void>((done) => setTimeout(done, ms)));
    for (let waited = 0; waited < WAIT_MS; waited += WAIT_STEP_MS) {
      await pause(WAIT_STEP_MS);
      const made = await m.shelf.find(key);
      if (made) return { clip: made, made: false };
    }
    throw new VoiceBusy();
  }
  let reserved = false;
  let used = 0;
  let made = 0;
  try {
    reserved = await m.ledger.reserve(m.month, text.length, text.length);
    if (!reserved) throw new VoiceSpent(m.month);
    const read = await m.voice.speak(text);
    used = read.chars;
    const clip = await m.shelf.keep(key, read.audio, { book: label, part: 0, chars: read.chars, seconds: secondsOf(read.audio) });
    made = 1;
    return { clip, made: true };
  } finally {
    if (reserved) await m.ledger.settle(m.month, text.length, used, made);
    if (m.gate && used > 0) await m.gate.made(used);
    if (!made) await m.shelf.release(key);
  }
}

// ── The call ─────────────────────────────────────────────────────────────

/** A reader's plan, as the reply names it. */
export type VoicePlan = 'free' | 'trial' | 'plus';

/** Why a clip is not available right now, as the books say it. */
export type VoiceUnavailable = 'spent' | 'address' | 'credit' | 'busy' | 'refused' | 'storage';

/** What the phone is answered: the clip; or why there is none. "limit" is
 * the reader's own clips of the day spent: with their plan, and when the
 * day turns (an ISO time, UTC midnight). */
export type VoiceReply =
  | { url: string; seconds: number }
  | { none: 'not-configured' | 'nothing' }
  | { none: 'unavailable'; why: VoiceUnavailable; until?: 'tomorrow' }
  | { none: 'limit'; plan: VoicePlan; perDay: number; resets: string };

/** When the UTC day of [nowMs] turns: the meter's day (spendDay). */
export function nextDayIso(nowMs: number): string {
  const d = new Date(nowMs);
  return new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate() + 1)).toISOString();
}

/** What answering a phone needs, besides making clips. */
export interface VoiceListening extends VoiceMaking {
  configured: boolean;
  source: VoiceSource;
  plan: VoicePlan;
  /** The reader's clips a day, by their plan. */
  perDay: number;
  /** Takes one of the reader's clips of the day: false when they are spent. */
  take: () => Promise<boolean>;
  /** Gives one back: the ask made nothing for the reader to hear. */
  giveBack?: () => Promise<void>;
  nowMs: number;
}

/**
 * [ask] read aloud: "not configured" without a key; "nothing" for an id the
 * server does not hold; "limit" when the reader's clips of the day are
 * spent; else the clip, made now if it never was, or "unavailable", and
 * why. What ElevenLabs says is read, never thrown at the phone.
 */
export async function hearVoice(ask: VoiceAsk, l: VoiceListening): Promise<VoiceReply> {
  if (!l.configured) return { none: 'not-configured' };
  const said = await textOf(ask, l.source);
  if (!said) return { none: 'nothing' };
  if (!(await l.take())) return { none: 'limit', plan: l.plan, perDay: l.perDay, resets: nextDayIso(l.nowMs) };
  let heard = false;
  try {
    const { clip } = await voiceClipFor(said.text, said.label, l);
    heard = true;
    return { url: clip.url, seconds: clip.seconds };
  } catch (e) {
    if (e instanceof VoiceSpent) return { none: 'unavailable', why: 'spent' };
    if (e instanceof AddressSpent) return { none: 'unavailable', why: 'address', until: 'tomorrow' };
    if (e instanceof VoiceBusy) return { none: 'unavailable', why: 'busy' };
    if (e instanceof ShelfMissing) return { none: 'unavailable', why: 'storage' };
    if (e instanceof VoiceRefused) {
      return e.why === 'key' ? { none: 'not-configured' } : { none: 'unavailable', why: e.why };
    }
    throw e;
  } finally {
    // Nothing to hear is not the reader's doing: the clip is given back.
    if (!heard && l.giveBack) await l.giveBack();
  }
}
