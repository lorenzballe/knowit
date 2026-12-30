// The doors a phone knocks on: the functions it calls by name (onCall), and
// whether they let it in.
//
// Firebase opens a callable to everybody when it makes it and never looks
// again: a later deploy leaves the door as it finds it, and says nothing
// (`updateV2Function` in firebase-tools has no line for a callable). The
// project's first deploys, on 27 September, stopped halfway; `dealDay` and
// `search` were made then, with their doors shut, and stayed so for three
// months. Google turned every phone away before the function was reached
// (HTTP 403), and each phone quietly did without: its evening never held the
// next day as the server deals it, and its search only had its own cards.
//
// A door open to everybody gives nothing away: behind it the function turns
// away whoever is not signed in. It has to be reached to say so.
//
// Run after each deploy (.github/workflows/cloud-deploy.yml): every door is
// knocked on as a phone would, without an account, and one found shut is
// opened.

import { PROJECT, type TokenSource, adcToken } from './tts.js';

/** Where the functions live (`setGlobalOptions` in index.ts). */
export const REGION = 'europe-west1';

/** Every callable of index.ts, by the name a phone calls it with; the test
 * beside this file reads index.ts and says when one is missing here. */
export const DOORS = [
  'dealDay',
  'askCard',
  'coachWeek',
  'newsToday',
  'playDaily',
  'sayDaily',
  'listenCard',
  'bookClip',
  'voiceClip',
  'inviteState',
  'redeemInvite',
  'search',
] as const;

/** `open`: the function itself answered, whatever it said. `shut`: Google
 * turned the call away before it. `silent`: nobody could tell (no answer, a
 * 5xx), and nothing is touched on a guess. */
export type Door = 'open' | 'shut' | 'silent';

/** Knocks on [name] as a phone with no account does. */
export async function knock(name: string, fetcher: typeof fetch = fetch): Promise<Door> {
  try {
    const res = await fetcher(`https://${REGION}-${PROJECT}.cloudfunctions.net/${name}`, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: '{"data":{}}',
    });
    const said = await res.text().catch(() => '');
    if (spoke(said)) return 'open';
    return res.status === 401 || res.status === 403 ? 'shut' : 'silent';
  } catch {
    return 'silent';
  }
}

/** Whether [said] is a callable's own answer: a result or an error, in JSON.
 * What Google says at a shut door is a page. */
function spoke(said: string): boolean {
  try {
    const answer = JSON.parse(said) as unknown;
    return typeof answer === 'object' && answer !== null && ('result' in answer || 'error' in answer);
  } catch {
    return false;
  }
}

interface Binding {
  role: string;
  members?: string[];
  condition?: unknown;
}

interface Policy {
  bindings?: Binding[];
  etag?: string;
}

const INVOKER = 'roles/run.invoker';
const EVERYBODY = 'allUsers';

/** [policy] with everybody let through, and all it held kept. */
export function letIn(policy: Policy): Policy {
  const bindings = (policy.bindings ?? []).map((b) => ({ ...b }));
  // A binding with a condition is another rule: never widened.
  const invoker = bindings.find((b) => b.role === INVOKER && !b.condition);
  if (!invoker) bindings.push({ role: INVOKER, members: [EVERYBODY] });
  else if (!(invoker.members ?? []).includes(EVERYBODY)) invoker.members = [...(invoker.members ?? []), EVERYBODY];
  return { ...policy, bindings };
}

/** Opens the door of [name]: the service under the function, its policy, and
 * everybody let through. What went wrong, or an empty string. */
export async function openDoor(name: string, token: TokenSource = adcToken(), fetcher: typeof fetch = fetch): Promise<string> {
  try {
    const headers = { authorization: `Bearer ${await token()}`, 'content-type': 'application/json' };
    const ask = async (url: string, body?: unknown): Promise<Record<string, unknown>> => {
      const res = await fetcher(url, body === undefined ? { headers } : { method: 'POST', headers, body: JSON.stringify(body) });
      const said = await res.text().catch(() => '');
      if (!res.ok) throw new Error(`HTTP ${res.status}: ${said.replace(/\s+/g, ' ').slice(0, 200)}`);
      return JSON.parse(said || '{}') as Record<string, unknown>;
    };
    const fn = await ask(`https://cloudfunctions.googleapis.com/v2/projects/${PROJECT}/locations/${REGION}/functions/${name}`);
    const service = (fn.serviceConfig as { service?: unknown } | undefined)?.service;
    if (typeof service !== 'string' || !service) return 'the function names no service';
    const run = `https://run.googleapis.com/v2/${service}`;
    const policy = (await ask(`${run}:getIamPolicy?options.requestedPolicyVersion=3`)) as Policy;
    await ask(`${run}:setIamPolicy`, { policy: { ...letIn(policy), version: 3 } });
    return '';
  } catch (e) {
    return String(e instanceof Error ? e.message : e).slice(0, 300);
  }
}

export interface DoorFound {
  name: string;
  /** As the deploy left it. */
  was: Door;
  /** As it is now. */
  is: Door;
  /** Why it could not be opened, when it could not. */
  said: string;
}

/** How often a door just opened is knocked on again, and for how long: a
 * change of who may enter takes Google a minute or two to spread. */
const KNOCKS = 18;
const BETWEEN_MS = 10_000;

/** Every door knocked on, the shut ones opened and knocked on again. */
export async function checkDoors(
  token: TokenSource = adcToken(),
  fetcher: typeof fetch = fetch,
  pause: (ms: number) => Promise<void> = (ms) => new Promise((done) => setTimeout(done, ms)),
  doors: readonly string[] = DOORS,
): Promise<DoorFound[]> {
  return Promise.all(
    doors.map(async (name): Promise<DoorFound> => {
      const was = await knock(name, fetcher);
      if (was !== 'shut') return { name, was, is: was, said: '' };
      const said = await openDoor(name, token, fetcher);
      if (said) return { name, was, is: 'shut', said };
      for (let i = 0; i < KNOCKS; i++) {
        await pause(BETWEEN_MS);
        if ((await knock(name, fetcher)) === 'open') return { name, was, is: 'open', said: '' };
      }
      return { name, was, is: 'shut', said: 'opened, and still shut three minutes later' };
    }),
  );
}
