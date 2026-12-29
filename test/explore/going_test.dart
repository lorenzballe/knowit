// The one row to go on with (explore/blocks/core/going_block.dart): the
// course under way, then the books and the paths, the last touched first,
// then the paths that wait; "Your paths" for a reader who began nothing;
// nothing said twice; every card's disc on the screen, on a small phone and
// in the longest languages; and in place of the two sections before it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/core/books_block.dart';
import 'package:astuto/explore/blocks/core/continue_block.dart';
import 'package:astuto/explore/blocks/core/going_block.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/paths/path_rows.dart';
import 'package:astuto/paths/paths.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/deck_viewer_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/widgets/explore/explore_engine.dart' show isReplaced;
import 'package:astuto/widgets/picture_card.dart';

import 'core_harness.dart';

final DateTime _day = DateTime(2026, 12, 29, 9);

List<ExploreSection> _row([Map<String, Object?> more = const {}]) =>
    sectionsOf([
      {'id': 'going', 'block': 'going', ...more},
    ]);

/// The books of the bank as they stand on [_day].
List<CardBook> get _books => booksOf(PillBank.live, today: _day);

/// A reader who asked for psychology and economics, on [_day]; the first
/// card read of each of [books].
Future<AppState> _reader({
  List<CardBook> books = const [],
  bool plus = false,
}) => readyApp({
  'knowit.plus': plus,
  'knowit.topics': ['psychology', 'economics'],
  'knowit.seenIds': [for (final CardBook b in books) b.cards.first.id],
}, () => _day);

String _idOf(Object x) => switch (x) {
  final Started s when s.course != null => 'course ${s.course!.id}',
  final Started s when s.book != null => 'book ${s.book!.id}',
  final LearnPath p => 'path ${p.id}',
  _ => '$x',
};

Future<void> _settle(WidgetTester tester) async {
  for (int i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(loadFonts);

  setUp(() {
    PillBank.reset();
    Remote.adopt(Remote.embedded);
    CourseProgress.instance.resetForTests();
  });

  tearDown(() {
    Remote.reset();
    CourseProgress.instance.resetForTests();
  });

  group('what is in it', () {
    test(
      'nothing begun: the paths that could be next, no course, no book',
      () async {
        final AppState app = await _reader();
        final List<Object> items = goingOf(app);
        expect(items, isNotEmpty);
        expect(items, everyElement(isA<LearnPath>()));
        // Without its paths (Books & courses), there is nothing to go on with.
        expect(goingOf(app, paths: false), isEmpty);
      },
    );

    test('the course under way first, then books and paths, the last touched '
        'first, then the paths that wait', () async {
      final List<CardBook> books = _books.take(3).toList();
      final AppState app = await _reader(books: books);
      final Course course = kCourses.first;
      CourseProgress.instance.resetForTests([course.lessons.first.id]);
      final LearnPath followed = subjectPath('psychology')!;
      await app.followPath(followed.id);

      final List<String> ids = [for (final Object x in goingOf(app)) _idOf(x)];
      expect(ids.first, 'course ${course.id}');
      expect(ids.toSet(), hasLength(ids.length), reason: '$ids');
      expect(ids.length, lessThanOrEqualTo(5));
      // Two books at most, however many are open: the library has them all.
      expect(ids.where((i) => i.startsWith('book ')), hasLength(2));
      // The path was taken up today, the books before the log began.
      expect(
        ids.indexOf('path ${followed.id}'),
        lessThan(ids.indexWhere((i) => i.startsWith('book '))),
      );
      // What waits is last.
      final int waits = ids.lastIndexWhere((i) => i.startsWith('book '));
      expect(
        ids.skip(waits + 1),
        everyElement(startsWith('path ')),
        reason: '$ids',
      );
      // The document says how many.
      expect(
        [for (final Object x in goingOf(app, books: 0, limit: 2)) _idOf(x)],
        ['course ${course.id}', 'path ${followed.id}'],
      );
      expect(
        [for (final Object x in goingOf(app, paths: false, books: 3)) _idOf(x)]
            .where((i) => i.startsWith('path ')),
        isEmpty,
      );
    });

    test('a path whose next step is the course already in the row is left '
        'out', () async {
      final Course course = kCourses.first;
      final Map<String, Object?> paths = {
        ...Remote.embedded.parts['paths']! as Map<String, Object?>,
        'subjects': {
          course.subject.key: {
            'line': {'en': 'See further.'},
            'chapters': [
              {
                'id': 'one',
                'title': {'en': 'One'},
                'steps': ['course:${course.id}'],
              },
            ],
          },
        },
        'skills': <String, Object?>{},
      };
      Remote.adopt(
        RemoteConfig(
          hash: 'going-course-path',
          schema: kRemoteSchema,
          parts: {...Remote.embedded.parts, 'paths': paths},
        ),
      );
      final AppState app = await readyApp({
        'knowit.topics': [course.subject.key],
      }, () => _day);
      expect([
        for (final Object x in goingOf(app)) _idOf(x),
      ], contains('path ${course.subject.key}'));
      CourseProgress.instance.resetForTests([course.lessons.first.id]);
      final List<String> ids = [for (final Object x in goingOf(app)) _idOf(x)];
      expect(ids, contains('course ${course.id}'));
      expect(ids, isNot(contains('path ${course.subject.key}')));
    });
  });

  group('the row', () {
    testWidgets('says "Your paths" to a reader who began nothing, "Continue" '
        'after; See all opens every path', (tester) async {
      AppState app = await _reader();
      await pumpSections(tester, CoreHost(app), _row());
      expect(find.text('Your paths'), findsOneWidget);
      expect(find.text('Continue'), findsNothing);
      await tester.pumpWidget(const SizedBox());

      app = await _reader(books: [_books.first]);
      await pumpSections(tester, CoreHost(app), _row());
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Your paths'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('your-paths-all')));
      await _settle(tester);
      expect(find.byType(EveryPathScreen), findsOneWidget);
    });

    testWidgets('a path\'s card opens its page, its disc goes straight on to '
        'its next step', (tester) async {
      final AppState app = await _reader();
      final CoreHost host = CoreHost(app);
      await pumpSections(tester, host, _row());
      final LearnPath first = goingOf(app).first as LearnPath;
      final Finder card = find.byKey(ValueKey('your-path-${first.id}'));
      final Rect at = tester.getRect(card);
      await tester.tapAt(at.topLeft + const Offset(60, 40));
      await _settle(tester);
      if (first.skill == null) {
        expect(host.subjects, hasLength(1));
      }
      expect(host.notes.last.$2, 'path opened');
      expect(host.notes.last.$3, {'path': first.id});
      await tester.pumpWidget(const SizedBox());

      await pumpSections(tester, host, _row());
      await tester.tap(find.byKey(ValueKey('your-path-go-${first.id}')));
      await _settle(tester);
      expect(find.byType(DeckViewerScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('a book begun shows its cover whole, its title beside it and '
        'never over it', (tester) async {
      for (final CardBook book in _books) {
        final AppState app = await _reader(books: [book]);
        for (final (Size phone, double type) in const [
          (Size(390, 844), 1.0),
          (Size(320, 568), 1.0),
          (Size(320, 568), 1.6),
        ]) {
          await pumpSections(
            tester,
            CoreHost(app),
            _row({'paths': false}),
            size: phone,
            text: type,
          );
          expect(tester.takeException(), isNull, reason: '${book.id} $phone');
          final Finder card = find.byKey(ValueKey('continue-book-${book.id}'));
          final Rect cover = tester.getRect(
            find.descendant(of: card, matching: find.byType(BookCover)),
          );
          final Rect whole = tester.getRect(card);
          expect(whole.expandToInclude(cover), whole, reason: book.id);
          final Rect title = tester.getRect(
            find
                .descendant(of: card, matching: find.text(book.book.title))
                .last,
          );
          expect(title.left, greaterThan(cover.right), reason: book.id);
          final Rect disc = tester.getRect(
            find.byKey(ValueKey('continue-go-${book.id}')),
          );
          expect(whole.expandToInclude(disc), whole, reason: book.id);
          await tester.pumpWidget(const SizedBox());
        }
      }
    });

    testWidgets('fits a small phone in every language, the line under a '
        'title never cut: where the whole does not fit it says the end of '
        'it alone', (tester) async {
      final AppState app = await _reader(books: _books.take(2).toList());
      final Course course = kCourses.first;
      CourseProgress.instance.resetForTests([course.lessons.first.id]);
      await app.followPath('psychology');
      for (final String tongue in [
        'en', 'it', 'de', 'es', 'fr', 'ja', 'ko', //
        'nl', 'pl', 'pt', 'ru', 'tr', 'zh',
      ]) {
        for (final double type in [1.0, 1.35]) {
          await pumpSections(
            tester,
            CoreHost(app, language: tongue),
            _row(),
            size: const Size(320, 568),
            text: type,
            locale: Locale(tongue),
          );
          expect(tester.takeException(), isNull, reason: '$tongue $type');
          await tester.drag(
            find.byType(PictureCard).first,
            const Offset(-240, 0),
          );
          await _settle(tester);
          expect(tester.takeException(), isNull, reason: '$tongue $type');
          for (final RenderParagraph r
              in tester.renderObjectList<RenderParagraph>(
                find.descendant(
                  of: find.byType(PictureCard),
                  matching: find.byType(RichText),
                ),
              )) {
            if (type > 1) continue;
            expect(
              r.didExceedMaxLines,
              isFalse,
              reason: '$tongue "${r.text.toPlainText()}"',
            );
          }
          await tester.pumpWidget(const SizedBox());
        }
      }
    });

    testWidgets('one thing alone fills the row; more show the next one\'s '
        'edge', (tester) async {
      final AppState app = await _reader(books: _books.take(2).toList());
      await pumpSections(
        tester,
        CoreHost(app),
        _row({'paths': false, 'books': 1}),
        size: const Size(390, 844),
      );
      Rect card(int i) => tester.getRect(find.byType(StartedCard).at(i));
      expect(card(0).width, 350);
      await tester.pumpWidget(const SizedBox());
      await pumpSections(
        tester,
        CoreHost(app),
        _row({'paths': false}),
        size: const Size(390, 844),
      );
      expect(card(0).width, 300);
      expect(card(1).left, lessThan(370));
    });
  });

  test('on Explore it stands in for Continue and Your paths, which stay in '
      'the document for the builds that do not know it', () {
    final Map<String, Object?> doc = jsonDecode(
      File('remote/explore.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final List<ExploreSection> all = sectionsOf([
      for (final Object? s in doc['sections']! as List<Object?>)
        s! as Map<String, Object?>,
    ]);
    ExploreSection named(String id) => all.firstWhere((s) => s.id == id);
    expect(isReplaced(named('continue')), isTrue);
    expect(isReplaced(named('your-paths')), isTrue);
    expect(isReplaced(named('going')), isFalse);
    // Its place: after the day's five, before the day's own thing.
    final List<String> ids = [for (final s in all) s.id];
    expect(ids.indexOf('going'), greaterThan(ids.indexOf('your-five')));
    expect(ids.indexOf('going'), lessThan(ids.indexOf('news-today')));
  });
}
