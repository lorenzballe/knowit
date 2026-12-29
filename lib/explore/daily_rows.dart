/// The rows of Explore that change with the day.
///
/// Most of Explore is a list the remote document fixes (remote/explore.json,
/// or the build's own, lib/explore/blocks/core/own_explore.dart): the same
/// sections, in the same order, every day; what moves inside them is their
/// cards, which each block deals in an order of the day's own. Alone, that
/// read as the same page with new faces. So, over whatever list came, a few
/// rows are the day's:
///
/// - **The themed rows.** [perDay] of [kDailyPool] (true stories, Pick a
///   side, did you know, where it came from, true or false, something to
///   use, for the sharpest, what if, a series, charts that mislead, how
///   sure, sixty seconds, one card from anywhere), in an order the date
///   alone decides, the same for everyone that day. The pool turns by
///   [perDay] places a day: its 13 rows are met three a day, so two days
///   running never share a row, no day is the one before it, and every row
///   comes back every four or five days, every one as often as the others.
///   A document that asks for it (`"dailyThemes": true`, as
///   remote/explore.json does) hands its own themed rows over to the turn:
///   the weekday rows it keeps for the builds before this one (true stories
///   on Monday, did you know on Tuesday, Pick a side on Wednesday, …) give
///   way, so the page is one rota, not a weekday's row plus three more. A
///   document that does not ask keeps its rows, and the turn passes over
///   the blocks they show.
/// - **Useful for.** The area of the day (Goal.ofDayAmong) for a reader who
///   aims nowhere; one who aims somewhere has it among the first shelves
///   already (withAimShelf), their areas in turn.
/// - **For what you want to learn.** One or two shelves of the reader's own
///   skills (learn_for_block.dart), their skills in turn (skillsOfDay).
///
/// The document can steer all of it from the server (lib/explore/
/// theme_rules.dart): `rota` gives the order and how many a day, `themes`
/// takes a row off ([ThemeRules.off]) and gives a row its words, its cards
/// and its size, which the rows the turn adds take like the document's own.
///
/// Only the sections that reach the reader count ([withDailyRows]'s
/// `shown`: the audience, a block this build knows): a row the list places
/// for somebody else (the rows builds 54 and older keep on an iPhone, a
/// weekday's row on another day) neither keeps the turn's row off the page
/// nor spaces the day's rows out. No block is on the page twice.
library;

import '../data/goals.dart' show dayOrdinal;
import 'catalogue.dart';
import 'explore_block.dart';
import 'theme_rules.dart';

/// The themed rows the day picks from, by block name, in the order they
/// come round: kinds that read differently side by side, so a day's three
/// are never three of a kind.
const List<String> kDailyPool = [
  'stories',
  'debates',
  'did-you-know',
  'origins',
  'true-false',
  'practical',
  'sharpest',
  'what-if',
  'series',
  'unmask',
  'how-sure',
  'sixty',
  'surprise',
];

/// How many of the pool a day shows.
const int perDay = 3;

/// The day's number, counted from 1 January 2026: what every daily choice
/// is seeded from.
int dayNumber(DateTime day) => dayOrdinal(day);

/// The pool's blocks shown on [day], [perDay] of them, in the day's order:
/// the pool turned by [perDay] places a day, so two days running never
/// share a row and every row comes back within five days.
///
/// [rules] give the pool's order and how many a day where the document
/// says, and leave out the rows that are off.
List<String> dailyBlocks(
  DateTime day, {
  Set<String> skip = const {},
  ThemeRules rules = ThemeRules.none,
}) {
  final int count = rules.perDay ?? perDay;
  // The turn is taken over the whole pool, before what the page places
  // is left out: a pool that shrank by the day's skips would turn by a
  // different length each day, and a row could come back the day after.
  final List<String> pool = [
    for (final String b in rules.order ?? kDailyPool)
      if (kExploreBlocks.containsKey(b) && !rules.isOff(b)) b,
  ];
  if (pool.isEmpty || count <= 0) return const [];
  // Turn the pool by the day, so consecutive days start at different rows.
  final int n = dayNumber(day);
  final int turn = (n * count) % pool.length;
  final List<String> turned = [...pool.skip(turn), ...pool.take(turn)];
  // A row the page places already gives its place to one from past
  // tomorrow's rows and short of yesterday's, so the two days either side
  // still share nothing with this one.
  final int spare = pool.length - count;
  final List<String> fill = [for (var i = 2 * count; i < spare; i++) turned[i]];
  return [
    ...turned.take(count),
    ...fill,
  ].where((b) => !skip.contains(b)).take(count).toList();
}

/// [sections] with the day's rows in: after the cover (or what to continue,
/// or the first rows when neither is there), each with an id of its own
/// (`day-<block>`), and the "Useful for" row of the area of the day when
/// [goalPicked] is false and no section draws one already.
///
/// [shown] says whether a section reaches the reader (its audience, a block
/// this build knows); every section does when it is not given. With
/// [themes] the list's own themed rows that reach the reader give way to
/// the day's. [personal] are the reader's own shelves of the day (what they
/// want to learn), met down the page between the themed rows. [rules] are
/// the document's word on the themed rows ([ThemeRules]): the rows it adds
/// take their words, cards and size from it, and a row that is off is
/// neither added nor kept. [taken] are blocks shown elsewhere on the page
/// (a special theme's own rows), which the turn passes over.
List<ExploreSection> withDailyRows(
  List<ExploreSection> sections,
  DateTime day, {
  required bool goalPicked,
  bool Function(ExploreSection)? shown,
  bool themes = false,
  List<ExploreSection> personal = const [],
  ThemeRules rules = ThemeRules.none,
  Set<String> taken = const {},
}) {
  bool reaches(ExploreSection s) => shown?.call(s) ?? true;
  final Set<String> pool = {...kDailyPool, ...?rules.order};
  sections = rules.applyTo(sections);
  // The document's themed rows, handed over to the turn.
  final List<ExploreSection> kept = themes
      ? [
          for (final ExploreSection s in sections)
            if (!(pool.contains(s.block) && reaches(s))) s,
        ]
      : [...sections];
  final Set<String> placed = {
    ...taken,
    for (final ExploreSection s in kept)
      if (reaches(s)) s.block,
  };
  final List<String> picks = dailyBlocks(day, skip: placed, rules: rules);
  final bool goal =
      !goalPicked &&
      !placed.contains('goal') &&
      kExploreBlocks.containsKey('goal');
  // One the document placed and then gave to a newer block is not brought
  // back by the day.
  bool given(ExploreSection s) =>
      kExploreBlocks.containsKey(s.replacedBy(subjectPage: false));
  final List<ExploreSection> mine = [
    for (final ExploreSection s in personal)
      if (kExploreBlocks.containsKey(s.block) &&
          !kept.any(
            (k) =>
                k.id == s.id ||
                (k.block == s.block && (reaches(k) || given(k))),
          ))
        s,
  ];
  if (picks.isEmpty && !goal && mine.isEmpty) {
    return themes ? kept : sections;
  }
  // Where the document says the day's row stands (`rota.after`), it stands.
  final int place = rules.after == null
      ? -1
      : kept.indexWhere((s) => s.id == rules.after);
  if (place >= 0 && picks.isNotEmpty) {
    kept.insertAll(place + 1, [
      for (final String b in picks)
        rules.apply(ExploreSection(id: 'day-$b', block: b)),
    ]);
    picks.clear();
    if (!goal && mine.isEmpty) return kept;
  }
  var at = 0;
  for (final (int i, ExploreSection s) in kept.indexed) {
    if (const {'cover', 'going', 'continue', 'your-five'}.contains(s.id)) {
      at = i + 1;
    }
  }
  // What goes in, in the order it is met: a themed row, then one of the
  // reader's own, and so on, so the two kinds take turns down the page.
  final List<ExploreSection> day0 = [];
  for (var i = 0; i < picks.length || i < mine.length; i++) {
    if (i < picks.length) {
      day0.add(
        rules.apply(ExploreSection(id: 'day-${picks[i]}', block: picks[i])),
      );
    }
    if (i < mine.length) day0.add(mine[i]);
  }
  // Spread out: the area row first, then the rest between the sections the
  // reader sees — every other one where there is room, every one where
  // there is not — so the day's rows are met down the page, not in a clump.
  final List<ExploreSection> out = [...kept.take(at)];
  final List<ExploreSection> rest = kept.skip(at).toList();
  if (goal) out.add(const ExploreSection(id: 'day-goal', block: 'goal'));
  final int seen = rest.where(reaches).length;
  final int step = seen >= day0.length * 2 + 1 ? 2 : 1;
  var next = 0;
  var met = 0;
  for (final ExploreSection s in rest) {
    if (reaches(s)) {
      if (next < day0.length && met > 0 && met % step == step - 1) {
        out.add(day0[next++]);
      }
      met++;
    }
    out.add(s);
  }
  // What is left goes before the feed, which has no end and stays last.
  final int tail = out.isNotEmpty && out.last.block == 'feed'
      ? out.length - 1
      : out.length;
  out.insertAll(tail, day0.skip(next));
  return out;
}
