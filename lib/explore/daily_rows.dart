/// The rows of Explore that change with the day.
///
/// Most of Explore is a list the remote document fixes (remote/explore.json,
/// or the build's own, lib/explore/blocks/core/own_explore.dart): the same
/// sections, in the same order, every day; what moves inside them is their
/// cards, which each block deals in an order of the day's own. Alone, that
/// read as the same page with new faces. So, over whatever list came, a few
/// rows are the day's: a "Useful for" area of the day (Goal.ofDay) for a
/// reader who has not picked one, and [perDay] themed rows taken from
/// [kDailyPool] in an order the date alone decides, the same for everyone
/// on that day, different the next. A row the list already places is never
/// added twice, and a block this build does not know is passed over.
library;

import 'catalogue.dart';
import 'explore_block.dart';

/// The themed rows the day picks from, by block name.
const List<String> kDailyPool = [
  'did-you-know',
  'unmask',
  'origins',
  'stories',
  'sharpest',
  'how-sure',
  'what-if',
  'true-false',
  'series',
  'sixty',
  'practical',
  'surprise',
];

/// How many of the pool a day shows.
const int perDay = 3;

/// The day's number, counted from 1 January 2026: what every daily choice
/// is seeded from.
int dayNumber(DateTime day) => DateTime.utc(
  day.year,
  day.month,
  day.day,
).difference(DateTime.utc(2026)).inDays;

/// The pool's blocks shown on [day], [perDay] of them, in the day's order:
/// the pool turned by [perDay] places a day, so two days running never
/// share a row and every row comes back within four days.
List<String> dailyBlocks(DateTime day, {Set<String> skip = const {}}) {
  final List<String> pool = [
    for (final String b in kDailyPool)
      if (kExploreBlocks.containsKey(b) && !skip.contains(b)) b,
  ];
  if (pool.isEmpty) return const [];
  // Turn the pool by the day, so consecutive days start at different rows.
  final int n = dayNumber(day);
  final int turn = (n * perDay) % pool.length;
  final List<String> turned = [...pool.skip(turn), ...pool.take(turn)];
  return turned.take(perDay).toList();
}

/// [sections] with the day's rows in: after the cover (or what to continue,
/// or the first rows when neither is there), each with an id of its own
/// (`day-<block>`), and the "Useful for" row of the area of the day when
/// [goalPicked] is false and no section draws one already.
List<ExploreSection> withDailyRows(
  List<ExploreSection> sections,
  DateTime day, {
  required bool goalPicked,
}) {
  final Set<String> placed = {for (final s in sections) s.block};
  final List<String> picks = dailyBlocks(day, skip: placed);
  final bool goal =
      !goalPicked &&
      !placed.contains('goal') &&
      kExploreBlocks.containsKey('goal');
  if (picks.isEmpty && !goal) return sections;
  var at = 0;
  for (final (int i, ExploreSection s) in sections.indexed) {
    if (s.id == 'cover' || s.id == 'continue' || s.id == 'your-five') {
      at = i + 1;
    }
  }
  // Spread out: the area row first, then a themed row every few sections,
  // so the day's rows are met down the page rather than in a clump.
  final List<ExploreSection> out = [...sections.take(at)];
  final List<ExploreSection> rest = sections.skip(at).toList();
  if (goal) out.add(const ExploreSection(id: 'day-goal', block: 'goal'));
  var next = 0;
  for (final (int i, ExploreSection s) in rest.indexed) {
    if (next < picks.length && i % 2 == 1) {
      out.add(ExploreSection(id: 'day-${picks[next]}', block: picks[next]));
      next++;
    }
    out.add(s);
  }
  // What is left goes before the feed, which has no end and stays last.
  final int tail = out.isNotEmpty && out.last.block == 'feed'
      ? out.length - 1
      : out.length;
  out.insertAll(tail, [
    for (; next < picks.length; next++)
      ExploreSection(id: 'day-${picks[next]}', block: picks[next]),
  ]);
  return out;
}
