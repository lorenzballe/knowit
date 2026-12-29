/// What Explore shows for what the reader wants to learn: which of their
/// skills have a shelf on a day, and what each shelf holds of the cards and
/// the books (lib/explore/blocks/core/learn_for_block.dart draws them, with
/// the mini-courses and the courses of the skill's themes).
///
/// The skills are the ones picked on What you want to learn
/// (AppState.skills); a reader who picked none but aims somewhere
/// (AppState.aims: the areas picked on the profile, or read from why they
/// said they learn) has the skills of those areas. They take turns, one or
/// two a day, so every one comes back within a few days and no day is the
/// one before it again.
library;

import '../remote/remote_books.dart';
import '../models/pill.dart';
import '../state/app_state.dart';
import 'book_areas.dart';
import 'books.dart';
import 'goals.dart';
import 'pill_bank.dart';
import 'pills_repository.dart' show dealableOn;
import 'skill_levels.dart';
import 'skills.dart';
import 'topics.dart' show topicKeyForName;

/// The skills Explore has shelves for: the reader's picks, in the order
/// they picked them; with none, the skills that serve the areas they aim
/// at (Skill.area), in What to learn's order; with neither, none.
List<Skill> learnSkillsOf(AppState app) {
  final List<Skill> picked = [for (final String k in app.skills) ?Skill.of(k)];
  if (picked.isNotEmpty) return picked;
  final Set<String> areas = {for (final Goal g in app.aims) g.key};
  return [
    for (final Skill s in Skill.values)
      if (areas.contains(s.area)) s,
  ];
}

/// What Explore's themed rows lean towards for a reader who aims at [aims]
/// and wants to learn [skills] (keys of lib/data/skills.dart): a card in one
/// of their areas (Goal.fits: its genres, its moves, its subjects) or that
/// trains one of their skills (Skill.trains). Null for a reader with
/// neither, whose rows are everybody's. The rows give it at least half their
/// places where enough cards pass it (dealExploreMix), never all of them.
bool Function(Pill)? readerLean(List<Goal> aims, Iterable<String> skills) {
  final List<Skill> picked = [for (final String k in skills) ?Skill.of(k)];
  if (aims.isEmpty && picked.isEmpty) return null;
  final Map<String, bool> known = {};
  return (p) => known[p.id] ??=
      aims.any((g) => g.fits(p)) || picked.any((s) => s.trains(p));
}

/// [readerLean] for [app]'s reader, and a key that changes when it does.
(bool Function(Pill)?, String) readerLeanOf(AppState app) {
  final List<Goal> aims = app.aims;
  return (
    readerLean(aims, app.skills),
    '${[for (final g in aims) g.key].join(',')}/${app.skills.join(',')}',
  );
}

/// How many of [count] skills have a shelf a day: one of one or two, two
/// of three or more, so the page never fills with them.
int learnShelvesPerDay(int count) => count >= 3 ? 2 : (count > 0 ? 1 : 0);

/// The skills of [skills] with a shelf on [day], in turn: the list turned
/// by as many places a day as it shows, so every skill comes back within a
/// few days, and with two or more the same shelf never stands two days
/// running in the same place (with two, they take a day each).
List<Skill> skillsOfDay(List<Skill> skills, DateTime day) {
  final int per = learnShelvesPerDay(skills.length);
  if (per == 0) return const [];
  final int start = (dayOrdinal(day) * per) % skills.length;
  return [for (int i = 0; i < per; i++) skills[(start + i) % skills.length]];
}

/// The cards of [skill] for the reader on [day]: not read yet, not a
/// book's idea (a book is read in the book), dealable that day, and not in
/// [skip] (what the shelf of the area of the day shows already), the ones
/// that train it most closely first, each kind in the day's own order;
/// [count] at most.
List<Pill> learnForCards(
  Skill skill,
  DateTime day,
  Set<String> read, {
  Set<String> skip = const {},
  int count = 10,
}) {
  final int seed = dayOrdinal(day) * 31 + skill.index;
  int mix(String id) {
    var h = 0x811c9dc5 ^ seed;
    for (final int c in id.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0xffffffff;
    }
    return h;
  }

  final List<(int, int, Pill)> pool = [
    for (final Pill p in PillBank.cards)
      if (p.book == null &&
          !read.contains(p.id) &&
          !skip.contains(p.id) &&
          dealableOn(p, day))
        if (skill.nearnessOf(p) case final int near) (near, mix(p.id), p),
  ]..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2.compareTo(b.$2));
  return [for (final (_, _, Pill p) in pool.take(count)) p];
}

/// The books that are about a skill itself, before the rest of its area:
/// Influence for persuasion, before a book that is only about people.
const Map<Skill, List<String>> kSkillBooks = {
  Skill.critical: ['the-demon-haunted-world', 'thinking-fast-and-slow'],
  Skill.decisions: ['thinking-in-bets', 'thinking-fast-and-slow'],
  Skill.money: ['the-psychology-of-money', 'the-intelligent-investor'],
  Skill.numbers: ['how-not-to-be-wrong', 'the-signal-and-the-noise'],
  Skill.talk: ['because-internet', 'the-language-instinct'],
  Skill.persuade: ['influence', 'nudge'],
  Skill.people: ['quiet', 'influence'],
  Skill.fakes: ['bad-science', 'the-demon-haunted-world'],
  Skill.science: ['the-structure-of-scientific-revolutions', 'bad-science'],
  Skill.focus: ['deep-work', 'atomic-habits', 'the-shallows'],
  Skill.lead: ['high-output-management', 'shoe-dog'],
  Skill.culture: ['the-story-of-art', 'a-short-history-of-nearly-everything'],
};

/// The books chosen for [skill], the one to start with first: the server's
/// (`remote/books/skills.json`, RemoteBooks.forSkill), or the build's own
/// ([kSkillBooks]).
List<String> skillBookIds(Skill skill) =>
    RemoteBooks.forSkill(skill.name) ?? kSkillBooks[skill] ?? const [];

/// The books recommended for [skill], of [books]: its own first
/// ([kSkillBooks]), then those of its area
/// (kBookAreas), the ones the area is closest to first, and of two as
/// close the one about the skill's own subjects; for General knowledge,
/// which is no area, the books of no area, the reading of culture.
List<CardBook> booksForSkill(Skill skill, List<CardBook> books) {
  final Goal? area = Goal.of(skill.area);
  final List<String> lead = skillBookIds(skill);
  int? rank(CardBook b) {
    final int led = lead.indexOf(b.id);
    if (led >= 0) return -lead.length + led;
    final List<Goal> areas = areasOfBook(b.id);
    if (area == null) return areas.isEmpty ? 0 : null;
    final int at = areas.indexOf(area);
    if (at < 0) return null;
    final String? subject = topicKeyForName(b.first.topic);
    final bool own = subject != null && skill.subjects.contains(subject);
    return at * 2 + (own ? 0 : 1);
  }

  final List<(int, int, CardBook)> ranked = [
    for (final (int i, CardBook b) in books.indexed)
      if (rank(b) case final int r) (r, i, b),
  ]..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
  return [for (final (_, _, CardBook b) in ranked) b];
}

/// The books the Books shelf leads with for a reader aiming at [aims]:
/// the week's free books ([free]) and the first [count] of the row under them,
/// the ones a reader sees without scrolling it (books_block.dart orders
/// the row the same way: the reader's areas first, [favouring]).
Set<String> booksShelfLead(
  List<CardBook> books,
  List<String> free,
  List<Goal> aims, {
  int count = 4,
}) => {
  for (final CardBook b in books)
    if (free.contains(b.id)) b.id,
  for (final CardBook b in favouring([
    for (final CardBook b in books)
      if (!free.contains(b.id)) b,
  ], aims).take(count))
    b.id,
};

/// The books [skill]'s shelf can draw on, of [books]: its own
/// ([booksForSkill]), then the other books of its subjects, so a shelf
/// whose closest books the page shows already still has some of its own.
List<CardBook> booksNearSkill(Skill skill, List<CardBook> books) {
  final List<CardBook> own = booksForSkill(skill, books);
  final Set<String> ids = {for (final CardBook b in own) b.id};
  return [
    ...own,
    for (final CardBook b in books)
      if (!ids.contains(b.id) &&
          skill.subjects.contains(topicKeyForName(b.first.topic)))
        b,
  ];
}

/// The books [skill]'s shelf shows on the reader's day, [limit] at most:
/// the books near it ([booksNearSkill]) less the ones the page shows
/// already — the Books shelf's lead, and the books of the day's skills
/// whose shelves come before it ([skillsOfDay], in the order they are
/// placed) — so one cover is never met twice a scroll apart. None when
/// the page shows them all: the shelf keeps its cards and courses.
List<CardBook> booksOfSkillShelf(Skill skill, AppState app, {int limit = 8}) {
  final List<CardBook> all = booksOf(PillBank.live, today: app.today);
  final Set<String> shown = booksShelfLead(
    all,
    freeBooksOf(PillBank.live, app.today),
    app.aims,
  );
  List<CardBook> of(Skill s) => [
    for (final CardBook b in booksNearSkill(s, all))
      if (!shown.contains(b.id)) b,
  ].take(limit).toList();
  for (final Skill s in skillsOfDay(learnSkillsOf(app), app.today)) {
    final List<CardBook> mine = of(s);
    if (s == skill) return mine;
    shown.addAll(mine.map((b) => b.id));
  }
  return of(skill);
}

/// The books Explore for every subject shows before the rows further down
/// (Learn's books): the Books shelf's lead and the books of the day's
/// shelves of what the reader wants to learn.
Set<String> booksShownOnPage(AppState app) {
  final List<CardBook> all = booksOf(PillBank.live, today: app.today);
  return {
    ...booksShelfLead(all, freeBooksOf(PillBank.live, app.today), app.aims),
    for (final Skill s in skillsOfDay(learnSkillsOf(app), app.today))
      for (final CardBook b in booksOfSkillShelf(s, app)) b.id,
  };
}

/// [books] with the ones of [shown] moved after the others, each part in
/// its order: a row that lists every book still has them all, but leads
/// with covers the page has not shown yet.
List<CardBook> shownLast(List<CardBook> books, Set<String> shown) => [
  for (final CardBook b in books)
    if (!shown.contains(b.id)) b,
  for (final CardBook b in books)
    if (shown.contains(b.id)) b,
];
