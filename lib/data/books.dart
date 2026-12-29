/// Books in pills, as data: a book is the cards of the bank that name it
/// (`book` on the card, see [PillBook]), four to eight ideas in the book's
/// own order. Explore's row draws them (explore/blocks/core/books_block.dart);
/// the reminders name the week's book from here.
///
/// What the server says about the books ([BookEdits], set by
/// lib/remote/remote_books.dart) is laid over them here, once, for every
/// shelf, the library, the reader's own lists and the player alike: a book
/// hidden, a book placed, its title in the reader's language, and the
/// books the server added, whose cards the bank's layer carries.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/pill.dart';
import '../remote/knobs.dart';
import 'goals.dart';

/// How many of a book's ideas the free plan reads: the way in.
const int kBookFree = 2;

/// How many parts of any book's summary everybody reads
/// (`books.freeParts`); the week's books are whole. The sentence that says so
/// is `summaryFreeNote`, changed with it on the server. Heard, the server
/// gives the first part alone whatever this says (mayHear,
/// functions/src/books.ts): the player then stops on the offer after it.
const RemoteNumber kBookFreeParts = RemoteNumber(
  'books.freeParts',
  fallback: 1,
  min: 1,
  max: 8,
);

/// One book: what it is, and its ideas in order.
class CardBook {
  const CardBook(this.book, this.cards);

  /// The book, as its first card names it.
  final PillBook book;

  /// Its ideas, part 1 first.
  final List<Pill> cards;

  String get id => book.id;
  Pill get first => cards.first;
}

/// What the server changed of the books: the remote document's `books`
/// part as the phone can show it now (lib/remote/remote_books.dart).
@immutable
class BookEdits {
  const BookEdits({
    this.hidden = const {},
    this.added = const {},
    this.positions = const {},
    this.titles = const {},
    this.authors = const {},
    this.badges = const {},
    this.areas = const {},
  });

  /// Books shown nowhere.
  final Set<String> hidden;

  /// Books the server added: kept out of the weekly turn, which the server
  /// works out from the bank alone (functions/src/books.ts), so the week's
  /// book is the same on the phone and the server.
  final Set<String> added;

  /// Where a book stands in the turn: 1, right after the week's book.
  final Map<String, int> positions;

  /// A book's title, author and badge as the server has them now.
  final Map<String, String> titles;
  final Map<String, String> authors;
  final Map<String, String> badges;

  /// A book's areas (lib/data/book_areas.dart), the closest first.
  final Map<String, List<Goal>> areas;

  static const BookEdits none = BookEdits();

  /// The book [b] as the server names it now.
  PillBook named(PillBook b) {
    final String? title = titles[b.id], author = authors[b.id];
    final String? badge = badges[b.id];
    if (title == null && author == null && badge == null) return b;
    return PillBook(
      id: b.id,
      title: title ?? b.title,
      author: author ?? b.author,
      year: b.year,
      part: b.part,
      isbn: b.isbn,
      badge: badge ?? b.badge,
    );
  }
}

/// Where [BookEdits] come from: the server's books (remote_books.dart sets
/// it). Nothing, in a test that does not set it.
BookEdits Function() bookEdits = () => BookEdits.none;

/// The books of [bank], whole ones only (four ideas or more), the book of
/// the week first, the rest in a weekly turn: the same for every reader.
/// Narrowed to [subject] (a subject's name) when there is one.
///
/// The turn is of the bank's own books ([BookEdits.added] are kept out of
/// it); then the books hidden from the server go, and the books it placed
/// ([BookEdits.positions], every book it added at 1 unless it says) take
/// their places, never before the week's book.
List<CardBook> booksOf(
  List<Pill> bank, {
  required DateTime today,
  String? subject,
}) {
  final BookEdits edits = bookEdits();
  final Map<String, List<Pill>> byBook = {};
  for (final Pill p in bank) {
    final PillBook? b = p.book;
    if (b == null) continue;
    byBook.putIfAbsent(b.id, () => []).add(p);
  }
  final List<CardBook> every = [
    for (final MapEntry<String, List<Pill>> e in byBook.entries)
      if (e.value.length >= 4)
        CardBook(
          edits.named(
            (e.value..sort((a, b) => a.book!.part.compareTo(b.book!.part)))
                .first
                .book!,
          ),
          e.value,
        ),
  ]..sort((a, b) => a.id.compareTo(b.id));
  final List<CardBook> all = [
    for (final CardBook b in every)
      if (!edits.added.contains(b.id)) b,
  ];
  if (every.isEmpty) return const [];
  final int start = all.isEmpty ? 0 : bookWeekOf(today) % all.length;
  final List<CardBook> turned = _placed([
    for (int i = 0; i < all.length; i++) all[(start + i) % all.length],
    for (final CardBook b in every)
      if (edits.added.contains(b.id)) b,
  ], edits);
  return subject == null
      ? turned
      : [
          for (final CardBook b in turned)
            if (b.first.topic == subject) b,
        ];
}

/// [turned] with the hidden books taken out and the placed ones moved to
/// their places, the week's book kept first.
List<CardBook> _placed(List<CardBook> turned, BookEdits edits) {
  if (edits.hidden.isEmpty && edits.positions.isEmpty && edits.added.isEmpty) {
    return turned;
  }
  final CardBook? week = turned.isEmpty ? null : turned.first;
  final List<CardBook> shown = [
    for (final CardBook b in turned)
      if (!edits.hidden.contains(b.id)) b,
  ];
  int? placeOf(CardBook b) =>
      edits.positions[b.id] ?? (edits.added.contains(b.id) ? 1 : null);
  final List<CardBook> placed = [
    for (final CardBook b in shown)
      if (placeOf(b) != null && b != week) b,
  ]..sort((a, b) => placeOf(a)!.compareTo(placeOf(b)!));
  final List<CardBook> out = [
    for (final CardBook b in shown)
      if (!placed.contains(b)) b,
  ];
  // The week's book, when it is shown, is never moved from the head.
  final int head = out.isNotEmpty && out.first == week ? 1 : 0;
  for (final CardBook b in placed) {
    final int at = (placeOf(b)! - 1 + head).clamp(head, out.length);
    out.insert(at, b);
  }
  return out;
}

/// The week [day] is in, counted from the one 2026 began in. It turns on a
/// Monday, like everything else of the week (the top ten, the review), by
/// the calendar and not by the hours, which a change of clocks makes one
/// fewer. (Until 29 December 2026 it turned on a Thursday, as 1 January
/// 2026 was one: "this week" ended on a Wednesday.)
int bookWeekOf(DateTime day) =>
    (DateTime.utc(
              day.year,
              day.month,
              day.day,
            ).difference(DateTime.utc(2025, 12, 29)).inDays /
            7)
        .floor();

/// The bank's own books in the order of their ids, which the weeks turn
/// through: whole ones, whatever the server hid, and none it added.
List<String> _turnOf(List<Pill> bank, BookEdits edits) {
  final Map<String, int> counts = {};
  for (final Pill p in bank) {
    final PillBook? b = p.book;
    if (b != null) counts[b.id] = (counts[b.id] ?? 0) + 1;
  }
  return [
    for (final MapEntry<String, int> e in counts.entries)
      if (e.value >= 4 && !edits.added.contains(e.key)) e.key,
  ]..sort();
}

/// How many books everybody reads whole each week (`books.free`): the book
/// of the week and the others beside it. Three since 29 December 2026, the
/// owner's.
const RemoteNumber kBooksFree = RemoteNumber(
  'books.free',
  fallback: 3,
  min: 1,
  max: 6,
);

/// Where in the turn the week's free books stand, in sixths of it: the book
/// of the week, the two a third of the turn from it, then the ones halfway
/// between. A book is free again no sooner than a third of the turn later,
/// and a larger number only adds to the smaller: the server lets all six be
/// heard, whatever the number says today (functions/src/books.ts).
const List<int> _freeSixths = [0, 2, 4, 1, 3, 5];

/// The books every reader reads whole this week, whatever subject is in
/// view, the book of the week first: the server works them out the same way
/// to let their every part be heard. One the server hid gives its place to
/// the next.
List<String> freeBooksOf(List<Pill> bank, DateTime today) {
  final BookEdits edits = bookEdits();
  final int week = bookWeekOf(today);
  final int count = kBooksFree.value;
  if (_free case final f?
      when identical(f.bank, bank) &&
          identical(f.edits, edits) &&
          f.week == week &&
          f.count == count) {
    return f.ids;
  }
  final List<String> all = _turnOf(bank, edits);
  final List<String> ids = [];
  if (all.isNotEmpty) {
    for (final int at in _freeSixths) {
      if (ids.length >= count) break;
      final String id = all[(week + all.length * at ~/ 6) % all.length];
      if (!edits.hidden.contains(id) && !ids.contains(id)) ids.add(id);
    }
  }
  _free = (bank: bank, edits: edits, week: week, count: count, ids: ids);
  return ids;
}

/// The last answer of [freeBooksOf]: every cover on a page asks.
({List<Pill> bank, BookEdits edits, int week, int count, List<String> ids})?
_free;

/// The book of the week: the first of the week's free ones, named in the
/// reminders and at the head of the books. Null when the server hid it this
/// week.
String? bookOfTheWeek(List<Pill> bank, DateTime today) {
  final BookEdits edits = bookEdits();
  final List<String> all = _turnOf(bank, edits);
  if (all.isEmpty) return null;
  final String id = all[bookWeekOf(today) % all.length];
  return edits.hidden.contains(id) ? null : id;
}

/// About how long a book takes: its words at an unhurried reading pace, and
/// half a minute an idea to think and answer; never under three minutes.
int bookMinutes(CardBook book) {
  int words = 0;
  for (final Pill p in book.cards) {
    words += '${p.question} ${p.answer} ${p.barMove}'.split(' ').length;
  }
  return math.max(3, (words / 120 + book.cards.length * 0.5).round());
}
