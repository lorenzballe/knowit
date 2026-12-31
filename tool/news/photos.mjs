// Writes functions/src/newsPhotos.ts: the photographs the stories of a
// subject fall back on, for every article SUBJECT_PICTURES
// (functions/src/newsPicture.ts) names, as Wikipedia leads it today. From
// then on they stay as written, whatever becomes of the article.
//
//   (cd functions && npx tsc -p .) && node tool/news/photos.mjs
//
// Each photograph that is new or not the one of before is named with its
// address: look at it before committing it, stories will stand under it.
import { writeFileSync } from 'node:fs';

import { LOOKED_AT } from '../../functions/lib/newsPhotos.js';
import { findPictures, SUBJECT_PICTURES, wikiReader } from '../../functions/lib/newsPicture.js';

const titles = [...new Set(Object.values(SUBJECT_PICTURES).flat())].sort();
const found = await findPictures(wikiReader(300_000), titles);
const missing = titles.filter((t) => !found.has(t));
if (missing.length) {
  console.error(`No photograph the paper may show: ${missing.join(', ')}. Nothing written.`);
  process.exit(1);
}
const said = (s) => `'${s.replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`;
const lines = [
  '/** The photographs the stories of a subject fall back on, each looked at in',
  ' * the app\'s own card and kept as it was that day. Written by',
  ' * tool/news/photos.mjs from the table in newsPicture.ts, not by hand. */',
  '',
  "import type { NewsPicture } from './newsPicture.js';",
  '',
  'export const LOOKED_AT: Readonly<Record<string, NewsPicture>> = {',
];
for (const title of titles) {
  const p = found.get(title);
  if (LOOKED_AT[title]?.page !== p.page) console.log(`Look at ${title}: ${p.url}`);
  lines.push(`  ${said(title)}: {`, ...['url', 'credit', 'licence', 'page'].map((k) => `    ${k}: ${said(p[k])},`), '  },');
}
writeFileSync(new URL('../../functions/src/newsPhotos.ts', import.meta.url), [...lines, '};', ''].join('\n'));
console.log(`${titles.length} photographs written.`);
