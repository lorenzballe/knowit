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
import { LOOKED_AT } from './newsPhotos.js';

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
  // Commons' own names for free to use if its maker is named, and for any use
  // by its maker's word.
  if (s === 'attribution' || s === 'copyrighted free use') return true;
  return s === 'public domain' || s === 'pd' || s.startsWith('cc0') || s.startsWith('cc by') || s.startsWith('pd-');
}

/** [html] as plain words: Commons writes a maker's name as a link, now and
 * then with the same again hidden for its machines, or with an address. */
export function plainCredit(html: string): string {
  return html
    .replace(/<(\w+)[^>]*display:\s*none[^>]*>.*?<\/\1>/gis, ' ')
    .replace(/<[^>]*>/g, ' ')
    .replace(/&amp;/g, '&')
    .replace(/&quot;/g, '"')
    .replace(/&#0?39;/g, "'")
    .replace(/&nbsp;/g, ' ')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/<?[^\s<>@]+@[^\s<>@]+>?/g, ' ')
    .replace(/\s+/g, ' ')
    .replace(/\( /g, '(')
    .replace(/ \)/g, ')')
    .trim();
}

/** The maker's name in [credit]: some write a whole sentence, or several. */
export function makerOf(credit: string): string {
  const name = credit.replace(/^this (photo|photograph|picture|image) was (taken|made) by /i, '');
  return (name.length > 60 ? name.split(/ ?\. (?=\p{Lu})/u)[0] : name).slice(0, 80).trim();
}

/** Wikimedia's API, asked as a named client: it turns away browsers' names
 * and nameless ones. Asked too fast it says how many seconds to wait, and
 * now and then it does not answer at all: it is waited for and asked again
 * while the reader has any of its [patience] left, in milliseconds for all
 * it asks, so that a paper's photographs are not lost to one busy minute,
 * nor the paper to its photographs. */
export function wikiReader(
  patience = 0,
  fetcher: typeof fetch = (url, init) => fetch(url, init),
  rest: (ms: number) => Promise<unknown> = (ms) => new Promise((done) => setTimeout(done, ms)),
): FetchText {
  let left = patience;
  return async (url) => {
    for (;;) {
      let wait = 5000;
      try {
        const res = await fetcher(url, {
          headers: { 'user-agent': 'news-picture-finder/1.0 (daily news cards; two questions a paper)', accept: 'application/json' },
          signal: AbortSignal.timeout(ANSWER_MS),
        });
        if (res.ok) return (await res.text()).slice(0, 500_000);
        if (res.status !== 429 && res.status !== 503) return null;
        wait = Math.min(30, Math.max(1, Number(res.headers.get('retry-after')) || 5)) * 1000;
      } catch {
        // The time it was listened for is patience spent.
        left -= ANSWER_MS;
      }
      if (wait > left) return null;
      left -= wait;
      await rest(wait);
    }
  };
}

/** How long one answer is waited for. */
const ANSWER_MS = 10_000;

/** The same with no patience: for a phone that is waiting. */
export const fetchWiki: FetchText = wikiReader();

function json(text: string | null): Record<string, any> | null {
  if (!text) return null;
  try {
    const v: unknown = JSON.parse(text);
    return v && typeof v === 'object' ? (v as Record<string, any>) : null;
  } catch {
    return null;
  }
}

/** How many articles Wikipedia lets one question name. */
const AT_ONCE = 50;

/** What [host] says of [titles], by title as it was asked: the page each
 * leads to, the names it was put right to followed. */
async function pagesOf(
  get: FetchText,
  host: string,
  props: string,
  titles: readonly string[],
): Promise<Map<string, Record<string, any>>> {
  const out = new Map<string, Record<string, any>>();
  for (let i = 0; i < titles.length; i += AT_ONCE) {
    const part = titles.slice(i, i + AT_ONCE);
    const query = json(
      await get(`https://${host}/w/api.php?action=query&format=json&${props}&titles=${encodeURIComponent(part.join('|'))}`),
    )?.query;
    const pages = new Map<string, Record<string, any>>();
    for (const page of Object.values(query?.pages ?? {}) as Array<Record<string, any>>) pages.set(String(page?.title), page);
    const to = new Map<string, string>();
    for (const step of [...(query?.normalized ?? []), ...(query?.redirects ?? [])]) to.set(String(step?.from), String(step?.to));
    for (const title of part) {
      let at = title;
      for (let n = 0; n < 4 && !pages.has(at) && to.has(at); n++) at = to.get(at)!;
      const page = pages.get(at);
      if (page) out.set(title, page);
    }
  }
  return out;
}

/** The photographs leading the Wikipedia articles [titles], by title: only
 * those the paper may show. All are asked for together, in two questions:
 * asked one by one, a morning's stories were turned away as too many. */
export async function findPictures(get: FetchText, titles: readonly string[]): Promise<Map<string, NewsPicture>> {
  const found = new Map<string, NewsPicture>();
  const asked = [...new Set(titles)].filter((t) => t.trim() === t && t && t.length <= 120 && !/[|#<>[\]{}]/.test(t));
  try {
    const files = new Map<string, string>();
    for (const [title, page] of await pagesOf(
      get,
      'en.wikipedia.org',
      `redirects=1&prop=pageimages&piprop=name&pilicense=free&pilimit=${AT_ONCE}`,
      asked,
    )) {
      if (typeof page.pageimage === 'string' && /\.jpe?g$/i.test(page.pageimage)) files.set(title, 'File:' + page.pageimage);
    }
    const said = await pagesOf(
      get,
      'commons.wikimedia.org',
      'prop=imageinfo&iiprop=url%7Cextmetadata%7Csize%7Cmime&iiextmetadatafilter=LicenseShortName%7CArtist&iiurlwidth=1200',
      [...new Set(files.values())],
    );
    for (const [title, file] of files) {
      const picture = mayShow(said.get(file)?.imageinfo?.[0]);
      if (picture) found.set(title, picture);
    }
  } catch {
    // What was found before the doubt is kept.
  }
  return found;
}

/** What Commons says of a file as a picture for a story, or null when it is
 * not a photograph wide enough, free to show and with its maker named. */
function mayShow(info: Record<string, any> | undefined): NewsPicture | null {
  if (!info || info.mime !== 'image/jpeg') return null;
  if (!(Number(info.width) >= 800 && Number(info.height) >= 450)) return null;
  const meta = info.extmetadata ?? {};
  const licence = plainCredit(String(meta.LicenseShortName?.value ?? ''));
  if (!licenceAllowed(licence)) return null;
  const credit = makerOf(plainCredit(String(meta.Artist?.value ?? '')));
  const url: unknown = info.thumburl ?? info.url;
  const page: unknown = info.descriptionurl;
  if (!credit || typeof url !== 'string' || !/^https:\/\/[a-z]+\.wikimedia\.org\//.test(url)) return null;
  if (typeof page !== 'string' || !page.startsWith('https://commons.wikimedia.org/')) return null;
  return { url, credit, licence, page };
}

/** Titles of articles by subject. */
export type SubjectPictures = Readonly<Record<string, readonly string[]>>;

/** What a subject's story is shown by when its own picture was not found:
 * articles whose lead photographs are free to show, worth a whole card and
 * true of any story of the subject, tried in order. Each was looked at on
 * 31 December 2026 and is kept as it was then (newsPhotos.ts); the remote
 * document can name others (`news.photos`). */
export const SUBJECT_PICTURES: SubjectPictures = {
  world: ['Earth', 'Headquarters of the United Nations', 'Globe'],
  space: ['Milky Way', 'International Space Station', 'Very Large Telescope'],
  technology: ['Supercomputer', 'Integrated circuit', 'Cleanroom'],
  language: ['Book', 'Rosetta Stone', 'Library'],
  nature: ['Storm', 'Iceberg', 'Coral reef', 'Forest'],
  economics: ['Wall Street', 'Container ship', 'Bank of England', 'New York Stock Exchange'],
  pop_culture: ['Shibuya Crossing', 'Times Square', 'Concert'],
  science: ['Microscope', 'Very Large Telescope', 'Laboratory'],
  maths: ['Blackboard', 'Slide rule', 'Chess'],
  history: ['Colosseum', 'Great Pyramid of Giza', 'Parthenon'],
  psychology: ['Chess', 'The Thinker', 'Shibuya Crossing'],
  weird_facts: ['Aurora', 'Lightning', 'Giant\'s Causeway'],
  human_body: ['Running', 'Swimming (sport)', 'Marathon'],
  thinking: ['The Thinker', 'Chess', 'Library'],
  philosophy: ['The Thinker', 'Parthenon', 'Library of Celsus'],
  sport: ['Wembley Stadium', 'Stadium', 'Marathon'],
  cinema: ['Hollywood Sign', 'Movie projector', 'Dolby Theatre'],
  music: ['Royal Albert Hall', 'Orchestra', 'Piano'],
  art: ['Louvre', 'Uffizi', 'The Thinker'],
  medicine: ['Surgery', 'Hospital', 'Operating theater'],
  food: ['Vegetable', 'Bread', 'Wheat'],
  life: ['Skyline', 'Tokyo', 'Street'],
};

/** The photographs a subject falls back on, by article: those looked at, and
 * those found since for what the remote document names. An article may change
 * its photograph any day, and none of these does with it. */
const held = new Map<string, NewsPicture>(Object.entries(LOOKED_AT));

/** Gives each of [cards] without a photograph one of its subject's ([of], the
 * table above or the remote document's; the world's when it has none): the
 * first no other story stands under, and when all are taken the first. Every
 * story is shown by a photograph (owner, 21 December 2026). Only an article
 * not looked at before is asked for, and one that gave none is asked for
 * again another time. */
export async function standIns(
  get: FetchText,
  cards: readonly unknown[],
  of: SubjectPictures = SUBJECT_PICTURES,
): Promise<void> {
  const told = (cards as ReadonlyArray<{ topic?: unknown; scene?: { picture?: NewsPicture } } | null>).filter(
    (c) => c?.scene && typeof c.scene === 'object',
  );
  const shown = new Set(told.map((c) => c!.scene!.picture?.url ?? ''));
  const bare = told
    .filter((c) => !c!.scene!.picture)
    .map((c) => ({ scene: c!.scene!, titles: of[String(c!.topic)] ?? of.world ?? [] }));
  const unknown = bare.flatMap((c) => c.titles).filter((t) => !held.has(t));
  if (unknown.length) for (const [title, picture] of await findPictures(get, unknown)) held.set(title, picture);
  for (const { scene, titles } of bare) {
    const pictures = titles.flatMap((t) => held.get(t) ?? []);
    const picture = pictures.find((p) => !shown.has(p.url)) ?? pictures[0];
    if (!picture) continue;
    scene.picture = picture;
    shown.add(picture.url);
  }
}
