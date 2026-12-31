/**
 * A photograph for a story of the day's news, only one the paper may show.
 *
 * The writer names the one thing a photograph of which would illustrate the
 * story, as the title of its English Wikipedia article (a person, a place,
 * a building, a company's plant). Wikipedia says which picture leads that
 * article, asked for free pictures only; Wikimedia Commons says who made
 * it and under what licence. It is kept only when it is a photograph (a
 * JPEG, wide enough), its licence lets anyone show and crop it (public
 * domain, CC0, CC BY, CC BY-SA), and its maker is named: the app shows no
 * picture without its credit. An outlet's own photograph is never used.
 *
 * Nothing here ever stops a paper: any doubt, and the story stands on its
 * drawn field as it always did.
 */

import type { FetchText } from './news.js';

export interface NewsPicture {
  /** The picture, 1200 wide at most, on Wikimedia's servers. */
  url: string;
  /** Who made it, as the licence asks to be named. */
  credit: string;
  /** The licence's short name: "CC BY-SA 4.0", "Public domain". */
  licence: string;
  /** The picture's own page, where the licence is stated. */
  page: string;
}

/** The licences a picture may have: shown, cropped and laid under words. */
export function licenceAllowed(short: string): boolean {
  const s = short.trim().toLowerCase();
  if (!s) return false;
  if (/\b(nc|nd)\b/.test(s.replace(/-/g, ' '))) return false;
  // "Attribution": Commons' own name for free to use if its maker is named.
  if (s === 'attribution') return true;
  return s === 'public domain' || s === 'pd' || s.startsWith('cc0') || s.startsWith('cc by') || s.startsWith('pd-');
}

/** [html] as plain words: Commons writes a maker's name as a link. */
export function plainCredit(html: string): string {
  return html
    .replace(/<[^>]*>/g, ' ')
    .replace(/&amp;/g, '&')
    .replace(/&quot;/g, '"')
    .replace(/&#0?39;/g, "'")
    .replace(/&nbsp;/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

/** Wikimedia's API, asked as a named client: it turns away browsers'
 * names and nameless ones. */
export const fetchWiki: FetchText = async (url) => {
  try {
    const res = await fetch(url, {
      headers: { 'user-agent': 'news-picture-finder/1.0 (daily news cards; one lookup per story)', accept: 'application/json' },
      signal: AbortSignal.timeout(10_000),
    });
    if (!res.ok) return null;
    return (await res.text()).slice(0, 500_000);
  } catch {
    return null;
  }
};

function json(text: string | null): Record<string, any> | null {
  if (!text) return null;
  try {
    const v: unknown = JSON.parse(text);
    return v && typeof v === 'object' ? (v as Record<string, any>) : null;
  } catch {
    return null;
  }
}

const first = (pages: unknown): Record<string, any> | null => {
  if (!pages || typeof pages !== 'object') return null;
  const all = Object.values(pages as Record<string, unknown>);
  return all.length && all[0] && typeof all[0] === 'object' ? (all[0] as Record<string, any>) : null;
};

/** The photograph leading the Wikipedia article [title], or null. */
export async function findPicture(get: FetchText, title: string): Promise<NewsPicture | null> {
  const t = title.trim();
  if (!t || t.length > 120) return null;
  try {
    const wiki = json(
      await get(
        'https://en.wikipedia.org/w/api.php?action=query&format=json&redirects=1&prop=pageimages&piprop=name&pilicense=free&titles=' +
          encodeURIComponent(t),
      ),
    );
    const name: unknown = first(wiki?.query?.pages)?.pageimage;
    if (typeof name !== 'string' || !/\.jpe?g$/i.test(name)) return null;
    const commons = json(
      await get(
        'https://commons.wikimedia.org/w/api.php?action=query&format=json&prop=imageinfo&iiprop=url%7Cextmetadata%7Csize%7Cmime&iiurlwidth=1200&titles=' +
          encodeURIComponent('File:' + name),
      ),
    );
    const info = first(commons?.query?.pages)?.imageinfo?.[0];
    if (!info || info.mime !== 'image/jpeg') return null;
    if (!(Number(info.width) >= 800 && Number(info.height) >= 450)) return null;
    const meta = info.extmetadata ?? {};
    const licence = plainCredit(String(meta.LicenseShortName?.value ?? ''));
    if (!licenceAllowed(licence)) return null;
    const credit = plainCredit(String(meta.Artist?.value ?? '')).slice(0, 80);
    const url: unknown = info.thumburl ?? info.url;
    const page: unknown = info.descriptionurl;
    if (!credit || typeof url !== 'string' || !/^https:\/\/[a-z]+\.wikimedia\.org\//.test(url)) return null;
    if (typeof page !== 'string' || !page.startsWith('https://commons.wikimedia.org/')) return null;
    return { url, credit, licence, page };
  } catch {
    return null;
  }
}

/** What a subject's story is shown by when its own picture was not found:
 * well-known articles whose lead photographs are free, tried in order. */
export const SUBJECT_PICTURES: Record<string, string[]> = {
  world: ['Earth', 'United Nations Headquarters', 'Globe'],
  space: ['Milky Way', 'International Space Station', 'Earth'],
  technology: ['Data center', 'Integrated circuit', 'Server farm'],
  language: ['Rosetta Stone', 'Library', 'Book'],
  nature: ['Forest', 'Amazon rainforest', 'Coral reef'],
  economics: ['New York Stock Exchange', 'Container ship', 'Port of Rotterdam'],
  pop_culture: ['Times Square', 'Concert', 'Shibuya Crossing'],
  science: ['Laboratory', 'Large Hadron Collider', 'Microscope'],
  maths: ['Abacus', 'Blackboard', 'Slide rule'],
  history: ['Colosseum', 'Parthenon', 'Great Pyramid of Giza'],
  psychology: ['Crowd', 'Human brain', 'Chess'],
  weird_facts: ['Aurora', 'Giant\'s Causeway', 'Lightning'],
  human_body: ['Marathon', 'Running', 'Swimming (sport)'],
  thinking: ['Chess', 'Library', 'The Thinker'],
  philosophy: ['Parthenon', 'The Thinker', 'Library of Celsus'],
  sport: ['Stadium', 'Olympic Stadium (Berlin)', 'Wembley Stadium'],
  cinema: ['Movie theater', 'Hollywood Sign', 'Film stock'],
  music: ['Orchestra', 'Royal Albert Hall', 'Piano'],
  art: ['Louvre', 'Uffizi', 'Museum'],
  medicine: ['Hospital', 'Operating theater', 'Stethoscope'],
  food: ['Vegetable', 'Market (place)', 'Bread'],
  life: ['City', 'Street', 'Tokyo'],
};

/** The photographs found for the articles above, by title. */
const held = new Map<string, NewsPicture>();

/** A picture for a story of [topic] that has none of its own: the first of
 * its subject's that is not among [shown], so that two stories do not stand
 * under one picture; when all are, the first. Each is found once and kept;
 * null when none of the subject's articles gave a photograph the paper may
 * show. A failed look is asked again later. */
export async function subjectPicture(
  get: FetchText,
  topic: string,
  shown: ReadonlySet<string> = new Set(),
): Promise<NewsPicture | null> {
  let first: NewsPicture | null = null;
  for (const title of SUBJECT_PICTURES[topic in SUBJECT_PICTURES ? topic : 'world']) {
    const picture = held.get(title) ?? (await findPicture(get, title));
    if (!picture) continue;
    held.set(title, picture);
    if (!shown.has(picture.url)) return picture;
    first ??= picture;
  }
  return first;
}
