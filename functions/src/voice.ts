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

/** The most a text read a part at a time reads: a long lesson or a full
 * week whole (about half an hour), since only the parts heard are made. */
export const MOST_PARTED = 30000;

/** [text] cut to [most], at the end of a sentence. */
export function fit(text: string, most: number = MOST_CLIP): string {
  if (text.length <= most) return text;
  const cut = text.slice(0, most);
  const end = Math.max(cut.lastIndexOf('. '), cut.lastIndexOf('.\n'));
  return end > 0 ? cut.slice(0, end + 1) : cut;
}

/** [parts] as one text to read: a pause between each, signs said as words. */
function spoken(parts: string[], most: number = MOST_CLIP): string {
  return fit(
    asWords(parts.map((p) => p.trim()).filter(Boolean).join('\n\n'))
      .replace(/ *\n */g, '\n')
      .replace(/\n{3,}/g, '\n\n'),
    most,
  );
}

// ── A part at a time ─────────────────────────────────────────────────────

// A long text (a lesson of a quarter of an hour, the week's briefing) is not
// read whole before the first word is heard: it is cut into parts of about a
// minute, at the ends of sentences, and each part is read only when the
// phone asks for it, while the part before plays. What nobody listens to is
// never paid for, the first word comes in seconds, and each part is kept
// under the hash of its own words, for every reader.

/** About a minute of the voice (Chirp 3 HD reads some 14 to 16 characters a
 * second): the most a part reads, unless one sentence alone is longer. */
export const PART_CHARS = 950;

/** A text up to this long is one part: a short story is one clip. */
export const ONE_PART = 1100;

/** A last part shorter than this joins the part before it. */
export const LEAST_PART = 300;

/** The most parts a text has (MOST_PARTED in parts of a few hundred). */
export const MOST_PARTS = 200;

/** [text] in pieces that each end a sentence or a paragraph, the space
 * after kept with it: joined, the pieces are the text. */
function sentences(text: string): string[] {
  const out: string[] = [];
  const end = /[.!?\u2026]+["'\u201d\u2019)\]]*\s+|\n{2,}/g;
  let from = 0;
  for (let m = end.exec(text); m; m = end.exec(text)) {
    const to = m.index + m[0].length;
    out.push(text.slice(from, to));
    from = to;
  }
  if (from < text.length) out.push(text.slice(from));
  return out;
}

/** A sentence longer than a part, cut at a comma or a space before [most]. */
function cutLong(s: string, most: number): string[] {
  const out: string[] = [];
  let rest = s;
  while (rest.length > most) {
    const head = rest.slice(0, most);
    let at = Math.max(head.lastIndexOf(', '), head.lastIndexOf('; '));
    if (at < most / 2) at = head.lastIndexOf(' ');
    if (at <= 0) at = most - 1;
    out.push(rest.slice(0, at + 1));
    rest = rest.slice(at + 1);
  }
  if (rest) out.push(rest);
  return out;
}

/**
 * [text] in parts of about a minute, each ending a sentence, in order: the
 * same text is always cut the same way. A text of [ONE_PART] or less is one
 * part; past that, a part not among the last two depends only on the words
 * up to its end, so a long story's first part is the same alone or first among
 * others (what voiceAhead makes ahead is what the phones then ask for).
 */
export function partsOf(text: string): string[] {
  const whole = text.trim();
  if (!whole) return [];
  if (whole.length <= ONE_PART) return [whole];
  const parts: string[] = [];
  let cur = '';
  for (const s of sentences(whole).flatMap((x) => cutLong(x, PART_CHARS))) {
    if (cur && (cur + s).trim().length > PART_CHARS) {
      parts.push(cur.trim());
      cur = '';
    }
    cur += s;
  }
  if (cur.trim()) {
    const tail = cur.trim();
    if (tail.length < LEAST_PART && parts.length > 0) parts[parts.length - 1] = `${parts[parts.length - 1]}\n\n${tail}`;
    else parts.push(tail);
  }
  return parts.filter(Boolean).slice(0, MOST_PARTS);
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
export function newsSpoken(stories: NewsStory[], brief: boolean, most: number = MOST_CLIP): string {
  if (!brief) return spoken(stories.flatMap((s) => [storySpoken(s).join('\n\n')]), most);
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
  return spoken(parts, most);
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
export function lessonSpoken(l: LessonText, most: number = MOST_CLIP): string {
  return spoken([l.title, ...l.paragraphs], most);
}

// ── The ask ──────────────────────────────────────────────────────────────

/** What a phone asks for: a lesson, or stories of the news; and, from a
 * build that hears a part at a time, which part (from 0). An ask with no
 * part is an older build's: it gets the whole clip, as it always did. */
export type VoiceAsk = ({ kind: 'lesson'; lesson: string } | { kind: 'news'; stories: string[]; brief: boolean }) & { part?: number };

const ID = /^[A-Za-z0-9_.:-]{1,160}$/;

export function readVoiceAsk(data: unknown): VoiceAsk | null {
  const d = (data ?? {}) as { kind?: unknown; lesson?: unknown; stories?: unknown; brief?: unknown; part?: unknown };
  let part: { part?: number } = {};
  if (d.part !== undefined && d.part !== null) {
    if (typeof d.part !== 'number' || !Number.isInteger(d.part) || d.part < 0 || d.part >= MOST_PARTS) return null;
    part = { part: d.part };
  }
  if (d.kind === 'lesson') {
    return typeof d.lesson === 'string' && ID.test(d.lesson) ? { kind: 'lesson', lesson: d.lesson, ...part } : null;
  }
  if (d.kind === 'news') {
    if (!Array.isArray(d.stories) || d.stories.length === 0 || d.stories.length > MOST_STORIES) return null;
    if (!d.stories.every((s): s is string => typeof s === 'string' && ID.test(s))) return null;
    if (new Set(d.stories).size !== d.stories.length) return null;
    return { kind: 'news', stories: d.stories, brief: d.brief === true, ...part };
  }
  return null;
}

/** The one name of what [ask] reads, whichever part: a reader's clips of
 * the day are counted by it, so the parts of one lesson count once. */
export function itemOf(ask: VoiceAsk): string {
  const what = ask.kind === 'lesson' ? `lesson ${ask.lesson}` : `${ask.brief ? 'week' : 'news'} ${ask.stories.join(',')}`;
  return createHash('sha256').update(what).digest('hex').slice(0, 20);
}

/** Where the server finds what an ask names. */
export interface VoiceSource {
  /** The stories of the last week's papers by id. */
  stories(): Promise<ReadonlyMap<string, NewsStory>>;
  /** The courses' lessons by id. */
  lessons(): Lessons | Promise<Lessons>;
}

/** The words [ask] names, or null when any of them is not the server's. */
export async function textOf(
  ask: VoiceAsk,
  source: VoiceSource,
  most: number = ask.part === undefined ? MOST_CLIP : MOST_PARTED,
): Promise<{ text: string; label: string } | null> {
  if (ask.kind === 'lesson') {
    const l = (await source.lessons()).get(ask.lesson);
    if (!l) return null;
    const text = lessonSpoken(l, most);
    return text ? { text, label: `lesson:${ask.lesson}` } : null;
  }
  const all = await source.stories();
  const found: NewsStory[] = [];
  for (const id of ask.stories) {
    const s = all.get(id);
    if (!s) return null;
    found.push(s);
  }
  const text = newsSpoken(found, ask.brief, most);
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
export async function voiceClipFor(
  text: string,
  label: string,
  m: VoiceMaking,
  part = 0,
): Promise<{ clip: BookClip; made: boolean }> {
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
    const clip = await m.shelf.keep(key, read.audio, { book: label, part, chars: read.chars, seconds: secondsOf(read.audio) });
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
  | VoicePart
  | { none: 'not-configured' | 'nothing' }
  | { none: 'unavailable'; why: VoiceUnavailable; until?: 'tomorrow' }
  | { none: 'limit'; plan: VoicePlan; perDay: number; resets: string };

/** A part of what was asked, to a build that hears a part at a time: the
 * part, how many there are, and the characters of each, so the phone can
 * tell how long the whole runs before every part is made. */
export interface VoicePart {
  url: string;
  seconds: number;
  part: number;
  parts: number;
  partChars: number[];
  totalChars: number;
}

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
  /** Takes one of the reader's clips of the day for [item] (itemOf):
   * 'again' when the reader already has it today (another part of the same
   * lesson, or the same story heard again), which takes nothing; false when
   * their clips are spent. */
  take: (item: string) => Promise<'ok' | 'again' | false>;
  /** Gives back the clip taken for [item]: the ask made nothing to hear. */
  giveBack?: (item: string) => Promise<void>;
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
  // A part at a time: only the part asked for is read. Past the last part
  // is nothing.
  const parts = ask.part === undefined ? null : partsOf(said.text);
  const text = parts === null ? said.text : parts[ask.part ?? 0];
  if (text === undefined) return { none: 'nothing' };
  const item = itemOf(ask);
  const took = await l.take(item);
  if (!took) return { none: 'limit', plan: l.plan, perDay: l.perDay, resets: nextDayIso(l.nowMs) };
  let heard = false;
  try {
    const { clip } = await voiceClipFor(text, said.label, l, ask.part ?? 0);
    heard = true;
    if (parts === null) return { url: clip.url, seconds: clip.seconds };
    const partChars = parts.map((p) => p.length);
    return {
      url: clip.url,
      seconds: clip.seconds,
      part: ask.part ?? 0,
      parts: parts.length,
      partChars,
      totalChars: partChars.reduce((a, b) => a + b, 0),
    };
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
    // Nothing to hear is not the reader's doing: the clip is given back,
    // when this ask took it.
    if (!heard && took === 'ok' && l.giveBack) await l.giveBack(item);
  }
}

// ── Ahead of the morning ─────────────────────────────────────────────────

/** The most stories made ahead in one run. */
export const MOST_AHEAD = 40;

/**
 * The first part of each of [stories], made before anyone asks (voiceAhead
 * in index.ts, after the morning's paper): the first tap on a story, or on
 * the day's stories one after another when the first is a long one, then
 * plays at once, from the clip kept for every reader. Only first parts, a
 * minute each at most, within the month's characters: what follows is made
 * only for a reader who listens on. A part already kept costs nothing.
 */
export async function makeAhead(
  stories: NewsStory[],
  m: VoiceMaking,
): Promise<{ made: number; kept: number; failed: number; spent: boolean }> {
  const out = { made: 0, kept: 0, failed: 0, spent: false };
  for (const s of stories.slice(0, MOST_AHEAD)) {
    const first = partsOf(newsSpoken([s], false, MOST_PARTED))[0];
    if (!first) continue;
    try {
      const { made } = await voiceClipFor(first, `news:${s.id}`, m, 0);
      if (made) out.made++;
      else out.kept++;
    } catch (e) {
      if (e instanceof VoiceSpent) {
        out.spent = true;
        break;
      }
      out.failed++;
    }
  }
  return out;
}
