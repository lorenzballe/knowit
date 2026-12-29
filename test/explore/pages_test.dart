// The pages of Explore's own, beside the subjects on its row of chips
// (`explore.pages`): Books & courses. A tap lights its chip and turns the
// shelves under it, as a subject's does; nothing opens over Explore. And the
// two doors to the whole lists, which the server can put back beside them.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/courses/courses.dart';
import 'package:astuto/data/books.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/widgets/explore/explore_engine.dart' show seeAllPage;
import 'package:astuto/explore/blocks/core/books_block.dart';
import 'package:astuto/explore/blocks/core/learn_block.dart';
import 'package:astuto/explore/blocks/core/library_block.dart';
import 'package:astuto/main.dart';
import 'package:astuto/paths/path_search.dart' show FoundRow;
import 'package:astuto/remote/remote.dart';

import 'core_harness.dart' show loadFonts;
import 'fake_host.dart';

const ValueKey<String> _off = ValueKey('page-learn-off');
const ValueKey<String> _on = ValueKey('page-learn-on');
const ValueKey<String> _all = ValueKey('subject-All-off');
const ValueKey<String> _allOn = ValueKey('subject-All-on');
const ValueKey<String> _courses = ValueKey('explore-door-courses');
const ValueKey<String> _books = ValueKey('explore-door-books');

Future<void> _settle(WidgetTester tester, [int times = 12]) async {
  for (int i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Future<void> _explore(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'knowit.onboarded': true,
    'knowit.pushAsked': true,
    'knowit.accountOffered': true,
    'knowit.widgetAsked': true,
  });
  await tester.pumpWidget(const AstutoApp());
  await _settle(tester);
  await tester.tap(find.byKey(const ValueKey('tab-Explore')));
  await _settle(tester);
}

void _adopt(String hash, Map<String, Object?> parts) {
  final RemoteConfig before = Remote.config;
  addTearDown(() => Remote.adopt(before));
  Remote.adopt(
    RemoteConfig.parse(
      jsonEncode({
        'schema': 1,
        'hash': hash,
        'strings': <String, Object?>{},
        'explore': null,
        'looks': null,
        ...parts,
      }),
    ),
  );
}

void _give(List<String> doors) => _adopt('doors-${doors.join('-')}', {
  'app': {
    'tunables': {'explore.doors': doors},
  },
});

Finder _section(String id) => find.byKey(ValueKey('section-$id'));

void main() {
  // The app's own faces: the test's square ones push the chips off the row.
  setUpAll(loadFonts);

  testWidgets('Books & courses is a page of Explore: its chip stays lit, its '
      'shelves stand where the day’s were, and All brings them back', (
    tester,
  ) async {
    await _explore(tester);
    // Right after All, before the subjects: seen without moving the row.
    expect(
      tester.getTopLeft(find.byKey(_off)).dx,
      greaterThan(tester.getTopLeft(find.byKey(_allOn)).dx),
    );
    expect(
      tester.getTopLeft(find.byKey(_off)).dx,
      lessThan(
        tester
            .getTopLeft(find.byKey(const ValueKey('subject-Thinking-off')))
            .dx,
      ),
    );
    expect(tester.getBottomRight(find.byKey(_off)).dx, lessThan(390));
    expect(_section('three'), findsOneWidget);

    await tester.tap(find.byKey(_off));
    await _settle(tester);
    expect(find.byKey(_on), findsOneWidget);
    expect(find.byKey(_all), findsOneWidget);
    expect(_section('three'), findsNothing);
    expect(_section('learn-courses'), findsOneWidget);
    // On Explore itself: no page opened over it, the tab bar still there.
    expect(
      find.byKey(const ValueKey('explore-chips')).hitTestable(),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('tab-Explore')).hitTestable(),
      findsOneWidget,
    );
    expect(find.byType(LibraryScreen), findsNothing);
    expect(find.byType(MiniCoursesScreen), findsNothing);

    await tester.tap(find.byKey(_all));
    await _settle(tester);
    expect(find.byKey(_allOn), findsOneWidget);
    expect(find.byKey(_off), findsOneWidget);
    expect(_section('three'), findsOneWidget);
    expect(_section('learn-courses'), findsNothing);
  });

  testWidgets('the lit chip again is the way back, and a page and a subject '
      'are never lit at once', (tester) async {
    await _explore(tester);
    await tester.tap(find.byKey(_off));
    await _settle(tester);
    await tester.tap(find.byKey(_on));
    await _settle(tester);
    expect(find.byKey(_allOn), findsOneWidget);

    await tester.tap(find.byKey(_off));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('subject-Thinking-off')));
    await _settle(tester);
    expect(find.byKey(const ValueKey('subject-Thinking-on')), findsOneWidget);
    expect(find.byKey(_off), findsOneWidget);
    expect(find.byKey(_on), findsNothing);
    expect(_section('learn-courses'), findsNothing);
  });

  testWidgets('its courses open, and every book is on the page, narrowed by '
      'its chips where they stand', (tester) async {
    await _explore(tester);
    await tester.tap(find.byKey(_off));
    await _settle(tester);
    final Finder page = find.byType(CustomScrollView).first;
    // The library is the end of the page, not a link to another.
    for (int i = 0; i < 14; i++) {
      if (find.byType(LibraryChips).evaluate().isNotEmpty) break;
      await tester.drag(page, const Offset(0, -420));
      await _settle(tester, 4);
    }
    expect(find.byType(LibrarySliver, skipOffstage: false), findsOneWidget);
    expect(find.byType(LibraryChips), findsOneWidget);
    await Scrollable.ensureVisible(
      tester.element(find.byType(LibraryChips)),
      alignment: 0.3,
    );
    await _settle(tester, 6);
    Set<String> subjects() => {
      for (final Element e in find.byType(LibraryItem).evaluate())
        if ((e.widget as LibraryItem).item case final List<CardBook> row)
          for (final CardBook b in row) b.first.topic,
    };
    expect(subjects().length, greaterThan(1));
    final LibraryShelves shelves = tester
        .widget<LibraryChips>(find.byType(LibraryChips))
        .shelves;
    // The week's book stands at the top of the page: the library has it too,
    // and does not begin with it again.
    final List<String> every = [
      for (final Object row in shelves.items)
        if (row is List<CardBook>)
          for (final CardBook b in row) b.id,
    ];
    final String weekly = bookOfTheWeek(PillBank.live, DateTime.now())!;
    expect(every, contains(weekly));
    expect(every.first, isNot(weekly));
    final String subject = shelves.subjects.first;
    await tester.tap(find.byKey(ValueKey('library-subject-$subject')));
    await _settle(tester);
    expect(subjects(), {subject});
    expect(find.byType(LibraryScreen), findsNothing);
  });

  testWidgets('the shelf on All ends at the page: See all lights the chip and '
      'comes back to the top', (tester) async {
    _adopt('shelf-and-page', {
      'explore': {
        'sections': [
          {'id': 'three', 'block': 'three'},
          {'id': 'shelf', 'block': 'books-courses', 'page': 'learn'},
        ],
        'pages': [
          {
            'id': 'learn',
            'title': {'en': 'Books & courses'},
            'sections': [
              {'id': 'learn-courses', 'block': 'learn'},
            ],
          },
        ],
      },
    });
    await _explore(tester);
    final Finder all = find.byKey(const ValueKey('books-courses-all'));
    final Finder page = find.byType(CustomScrollView).first;
    for (int i = 0; i < 20 && all.evaluate().isEmpty; i++) {
      await tester.drag(page, const Offset(0, -400));
      await _settle(tester, 4);
    }
    await tester.ensureVisible(all);
    await _settle(tester, 6);
    await tester.tap(all);
    await _settle(tester, 16);
    expect(find.byKey(_on).hitTestable(), findsOneWidget);
    expect(_section('learn-courses'), findsOneWidget);
  });

  testWidgets('the courses’, the founders’ and the books’ own shelves on All '
      'end at the page too; on the page itself, at their lists', (
    tester,
  ) async {
    for (final String block in ['learn', 'founders', 'books']) {
      final Map<String, Object?> shelf = {
        'id': 'shelf',
        'block': block,
        'page': 'learn',
        if (block == 'learn') 'books': 0,
      };
      _adopt('see-all-$block', {
        'explore': {
          'sections': [shelf],
          'pages': [
            {
              'id': 'learn',
              'title': {'en': 'Books & courses'},
              'sections': [
                {'id': 'learn-courses', 'block': 'learn'},
              ],
            },
          ],
        },
      });
      await _explore(tester);
      await tester.tap(find.text('See all').first);
      await _settle(tester, 16);
      expect(find.byKey(_on).hitTestable(), findsOneWidget, reason: block);
      expect(_section('learn-courses'), findsOneWidget, reason: block);
      expect(_section('shelf'), findsNothing, reason: block);
      // On the page, See all has a list of its own to open.
      final AppState app = AppState();
      expect(
        seeAllPage(
          FakeExploreHost(app, page: 'learn'),
          ExploreSection.fromJson(shelf),
        ),
        isNull,
      );
      expect(
        seeAllPage(
          FakeExploreHost(app, subject: 'Space'),
          ExploreSection.fromJson(shelf),
        ),
        isNull,
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the search finds it by its name: the page is the first answer, '
      'and a tap puts the search away and lights its chip', (tester) async {
    await _explore(tester);
    Future<void> ask(String words) async {
      await tester.tap(find.byKey(const ValueKey('explore-search')));
      await _settle(tester);
      await tester.enterText(find.byType(TextField).first, words);
      await _settle(tester);
    }

    const ValueKey<String> row = ValueKey('search-page-learn');
    // What it holds stands under it: the books for "books", the courses for
    // "courses".
    List<String> found() => [
      for (final FoundRow r in tester.widgetList<FoundRow>(
        find.byType(FoundRow),
      ))
        (r.key! as ValueKey<String>).value,
    ];
    await ask('books');
    expect(found().first, row.value);
    expect(found().length, greaterThan(3));
    expect(found().skip(1), everyElement(startsWith('search-book-')));
    await tester.enterText(find.byType(TextField).first, 'courses');
    await _settle(tester);
    expect(found().first, row.value);
    expect(found()[1], startsWith('search-path-course:'));
    await tester.tap(find.byKey(row));
    await _settle(tester);
    expect(find.byType(TextField), findsNothing);
    expect(find.byKey(_on), findsOneWidget);
    expect(_section('learn-courses'), findsOneWidget);

    // Asked for from the page itself, it stays: no second tap on its chip.
    await ask('courses');
    await tester.tap(find.byKey(row));
    await _settle(tester);
    expect(find.byKey(_on), findsOneWidget);

    await ask('zebra stripes');
    expect(find.byKey(row), findsNothing);
  });

  testWidgets('the row brings a far chip to its middle as it is lit', (
    tester,
  ) async {
    await _explore(tester);
    const ValueKey<String> off = ValueKey('subject-Food-off');
    await tester.ensureVisible(find.byKey(off));
    await _settle(tester);
    await tester.tap(find.byKey(off));
    await _settle(tester);
    final Rect lit = tester.getRect(
      find.byKey(const ValueKey('subject-Food-on')),
    );
    expect(lit.left, greaterThanOrEqualTo(0));
    expect(lit.right, lessThanOrEqualTo(390));
  });

  testWidgets('the server’s own pages stand in the place of the build’s: '
      'another name, other shelves, or none at all', (tester) async {
    _adopt('pages-mine', {
      'explore': {
        'sections': [
          {'id': 'three', 'block': 'three'},
        ],
        'pages': [
          {
            'id': 'shelf',
            'title': {'en': 'To read'},
            'icon': 'book',
            'sections': [
              {
                'id': 'only-courses',
                'block': 'learn',
                'formats': ['mini'],
              },
            ],
          },
          {
            'id': 'elsewhere',
            'title': {'en': 'Not here'},
            'audience': {
              'languages': ['it'],
            },
            'sections': [
              {'id': 'other', 'block': 'learn'},
            ],
          },
        ],
      },
    });
    await _explore(tester);
    expect(find.byKey(_off), findsNothing);
    expect(find.text('To read'), findsOneWidget);
    expect(find.text('Not here'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('page-shelf-off')));
    await _settle(tester);
    expect(_section('only-courses'), findsOneWidget);
    expect(_section('three'), findsNothing);

    _adopt('pages-none', {
      'explore': {
        'sections': [
          {'id': 'three', 'block': 'three'},
        ],
        'pages': <Object?>[],
      },
    });
    await _settle(tester);
    // The page the reader stood on is gone: Explore, not an empty page.
    expect(find.byKey(const ValueKey('page-shelf-on')), findsNothing);
    expect(find.byKey(_allOn), findsOneWidget);
    expect(_section('three'), findsOneWidget);
  });

  testWidgets('the doors are the server’s to put back: each opens its whole '
      'list, and back is Explore', (tester) async {
    await _explore(tester);
    expect(find.byKey(_courses), findsNothing);
    expect(find.byKey(_books), findsNothing);
    _give(['courses', 'books']);
    await _settle(tester);
    expect(
      tester.getTopLeft(find.byKey(_courses)).dx,
      lessThan(tester.getTopLeft(find.byKey(_books)).dx),
    );
    for (final (ValueKey<String>, Type) door in [
      (_courses, MiniCoursesScreen),
      (_books, LibraryScreen),
    ]) {
      await tester.ensureVisible(find.byKey(door.$1));
      await _settle(tester);
      await tester.tap(find.byKey(door.$1));
      await _settle(tester, 16);
      expect(find.byType(door.$2), findsOneWidget);
      Navigator.of(tester.element(find.byType(door.$2))).pop();
      await _settle(tester, 16);
      expect(find.byType(door.$2), findsNothing);
      expect(find.byKey(door.$1).hitTestable(), findsOneWidget);
    }
    _give(['books']);
    await _settle(tester);
    expect(find.byKey(_books), findsOneWidget);
    expect(find.byKey(_courses), findsNothing);
  });

  test('a course is there to open', () => expect(kCourses, isNotEmpty));
}
