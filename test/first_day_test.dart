// The end of a reader's first day, celebrated (lib/widgets/first_day.dart):
// a screen of its own right after the fifth card, on the first finished day
// and never again; its numbers — the streak, the points the day earned, how
// sure against how right, with and without the cards' how-sure question,
// and what that says of the reader; the ring of the day's five in their
// colours, the confetti thrown from it once as it closes and gone, and for
// a reader who asked for less motion lying still; tomorrow's first subject,
// as the shelf names it;
// "Remind me tomorrow", which asks the reminder down the shell's own road,
// once, the shell asking nothing more that evening; Today's challenge, on
// Explore; the card after
// the fifth after it, never before, and none on Astute+; a level reached
// waiting for another evening; a friend's week after it, never over it; the
// developer tools' look that puts the end back as it was; and the screen
// whole on the smallest phone at a large text size, at night and on paper.
//
//   flutter test test/first_day_test.dart
import 'dart:async' show unawaited;
import 'dart:convert';
import 'dart:io' show File, Platform;
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/analytics.dart';
import 'package:astuto/data/daily.dart' show dealDay;
import 'package:astuto/data/levels.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/data/skills.dart' show Skill;
import 'package:astuto/debug_flags.dart';
import 'package:astuto/explore/blocks/core/your_day_block.dart'
    show kStreakOrange;
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/main.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/explore_screen.dart';
import 'package:astuto/screens/purchase_success_screen.dart';
import 'package:astuto/screens/tune_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/debug_looks.dart';
import 'package:astuto/state/personal_answers.dart';
import 'package:astuto/sync/invite.dart';
import 'package:astuto/sync/push.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/confetti.dart';
import 'package:astuto/widgets/first_day.dart';
import 'package:astuto/widgets/level_up.dart';
import 'package:astuto/widgets/pill_card_stack.dart';
import 'package:astuto/widgets/profile_tip.dart';
import 'package:astuto/widgets/skill_score.dart' show scoreBookOf;

import 'explore/core_harness.dart' show loadFonts, readyApp;

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _it = lookupAppLocalizations(const Locale('it'));

/// The system's notification prompt, there to be put, counted, and
/// answered yes.
class _Asker extends Push {
  int asked = 0;

  @override
  bool get canAsk => true;

  @override
  Future<String?> ask() async {
    asked++;
    return 'token-a';
  }

  @override
  Future<String?> refresh() async => null;
}

/// What the app said, kept.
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

/// The server, as invite.ts answers for a friend whose code waits on the
/// first day: the week given once the day is read.
class _InviteServer implements InviteServer {
  String redeemState = 'waiting';
  DateTime? until;
  bool givenNow = false;

  @override
  Future<Object?> state({required bool make}) async {
    final bool given = givenNow;
    givenNow = false;
    return {
      'code': null,
      'weeks': 0,
      'cap': 8,
      'friends': 0,
      'redeem': redeemState,
      'until': ?until?.millisecondsSinceEpoch,
      if (given) 'granted': true,
    };
  }

  @override
  Future<Object?> redeem(String code) async => {'state': 'waiting'};
}

int _docs = 0;

/// The server's document: the reminder sheet's experiment on the first
/// evening, as the server has it now (remote/app.json), and [flags].
void _serverSays({
  bool firstDayAsk = true,
  Map<String, Object?> flags = const {},
}) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'first-day-${_docs++}',
      'app': {
        'flags': flags,
        'experiments': {
          if (firstDayAsk)
            'push.firstAsk': {
              'variants': ['firstDay'],
            },
        },
      },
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

/// An install past the first run, on the free plan, with nothing finished.
Map<String, Object> _installed({bool plus = false}) => {
  'knowit.onboarded': true,
  'knowit.plus': plus,
};

/// A reader back for a second day: yesterday's five were read.
Map<String, Object> _readYesterday() => {
  'knowit.streak': 1,
  'knowit.bestStreak': 1,
  'knowit.lastCompletionDate': _day(1),
  'knowit.completedDates': [_day(1)],
};

/// Today's five, as the day deals them, dealt.
Map<String, Object> _five() => {
  'knowit.todayDate': _day(0),
  'knowit.todayDeckIds': dealDay(date: DateTime.now()).cards
      .take(kPillsPerDay)
      .map((p) => p.id)
      .toList(),
};

/// Judgements as kept, today: on each of [cards], right as [right] says,
/// said [sure] sure where given.
String _said(List<Pill> cards, List<bool> right, {List<int?>? sure}) =>
    jsonEncode([
      for (var i = 0; i < cards.length; i++)
        {'c': sure?[i], 'k': right[i], 'p': cards[i].id, 'd': _day(0)},
    ]);

/// Graded cards of the bank, [n] of them, of [difficulty] when given, none
/// of them in today's five.
List<Pill> _graded(int n, {Difficulty? difficulty}) {
  final Set<String> today = {
    for (final Pill p in dealDay(date: DateTime.now()).cards) p.id,
  };
  return PillBank.cards
      .where((p) => p.isGraded && !today.contains(p.id))
      .where((p) => difficulty == null || p.difficulty == difficulty)
      .take(n)
      .toList();
}

Future<void> _settle(WidgetTester tester, [int frames = 10]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Long enough for a sheet's beat and its rise, frame by frame.
Future<void> _wait(WidgetTester tester, {int seconds = 3}) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await _settle(tester);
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

/// The day's five, thrown one after another.
Future<void> _readFive(WidgetTester tester) async {
  for (var i = 0; i < kPillsPerDay; i++) {
    await _throw(tester);
  }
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

final Finder _celebration = find.byType(FirstDayScreen);
final Finder _sheet = find.byKey(const ValueKey('reminder-ask'));
final Finder _offer = find.byKey(const ValueKey('magic-card'));
final Finder _remind = find.byKey(const ValueKey('first-day-remind'));
final Finder _challenge = find.byKey(const ValueKey('first-day-challenge'));
final Finder _close = find.byKey(const ValueKey('first-day-close'));

/// Explore's own list, the one that scrolls down the page.
ScrollPosition _exploreList(WidgetTester tester) => tester
    .stateList<ScrollableState>(
      find.descendant(
        of: find.byType(ExploreScreen),
        matching: find.byType(Scrollable),
      ),
    )
    .firstWhere((s) => s.position.axis == Axis.vertical)
    .position;

/// [child] in the app's own theme and language, as the screen is drawn.
Widget _host(Widget child, {String language = 'en', bool dark = true}) =>
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(dark ? Brightness.dark : Brightness.light),
      debugShowCheckedModeBanner: false,
      home: child,
    );

/// The screen's own words, as drawn: a [Text], or the one inside the
/// lines broken evenly (BalancedText).
String _textOf(WidgetTester tester, String key) {
  final Finder at = find.byKey(ValueKey(key));
  final Widget widget = tester.widget(at);
  if (widget is Text) return widget.data!;
  return tester
      .widget<Text>(find.descendant(of: at, matching: find.byType(Text)))
      .data!;
}

/// The question of tomorrow's card as a screen reader hears it: the card is
/// a picture of itself, or its words.
String _tomorrowOn(WidgetTester tester) => tester
    .widget<Semantics>(find.byKey(const ValueKey('first-day-tomorrow-card')))
    .properties
    .label!;

/// The confetti as it is painted now.
ConfettiPainter _confetti(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(
              find.byKey(const ValueKey('first-day-confetti')),
            )
            .painter!
        as ConfettiPainter;

void main() {
  setUpAll(loadFonts);

  late _Asker asker;
  late _Said said;

  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(402, 874) * 3;
    view.devicePixelRatio = 3;
    Remote.reset();
    asker = _Asker();
    Push.useForTest(asker);
    said = _Said();
    Analytics.useForTest(said);
  });

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset();
    Push.useForTest(Push());
    Analytics.useForTest(null);
    Remote.reset();
    DebugLooks.reset();
  });

  group('when', () {
    test('the first day finished, never one with a day finished before it, '
        'never twice, and not as before', () async {
      final AppState first = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
        'knowit.lastCompletionDate': _day(0),
        'knowit.completedDates': [_day(0)],
      });
      expect(firstDayDue(first), isTrue);

      // The frame before the day's close is written down is the first day
      // all the same.
      final AppState closing = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
      });
      expect(firstDayDue(closing), isTrue);

      final AppState second = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
        'knowit.lastCompletionDate': _day(0),
        'knowit.completedDates': [_day(1), _day(0)],
      });
      expect(firstDayDue(second), isFalse);

      // A day finished weeks ago, with days missed since, is a day before.
      final AppState back = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
        'knowit.lastCompletionDate': _day(0),
        'knowit.completedDates': [_day(20), _day(0)],
      });
      expect(firstDayDue(back), isFalse);

      // Not while the five are being read.
      final AppState reading = await readyApp({
        ..._five(),
        'knowit.todayIndex': 3,
      });
      expect(firstDayDue(reading), isFalse);

      await first.notedFirstDayCelebrated();
      expect(first.celebratedToday, isTrue);
      expect(firstDayDue(first), isFalse, reason: 'once');

      // As before, from the developer tools.
      final AppState again = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
      });
      final bool tools = debugToolsOn;
      addTearDown(() => debugToolsOn = tools);
      debugToolsOn = true;
      DebugLooks.firstDayEnd.value = FirstDayEndLook.asBefore;
      expect(firstDayDue(again), isFalse);
      DebugLooks.firstDayEnd.value = FirstDayEndLook.celebration;
      expect(firstDayDue(again), isTrue);
      // A look kept on a phone is never read by a build without the tools.
      DebugLooks.firstDayEnd.value = FirstDayEndLook.asBefore;
      debugToolsOn = false;
      expect(firstDayDue(again), isTrue);
    });

    testWidgets('it rises right after the fifth card of the first day, over '
        'the card that offers Astute+, which comes after it', (tester) async {
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      for (var i = 0; i < kPillsPerDay - 1; i++) {
        await _throw(tester);
      }
      expect(_celebration, findsNothing, reason: 'not during the five');
      await _throw(tester);
      await _settle(tester);

      expect(_celebration, findsOneWidget);
      expect(_appOf(tester).dayClosed, isTrue);
      expect(_appOf(tester).firstDayCelebratedOn, _day(0));
      // The offer is on the table under it, unseen until it goes.
      expect(_offer, findsNothing);
      expect(
        find.byKey(const ValueKey('magic-card'), skipOffstage: false),
        findsOneWidget,
      );
      expect(find.text(_en.firstDayTitle), findsOneWidget);
      expect(said.of('first day shown'), hasLength(1));

      await tester.tap(_close);
      await _settle(tester);
      expect(_celebration, findsNothing);
      expect(_offer, findsOneWidget, reason: 'the offer comes next');
      expect(said.of('first day closed').single['left_by'], 'close');

      // Thrown, the shelf; and nothing rises again.
      await _throw(tester);
      expect(find.byType(PillCardStack), findsNothing);
      await _wait(tester, seconds: 4);
      expect(_celebration, findsNothing);
      expect(said.of('first day shown'), hasLength(1));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('never on day two', (tester) async {
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        ..._readYesterday(),
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _readFive(tester);
      await _wait(tester);
      expect(_celebration, findsNothing);
      expect(_offer, findsOneWidget, reason: 'the offer at once, as ever');
      expect(said.of('first day shown'), isEmpty);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('never on opening the app onto a first day already finished', (
      tester,
    ) async {
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        'knowit.todayDate': _day(0),
        'knowit.todayDeckIds': dealDay(date: DateTime.now()).cards
            .map((p) => p.id)
            .toList(),
        'knowit.todayIndex': kPillsPerDay,
        'knowit.streak': 1,
        'knowit.lastCompletionDate': _day(0),
        'knowit.completedDates': [_day(0)],
      });
      await tester.pumpWidget(const AstutoApp());
      await _wait(tester);
      expect(_celebration, findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('on Astute+, no offer after it: the shelf', (tester) async {
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues(_installed(plus: true));
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _readFive(tester);
      expect(_celebration, findsOneWidget);
      expect(
        find.byKey(const ValueKey('magic-card'), skipOffstage: false),
        findsNothing,
      );
      expect(said.of('first day shown').single['is_plus'], isTrue);
      await tester.tap(_close);
      await _settle(tester);
      expect(_celebration, findsNothing);
      expect(_offer, findsNothing);
      expect(find.byType(PillCardStack), findsNothing, reason: 'the shelf');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the developer tools\' look as before: the offer at once, the '
        'reminder sheet over the shelf as it was', (tester) async {
      final bool tools = debugToolsOn;
      addTearDown(() => debugToolsOn = tools);
      debugToolsOn = true;
      _noWidgets(tester);
      _serverSays();
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        'knowit.debug.firstDayEnd': 'asBefore',
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      expect(DebugLooks.firstDayEnd.value, FirstDayEndLook.asBefore);
      await _readFive(tester);
      await _settle(tester);
      expect(_celebration, findsNothing);
      expect(_offer, findsOneWidget);
      expect(_appOf(tester).firstDayCelebratedOn, isNull);
      await _throw(tester);
      await _wait(tester);
      expect(_sheet, findsOneWidget, reason: 'the shell asks, as before');
      expect(said.of('push preprompt shown').single['reason'], 'day done');
      expect(
        said.of('push preprompt shown').single.containsKey('from'),
        isFalse,
      );
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('the reminder', () {
    testWidgets('asked once, from the celebration, down the shell\'s road; the '
        'shell asks nothing more that evening', (tester) async {
      _noWidgets(tester);
      _serverSays();
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _readFive(tester);
      expect(_celebration, findsOneWidget);
      expect(said.of('first day shown').single['remind'], isTrue);
      // Nothing asked of the reader until they ask for it.
      await _wait(tester);
      expect(_sheet, findsNothing);
      expect(said.of('push preprompt shown'), isEmpty);

      expect(find.text(_en.firstDayRemind), findsOneWidget);
      await tester.tap(_remind);
      await _settle(tester);
      expect(_sheet, findsOneWidget, reason: 'over the celebration');
      expect(_celebration, findsOneWidget);
      expect(said.of('first day reminder tapped'), hasLength(1));
      final Map<String, Object> shown = said.of('push preprompt shown').single;
      expect(shown['reason'], 'day done');
      expect(shown['from'], 'celebration');

      await tester.tap(find.byKey(const ValueKey('reminder-yes')));
      await _settle(tester);
      expect(_sheet, findsNothing);
      expect(asker.asked, 1);
      expect(said.of('push preprompt answered'), [
        {'choice': _appOf(tester).notifyTime},
      ]);
      expect(said.of('push permission answered'), [
        {'granted': true, 'blocked': false},
      ]);
      // In the button's place, when it will come; the challenge stays.
      expect(_remind, findsNothing);
      expect(find.byKey(const ValueKey('first-day-reminded')), findsOneWidget);
      expect(_challenge, findsOneWidget);

      await tester.tap(_close);
      await _settle(tester);
      expect(said.of('first day closed').single, {
        'left_by': 'close',
        'ms_open': isA<int>(),
        'reminder': 'set',
      });
      await _throw(tester);
      await _wait(tester, seconds: 5);
      expect(_sheet, findsNothing);
      expect(asker.asked, 1);
      expect(said.of('push preprompt shown'), hasLength(1));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('"Not now" there spends nothing, and the shell does not ask '
        'again that evening', (tester) async {
      _noWidgets(tester);
      _serverSays();
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _readFive(tester);
      await tester.tap(_remind);
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('reminder-not-now')));
      await _settle(tester);
      expect(_sheet, findsNothing);
      expect(asker.asked, 0);
      expect(_appOf(tester).pushDeferrals, 1);
      // Asked: the button goes, and nothing stands in its place.
      expect(_remind, findsNothing);
      expect(find.byKey(const ValueKey('first-day-reminded')), findsNothing);
      await tester.tap(_close);
      await _settle(tester);
      expect(said.of('first day closed').single['reminder'], 'not set');
      await _throw(tester);
      await _wait(tester, seconds: 5);
      expect(_sheet, findsNothing);
      expect(said.of('push preprompt shown'), hasLength(1));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('passed over, nothing more is asked that evening: the sheet '
        'comes on the next finished day', (tester) async {
      _noWidgets(tester);
      _serverSays();
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _readFive(tester);
      expect(_remind, findsOneWidget);
      await tester.tap(_close);
      await _settle(tester);
      expect(_offer, findsOneWidget, reason: 'the evening\'s second question');
      await _throw(tester);
      await _wait(tester, seconds: 6);
      expect(_sheet, findsNothing);
      expect(find.byKey(const ValueKey('profile-tip')), findsNothing);
      expect(said.of('push preprompt shown'), isEmpty);
      expect(_appOf(tester).pushDeferrals, 0, reason: 'nothing said, nor kept');
      expect(_appOf(tester).shouldAskForPush, isTrue);
      await tester.pumpWidget(const SizedBox());

      // The day after, read to its end.
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        ..._readYesterday(),
        'knowit.firstDayCelebratedOn': _day(1),
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _readFive(tester);
      await _throw(tester);
      await _wait(tester, seconds: 7);
      expect(_sheet, findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('passed over, asked once more that evening where the server '
        'says so', (tester) async {
      _noWidgets(tester);
      _serverSays(flags: {'firstDay.askAgain': true});
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _readFive(tester);
      expect(_remind, findsOneWidget);
      await tester.tap(_close);
      await _settle(tester);
      await _throw(tester);
      await _wait(tester, seconds: 5);
      expect(_sheet, findsOneWidget);
      expect(said.of('push preprompt shown'), hasLength(1));
      expect(asker.asked, 0);
      await tester.tap(find.byKey(const ValueKey('reminder-not-now')));
      await _settle(tester);
      final AppState app = _appOf(tester);
      // "Not now": nothing of the system's spent, and asked again days later.
      expect(app.pushDeferrals, 1);
      expect(app.pushAsked, isFalse);
      expect(app.shouldAskForPush, isFalse);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('not there where the shell would not ask: already asked, or '
        'the first evening the experiment leaves alone', (tester) async {
      for (final bool asked in [true]) {
        _noWidgets(tester);
        // Asked already; or not, but the server's experiment says the sheet
        // waits for a reader who came back.
        _serverSays(firstDayAsk: asked);
        SharedPreferences.setMockInitialValues({
          ..._installed(),
          if (asked) 'knowit.pushAsked': true,
        });
        await tester.pumpWidget(const AstutoApp());
        await _settle(tester);
        await _readFive(tester);
        expect(_celebration, findsOneWidget, reason: 'asked: $asked');
        expect(_remind, findsNothing, reason: 'asked: $asked');
        expect(said.of('first day shown').last['remind'], isFalse);
        // Today's challenge alone, as the first button.
        expect(_challenge, findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        await tester.pump();
      }
    });

    testWidgets('not there where notifications are on already', (tester) async {
      _noWidgets(tester);
      _serverSays();
      SharedPreferences.setMockInitialValues(_installed());
      // The app as AstutoApp makes it, with a phone that lets it notify:
      // its state started once the root is there to hear it ready.
      final AppState app = AppState(
        hasPermission: () async => true,
        askPermission: () async => true,
        arm: (_) async {},
        disarm: () async {},
        pushWidget: (_) async {},
      );
      await tester.pumpWidget(_host(AstutoRoot(app: app)));
      unawaited(app.init());
      await _settle(tester);
      expect(app.notificationsAllowed, isTrue);
      expect(app.pushAsked, isFalse);
      await _readFive(tester);
      expect(_celebration, findsOneWidget);
      expect(_remind, findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('Today\'s challenge', () {
    testWidgets('goes to Explore put back the way it opens, the challenge at '
        'its top; the offer waits on Today\'s table', (tester) async {
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      // Explore visited and left scrolled down, before the day is read.
      await tester.tap(find.byKey(const ValueKey('tab-Explore')));
      await _settle(tester, 20);
      await tester.drag(
        find.byType(ExploreScreen),
        const Offset(0, -900),
        warnIfMissed: false,
      );
      await _settle(tester);
      expect(_exploreList(tester).pixels, greaterThan(0));
      await tester.tap(find.byKey(const ValueKey('tab-Today')));
      await _settle(tester, 20);

      await _readFive(tester);
      await _settle(tester);
      expect(find.text(_en.fiveTitle), findsOneWidget, reason: 'its name');
      await tester.tap(_challenge);
      await _settle(tester, 20);
      expect(_celebration, findsNothing);
      expect(said.of('first day challenge tapped'), hasLength(1));
      expect(said.of('first day closed').single['left_by'], 'challenge');
      expect(said.of('tab opened').last, {'tab': 'explore', 'by': 'first day'});
      expect(find.byType(ExploreScreen), findsOneWidget);
      expect(_exploreList(tester).pixels, 0, reason: 'at its top');
      // The challenge, there to be played: its name, as its head sets it,
      // and its first card.
      expect(
        find
            .descendant(
              of: find.byType(ExploreScreen),
              matching: find.text(_en.fiveTitle.toUpperCase()),
            )
            .hitTestable(),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('five-intro')).hitTestable(),
        findsOneWidget,
      );
      expect(_offer, findsNothing, reason: 'Today is not in front');

      // Back on Today: the card after the fifth, still to be thrown.
      await tester.tap(find.byKey(const ValueKey('tab-Today')));
      await _settle(tester, 20);
      expect(_offer, findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('what it says', () {
    test('the streak, the points the day earned, and the day\'s answers: '
        'right of total, and how sure where the cards asked', () async {
      final List<Pill> cards = _graded(3, difficulty: Difficulty.medium);
      expect(cards, hasLength(3));
      final AppState app = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
        'knowit.streak': 1,
        'knowit.lastCompletionDate': _day(0),
        'knowit.completedDates': [_day(0)],
        'knowit.judgements': _said(
          cards,
          [true, false, true],
          sure: [70, 80, 60],
        ),
      });
      final FirstDayNumbers n = FirstDayNumbers.of(app);
      expect(n.streak, 1);
      expect(n.answered, 3);
      expect(n.right, 2);
      expect(n.sure, 70);
      expect(n.points, scoreBookOf(app).overall.today);
      expect(n.points, greaterThan(0));
      // 70% sure, 67% right: within five points, a close match.
      expect(
        n.line(_it),
        'Eri sicuro al 70%, hai indovinato 2 su 3: quasi alla pari.',
      );
      expect(
        n.line(_en),
        'You were 70% sure, and got 2 of 3 right: a close match.',
      );
    });

    test('more often right than sure: they know more than they think — the '
        'owner\'s own first day, 80% sure and 1 of 1', () async {
      final AppState app = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
        'knowit.judgements': _said(
          _graded(1, difficulty: Difficulty.medium),
          [true],
          sure: [80],
        ),
      });
      final FirstDayNumbers n = FirstDayNumbers.of(app);
      expect(
        n.line(_en),
        'You were 80% sure, and got 1 of 1 right: you know more than you '
        'think.',
      );
      expect(
        n.line(_it),
        'Eri sicuro all’80%, hai indovinato 1 su 1: ne sai più di quanto '
        'pensi.',
      );
    });

    test('in every language a line for each of the three, never the same '
        'twice, each saying its numbers', () {
      for (final Locale locale in AppLocalizations.supportedLocales) {
        final AppLocalizations l = lookupAppLocalizations(locale);
        final List<String> said = [
          l.firstDaySureEven(70, 3, 4),
          l.firstDaySureUnder(60, 4, 4),
          l.firstDaySureOver(90, 1, 4),
        ];
        expect(said.toSet(), hasLength(3), reason: '$locale');
        for (final String line in said) {
          expect(line, contains('4'), reason: '$locale: $line');
          expect(line.trim(), isNotEmpty);
        }
        expect(l.firstDayOpensTomorrow.trim(), isNotEmpty, reason: '$locale');
      }
    });

    test('one right answer on a card of middling difficulty, worth 1,050, '
        'is 14 points from nothing', () async {
      final AppState app = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
        'knowit.judgements': _said(_graded(1, difficulty: Difficulty.medium), [
          true,
        ]),
      });
      // 24 × (1 − 1/(1 + 10^(50/400))) = 13.7
      expect(FirstDayNumbers.of(app).points, 14);
    });

    test('without how sure: right of total alone', () async {
      final AppState app = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
        'knowit.judgements': _said(_graded(5), [true, true, false, true, true]),
      });
      final FirstDayNumbers n = FirstDayNumbers.of(app);
      expect(n.sure, isNull);
      expect(n.line(_it), 'Hai indovinato 4 su 5.');
      expect(n.line(_en), 'You got 4 of 5 right.');
    });

    test('how sure is the average of what was said, over the answers that '
        'asked; right of total over them all; "all\'80%" in Italian', () async {
      final AppState app = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
        'knowit.judgements': _said(
          _graded(3),
          [true, false, true],
          sure: [90, null, 70],
        ),
      });
      final FirstDayNumbers n = FirstDayNumbers.of(app);
      expect(n.sure, 80);
      // 80% sure, 67% right: more sure than right, and nothing held
      // against the reader for it.
      expect(
        n.line(_it),
        'Eri sicuro all’80%, hai indovinato 2 su 3. Tra qualche giorno '
        'scopri quanto vale il tuo «sono sicuro».',
      );
      expect(
        n.line(_en),
        'You were 80% sure, and got 2 of 3 right. In a few days you’ll see '
        'what your “sure” is worth.',
      );
    });

    test('only today\'s answers, and none at all says nothing', () async {
      final AppState app = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
        'knowit.judgements': jsonEncode([
          {'c': 90, 'k': true, 'p': _graded(1).single.id, 'd': _day(3)},
        ]),
      });
      final FirstDayNumbers n = FirstDayNumbers.of(app);
      expect(n.answered, 0);
      expect(n.points, 0, reason: 'nothing added today');
      expect(n.line(_en), isNull);
    });

    testWidgets('as drawn: the ring with the points in it, the headline, the '
        'line, the flame and the one of how many, and the very card tomorrow '
        'opens on', (tester) async {
      final List<Pill> cards = _graded(3, difficulty: Difficulty.medium);
      final AppState app = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
        'knowit.streak': 1,
        'knowit.lastCompletionDate': _day(0),
        'knowit.completedDates': [_day(0)],
        'knowit.judgements': _said(
          cards,
          [true, false, true],
          sure: [70, 80, 60],
        ),
      });
      // The days said for themselves on the first run's last page.
      PersonalAnswers.current = const PersonalAnswers(goal: 14);
      addTearDown(PersonalAnswers.reset);
      await tester.pumpWidget(_host(FirstDayScreen(app: app), language: 'it'));
      await _settle(tester, 20);
      expect(find.text('Il tuo primo giorno è fatto'), findsOneWidget);
      expect(
        _textOf(tester, 'first-day-line'),
        'Eri sicuro al 70%, hai indovinato 2 su 3: quasi alla pari.',
      );
      expect(find.byKey(const ValueKey('first-day-flame')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('first-day-streak')),
          matching: find.textContaining('1 di 14', findRichText: true),
        ),
        findsOneWidget,
      );
      // The points inside the ring, over what they are.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('first-day-ring')),
          matching: find.text('PUNTEGGIO ASTUTE'),
        ),
        findsOneWidget,
      );
      expect(
        _textOf(tester, 'first-day-points-figure'),
        '+${scoreBookOf(app).overall.today}',
      );
      // Tomorrow's first card itself, as the shelf will deal it.
      expect(_tomorrowOn(tester), endsWith(app.tomorrowsDeck.first.question));
      expect(find.text('DOMANI'), findsOneWidget);
      // No reminder offered: "See you tomorrow", and Today's challenge.
      expect(_remind, findsNothing);
      expect(find.text('A domani'), findsOneWidget);
      expect(find.text('La sfida di oggi'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('with no answer that counted, the day\'s cards in the points\' '
        'place inside the ring, and no line', (tester) async {
      final AppState app = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
      });
      await tester.pumpWidget(_host(FirstDayScreen(app: app)));
      await _settle(tester, 20);
      expect(find.byKey(const ValueKey('first-day-points')), findsNothing);
      expect(find.byKey(const ValueKey('first-day-cards')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('first-day-ring')),
          matching: find.text('CARDS READ'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('first-day-line')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('the evening around it', () {
    testWidgets('a level reached that evening is not put over it, nor after '
        'it: it waits for the next calm moment', (tester) async {
      _noWidgets(tester);
      // Ten answers right today before the five, on cards worth 1,050:
      // the score is past the second level's 25, with ten answers behind it.
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        'knowit.judgements': _said(
          _graded(12, difficulty: Difficulty.medium),
          List.filled(12, true),
        ),
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      final AppState app = _appOf(tester);
      expect(levelStandingOf(app, null).at, greaterThan(0));
      await _readFive(tester);
      expect(_celebration, findsOneWidget);
      await tester.tap(_close);
      await _settle(tester);
      await _throw(tester);
      await _wait(tester, seconds: 4);
      expect(find.byType(LevelUpScreen), findsNothing);
      expect(await LevelMemory.roseOn(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('and as before, the level rises over the shelf: the evening '
        'had nothing else', (tester) async {
      final bool tools = debugToolsOn;
      addTearDown(() => debugToolsOn = tools);
      debugToolsOn = true;
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        'knowit.debug.firstDayEnd': 'asBefore',
        'knowit.judgements': _said(
          _graded(12, difficulty: Difficulty.medium),
          List.filled(12, true),
        ),
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _readFive(tester);
      await _throw(tester);
      await _wait(tester, seconds: 3);
      expect(find.byType(LevelUpScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a friend\'s week, given on the first day: after the '
        'celebration, never over it, and no offer between them', (
      tester,
    ) async {
      _noWidgets(tester);
      final _InviteServer server = _InviteServer();
      Invites.useForTest(
        Invites(
          serverOverride: server,
          reachableOverride: true,
          planOverride: () async {},
        ),
      );
      addTearDown(() => Invites.useForTest(Invites()));
      _serverSays(flags: {'invite': true});
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await Invites.instance.refresh(force: true);
      expect(Invites.instance.waiting, isTrue);
      for (var i = 0; i < kPillsPerDay - 1; i++) {
        await _throw(tester);
      }
      // The day read, the server finds it and gives the week.
      server
        ..redeemState = 'granted'
        ..until = DateTime.now().add(const Duration(days: 7))
        ..givenNow = true;
      await _throw(tester);
      expect(_celebration, findsOneWidget);
      await _wait(tester, seconds: 3);
      expect(find.byType(PurchaseSuccessScreen), findsNothing);
      expect(
        find.byKey(const ValueKey('magic-card'), skipOffstage: false),
        findsNothing,
        reason: 'the evening a week is given offers nothing',
      );
      await tester.tap(_close);
      await _wait(tester, seconds: 3);
      expect(_celebration, findsNothing);
      expect(find.byType(PurchaseSuccessScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('the screen', () {
    testWidgets('whole on the 320 × 568 phone, in German at 1.6 × text, in '
        'every language, with the reminder offered and once it is set', (
      tester,
    ) async {
      final AppState app = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
      });
      tester.view.physicalSize = const Size(320, 568) * 3;
      tester.view.devicePixelRatio = 3;
      tester.view.padding = const FakeViewPadding(top: 20 * 3);
      tester.view.viewPadding = const FakeViewPadding(top: 20 * 3);
      final List<(String, double)> cases = [
        ('de', 1.6),
        for (final Locale l in AppLocalizations.supportedLocales)
          (l.languageCode, 1.0),
        ('ru', 1.6),
        ('fr', 1.6),
        ('it', 1.6),
      ];
      for (final (String language, double text) in cases) {
        for (final bool dark in [true, false]) {
          await tester.pumpWidget(
            _host(
              Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(text)),
                  child: FirstDayScreen(
                    app: app,
                    numbers: const FirstDayNumbers(
                      streak: 1,
                      points: 1284,
                      cards: 5,
                      answered: 5,
                      right: 4,
                      sure: 80,
                      colours: [
                        Color(0xFFF2F1EC),
                        Color(0xFFFF2D5F),
                        Color(0xFFE040FB),
                        Color(0xFF00D451),
                        Color(0xFFF2F1EC),
                      ],
                      goal: 30,
                    ),
                    // A host that offers the reminder.
                    host: FirstDayHost(
                      mayRemind: () => true,
                      remind: () async => '21:45',
                      challenge: () {},
                    ),
                  ),
                ),
              ),
              language: language,
              dark: dark,
            ),
          );
          await _settle(tester, 20);
          final String why = '$language at $text, ${dark ? 'night' : 'paper'}';
          expect(tester.takeException(), isNull, reason: why);
          final AppLocalizations l = lookupAppLocalizations(Locale(language));
          expect(find.text(l.firstDayTitle), findsOneWidget, reason: why);
          expect(
            find.byKey(const ValueKey('first-day-tomorrow')),
            findsOneWidget,
            reason: why,
          );
          for (final Finder button in [_remind, _challenge, _close]) {
            expect(button.hitTestable(), findsOneWidget, reason: why);
          }
          // Asked and set: the time where the button was, whole.
          await tester.tap(_remind);
          await _settle(tester, 8);
          expect(tester.takeException(), isNull, reason: '$why, set');
          expect(
            find.byKey(const ValueKey('first-day-reminded')).hitTestable(),
            findsOneWidget,
            reason: why,
          );
          // The words whole, scrolled to where they are cut by nothing.
          await tester.dragUntilVisible(
            find.byKey(const ValueKey('first-day-line')),
            find.byKey(const ValueKey('first-day-scroll')),
            const Offset(0, -80),
          );
          await _settle(tester, 2);
          expect(tester.takeException(), isNull, reason: why);
          await tester.pumpWidget(const SizedBox());
        }
      }
    });

    testWidgets('whole without a scroll on the phones people have, in Italian '
        'and German: the ring, the words, tomorrow\'s card, two buttons', (
      tester,
    ) async {
      final AppState app = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
      });
      addTearDown(tester.view.reset);
      for (final Size size in const [
        Size(375, 667),
        Size(375, 812),
        Size(390, 844),
        Size(430, 932),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        final bool notch = size.height > 700;
        tester.view.padding = FakeViewPadding(
          top: notch ? 47 : 20,
          bottom: notch ? 34 : 0,
        );
        for (final String language in ['it', 'de']) {
          await tester.pumpWidget(
            _host(
              FirstDayScreen(app: app, numbers: FirstDayNumbers.sample),
              language: language,
            ),
          );
          await _settle(tester, 20);
          final String why = '$language on ${size.width}×${size.height}';
          expect(tester.takeException(), isNull, reason: why);
          final ScrollableState scroll = tester.state<ScrollableState>(
            find
                .descendant(
                  of: find.byKey(const ValueKey('first-day-scroll')),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          expect(scroll.position.maxScrollExtent, 0, reason: why);
          final Rect card = tester.getRect(
            find.byKey(const ValueKey('first-day-tomorrow-card')),
          );
          expect(card.height, greaterThan(100), reason: why);
          expect(
            card.bottom,
            lessThan(
              tester.getRect(find.byKey(const ValueKey('first-day-done'))).top,
            ),
            reason: why,
          );
          await tester.pumpWidget(const SizedBox());
        }
      }
    });

    testWidgets('tomorrow\'s question is whole whatever its length, on every '
        'phone, and the page still does not scroll', (tester) async {
      final AppState app = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
      });
      addTearDown(tester.view.reset);
      // The longest the app may deal, the longest of the drawn ones, and the
      // shortest.
      final List<Pill> live = [...PillBank.cards]
        ..sort((a, b) => b.question.length - a.question.length);
      final List<Pill> asked = [
        ...live.take(6),
        ...live.where((p) => p.web != null).take(4),
        live.last,
      ];
      expect(asked.first.question.length, greaterThan(150));
      for (final Size size in const [
        Size(360, 640),
        Size(375, 667),
        Size(390, 844),
        Size(430, 932),
      ]) {
        final bool notch = size.height > 700;
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1
          ..padding = FakeViewPadding(
            top: notch ? 47 : 20,
            bottom: notch ? 34 : 0,
          );
        for (final Pill pill in asked) {
          await tester.pumpWidget(
            _host(
              FirstDayScreen(
                app: app,
                numbers: FirstDayNumbers.sample,
                tomorrow: pill,
              ),
            ),
          );
          await _settle(tester, 14);
          final String why = '${pill.id} on ${size.width}×${size.height}';
          expect(tester.takeException(), isNull, reason: why);
          final Finder card = find.byKey(
            const ValueKey('first-day-tomorrow-card'),
          );
          final Finder words = find.descendant(
            of: card,
            matching: find.text(pill.question),
          );
          expect(words, findsOneWidget, reason: why);
          // As tall as it was given, no more: nothing of it is past the edge.
          final Rect at = tester.getRect(words);
          expect(
            at.bottom,
            lessThanOrEqualTo(tester.getRect(card).bottom - 8),
            reason: why,
          );
          for (final Element e
              in find
                  .descendant(of: card, matching: find.byType(Scrollable))
                  .evaluate()) {
            expect(
              ((e as StatefulElement).state as ScrollableState)
                  .position
                  .maxScrollExtent,
              0,
              reason: why,
            );
          }
          if (size.height > 640) {
            expect(
              tester
                  .state<ScrollableState>(
                    find
                        .descendant(
                          of: find.byKey(const ValueKey('first-day-scroll')),
                          matching: find.byType(Scrollable),
                        )
                        .first,
                  )
                  .position
                  .maxScrollExtent,
              0,
              reason: why,
            );
          }
          await tester.pumpWidget(const SizedBox());
        }
      }
    });

    testWidgets('"Remind me tomorrow" answered: the time stands over the card '
        'and "See you tomorrow" takes the button\'s place, which ends the '
        'evening', (tester) async {
      final AppState app = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
      });
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  FirstDayScreen.route(
                    app,
                    host: FirstDayHost(
                      mayRemind: () => true,
                      remind: () async => '20:30',
                      challenge: () {},
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await _settle(tester, 20);
      expect(find.text('TOMORROW'), findsOneWidget);
      expect(find.text(_en.firstDaySeeYou), findsNothing);
      expect(_challenge, findsOneWidget);
      final Rect card = tester.getRect(
        find.byKey(const ValueKey('first-day-tomorrow-card')),
      );
      await tester.tap(_remind);
      await _settle(tester, 8);
      expect(find.text('TOMORROW'), findsNothing);
      expect(find.byKey(const ValueKey('first-day-reminded')), findsOneWidget);
      expect(find.textContaining('8:30 PM'), findsOneWidget);
      expect(
        tester.getRect(find.byKey(const ValueKey('first-day-tomorrow-card'))),
        card,
        reason: 'nothing on the page moved for it',
      );
      await tester.tap(find.byKey(const ValueKey('first-day-done')));
      await _settle(tester, 12);
      expect(_celebration, findsNothing);
      expect(said.of('first day closed').single['left_by'], 'done');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('at night black and on paper, the flame in the streak\'s '
        'orange, deeper on paper', (tester) async {
      final AppState app = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
      });
      for (final bool dark in [true, false]) {
        await tester.pumpWidget(
          _host(
            FirstDayScreen(app: app, numbers: FirstDayNumbers.sample),
            dark: dark,
          ),
        );
        await _settle(tester, 20);
        final Scaffold page = tester.widget<Scaffold>(
          find.byKey(const ValueKey('first-day')),
        );
        expect(
          page.backgroundColor,
          dark ? Palette.dark.surface : Palette.light.surface,
        );
        final Icon flame = tester.widget<Icon>(
          find.byKey(const ValueKey('first-day-flame')),
        );
        expect(
          flame.color,
          dark
              ? kStreakOrange
              : Color.lerp(kStreakOrange, const Color(0xFF000000), 0.12),
        );
        // Thinking's white is drawn in the page's ink on paper, where white
        // would not show; every other colour is itself.
        final Palette palette = dark ? Palette.dark : Palette.light;
        expect(
          onPage(const Color(0xFFF2F1EC), palette),
          dark ? const Color(0xFFF2F1EC) : palette.ink,
        );
        expect(
          onPage(const Color(0xFF2B5CFF), palette),
          const Color(0xFF2B5CFF),
        );
        // Everything else in the page's own ink: the title.
        final RichText title = tester.widget<RichText>(
          find
              .descendant(
                of: find.byKey(const ValueKey('first-day-title')),
                matching: find.byType(RichText),
              )
              .first,
        );
        expect(
          title.text.style?.color,
          dark ? Palette.dark.ink : Palette.light.ink,
        );
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('for a reader who asked for less motion, everything where it '
        'ends at once', (tester) async {
      final AppState app = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
      });
      await tester.pumpWidget(
        _host(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: FirstDayScreen(app: app, numbers: FirstDayNumbers.sample),
          ),
        ),
      );
      await tester.pump();
      expect(_textOf(tester, 'first-day-points-figure'), '+38');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('confetti in the day\'s colours, thrown once from the ring as '
        'it closes, never over the words, and gone before the take is '
        'over: nothing is thrown again', (tester) async {
      final AppState app = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
      });
      await tester.pumpWidget(
        _host(FirstDayScreen(app: app, numbers: FirstDayNumbers.sample)),
      );
      await tester.pump(const Duration(milliseconds: 600));
      // The ring going round: nothing thrown yet.
      expect(_confetti(tester).pieces, isEmpty);
      await tester.pump(const Duration(milliseconds: 800));
      final ConfettiPainter thrown = _confetti(tester);
      expect(thrown.pieces, isNotEmpty);
      expect(thrown.still, isFalse);
      // Cut from the day's five, each subject once; Thinking's white is the
      // page's own at night.
      expect(
        {for (final ConfettiPiece q in thrown.pieces) q.colour},
        {for (final Color c in FirstDayNumbers.sample.colours) c},
      );
      // From the ring, all of them.
      final Rect ring = tester.getRect(
        find.byKey(const ValueKey('first-day-ring')),
      );
      for (final ConfettiPiece q in thrown.pieces) {
        expect(
          (q.start - ring.center).distance,
          lessThanOrEqualTo(ring.width / 2 + 0.5),
        );
      }
      // Never over the words: whatever of it is drawn, at any moment of its
      // flight, is above the headline, where they begin; and once it has left
      // the ring, never back on it, nor on the points written in it.
      expect(thrown.floor, isNotNull);
      final Offset origin = tester.getTopLeft(
        find.byKey(const ValueKey('first-day-confetti')),
      );
      final double words = tester
          .getTopLeft(find.byKey(const ValueKey('first-day-title')))
          .dy;
      final Set<ConfettiPiece> left = {};
      int seen = 0;
      for (double at = 0; at <= 3; at += 0.02) {
        final ConfettiPainter then = ConfettiPainter(
          pieces: thrown.pieces,
          t: at,
          floor: thrown.floor,
        );
        for (final ConfettiPiece q in thrown.pieces) {
          final shown = then.shown(q);
          if (shown.opacity <= 0) continue;
          seen++;
          expect(shown.at.dy + origin.dy, lessThan(words), reason: 'at $at');
          if ((shown.at + origin - ring.center).distance >= ring.width / 2) {
            left.add(q);
          } else {
            expect(left, isNot(contains(q)), reason: 'back on it at $at');
          }
        }
      }
      expect(seen, greaterThan(2000), reason: 'seen, and plenty of it');
      expect(left, hasLength(thrown.pieces.length), reason: 'all thrown out');
      // Seen while it flies; every piece gone by the end of the take, and
      // the same pieces all the while: thrown once.
      expect(thrown.pieces.any((q) => q.opacityAt(thrown.t + 0.3) > 0), isTrue);
      await tester.pumpAndSettle();
      final ConfettiPainter after = _confetti(tester);
      expect(identical(after.pieces, thrown.pieces), isTrue);
      expect(after.pieces.every((q) => q.opacityAt(after.t) == 0), isTrue);
      expect(
        ConfettiPainter.lengthOf(after.pieces),
        lessThan(FirstDayScreen.take.inMilliseconds / 1000 - 1.3),
      );
      // Nothing left asking for frames.
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('for a reader who asked for less motion nothing moves: the '
        'ring closed, the points whole, the confetti lying still round the '
        'ring, clear of the words, and the same a second later', (
      tester,
    ) async {
      final AppState app = await readyApp({
        ..._five(),
        'knowit.todayIndex': kPillsPerDay,
      });
      await tester.pumpWidget(
        _host(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(402, 874),
              disableAnimations: true,
            ),
            child: FirstDayScreen(app: app, numbers: FirstDayNumbers.sample),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      final ConfettiPainter first = _confetti(tester);
      expect(first.still, isTrue);
      expect(first.pieces, isNotEmpty);
      final Rect ring = tester.getRect(
        find.byKey(const ValueKey('first-day-ring')),
      );
      final Rect title = tester.getRect(
        find.byKey(const ValueKey('first-day-title')),
      );
      for (final ConfettiPiece q in first.pieces) {
        // Round the ring, never on it, nor on the words under it.
        expect((q.start - ring.center).distance, greaterThan(ring.width / 2));
        expect(title.inflate(4).contains(q.start), isFalse);
      }
      final String points = _textOf(tester, 'first-day-points-figure');
      expect(points, '+38');
      await tester.pump(const Duration(seconds: 1));
      final ConfettiPainter later = _confetti(tester);
      expect(later.still, isTrue);
      expect(identical(later.pieces, first.pieces), isTrue);
      expect(_textOf(tester, 'first-day-points-figure'), points);
      expect(
        tester.getRect(find.byKey(const ValueKey('first-day-ring'))),
        ring,
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a preview, from the developer tools: counts nothing, keeps '
        'nothing', (tester) async {
      final AppState app = await readyApp({});
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  FirstDayScreen.route(
                    app,
                    numbers: FirstDayNumbers.sample,
                    preview: true,
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await _settle(tester, 12);
      expect(_celebration, findsOneWidget);
      expect(
        _textOf(tester, 'first-day-line'),
        'You were 70% sure, and got 4 of 5 right: you know more than you '
        'think.',
      );
      expect(find.text('TOMORROW'), findsOneWidget);
      // Its reminder sheet rises, and keeps nothing.
      await tester.tap(_remind);
      await _settle(tester);
      expect(_sheet, findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('reminder-yes')));
      await _settle(tester);
      expect(asker.asked, 0);
      expect(app.pushAsked, isFalse);
      expect(app.notifyTimeChosen, isFalse);
      await tester.tap(_close);
      await _settle(tester);
      expect(_celebration, findsNothing);
      expect(said.events.where((e) => e.$1.startsWith('first day')), isEmpty);
      expect(app.firstDayCelebratedOn, isNull);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('what they want to learn, asked at the end of a day', () {
    final Finder page = find.byKey(const ValueKey('profile-skills-sheet'));
    final Finder skip = find.byKey(const ValueKey('skills-skip'));
    final Finder done = find.byKey(const ValueKey('profile-skills-done'));
    final Finder tip = find.byKey(const ValueKey('profile-tip'));

    /// A reader on their [n]th day, the evening's other questions had.
    Map<String, Object> onDay(int n) => {
      ..._installed(),
      'knowit.pushAsked': true,
      'knowit.reviewAsked': true,
      'knowit.accountOffered': true,
      'knowit.placeAsks': 9,
      'knowit.widgetAsked': true,
      'knowit.streak': n - 1,
      'knowit.bestStreak': n - 1,
      'knowit.lastCompletionDate': _day(1),
      'knowit.completedDates': [for (var i = n - 1; i >= 1; i--) _day(i)],
    };

    Future<void> open(WidgetTester tester, Map<String, Object> prefs) async {
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues(prefs);
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
    }

    /// The five read, the card after them thrown, the evening at rest.
    Future<void> readToRest(WidgetTester tester) async {
      await _readFive(tester);
      await _wait(tester);
      expect(page, findsNothing, reason: 'not over the card after the fifth');
      if (_offer.evaluate().isNotEmpty) await _throw(tester);
      await _wait(tester, seconds: 5);
    }

    testWidgets('the fourth evening, at rest: one pick is kept as it is '
        'made, Done closes it, and it is never asked again', (tester) async {
      await open(tester, onDay(4));
      expect(page, findsNothing, reason: 'not before the five');
      await readToRest(tester);
      expect(page, findsOneWidget);
      expect(find.text(_en.skillsRowTitle), findsOneWidget);
      expect(find.text(_en.skillsAskLine), findsOneWidget);
      expect(skip, findsOneWidget);
      expect(said.of('skills opened').single['from'], 'evening');
      final AppState app = _appOf(tester);
      expect(app.skillsAskedToday, isTrue);

      await tester.tap(
        find.byKey(ValueKey('profile-skills-${Skill.values[1].name}')),
      );
      await _settle(tester);
      expect(app.skills, [Skill.values[1].name]);
      expect(skip, findsNothing, reason: 'something is picked: Done');
      await tester.tap(done);
      await _wait(tester, seconds: 4);
      expect(page, findsNothing);
      expect(tip, findsNothing, reason: 'one thing an evening');

      // Opened again the same evening, and the days after: never again.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(const AstutoApp());
      await _wait(tester, seconds: 5);
      expect(page, findsNothing);
      expect(said.of('skills opened'), hasLength(1));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('Skip picks nothing and is an answer too', (tester) async {
      await open(tester, onDay(4));
      await readToRest(tester);
      expect(page, findsOneWidget);
      await tester.tap(find.descendant(of: skip, matching: find.byType(Text)));
      await _wait(tester);
      expect(page, findsNothing);
      final AppState app = _appOf(tester);
      expect(app.skills, isEmpty);
      expect(app.skillsAskDue, isFalse);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('knowit.skillsAskedOn'), _day(0));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('not on the third evening, nor of a reader who has picked '
        'theirs', (tester) async {
      await open(tester, onDay(3));
      await readToRest(tester);
      expect(page, findsNothing);
      await tester.pumpWidget(const SizedBox());
      await open(tester, {
        ...onDay(5),
        'knowit.skills': [Skill.values.first.name],
      });
      await readToRest(tester);
      expect(page, findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('an evening that had another question is not its: the next '
        'one is', (tester) async {
      await open(tester, {...onDay(4), 'knowit.reviewAskedOn': _day(0)});
      await readToRest(tester);
      expect(page, findsNothing);
      await tester.pumpWidget(const SizedBox());
      await open(tester, onDay(5));
      await readToRest(tester);
      expect(page, findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('0, and it is never asked; another number, another day', (
      tester,
    ) async {
      void day(int n) => Remote.adopt(
        RemoteConfig.parse(
          jsonEncode({
            'schema': 1,
            'hash': 'skills-day-${_docs++}',
            'app': {
              'tunables': {'skills.askDay': n},
            },
            'strings': <String, Object?>{},
            'explore': null,
            'looks': null,
          }),
        ),
      );
      day(0);
      await open(tester, onDay(9));
      await readToRest(tester);
      expect(page, findsNothing);
      await tester.pumpWidget(const SizedBox());
      day(2);
      await open(tester, onDay(2));
      await readToRest(tester);
      expect(page, findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('the tip that Profile holds the rest', () {
    final Finder tip = find.byKey(const ValueKey('profile-tip'));
    final Finder later = find.byKey(const ValueKey('profile-tip-later'));
    final Finder open = find.byKey(const ValueKey('profile-tip-open'));

    /// A reader on their sixth day, the day the tip comes on: five read,
    /// the city asked for and put by, what they want to learn asked on the
    /// fourth and nothing picked.
    Map<String, Object> sixth() => {
      ..._installed(),
      'knowit.streak': 5,
      'knowit.bestStreak': 5,
      'knowit.lastCompletionDate': _day(1),
      'knowit.completedDates': [for (var i = 5; i >= 1; i--) _day(i)],
      'knowit.skillsAskedOn': _day(2),
    };

    /// What comes before it on such an evening — the card after the fifth
    /// thrown, the reminder's sheet put by.
    Future<void> toRest(WidgetTester tester) async {
      await _wait(tester);
      if (_offer.evaluate().isNotEmpty) {
        expect(tip, findsNothing, reason: 'not over the card after the fifth');
        await _throw(tester);
      }
      await _wait(tester, seconds: 6);
      if (_sheet.evaluate().isEmpty) return;
      expect(tip, findsNothing, reason: 'never over the reminder sheet');
      await tester.tap(find.byKey(const ValueKey('reminder-not-now')));
      await _wait(tester);
    }

    testWidgets('not on the first evening, which has its two questions', (
      tester,
    ) async {
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _readFive(tester);
      await tester.tap(_close);
      await _settle(tester);
      await toRest(tester);
      expect(tip, findsNothing);
      expect(_appOf(tester).profileTipShown, isFalse, reason: 'still to come');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('shown once the sixth day is read and the evening is at '
        'rest; never before, never twice', (tester) async {
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues(sixth());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      for (var i = 0; i < kPillsPerDay - 1; i++) {
        await _throw(tester);
      }
      await _wait(tester);
      expect(tip, findsNothing, reason: 'not during the five');
      await _throw(tester);
      await toRest(tester);
      expect(tip, findsOneWidget);
      expect(find.text(_en.profileTipTitle), findsOneWidget);
      expect(said.of('profile tip shown'), hasLength(1));
      expect(_appOf(tester).profileTipShown, isTrue);

      await tester.tap(later);
      await _wait(tester);
      expect(tip, findsNothing);
      expect(said.of('profile tip answered').single['choice'], 'later');

      // Opened again that evening: not again.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(const AstutoApp());
      await _wait(tester, seconds: 5);
      expect(tip, findsNothing);
      expect(said.of('profile tip shown'), hasLength(1));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('never over the reminder sheet: it waits for it to go', (
      tester,
    ) async {
      _noWidgets(tester);
      _serverSays();
      SharedPreferences.setMockInitialValues(sixth());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _readFive(tester);
      await _settle(tester);
      if (_offer.evaluate().isNotEmpty) await _throw(tester);
      await _wait(tester, seconds: 6);
      expect(_sheet, findsOneWidget);
      expect(tip, findsNothing, reason: 'not over the reminder sheet');
      await tester.tap(find.byKey(const ValueKey('reminder-not-now')));
      await _wait(tester);
      expect(_sheet, findsNothing);
      expect(tip, findsOneWidget, reason: 'after it');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('"Open Profile" lands on Profile, guided, nothing over it', (
      tester,
    ) async {
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues(sixth());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _readFive(tester);
      await toRest(tester);
      await tester.tap(open);
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tip, findsNothing);
      // Profile itself, with the slim line saying what it is, and no page
      // pushed over it: the tab bar stays the way back.
      expect(find.byType(TuneScreen), findsNothing);
      expect(find.byKey(const ValueKey('profile-guide')), findsOneWidget);
      expect(find.text(_en.profileGuideTitle), findsOneWidget);
      expect(said.of('profile tip answered').single['choice'], 'open');
      // It goes away on its own.
      await _wait(tester, seconds: 5);
      expect(find.byKey(const ValueKey('profile-guide')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('never on a day not finished, nor once seen', (tester) async {
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues({
        ...sixth(),
        'knowit.profileTipShown': true,
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _readFive(tester);
      await _throw(tester);
      await _wait(tester, seconds: 5);
      expect(tip, findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    // The review shot, in an iPhone's frame: SHOTS=1 writes it.
    for (final String theme in ['dark', 'light', 'it']) {
      testWidgets('as drawn, $theme', (tester) async {
        _noWidgets(tester);
        if (theme == 'it') {
          tester.platformDispatcher.localesTestValue = const [Locale('it')];
          addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        }
        SharedPreferences.setMockInitialValues({
          ...sixth(),
          // Three subjects loved, in the order they were tapped, and no
          // skill picked.
          'knowit.loved': ['space', 'food', 'history'],
          'knowit.theme': theme == 'it' ? 'dark' : theme,
        });
        final GlobalKey frame = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(key: frame, child: const AstutoApp()),
        );
        await _settle(tester);
        await _readFive(tester);
        await toRest(tester);
        expect(tip, findsOneWidget);
        // Theirs, in their order, and no skill they never picked.
        final ProfileTip shown = tester.widget<ProfileTip>(
          find.byType(ProfileTip),
        );
        expect(shown.subjects.take(3), ['space', 'food', 'history']);
        expect(shown.skills, isEmpty);
        expect(
          find.byKey(const ValueKey('profile-tip-no-skills')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        if (Platform.environment['SHOTS'] == '1') {
          // The subjects' marks decode off the frame clock.
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 400)),
          );
          await _settle(tester, 3);
          await tester.runAsync(() async {
            final RenderRepaintBoundary b =
                frame.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await b.toImage(pixelRatio: 3);
            final png = await image.toByteData(format: ImageByteFormat.png);
            final String name = switch (theme) {
              'dark' => 'tip-profile',
              'light' => 'tip-profile-light',
              _ => 'tip-profile-it',
            };
            File('assets/brand/review/$name.png')
                .writeAsBytesSync(png!.buffer.asUint8List());
          });
        }
        await tester.pumpWidget(const SizedBox());
      });
    }

    test('points at the bar\'s right third', () {
      final Offset at = profileTabCentre(const Size(402, 874), 34, glass: true);
      expect(at.dx, closeTo(22 + 358 * 5 / 6, 0.01));
      expect(at.dy, closeTo(874 - 22 - 32, 0.01));
    });
  });
}
