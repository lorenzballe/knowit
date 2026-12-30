// The search over the whole pool, as the phone does it (searchPills in
// lib/data/pills_repository.dart): the question, the answer, the subject, the
// move and the keywords, case aside. On the server so a phone need not hold
// the whole bank to ask it a question — and never written down: what a
// reader typed is theirs (the trace keeps only how long it was and how
// many it found).
//
// Every word typed, wherever it stands ("money saving" finds "saving
// money"), and each at the beginning of a word: the phone adds what is found
// here to what it found itself, and a card with "ice" only inside "price"
// is not about ice.
//
// A card about a place is found only by a reader who lives there, the same
// rule as everywhere it could be dealt (docs/PLACES.md §5): searching for
// "Modena" from Palermo finds nothing that was written for Modena.

import { Bank, Card, isPlaceCard } from './bank.js';
import { Place, cardPlaceFromJson, placeFit } from './place.js';

/** How a word stands in a text: not at the beginning of any word, at the
 * beginning of a longer one, or by itself (its plural included). */
const ABSENT = 0, BEGUN = 1, ITSELF = 2;

const letter = (c: string | undefined): boolean => c !== undefined && /[\p{L}\p{N}]/u.test(c);

/** How [text], in small letters, holds [words]: as the worst of them. */
function holds(text: string, words: readonly string[]): number {
  let worst = ITSELF;
  for (const word of words) {
    let best = ABSENT;
    for (let at = text.indexOf(word); at >= 0 && best < ITSELF; at = text.indexOf(word, at + 1)) {
      if (letter(text[at - 1])) continue;
      let end = at + word.length;
      if (text[end] === 's') end++;
      best = Math.max(best, letter(text[end]) ? BEGUN : ITSELF);
    }
    if (best === ABSENT) return ABSENT;
    worst = Math.min(worst, best);
  }
  return worst;
}

export function search(bank: Bank, query: string, limit = 30, place: Place | null = null): Card[] {
  const q = query.trim().toLowerCase();
  if (!q) return [];
  // "habits" is asked of a card on a habit too.
  const words = q.split(/\s+/).map((w) => (w.length > 4 && w.endsWith('s') && !w.endsWith('ss') ? w.slice(0, -1) : w));
  // Three letters begin half the dictionary: a little word by itself comes
  // before any longer one it begins, wherever each stands.
  const little = words.some((w) => w.length < 4);
  const found: Card[][] = [[], [], [], []];
  // The bank's own order within each, cards about a place where they stand
  // in it, so a reader with no place finds exactly what they always found.
  for (const c of bank.cards) {
    // A book's ideas are read in the book, not found one by one.
    if (c.disabled || c.book) continue;
    if (isPlaceCard(c) && placeFit(cardPlaceFromJson(c.place), place) === 'none') continue;
    const question = c.question.toLowerCase();
    const asks = holds(question, words);
    if (asks !== ABSENT) {
      found[asks === ITSELF ? 0 : little ? 3 : 1].push(c);
      continue;
    }
    const says = holds(`${question} ${c.answer} ${c.topic} ${c.move ?? ''} ${(c.keywords ?? []).join(' ')}`.toLowerCase(), words);
    if (says !== ABSENT) found[says === ITSELF ? 2 : 3].push(c);
  }
  return found.flat().slice(0, limit);
}
