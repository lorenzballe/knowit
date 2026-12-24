import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../data/books.dart';
import '../data/pill_bank.dart';
import '../explore/blocks/core/books_block.dart'
    show
        BookCover,
        BookProgress,
        bookLength,
        bookRead,
        openBook,
        openBookPage,
        openLibrary;
import '../l10n/l10n.dart';
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/fanned.dart';
import '../widgets/quick_return.dart' show BackHeaderPage;
import '../widgets/ui.dart' show BackCircle, PrimaryButton;
import '../widgets/remote_message.dart';

/// The reader's own shelves of books: the ones saved to read, the ones
/// begun and the ones read whole. A book stands on one only, and moves on
/// by itself as it is read (owner, 23 December 2026).
enum BookShelf { myList, started, finished }

/// The books on [shelf], in the order the reader would want them: the list
/// newest first, the others in the library's own order.
List<CardBook> booksOnShelf(AppState app, BookShelf shelf) {
  final List<CardBook> every = booksOf(PillBank.live, today: app.today);
  int read(CardBook b) =>
      b.cards.where((p) => app.seenIds.contains(p.id)).length;
  switch (shelf) {
    case BookShelf.myList:
      final Map<String, CardBook> byId = {for (final b in every) b.id: b};
      return [
        for (final id in app.bookListIds)
          if (byId[id] case final CardBook b)
            if (read(b) == 0) b,
      ];
    case BookShelf.started:
      return [
        for (final b in every)
          if (read(b) > 0 && !bookRead(app, b)) b,
      ];
    case BookShelf.finished:
      return [
        for (final b in every)
          if (bookRead(app, b)) b,
      ];
  }
}

/// Every book of the reader's, the one being read first: what Profile's
/// row shows of the library.
List<CardBook> libraryBooks(AppState app) => [
  for (final BookShelf s in const [
    BookShelf.started,
    BookShelf.myList,
    BookShelf.finished,
  ])
    ...booksOnShelf(app, s),
];

Future<void> openReaderLibrary(
  BuildContext context,
  AppState app, {
  String from = 'profile',
  VoidCallback? onBackToToday,
}) {
  Analytics.capture('reader library opened', {'from': from});
  return Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) =>
          ReaderLibraryScreen(app: app, onBackToToday: onBackToToday),
    ),
  );
}

/// A page with the back button and a centred title over a list.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    required this.children,
    this.padded = true,
  });

  final String title;
  final List<Widget> children;
  final bool padded;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Scaffold(
      backgroundColor: p.surface,
      body: BackHeaderPage(
        header: Row(
          children: [
            BackCircle(onPressed: () => Navigator.of(context).pop()),
            const SizedBox(width: 12),
            Expanded(
              child: Center(
                child: Text(
                  title,
                  style: AppText.body(
                    size: 17,
                    weight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 56),
          ],
        ),
        builder: (context, top) => ListView(
          padding: EdgeInsets.fromLTRB(
            padded ? 20 : 0,
            top + 8,
            padded ? 20 : 0,
            MediaQuery.paddingOf(context).bottom + 28,
          ),
          children: children,
        ),
      ),
    );
  }
}

/// The reader's library: their books only (the owner, 18 December 2026);
/// saved and liked cards live on Profile. The shelves are filters over one
/// list, a book under another (owner, 24 December 2026); on All, the book
/// being read stands on top, its cover large.
class ReaderLibraryScreen extends StatefulWidget {
  const ReaderLibraryScreen({
    super.key,
    required this.app,
    this.onBackToToday,
    this.shelf,
  });

  final AppState app;
  final VoidCallback? onBackToToday;

  /// The shelf it opens on; null, every book.
  final BookShelf? shelf;

  /// How wide a book's cover stands on the list, in points.
  static const RemoteNumber kCover = RemoteNumber(
    'library.cover',
    fallback: 80,
    min: 56,
    max: 120,
  );

  @override
  State<ReaderLibraryScreen> createState() => _ReaderLibraryScreenState();
}

class _ReaderLibraryScreenState extends State<ReaderLibraryScreen> {
  late BookShelf? _shelf = widget.shelf;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final AppState app = widget.app;
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final List<CardBook> every = libraryBooks(app);
        if (every.isEmpty && _shelf == null) {
          return _Page(
            title: l.libraryTitle,
            children: _nothing(context, app, l.libraryEmptyMyList),
          );
        }
        final String? weekly = bookOfTheWeek(PillBank.live, app.today);
        final List<CardBook> started = booksOnShelf(app, BookShelf.started);
        final CardBook? reading = _shelf == null && started.isNotEmpty
            ? started.first
            : null;
        final List<CardBook> books = [
          for (final CardBook b in switch (_shelf) {
            null => every,
            final BookShelf s => booksOnShelf(app, s),
          })
            if (b.id != reading?.id) b,
        ];
        void open(CardBook b, String from) => openBookPage(
          context,
          app,
          b,
          weekly: weekly,
          from: 'library $from',
        );
        return _Page(
          title: l.libraryTitle,
          padded: false,
          children: [
            RemoteMessageSlot(
              app: app,
              place: 'library',
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            ),
            _Filters(
              picked: _shelf,
              onPick: (s) {
                HapticFeedback.selectionClick();
                setState(() => _shelf = s);
              },
            ),
            if (reading != null)
              _Reading(
                app: app,
                book: reading,
                weekly: weekly,
                onOpen: () => open(reading, 'reading'),
              ),
            if (books.isEmpty && reading == null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _nothing(context, app, switch (_shelf) {
                    BookShelf.started => l.libraryEmptyStarted,
                    BookShelf.finished => l.libraryEmptyFinished,
                    _ => l.libraryEmptyMyList,
                  }),
                ),
              ),
            for (final CardBook b in books)
              _BookRow(
                key: ValueKey('library-book-${b.id}'),
                app: app,
                book: b,
                onTap: () => open(b, _shelf?.name ?? 'all'),
              ),
          ],
        );
      },
    );
  }
}

/// The shelves as filters over the list: every book, the ones begun, the
/// ones saved, the ones read. No line round any: the one picked filled in
/// ink, the rest a quiet tone, as the filters of every other page.
class _Filters extends StatelessWidget {
  const _Filters({required this.picked, required this.onPick});

  final BookShelf? picked;
  final ValueChanged<BookShelf?> onPick;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 4, 12, 14),
      child: Row(
        children: [
          for (final (BookShelf? s, String label) in [
            (null, l.all),
            (BookShelf.started, l.libraryStarted),
            (BookShelf.myList, l.libraryMyList),
            (BookShelf.finished, l.libraryFinished),
          ])
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Semantics(
                button: true,
                selected: picked == s,
                child: GestureDetector(
                  key: ValueKey('library-${s?.name ?? 'all'}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onPick(s),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: picked == s
                          ? p.ink
                          : p.ink.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      label,
                      style: AppText.body(
                        size: 14,
                        weight: FontWeight.w600,
                        height: 1.3,
                        color: picked == s ? p.surface : p.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A book on the list: its cover, its title and author, and where the
/// reader is with it: how long it takes, how far along, or read.
class _BookRow extends StatelessWidget {
  const _BookRow({
    super.key,
    required this.app,
    required this.book,
    required this.onTap,
  });

  final AppState app;
  final CardBook book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final int of = book.cards.length;
    final int read = book.cards.where((c) => app.seenIds.contains(c.id)).length;
    final bool done = bookRead(app, book);
    final String state = done
        ? l.libraryFinished
        : read > 0
        ? l.pathReadOf(read, of)
        : bookLength(l, book);
    final IconData? mark = done
        ? Icons.check_circle_rounded
        : BookCover.canListen(app, book)
        ? Icons.headphones_rounded
        : null;
    return Semantics(
      button: true,
      label: '${book.book.title}, ${book.book.author}, $state',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
          child: Row(
            children: [
              BookCover(
                book: book,
                width: ReaderLibraryScreen.kCover.value.toDouble(),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(
                        size: 19,
                        weight: FontWeight.w600,
                        height: 1.15,
                        spacing: -0.3,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(size: 14, color: p.inkMuted),
                    ),
                    const SizedBox(height: 12),
                    if (read > 0 && !done) ...[
                      BookProgress(of: of, read: read),
                      const SizedBox(height: 8),
                    ],
                    Row(
                      children: [
                        if (mark != null) ...[
                          Icon(mark, size: 15, color: p.inkMuted),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            state,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              size: 13,
                              weight: FontWeight.w600,
                              color: p.inkMuted,
                            ),
                          ),
                        ),
                      ],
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

/// Nothing here yet: one line, and the way to the books.
List<Widget> _nothing(BuildContext context, AppState app, String line) => [
  SizedBox(height: MediaQuery.sizeOf(context).height * 0.12),
  Center(
    child: Fanned(
      cards: [
        for (final CardBook b in booksOf(
          PillBank.live,
          today: app.today,
        ).take(3).toList().reversed)
          BookCover(book: b, width: 104),
      ],
    ),
  ),
  const SizedBox(height: 18),
  Text(
    line,
    key: const ValueKey('library-empty'),
    textAlign: TextAlign.center,
    style: AppText.body(size: 16, height: 1.4, color: context.p.inkMuted),
  ),
  const SizedBox(height: 22),
  Center(
    child: PrimaryButton(
      key: const ValueKey('library-browse'),
      label: context.l10n.libraryBrowseBooks,
      onPressed: () => openLibrary(
        context,
        app,
        weekly: bookOfTheWeek(PillBank.live, app.today),
      ),
    ),
  ),
];

/// The book being read: its cover large, how far along, and Continue.
class _Reading extends StatelessWidget {
  const _Reading({
    required this.app,
    required this.book,
    required this.weekly,
    required this.onOpen,
  });

  final AppState app;
  final CardBook book;
  final String? weekly;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final int read = book.cards.where((c) => app.seenIds.contains(c.id)).length;
    final int next = book.cards.indexWhere((c) => !app.seenIds.contains(c.id));
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: GestureDetector(
        key: const ValueKey('library-reading'),
        behavior: HitTestBehavior.opaque,
        onTap: onOpen,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: p.ink.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCover(
                book: book,
                width: 112,
                listenMark: BookCover.canListen(app, book),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 168),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.summaryContinue,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 12,
                          weight: FontWeight.w700,
                          spacing: 0.2,
                          color: p.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        book.book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.display(
                          size: 21,
                          weight: FontWeight.w600,
                          height: 1.12,
                          spacing: -0.4,
                          color: p.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        book.book.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(size: 14, color: p.inkMuted),
                      ),
                      const SizedBox(height: 14),
                      BookProgress(of: book.cards.length, read: read),
                      const SizedBox(height: 6),
                      Text(
                        l.pathReadOf(read, book.cards.length),
                        style: AppText.body(size: 12, color: p.inkMuted),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        key: const ValueKey('library-continue'),
                        onTap: () => openBook(
                          context,
                          app,
                          book,
                          weekly: weekly,
                          from: next < 0 ? 0 : next,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: p.ink,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            l.bookContinue,
                            style: AppText.body(
                              size: 14,
                              weight: FontWeight.w700,
                              color: p.surface,
                            ),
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

/// The ribbon on a book's page that keeps it on the reader's list.
class BookListButton extends StatelessWidget {
  const BookListButton({super.key, required this.app, required this.book});

  final AppState app;
  final CardBook book;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final bool on = app.onBookList(book.id);
    return Semantics(
      button: true,
      selected: on,
      label: on ? l.bookRemoveFromList : l.bookAddToList,
      excludeSemantics: true,
      child: GestureDetector(
        key: const ValueKey('book-list-toggle'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          final messenger = ScaffoldMessenger.of(context);
          app.toggleBookList(book.id);
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(
              persist: false,
              duration: const Duration(seconds: 2),
              content: Text(on ? l.bookRemovedFromList : l.bookAddedToList),
            ),
          );
        },
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: p.ink.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
              child: Icon(
                on ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                size: 19,
                color: p.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
