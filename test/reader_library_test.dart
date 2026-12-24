import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/books.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/core/books_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/reader_library_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';

import 'explore/core_harness.dart';

Widget _frame(Widget home) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAstutoTheme(Brightness.dark),
  home: home,
);

Future<void> _size(WidgetTester tester) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('the shelves sort books into list, started and finished', (
    tester,
  ) async {
    final AppState app = await readyApp();
    final List<CardBook> all = booksOf(PillBank.live, today: app.today);
    final CardBook a = all[0], b = all[1], c = all[2];
    app.seenIds = {a.cards.first.id, for (final p in b.cards) p.id};
    await app.toggleBookList(c.id);
    expect(booksOnShelf(app, BookShelf.myList).map((x) => x.id), [c.id]);
    expect(booksOnShelf(app, BookShelf.started).map((x) => x.id), [a.id]);
    expect(booksOnShelf(app, BookShelf.finished).map((x) => x.id), [b.id]);
    await app.toggleBookList(c.id);
    expect(booksOnShelf(app, BookShelf.myList), isEmpty);
  });

  testWidgets('one list, a book under another, and the shelves as filters '
      'over it', (tester) async {
    await _size(tester);
    final AppState app = await readyApp({
      'knowit.savedIds': ['x', 'y'],
    });
    final List<CardBook> all = booksOf(PillBank.live, today: app.today);
    final CardBook reading = all[0], done = all[1], a = all[2], b = all[3];
    app.seenIds = {reading.cards.first.id, for (final p in done.cards) p.id};
    await app.toggleBookList(a.id);
    await app.toggleBookList(b.id);
    await tester.pumpWidget(_frame(ReaderLibraryScreen(app: app)));
    await tester.pumpAndSettle();
    Finder row(CardBook x) => find.byKey(ValueKey('library-book-${x.id}'));
    // Every book: the one being read on top, once, the rest under it.
    expect(find.byKey(const ValueKey('library-reading')), findsOneWidget);
    expect(row(reading), findsNothing);
    expect(row(done), findsOneWidget);
    expect(
      tester.getTopLeft(row(a)).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(row(b)).dy),
    );
    expect(tester.getTopLeft(row(a)).dx, tester.getTopLeft(row(b)).dx);
    // Books only: saved and liked cards live on Profile.
    expect(find.byKey(const ValueKey('library-saved-cards')), findsNothing);

    Future<void> pick(String shelf) async {
      final Finder chip = find.byKey(ValueKey('library-$shelf'));
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }

    await pick('finished');
    expect(row(done), findsOneWidget);
    expect(row(a), findsNothing);
    expect(find.byKey(const ValueKey('library-reading')), findsNothing);
    await pick('myList');
    expect(row(a), findsOneWidget);
    expect(row(done), findsNothing);
    await pick('started');
    expect(row(reading), findsOneWidget);
    expect(row(a), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an empty shelf says so in a line and leads to the books', (
    tester,
  ) async {
    await _size(tester);
    final AppState app = await readyApp();
    await tester.pumpWidget(
      _frame(ReaderLibraryScreen(app: app, shelf: BookShelf.finished)),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Books you read to the end show up here.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('library-browse')));
    await tester.pumpAndSettle();
    expect(find.byType(LibraryScreen), findsOneWidget);
  });

  testWidgets('the ribbon on a book page puts it on the list and off', (
    tester,
  ) async {
    await _size(tester);
    final AppState app = await readyApp();
    final CardBook book = booksOf(PillBank.live, today: app.today).first;
    await tester.pumpWidget(
      _frame(BookScreen(app: app, book: book, weekly: book.id)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('book-list-toggle')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(app.onBookList(book.id), isTrue);
    expect(find.text('Saved to your list'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('book-list-toggle')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(app.onBookList(book.id), isFalse);
    await tester.pump(const Duration(seconds: 3));
  });
}
