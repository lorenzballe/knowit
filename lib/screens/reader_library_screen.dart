import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../data/books.dart';
import '../data/pill_bank.dart';
import '../explore/blocks/core/books_block.dart'
    show BookCover, BookProgress, bookRead, openBookPage, openLibrary;
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/profile_menu.dart';
import '../widgets/quick_return.dart' show BackHeaderPage;
import '../widgets/sheet_actions.dart' show SheetTonal;
import '../widgets/ui.dart' show BackCircle;
import 'saved_screen.dart';
import '../widgets/remote_message.dart';

/// The reader's own shelves of books: the list kept to read later, the
/// books begun and the books read whole.
enum BookShelf { myList, started, finished }

/// The books on [shelf], in the order the reader would want them: the list
/// newest first, the others in the library's own order.
List<CardBook> booksOnShelf(AppState app, BookShelf shelf) {
  final List<CardBook> every = booksOf(PillBank.live, today: app.today);
  int read(CardBook b) => b.cards.where((p) => app.seenIds.contains(p.id)).length;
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
  const _Page({required this.title, required this.children});

  final String title;
  final List<Widget> children;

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
            20,
            top + 8,
            20,
            MediaQuery.paddingOf(context).bottom + 28,
          ),
          children: children,
        ),
      ),
    );
  }
}

/// The reader's library: their books and their cards, each shelf a row
/// with how many it holds.
class ReaderLibraryScreen extends StatelessWidget {
  const ReaderLibraryScreen({super.key, required this.app, this.onBackToToday});

  final AppState app;
  final VoidCallback? onBackToToday;

  void _openCards(BuildContext context, Shelf shelf) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (routeContext) => Scaffold(
          backgroundColor: context.p.surface,
          body: SafeArea(
            child: SavedScreen(
              app: app,
              shelf: shelf,
              onBack: () => Navigator.of(routeContext).pop(),
              onBackToToday:
                  onBackToToday ??
                  () => Navigator.of(
                    routeContext,
                  ).popUntil((route) => route.isFirst),
            ),
          ),
        ),
      ),
    );
  }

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
        String n(int v) => '$v';
        Widget books(BookShelf s, String mark, String label) => ProfileRow(
          key: ValueKey('library-${s.name}'),
          mark: mark,
          label: label,
          value: n(booksOnShelf(app, s).length),
          onTap: () => _openBooks(context, s),
        );
        return _Page(
          title: l.libraryTitle,
          children: [
            // A message from the server, when one is due here.
            RemoteMessageSlot(
              app: app,
              place: 'library',
              padding: const EdgeInsets.only(top: 8, bottom: 14),
            ),
            ProfileHeader(l.libraryBooks, top: 8, bottom: 12),
            ProfileBox(
              children: [
                books(BookShelf.myList, ProfileMarks.bookmark, l.libraryMyList),
                books(BookShelf.started, ProfileMarks.started, l.libraryStarted),
                books(
                  BookShelf.finished,
                  ProfileMarks.finished,
                  l.libraryFinished,
                ),
              ],
            ),
            ProfileHeader(l.yourCards, top: 30, bottom: 12),
            ProfileBox(
              children: [
                ProfileRow(
                  key: const ValueKey('library-saved-cards'),
                  mark: ProfileMarks.bookmark,
                  label: l.saved,
                  value: n(app.savedIds.length),
                  onTap: () => _openCards(context, Shelf.saved),
                ),
                ProfileRow(
                  key: const ValueKey('library-liked-cards'),
                  mark: ProfileMarks.heart,
                  label: l.liked,
                  value: n(app.likedIds.length),
                  onTap: () => _openCards(context, Shelf.liked),
                ),
              ],
            ),
          ],
        );
      },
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
    final int read = book.cards
        .where((c) => app.seenIds.contains(c.id))
        .length;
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
              BookCover(book: book, width: width),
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
