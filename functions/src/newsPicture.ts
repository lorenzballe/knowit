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
