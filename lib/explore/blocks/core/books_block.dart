/// Books in pills: a book's big ideas, a card each, read in a few minutes.
///
/// A book is the cards of the bank that name it (`book` on the card, see
/// [PillBook]): four to eight ideas in the book's own order, each a card in
/// the app's words, with the book named on its source. The section sets the
/// book of the week apart at its head, its cover large on a ground of its
/// subject's colour, with why it is worth the minutes and how long they
/// are; the other books follow in a row, each with its own cover (the
/// edition its ISBN names, published beside the cards; one drawn in the
/// subject's colour while it comes or where it will not), its title and
/// author, and how many of its ideas the reader has read. A book's page says
/// why it is worth the minutes: the prize, the copies sold, the bestseller
/// list; and who recommended it, of the people on What founders read
/// (founders_block.dart).
///
/// The way in is a path's: on the free plan a book's first [kBookFree]
/// ideas, then the card that offers the rest. One book a week is whole for
/// everybody, the same for every reader: the book of the week, set apart at
/// the head of the section. A book read whole is a reason to come back for
/// the next one; a book stopped at two of five, a reason to see the plans.
///
/// A book with a summary has a longer way in too: "Read in 15 minutes" on
/// its page, the book read whole in five to eight parts, and, behind the
/// switch `bookAudio`, the same summary read aloud (lib/books/). Its cards
/// stay as they are, under the summary.
library;

export '../../../data/books.dart';

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../analytics.dart';
import '../../../data/skill_levels.dart';
import '../../../data/skills.dart';
import '../../../books/book_player_view.dart'
    show bookAudioOffered, bookHeard, bookPlayerRoom;
import '../../../courses/cover.dart' show CoverSpec, paintCover;
import '../../../books/book_player.dart';
import '../../../books/sharpen_view.dart';
import '../../../books/summary_entry.dart';
import '../../../data/book_areas.dart';
import '../../../data/founders.dart';
import '../../../data/learn_for.dart';
import '../../../data/books.dart';
import '../../../data/topics.dart' show kTopics, legibleOn;
import '../../../data/pill_bank.dart';
import '../../../l10n/l10n.dart';
import '../../../remote/knobs.dart';
import '../../../remote/remote_screens.dart' show remoteText;
import '../../../legal.dart' show openLink;
import '../../../models/book_summary.dart';
import '../../../models/pill.dart';
import '../../../remote/remote_books.dart';
import '../../../screens/deck_viewer_screen.dart';
import '../../../state/app_state.dart';
import '../../../theme.dart';
import '../../../widgets/fit_text.dart';
import '../../../widgets/premium.dart';
import '../../../widgets/subject_icon.dart';
import '../../../widgets/sheet_actions.dart' show SheetPrimary, SheetTonal;
import '../../../widgets/quick_return.dart' show BackHeaderPage;
import '../../../widgets/ui.dart' show BackCircle;
import '../../../widgets/web/card_thumb.dart';
import '../../explore_block.dart';
import 'book_wall.dart';
import 'week_books.dart';
import 'founders_block.dart' show FounderFace, FounderPhotoCredit, FounderWords;
import '../../../widgets/explore/explore_engine.dart' show seeAllPage;
import '../../../widgets/explore/first_shelves.dart' show ShelfLink;
import 'layout.dart';
import '../../../screens/reader_library_screen.dart'
    show BookListButton, openReaderLibrary;

/// The block: see the library's own words.
/// A book's title by its id, from the bank; the id when it is not there.
String bookTitleOf(String id) {
  for (final Pill p in PillBank.live) {
    if (p.book?.id == id) return bookEdits().named(p.book!).title;
  }
  return id;
}

class BooksBlock extends ExploreBlock with SectionLayout {
  const BooksBlock();

  @override
  String get name => 'books';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final AppState app = host.app;
    final List<CardBook> books = booksOf(
      PillBank.live,
      today: app.today,
      subject: host.subject,
    );
    if (books.isEmpty) return null;
    // The week's book alone (`"only": "week"`): where every book stands
    // further down the same page, a row of some of them says nothing more.
    if (section.json['only'] == 'week') return _week(context, app, books);
    // The days another row of the page has the books (What founders read):
    // one row of books a day. A subject's page keeps its own.
    if (host.subject == null) {
      if (section.json['givesWay'] case final List days
          when days.contains(app.today.weekday)) {
        return null;
      }
    }
    // The week's free books at the head, the ones among them (on a
    // subject's page there may be none), the others in the rows under them.
    final List<CardBook> free = weekBooks(app, books);
    // The books for what the reader wants to learn today first, then those of
    // their areas (lib/data/book_areas.dart), the week's turn kept.
    final List<CardBook> turn = favouring([
      for (final CardBook b in books)
        if (!free.contains(b)) b,
    ], app.aims);
    final List<CardBook> rest = {
      if (host.subject == null)
        for (final Skill s in skillsOfDay(learnSkillsOf(app), app.today))
          ...booksForSkill(s, turn).take(3),
      ...turn,
    }.toList();
    int readOf(CardBook b) => _readOf(app, b);
    final double width = kBookShelfWidth.value.toDouble();
    // What each book gives, in the document's own words (`lines`), two rows
    // under its title in the place of the author, whom the cover names.
    final Object? lines = section.json['lines'];
    String? aboutOf(CardBook b) =>
        lines is Map ? remoteText(lines[b.id], host.language, max: 90) : null;
    final String? title = section.title(host.language);
    final bool library = section.json['library'] == true;
    // Every book at once, on a page of its own: the library.
    final Widget links = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The reader's own shelves (their list, begun, finished) are the
        // profile's: here only where the document asks for the link
        // (`"library": true`), the owner having asked it gone from Explore
        // (20 December 2026).
        if (library)
          ShelfLink(
            key: const ValueKey('books-my-library'),
            label: context.l10n.libraryTitle,
            onTap: () => openReaderLibrary(context, app, from: 'explore'),
          ),
        if (books.length > 3) ...[
          if (library) const Gap.across(14),
          ShelfLink(
            key: const ValueKey('books-see-all'),
            label: context.l10n.booksSeeAll,
            onTap: () {
              final String? page = seeAllPage(host, section);
              page != null ? host.openPage(page) : openLibrary(context, app);
            },
          ),
        ],
      ],
    );
    // Beside the name while it keeps to one line there; where a longer
    // language would push it onto two or three, under the line instead.
    final bool beside =
        title == null ||
        _headFits(context, title, [
          if (library) context.l10n.libraryTitle,
          if (books.length > 3) context.l10n.booksSeeAll,
        ]);
    // The books one row over another, moving as one shelf (`books.shelfRows`,
    // the owner's, 25 December 2026): down, then along, so the first books
    // are the first seen. A handful, on a subject's page, keeps to one row.
    Widget shelf() {
      final int rows = rest.length >= kBookShelfRows.value * 3
          ? kBookShelfRows.value
          : 1;
      final bool larger = MediaQuery.textScalerOf(context).scale(10) > 10;
      final bool begun = rest.any((b) => readOf(b) > 0);
      // A little over where the reader's type is larger: a title set a step
      // smaller there keeps its lines a fraction taller.
      final double tall =
          _BookTile.heightOf(
            context,
            rest,
            width,
            // At a large text size a long title takes a third line however
            // small it is set.
            lines: MediaQuery.textScalerOf(context).scale(10) > 13 ? 3 : 2,
            aboutOf: aboutOf,
            dashes: begun,
          ) +
          (larger ? 10 : 0);
      const double between = 14;
      final boxes = _BookTile.boxesOf(context, rest, width, lines: 2);
      Widget tile(CardBook b) => _BookTile(
        book: b,
        heard: BookCover.canListen(app, b),
        width: width,
        about: aboutOf(b),
        boxes: boxes,
        dashes: begun,
        read: readOf(b),
        weekly: false,
        locked: !bookWhole(app, b),
        onTap: () => openBookPage(context, app, b),
      );
      return SizedBox(
        height: tall * rows + between * (rows - 1),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: margins(context, const EdgeInsets.symmetric(horizontal: 20)),
          itemCount: (rest.length / rows).ceil(),
          separatorBuilder: (_, _) => const Gap.across(12),
          itemBuilder: (context, i) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int r = 0; r < rows; r++)
                if (i * rows + r < rest.length)
                  Pad(
                    padding: EdgeInsets.only(top: r == 0 ? 0 : between),
                    child: SizedBox(
                      height: tall,
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: tile(rest[i * rows + r]),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      );
    }

    void open(CardBook b) => openBookPage(context, app, b);
    // On a subject's own page, where they are a few, each book wide. For
    // every subject, the week's free books over the shelf, or, with
    // `books.wall`, a window of covers (book_wall.dart).
    final bool wall = kBookWall.on(app.remoteHere);
    Widget window() => BookWall(
      week: free.firstOrNull,
      rest: [...free.skip(1), ...rest],
      readOf: readOf,
      heard: (b) => BookCover.canListen(app, b),
      free: !app.isPlus,
      onTap: open,
    );
    Widget wide() {
      final List<CardBook> all = [...free, ...rest];
      return LayoutBuilder(
        builder: (context, box) {
          final double room = box.maxWidth - 40;
          final double width = all.length == 1
              ? room
              : kBookWide.value.toDouble().clamp(0, room * 0.88);
          return SizedBox(
            height: BookWide.heightOf(context),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: margins(
                context,
                const EdgeInsets.symmetric(horizontal: 20),
              ),
              itemCount: all.length,
              separatorBuilder: (_, _) => const Gap.across(12),
              itemBuilder: (context, i) => SizedBox(
                width: width,
                child: BookWide(
                  book: all[i],
                  read: readOf(all[i]),
                  heard: BookCover.canListen(app, all[i]),
                  about: aboutOf(all[i]),
                  badge: free.contains(all[i]) && !app.isPlus
                      ? context.l10n.bookFreeThisWeek
                      : null,
                  onTap: () => open(all[i]),
                ),
              ),
            ),
          );
        },
      );
    }

    return SectionFrame(
      title: title,
      line: section.subtitle(host.language),
      trailing: beside ? links : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!beside)
            Pad(
              padding: const EdgeInsets.fromLTRB(12, 0, 20, 14),
              child: Align(alignment: Alignment.centerLeft, child: links),
            ),
          // A book finished three days or two weeks ago comes back with a
          // question (lib/books/sharpen_view.dart); nothing when none is due.
          Pad(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: BookReviewCard(app: app, titleOf: bookTitleOf),
          ),
          if (bookReviewsDue(app).isNotEmpty) const Gap(16),
          if (host.subject != null)
            wide()
          else if (wall)
            window()
          else ...[
            if (free.isNotEmpty)
              Pad(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _weekHead(context, app, free),
              ),
            if (free.isNotEmpty && rest.isNotEmpty) const Gap(20),
            if (rest.isNotEmpty) shelf(),
          ],
        ],
      ),
    );
  }
}

/// How many of [book]'s cards [app]'s reader has read.
int _readOf(AppState app, CardBook book) =>
    book.cards.where((p) => app.seenIds.contains(p.id)).length;

/// The week's free books at the head of the books: side by side on one
/// ground ([WeekBooks]), or, where the document has one alone, that one
/// large ([WeekBook]).
Widget _weekHead(BuildContext context, AppState app, List<CardBook> free) =>
    free.length > 1
    ? WeekBooks(
        books: free,
        readOf: (b) => _readOf(app, b),
        heard: (b) => BookCover.canListen(app, b),
        free: !app.isPlus,
        onTap: (b) => openBookPage(context, app, b),
      )
    : WeekBook(
        book: free.single,
        read: _readOf(app, free.single),
        heard: BookCover.canListen(app, free.single),
        free: !app.isPlus,
        onTap: () => openBookPage(context, app, free.single),
      );

/// The week's books on their own, under the question a book finished lately
/// comes back with, when one is due; null when there is neither.
Widget? _week(BuildContext context, AppState app, List<CardBook> books) {
  final List<CardBook> free = weekBooks(app, books);
  final bool due = bookReviewsDue(app).isNotEmpty;
  if (free.isEmpty && !due) return null;
  return Pad(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (due) ...[
          BookReviewCard(app: app, titleOf: bookTitleOf),
          if (free.isNotEmpty) const Gap(16),
        ],
        if (free.isNotEmpty) _weekHead(context, app, free),
      ],
    ),
  );
}

/// Whether a shelf's [title] keeps to one line with [links] (ShelfLink
/// labels) beside it, at the page's width and the reader's text size.
bool _headFits(BuildContext context, String title, List<String> links) {
  final TextScaler scale = MediaQuery.textScalerOf(context);
  double widthOf(String text, TextStyle style) => (TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: scale,
    maxLines: 1,
  )..layout()).width;
  final double room = MediaQuery.sizeOf(context).width - 40;
  double used = widthOf(
    title,
    AppText.body(size: 19, weight: FontWeight.w700, spacing: -0.45),
  );
  for (final (int i, String label) in links.indexed) {
    used +=
        (i == 0 ? 12 : 14) +
        8 +
        widthOf(label, AppText.body(size: 13.5, weight: FontWeight.w600)) +
        scale.scale(18);
  }
  return used <= room;
}

/// The book of the week at the head of the books: its cover large, on a
/// ground of its subject's colour; what it is, why it is worth the minutes,
/// how many they are, and how far the reader is. Whole for everybody this
/// week, which a reader on the free plan is told.
class WeekBook extends StatelessWidget {
  const WeekBook({
    super.key,
    required this.book,
    required this.read,
    required this.free,
    required this.onTap,
    this.heard = false,
  });

  final CardBook book;
  final int read;

  /// Whether it can be heard ([BookCover.canListen]).
  final bool heard;

  /// Whether to say it is free this week: on the free plan.
  final bool free;
  final VoidCallback onTap;

  static const double cover = 112;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // Always at night: the panel is the cover itself, out of focus and
    // darkened, so each week has the book's own colours.
    const Color ink = Color(0xFFF7F3EA);
    final String meta = bookLength(l, book);
    return Semantics(
      button: true,
      label: [
        l.bookOfTheWeek,
        book.book.title,
        book.book.author,
        if (free) l.bookFreeThisWeek,
        meta,
      ].join(', '),
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('book-week-${book.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: rounded(24),
          child: Stack(
            children: [
              Positioned.fill(child: BookLight(book: book)),
              Pad(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.topLeft,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            BookCover(
                              book: book,
                              width: cover,
                              listenMark: heard,
                            ),
                            if (read >= book.cards.length)
                              const Positioned(
                                right: 6,
                                top: 6,
                                child: BookStateBadge(done: true),
                              ),
                          ],
                        ),
                      ),
                      const Gap.across(16),
                      Expanded(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: cover * 1.5,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.bookOfTheWeek.toUpperCase(),
                                style: AppText.label(
                                  size: 12,
                                  weight: FontWeight.w800,
                                  spacing: 1.2,
                                  height: 1.25,
                                  color: ink.withValues(alpha: 0.78),
                                ),
                              ),
                              const Gap(8),
                              Text(
                                book.book.title,
                                style: AppText.display(
                                  size: 22,
                                  weight: FontWeight.w600,
                                  height: 1.08,
                                  spacing: -0.5,
                                  color: ink,
                                ),
                              ),
                              const Gap(5),
                              Text(
                                book.book.author,
                                style: AppText.body(
                                  size: 13.5,
                                  height: 1.25,
                                  color: ink.withValues(alpha: 0.78),
                                ),
                              ),
                              const Spacer(),
                              if (book.book.badge.isNotEmpty) ...[
                                const Gap(10),
                                Text(
                                  book.book.badge,
                                  style: AppText.body(
                                    size: 12.5,
                                    height: 1.3,
                                    color: ink.withValues(alpha: 0.84),
                                  ),
                                ),
                              ],
                              const Gap(10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  if (free)
                                    _Chip(
                                      text: l.bookFreeThisWeek,
                                      ground: ink,
                                      ink: const Color(0xFF111014),
                                    ),
                                  Text(
                                    meta,
                                    style: AppText.body(
                                      size: 12.5,
                                      weight: FontWeight.w700,
                                      color: ink.withValues(alpha: 0.78),
                                    ),
                                  ),
                                ],
                              ),
                              const Gap(10),
                              BookProgress(
                                of: book.cards.length,
                                read: read,
                                ink: ink,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// [book]'s cover far out of focus and darkened: a ground of its own colours
/// for words in white. The subject's colour while the cover is not at hand.
class BookLight extends StatelessWidget {
  const BookLight({required this.book});

  final CardBook book;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ColoredBox(
      color: Color.lerp(book.first.color, Colors.black, 0.6)!,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ImageFiltered(
            imageFilter: ui.ImageFilter.blur(
              sigmaX: 34,
              sigmaY: 34,
              tileMode: TileMode.mirror,
            ),
            child: Transform.scale(
              scale: 1.25,
              child: Image(
                image: bookCoverImage(book.book),
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.black.withValues(alpha: kBookWeekDark.value / 100),
                  Colors.black.withValues(
                    alpha: (kBookWeekDark.value + 14).clamp(0, 100) / 100,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// How many rows of books stand on Explore's shelf, one over another
/// (`books.shelfRows`); a shelf of fewer than three to a row keeps to one.
const RemoteNumber kBookShelfRows = RemoteNumber(
  'books.shelfRows',
  fallback: 2,
  min: 1,
  max: 3,
);

/// How wide a book stands on Explore's shelf, in points
/// (`books.shelfWidth`).
const RemoteNumber kBookShelfWidth = RemoteNumber(
  'books.shelfWidth',
  fallback: 136,
  min: 104,
  max: 180,
);

/// How dark the book of the week's panel is made over its cover's colours,
/// in hundredths, for the words on it to read on any cover.
const RemoteNumber kBookWeekDark = RemoteNumber(
  'books.weekDark',
  fallback: 58,
  min: 45,
  max: 85,
);

/// The height [text] takes set in [style] (over the page's own) at most
/// [width] wide, at the reader's text size: what a tile must hold to show
/// it whole, never cut short.
double wordsHeight(
  BuildContext context,
  String text,
  TextStyle style,
  double width,
) {
  final TextPainter painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
  )..layout(maxWidth: width);
  final double height = painter.height;
  painter.dispose();
  return height;
}

/// Whether [book] is one of the week's: read whole by everybody.
bool freeThisWeek(AppState app, CardBook book) =>
    freeBooksOf(PillBank.live, app.today).contains(book.id);

/// The week's free books among [books], the book of the week first.
List<CardBook> weekBooks(AppState app, List<CardBook> books) => [
  for (final String id in freeBooksOf(PillBank.live, app.today))
    for (final CardBook b in books)
      if (b.id == id) b,
];

/// Whether [book] is whole for [app]'s reader: Astute+, or one of the
/// week's.
bool bookWhole(AppState app, CardBook book) =>
    app.isPlus || freeThisWeek(app, book);

/// Opens [book] at full size, an idea at a time, counted as read as they
/// go: whole on Astute+ and for the week's books, from [from]; on the
/// free plan its first [kBookFree], then the card that offers the rest.
Future<void> openBook(
  BuildContext context,
  AppState app,
  CardBook book, {
  int from = 0,
}) {
  final bool whole = bookWhole(app, book);
  return Navigator.of(context).push(
    AstuteRoute(
      builder: (_) => DeckViewerScreen(
        app: app,
        deck: whole ? book.cards : book.cards.take(kBookFree).toList(),
        title: book.book.title,
        initialIndex: whole ? from : 0,
        countsAsRead: true,
        answering: true,
        source: 'book',
        of: book.cards.length,
        end: whole
            ? BookDone(app: app, book: book)
            : BookMore(app: app, book: book),
      ),
    ),
  );
}

/// How long [book] is, as its page says it: the minutes of its summary where
/// it has one, else its cards and theirs. Its shelf said 6 minutes and its
/// page 14.
String bookLength(AppLocalizations l, CardBook book) =>
    switch (PillBank.summaryOf(book.id)) {
      final SummaryRef s => l.bookMinutes(s.minutes),
      null =>
        '${l.bookIdeas(book.cards.length)} · '
            '${l.bookMinutes(bookMinutes(book))}',
    };

/// The name of the set of covers the site publishes, as this build was
/// made: the `version` of web/cards/covers/SOURCES.json. The document's
/// own (`books.coversVersion`, [RemoteBooks.coversVersion]) wins, so a
/// cover changed on the site reaches phones with the next document, no
/// release needed (the document the build carries has it too); this is
/// only for a phone with no document at all.
const String kBookCoversVersion = '870ee133796a';

/// Where a book's cover is published: beside the cards, by the book's id
/// (`web/cards/covers/<id>.jpg`, the publisher's cover of the edition its
/// `isbn` names, from Open Library; each one's source is recorded in
/// web/cards/covers/SOURCES.json), under the covers' version, so a phone
/// that kept a cover fetches it again once it has changed.
Uri bookCoverUrl(PillBook book) => CardThumb.urlOf(
  'covers/${book.id}.jpg?v=${RemoteBooks.coversVersion ?? kBookCoversVersion}',
);

/// The picture on [book]'s cover: the server's, when it publishes one and
/// it is at hand (`remote/books/<id>/`, lib/remote/remote_books.dart), else
/// the site's ([bookCoverUrl]).
ImageProvider bookCoverImage(PillBook book) =>
    RemoteBooks.coverOf(book.id) ?? CardThumb.image(bookCoverUrl(book));

/// A book's cover: the server's ([bookCoverImage]) or the edition's own
/// front, which gives the shelf its weight. While it loads, or where it
/// cannot be had, the cover is drawn instead: the subject's colour, its
/// mark, the title in the app's serif and the author (lib/courses/cover.dart).
class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.book,
    required this.width,
    this.listenMark = false,
  });

  final CardBook book;
  final double width;

  /// Whether the cover says, with headphones on its foot, that the book can
  /// be heard as well as read: pass [canListen].
  final bool listenMark;

  /// Whether [book] can be heard: a summary, and the voice offered to read
  /// it ([bookAudioOffered]: the server's switch and a reachable, configured
  /// voice). The one test behind the headphones on a cover, the minutes
  /// chip on Learn and Listen on the book's page, so they always agree.
  static bool canListen(AppState app, CardBook book) =>
      PillBank.summaryOf(book.id) != null && bookHeard(app, book.id);

  /// What the cover shows.
  static CoverSpec specOf(CardBook book) => CoverSpec(
    color: book.first.color,
    seed: book.id,
    subject: book.first.topic,
    title: book.book.title,
    eyebrow: book.book.author,
  );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    // A cover from the server comes in the moment it is on the phone.
    valueListenable: RemoteBooks.revision,
    builder: (context, _, _) => _cover(context),
  );

  Widget _cover(BuildContext context) {
    final double height = width * 1.5;
    final Widget drawn = RepaintBoundary(
      child: CustomPaint(
        size: Size(width, height),
        painter: _BookCoverPainter(specOf(book)),
      ),
    );
    final Widget cover = Semantics(
      image: true,
      label: '${book.book.title}, ${book.book.author}',
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: rounded(width * 0.06),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: width * 0.12,
              offset: Offset(0, width * 0.04),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Image(
          image: bookCoverImage(book.book),
          fit: BoxFit.cover,
          width: width,
          height: height,
          excludeFromSemantics: true,
          frameBuilder: (context, child, frame, synchronous) => Stack(
            fit: StackFit.expand,
            children: [
              // Under the picture until it stands whole: taken away as it
              // began to come, the cover went black for a moment.
              if (!synchronous) drawn,
              AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 220),
                child: child,
              ),
            ],
          ),
          errorBuilder: (context, error, stack) => drawn,
        ),
      ),
    );
    if (!listenMark) return cover;
    return Stack(
      children: [
        cover,
        Positioned(
          left: width * 0.06,
          bottom: width * 0.06,
          child: _ListenMark(
            size: width < 60
                ? 20
                : width < 100
                ? 24
                : 30,
          ),
        ),
      ],
    );
  }
}

/// Headphones on a dark glass disc: this book can be heard.
class _ListenMark extends StatelessWidget {
  const _ListenMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('book-listen-mark'),
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.black.withValues(alpha: 0.78),
    ),
    child: Icon(
      Icons.headphones_rounded,
      size: size * 0.58,
      color: Colors.white,
    ),
  );
}

class _BookCoverPainter extends CustomPainter {
  _BookCoverPainter(this.spec);

  final CoverSpec spec;

  @override
  void paint(Canvas canvas, Size size) => paintCover(canvas, size, spec);

  @override
  bool shouldRepaint(_BookCoverPainter old) => old.spec != spec;
}

/// A book read whole (a tick), or one for Astute+ (a lock), on its cover's
/// corner; [small] on a cover a row of a page holds.
class BookStateBadge extends StatelessWidget {
  const BookStateBadge({super.key, required this.done, this.small = false});

  final bool done;
  final bool small;

  @override
  Widget build(BuildContext context) => Container(
    padding: margins(
      context,
      EdgeInsets.all(done ? (small ? 2 : 3) : (small ? 4 : 5)),
    ),
    decoration: BoxDecoration(
      color: done
          ? const Color(0xFF22C55E)
          : Colors.black.withValues(alpha: 0.55),
      shape: BoxShape.circle,
    ),
    child: Icon(
      done ? Icons.check_rounded : Icons.lock_rounded,
      size: done ? (small ? 12 : 14) : (small ? 10 : 12),
      color: Colors.white,
    ),
  );
}

/// A book in the row: its cover, how far the reader has read right under
/// it, then its title and its author. In the library the week's book says
/// so under its dashes, never over the publisher's title.
class _BookTile extends StatelessWidget {
  const _BookTile({
    required this.book,
    required this.read,
    required this.weekly,
    required this.locked,
    required this.onTap,
    this.width = rowWidth,
    this.line = false,
    this.dashes = true,
    this.boxes,
    this.heard = false,
    this.about,
  });

  /// Whether room is kept for the dashes: in the library, only in a row with
  /// a book begun, so the others have their titles right under their covers.
  final bool dashes;

  /// Whether it can be heard ([BookCover.canListen]).
  final bool heard;

  /// What the book gives, in a line or two; null shows the author.
  final String? about;

  /// The tile's width where none is given.
  static const double rowWidth = 116;

  /// The gap between the cover and its dashes.
  static const double _underCover = 8;

  /// The gap between the dashes and the words.
  static const double _underDashes = 10;

  /// What a row's tiles share ([boxesOf]): the height kept for the week's
  /// line, so every title starts on one line across the row, and the
  /// tallest title and author together, which sizes the row. The dashes
  /// need nothing: every cover is as tall, so they sit on one line anyway.
  final ({double line, double words})? boxes;

  /// The row's boxes for [books] as tiles [width] wide, at the reader's
  /// text size; the week's line counted where one of them is [marked].
  static ({double line, double words}) boxesOf(
    BuildContext context,
    Iterable<CardBook> books,
    double width, {
    bool Function(CardBook)? marked,
    int lines = 3,
    String? Function(CardBook)? aboutOf,
  }) {
    final Palette p = context.p;
    double line = 0, words = 0;
    for (final CardBook b in books) {
      if (marked?.call(b) ?? false) {
        line =
            wordsHeight(
              context,
              context.l10n.bookFreeThisWeek.toUpperCase(),
              _lineStyle(p),
              width,
            ) +
            2;
      }
      words = math.max(
        words,
        math.min(
              wordsHeight(context, b.book.title, _titleStyle(p), width),
              wordsHeight(context, 'A', _titleStyle(p), width) * lines,
            ) +
            // On the shelf the author keeps to one line, as it is drawn;
            // what the book gives, to two.
            (aboutOf?.call(b) != null
                ? _aboutGap +
                      wordsHeight(context, 'A\nA', _aboutStyle(p), width)
                : wordsHeight(
                    context,
                    lines < 3 ? 'A' : b.book.author,
                    _authorStyle(p),
                    width,
                  )),
      );
    }
    return (line: line, words: words);
  }

  static TextStyle _lineStyle(Palette p) => AppText.body(
    size: 12,
    weight: FontWeight.w800,
    height: 1.25,
    spacing: 0.7,
    color: p.ink.withValues(alpha: 0.62),
  );

  static TextStyle _titleStyle(Palette p) => AppText.body(
    size: 13.5,
    weight: FontWeight.w700,
    height: 1.25,
    color: p.ink,
  );

  static TextStyle _authorStyle(Palette p) =>
      AppText.body(size: 12, height: 1.3, color: p.inkMuted);

  static TextStyle _aboutStyle(Palette p) =>
      AppText.body(size: 12.5, height: 1.3, color: p.inkMuted);

  static const double _aboutGap = 3;

  /// How tall a row of [books] stands as tiles [width] wide, at the
  /// reader's text size: the cover, the dashes, the week's line and the
  /// tallest title and author together ([boxesOf]). A shorter tile's room
  /// left over falls at its foot, where it is not seen.
  static double heightOf(
    BuildContext context,
    Iterable<CardBook> books,
    double width, {
    bool Function(CardBook)? marked,
    int lines = 3,
    String? Function(CardBook)? aboutOf,
    bool dashes = true,
  }) {
    final boxes = boxesOf(
      context,
      books,
      width,
      marked: marked,
      lines: lines,
      aboutOf: aboutOf,
    );
    final double most =
        width * 1.5 +
        (dashes ? _underCover + 3 : 0) +
        _underDashes +
        boxes.line +
        boxes.words;
    return (most + 6).ceilToDouble();
  }

  final CardBook book;
  final int read;
  final bool weekly;
  final bool locked;
  final VoidCallback onTap;
  final double width;

  /// Whether the tile may carry the week's line (the library's do).
  final bool line;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final bool marked = line && weekly;
    return Semantics(
      button: true,
      label: [
        book.book.title,
        book.book.author,
        if (marked) l.bookFreeThisWeek,
      ].join(', '),
      child: GestureDetector(
        key: ValueKey('book-${book.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  BookCover(book: book, width: width, listenMark: heard),
                  // A book read whole says so, where a locked one shows
                  // its lock.
                  if (read >= book.cards.length)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: BookStateBadge(
                        key: ValueKey('book-read-${book.id}'),
                        done: true,
                      ),
                    )
                  else if (locked && LibraryScreen.kCoverLock.value == 1)
                    const Positioned(
                      right: 6,
                      top: 6,
                      child: BookStateBadge(done: false),
                    ),
                ],
              ),
              // A book not begun shows no dashes: only the books under way
              // carry them (beside one, the room is kept, so the row's titles
              // still start on one line).
              if (dashes) ...[
                const SizedBox(height: _underCover),
                Opacity(
                  opacity: read == 0 ? 0 : 1,
                  child: BookProgress(of: book.cards.length, read: read),
                ),
              ],
              const SizedBox(height: _underDashes),
              if (marked)
                Pad(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    l.bookFreeThisWeek.toUpperCase(),
                    key: const ValueKey('book-weekly'),
                    style: _lineStyle(p),
                  ),
                )
              else if ((boxes?.line ?? 0) > 0)
                SizedBox(height: boxes!.line),
              // A step smaller rather than a word broken in two
              // ("Superforecastin / g" on a phone, 16 December).
              FitText(
                book.book.title,
                style: _titleStyle(p),
                maxLines: line ? 3 : 2,
                minSize: 10.5,
                wholeWords: true,
              ),
              // Never over the cover's own words.
              if (about != null) ...[
                const SizedBox(height: _aboutGap),
                Text(
                  about!,
                  style: _aboutStyle(p),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ] else
                Text(
                  book.book.author,
                  style: _authorStyle(p),
                  maxLines: line ? null : 1,
                  overflow: line ? null : TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A dash for each idea, filled for the ones read.
class BookProgress extends StatelessWidget {
  const BookProgress({
    super.key,
    required this.of,
    required this.read,
    this.ink,
  });

  /// The dashes' colour, where they are not on the page.
  final Color? ink;

  final int of;
  final int read;

  @override
  Widget build(BuildContext context) {
    final Color ink = this.ink ?? context.p.ink;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (int i = 0; i < of; i++) ...[
            if (i > 0) const Gap.across(3),
            Expanded(
              child: Container(
                height: 3,
                decoration: BoxDecoration(
                  color: ink.withValues(alpha: i < read ? 0.85 : 0.16),
                  borderRadius: rounded(2),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.ground, required this.ink});

  final String text;
  final Color ground;
  final Color ink;

  @override
  Widget build(BuildContext context) => Container(
    padding: margins(
      context,
      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    ),
    decoration: BoxDecoration(color: ground, borderRadius: rounded(99)),
    child: Text(
      text,
      style: AppText.body(size: 12, weight: FontWeight.w800, color: ink),
    ),
  );
}

/// A book's own page, as a reader opens it from the row: the cover, the
/// title and the author, why it is worth the minutes, how long it takes,
/// its ideas in order (read, still to read, or for Astute+), and the way in.
class BookScreen extends StatelessWidget implements NamedScreen {
  const BookScreen({super.key, required this.app, required this.book});

  final AppState app;
  final CardBook book;

  /// Opens the book at idea [i]. An idea past the free ones goes through
  /// the plans first and then straight to it, not back to the first two.
  void _openAt(BuildContext context, int i) {
    if (bookWhole(app, book) || i < kBookFree) {
      openBook(context, app, book, from: i);
      return;
    }
    requirePlus(
      context,
      app,
      () => openBook(context, app, book, from: i),
      source: 'book idea',
    );
  }

  @override
  String get screenName => 'book';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    // A book with a summary opens on it; its cards follow, as they were.
    final SummaryRef? summary = PillBank.summaryOf(book.id);
    final bool oneList = summary != null && kOneList.on(app.remoteHere);
    return ListenableBuilder(
      listenable: Listenable.merge([app, BookPlayer.current]),
      builder: (context, _) {
        final bool whole = bookWhole(app, book);
        final List<bool> read = [
          for (final Pill c in book.cards) app.seenIds.contains(c.id),
        ];
        final int next = read.indexOf(false);
        final String go = next == -1
            ? l.bookAgain
            : next == 0
            ? l.bookStart
            : l.bookContinue;
        // The page runs on under the back button and the status bar, and
        // dissolves into its own colour all the way to the top.
        return Scaffold(
          backgroundColor: p.surface,
          body: BackHeaderPage(
            header: Row(
              children: [
                BackCircle(onPressed: () => Navigator.of(context).pop()),
                const Spacer(),
                BookListButton(app: app, book: book),
              ],
            ),
            builder: (context, top) => ListView(
              padding: margins(
                context,
                EdgeInsets.fromLTRB(
                  24,
                  top + 4,
                  24,
                  MediaQuery.paddingOf(context).bottom +
                      28 +
                      bookPlayerRoom(context),
                ),
              ),
              children: [
                Center(
                  // No headphones on its foot, as on a shelf: Listen stands
                  // right under it, and they lay over the author's name.
                  child: BookCover(book: book, width: 168),
                ),
                const Gap(22),
                Text(
                  book.book.title,
                  textAlign: TextAlign.center,
                  style: AppText.display(
                    size: 26,
                    weight: FontWeight.w600,
                    height: 1.1,
                    spacing: -0.6,
                    color: p.ink,
                  ),
                ),
                const Gap(6),
                Text(
                  '${book.book.author} · ${book.book.year}',
                  textAlign: TextAlign.center,
                  style: AppText.body(size: 15, color: p.inkMuted),
                ),
                if (book.book.badge.isNotEmpty) ...[
                  const Gap(12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.workspace_premium_rounded,
                        size: 17,
                        color: p.ink.withValues(alpha: 0.7),
                      ),
                      const Gap.across(6),
                      Flexible(
                        child: Text(
                          book.book.badge,
                          textAlign: TextAlign.center,
                          style: AppText.body(
                            size: 13.5,
                            weight: FontWeight.w600,
                            color: p.ink.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const Gap(14),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    // With a summary, each way in says its own minutes.
                    if (summary == null)
                      Text(
                        '${l.bookIdeas(book.cards.length)} · '
                        '${l.bookMinutes(bookMinutes(book))}',
                        style: AppText.body(
                          size: 13.5,
                          weight: FontWeight.w700,
                          color: p.inkMuted,
                        ),
                      ),
                    if (freeThisWeek(app, book))
                      _Chip(
                        text: l.bookFreeThisWeek,
                        ground: p.inverse,
                        ink: p.onInverse,
                      ),
                  ],
                ),
                const Gap(22),
                if (summary != null)
                  SummaryBlock(
                    key: const ValueKey('book-summary'),
                    app: app,
                    book: book,
                    summaryRef: summary,
                  )
                else
                  SheetPrimary(
                    key: const ValueKey('book-go'),
                    label: go,
                    onTap: () => _openAt(context, next == -1 ? 0 : next),
                  ),
                if (picksOf(book.id) case final List<(Founder, BookPick)> picks
                    when picks.isNotEmpty) ...[
                  const Gap(28),
                  Text(
                    l.bookRecommendedBy.toUpperCase(),
                    style: AppText.body(
                      size: 12,
                      weight: FontWeight.w800,
                      spacing: 1.3,
                      color: p.ink.withValues(alpha: 0.5),
                    ),
                  ),
                  const Gap(10),
                  for (final (Founder who, BookPick pick) in picks)
                    _PickRow(
                      key: ValueKey('book-pick-${who.id}'),
                      founder: who,
                      pick: pick,
                    ),
                ],
                if (oneList) ...[
                  const Gap(22),
                  _IdeasDoor(
                    key: const ValueKey('book-go'),
                    title: l.bookIdeas(book.cards.length),
                    line: l.bookMinutes(bookMinutes(book)),
                    onTap: () => _openAt(context, next == -1 ? 0 : next),
                  ),
                ] else ...[
                  const Gap(28),
                  Text(
                    l.bookTheIdeas.toUpperCase(),
                    style: AppText.body(
                      size: 12,
                      weight: FontWeight.w800,
                      spacing: 1.3,
                      color: p.ink.withValues(alpha: 0.5),
                    ),
                  ),
                  // Under a summary, the cards are the short way in: their
                  // minutes, and the button that plays them.
                  if (summary != null) ...[
                    const Gap(6),
                    Text(
                      '${l.bookIdeas(book.cards.length)} · '
                      '${l.bookMinutes(bookMinutes(book))}',
                      style: AppText.body(
                        size: 13,
                        weight: FontWeight.w600,
                        color: p.inkMuted,
                      ),
                    ),
                    const Gap(12),
                    SheetTonal(
                      key: const ValueKey('book-go'),
                      label: go,
                      onTap: () => _openAt(context, next == -1 ? 0 : next),
                    ),
                    const Gap(6),
                  ],
                  const Gap(8),
                  for (int i = 0; i < book.cards.length; i++)
                    NumberedRow(
                      key: ValueKey('book-idea-$i'),
                      n: i + 1,
                      question: book.cards[i].question,
                      read: read[i],
                      locked: !whole && i >= kBookFree,
                      onTap: () => _openAt(context, i),
                    ),
                ],
                const Gap(18),
                Text(
                  l.bookRetold(book.book.title, book.book.author),
                  style: AppText.body(
                    size: 12.5,
                    height: 1.4,
                    color: p.inkFaint,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// One person's recommendation on a book's page: their face (the initials of
/// their name while there is no photo), who, what they built, their words,
/// and where they said them, a tap away; and who took the photo.
class _IdeasDoor extends StatelessWidget {
  const _IdeasDoor({
    super.key,
    required this.title,
    required this.line,
    required this.onTap,
  });

  final String title;
  final String line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Semantics(
      button: true,
      child: Material(
        color: p.surfaceRaised,
        borderRadius: rounded(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Pad(
            padding: const EdgeInsets.fromLTRB(18, 15, 14, 15),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppText.body(
                          size: 16,
                          weight: FontWeight.w600,
                          color: p.ink,
                        ),
                      ),
                      const Gap(2),
                      Text(
                        line,
                        style: AppText.body(size: 13.5, color: p.inkMuted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: p.inkMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PickRow extends StatelessWidget {
  const _PickRow({super.key, required this.founder, required this.pick});

  final Founder founder;
  final BookPick pick;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Pad(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: p.panel(0.045),
        borderRadius: rounded(16),
        child: InkWell(
          borderRadius: rounded(16),
          onTap: () {
            Analytics.capture('book pick source', {
              'who': founder.name,
              'book': pick.book,
              'from': 'book',
            });
            openLink(pick.url);
          },
          child: Pad(
            padding: const EdgeInsets.fromLTRB(14, 14, 16, 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FounderFace(founder: founder, size: 46),
                const Gap.across(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        founder.name,
                        style: AppText.body(
                          size: 15.5,
                          weight: FontWeight.w700,
                          color: p.ink,
                        ),
                      ),
                      Text(
                        context.l10n.roleOf(founder),
                        style: AppText.body(size: 13, color: p.inkMuted),
                      ),
                      if (pick.said.isNotEmpty) ...[
                        const Gap(9),
                        Text(
                          '“${pick.said}”',
                          style: AppText.display(
                            size: 16,
                            weight: FontWeight.w500,
                            height: 1.32,
                            color: p.ink.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                      const Gap(9),
                      // The arrow held to the last word by a space that
                      // does not break, never on a line of its own.
                      Text(
                        '${context.l10n.sourceOf(pick)}\u00A0↗',
                        style: AppText.body(
                          size: 12.5,
                          weight: FontWeight.w600,
                          color: p.inkMuted,
                        ),
                      ),
                      // Who took the photo, as its licence asks.
                      if (founder.photo != null) ...[
                        const Gap(3),
                        FounderPhotoCredit(founder: founder),
                      ],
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

/// One of a book's ideas on its page: its number, its question, and
/// whether it is read, still to read, or for Astute+.
class NumberedRow extends StatelessWidget {
  const NumberedRow({
    super.key,
    required this.n,
    required this.question,
    required this.read,
    this.locked = false,
    required this.onTap,
  });

  final int n;
  final String question;
  final bool read;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return InkWell(
      onTap: onTap,
      borderRadius: rounded(14),
      child: Pad(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 26,
              child: Text(
                '$n',
                style: AppText.display(
                  size: 18,
                  weight: FontWeight.w600,
                  color: p.ink.withValues(alpha: 0.45),
                ),
              ),
            ),
            Expanded(
              child: Text(
                question,
                style: AppText.body(
                  size: 15,
                  weight: FontWeight.w600,
                  height: 1.35,
                  color: locked ? p.inkMuted : p.ink,
                ),
              ),
            ),
            const Gap.across(10),
            Icon(
              locked
                  ? Icons.lock_rounded
                  : read
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 19,
              color: read && !locked
                  ? const Color(0xFF22C55E)
                  : p.ink.withValues(alpha: 0.35),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens a book's page.
Future<void> openBookPage(
  BuildContext context,
  AppState app,
  CardBook book, {
  String from = 'books',
}) {
  Analytics.capture('book opened', {
    'book': book.id,
    'from': from,
    'weekly': freeThisWeek(app, book),
    'is_plus': app.isPlus,
    'read': book.cards.where((p) => app.seenIds.contains(p.id)).length,
  });
  return Navigator.of(context).push(
    AstuteRoute(
      builder: (_) => BookScreen(app: app, book: book),
    ),
  );
}

/// The card after a book's free ideas: how many are left, the next one's
/// question, and the way to them, through the plans and on where it was
/// left.
class BookMore extends StatelessWidget {
  const BookMore({super.key, required this.app, required this.book});

  final AppState app;
  final CardBook book;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Pill first = book.first;
    final Color ink = first.ink;
    final int left = book.cards.length - kBookFree;
    return Container(
      key: const ValueKey('book-more'),
      decoration: BoxDecoration(color: first.color, borderRadius: rounded(34)),
      padding: margins(context, const EdgeInsets.fromLTRB(28, 28, 28, 22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${book.book.title} · ${book.book.author}'.toUpperCase(),
                  style: AppText.label(
                    size: 12,
                    weight: FontWeight.w700,
                    spacing: 1.1,
                    color: ink.withValues(alpha: 0.72),
                  ),
                ),
              ),
              Icon(
                Icons.lock_rounded,
                size: 18,
                color: ink.withValues(alpha: 0.7),
              ),
            ],
          ),
          const Gap(18),
          Expanded(
            child: Text(
              book.cards[kBookFree].question,
              key: const ValueKey('book-more-next'),
              style: AppText.display(
                size: 28,
                weight: FontWeight.w600,
                height: 1.1,
                spacing: -0.6,
                color: ink,
              ),
            ),
          ),
          const Gap(18),
          Text(
            l.bookMoreTitle(left),
            style: AppText.display(
              size: 22,
              weight: FontWeight.w600,
              height: 1.1,
              spacing: -0.5,
              color: ink,
            ),
          ),
          const Gap(8),
          Text(
            l.bookMoreLine,
            style: AppText.body(
              size: 14.5,
              height: 1.4,
              color: ink.withValues(alpha: 0.82),
            ),
          ),
          const Gap(20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              key: const ValueKey('book-more-go'),
              style: FilledButton.styleFrom(
                backgroundColor: ink,
                foregroundColor: first.color,
                shape: const StadiumBorder(),
              ),
              onPressed: () => requirePlus(context, app, () {
                final NavigatorState nav = Navigator.of(context);
                nav.pop();
                openBook(nav.context, app, book, from: kBookFree);
              }, source: 'books'),
              child: Text(
                l.bookMoreGo,
                style: AppText.body(size: 16, weight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Whether the reader has read every idea of [book].
bool bookRead(AppState app, CardBook book) =>
    book.cards.every((p) => app.seenIds.contains(p.id));

/// The card after the last idea of a book read whole: the book finished,
/// how many ideas in how long, how many books the reader has finished, and
/// the next book to open.
class BookDone extends StatefulWidget {
  const BookDone({super.key, required this.app, required this.book});

  final AppState app;
  final CardBook book;

  @override
  State<BookDone> createState() => _BookDoneState();
}

class _BookDoneState extends State<BookDone> {
  late final List<CardBook> _all = booksOf(
    PillBank.live,
    today: widget.app.today,
  );

  /// The books finished, this one counted: its last idea may still be on
  /// its way to being marked read.
  int get _finished => _all
      .where((b) => b.id == widget.book.id || bookRead(widget.app, b))
      .length;

  CardBook? get _next => _all
      .where((b) => b.id != widget.book.id && !bookRead(widget.app, b))
      .firstOrNull;

  @override
  void initState() {
    super.initState();
    Analytics.capture('book finished', {
      'book': widget.book.id,
      'finished': _finished,
      'is_plus': widget.app.isPlus,
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final CardBook book = widget.book;
    final Pill first = book.first;
    final Color ink = first.ink;
    final CardBook? next = _next;
    return Container(
      key: const ValueKey('book-done'),
      decoration: BoxDecoration(color: first.color, borderRadius: rounded(34)),
      padding: margins(context, const EdgeInsets.fromLTRB(28, 28, 28, 22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${book.book.title} · ${book.book.author}'.toUpperCase(),
                  style: AppText.label(
                    size: 12,
                    weight: FontWeight.w700,
                    spacing: 1.1,
                    color: ink.withValues(alpha: 0.72),
                  ),
                ),
              ),
              Icon(
                Icons.check_circle_rounded,
                size: 20,
                color: ink.withValues(alpha: 0.8),
              ),
            ],
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.bookDoneTitle,
                  style: AppText.display(
                    size: 36,
                    weight: FontWeight.w600,
                    height: 1.05,
                    spacing: -0.8,
                    color: ink,
                  ),
                ),
                const Gap(10),
                Text(
                  l.bookDoneLine(book.cards.length, bookMinutes(book)),
                  style: AppText.body(
                    size: 16,
                    height: 1.4,
                    color: ink.withValues(alpha: 0.85),
                  ),
                ),
                const Gap(16),
                Text(
                  l.bookDoneCount(_finished),
                  key: const ValueKey('book-done-count'),
                  style: AppText.body(
                    size: 14,
                    weight: FontWeight.w800,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
          if (next != null) ...[
            Text(
              l.bookDoneNext.toUpperCase(),
              style: AppText.label(
                size: 12,
                weight: FontWeight.w700,
                spacing: 1.1,
                color: ink.withValues(alpha: 0.72),
              ),
            ),
            const Gap(6),
            Text(
              '${next.book.title} · ${next.book.author}',
              style: AppText.display(
                size: 20,
                weight: FontWeight.w600,
                height: 1.15,
                color: ink,
              ),
            ),
            const Gap(14),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                key: const ValueKey('book-done-next'),
                style: FilledButton.styleFrom(
                  backgroundColor: ink,
                  foregroundColor: first.color,
                  shape: const StadiumBorder(),
                ),
                onPressed: () {
                  final NavigatorState nav = Navigator.of(context);
                  nav.pop();
                  openBookPage(nav.context, widget.app, next);
                },
                child: Text(
                  l.bookDoneGo,
                  style: AppText.body(size: 16, weight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Opens the library: every book, covers in a grid.
/// [skill]'s books stand first, where it is opened from a skill's page.
Future<void> openLibrary(BuildContext context, AppState app, {Skill? skill}) {
  Analytics.capture('books library opened', {'is_plus': app.isPlus});
  return Navigator.of(context).push(
    AstuteRoute(
      builder: (_) => LibraryScreen(app: app, skill: skill),
    ),
  );
}

/// Every book in pills at once: the week's free ones first, then the rest in
/// their weekly turn, each with its cover, how far the reader has read, a tick
/// when read whole and a lock where Astute+ opens it.
class LibraryScreen extends StatefulWidget implements NamedScreen {
  const LibraryScreen({super.key, required this.app, this.skill});

  final AppState app;

  /// The skill whose books open the shelves, before the reader's own.
  final Skill? skill;

  /// Whether a book not paid for carries a lock on its cover (1) or not
  /// (0): its first ideas are free whoever reads, and the lock stays
  /// inside, on the ideas it does shut (owner, 21 December 2026).
  static const RemoteNumber kCoverLock = RemoteNumber(
    'books.coverLock',
    fallback: 0,
    min: 0,
    max: 1,
  );

  /// Whether the library is laid in groups (1): one row of chips, the
  /// subjects alone, and under it the books for the reader, then those
  /// that train each skill they chose, then the rest. 0: one grid, and
  /// "For you" and the skills as chips beside the subjects (owner, 21
  /// December 2026: two kinds of filter in one row had no order).
  static const RemoteNumber kGrouped = RemoteNumber(
    'books.grouped',
    fallback: 1,
    min: 0,
    max: 1,
  );

  @override
  String get screenName => 'all books';

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

/// What the library's first chip narrows the shelf to: the books of the
/// reader's own areas, "For you".
const String _kForYou = '\u0000for-you';

/// And what a chip of one of the reader's own skills narrows it to: the
/// books that train it (owner, 20 December 2026).
const String _kSkill = '\u0000skill:';

/// Whether [book] trains [skill]: a third of its cards or more do.
bool bookTrains(CardBook book, Skill skill) =>
    book.cards.where(skill.trains).length * 3 >= book.cards.length;

/// The library's groups hold whole rows of covers; the last takes the rest.
const RemoteFlag kWholeRows = RemoteFlag('books.wholeRows', fallback: true);

/// A book with a summary shows the summary's parts alone, its cards a door
/// under them; off, both lists stand one under the other.
const RemoteFlag kOneList = RemoteFlag('books.oneList', fallback: true);

/// The library as a list: what stands under its chips, one group after
/// another. The page of every book ([LibraryScreen]) and Explore's Books &
/// courses (library_block.dart) lay the same one.
class LibraryShelves {
  const LibraryShelves({
    required this.subjects,
    required this.skills,
    required this.forYou,
    required this.picked,
    required this.items,
    required this.grouped,
  });

  /// The subjects that have books, in the order their first book stands on
  /// the shelf.
  final List<String> subjects;

  /// The skills the reader picked that have a book to show.
  final List<Skill> skills;

  /// Whether there are books of the reader's own areas.
  final bool forYou;

  /// What the shelf is narrowed to, or null for every book.
  final String? picked;

  /// A group's name (a String), or a row of covers (a list of books).
  final List<Object> items;

  /// Whether the books stand in groups rather than in one grid.
  final bool grouped;

  /// The covers in a row, and the room between them and at the sides.
  static const double side = 20, gap = 12;
  static int acrossOf(double width) => width >= 600 ? 4 : 3;
  static double coverOf(double width) =>
      (width - side * 2 - gap * (acrossOf(width) - 1)) / acrossOf(width);

  /// The books of [app]'s reader on a page [width] wide: the week's free ones
  /// first, then those of the reader's own areas
  /// (lib/data/book_areas.dart), then the rest, each in the turn; laid in
  /// groups, a book stands in the first it belongs to: the ones that train
  /// [skill], the reader's own, then each skill they chose, then the rest.
  /// [picked] narrows them to one chip's. Under the week's books themselves,
  /// they come last, not first again ([weekFirst]).
  static LibraryShelves of(
    AppLocalizations l,
    AppState app, {
    required double width,
    bool weekFirst = true,
    Skill? skill,
    String? picked,
  }) {
    final int across = acrossOf(width);
    final List<CardBook> turn = booksOf(PillBank.live, today: app.today);
    final List<CardBook> weeks = weekBooks(app, turn);
    final List<CardBook> every = [
      if (weekFirst) ...weeks,
      ...favouring([
        for (final CardBook b in turn)
          if (!weeks.contains(b)) b,
        if (!weekFirst) ...weeks,
      ], app.aims),
    ];
    final bool forYou = every.any((b) => isBookFor(b, app.aims));
    final List<String> subjects = <String>{
      for (final CardBook b in every) b.first.topic,
    }.toList();
    final List<Skill> skills = [
      for (final String k in app.skills)
        if (Skill.of(k) case final Skill s)
          if (every.any((b) => bookTrains(b, s))) s,
    ];
    final bool grouped = LibraryScreen.kGrouped.value == 1;
    final String? only =
        subjects.contains(picked) ||
            (!grouped &&
                ((forYou && picked == _kForYou) ||
                    skills.any((s) => picked == '$_kSkill${s.name}')))
        ? picked
        : null;
    final Skill? trained = only != null && only.startsWith(_kSkill)
        ? Skill.of(only.substring(_kSkill.length))
        : null;
    final List<CardBook> books = [
      for (final CardBook b in every)
        if (only == null ||
            (trained != null
                ? bookTrains(b, trained)
                : only == _kForYou
                ? isBookFor(b, app.aims)
                : b.first.topic == only))
          b,
    ];
    final List<Object> items = [];
    void rowsOf(List<CardBook> of) {
      for (int i = 0; i < of.length; i += across) {
        items.add(of.skip(i).take(across).toList());
      }
    }

    if (!grouped) {
      rowsOf(books);
    } else {
      final List<CardBook> left = [...books];
      void group(String name, bool Function(CardBook) fits) {
        final List<CardBook> of = left.where(fits).toList();
        if (of.isEmpty) return;
        // Whole rows only: what would stand alone under them goes on to the
        // groups after, and to the last.
        if (kWholeRows.on(app.remoteHere)) {
          of.length = of.length ~/ across * across;
          if (of.isEmpty) return;
        }
        left.removeWhere(of.contains);
        items.add(name);
        rowsOf(of);
      }

      if (skill case final Skill s) {
        group(l.skillName(s.name), (b) => bookTrains(b, s));
      }
      if (forYou) group(l.libraryForYou, (b) => isBookFor(b, app.aims));
      for (final Skill s in skills) {
        group(l.skillName(s.name), (b) => bookTrains(b, s));
      }
      if (left.isNotEmpty) {
        if (items.isNotEmpty) items.add(l.more);
        rowsOf(left);
      }
    }
    return LibraryShelves(
      subjects: subjects,
      skills: skills,
      forYou: forYou,
      picked: only,
      items: items,
      grouped: grouped,
    );
  }
}

/// The chips over the library, as its groups ask for them.
class LibraryChips extends StatelessWidget {
  const LibraryChips({super.key, required this.shelves, required this.onPick});

  final LibraryShelves shelves;
  final ValueChanged<String?> onPick;

  @override
  Widget build(BuildContext context) => SubjectChips(
    subjects: shelves.subjects,
    skills: shelves.grouped ? const [] : shelves.skills,
    forYou: !shelves.grouped && shelves.forYou,
    picked: shelves.picked,
    onPick: onPick,
  );
}

/// One of the library's [LibraryShelves.items]: a group's name, or a row of
/// covers, on a page [width] wide.
class LibraryItem extends StatelessWidget {
  const LibraryItem({
    super.key,
    required this.app,
    required this.item,
    required this.first,
    required this.width,
  });

  final AppState app;
  final Object item;

  /// Whether it stands right under the chips.
  final bool first;
  final double width;

  @override
  Widget build(BuildContext context) {
    final Object item = this.item;
    if (item is String) {
      return Pad(
        padding: EdgeInsets.only(top: first ? 6 : 20, bottom: 12),
        child: Text(
          item,
          style: AppText.display(size: 22, color: context.p.ink),
        ),
      );
    }
    final List<CardBook> row = item as List<CardBook>;
    final int across = LibraryShelves.acrossOf(width);
    final double cover = LibraryShelves.coverOf(width);
    final List<int> read = [
      for (final CardBook b in row)
        b.cards.where((p) => app.seenIds.contains(p.id)).length,
    ];
    return Pad(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int c = 0; c < across; c++) ...[
            if (c > 0) const SizedBox(width: LibraryShelves.gap),
            if (c < row.length)
              _BookTile(
                book: row[c],
                heard: BookCover.canListen(app, row[c]),
                width: cover,
                line: true,
                dashes: read.any((n) => n > 0),
                boxes: _BookTile.boxesOf(
                  context,
                  row,
                  cover,
                  marked: (b) => freeThisWeek(app, b),
                ),
                read: read[c],
                weekly: freeThisWeek(app, row[c]),
                locked: !bookWhole(app, row[c]),
                onTap: () => openBookPage(context, app, row[c]),
              )
            else
              SizedBox(width: cover),
          ],
        ],
      ),
    );
  }
}

class _LibraryScreenState extends State<LibraryScreen> {
  /// The subject the shelf is narrowed to ([_kForYou] for the reader's
  /// own), or none for every book.
  String? _subject;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final AppState app = widget.app;
    return Scaffold(
      backgroundColor: p.surface,
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => LayoutBuilder(
          builder: (context, box) {
            final LibraryShelves shelves = LibraryShelves.of(
              context.l10n,
              app,
              width: box.maxWidth,
              skill: widget.skill,
              picked: _subject,
            );
            return BackHeaderPage(
              header: Row(
                children: [
                  BackCircle(onPressed: () => Navigator.of(context).pop()),
                  const Gap.across(12),
                  Expanded(
                    child: Center(
                      child: Text(
                        context.l10n.booksLibraryTitle,
                        style: AppText.body(
                          size: 17,
                          weight: FontWeight.w700,
                          color: p.ink,
                        ),
                      ),
                    ),
                  ),
                  const Gap.across(56),
                ],
              ),
              builder: (context, top) => ListView.builder(
                key: const ValueKey('books-library'),
                padding: margins(
                  context,
                  EdgeInsets.fromLTRB(
                    LibraryShelves.side,
                    top + 8,
                    LibraryShelves.side,
                    MediaQuery.paddingOf(context).bottom + 24,
                  ),
                ),
                itemCount: shelves.items.length + 1,
                itemBuilder: (context, at) => at == 0
                    ? LibraryChips(
                        shelves: shelves,
                        onPick: (s) => setState(() => _subject = s),
                      )
                    : LibraryItem(
                        app: app,
                        item: shelves.items[at - 1],
                        first: at == 1,
                        width: box.maxWidth,
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The library's subjects, side by side over the shelf: every book, or one
/// subject's. No line round any of them: the one picked filled in ink, the
/// rest a quiet tone.
class SubjectChips extends StatefulWidget {
  const SubjectChips({
    super.key,
    required this.subjects,
    required this.picked,
    required this.onPick,
    this.forYou = false,
    this.skills = const [],
  });

  final List<String> subjects;

  /// The reader's own skills that have books, before the subjects.
  final List<Skill> skills;

  /// Whether "For you" leads them: the books of the reader's own areas.
  final bool forYou;
  final String? picked;
  final ValueChanged<String?> onPick;

  @override
  State<SubjectChips> createState() => _SubjectChipsState();
}

class _SubjectChipsState extends State<SubjectChips> {
  final ScrollController _row = ScrollController();
  final Map<String, GlobalKey> _chips = {};

  @override
  void initState() {
    super.initState();
    if (widget.picked != null) _show();
  }

  @override
  void didUpdateWidget(SubjectChips old) {
    super.didUpdateWidget(old);
    if (old.picked != widget.picked) _show();
  }

  @override
  void dispose() {
    _row.dispose();
    super.dispose();
  }

  /// Brings the chip picked into the middle of the row: one picked from
  /// further down the page would light past the edge, where nobody sees it.
  void _show() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final String picked = widget.picked ?? 'all';
    final RenderObject? chip = _chips[picked == _kForYou ? 'for-you' : picked]
        ?.currentContext
        ?.findRenderObject();
    if (!mounted || chip == null || !_row.hasClients) return;
    _row.position.ensureVisible(
      chip,
      alignment: 0.5,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    Color? colourOf(String name) {
      for (final t in kTopics.values) {
        if (t.name == name) return t.color;
      }
      return null;
    }

    Widget chip(
      String key,
      String label,
      bool on,
      VoidCallback tap, {
      Skill? skill,
    }) => Pad(
      key: _chips[skill == null ? key : '$_kSkill${skill.name}'] ??=
          GlobalKey(),
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Semantics(
        button: true,
        selected: on,
        child: GestureDetector(
          key: ValueKey('library-subject-$key'),
          onTap: tap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: margins(
              context,
              const EdgeInsets.symmetric(horizontal: 16),
            ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? p.ink : p.ink.withValues(alpha: 0.07),
              borderRadius: rounded(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // The subject's own mark in its colour beside its name, as
                // Explore's row has it (the owner, 16 December); legible on
                // the chip whether it is lit or not.
                if (skill != null) ...[
                  SizedBox.square(
                    dimension: 15,
                    child: CustomPaint(
                      painter: SkillGlyph(
                        skill,
                        legibleOn(skill.mark(p.isDark), on ? p.ink : p.surface),
                        weight: 1.75,
                      ),
                    ),
                  ),
                  const Gap.across(8),
                ] else if (colourOf(key) case final Color colour) ...[
                  SubjectIcon(
                    subject: key,
                    size: 15,
                    ink: legibleOn(colour, on ? p.ink : p.surface),
                  ),
                  const Gap.across(8),
                ],
                Text(
                  label,
                  style: AppText.body(
                    size: 14,
                    weight: FontWeight.w600,
                    color: on ? p.surface : p.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Pad(
      padding: const EdgeInsets.only(bottom: 18),
      child: SizedBox(
        height: 36,
        // Runs to the screen's edges, past the shelf's margins.
        child: OverflowBox(
          maxWidth: MediaQuery.sizeOf(context).width,
          child: SingleChildScrollView(
            key: const ValueKey('library-subjects'),
            controller: _row,
            scrollDirection: Axis.horizontal,
            padding: margins(
              context,
              const EdgeInsets.symmetric(horizontal: 20),
            ),
            child: Row(
              children: [
                chip(
                  'all',
                  l.all,
                  widget.picked == null,
                  () => widget.onPick(null),
                ),
                if (widget.forYou)
                  chip(
                    'for-you',
                    l.libraryForYou,
                    widget.picked == _kForYou,
                    () => widget.onPick(_kForYou),
                  ),
                for (final Skill s in widget.skills)
                  chip(
                    'skill-${s.name}',
                    l.skillName(s.name),
                    widget.picked == '$_kSkill${s.name}',
                    () => widget.onPick('$_kSkill${s.name}'),
                    skill: s,
                  ),
                for (final String s in widget.subjects)
                  chip(
                    s,
                    l.subjectOf(s),
                    widget.picked == s,
                    () => widget.onPick(s),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
