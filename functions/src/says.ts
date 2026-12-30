// What readers say on a thing of the day (Explore, Where do you stand?, Take
// a guess and the question of the week: lib/explore/blocks/core/
// daily_card_stance.dart, daily_card_play.dart and daily_card_poll.dart), or
// on the same two along a path (lib/paths/play/line_play.dart), or to a question one of our own pages asks
// (lib/remote/page_answers.dart), counted as they say it, so that it shows where everybody else
// stands the moment a reader has confirmed.
//
// A phone sends the thing and a place: on a line, 0 at one end and 100 at
// the other; of a few answers, which one, from 0 (sayDaily, index.ts). The
// things are those the remote document
// asks about and nothing else, so nobody can have the server keep counts of
// their own making. The counts are daily/{key}, one document a thing for as
// long as it is asked: how many said, and how many at each place. Nothing
// about who. What a reader said is kept under their own record, which no
// phone reads or writes, and is all that stops them being counted twice; on
// a claim they may think again, and their one count moves with them, while
// a guess, or an answer picked, is the first one. Every signed-in phone reads the counts; only
// this writes them (firestore.rules).

import type { Firestore } from 'firebase-admin/firestore';
import { FieldValue } from 'firebase-admin/firestore';

/** What is said: where one stands on a claim, a guess at a number, or one of a few answers. */
export type SayKind = 'side' | 'guess' | 'poll';

/** The kinds of the document's daily cards that everybody's answers are shown on, and what is said on them. */
const KINDS: Readonly<Record<string, SayKind>> = { side: 'side', estimate: 'guess', poll: 'poll' };

/** The furthest place on a line. */
const LINE = 100;

/** The block those cards are drawn by. */
const BLOCK = 'daily-card';

/** An id as the bank and the document write them (firestore.rules, isCardId). */
const ID = /^[a-z0-9_-]{1,64}$/;

/** The name a thing's counts are kept under, daily/{key}: the phone's DailySays.keyOf, character for character. */
export function sayKey(kind: SayKind, id: string): string {
  return `${kind}~${id}`;
}

/** The things there are to say something on, by key, each with its last place: 100 on a line, the last answer of a few. */
export type SayKeys = ReadonlyMap<string, number>;

/** The same two on a path (remote/steps.json): its steps to guess and to take a side in. */
const STEPS: Readonly<Record<string, SayKind>> = { side: 'side', guess: 'guess' };

/** The name a question of one of our own pages is counted under: the phone's pageAskName, letter for letter. */
export function pageAskName(page: string, ask: string): string {
  return `page-${page}-${ask}`;
}

/** What the document's own pages ask (remote/pages/, `asks`): each a question with so many answers. */
function pageKeys(pages: unknown, keys: Map<string, number>): void {
  if (pages === null || typeof pages !== 'object') return;
  for (const [page, raw] of Object.entries(pages as object)) {
    const { asks } = (raw ?? {}) as { asks?: unknown };
    if (asks === null || typeof asks !== 'object') continue;
    for (const [ask, many] of Object.entries(asks as object)) {
      const name = pageAskName(page, ask);
      if (ID.test(name) && Number.isInteger(many) && many > 1 && many <= LINE) keys.set(sayKey('poll', name), many - 1);
    }
  }
}

/** Everything [doc], a remote document, asks readers to answer in front of everybody. */
export function sayKeysOf(doc: unknown): SayKeys {
  const keys = new Map<string, number>();
  const { explore, steps, pages } = (doc ?? {}) as { explore?: { sections?: unknown }; steps?: { steps?: unknown }; pages?: unknown };
  pageKeys(pages, keys);
  const all = steps?.steps !== null && typeof steps?.steps === 'object' ? Object.values(steps.steps as object) : [];
  for (const raw of all) {
    const s = (raw ?? {}) as { kind?: unknown; items?: unknown };
    const kind = typeof s.kind === 'string' ? STEPS[s.kind] : undefined;
    if (!kind || !Array.isArray(s.items)) continue;
    for (const item of s.items) {
      const { id } = (item ?? {}) as { id?: unknown };
      if (typeof id === 'string' && ID.test(id)) keys.set(sayKey(kind, id), LINE);
    }
  }
  if (!explore || !Array.isArray(explore.sections)) return keys;
  for (const raw of explore.sections) {
    const s = (raw ?? {}) as { block?: unknown; kind?: unknown; items?: unknown };
    const kind = s.block === BLOCK && typeof s.kind === 'string' ? KINDS[s.kind] : undefined;
    if (!kind || !Array.isArray(s.items)) continue;
    for (const item of s.items) {
      const { card, id, options } = (item ?? {}) as { card?: unknown; id?: unknown; options?: unknown };
      const name = card ?? id;
      const last = kind !== 'poll' ? LINE : Array.isArray(options) ? options.length - 1 : 0;
      if (typeof name === 'string' && ID.test(name) && last > 0) keys.set(sayKey(kind, name), last);
    }
  }
  return keys;
}

/** What a reader said, as it is counted. */
export interface Say {
  key: string;
  kind: SayKind;
  /** Where on the line, 0 to 100; or which of the answers, from 0. */
  at: number;
}

/** [data] as something said on one of [keys]; otherwise, what is wrong with it. */
export function readSay(data: unknown, keys: SayKeys): Say | string {
  const d = (data ?? {}) as { kind?: unknown; id?: unknown; at?: unknown };
  const kind = d.kind === 'side' || d.kind === 'guess' || d.kind === 'poll' ? d.kind : null;
  if (!kind) return 'A kind: side, guess or poll.';
  if (typeof d.id !== 'string' || !ID.test(d.id)) return 'An id.';
  const key = sayKey(kind, d.id);
  const last = keys.get(key);
  if (last === undefined) return `Nothing asked by the name ${key}.`;
  if (typeof d.at !== 'number' || !Number.isInteger(d.at) || d.at < 0 || d.at > last) return `A place from 0 to ${last}.`;
  return { key, kind, at: d.at };
}

/** Counts as the phone reads them (lib/sync/daily_says.dart, SayCounts). */
export interface SayCounts {
  n: number;
  at: Record<string, number>;
}

/** [data], a document of daily/, as counts of what was said; none said is none. */
export function sayCountsOf(data: Record<string, unknown> | undefined): SayCounts {
  const at: Record<string, number> = {};
  let n = 0;
  if (data && data.at !== null && typeof data.at === 'object' && !Array.isArray(data.at)) {
    for (const [place, many] of Object.entries(data.at as Record<string, unknown>)) {
      if (typeof many !== 'number' || many <= 0) continue;
      at[place] = many;
      n += many;
    }
  }
  return { n, at };
}

/** The document under a reader's record that keeps what they said, by key. */
const SAID = 'said';

/**
 * Counts [say] for [uid], once: said for the first time, one more at its
 * place; said again on a claim, their count moved to where they stand now.
 * The counts after it, either way.
 */
export async function countSay(db: Firestore, uid: string, say: Say): Promise<{ counted: boolean; counts: SayCounts }> {
  const counts = db.collection('daily').doc(say.key);
  const mine = db.collection('readers').doc(uid).collection('says').doc(SAID);
  const counted = await db.runTransaction(async (tx) => {
    const kept = (await tx.get(mine)).data()?.[SAID] as Record<string, unknown> | undefined;
    const was = kept?.[say.key];
    if (was === say.at || (was !== undefined && say.kind !== 'side')) return false;
    tx.set(mine, { [SAID]: { [say.key]: say.at }, at: FieldValue.serverTimestamp() }, { merge: true });
    tx.set(
      counts,
      {
        kind: say.kind,
        updated: FieldValue.serverTimestamp(),
        at: {
          [String(say.at)]: FieldValue.increment(1),
          ...(typeof was === 'number' ? { [String(was)]: FieldValue.increment(-1) } : {}),
        },
      },
      { merge: true },
    );
    return true;
  });
  return { counted, counts: sayCountsOf((await counts.get()).data()) };
}
