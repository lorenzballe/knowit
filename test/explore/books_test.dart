// Books in pills (explore/blocks/core/books_block.dart): a book's big ideas,
// a card each, in the book's order; three books a week whole for everybody,
// side by side at the head of the section, the rest two ideas free and then
// the way to Astute+.
//
//   flutter test test/explore/books_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/topics.dart' show topicKeyForName;
import 'package:astuto/explore/blocks/core/book_wall.dart';
import 'package:astuto/explore/blocks/core/books_block.dart';
import 'package:astuto/explore/blocks/core/week_books.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/paths/path_steps.dart' show PathBars;
import 'package:astuto/paths/paths.dart' show subjectPath;
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';

import 'core_harness.dart';

Future<AppState> _app({bool plus = false, List<String> seen = const []}) async {
  SharedPreferences.setMockInitialValues({
    'knowit.onboarded': true,
    'knowit.plus': plus,
    'knowit.seenIds': seen,
  });
  final app = AppState();
  await app.init();
  return app;
}

/// The minutes a book's page says.
int _minutes(CardBook b) => PillBank.summaryOf(b.id)?.minutes ?? bookMinutes(b);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  final DateTime monday = DateTime(2026, 11, 16);

  test('the bank holds whole books, their ideas in the book\'s order', () {
    final List<CardBook> books = booksOf(PillBank.live, today: monday);
    expect(books.length, greaterThanOrEqualTo(8));
    for (final CardBook b in books) {
      expect(b.cards.length, inInclusiveRange(4, 8));
      expect(
        [for (final p in b.cards) p.book!.part],
        [for (var i = 1; i <= b.cards.length; i++) i],
      );
      expect(b.cards.every((p) => p.book!.title == b.book.title), isTrue);
      // Every idea says where it comes from, and goes deeper.
      expect(b.cards.every((p) => p.source.contains(b.book.author)), isTrue);
      expect(b.cards.every((p) => p.why.isNotEmpty), isTrue);
    }
  });

  test('a book a week, the same for everyone, turning each week', () {
    final String? now = bookOfTheWeek(PillBank.live, monday);
    final String? next = bookOfTheWeek(
      PillBank.live,
      monday.add(const Duration(days: 7)),
    );
    expect(now, isNotNull);
    expect(next, isNot(now));
    expect(booksOf(PillBank.live, today: monday).first.id, now);
  });

  test('three books a week are whole for everyone, the same from Monday to '
      'Sunday, and none is back within a third of the turn', () {
    final int books = booksOf(PillBank.live, today: monday).length;
    final Map<String, int> last = {};
    for (int week = 0; week < books; week++) {
      final DateTime on = DateTime(2026, 12, 28 + 7 * week);
      final List<String> free = freeBooksOf(PillBank.live, on);
      expect(free.toSet(), hasLength(3), reason: '$on');
      expect(free.first, bookOfTheWeek(PillBank.live, on));
      final DateTime sunday = DateTime(on.year, on.month, on.day + 6, 23, 59);
      expect(freeBooksOf(PillBank.live, sunday), free, reason: '$on');
      for (final String b in free) {
        if (last[b] case final int before) {
          expect(week - before, greaterThanOrEqualTo(books ~/ 3), reason: b);
        }
        last[b] = week;
      }
    }
    // Every book has had its turn.
    expect(last, hasLength(books));
  });

  test('how many is the server\'s to say, and more only add to the same', () {
    final DateTime on = DateTime(2026, 12, 30);
    final List<String> three = freeBooksOf(PillBank.live, on);
    // The ones the server lets be heard whole that week too
    // (functions/src/books.test.ts).
    expect(three, [
      'this-is-your-brain-on-music',
      'hit-makers',
      'the-black-swan',
    ]);
    serverSays(numbers: {'books.free': 6});
    final List<String> six = freeBooksOf(PillBank.live, on);
    expect(six.toSet(), hasLength(6));
    expect(six.take(3), three);
    serverSays(numbers: {'books.free': 1});
    expect(freeBooksOf(PillBank.live, on), [three.first]);
  });

  test('a subject in view keeps only its books', () {
    final CardBook any = booksOf(PillBank.live, today: monday).first;
    final List<CardBook> only = booksOf(
      PillBank.live,
      today: monday,
      subject: any.first.topic,
    );
    expect(only, isNotEmpty);
    expect(only.every((b) => b.first.topic == any.first.topic), isTrue);
  });

  testWidgets('on the free plan a book stops after two ideas, on the card '
      'that offers the rest', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final AppState app = await _app();
    final List<CardBook> books = booksOf(PillBank.live, today: app.today);
    final CardBook other = books.firstWhere((b) => !freeThisWeek(app, b));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: Scaffold(
          body: SizedBox(
            height: 700,
            child: BookMore(app: app, book: other),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('book-more')), findsOneWidget);
    expect(find.text(other.cards[kBookFree].question), findsOneWidget);
    expect(
      find.text('${other.cards.length - kBookFree} more ideas from this book'),
      findsOneWidget,
    );
  });

  Future<void> page(WidgetTester tester, AppState app, CardBook book) async {
    tester.view.physicalSize = const Size(420, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.light),
        home: BookScreen(app: app, book: book),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('a book\'s page: why it is worth the minutes, its ideas in '
      'order, the free ones open and the rest for Astute+', (tester) async {
    final AppState app = await _app();
    final CardBook other = booksOf(PillBank.live, today: app.today).firstWhere(
      (b) => !freeThisWeek(app, b) && PillBank.summaryOf(b.id) == null,
    );
    await page(tester, app, other);
    expect(find.text(other.book.title), findsWidgets);
    expect(find.text(other.book.badge), findsOneWidget);
    expect(find.byKey(const ValueKey('book-go')), findsOneWidget);
    for (var i = 0; i < other.cards.length; i++) {
      expect(find.byKey(ValueKey('book-idea-$i')), findsOneWidget);
    }
    // The ideas past the free ones are locked. A book with a summary has
    // the summary's parts on the page too, with locks of their own
    // (summary_entry.dart): only the ideas' are counted here.
    var locked = 0;
    for (var i = 0; i < other.cards.length; i++) {
      locked += find
          .descendant(
            of: find.byKey(ValueKey('book-idea-$i')),
            matching: find.byIcon(Icons.lock_rounded),
          )
          .evaluate()
          .length;
    }
    expect(locked, other.cards.length - kBookFree);
    // The idea past the free ones goes through the plans.
    await tester.tap(find.byKey(ValueKey('book-idea-$kBookFree')));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(PaywallScreen), findsOneWidget);
    expect(
      tester.widget<PaywallScreen>(find.byType(PaywallScreen)).source,
      'book idea',
    );
  });

  testWidgets('each of the week\'s books, and every book on Astute+, open '
      'whole', (tester) async {
    final AppState free = await _app();
    final List<CardBook> week = weekBooks(
      free,
      booksOf(PillBank.live, today: free.today),
    );
    expect(week, hasLength(3));
    for (final CardBook b in week) {
      await page(tester, free, b);
      expect(find.byIcon(Icons.lock_rounded), findsNothing, reason: b.id);
      expect(find.text('Free this week'), findsOneWidget, reason: b.id);
      await tester.pumpWidget(const SizedBox());
    }

    final AppState plus = await _app(plus: true);
    final CardBook other = booksOf(PillBank.live, today: plus.today).last;
    await page(tester, plus, other);
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
  });

  test('a book takes a few honest minutes, never under three', () {
    for (final CardBook b in booksOf(PillBank.live, today: monday)) {
      expect(bookMinutes(b), inInclusiveRange(3, 12));
    }
  });

  test('every book says why it is worth reading, and names its edition', () {
    for (final CardBook b in booksOf(PillBank.live, today: monday)) {
      expect(b.book.badge, isNotEmpty);
      expect(b.book.isbn, matches(RegExp(r'^97[89]\d{10}$')));
    }
  });

  testWidgets('a book read whole ends on the card that says so, counts the '
      'books finished and offers the next', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final AppState app = await _app(plus: true);
    final List<CardBook> books = booksOf(PillBank.live, today: app.today);
    // One book already read before this one.
    app.seenIds = {for (final p in books[1].cards) p.id};
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: Scaffold(
          body: SizedBox(
            height: 700,
            child: BookDone(app: app, book: books[0]),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Book finished'), findsOneWidget);
    expect(find.text('Books finished: 2'), findsOneWidget);
    // The next is the first not yet read, never the one just finished.
    expect(find.byKey(const ValueKey('book-done-next')), findsOneWidget);
    expect(find.textContaining(books[2].book.title), findsOneWidget);
  });

  /// The library, the week's books first, on a page tall enough for every
  /// row of covers.
  Future<List<CardBook>> library(WidgetTester tester, AppState app) async {
    final List<CardBook> turn = booksOf(PillBank.live, today: app.today);
    final List<CardBook> week = weekBooks(app, turn);
    final List<CardBook> books = [
      ...week,
      for (final CardBook b in turn)
        if (!week.contains(b)) b,
    ];
    tester.view.physicalSize = Size(
      402,
      320.0 * ((books.length + 2) ~/ 3) + 400,
    );
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: LibraryScreen(app: app),
      ),
    );
    await tester.pump();
    return books;
  }

  /// Where [of] a tile of the first row starts, and its title.
  double topIn(WidgetTester tester, CardBook b, Finder of) => tester
      .getRect(
        find
            .descendant(of: find.byKey(ValueKey('book-${b.id}')), matching: of)
            .last,
      )
      .top;

  testWidgets('the library shows every book at once, the week\'s first, '
      'their titles right under the covers', (tester) async {
    final List<CardBook> books = await library(tester, await _app());
    expect(find.text('All the books'), findsOneWidget);
    for (final CardBook b in books) {
      expect(find.byKey(ValueKey('book-${b.id}')), findsOneWidget);
    }
    expect(find.byType(BookProgress), findsNothing);
    // The first row is the week's, and each says so over its title.
    final Finder weekly = find.byKey(const ValueKey('book-weekly'));
    expect(weekly, findsNWidgets(3));
    final Set<double> titles = {
      for (final CardBook b in books.take(3))
        topIn(tester, b, find.text(b.book.title)),
    };
    expect(titles, hasLength(1));
    expect(tester.getRect(weekly.first).top, lessThan(titles.first));
    expect(tester.getRect(weekly.last).top, lessThan(titles.first));
  });

  testWidgets('in the library, a row with a book begun has its dashes, on one '
      'line, over the titles', (tester) async {
    final CardBook begun = booksOf(PillBank.live, today: DateTime.now())[4];
    final List<CardBook> books = await library(
      tester,
      await _app(seen: [begun.cards.first.id]),
    );
    final int row = books.indexWhere((b) => b.id == begun.id) ~/ 3;
    final List<CardBook> beside = books.skip(row * 3).take(3).toList();
    expect(find.byType(BookProgress), findsNWidgets(beside.length));
    final Set<double> dashes = {
      for (final CardBook b in beside)
        topIn(tester, b, find.byType(BookProgress)),
    };
    final Set<double> titles = {
      for (final CardBook b in beside)
        topIn(tester, b, find.text(b.book.title)),
    };
    expect(dashes, hasLength(1));
    expect(titles, hasLength(1));
    expect(dashes.first, lessThan(titles.first));
  });

  test('a book is read from the card file', () {
    final Pill card = PillBank.live.firstWhere((p) => p.book != null);
    expect(card.book!.part, greaterThanOrEqualTo(1));
    expect(card.book!.year, greaterThan(1900));
  });

  // The section on Explore, as the engine draws it.
  final List<ExploreSection> section = sectionsOf([
    {
      'id': 'books',
      'block': 'books',
      'title': {'en': 'Books in pills'},
      'subtitle': {'en': 'The big ideas of bestsellers.'},
    },
  ]);

  /// The week's free books, then the others, as the section lays them.
  List<CardBook> laid(AppState app) {
    final List<CardBook> turn = booksOf(PillBank.live, today: app.today);
    final List<CardBook> week = weekBooks(app, turn);
    return [
      ...week,
      for (final CardBook b in turn)
        if (!week.contains(b)) b,
    ];
  }

  testWidgets('with books.wall on, the books are a window: the first of the '
      'week\'s large, free this week on the free plan, the others beside it '
      'in two rows of covers as tall as it, with nothing written twice under '
      'them', (tester) async {
    serverSays(flags: {'books.wall': true});
    final AppState app = await _app();
    final String weekly = bookOfTheWeek(PillBank.live, app.today)!;
    final List<CardBook> books = laid(app);
    for (final (Size phone, double type) in const [
      (Size(390, 844), 1.0),
      (Size(320, 568), 1.0),
      (Size(320, 568), 2.0),
    ]) {
      await pumpSections(
        tester,
        CoreHost(app),
        section,
        size: phone,
        text: type,
      );
      expect(tester.takeException(), isNull, reason: '$phone $type');
      final Finder week = find.byKey(ValueKey('book-week-$weekly'));
      final Rect large = tester.getRect(week);
      expect(
        find.descendant(of: week, matching: find.text('Free this week')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('books-see-all')), findsOneWidget);
      expect(find.byKey(ValueKey('book-$weekly')), findsNothing);
      // The next two, one over the other, as tall together as the week's.
      final Rect over = tester.getRect(
        find.byKey(ValueKey('book-${books[1].id}')),
      );
      final Rect under = tester.getRect(
        find.byKey(ValueKey('book-${books[2].id}')),
      );
      expect(over.left, under.left);
      expect(over.top, large.top);
      expect(under.bottom, closeTo(large.bottom, 0.5));
      expect(under.top - over.bottom, closeTo(12, 0.5));
      // Their covers show at the edge of the screen: the row goes on.
      expect(over.left, lessThan(phone.width));
      // A cover carries its own title.
      expect(find.byType(BookProgress), findsNothing);
      if (type == 1) {
        expect(tester.getRect(find.byType(BookWall)).height, lessThan(340));
      }
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('in the window a book begun says how far on the foot of its '
      'cover, one read whole has its tick', (tester) async {
    serverSays(flags: {'books.wall': true});
    final List<CardBook> books = laid(await readyApp({}, () => monday));
    final CardBook begun = books[1], whole = books[2];
    final AppState app = await readyApp({
      'knowit.seenIds': [
        begun.cards.first.id,
        for (final Pill p in whole.cards) p.id,
      ],
    }, () => monday);
    await pumpSections(
      tester,
      CoreHost(app),
      section,
      size: const Size(700, 844),
    );
    Finder on(CardBook b, Type what) => find.descendant(
      of: find.byKey(ValueKey('book-${b.id}')),
      matching: find.byType(what),
    );
    expect(on(begun, PathBars), findsOneWidget);
    expect(on(begun, BookStateBadge), findsNothing);
    expect(on(whole, PathBars), findsNothing);
    expect(on(whole, BookStateBadge), findsOneWidget);
    expect(
      tester.getSemantics(find.byKey(ValueKey('book-${begun.id}'))).label,
      contains('1 of ${begun.cards.length} read'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('on a subject\'s page each book stands wide, its cover beside '
      'what it gives, whole on a small phone in the longest languages', (
    tester,
  ) async {
    final AppState app = await _app();
    final String topic = booksOf(PillBank.live, today: app.today)
        .map((b) => b.first.topic)
        .firstWhere(
          (k) =>
              booksOf(PillBank.live, today: app.today, subject: k).length > 1,
        );
    final List<CardBook> theirs = booksOf(
      PillBank.live,
      today: app.today,
      subject: topic,
    );
    for (final (Size phone, double type, String tongue) in const [
      (Size(390, 844), 1.0, 'en'),
      (Size(320, 568), 1.0, 'de'),
      (Size(320, 568), 1.6, 'fr'),
    ]) {
      await pumpSections(
        tester,
        CoreHost(app, subject: topic, language: tongue),
        section,
        size: phone,
        text: type,
        locale: Locale(tongue),
      );
      expect(tester.takeException(), isNull, reason: '$phone $type $tongue');
      final Finder first = find.byKey(ValueKey('book-${theirs.first.id}'));
      final Rect at = tester.getRect(first);
      expect(at.width, greaterThan(phone.width * 0.7));
      expect(at.right, lessThan(phone.width));
      final Rect cover = tester.getRect(
        find.descendant(of: first, matching: find.byType(BookCover)),
      );
      expect(at.expandToInclude(cover), at);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('on Explore the week\'s free books stand side by side at the '
      'head, with nothing said twice, whole on a small phone in long '
      'languages', (tester) async {
    final AppState app = await _app();
    final List<CardBook> books = laid(app);
    final List<CardBook> week = books.take(3).toList();
    for (final (Size phone, double type, String tongue) in const [
      (Size(390, 844), 1.0, 'en'),
      (Size(320, 568), 1.0, 'de'),
      (Size(320, 568), 2.0, 'fr'),
    ]) {
      await pumpSections(
        tester,
        CoreHost(app, language: tongue),
        section,
        size: phone,
        text: type,
        locale: Locale(tongue),
      );
      final String at = '$phone $type $tongue';
      expect(tester.takeException(), isNull, reason: at);
      final Finder panel = find.byKey(const ValueKey('week-books'));
      final Rect ground = tester.getRect(panel);
      final List<Rect> covers = [
        for (final CardBook b in week)
          tester.getRect(
            find.descendant(
              of: find.descendant(
                of: panel,
                matching: find.byKey(ValueKey('book-week-${b.id}')),
              ),
              matching: find.byType(BookCover),
            ),
          ),
      ];
      // On one line, as wide as one another, inside the panel.
      expect(covers.map((c) => c.top).toSet(), hasLength(1), reason: at);
      expect(covers[1].width, closeTo(covers[0].width, 0.5), reason: at);
      expect(covers[0].right, lessThan(covers[1].left), reason: at);
      expect(covers[1].right, lessThan(covers[2].left), reason: at);
      for (final Rect c in covers) {
        expect(ground.expandToInclude(c), ground, reason: at);
      }
      // The cover has the title: it is not written again under it.
      for (final CardBook b in week) {
        expect(
          find.descendant(
            of: find.byKey(ValueKey('book-week-${b.id}')),
            matching: find.text('${_minutes(b)} min'),
          ),
          tongue == 'en' ? findsOneWidget : anything,
          reason: b.id,
        );
        // Nor does the book stand again in the rows.
        expect(
          find.byKey(ValueKey('book-${b.id}'), skipOffstage: false),
          findsNothing,
          reason: b.id,
        );
      }
      if (tongue == 'en') {
        expect(find.text('Free this week'), findsOneWidget);
        expect(find.text('New ones every Monday'), findsOneWidget);
        expect(ground.height, lessThan(270));
      }
      expect(find.byType(BookWall), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a tap on one of the week\'s opens its page; one begun has its '
      'bars, one read whole its tick', (tester) async {
    final DateTime today = DateTime(2026, 12, 30);
    final List<CardBook> books = laid(await readyApp({}, () => today));
    final AppState app = await readyApp({
      'knowit.seenIds': [
        books[1].cards.first.id,
        for (final Pill p in books[2].cards) p.id,
      ],
    }, () => today);
    await pumpSections(tester, CoreHost(app), section);
    Finder on(int i, Type what) => find.descendant(
      of: find.byKey(ValueKey('book-week-${books[i].id}')),
      matching: find.byType(what),
    );
    expect(on(0, BookProgress), findsNothing);
    expect(on(1, BookProgress), findsOneWidget);
    expect(on(2, BookProgress), findsNothing);
    expect(on(1, BookStateBadge), findsNothing);
    expect(on(2, BookStateBadge), findsOneWidget);
    expect(
      tester
          .getSemantics(find.byKey(ValueKey('book-week-${books[1].id}')))
          .label,
      contains('1 of ${books[1].cards.length}'),
    );
    await tester.tap(find.byKey(ValueKey('book-week-${books[1].id}')));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      tester.widget<BookScreen>(find.byType(BookScreen)).book.id,
      books[1].id,
    );
  });

  testWidgets('the panel wears the deep colour of the first one\'s subject, '
      'never Thinking\'s grey while another has a colour', (tester) async {
    Remote.adopt(Remote.embedded);
    addTearDown(Remote.reset);
    for (int week = 0; week < 56; week++) {
      final AppState app = await readyApp(
        {},
        () => DateTime(2026, 12, 28 + 7 * week),
      );
      final List<CardBook> books = weekBooks(
        app,
        booksOf(PillBank.live, today: app.today),
      );
      final List<Color> ground = weekGround(books);
      // White words read on all of it, to its lightest.
      for (final Color c in ground) {
        expect(c.computeLuminance(), lessThan(0.19), reason: '$week $c');
      }
      expect(
        ground[1],
        isIn([
          for (final CardBook b in books)
            subjectPath(topicKeyForName(b.first.topic)!)!.tone![4],
        ]),
      );
      if (books.any((b) => b.first.topic != 'Thinking')) {
        final HSLColor land = HSLColor.fromColor(ground[1]);
        expect(land.saturation, greaterThan(0.2), reason: 'week $week');
      }
    }
  });

  testWidgets('with one book free (books.free 1) it is set apart at the head, '
      'large, and the others follow in two rows', (tester) async {
    serverSays(numbers: {'books.free': 1});
    final List<CardBook> turn = booksOf(PillBank.live, today: monday);
    final String weekly = bookOfTheWeek(PillBank.live, monday)!;
    // One of the rows under way: its row has the dashes.
    final AppState app = await readyApp({
      'knowit.seenIds': [turn[1].cards.first.id],
    }, () => monday);
    final List<CardBook> books = laid(app);
    expect(books.first.id, weekly);
    await pumpSections(
      tester,
      CoreHost(app),
      section,
      size: const Size(390, 844),
    );
    final Finder week = find.byKey(ValueKey('book-week-$weekly'));
    expect(week, findsOneWidget);
    for (final String words in [
      'BOOK OF THE WEEK',
      books.first.book.badge,
      'Free this week',
      // The minutes its own page says.
      '${PillBank.summaryOf(books.first.id)!.minutes} min',
    ]) {
      expect(
        find.descendant(of: week, matching: find.text(words)),
        findsOneWidget,
        reason: words,
      );
    }
    // Its title and author beside the cover (and on the cover drawn while
    // the edition's own comes).
    for (final String words in [
      books.first.book.title,
      books.first.book.author,
    ]) {
      expect(
        find.descendant(of: week, matching: find.text(words)),
        findsWidgets,
        reason: words,
      );
    }
    // Not again in the row, which starts with the next book.
    expect(
      find.byKey(ValueKey('book-$weekly'), skipOffstage: false),
      findsNothing,
    );
    expect(find.byKey(ValueKey('book-${books[1].id}')), findsOneWidget);
    expect(find.byKey(const ValueKey('books-see-all')), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Under the covers the row lines up, whether a title takes one line or
    // two: each book's dashes right under its cover, on one line across the
    // row; then the titles, starting on one line; and each author right
    // under its own title, with no room kept for a longer one's.
    final List<double> dashes = [], titles = [];
    bool twoLines = false, oneLine = false;
    for (final b in books.skip(1)) {
      final Finder tile = find.byKey(ValueKey('book-${b.id}'));
      final Finder progress = find.descendant(
        of: tile,
        matching: find.byType(BookProgress),
      );
      if (progress.evaluate().isEmpty) continue;
      if (!tester.getRect(tile).overlaps(Offset.zero & const Size(390, 844))) {
        continue;
      }
      final Rect cover = tester.getRect(
        find.descendant(of: tile, matching: find.byType(BookCover)),
      );
      final Rect line = tester.getRect(progress);
      expect(line.top - cover.bottom, 8, reason: b.id);
      expect(line.width, closeTo(cover.width, 0.01), reason: b.id);
      final Rect title = tester.getRect(
        find.descendant(of: tile, matching: find.text(b.book.title)).last,
      );
      final Rect author = tester.getRect(
        find.descendant(of: tile, matching: find.text(b.book.author)).last,
      );
      expect(title.top - line.bottom, 10, reason: b.id);
      expect(author.top, title.bottom, reason: b.id);
      if (title.height > 20) {
        twoLines = true;
      } else {
        oneLine = true;
      }
      dashes.add(line.top);
      titles.add(title.top);
    }
    expect(dashes.length, greaterThan(1));
    // Two rows, one over the other (`books.shelfRows`), each level.
    expect(dashes.toSet(), hasLength(2), reason: '$dashes');
    expect(titles.toSet(), hasLength(2), reason: '$titles');
    // The row seen mixes a title on one line with one on two.
    expect(oneLine && twoLines, isTrue);

    await tester.tap(week);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(BookScreen), findsOneWidget);
    expect(tester.widget<BookScreen>(find.byType(BookScreen)).book.id, weekly);
  });

  testWidgets('on Astute+ the week\'s books are set apart without the word '
      'free, which is every book for them', (tester) async {
    final AppState app = await _app(plus: true);
    await pumpSections(tester, CoreHost(app), section);
    expect(find.byKey(const ValueKey('week-books')), findsOneWidget);
    expect(find.text('Books of the week'), findsOneWidget);
    expect(find.text('Free this week'), findsNothing);
  });

  testWidgets('on a subject\'s page without a book of the week, its books are '
      'a row and nothing is set apart', (tester) async {
    final AppState app = await _app();
    final List<CardBook> turn = booksOf(PillBank.live, today: app.today);
    final Set<String> free = {
      for (final CardBook b in weekBooks(app, turn)) b.first.topic,
    };
    final String topic = turn
        .map((b) => b.first.topic)
        .firstWhere((k) => !free.contains(k));
    final List<CardBook> theirs = booksOf(
      PillBank.live,
      today: app.today,
      subject: topic,
    );
    await pumpSections(tester, CoreHost(app, subject: topic), section);
    expect(find.byKey(const ValueKey('week-books')), findsNothing);
    expect(find.text('Free this week'), findsNothing);
    expect(find.byKey(ValueKey('book-${theirs.first.id}')), findsOneWidget);
  });

  testWidgets('at twice the text size the section still fits', (tester) async {
    final AppState app = await _app();
    await pumpSections(tester, CoreHost(app), section, text: 2);
    expect(
      find.byKey(
        ValueKey('book-week-${bookOfTheWeek(PillBank.live, app.today)}'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
