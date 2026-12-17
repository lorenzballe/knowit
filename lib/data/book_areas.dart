/// Where each book in pills pays off in a life (lib/data/goals.dart), as its
/// real subject has it: the areas it is most useful for, the closest first.
///
/// Read by the shelves of what the reader wants to learn
/// (lib/explore/blocks/core/learn_for_block.dart), which recommend the books
/// of a skill's area, and by the books' shelf and the library, which put the
/// books of the reader's own areas first ("For you"). A book of general
/// knowledge (art, the universe, the elements) is listed with no area: it is
/// the reading of General knowledge, never forced on an area it is not
/// about. Every book of the bank is listed (test/learn_for_test.dart).
library;

import 'books.dart';
import 'goals.dart';

/// The areas of each book, by the book's id, the closest first.
const Map<String, List<Goal>> kBookAreas = {
  // Art and cinema.
  'the-story-of-art': [],
  // How images, adverts above all, tell us what to see and want.
  'ways-of-seeing': [Goal.news, Goal.people],
  // Hollywood's business: "nobody knows anything".
  'adventures-in-the-screen-trade': [Goal.business],
  'in-the-blink-of-an-eye': [],
  // Economics and money.
  'business-adventures': [Goal.business, Goal.money],
  'nudge': [Goal.decide, Goal.money],
  'rich-dad-poor-dad': [Goal.money],
  'shoe-dog': [Goal.business],
  'the-intelligent-investor': [Goal.money, Goal.decide],
  'the-little-book-of-common-sense-investing': [Goal.money],
  'the-psychology-of-money': [Goal.money, Goal.decide],
  // Food.
  'salt-fat-acid-heat': [Goal.health],
  'the-omnivores-dilemma': [Goal.health, Goal.news],
  // History.
  'guns-germs-and-steel': [],
  // How shared stories let strangers work together.
  'sapiens': [Goal.people],
  // The body and the brain.
  'gut': [Goal.health],
  'the-man-who-mistook-his-wife-for-a-hat': [Goal.health, Goal.people],
  // Language.
  'because-internet': [Goal.people],
  'the-language-instinct': [Goal.people],
  // Work and life.
  'deep-work': [Goal.business, Goal.health],
  'high-output-management': [Goal.business],
  'quiet': [Goal.people, Goal.business],
  // Maths.
  'how-not-to-be-wrong': [Goal.decide, Goal.news],
  'humble-pi': [Goal.news],
  // Medicine.
  'bad-science': [Goal.news, Goal.health],
  'the-immortal-life-of-henrietta-lacks': [Goal.health],
  // Music.
  'musicophilia': [Goal.health],
  'this-is-your-brain-on-music': [],
  // Nature.
  'silent-spring': [Goal.news, Goal.health],
  'the-selfish-gene': [],
  // Philosophy.
  'justice': [Goal.decide, Goal.people],
  'mans-search-for-meaning': [Goal.health, Goal.decide],
  // The media and what spreads.
  'amusing-ourselves-to-death': [Goal.news],
  'hit-makers': [Goal.business, Goal.news],
  // Psychology.
  'atomic-habits': [Goal.health, Goal.decide],
  'influence': [Goal.people, Goal.business, Goal.money],
  'stumbling-on-happiness': [Goal.decide, Goal.health],
  'thinking-fast-and-slow': [Goal.decide, Goal.money],
  // Science.
  'the-double-helix': [Goal.news],
  'the-structure-of-scientific-revolutions': [Goal.news],
  // Space.
  'a-brief-history-of-time': [],
  'cosmos': [],
  // Sport.
  'moneyball': [Goal.business, Goal.decide],
  'the-sports-gene': [Goal.health],
  // Technology.
  'the-shallows': [Goal.health, Goal.news],
  'weapons-of-math-destruction': [Goal.news, Goal.business],
  'zero-to-one': [Goal.business],
  // Thinking.
  'factfulness': [Goal.news, Goal.decide],
  'range': [Goal.business, Goal.decide],
  'superforecasting': [Goal.decide, Goal.news],
  'the-black-swan': [Goal.decide, Goal.money],
  'the-demon-haunted-world': [Goal.news],
  'the-signal-and-the-noise': [Goal.news, Goal.decide],
  'thinking-in-bets': [Goal.decide, Goal.money],
  // Odd facts.
  'a-short-history-of-nearly-everything': [],
  'the-disappearing-spoon': [],
};

/// The areas of the book [id], the closest first: as the server says them
/// (`remote/books/<id>/book.json`, `areas`), else as listed here; none for a
/// book of general knowledge, or one this build has not met.
List<Goal> areasOfBook(String id) =>
    bookEdits().areas[id] ?? kBookAreas[id] ?? const [];

/// How close [book] is to [aims]: 0 when its first area is the first aim,
/// growing with how far down either list they meet; null when they never
/// do.
int? bookFit(CardBook book, List<Goal> aims) {
  final List<Goal> areas = areasOfBook(book.id);
  int? best;
  for (final (int i, Goal area) in areas.indexed) {
    final int at = aims.indexOf(area);
    if (at < 0) continue;
    final int fit = i + at;
    if (best == null || fit < best) best = fit;
  }
  return best;
}

/// [books] with those for [aims] first, the closest first, each kind in
/// the order it came: the library's and the books' shelf's own turn kept
/// within them. With no aims, [books] as they came.
List<CardBook> favouring(List<CardBook> books, List<Goal> aims) {
  if (aims.isEmpty) return books;
  final List<(int, int, CardBook)> ranked = [
    for (final (int i, CardBook b) in books.indexed)
      (bookFit(b, aims) ?? 1 << 20, i, b),
  ]..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
  return [for (final (_, _, CardBook b) in ranked) b];
}

/// Whether [book] is one of [aims]' own.
bool isBookFor(CardBook book, List<Goal> aims) => bookFit(book, aims) != null;
