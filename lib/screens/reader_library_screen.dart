import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../data/books.dart';
import '../data/pill_bank.dart';
import '../explore/blocks/core/books_block.dart'
    show BookCover, BookProgress, bookRead, openBook, openBookPage, openLibrary;
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/quick_return.dart' show BackHeaderPage;
import '../widgets/sheet_actions.dart' show SheetTonal;
import '../widgets/ui.dart' show BackCircle;
import '../widgets/remote_message.dart';

/// The reader's own shelves of books: the list kept to read later, the
/// books begun and the books read whole.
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
      return [for (final id in app.bookListIds) ?byId[id]];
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
/// saved and liked cards live on Profile. On top the book being read, its
/// cover large; then each shelf as a row of covers.
class ReaderLibraryScreen extends StatelessWidget {
  const ReaderLibraryScreen({super.key, required this.app, this.onBackToToday});

  final AppState app;
  final VoidCallback? onBackToToday;

  void _openBooks(BuildContext context, BookShelf shelf) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BookShelfScreen(app: app, shelf: shelf),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final String? weekly = bookOfTheWeek(PillBank.live, app.today);
        final List<CardBook> started = booksOnShelf(app, BookShelf.started);
        void open(CardBook b, String from) => openBookPage(
          context,
          app,
          b,
          weekly: weekly,
          from: 'library $from',
        );
        Widget shelf(BookShelf s, String label, String empty) => _ShelfRow(
          app: app,
          shelf: s,
          label: label,
          empty: empty,
          books: booksOnShelf(app, s),
          onSeeAll: () => _openBooks(context, s),
          onBook: (b) => open(b, s.name),
          onBrowse: () => openLibrary(context, app, weekly: weekly),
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
            if (started.isNotEmpty)
              _Reading(
                app: app,
                book: started.first,
                weekly: weekly,
                onOpen: () => open(started.first, 'reading'),
              ),
            shelf(BookShelf.myList, l.libraryMyList, l.libraryEmptyMyList),
            shelf(BookShelf.started, l.libraryStarted, l.libraryEmptyStarted),
            shelf(
              BookShelf.finished,
              l.libraryFinished,
              l.libraryEmptyFinished,
            ),
          ],
        );
      },
    );
  }
}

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

/// One shelf on the library: its name and count, See all, and its covers
/// in a row; or, empty, one line and the way to the books.
class _ShelfRow extends StatelessWidget {
  const _ShelfRow({
    required this.app,
    required this.shelf,
    required this.label,
    required this.empty,
    required this.books,
    required this.onSeeAll,
    required this.onBook,
    required this.onBrowse,
  });

  final AppState app;
  final BookShelf shelf;
  final String label;
  final String empty;
  final List<CardBook> books;
  final VoidCallback onSeeAll;
  final ValueChanged<CardBook> onBook;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    const double cover = 104;
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            key: ValueKey('library-${shelf.name}'),
            behavior: HitTestBehavior.opaque,
            onTap: onSeeAll,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: label,
                        children: [
                          TextSpan(
                            text: '  ${books.length}',
                            style: AppText.body(
                              size: 15,
                              weight: FontWeight.w600,
                              color: p.inkFaint,
                            ),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(
                        size: 22,
                        weight: FontWeight.w600,
                        spacing: -0.4,
                        color: p.ink,
                      ),
                    ),
                  ),

                  if (books.isNotEmpty)
                    Text(
                      l.booksSeeAll,
                      style: AppText.body(
                        size: 14,
                        weight: FontWeight.w600,
                        color: p.inkMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (books.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                decoration: BoxDecoration(
                  color: p.ink.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      empty,
                      style: AppText.body(
                        size: 15,
                        height: 1.35,
                        color: p.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    IntrinsicWidth(
                      child: SheetTonal(
                        key: ValueKey('library-browse-${shelf.name}'),
                        label: l.libraryBrowseBooks,
                        onTap: onBrowse,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SizedBox(
              height: cover * 1.5 + 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                clipBehavior: Clip.none,
                itemCount: books.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (context, i) => _ShelfBook(
                  app: app,
                  book: books[i],
                  width: cover,
                  onTap: () => onBook(books[i]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One of the reader's book shelves, as a grid of covers; or, empty, one
/// line and the way to the books.
class BookShelfScreen extends StatelessWidget {
  const BookShelfScreen({super.key, required this.app, required this.shelf});

  final AppState app;
  final BookShelf shelf;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final String title = switch (shelf) {
      BookShelf.myList => l.libraryMyList,
      BookShelf.started => l.libraryStarted,
      BookShelf.finished => l.libraryFinished,
    };
    final String empty = switch (shelf) {
      BookShelf.myList => l.libraryEmptyMyList,
      BookShelf.started => l.libraryEmptyStarted,
      BookShelf.finished => l.libraryEmptyFinished,
    };
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final List<CardBook> books = booksOnShelf(app, shelf);
        if (books.isEmpty) {
          return _Page(
            title: title,
            children: [
              SizedBox(height: MediaQuery.sizeOf(context).height * 0.22),
              Text(
                empty,
                key: const ValueKey('library-empty'),
                textAlign: TextAlign.center,
                style: AppText.body(size: 16, height: 1.4, color: p.inkMuted),
              ),
              const SizedBox(height: 22),
              Center(
                child: SheetTonal(
                  key: const ValueKey('library-browse'),
                  label: l.libraryBrowseBooks,
                  onTap: () => openLibrary(
                    context,
                    app,
                    weekly: bookOfTheWeek(PillBank.live, app.today),
                  ),
                ),
              ),
            ],
          );
        }
        return LayoutBuilder(
          builder: (context, box) {
            const double gap = 14;
            final int across = box.maxWidth >= 600 ? 4 : 3;
            final double width =
                (box.maxWidth - 40 - gap * (across - 1)) / across;
            return _Page(
              title: title,
              children: [
                Wrap(
                  key: const ValueKey('library-grid'),
                  spacing: gap,
                  runSpacing: 22,
                  children: [
                    for (final CardBook b in books)
                      _ShelfBook(
                        app: app,
                        book: b,
                        width: width,
                        onTap: () => openBookPage(
                          context,
                          app,
                          b,
                          weekly: bookOfTheWeek(PillBank.live, app.today),
                          from: 'library ${shelf.name}',
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _ShelfBook extends StatelessWidget {
  const _ShelfBook({
    required this.app,
    required this.book,
    required this.width,
    required this.onTap,
  });

  final AppState app;
  final CardBook book;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final int read = book.cards.where((c) => app.seenIds.contains(c.id)).length;
    return Semantics(
      button: true,
      label: '${book.book.title}, ${book.book.author}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCover(
                book: book,
                width: width,
                listenMark: BookCover.canListen(app, book),
              ),
              const SizedBox(height: 8),
              if (read > 0) ...[
                BookProgress(of: book.cards.length, read: read),
                const SizedBox(height: 7),
              ],
              Text(
                book.book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  size: 13.5,
                  weight: FontWeight.w700,
                  height: 1.2,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                book.book.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(size: 12, color: p.inkMuted),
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
