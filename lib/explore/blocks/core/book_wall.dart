/// Books as a shop window shows them: on Explore for every subject, the
/// week's book large and the others beside it in two rows of covers, all
/// moving as one; on a subject's page, where they are two or three, each
/// wide, its cover beside what it gives.
///
/// The covers carry their own titles: under each, the shelf before wrote the
/// title again, two lines of what it is and five little bars, and took more
/// than a whole screen to show nine books (owner, 29 December 2026).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../paths/path_steps.dart' show PathBars;
import '../../../remote/knobs.dart';
import '../../../theme.dart';
import '../../../widgets/fit_text.dart';
import 'books_block.dart';

/// Whether the books stand as a window (`books.wall`); off, as they do since
/// the evening of 29 December 2026, the week's free ones side by side and
/// the shelf under them: the owner missed the two rows with their words.
const RemoteFlag kBookWall = RemoteFlag('books.wall', fallback: false);

/// How tall the window is, in points (`books.wallTall`): two covers and the
/// room between them; the week's book is as tall as both.
const RemoteNumber kBookWallTall = RemoteNumber(
  'books.wallTall',
  fallback: 320,
  min: 240,
  max: 440,
);

/// How wide a book stands on a subject's page, in points (`books.wide`).
const RemoteNumber kBookWide = RemoteNumber(
  'books.wide',
  fallback: 304,
  min: 230,
  max: 360,
);

/// The light words and marks take on a book's own colours.
const Color _ink = Color(0xFFF7F3EA);

/// The week's book and the others in two rows, one window.
class BookWall extends StatelessWidget {
  const BookWall({
    super.key,
    required this.week,
    required this.rest,
    required this.readOf,
    required this.heard,
    required this.free,
    required this.onTap,
  });

  /// The week's book; null, only the rows.
  final CardBook? week;
  final List<CardBook> rest;
  final int Function(CardBook book) readOf;
  final bool Function(CardBook book) heard;

  /// Whether to say that the week's is free: on the free plan.
  final bool free;
  final void Function(CardBook book) onTap;

  static const double _between = 12;

  /// As tall as the document says, and as larger words on the week's card
  /// need.
  static double heightOf(BuildContext context) {
    final TextScaler t = MediaQuery.textScalerOf(context);
    return kBookWallTall.value + math.max(0, t.scale(44) - 44);
  }

  @override
  Widget build(BuildContext context) {
    final double tall = heightOf(context);
    final double small = (tall - _between) / 2;
    final double width = small / 1.5;
    final int first = week == null ? 0 : 1;
    return SizedBox(
      height: tall,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        clipBehavior: Clip.none,
        itemCount: first + (rest.length / 2).ceil(),
        separatorBuilder: (_, _) => const SizedBox(width: _between),
        itemBuilder: (context, i) {
          if (i < first) {
            return _WeekCard(
              book: week!,
              read: readOf(week!),
              heard: heard(week!),
              free: free,
              width: tall * 0.67,
              onTap: () => onTap(week!),
            );
          }
          final int at = (i - first) * 2;
          return Column(
            children: [
              for (int r = 0; r < 2; r++) ...[
                if (r > 0) const SizedBox(height: _between),
                if (at + r < rest.length)
                  _Cover(
                    book: rest[at + r],
                    read: readOf(rest[at + r]),
                    heard: heard(rest[at + r]),
                    width: width,
                    onTap: () => onTap(rest[at + r]),
                  )
                else
                  SizedBox(width: width, height: small),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// A cover of the window: the book's own words on it, and on its foot how
/// far one begun is.
class _Cover extends StatelessWidget {
  const _Cover({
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
    return Semantics(
      button: true,
      label: [
        book.book.title,
        book.book.author,
        bookLength(l, book),
        if (read > 0) l.pathReadOf(read, of),
      ].join(', '),
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('book-${book.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          children: [
            BookCover(book: book, width: width, listenMark: heard),
            if (read >= of)
              const Positioned(
                right: 6,
                top: 6,
                child: BookStateBadge(done: true),
              )
            else if (read > 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _Begun(read / of),
              ),
          ],
        ),
      ),
    );
  }
}

/// How far a book is, along the foot of its cover, on a shade of its own so
/// that it is seen on any.
class _Begun extends StatelessWidget {
  const _Begun(this.share);

  final double share;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(6)),
    child: Container(
      padding: const EdgeInsets.fromLTRB(8, 18, 8, 8),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0xB8000000)],
        ),
      ),
      child: PathBars(
        shares: [share],
        colour: Colors.white,
        track: const Color(0x59FFFFFF),
        height: 3.5,
      ),
    ),
  );
}

/// The week's book, in the light of its cover: as tall as the two rows.
class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.book,
    required this.read,
    required this.heard,
    required this.free,
    required this.width,
    required this.onTap,
  });

  final CardBook book;
  final int read;
  final bool heard;
  final bool free;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final int of = book.cards.length;
    final String said = free ? l.bookFreeThisWeek : l.bookOfTheWeek;
    return Semantics(
      button: true,
      label: [
        l.bookOfTheWeek,
        book.book.title,
        book.book.author,
        if (free) l.bookFreeThisWeek,
        bookLength(l, book),
      ].join(', '),
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('book-week-${book.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            width: width,
            child: Stack(
              fit: StackFit.expand,
              children: [
                BookLight(book: book),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                  child: Column(
                    children: [
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, box) => Center(
                            child: BookCover(
                              book: book,
                              width: math.min(
                                box.maxHeight / 1.5,
                                box.maxWidth,
                              ),
                              listenMark: heard,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: _ink,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: FitText(
                            said,
                            maxLines: 1,
                            minSize: 12,
                            ellipsis: true,
                            style: AppText.body(
                              size: 13,
                              weight: FontWeight.w700,
                              height: 1.2,
                              color: const Color(0xFF111014),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        read > 0 && read < of
                            ? l.pathReadOf(read, of)
                            : bookLength(l, book),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 13,
                          weight: FontWeight.w600,
                          height: 1.25,
                          color: _ink.withValues(alpha: 0.84),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A book wide, on the light of its cover: what it is, what it gives, how
/// long it takes or how far the reader is.
class BookWide extends StatelessWidget {
  const BookWide({
    super.key,
    required this.book,
    required this.read,
    required this.heard,
    required this.onTap,
    this.about,
    this.badge,
  });

  final CardBook book;
  final int read;
  final bool heard;
  final VoidCallback onTap;

  /// What it gives, in a line or two; null, who wrote it.
  final String? about;

  /// What is special about it: free this week.
  final String? badge;

  static const double _cover = 98;

  /// How tall one is at the reader's text size.
  static double heightOf(BuildContext context) {
    final TextScaler t = MediaQuery.textScalerOf(context);
    return _cover * 1.5 + 32 + math.max(0, t.scale(100) - 100);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final int of = book.cards.length;
    final bool begun = read > 0 && read < of;
    final String last = begun
        ? l.pathReadOf(read, of)
        : read >= of
        ? l.areaStepDone
        : bookLength(l, book);
    return Semantics(
      button: true,
      label: [
        book.book.title,
        book.book.author,
        ?about,
        ?badge,
        last,
      ].join(', '),
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('book-${book.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              BookLight(book: book),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    BookCover(book: book, width: _cover, listenMark: heard),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FitText(
                            book.book.title,
                            maxLines: 3,
                            minSize: 16,
                            ellipsis: true,
                            wholeWords: true,
                            style: AppText.display(
                              size: 20,
                              weight: FontWeight.w600,
                              height: 1.1,
                              spacing: -0.4,
                              color: _ink,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Expanded(
                            child: Text(
                              about ?? book.book.author,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body(
                                size: 13.5,
                                height: 1.3,
                                color: _ink.withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            [?badge, last].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              size: 13,
                              weight: FontWeight.w700,
                              height: 1.25,
                              color: _ink.withValues(alpha: 0.9),
                            ),
                          ),
                          if (begun) ...[
                            const SizedBox(height: 8),
                            PathBars(
                              shares: [read / of],
                              colour: _ink,
                              track: _ink.withValues(alpha: 0.26),
                              height: 3.5,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
