/// The books everybody reads whole this week, side by side: three
/// (`books.free`, lib/data/books.dart), on the deep colour of the first one's
/// subject, the one its road is drawn in, so the panel is another one every
/// Monday. The owner's, 29 December 2026: the week had one free book, and
/// which books were free was not in sight.
///
/// Each cover says its own title and author; under it only what it does not
/// say, how long the book is or how far the reader has got with it.
library;

import 'package:flutter/material.dart';

import '../../../data/books.dart';
import '../../../data/pill_bank.dart';
import '../../../data/topics.dart' show topicKeyForName;
import '../../../l10n/l10n.dart';
import '../../../paths/paths.dart' show subjectPath;
import '../../../theme.dart';
import '../../../widgets/fit_text.dart';
import 'books_block.dart';

/// The light words and marks take on the panel's colour.
const Color _ink = Color(0xFFF7F3EA);

/// The panel's colours for [books], from the light at its top to its foot:
/// those of the land in the road of the first book's subject, lit once more.
/// Thinking's own is a grey, so another of the week's gives its colour before
/// it does.
List<Color> weekGround(List<CardBook> books) {
  String? keyOf(CardBook b) => topicKeyForName(b.first.topic);
  final CardBook of = books.firstWhere(
    (b) => keyOf(b) != 'thinking',
    orElse: () => books.first,
  );
  final List<Color>? tone = subjectPath(keyOf(of) ?? '')?.tone;
  const Color night = Color(0xFF07060B);
  final Color land = tone == null || tone.length < 6
      ? Color.lerp(of.first.color, night, 0.7)!
      : tone[4];
  final Color foot = tone == null || tone.length < 6
      ? Color.lerp(of.first.color, night, 0.88)!
      : tone[5];
  double lit(double part) => (part * 1.75).clamp(0, 1).toDouble();
  return [
    Color.from(
      alpha: 1,
      red: lit(land.r),
      green: lit(land.g),
      blue: lit(land.b),
    ),
    land,
    foot,
  ];
}

/// The week's free books, one beside another.
class WeekBooks extends StatelessWidget {
  const WeekBooks({
    super.key,
    required this.books,
    required this.readOf,
    required this.heard,
    required this.free,
    required this.onTap,
  });

  /// The books, the book of the week first.
  final List<CardBook> books;
  final int Function(CardBook book) readOf;
  final bool Function(CardBook book) heard;

  /// Whether to say they are free: on the free plan. With Astute+ every book
  /// is, and these are the week's.
  final bool free;
  final void Function(CardBook book) onTap;

  /// How many stand in a row, and the room between them and round them.
  static const int _across = 3;
  static const double _gap = 14, _side = 18;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return DecoratedBox(
      key: const ValueKey('week-books'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        // Lit from over its top edge, as the roads are from their sky.
        gradient: RadialGradient(
          center: const Alignment(0, -1.4),
          radius: 1.25,
          colors: weekGround(books),
          stops: const [0, 0.52, 1],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(_side, 17, _side, 17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The line beside the name while both keep to one line, and
            // under it where a language needs more.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 12,
              runSpacing: 3,
              children: [
                Semantics(
                  header: true,
                  child: FitText(
                    free ? l.bookFreeThisWeek : l.booksOfTheWeek,
                    style: AppText.display(
                      size: 22,
                      weight: FontWeight.w600,
                      height: 1.1,
                      spacing: -0.5,
                      color: _ink,
                    ),
                    maxLines: 2,
                    minSize: 17,
                    wholeWords: true,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    l.booksNewMonday,
                    style: AppText.body(
                      size: 13,
                      height: 1.25,
                      color: _ink.withValues(alpha: 0.78),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            LayoutBuilder(
              builder: (context, box) {
                final double width =
                    (box.maxWidth - _gap * (_across - 1)) / _across;
                return Wrap(
                  alignment: books.length < _across
                      ? WrapAlignment.center
                      : WrapAlignment.start,
                  spacing: _gap,
                  runSpacing: 16,
                  children: [
                    for (final CardBook b in books)
                      _Free(
                        book: b,
                        read: readOf(b),
                        heard: heard(b),
                        width: width,
                        onTap: () => onTap(b),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// One of them: its cover, and under it its minutes, or, begun, how far the
/// reader is.
class _Free extends StatelessWidget {
  const _Free({
    required this.book,
    required this.read,
    required this.heard,
    required this.width,
    required this.onTap,
  });

  final CardBook book;
  final int read;
  final bool heard;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final int of = book.cards.length;
    // The minutes alone, for books in cards and books with a summary: three
    // side by side are read against one another.
    final String long = l.bookMinutes(
      PillBank.summaryOf(book.id)?.minutes ?? bookMinutes(book),
    );
    final TextStyle said = AppText.body(
      size: 13,
      weight: FontWeight.w700,
      height: 1.25,
      color: _ink.withValues(alpha: 0.86),
    );
    return Semantics(
      button: true,
      label: [
        book.book.title,
        book.book.author,
        long,
        if (read > 0) l.doneOf(read, of),
      ].join(', '),
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('book-week-${book.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          // A hair less than its third, so that three always keep one row.
          width: width - 0.01,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  BookCover(book: book, width: width - 0.01, listenMark: heard),
                  if (read >= of)
                    const Positioned(
                      right: 5,
                      top: 5,
                      child: BookStateBadge(done: true),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              // The bars in the place of the minutes, at their height: the
              // panel is as tall whatever has been read.
              if (read > 0 && read < of)
                SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(13) * 1.25,
                  child: Center(
                    child: BookProgress(of: of, read: read, ink: _ink),
                  ),
                )
              else
                Text(
                  long,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: said,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
