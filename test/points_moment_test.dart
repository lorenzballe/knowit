// The day's points, told as the shelf lands on the days after the first
// (lib/widgets/points_moment.dart, `points.moment`): the streak and the
// points over the shelf, with confetti in the day's colours inside the
// capsule and never over a word, gone in about two seconds; once a day, never on the first day (the celebration tells
// it), never on opening the app onto a finished day, and not with the
// switch off. Never a screen of its own and never in the way of a touch:
// the evening's own moments — the reminder sheet, a level reached, the
// week's streak — rise when they always rose, over it, and it lets go,
// never to come back; nothing rises twice. For a reader who asked for less
// motion nothing moves.
//
//   flutter test test/points_moment_test.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/analytics.dart';
import 'package:astuto/data/daily.dart' show dealDay;
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/debug_flags.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/main.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/profile_screen.dart';
import 'package:astuto/screens/today_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/push.dart';
import 'package:astuto/widgets/confetti.dart';
import 'package:astuto/widgets/first_day.dart';
import 'package:astuto/widgets/level_up.dart';
import 'package:astuto/widgets/pill_card_stack.dart';
import 'package:astuto/widgets/points_moment.dart';
import 'package:astuto/widgets/skill_score.dart' show scoreBookOf;
import 'package:astuto/widgets/streak_moment.dart';

import 'explore/core_harness.dart' show loadFonts;

/// The system's notification prompt, there to be put.
class _Asker extends Push {
  @override
  bool get canAsk => true;

  @override
  Future<String?> ask() async => 'token-a';

  @override
  Future<String?> refresh() async => null;
}

int _docs = 0;

/// The server's document, with [flags].
void _serverSays({Map<String, Object?> flags = const {}}) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'points-${_docs++}',
      'app': {'flags': flags},
      'strings': <String, Object?>{},
      'explore': null,
      'looks': null,
    }),
  ),
);

String _day(int back) {
  final DateTime now = DateTime.now();
  return dateKey(DateTime(now.year, now.month, now.day - back));
}

/// Answers given today on [n] graded cards of middling difficulty outside
/// today's five, all right.
String _rightToday(int n) {
  final Set<String> five = {
    for (final Pill p in dealDay(date: DateTime.now()).cards) p.id,
  };
  final List<Pill> cards = PillBank.cards
      .where((p) => p.isGraded && p.difficulty == Difficulty.medium)
      .where((p) => !five.contains(p.id))
      .take(n)
      .toList();
  return jsonEncode([
    for (final Pill p in cards) {'c': 70, 'k': true, 'p': p.id, 'd': _day(0)},
  ]);
}

/// A reader on the free plan, [days] days read in a row before today,
/// three answers right today; the asks of a finished day already put, and
/// the levels told, unless the test says otherwise.
Map<String, Object> _back({
  int days = 1,
  bool asked = true,
  bool levelsTold = true,
  int right = 3,
}) => {
  'knowit.onboarded': true,
  'knowit.plus': false,
  'knowit.streak': days,
  'knowit.bestStreak': days,
  'knowit.lastCompletionDate': _day(1),
  'knowit.completedDates': [for (int d = days; d >= 1; d--) _day(d)],
  'knowit.judgements': _rightToday(right),
  if (asked) ...{
    'knowit.pushAsked': true,
    'knowit.accountOffered': true,
    'knowit.widgetAsked': true,
    'knowit.locationPermission': 'denied',
    'knowit.placeAsks': 2,
    'knowit.reviewAsks': 1,
    'knowit.reviewAskedOn': _day(2),
  },
  if (levelsTold) 'knowit.levelTold': 99,
};

Future<void> _settle(WidgetTester tester, [int frames = 10]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Throws the card on top of the deck, from its question.
Future<void> _throw(WidgetTester tester) async {
  final Rect deck = tester.getRect(find.byType(PillCardStack));
  await tester.flingFrom(
    Offset(deck.center.dx, deck.top + 90),
    const Offset(-320, 0),
    900,
  );
  await _settle(tester);
}

/// The day's five, then the card after them: the shelf lands.
Future<void> _finishDay(WidgetTester tester) async {
  for (var i = 0; i < kPillsPerDay; i++) {
    await _throw(tester);
  }
  expect(find.byKey(const ValueKey('magic-card')), findsOneWidget);
  final Rect deck = tester.getRect(find.byType(PillCardStack));
  await tester.flingFrom(
    Offset(deck.center.dx, deck.top + 90),
    const Offset(-320, 0),
    900,
  );
}

/// Frames a twentieth of a second apart until [what] is there, at most
/// [within]; how long that took, in milliseconds, or null if it never came.
Future<int?> _until(
  WidgetTester tester,
  Finder what, {
  Duration within = const Duration(seconds: 4),
}) async {
  int waited = 0;
  while (waited <= within.inMilliseconds) {
    if (what.evaluate().isNotEmpty) return waited;
    await tester.pump(const Duration(milliseconds: 50));
    waited += 50;
  }
  return null;
}

/// The home-screen widgets' channel, answered as a phone with none placed.
void _noWidgets(WidgetTester tester) {
  const channel = MethodChannel('astut/widget');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    channel,
    (call) async => call.method == 'installed' ? const <Object?>[] : null,
  );
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
}

/// The app's state, read off the tabs, which may be under a pushed screen.
AppState _appOf(WidgetTester tester) => tester
    .widget<AstutoShell>(find.byType(AstutoShell, skipOffstage: false))
    .app;

final Finder _moment = find.byKey(const ValueKey('points-moment'));
final Finder _capsule = find.byKey(const ValueKey('points-moment-capsule'));
final Finder _sheet = find.byKey(const ValueKey('reminder-ask'));

/// The points as the capsule says them now.
String _figure(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(
        of: _capsule,
        matching: find.byKey(const ValueKey('points-moment-figure')),
      ),
    )
    .data!;

ConfettiPainter _confetti(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(
              find.byKey(const ValueKey('points-moment-confetti')),
            )
            .painter!
        as ConfettiPainter;

void main() {
  setUpAll(loadFonts);

  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(402, 874) * 3;
    view.devicePixelRatio = 3;
    Remote.reset();
    Push.useForTest(_Asker());
    Analytics.useForTest(null);
  });

  tearDown(() {
    final dispatcher = TestWidgetsFlutterBinding.instance.platformDispatcher;
    dispatcher.views.first.reset();
    dispatcher.clearAccessibilityFeaturesTestValue();
    Push.useForTest(Push());
    Remote.reset();
  });

  group('when', () {
    testWidgets('as the shelf lands on a day after the first: the streak and '
        'the points over the shelf, in the way of nothing, and gone in '
        'about two seconds', (tester) async {
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues(_back());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _finishDay(tester);
      final int? came = await _until(tester, _moment);
      expect(came, isNotNull);
      expect(came!, lessThan(500), reason: 'as the shelf lands');
      final AppState app = _appOf(tester);
      final int points = scoreBookOf(app).overall.today;
      expect(points, greaterThan(0));
      // Open, the confetti thrown, the points counted.
      await tester.pump(const Duration(milliseconds: 1100));
      expect(_figure(tester), '+$points');
      expect(
        find.descendant(of: _capsule, matching: find.text('2')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _capsule, matching: find.text('DAYS IN A ROW')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _capsule, matching: find.text('ASTUTE SCORE')),
        findsOneWidget,
      );
      // The confetti inside the capsule, at its two ends, and never behind
      // its words, at any moment of its flight; nothing of it on the shelf.
      final ConfettiPainter thrown = _confetti(tester);
      expect(thrown.pieces, isNotEmpty);
      final Rect capsule = tester.getRect(_capsule);
      final Rect words = tester
          .getRect(find.byKey(const ValueKey('points-moment-streak')))
          .expandToInclude(
            tester.getRect(find.byKey(const ValueKey('points-moment-points'))),
          );
      final Offset origin = tester.getTopLeft(
        find.byKey(const ValueKey('points-moment-confetti')),
      );
      // Inside its hairline.
      expect(
        tester.getRect(find.byKey(const ValueKey('points-moment-confetti'))),
        capsule.deflate(1),
      );
      int seen = 0;
      for (double at = 0; at <= 2; at += 0.04) {
        final ConfettiPainter then = ConfettiPainter(
          pieces: thrown.pieces,
          t: at,
        );
        for (final ConfettiPiece q in thrown.pieces) {
          final shown = then.shown(q);
          if (shown.opacity <= 0) continue;
          seen++;
          final Offset on = shown.at + origin;
          expect(
            on.dx < words.left || on.dx > words.right,
            isTrue,
            reason: 'clear of the words at $at: $on, $words',
          );
        }
      }
      expect(seen, greaterThan(300), reason: 'seen, and plenty of it');
      // Not a screen: Today is still the one in front, and the shelf's own
      // head answers a touch through it.
      expect(
        ModalRoute.of(tester.element(find.byType(TodayScreen)))!.isCurrent,
        isTrue,
      );
      final Finder share = find.byKey(const ValueKey('shelf-share-day'));
      final Rect under = tester.getRect(share);
      expect(
        tester.getRect(_capsule).overlaps(under),
        isTrue,
        reason: 'over the head',
      );
      expect(
        tester
            .hitTestOnBinding(under.center)
            .path
            .any((e) => e.target == tester.renderObject(share)),
        isTrue,
      );
      // Gone in about two seconds.
      await tester.pump(const Duration(milliseconds: 1400));
      await tester.pump();
      expect(_moment, findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('once a day: not after a tab and back, nor on opening the app '
        'onto the finished day', (tester) async {
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues(_back());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _finishDay(tester);
      expect(await _until(tester, _moment), isNotNull);
      await _settle(tester, 30);
      expect(_moment, findsNothing);
      expect(pointsMomentDue(_appOf(tester)), isFalse);
      await tester.tap(find.byKey(const ValueKey('tab-Explore')));
      await _settle(tester, 20);
      await tester.tap(find.byKey(const ValueKey('tab-Today')));
      expect(await _until(tester, _moment), isNull);
      // The app opened again onto the day it finished.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      expect(find.byType(PillCardStack), findsNothing, reason: 'the shelf');
      expect(await _until(tester, _moment), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('never on the first day: the celebration tells it, and the '
        'shelf after it tells nothing', (tester) async {
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues({
        'knowit.onboarded': true,
        'knowit.plus': false,
        'knowit.judgements': _rightToday(3),
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      for (var i = 0; i < kPillsPerDay; i++) {
        await _throw(tester);
      }
      expect(find.byType(FirstDayScreen), findsOneWidget);
      expect(_moment, findsNothing);
      await tester.tap(find.byKey(const ValueKey('first-day-close')));
      await _settle(tester);
      await _throw(tester);
      expect(find.byType(PillCardStack), findsNothing, reason: 'the shelf');
      expect(await _until(tester, _moment), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('not with the switch off', (tester) async {
      _noWidgets(tester);
      _serverSays(flags: {'points.moment': false});
      SharedPreferences.setMockInitialValues(_back());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      expect(_appOf(tester).pointsMomentOn, isFalse);
      await _finishDay(tester);
      expect(await _until(tester, _moment), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('the evening around it', () {
    /// How long after the shelf lands [what] rises, with the moment on or
    /// off.
    Future<int?> risesAfter(
      WidgetTester tester,
      Map<String, Object> prefs,
      Finder what, {
      required bool on,
    }) async {
      _noWidgets(tester);
      Remote.reset();
      _serverSays(flags: {'points.moment': on});
      SharedPreferences.setMockInitialValues(prefs);
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _finishDay(tester);
      return _until(tester, what, within: const Duration(seconds: 5));
    }

    testWidgets('the reminder sheet rises when it always rose, over it; it '
        'lets go, and does not come back once the sheet is answered', (
      tester,
    ) async {
      final Map<String, Object> prefs = _back(asked: false);
      final int? without = await risesAfter(tester, prefs, _sheet, on: false);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      final int? withIt = await risesAfter(tester, prefs, _sheet, on: true);
      expect(without, isNotNull);
      expect(withIt, without, reason: 'nothing waits for it');
      // Under the sheet it has let go, rather than show through it.
      await tester.pump(const Duration(milliseconds: 400));
      expect(_sheet, findsOneWidget);
      expect(_moment, findsNothing);
      await tester.tap(find.byKey(const ValueKey('reminder-not-now')));
      await _settle(tester, 20);
      expect(_sheet, findsNothing);
      expect(_moment, findsNothing, reason: 'never twice');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a level reached rises when it always rose, over it; it lets '
        'go, and is not seen again once the level has gone', (tester) async {
      final Map<String, Object> prefs = _back(levelsTold: false, right: 12);
      final Finder level = find.byType(LevelUpScreen);
      final int? without = await risesAfter(tester, prefs, level, on: false);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      final int? withIt = await risesAfter(tester, prefs, level, on: true);
      expect(without, isNotNull);
      expect(withIt, without, reason: 'nothing waits for it');
      await tester.pump(const Duration(milliseconds: 400));
      expect(_moment, findsNothing, reason: 'never under it');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('level-up-close')));
      await _settle(tester, 30);
      expect(level, findsNothing);
      expect(_moment, findsNothing, reason: 'never after it');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the week\'s streak rises when it always rose, over it, and '
        'the moment is not seen again', (tester) async {
      final Map<String, Object> prefs = _back(days: 6);
      final Finder week = find.byType(StreakMomentScreen);
      final int? without = await risesAfter(tester, prefs, week, on: false);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      final int? withIt = await risesAfter(tester, prefs, week, on: true);
      expect(without, isNotNull);
      expect(withIt, without, reason: 'nothing waits for it');
      await tester.pump(const Duration(milliseconds: 400));
      expect(_moment, findsNothing);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(200, 600));
      await _settle(tester, 30);
      expect(week, findsNothing);
      expect(_moment, findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('the moment', () {
    testWidgets('for a reader who asked for less motion nothing moves: the '
        'capsule there at once and still, the confetti lying still at its '
        'two ends, clear of its words, and both gone together', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues(_back());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _finishDay(tester);
      expect(await _until(tester, _moment), isNotNull);
      await tester.pump();
      final Rect first = tester.getRect(_capsule);
      final ConfettiPainter lying = _confetti(tester);
      expect(lying.still, isTrue);
      expect(lying.pieces, isNotEmpty);
      // Where the confetti is painted from, on the screen; inside the
      // capsule, at its ends, never on its words.
      final Offset origin = tester.getTopLeft(
        find.byKey(const ValueKey('points-moment-confetti')),
      );
      final Rect words = tester
          .getRect(find.byKey(const ValueKey('points-moment-streak')))
          .expandToInclude(
            tester.getRect(find.byKey(const ValueKey('points-moment-points'))),
          );
      for (final ConfettiPiece q in lying.pieces) {
        final Offset on = q.start + origin;
        expect(first.contains(on), isTrue, reason: 'inside it: $on');
        expect(words.inflate(2).contains(on), isFalse, reason: 'not on $on');
      }
      final AppState app = _appOf(tester);
      final String points = '+${scoreBookOf(app).overall.today}';
      expect(_figure(tester), points, reason: 'whole at once');
      await tester.pump(const Duration(milliseconds: 900));
      expect(tester.getRect(_capsule), first);
      expect(identical(_confetti(tester).pieces, lying.pieces), isTrue);
      expect(_confetti(tester).still, isTrue);
      // As long as it lasts with motion, then gone at once.
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pump();
      expect(_moment, findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('shown from the developer tools with a sample day, over the '
        'profile, and gone on its own', (tester) async {
      final bool tools = debugToolsOn;
      addTearDown(() => debugToolsOn = tools);
      debugToolsOn = true;
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues(_back());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('tab-Profile')));
      await _settle(tester);
      final Finder list = find
          .descendant(
            of: find.byType(ProfileScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      final Finder show = find.byKey(const ValueKey('debug-points-moment'));
      await tester.scrollUntilVisible(show, 400, scrollable: list);
      await _settle(tester);
      await tester.tap(show);
      // The frame it is put on, then the time it takes to count.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1100));
      expect(
        find.byKey(const ValueKey('points-moment-preview')),
        findsOneWidget,
      );
      expect(_figure(tester), '+23');
      await _settle(tester, 20);
      expect(find.byKey(const ValueKey('points-moment-preview')), findsNothing);
      expect(find.byType(ProfileScreen), findsOneWidget);
      // A preview is only looked at: today's points are still to be told.
      expect(pointsMomentDue(_appOf(tester)), isTrue);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('with nothing added to the score, the streak alone', (
      tester,
    ) async {
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues({
        ..._back(),
        'knowit.judgements': '[]',
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _finishDay(tester);
      expect(await _until(tester, _moment), isNotNull);
      await tester.pump(const Duration(milliseconds: 700));
      expect(
        find.byKey(const ValueKey('points-moment-streak')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('points-moment-points')), findsNothing);
      await _settle(tester, 30);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('whole on the 320 × 568 phone, in every language, at 1.6 × '
        'text in German, and its confetti opening inside it', (tester) async {
      tester.view.physicalSize = const Size(320, 568) * 3;
      tester.view.devicePixelRatio = 3;
      const PointsTold told = PointsTold(
        points: 1284,
        streak: 365,
        colours: [Color(0xFF00D451), Color(0xFFFF2D5F)],
        seed: 7,
      );
      for (final (String language, double text) in [
        ('de', 1.6),
        for (final Locale l in AppLocalizations.supportedLocales)
          (l.languageCode, 1.0),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(language),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(text)),
                child: Scaffold(
                  body: PointsMoment(told: told, onDone: () {}),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 800));
        expect(tester.takeException(), isNull, reason: '$language at $text');
        final Rect capsule = tester.getRect(_capsule);
        expect(capsule.left, greaterThanOrEqualTo(0));
        expect(capsule.right, lessThanOrEqualTo(320));
        // However little room the words leave at its ends (on this phone,
        // in German, Spanish or Portuguese, hardly any), the confetti opens
        // there, inside it, rather than flying out past it: thrown as hard
        // as at a wide end, a tenth of what is drawn of it would be in the
        // capsule; thrown for the room there, about half or more is.
        final ConfettiPainter thrown = _confetti(tester);
        final Offset origin = tester.getTopLeft(
          find.byKey(const ValueKey('points-moment-confetti')),
        );
        int drawn = 0, inside = 0;
        for (double at = 0; at <= 2; at += 0.04) {
          final ConfettiPainter then = ConfettiPainter(
            pieces: thrown.pieces,
            t: at,
          );
          for (final ConfettiPiece q in thrown.pieces) {
            final shown = then.shown(q);
            if (shown.opacity <= 0) continue;
            drawn++;
            if (capsule.deflate(4).contains(shown.at + origin)) inside++;
          }
        }
        expect(drawn, greaterThan(1000), reason: language);
        if (text == 1) {
          expect(inside, greaterThan(drawn * 0.45), reason: language);
        }
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpWidget(const SizedBox());
      }
    });
  });
}
