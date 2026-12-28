// Today, played by hand from the server (the `today` part of the remote
// document, lib/remote/today_plan.dart): for a date, and for the readers an
// audience lets in, which cards the day holds and how each is shown — a
// cover that opens on the whole screen, as a card, a story or a film, and
// comes back read. With nothing said, the reader's own deal, as always.
//
//   flutter test test/today_plan_test.dart
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/story_day.dart';
import 'package:astuto/data/video_cards.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/remote/today_plan.dart';
import 'package:astuto/screens/today_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/explore/story_player.dart';
import 'package:astuto/widgets/full_card_screen.dart';
import 'package:astuto/widgets/pill_card_stack.dart';
import 'package:astuto/widgets/today_cover.dart';
import 'package:astuto/widgets/video_card.dart';

import 'explore/core_harness.dart' show loadFonts;
import 'stories_back.dart';

/// The day every test plays: not a story day, so the deal holds no story
/// of its own to tell apart from one the server asked for.
final DateTime _day = () {
  var d = DateTime(2026, 12, 2, 9);
  while (storyDayOn(d)) {
    d = d.add(const Duration(days: 1));
  }
  return d;
}();

String _key(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

RemoteContext _at({String language = 'en', bool plus = false}) => RemoteContext(
  platform: 'ios',
  build: 20,
  language: language,
  plus: plus,
  daysSinceInstall: 10,
  now: _day,
);

/// Cards in words that tell (nothing to answer), from different subjects.
List<Pill> _telling(int n) {
  final List<Pill> out = [];
  final Set<String> topics = {};
  for (final Pill p in PillBank.cards) {
    if (p.web != null || p.scene != null || p.asksSomething) continue;
    if (p.place != null || topics.contains(p.topic)) continue;
    if (p.question.length > 90) continue;
    topics.add(p.topic);
    out.add(p);
    if (out.length == n) break;
  }
  return out;
}

void _serve(Object? today) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'today-${jsonEncode(today).hashCode}',
      'app': <String, Object?>{},
      'strings': <String, Object?>{},
      'explore': null,
      'looks': null,
      'today': today,
    }),
  ),
);

Future<AppState> _open(DateTime at, {Map<String, Object>? prefs}) async {
  SharedPreferences.setMockInitialValues(prefs ?? {'knowit.onboarded': true});
  final AppState app = AppState(clock: () => at);
  await app.init();
  return app;
}

/// A player that plays nothing: ready at once, and ended when told.
class _Player extends VideoPlayerPlatform {
  final Map<int, StreamController<VideoEvent>> _events = {};
  Duration position = Duration.zero;
  int _next = 1;

  int get last => _next - 1;

  void end(int id) {
    position = const Duration(milliseconds: 52700);
    _events[id]!.add(VideoEvent(eventType: VideoEventType.completed));
  }

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    final int id = _next++;
    final StreamController<VideoEvent> events = StreamController();
    _events[id] = events;
    scheduleMicrotask(
      () => events.add(
        VideoEvent(
          eventType: VideoEventType.initialized,
          duration: const Duration(milliseconds: 52700),
          size: kFilmFrame,
        ),
      ),
    );
    return id;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _events[playerId]!.stream;

  @override
  Future<void> dispose(int playerId) async => _events[playerId]?.close();

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> play(int playerId) async {}

  @override
  Future<void> pause(int playerId) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async {}

  @override
  Future<void> seekTo(int playerId, Duration to) async => position = to;

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<Duration> getPosition(int playerId) async => position;

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const ColoredBox(color: Color(0xFF00AA00));

  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}

  @override
  Future<void> setPreventsDisplaySleepDuringVideoPlayback(
    int playerId,
    bool preventsDisplaySleepDuringVideoPlayback,
  ) async {}
}

void main() {
  setUpAll(loadFonts);
  setUp(() {
    Remote.reset();
    PillBank.reset();
  });
  tearDown(Remote.reset);

  group('the plan', () {
    Pill? look(String id) =>
        PillBank.byId(id) ??
        videoPills('en').where((p) => p.id == id).firstOrNull;

    test('nothing said, or another day, is no plan', () {
      expect(TodayPlan.fromPart(null, _day, _at(), subjects: {}), isNull);
      expect(
        TodayPlan.fromPart({'days': []}, _day, _at(), subjects: {}),
        isNull,
      );
      final Map<String, Object?> part = {
        'days': [
          {
            'date': _key(_day.add(const Duration(days: 1))),
            'cards': [
              {'dealt': true},
            ],
          },
        ],
      };
      expect(TodayPlan.fromPart(part, _day, _at(), subjects: {}), isNull);
    });

    test('the cards it names, in its order, with dealt cards between', () {
      final List<Pill> named = _telling(2);
      final List<Pill> dealt = _telling(7).skip(2).toList();
      final TodayPlan plan = TodayPlan.fromPart(
        {
          'days': [
            {
              'date': _key(_day),
              'cards': [
                {'dealt': true},
                {'id': named[0].id, 'present': 'full'},
                named[1].id,
                {'dealt': true, 'present': 'story'},
                {'dealt': true},
              ],
            },
          ],
        },
        _day,
        _at(),
        subjects: {},
      )!;
      final PlannedDay day = plan.apply(dealt, look);
      expect(day.cards.map((p) => p.id), [
        dealt[0].id,
        named[0].id,
        named[1].id,
        dealt[1].id,
        dealt[2].id,
      ]);
      expect(day.presents[named[0].id]!.mode, CardPresent.full);
      expect(day.presents[dealt[1].id]!.mode, CardPresent.story);
      expect(day.presents.containsKey(named[1].id), isFalse);
    });

    test('a card it cannot have gives its slot to a dealt card, as a card; '
        'a mode it does not know is a card; keys it does not know are '
        'passed over', () {
      final List<Pill> dealt = _telling(5);
      final Pill known = _telling(6).last;
      final TodayPlan plan = TodayPlan.fromPart(
        {
          'later': {'anything': true},
          'days': [
            {
              'date': _key(_day),
              'sparkle': 3,
              'cards': [
                {'id': 'no-such-card', 'present': 'full'},
                {'id': known.id, 'present': 'hologram', 'glow': 1},
                {'dealt': true, 'present': 'video'},
                {'nothing': true},
                42,
              ],
            },
          ],
        },
        _day,
        _at(),
        subjects: {},
      )!;
      final PlannedDay day = plan.apply(dealt, look);
      expect(day.cards.map((p) => p.id), [dealt[0].id, known.id, dealt[1].id]);
      // The missing card's slot is a plain card; the unknown mode too; a
      // dealt card asked to be a film, with none, is full screen.
      expect(day.presents.containsKey(dealt[0].id), isFalse);
      expect(day.presents.containsKey(known.id), isFalse);
      expect(day.presents[dealt[1].id]!.mode, CardPresent.full);
    });

    test('never fewer than three nor more than five, never a card twice', () {
      final List<Pill> dealt = _telling(5);
      final Pill a = dealt[2];
      TodayPlan plan(List<Object?> cards) => TodayPlan.fromPart(
        {
          'days': [
            {'date': _key(_day), 'cards': cards},
          ],
        },
        _day,
        _at(),
        subjects: {},
      )!;
      expect(plan([a.id]).apply(dealt, look).cards.length, 3);
      expect(plan([a.id]).apply(dealt, look).cards.first.id, a.id);
      expect(
        plan([
          for (int i = 0; i < 8; i++) {'dealt': true},
        ]).apply(dealt, look).cards.length,
        5,
      );
      final List<String> ids = plan([
        a.id,
        a.id,
        {'dealt': true},
        {'dealt': true},
        {'dealt': true},
      ]).apply(dealt, look).cards.map((p) => p.id).toList();
      expect(ids.toSet().length, ids.length);
      expect(ids.first, a.id);
    });

    test('a video card is its film; a film named for a card plays it', () {
      final List<Pill> dealt = _telling(5);
      final Pill card = _telling(6).last;
      final PlannedDay day = TodayPlan.fromPart(
        {
          'days': [
            {
              'date': _key(_day),
              'cards': [
                {'id': 'video-eratosthenes'},
                {
                  'id': card.id,
                  'present': 'video',
                  'film': {
                    'file': 'eratosthenes',
                    'languages': ['en', 'it'],
                    'seconds': 52.7,
                    'ground': '#ffb000',
                  },
                },
                {'dealt': true},
              ],
            },
          ],
        },
        _day,
        _at(),
        subjects: {},
      )!.apply(dealt, look);
      final TodayPresent film = day.presents['video-eratosthenes']!;
      expect(film.mode, CardPresent.video);
      expect(film.film!.id, 'video-eratosthenes');
      final TodayPresent own = day.presents[card.id]!;
      expect(own.mode, CardPresent.video);
      expect(own.film!.filmFor('it').path, endsWith('eratosthenes-it.mp4'));
      expect(own.film!.titleFor('en'), card.question);
      // Kept and read back the same.
      expect(TodayPresent.fromJson(own.toJson(), cardId: card.id), equals(own));
    });

    test('an audience and the reader\'s subjects choose who gets the day', () {
      final Map<String, Object?> part = {
        'days': [
          {
            'date': _key(_day),
            'audience': {
              'languages': ['it'],
            },
            'cards': [
              {'dealt': true, 'present': 'full'},
            ],
          },
          {
            'date': _key(_day),
            'subjects': ['history'],
            'cards': [
              {'dealt': true, 'present': 'story'},
            ],
          },
        ],
      };
      final List<Pill> dealt = _telling(5);
      CardPresent? first(TodayPlan? plan) =>
          plan?.apply(dealt, look).presents[dealt[0].id]?.mode;
      expect(
        first(
          TodayPlan.fromPart(part, _day, _at(language: 'it'), subjects: {}),
        ),
        CardPresent.full,
      );
      expect(
        first(
          TodayPlan.fromPart(
            part,
            _day,
            _at(),
            subjects: {'history', 'science'},
          ),
        ),
        CardPresent.story,
      );
      expect(
        TodayPlan.fromPart(part, _day, _at(), subjects: {'science'}),
        isNull,
      );
    });
  });

  group('the day', () {
    test('with nothing said the day is the reader\'s own deal', () async {
      final AppState plain = await _open(_day);
      _serve({
        'days': [
          {
            'date': _key(_day.add(const Duration(days: 1))),
            'cards': [
              {'dealt': true, 'present': 'full'},
            ],
          },
        ],
      });
      final AppState other = await _open(_day);
      expect(
        other.todaysDeck.map((p) => p.id),
        plain.todaysDeck.map((p) => p.id),
      );
      expect(other.plannedDay, isFalse);
      expect(other.presentsToday.values.where((h) => h.covered), isEmpty);
    });

    test('a day played by hand replaces the five for that date only, and '
        'stays through a restart', () async {
      final AppState plain = await _open(_day);
      final List<Pill> named = _telling(2);
      _serve({
        'days': [
          {
            'date': _key(_day),
            'cards': [
              {'id': named[0].id, 'present': 'full'},
              {'dealt': true},
              {'id': named[1].id, 'present': 'story'},
              {'dealt': true},
              {'dealt': true},
            ],
          },
        ],
      });
      final AppState app = await _open(_day);
      expect(app.plannedDay, isTrue);
      expect(app.todaysDeck.length, 5);
      expect(app.todaysDeck[0].id, named[0].id);
      expect(app.todaysDeck[2].id, named[1].id);
      final List<String> own = [
        for (final Pill p in plain.todaysDeck)
          if (p.id != named[0].id && p.id != named[1].id) p.id,
      ];
      expect(app.todaysDeck[1].id, own[0]);
      expect(app.todaysDeck[3].id, own[1]);
      expect(app.presentsToday[named[0].id]!.mode, CardPresent.full);
      expect(app.presentsToday[named[1].id]!.mode, CardPresent.story);

      // A restart the same day: the same deck, shown the same way, even
      // with the server saying nothing any more.
      final Map<String, Object> kept = {};
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      for (final String k in prefs.getKeys()) {
        kept[k] = prefs.get(k)!;
      }
      Remote.reset();
      final AppState again = await _open(_day, prefs: kept);
      expect(
        again.todaysDeck.map((p) => p.id),
        app.todaysDeck.map((p) => p.id),
      );
      expect(again.presentsToday[named[0].id]!.mode, CardPresent.full);

      // The next day is the reader's own again.
      _serve({
        'days': [
          {
            'date': _key(_day),
            'cards': [
              {'id': named[0].id, 'present': 'full'},
              {'dealt': true},
              {'dealt': true},
            ],
          },
        ],
      });
      final DateTime next = _day.add(const Duration(days: 1));
      final AppState tomorrow = await _open(next, prefs: kept);
      expect(tomorrow.plannedDay, isFalse);
      expect(
        tomorrow.todaysDeck.map((p) => p.id),
        isNot(contains(named[0].id)),
      );
    });

    test(
      'an audience that leaves the reader out leaves their day alone',
      () async {
        final AppState plain = await _open(_day);
        final List<Pill> named = _telling(1);
        _serve({
          'days': [
            {
              'date': _key(_day),
              'audience': {'plus': true},
              'cards': [named[0].id, named[0].id, named[0].id],
            },
          ],
        });
        final AppState app = await _open(_day);
        expect(app.plannedDay, isFalse);
        expect(
          app.todaysDeck.map((p) => p.id),
          plain.todaysDeck.map((p) => p.id),
        );
      },
    );

    test('a part this build cannot read at all is no plan', () async {
      final AppState plain = await _open(_day);
      _serve(['not', 'an', 'object']);
      final AppState app = await _open(_day);
      expect(
        app.todaysDeck.map((p) => p.id),
        plain.todaysDeck.map((p) => p.id),
      );
      _serve({'days': 'tomorrow'});
      final AppState again = await _open(_day);
      expect(
        again.todaysDeck.map((p) => p.id),
        plain.todaysDeck.map((p) => p.id),
      );
    });
  });

  group('on Today', () {
    late _Player player;
    setUp(() {
      player = _Player();
      VideoPlayerPlatform.instance = player;
    });

    Future<void> pumpToday(WidgetTester tester, AppState app) async {
      tester.view.physicalSize = const Size(402, 874) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          home: Scaffold(
            body: SafeArea(child: TodayScreen(app: app)),
          ),
        ),
      );
      await _frames(tester, 10);
    }

    Future<AppState> played(List<Object?> cards) async {
      _serve({
        'days': [
          {'date': _key(_day), 'cards': cards},
        ],
      });
      return _open(_day);
    }

    testWidgets('full: a cover, then the card on the whole screen; closed '
        'unread it waits, read it goes on and counts', (tester) async {
      final Pill card = _telling(1).single;
      final AppState app = await tester.runAsync(
        () => played([
          {'id': card.id, 'present': 'full'},
          {'dealt': true},
          {'dealt': true},
          {'dealt': true},
          {'dealt': true},
        ]),
      ) as AppState;
      await pumpToday(tester, app);
      expect(find.byType(TodayCover), findsOneWidget);
      final PillCardStack stack = tester.widget(find.byType(PillCardStack));
      expect(stack.covers[card.id]!.mode, CardPresent.full);

      await tester.tap(find.byType(TodayCover));
      await _frames(tester, 8);
      expect(find.byType(FullCardScreen), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('full-card-close')));
      await _frames(tester, 8);
      expect(find.byType(FullCardScreen), findsNothing);
      expect(app.todayIndex, 0);

      final int read = app.pillsRead;
      await tester.tap(find.byType(TodayCover));
      await _frames(tester, 8);
      await tester.tap(find.byKey(const ValueKey('full-card-face')));
      await _frames(tester, 6);
      await tester.tap(find.byKey(const ValueKey('full-card-continue')));
      await _frames(tester, 20);
      expect(find.byType(FullCardScreen), findsNothing);
      expect(app.todayIndex, 1);
      expect(app.pillsRead, read + 1);
      expect(app.seenIds, contains(card.id));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a card that asks is not turned by a stray tap on the whole '
        'screen', (tester) async {
      final Pill asks = PillBank.cards.firstWhere(
        (p) =>
            p.asksSomething &&
            p.web == null &&
            p.scene == null &&
            p.place == null,
      );
      final AppState app = await tester.runAsync(
        () => played([
          {'id': asks.id, 'present': 'full'},
          {'dealt': true},
          {'dealt': true},
        ]),
      ) as AppState;
      await pumpToday(tester, app);
      await tester.tap(find.byType(TodayCover));
      await _frames(tester, 8);
      await tester.tapAt(const Offset(201, 160));
      await _frames(tester, 6);
      expect(find.byKey(const ValueKey('full-card-continue')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('story: a cover, then the card told a beat at a time; played '
        'to its end it counts', (tester) async {
      final Pill card = _telling(1).single;
      final AppState app = await tester.runAsync(
        () => played([
          {'id': card.id, 'present': 'story'},
          {'dealt': true},
          {'dealt': true},
          {'dealt': true},
          {'dealt': true},
        ]),
      ) as AppState;
      await pumpToday(tester, app);
      await tester.tap(find.byType(TodayCover));
      await _frames(tester, 6);
      expect(find.byType(StoryPlayer), findsOneWidget);
      for (
        int i = 0;
        i < 20 && find.byKey(const ValueKey('story-end')).evaluate().isEmpty;
        i++
      ) {
        await tester.tapAt(const Offset(402 * 0.85, 874 * 0.3));
        await _frames(tester, 3);
      }
      expect(find.byKey(const ValueKey('story-end')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('story-close')));
      await _frames(tester, 20);
      expect(find.byType(StoryPlayer), findsNothing);
      expect(app.todayIndex, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('video: a cover with Play, then the film on the whole screen; '
        'watched to its end it counts', (tester) async {
      final AppState app = await tester.runAsync(
        () => played([
          {'id': 'video-eratosthenes', 'present': 'video'},
          {'dealt': true},
          {'dealt': true},
          {'dealt': true},
          {'dealt': true},
        ]),
      ) as AppState;
      expect(app.todaysDeck.first.id, 'video-eratosthenes');
      await pumpToday(tester, app);
      expect(find.byKey(const ValueKey('today-cover-play')), findsOneWidget);
      await tester.tap(find.byType(TodayCover));
      await _frames(tester, 8);
      expect(find.byType(VideoCardScreen), findsOneWidget);

      // Closed before its end: still the day's card.
      await tester.tap(find.byKey(const ValueKey('video-close')));
      await _frames(tester, 8);
      expect(app.todayIndex, 0);

      await tester.tap(find.byType(TodayCover));
      await _frames(tester, 8);
      player.end(player.last);
      await _frames(tester, 4);
      await tester.tap(find.byKey(const ValueKey('video-close')));
      await _frames(tester, 20);
      expect(find.byType(VideoCardScreen), findsNothing);
      expect(app.todayIndex, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a story card the deal gave, with nothing said, keeps the '
        'cover it always had', (tester) async {
      final BankBundle dealt = PillBank.current;
      PillBank.adopt(bankWithStories);
      addTearDown(() => PillBank.adopt(dealt));
      final AppState app = await tester.runAsync(() => _open(_day)) as AppState;
      final Pill story = PillBank.cards.firstWhere(isStoryCard);
      app.todaysDeck = [story, ...app.todaysDeck.take(4)];
      await pumpToday(tester, app);
      expect(find.byType(TodayCover), findsOneWidget);
      final PillCardStack stack = tester.widget(find.byType(PillCardStack));
      expect(stack.covers[story.id]!.mode, CardPresent.story);
      expect(tester.takeException(), isNull);
    });
  });
}

Future<void> _frames(WidgetTester tester, int n) async {
  for (int i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
