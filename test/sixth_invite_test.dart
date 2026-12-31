// The card after the fifth, on the free plan, on the evenings it does not
// offer Astute+ (lib/state/sixth_line.dart, lib/widgets/sixth_invite.dart):
// three evenings in seven it offers, the first among them; on the others it
// invites the reader to a course, the week's free book, or the next step of
// their path (every evening on Astute+), Explore where there is none. Which
// evening it is, counted once a day and past the month the finished days
// are kept for; never an offer beside Astute+'s own page; each face whole on
// a small phone, in every language; and each opens what it says.
//
//   flutter test test/sixth_invite_test.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/analytics.dart';
import 'package:astuto/courses/course_page.dart';
import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart' show dateKey;
import 'package:astuto/data/genre_names.dart';
import 'package:astuto/data/skills.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/l10n/l10n.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/paths/path_steps.dart' show PathStepEnd;
import 'package:astuto/paths/paths.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/deck_viewer_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/sixth_line.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/magic_card.dart';
import 'package:astuto/widgets/sixth_card.dart';

import 'explore/core_harness.dart' show loadFonts;
import 'paths/plain.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// A Monday, and the days after it.
DateTime _day(int n) => DateTime(2026, 11, 2 + n, 20);

/// The free reader at eight in the evening of day [n], with [prefs]
/// besides; without them, the phone's memory as it was left.
Future<AppState> _on(int n, {Map<String, Object>? prefs}) async {
  if (prefs != null) {
    SharedPreferences.setMockInitialValues({
      'knowit.onboarded': true,
      'knowit.plus': false,
      'knowit.installedOn': '2020-01-01',
      ...prefs,
    });
  }
  final AppState app = AppState(
    hasPermission: () async => false,
    askPermission: () async => false,
    arm: (_) async {},
    disarm: () async {},
    pushWidget: (_) async {},
    clock: () => _day(n),
  );
  await app.init();
  return app;
}

/// The reader on the card's [evening]th evening.
Future<AppState> _evening(int evening, [Map<String, Object> more = const {}]) =>
    _on(
      1,
      prefs: {'knowit.sixthEvening': '${dateKey(_day(1))}|$evening', ...more},
    );

/// Seven days in a row, the five of the seventh read tonight: tomorrow has
/// one more card of the reader's own.
final Map<String, Object> _weekKept = {
  'knowit.todayDate': dateKey(_day(1)),
  'knowit.todayDeckIds': [for (final p in PillBank.live.take(5)) p.id],
  'knowit.todayIndex': 5,
  'knowit.streak': 7,
  'knowit.bestStreak': 7,
  'knowit.lastCompletionDate': dateKey(_day(1)),
  'knowit.completedDates': [for (int i = -5; i <= 1; i++) dateKey(_day(i))],
};

int _docs = 0;

void _server({int? nights, bool firstPage = false, bool path = true}) =>
    Remote.adopt(
      RemoteConfig.parse(
        jsonEncode({
          'schema': 1,
          'hash': 'sixth-invite-${_docs++}',
          'app': {
            'flags': {
              if (firstPage) 'offer.firstWeek': true,
              if (!path) 'sixth.path': false,
            },
            'tunables': {'sixth.sellNights': ?nights},
          },
          'strings': <String, Object?>{},
          'explore': null,
          'looks': null,
        }),
      ),
    );

/// Keeps what would have been sent.
class _Said implements AnalyticsSink {
  final List<(String, Map<String, Object>)> events = [];

  List<Map<String, Object>> of(String event) => [
    for (final e in events)
      if (e.$1 == event) e.$2,
  ];

  @override
  Future<void> capture(String event, Map<String, Object> properties) async =>
      events.add((event, properties));

  @override
  Future<void> screen(String name) async {}

  @override
  Future<void> identify(String id, Map<String, Object> properties) async {}

  @override
  Future<void> reset() async {}

  @override
  Future<void> register(String key, Object value) async {}

  @override
  Future<void> setCollecting(bool on) async {}

  @override
  Future<void> setPerson(
    Map<String, Object> set,
    Map<String, Object> setOnce,
  ) async {}

  @override
  Future<void> error(
    Object error,
    StackTrace? stack,
    Map<String, Object> properties,
  ) async {}
}

/// The card, [size] large, as the deck and the shelf hold it.
Widget _card(
  AppState app, {
  Size size = const Size(330, 520),
  Locale locale = const Locale('en'),
  double text = 1,
  Brightness theme = Brightness.dark,
  VoidCallback? onAction,
  VoidCallback? onExplore,
}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAstutoTheme(theme),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(disableAnimations: true, textScaler: TextScaler.linear(text)),
      child: Scaffold(
        body: Center(
          child: SizedBox.fromSize(
            size: size,
            child: SixthCard(
              app: app,
              onAction: onAction ?? () {},
              onExplore: onExplore ?? () {},
            ),
          ),
        ),
      ),
    ),
  ),
);

final Finder _course = find.byKey(const ValueKey('sixth-course'));
final Finder _book = find.byKey(const ValueKey('sixth-book'));
final Finder _more = find.byKey(const ValueKey('sixth-more'));
final Finder _path = find.byKey(const ValueKey('sixth-path'));

/// What the card says, whole.
MagicCard _said(WidgetTester tester, Finder at) => tester.widget(at);

void main() {
  setUpAll(loadFonts);

  late _Said said;

  setUp(() {
    Remote.reset();
    CourseProgress.instance.resetForTests();
    said = _Said();
    Analytics.useForTest(said);
  });

  tearDown(() {
    Remote.reset();
    Analytics.useForTest(null);
  });

  group('which evenings', () {
    test('three in seven: the first, the fourth and the sixth, and so on', () {
      expect(kSixthSellNights.fallback, 3);
      expect(
        [
          for (int e = 1; e <= 14; e++)
            if (sixthOffersOn(e, 3)) e,
        ],
        [1, 4, 6, 8, 11, 13],
      );
    });

    test('as many in any seven as the server says, the first evening always '
        'among them, and none at nought', () {
      for (int n = 0; n <= 7; n++) {
        for (int from = 1; from <= 9; from++) {
          expect(
            [for (int e = from; e < from + 7; e++) sixthOffersOn(e, n)]
                .where((offers) => offers),
            hasLength(n),
            reason: '$n in the seven from $from',
          );
        }
        expect(sixthOffersOn(1, n), n > 0);
      }
    });

    test('the others go round: a course, the week\'s book, a course, '
        'Explore', () {
      final List<SixthInvite> week = [
        for (int e = 1; e <= 7; e++)
          if (!sixthOffersOn(e, 3)) sixthInviteOn(e, 3).$1,
      ];
      expect(week, [
        SixthInvite.course,
        SixthInvite.book,
        SixthInvite.course,
        SixthInvite.explore,
      ]);
      // How many came before, so the course is another one each time.
      expect(sixthInviteOn(2, 3).$2, 0);
      expect(sixthInviteOn(5, 3).$2, 2);
      expect(sixthInviteOn(9, 3), (SixthInvite.course, 4));
    });

    test('or in the turn the server sets, any of the three as often as it '
        'likes (sixth.invites)', () {
      List<SixthInvite> turn(Object list) {
        Remote.adopt(
          RemoteConfig.parse(
            jsonEncode({
              'schema': 1,
              'hash': 'invites-${_docs++}',
              'app': {
                'tunables': {'sixth.invites': list},
              },
            }),
          ),
        );
        return [
          for (int e = 1; e <= 12; e++)
            if (!sixthOffersOn(e, 3)) sixthInviteOn(e, 3).$1,
        ];
      }

      expect(turn(['book', 'book', 'explore']).take(6), [
        SixthInvite.book,
        SixthInvite.book,
        SixthInvite.explore,
        SixthInvite.book,
        SixthInvite.book,
        SixthInvite.explore,
      ]);
      expect(turn(['course']).toSet(), {SixthInvite.course});
      // Names nobody knows, or none at all: as built.
      expect(turn(['weather']).take(4), kSixthInvites);
      expect(turn(<String>[]).take(4), kSixthInvites);
    });
  });

  group('the evening\'s number', () {
    test('counted once a day, kept through a relaunch, one more the next '
        'day it is met', () async {
      AppState app = await _on(1, prefs: {});
      expect(app.sixthEvening, 1);
      await app.noteSixthEvening();
      await app.noteSixthEvening();
      expect(app.sixthEvening, 1);
      app = await _on(1);
      expect(app.sixthEvening, 1);
      app = await _on(2);
      expect(app.sixthEvening, 2);
      await app.noteSixthEvening();
      // Four days without the app: the next evening is still the next.
      app = await _on(6);
      expect(app.sixthEvening, 3);
    });

    test('a reader from before it was counted starts from the days they '
        'finished, and goes past the month those are kept for', () async {
      AppState app = await _on(
        40,
        prefs: {
          'knowit.completedDates': [
            for (int d = 10; d < 40; d++) dateKey(_day(d)),
          ],
        },
      );
      expect(app.sixthEvening, 31);
      await app.noteSixthEvening();
      app = await _on(41);
      expect(app.sixthEvening, 32);
    });
  });

  group('the card', () {
    testWidgets('offers Astute+ on the first evening and sells nothing on '
        'the second', (tester) async {
      var opened = 0;
      AppState app = (await tester.runAsync(() => _evening(1)))!;
      await tester.pumpWidget(_card(app, onAction: () => opened++));
      await tester.pump();
      await tester.tap(find.text('Try 14 days free'));
      expect(opened, 1);

      app = (await tester.runAsync(() => _evening(2)))!;
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_card(app, onAction: () => opened++));
      await tester.pump();
      expect(find.byType(MagicCard), findsOneWidget);
      expect(find.text('Try 14 days free'), findsNothing);
      expect(_course, findsOneWidget);
      // The first course begun is free whole: said, before it is. Its title
      // is on its cover, and nowhere else on the card.
      expect(find.text(_en.sixthCourseFree), findsOneWidget);
      expect(find.text(shelfCourses().first.line), findsOneWidget);
      expect(find.text(_en.courseStart), findsOneWidget);
    });

    testWidgets('a course opens on its own page, one of the subjects they '
        'love first', (tester) async {
      final Course loved = shelfCourses().last;
      final AppState app = (await tester.runAsync(
        () => _evening(2, {
          'knowit.loved': [loved.subject.key],
        }),
      ))!;
      await tester.pumpWidget(_card(app));
      await tester.pump();
      final Course first = shelfCourses().firstWhere(
        (c) => c.subject.key == loved.subject.key,
      );
      expect(find.text(first.title), findsWidgets);
      await tester.tap(find.text(_en.courseStart));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(CoursePage), findsOneWidget);
      expect(said.of('sixth card opened'), [
        {'to': 'course', 'evening': 2, 'id': first.id, 'is_plus': false},
      ]);
    });

    testWidgets('the course under way goes on from its next lesson', (
      tester,
    ) async {
      final Course going = shelfCourses()[1];
      CourseProgress.instance.resetForTests([going.lessons.first.id]);
      final AppState app = (await tester.runAsync(() => _evening(2)))!;
      await tester.pumpWidget(_card(app));
      await tester.pump();
      expect(find.text(going.title), findsWidgets);
      expect(find.text(going.lessons[1].title), findsOneWidget);
      expect(
        find.text(_en.lessonsDoneOf(1, going.lessons.length)),
        findsOneWidget,
      );
      expect(find.text(_en.courseContinueLesson(2)), findsOneWidget);
    });

    testWidgets('once the free course is read, another one says what it '
        'teaches, and no longer that it is free', (tester) async {
      final Course read = shelfCourses().first;
      CourseProgress.instance.resetForTests([
        for (final Lesson x in read.lessons) x.id,
      ]);
      final AppState app = (await tester.runAsync(() => _evening(2)))!;
      await tester.pumpWidget(_card(app));
      await tester.pump();
      expect(find.text(_en.sixthCourseFree), findsNothing);
      final Course next = shelfCourses()[1];
      expect(find.text(next.line), findsOneWidget);
      expect(
        find.text(_en.learnCourseDuration(next.lessons.length, next.minutes)),
        findsOneWidget,
      );
      expect(find.text(_en.courseStart), findsOneWidget);
    });

    testWidgets('the third evening is the week\'s free book\'s; the seventh, '
        'where the path is turned off, Explore\'s', (tester) async {
      _server(path: false);
      AppState app = (await tester.runAsync(() => _evening(3)))!;
      await tester.pumpWidget(_card(app));
      await tester.pump();
      expect(_book, findsOneWidget);
      expect(find.text(_en.nudgeBookTitle), findsOneWidget);
      expect(find.text(_en.bookStart), findsOneWidget);

      var explore = 0;
      app = (await tester.runAsync(() => _evening(7)))!;
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_card(app, onExplore: () => explore++));
      await tester.pump();
      expect(_more, findsOneWidget);
      expect(find.text(_en.plusNameCaps), findsNothing);
      await tester.tap(find.text(_en.exploreTodaysBest));
      expect(explore, 1);
      expect(said.of('sixth card opened'), [
        {'to': 'explore', 'evening': 7, 'is_plus': false},
      ]);
    });

    testWidgets('the evening a week is kept says what it earned, whatever '
        'the card is about', (tester) async {
      for (final int evening in const [1, 2, 3, 7]) {
        for (final (Map<String, Object> days, Matcher told) in [
          (_weekKept, findsOneWidget),
          (const <String, Object>{}, findsNothing),
        ]) {
          final AppState app = (await tester.runAsync(
            () => _evening(evening, days),
          ))!;
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(_card(app));
          await tester.pump();
          expect(
            find.text(_en.weekKeptThreeOwn),
            told,
            reason: 'evening $evening',
          );
        }
      }
    });

    testWidgets('the server\'s number: every evening at seven, never at '
        'nought', (tester) async {
      final AppState app = (await tester.runAsync(() => _evening(2)))!;
      _server(nights: 7);
      expect(sixthOffersTonight(app), isTrue);
      _server(nights: 0);
      expect(sixthOffersTonight(app), isFalse);
      expect(
        sixthOffersTonight((await tester.runAsync(() => _evening(1)))!),
        isFalse,
      );
    });

    testWidgets('on Astute+ it sells nothing on any evening', (tester) async {
      final AppState app = (await tester.runAsync(
        () => _evening(1, {'knowit.plus': true}),
      ))!;
      expect(sixthOffersTonight(app), isFalse);
      await tester.pumpWidget(_card(app));
      await tester.pump();
      expect(_path, findsOneWidget);
      expect(find.text(_en.plusNameCaps), findsNothing);
      _server(path: false);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_card(app));
      await tester.pump();
      expect(_more, findsOneWidget);
      expect(find.text(_en.plusNameCaps), findsOneWidget);
    });

    test(
      'never beside Astute+\'s own page, on the evening that has risen on',
      () async {
        final AppState app = await _evening(1);
        expect(sixthOffersTonight(app), isTrue);
        await app.notedFirstWeekOffered();
        expect(sixthOffersTonight(app), isFalse);
      },
    );
  });

  // With the paths the build carries (remote/paths.json): in the tests above
  // the document has none.
  group('the reader\'s path', () {
    // One of the tests' own courses as the first step of its subject's path,
    // beside the paths of the document, of cards alone (plain.dart).
    final Course course = kCourses.first;
    setUp(() {
      final Map<String, Object?> paths = {
        ...plain.parts['paths']! as Map<String, Object?>,
      };
      paths['subjects'] = {
        ...paths['subjects']! as Map<String, Object?>,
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
      };
      Remote.adopt(
        RemoteConfig(
          hash: 'a-course-on-a-path',
          schema: kRemoteSchema,
          parts: {...Remote.embedded.parts, 'paths': paths},
        ),
      );
    });

    /// The name, in English, of the chapter of [path] its reader is in.
    String chapter(AppState app, LearnPath path) =>
        pathWords(PathReader(app).chapterNow(path).title, 'en')!;

    testWidgets('on Astute+, every evening: the step that is next, which it '
        'opens', (tester) async {
      final AppState app = (await tester.runAsync(
        () => _evening(1, {
          'knowit.plus': true,
          'knowit.skills': ['money'],
        }),
      ))!;
      final LearnPath path = skillPath(Skill.of('money')!)!;
      app.followPath(path.id);
      await tester.pumpWidget(_card(app));
      await tester.pump();
      expect(_path, findsOneWidget);
      expect(_more, findsNothing);
      final MagicCard card = _said(tester, _path);
      expect(card.eyebrow, startsWith(_en.skillName('money')));
      expect(card.headline, chapter(app, path));
      await tester.tap(find.text(_en.pathNextStep));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      final PathStep next = path.steps.first;
      expect(said.of('sixth card opened').single, {
        'to': 'path',
        'evening': app.sixthEvening,
        'id': next.id,
        'is_plus': true,
      });
      expect(said.of('path step opened').single['from'], 'sixth card');
      if (next case CardsStep(:final cards)) {
        final DeckViewerScreen deck = tester.widget(
          find.byType(DeckViewerScreen),
        );
        expect(deck.deck, cards);
        expect((deck.end! as PathStepEnd).home, isFalse);
      }
    });

    testWidgets('a step done, it says the next', (tester) async {
      final AppState app = (await tester.runAsync(
        () => _evening(1, {'knowit.plus': true}),
      ))!;
      final LearnPath path = everySubjectPath().firstWhere(
        (p) =>
            p.steps.length > 2 && p.steps.take(2).every((s) => s is CardsStep),
      );
      app.followPath(path.id);
      final CardsStep first = path.steps.first as CardsStep;
      await tester.pumpWidget(_card(app));
      await tester.pump();
      expect(
        _said(tester, _path).line,
        contains(_en.themeOf(first.path.genre)),
      );
      app.seenIds.addAll(first.cards.map((p) => p.id));
      app.markPaths({'done:${first.id}': '1'});
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_card(app));
      await tester.pump();
      final CardsStep second = path.steps.elementAt(1) as CardsStep;
      expect(
        _said(tester, _path).line,
        contains(_en.themeOf(second.path.genre)),
      );
    });

    testWidgets('before any is taken up, those of what they want to learn, a '
        'day each', (tester) async {
      final Set<String> said = {};
      for (int n = 0; n < 6; n++) {
        final AppState app = (await tester.runAsync(
          () => _on(
            n,
            prefs: {
              'knowit.plus': true,
              'knowit.skills': ['money', 'talk'],
            },
          ),
        ))!;
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(_card(app));
        await tester.pump();
        said.add(_said(tester, _path).eyebrow);
      }
      expect(said.length, greaterThan(2));
    });

    testWidgets('on the free plan, the evening that was Explore\'s, and only '
        'a step that is free', (tester) async {
      AppState app = (await tester.runAsync(() => _evening(7)))!;
      final LearnPath path = everySubjectPath().firstWhere(
        (p) =>
            p.steps.length > 1 && p.steps.take(2).every((s) => s is CardsStep),
      );
      app.followPath(path.id);
      await tester.pumpWidget(_card(app));
      await tester.pump();
      expect(_path, findsOneWidget);
      expect(_said(tester, _path).headline, chapter(app, path));
      expect(_said(tester, _path).line, endsWith(_en.pathFreeTag));

      // Its free step done, what comes next is Astute+'s: the card gives
      // another path's, open to them, never this one's lock.
      final CardsStep first = path.steps.first as CardsStep;
      app.seenIds.addAll(first.cards.map((p) => p.id));
      app.markPaths({'done:${first.id}': '1'});
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_card(app));
      await tester.pump();
      expect(PathReader(app).isLocked(path, path.steps.elementAt(1)), isTrue);
      expect(
        _said(tester, _path).eyebrowShort,
        isNot(_en.subjectOf(kTopics[path.name]!.name)),
      );

      // The other evenings keep their course and their book.
      for (final (int evening, Finder face) in [(2, _course), (3, _book)]) {
        app = (await tester.runAsync(() => _evening(evening)))!;
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(_card(app));
        await tester.pump();
        expect(face, findsOneWidget, reason: 'evening $evening');
      }
    });

    testWidgets('the server can put Explore back', (tester) async {
      Remote.adopt(
        RemoteConfig(
          hash: 'no-path-after-five',
          schema: kRemoteSchema,
          parts: {
            ...Remote.embedded.parts,
            'app': {
              'flags': {'sixth.path': false},
            },
          },
        ),
      );
      for (final bool plus in const [true, false]) {
        final AppState app = (await tester.runAsync(
          () => _evening(7, {'knowit.plus': plus}),
        ))!;
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(_card(app));
        await tester.pump();
        expect(_path, findsNothing);
        expect(_more, findsOneWidget);
      }
    });

    for (final (Size box, double text) in const [
      (Size(268, 330), 1.0),
      (Size(339, 475), 1.0),
      (Size(268, 330), 2.0),
    ]) {
      testWidgets('whole in a ${box.width.round()} by ${box.height.round()} '
          'card, the text at $text, in every language', (tester) async {
        // One that begins with cards, and one at each other kind of step.
        final List<LearnPath> paths = [
          everySkillPath().first,
          subjectPath(course.subject.key)!,
          everySubjectPath().firstWhere(
            (p) => p.chapters.first.steps.last is CheckStep,
          ),
        ];
        for (final (int i, LearnPath path) in paths.indexed) {
          final AppState app = (await tester.runAsync(
            () => _evening(1, {'knowit.plus': true}),
          ))!;
          app.followPath(path.id);
          final PathStep to = switch (i) {
            0 => path.steps.first,
            1 => path.steps.firstWhere((s) => s is LessonsStep),
            _ => path.chapters.first.steps.last,
          };
          for (final PathStep s in path.steps.takeWhile((s) => s != to)) {
            if (s is CardsStep) {
              app.seenIds.addAll(s.cards.map((p) => p.id));
              app.markPaths({'done:${s.id}': '1'});
            }
            if (s is CheckStep) app.markPaths({'check:${s.id}': '5/5'});
          }
          for (final Locale locale in AppLocalizations.supportedLocales) {
            await tester.pumpWidget(const SizedBox());
            await tester.pumpWidget(
              _card(app, size: box, locale: locale, text: text),
            );
            await tester.pump();
            final String where = '${path.id}, ${locale.languageCode}';
            expect(tester.takeException(), isNull, reason: where);
            expect(_path, findsOneWidget, reason: where);
            final Rect card = tester.getRect(find.byType(MagicCard));
            final Rect button = tester.getRect(
              find.text(lookupAppLocalizations(locale).pathNextStep),
            );
            expect(
              button.bottom,
              lessThanOrEqualTo(card.bottom),
              reason: where,
            );
          }
        }
      });
    }
  });

  group('whole', () {
    for (final (Size box, double text) in const [
      (Size(268, 330), 1.0),
      (Size(300, 380), 1.0),
      (Size(339, 475), 1.0),
      (Size(268, 330), 2.0),
      (Size(339, 475), 2.0),
    ]) {
      testWidgets('each face in a ${box.width.round()} by '
          '${box.height.round()} card, the text at $text, in every '
          'language', (tester) async {
        for (final (int evening, bool week) in const [
          (2, false),
          (3, false),
          (7, false),
          (2, true),
          (7, true),
        ]) {
          final AppState app = (await tester.runAsync(
            () => _evening(evening, week ? _weekKept : const {}),
          ))!;
          // The seventh as it is with the path turned off: the path's own
          // face is held above.
          _server(path: evening != 7);
          for (final Locale locale in AppLocalizations.supportedLocales) {
            await tester.pumpWidget(const SizedBox());
            await tester.pumpWidget(
              _card(app, size: box, locale: locale, text: text),
            );
            await tester.pump();
            final String where =
                '${locale.languageCode}, evening $evening'
                '${week ? ', a week kept' : ''}';
            expect(tester.takeException(), isNull, reason: where);
            final Rect card = tester.getRect(find.byType(MagicCard));
            final AppLocalizations l = lookupAppLocalizations(locale);
            final Rect button = tester.getRect(
              find.text(switch (evening) {
                2 => l.courseStart,
                3 => l.bookStart,
                _ => l.exploreTodaysBest,
              }),
            );
            expect(
              button.bottom,
              lessThanOrEqualTo(card.bottom),
              reason: where,
            );
          }
        }
      });
    }
  });
}
