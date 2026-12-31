/// What a path has besides cards: how the document's steps are read, whom
/// they are open to, and how each kind is played to its end.
library;

import 'dart:convert';
import 'dart:io';

import 'package:astuto/data/topics.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/paths/act_icon.dart';
import 'package:astuto/paths/act_screen.dart';
import 'package:astuto/paths/acts.dart';
import 'package:astuto/paths/path_steps.dart';
import 'package:astuto/paths/paths.dart';
import 'package:astuto/paths/play/spot_play.dart' show spotMarker;
import 'package:astuto/paths/play/story_play.dart' show StoryPlay;
import 'package:astuto/paths/story.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/daily_played.dart';
import 'package:astuto/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart'
    show CustomSemanticsAction, SemanticsAction, SemanticsHandle;
import 'package:flutter_test/flutter_test.dart';

import '../explore/core_harness.dart';

typedef Json = Map<String, Object?>;

Json _file(String path) => jsonDecode(File(path).readAsStringSync()) as Json;

/// One step of every kind, as the examples write them.
final Json _examples =
    _file('remote/examples/steps-one-of-each.json')['steps']! as Json;

Json _copy(Json step) => jsonDecode(jsonEncode(step)) as Json;

/// The app's own document with [steps] in it, all of them in the chapter
/// `prices` after its first step, and in that order.
RemoteConfig _document(Json steps, {List<String>? names}) {
  final Json doc = _file('web/remote/config.json');
  doc['steps'] = {...doc['steps']! as Json, 'steps': steps};
  void put(Object? o) {
    if (o is Json) {
      final Object? own = o['steps'];
      if (own is List && own.any((s) => s is String && s.startsWith('step:'))) {
        final List<Object?> rest = [
          for (final Object? s in own)
            if (s is! String || !s.startsWith('step:')) s,
        ];
        // What the chapter is walked by, where it says so, would come first.
        o.remove('walk');
        o['steps'] = o['id'] == 'prices'
            ? [
                rest.first,
                for (final String s in names ?? steps.keys) 'step:$s',
                ...rest.skip(1),
              ]
            : rest;
      }
      o.values.forEach(put);
    } else if (o is List) {
      o.forEach(put);
    }
  }

  put(doc['paths']);
  doc['hash'] = 'acts-test-${steps.length}-${names?.join()}';
  return RemoteConfig.parse(jsonEncode(doc));
}

LearnPath get _path => everySubjectPath().firstWhere(
  (p) => p.chapters.any((c) => c.id == 'prices'),
);

ActStep _step(String id) =>
    _path.steps.whereType<ActStep>().firstWhere((s) => s.act.id == id);

Finder _key(String k) => find.byKey(ValueKey(k));

Future<void> _settle(WidgetTester tester, [int times = 10]) async {
  for (int i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(_key(key).last, warnIfMissed: false);
  await _settle(tester, 7);
}

Future<void> _open(
  WidgetTester tester,
  AppState app,
  String id, {
  Size size = const Size(390, 844),
  Brightness light = Brightness.dark,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(light),
      home: ActScreen(app: app, path: _path, step: _step(id)),
    ),
  );
  await _settle(tester);
}

/// Shows what [open] opens, over a page with nothing on it.
Future<void> _under(
  WidgetTester tester,
  void Function(BuildContext context) open,
) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  late BuildContext here;
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(Brightness.dark),
      home: Builder(
        builder: (context) {
          here = context;
          return const Scaffold();
        },
      ),
    ),
  );
  open(here);
  await _settle(tester);
}

/// Goes through the [screens] first screens of [act], all of them if it is
/// not said, and answers what they ask: the first [wrong] times wrongly.
Future<void> _through(
  WidgetTester tester,
  StoryAct act, {
  int? screens,
  int wrong = 0,
}) async {
  final int last = act.count - 1;
  int asked = 0;
  for (final (int i, StoryScreen s)
      in act.screens.take(screens ?? act.count).indexed) {
    expect(_key('story-$i'), findsOneWidget, reason: '${act.id}, screen $i');
    final StoryAsk? ask = s.ask;
    if (ask != null) {
      final int said = asked++ < wrong
          ? (ask.right + 1) % ask.answers.length
          : ask.right;
      await _tap(tester, 'story-answer-$said');
      // It goes on by itself to the screen that tells.
      if (ask.why == null) {
        await _settle(tester, 6);
        continue;
      }
    }
    if (i < last) await _tap(tester, 'act-next');
  }
}

void main() {
  test('what is found on a paper can be seen on it, in every subject', () {
    for (final t in kTopics.values) {
      final Color marker = spotMarker(t.color);
      expect(
        HSVColor.fromColor(marker).saturation,
        greaterThan(.15),
        reason: '${t.name}: as pale as the paper it marks',
      );
      if (t.name != 'Thinking') expect(marker, t.color, reason: t.name);
    }
  });

  setUp(() {
    Remote.adopt(_document(_examples));
    DailyPlayed.reset();
  });
  tearDown(Remote.reset);

  group('reading a step', () {
    test('every kind there is is read, with all it holds', () {
      final Map<String, PathAct> read = {
        for (final String id in _examples.keys)
          id: readAct(id, _examples[id], 'en')!,
      };
      expect(read.values.map((a) => a.kind).toSet(), {
        'read',
        'story',
        'match',
        'order',
        'sort',
        'guess',
        'side',
        'spot',
        'talk',
        'page',
      });
      for (final PathAct act in read.values) {
        expect(act.title, isNotEmpty);
        expect(act.count, greaterThan(0), reason: act.id);
        expect(act.minutes, inInclusiveRange(1, 6), reason: act.id);
        expect(kStepSigns, contains(act.sign));
      }
    });

    test('a kind of a later build, or a piece missing, is no step', () {
      final Json match = _copy(_examples['prices-tricks']! as Json);
      expect(readAct('x', match, 'en'), isNotNull);
      expect(readAct('x', {...match, 'kind': 'juggle'}, 'en'), isNull);
      expect(readAct('x', {...match}..remove('title'), 'en'), isNull);
      expect(readAct('x', {...match}..remove('pairs'), 'en'), isNull);
      (match['pairs']! as List).first = ['alone'];
      expect(readAct('x', match, 'en'), isNull);
      expect(readAct('x', 'a word', 'en'), isNull);
      expect(readAct('x', null, 'en'), isNull);
    });

    test('what there is to find has to be in the text', () {
      final Json spot = _copy(_examples['prices-sale']! as Json);
      (spot['marks']! as List).first = ['words that are not there', 'why'];
      expect(readAct('x', spot, 'en'), isNull);
    });

    test('a number is kept by its unit, and only by a unit', () {
      final Json told = {
        ..._copy(_examples['prices-anchor']! as Json),
        'screens': [
          {'title': 'At 140 °C, for \$288 million', 'text': '12 cm in 5 miles'},
          {
            'points': ['60 to 80 °C', '30 metres in 3 minutes'],
          },
        ],
      };
      final StoryAct act = readAct('x', told, 'en')! as StoryAct;
      expect(act.screens.first.title, 'At 140\u00a0°C, for \$288\u00a0million');
      expect(act.screens.first.text, ['12\u00a0cm in 5 miles']);
      expect(act.screens.last.points, [
        '60 to 80\u00a0°C',
        '30 metres in 3 minutes',
      ]);
    });

    test('a talk without a best reply is no talk', () {
      final Json talk = _copy(_examples['prices-shop']! as Json);
      final Json turn = (talk['turns']! as List).first as Json;
      for (final Object? reply in turn['replies']! as List) {
        (reply! as List)[1] = 0;
      }
      expect(readAct('x', talk, 'en'), isNull);
    });

    test('its title and its words come in the reader\'s language', () {
      final PathAct en = actById('prices-tricks', 'en')!;
      final PathAct it = actById('prices-tricks', 'it')!;
      expect(it.title, isNot(en.title));
      expect(it.ask, en.ask, reason: 'the content is in English');
      expect(actWord('order.lock', 'it', 'x'), isNot('x'));
      expect(
        actWord('order.lock', 'it', 'x'),
        isNot(actWord('order.lock', 'en', 'x')),
      );
      expect(actWord('no.such.word', 'it', 'kept'), 'kept');
    });

    test('the words of every kind are in the thirteen languages', () {
      final Json words = (_file('remote/steps.json')['words']! as Json)
          .cast<String, Object?>();
      expect(words, isNotEmpty);
      for (final MapEntry(:key, :value) in words.entries) {
        expect((value! as Json).length, 13, reason: key);
      }
    });

    test('a chapter that calls a step the document lacks goes without', () {
      Remote.adopt(
        _document(
          {'prices-tricks': _examples['prices-tricks']},
          names: ['prices-tricks', 'not-written'],
        ),
      );
      expect(_path.steps.whereType<ActStep>().map((s) => s.act.id), [
        'prices-tricks',
      ]);
    });
  });

  group('whom it is open to', () {
    testWidgets('the first thing to do is everybody\'s, the next Astute+\'s', (
      tester,
    ) async {
      final AppState app = await readyApp();
      final PathReader reader = PathReader(app);
      final List<ActStep> acts = _path.steps.whereType<ActStep>().toList();
      expect(reader.isLocked(_path, acts.first), isFalse);
      expect(reader.isLocked(_path, acts[1]), isTrue);
      serverSays(numbers: {'path.freeActs': 2});
      expect(PathReader(app).isLocked(_path, acts[1]), isFalse);

      final AppState plus = await readyApp({'knowit.plus': true});
      for (final ActStep s in acts) {
        expect(PathReader(plus).isLocked(_path, s), isFalse);
      }
    });

    Future<void> opened(WidgetTester tester, AppState app, PathStep step) =>
        _under(tester, (context) => openStep(context, app, _path, step));

    testWidgets('one of Astute+\'s to play opens the offer, not the step', (
      tester,
    ) async {
      await opened(tester, await readyApp(), _step('prices-sale'));
      expect(find.byType(ActScreen), findsNothing);
      expect(find.byType(PaywallScreen), findsOneWidget);
    });

    testWidgets('one of Astute+\'s to read opens on its first screens, then on '
        'the way to the rest of it', (tester) async {
      final AppState app = await readyApp();
      final ActStep step = _step('prices-anchor');
      final StoryAct act = step.act as StoryAct;
      expect(PathReader(app).isLocked(_path, step), isTrue);
      await opened(tester, app, step);
      expect(find.byType(ActScreen), findsOneWidget);
      expect(find.byType(PaywallScreen), findsNothing);
      // The free ones, and the answer of what the last of them asks.
      int open = kPathFreeScreens.value;
      while (act.screens[open - 1].ask != null &&
          act.screens[open - 1].ask!.why == null) {
        open++;
      }
      expect(open, lessThan(act.count));
      await _through(tester, act, screens: open);
      expect(_key('story-more'), findsOneWidget);
      expect(PathReader(app).isDone(step), isFalse);
      expect(_key('path-back'), findsOneWidget);
      await _tap(tester, 'story-open');
      expect(find.byType(PaywallScreen), findsOneWidget);
    });

    testWidgets('where the document opens none of its screens, the offer '
        'comes at once', (tester) async {
      serverSays(numbers: {'path.freeScreens': 0});
      final LearnPath path = _path;
      expect(path.steps.whereType<ActStep>(), isNotEmpty);
      await opened(
        tester,
        await readyApp(),
        path.steps.whereType<ActStep>().last,
      );
      expect(find.byType(ActScreen), findsNothing);
      expect(find.byType(PaywallScreen), findsOneWidget);
    });
  });

  group('played to its end', () {
    /// Plays the step [id] with [play] and leaves it, by [leave] if it has an
    /// end of its own after it: what is kept of it.
    Future<(PathReader, AppState)> played(
      WidgetTester tester,
      String id,
      Future<void> Function() play, {
      String? leave = 'act-next',
      Size size = const Size(390, 844),
    }) async {
      final AppState app = await readyApp({'knowit.plus': true});
      await _open(tester, app, id, size: size);
      expect(PathReader(app).isDone(_step(id)), isFalse);
      await play();
      expect(PathReader(app).isDone(_step(id)), isTrue, reason: id);
      expect(find.byType(PathStepEnd), findsNothing);
      if (leave != null) {
        await _tap(tester, leave);
        expect(find.byType(PathStepEnd), findsOneWidget);
      }
      return (PathReader(app), app);
    }

    testWidgets('a read, a screen at a time, there and back', (tester) async {
      final StoryAct act = _step('prices-first-number').act as StoryAct;
      final String first = act.screens.first.title!;
      final (PathReader reader, _) = await played(
        tester,
        'prices-first-number',
        () async {
          expect(find.text(first), findsOneWidget);
          await _tap(tester, 'act-next');
          expect(find.text(first), findsNothing);
          // Its left edge goes back, as a story's does.
          await tester.tapAt(const Offset(20, 300));
          await _settle(tester);
          expect(find.text(first), findsOneWidget);
          await _through(tester, act, wrong: 1);
        },
        leave: null,
      );
      expect(act.outOf, greaterThan(1));
      expect(reader.score(_step('prices-first-number')), (
        right: act.outOf - 1,
        of: act.outOf,
      ));
    });

    testWidgets('a told step: what it asks is told on the next screen, or '
        'where it is asked', (tester) async {
      final StoryAct act = _step('prices-anchor').act as StoryAct;
      expect(act.screens.where((s) => s.ask != null), isNotEmpty);
      final (PathReader reader, _) = await played(
        tester,
        'prices-anchor',
        () => _through(tester, act),
        leave: null,
      );
      expect(reader.score(_step('prices-anchor')), (
        right: act.outOf,
        of: act.outOf,
      ));
    });

    testWidgets('its last screen keeps what matters, and leads straight on to '
        'the next step', (tester) async {
      final AppState app = await readyApp({'knowit.plus': true});
      final ActStep step = _step('prices-first-number');
      final StoryAct act = step.act as StoryAct;
      final List<PathStep> all = _path.steps.toList();
      // Everything before it is done: what is next is the step after it.
      for (final PathStep s in all.take(all.indexOf(step))) {
        app.pathMarks['done:${s.id}'] = '1';
      }
      await _under(tester, (context) => openStep(context, app, _path, step));
      await _through(tester, act);
      for (final String point in act.screens.last.points) {
        expect(find.text(point), findsOneWidget);
      }
      final ActStep next = all[all.indexOf(step) + 1] as ActStep;
      expect(find.text('Next: ${next.act.title}'), findsOneWidget);
      expect(_key('path-back'), findsOneWidget);
      await _tap(tester, 'act-next');
      await _settle(tester);
      expect(
        tester.widget<ActScreen>(find.byType(ActScreen)).step.id,
        next.id,
        reason: 'in its place, not over it',
      );
    });

    testWidgets('having had it right is seen on a page of the colour too', (
      tester,
    ) async {
      for (final bool coloured in [false, true]) {
        Remote.adopt(
          _document({
            'told': {
              ..._copy(_examples['prices-anchor']! as Json),
              'screens': [
                {
                  'ask': {
                    'question': 'Which?',
                    'answers': ['This', 'That'],
                    'right': 0,
                  },
                },
                {'title': 'So, this', 'text': 'It was.', 'coloured': coloured},
                {'title': 'And so on'},
              ],
            },
          }),
        );
        final AppState app = await readyApp({'knowit.plus': true});
        await tester.pumpWidget(const SizedBox());
        await _open(tester, app, 'told');
        await _through(tester, _step('told').act as StoryAct, screens: 1);
        final Finder tick = find.byIcon(Icons.check_rounded);
        final BoxDecoration disc =
            tester
                    .widget<Container>(
                      find
                          .ancestor(of: tick, matching: find.byType(Container))
                          .first,
                    )
                    .decoration!
                as BoxDecoration;
        final Color colour = tester
            .widget<StoryPlay>(find.byType(StoryPlay))
            .stage
            .look
            .colour;
        expect(disc.color == colour, !coloured);
        expect(tester.widget<Icon>(tick).color == colour, coloured);
      }
    });

    testWidgets('nothing goes on past a question before it is answered', (
      tester,
    ) async {
      final StoryAct act = _step('prices-anchor').act as StoryAct;
      final int at = act.screens.indexWhere((s) => s.ask != null);
      await _open(
        tester,
        await readyApp({'knowit.plus': true}),
        'prices-anchor',
      );
      await _through(tester, act, screens: at);
      expect(_key('story-$at'), findsOneWidget);
      await tester.tapAt(const Offset(350, 300));
      await _settle(tester);
      await tester.fling(_key('act-play'), const Offset(-200, 0), 900);
      await _settle(tester);
      expect(_key('story-$at'), findsOneWidget);
      // Back is always open.
      await tester.fling(_key('act-play'), const Offset(200, 0), 900);
      await _settle(tester);
      expect(_key('story-${at - 1}'), findsOneWidget);
    });

    testWidgets('a match, with one wrong try', (tester) async {
      final int n = _step('prices-tricks').act.count;
      final (PathReader reader, _) = await played(
        tester,
        'prices-tricks',
        () async {
          await _tap(tester, 'match-left-0');
          await _tap(tester, 'match-right-1');
          for (int i = 0; i < n; i++) {
            await _tap(tester, 'match-left-$i');
            await _tap(tester, 'match-right-$i');
          }
        },
      );
      expect(reader.score(_step('prices-tricks'))!.right, n - 1);
      expect(reader.score(_step('prices-tricks'))!.of, n);
    });

    testWidgets('an order, put right by hand', (tester) async {
      final int n = _step('prices-grow').act.count;
      final (PathReader reader, _) = await played(
        tester,
        'prices-grow',
        () async {
          // Each dragged to the top, the last one first: they end up in
          // their order.
          for (int i = n - 1; i >= 0; i--) {
            final TestGesture finger = await tester.startGesture(
              tester.getCenter(_key('order-$i')),
            );
            for (int k = 0; k < 30; k++) {
              await finger.moveBy(const Offset(0, -20));
              await tester.pump(const Duration(milliseconds: 16));
            }
            await finger.up();
            await _settle(tester, 6);
          }
          final List<double> tops = [
            for (int i = 0; i < n; i++) tester.getTopLeft(_key('order-$i')).dy,
          ];
          expect(tops, [...tops]..sort());
          await _tap(tester, 'order-lock');
        },
      );
      expect(reader.score(_step('prices-grow'))!.right, n);
    });

    testWidgets(
      'things thrown to their side, with a finger and by the button',
      (tester) async {
        final SortAct act = _step('prices-true').act as SortAct;
        final (PathReader reader, _) = await played(
          tester,
          'prices-true',
          () async {
            for (final (int i, SortItem item) in act.items.indexed) {
              if (i > 0) await _tap(tester, 'act-next');
              // The first goes to the wrong side.
              final int side = i == 0 ? 1 - item.side : item.side;
              if (i.isEven) {
                await tester.drag(
                  _key('sort-card-$i'),
                  Offset(side == 0 ? -200 : 200, 0),
                );
                await _settle(tester, 7);
              } else {
                await _tap(tester, 'sort-side-$side');
              }
              expect(find.text(item.why), findsOneWidget, reason: item.text);
            }
          },
        );
        expect(reader.score(_step('prices-true'))!.right, act.count - 1);
      },
    );

    testWidgets('a short pull of the card is not an answer', (tester) async {
      final SortAct act = _step('prices-true').act as SortAct;
      await _open(tester, await readyApp({'knowit.plus': true}), 'prices-true');
      await tester.timedDrag(
        _key('sort-card-0'),
        const Offset(50, 0),
        const Duration(milliseconds: 900),
      );
      await _settle(tester);
      expect(find.text(act.items.first.why), findsNothing);
    });

    testWidgets('numbers guessed, kept as the day\'s are', (tester) async {
      final GuessAct act = _step('prices-share').act as GuessAct;
      final (
        PathReader reader,
        _,
      ) = await played(tester, 'prices-share', () async {
        for (int i = 0; i < act.count; i++) {
          if (i > 0) await _tap(tester, 'guess-next');
          final Rect bar = tester.getRect(_key('guess-bar').last);
          await tester.tapAt(Offset(bar.left + bar.width * .5, bar.center.dy));
          await _settle(tester, 2);
          await _tap(tester, 'guess-lock');
          await _settle(tester, 14);
        }
      }, leave: 'guess-next');
      expect(reader.score(_step('prices-share')), isNull);
      for (final item in act.items) {
        expect(DailyPlayed.of(item.id), isNotNull, reason: item.id);
      }
    });

    testWidgets('a side taken, kept as the day\'s are', (tester) async {
      final SideAct act = _step('prices-side').act as SideAct;
      await played(tester, 'prices-side', () async {
        for (int i = 0; i < act.count; i++) {
          if (i > 0) await _tap(tester, 'stance-next');
          final Rect line = tester.getRect(_key('stance-scale').last);
          await tester.tapAt(
            Offset(line.left + line.width * .8, line.center.dy),
          );
          await _settle(tester, 2);
          await _tap(tester, 'stance-lock');
          await _settle(tester, 14);
        }
      }, leave: 'stance-next');
      for (final item in act.items) {
        expect(DailyPlayed.of(item.id), isNotNull, reason: item.id);
      }
    });

    testWidgets('a text that gives itself away: some found, the rest shown', (
      tester,
    ) async {
      final SpotAct act = _step('prices-sale').act as SpotAct;
      final SemanticsHandle heard = tester.ensureSemantics();
      final (PathReader reader, _) = await played(
        tester,
        'prices-sale',
        () async {
          // Beside the words: nothing wrong there.
          await tester.tapAt(
            tester.getTopLeft(_key('spot-paper')) + const Offset(6, 6),
          );
          await _settle(tester, 4);
          expect(find.text('Nothing wrong there'), findsOneWidget);
          for (final SpotMark mark in act.marks.take(2)) {
            tester.semantics.customAction(
              find.semantics.byAction(SemanticsAction.customAction),
              CustomSemanticsAction(label: mark.words),
            );
            await _settle(tester, 5);
            expect(find.text(mark.why), findsOneWidget);
          }
          await _tap(tester, 'spot-show');
          await _settle(tester, 8);
          expect(_key('spot-show'), findsNothing);
        },
      );
      heard.dispose();
      expect(reader.score(_step('prices-sale'))!.right, 2);
      expect(reader.score(_step('prices-sale'))!.of, act.count);
    });

    testWidgets('a talk: one reply that was not the best', (tester) async {
      final TalkAct act = _step('prices-shop').act as TalkAct;
      final (PathReader reader, _) = await played(
        tester,
        'prices-shop',
        () async {
          for (final (int i, TalkTurn turn) in act.turns.indexed) {
            if (i > 0) await _tap(tester, 'act-next');
            final int said = turn.replies.indexWhere((r) => r.best == (i > 0));
            await _tap(tester, 'talk-reply-$said');
            expect(find.text(turn.replies[said].then), findsOneWidget);
            // Another can be looked at after: it changes nothing.
            final int other = turn.replies.indexWhere((r) => r.best != (i > 0));
            await _tap(tester, 'talk-reply-$other');
            expect(find.text(turn.replies[other].then), findsOneWidget);
          }
        },
      );
      expect(reader.score(_step('prices-shop'))!.right, act.count - 1);
    });

    testWidgets('its end says how it went', (tester) async {
      final AppState app = await readyApp({'knowit.plus': true});
      final ActStep step = _step('prices-tricks');
      PathReader(app).finish(step, score: (right: 5, of: 6));
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          home: Scaffold(
            body: PathStepEnd(app: app, path: _path, step: step),
          ),
        ),
      );
      await _settle(tester);
      expect(find.textContaining('5 of 6'), findsWidgets);
    });
  });

  testWidgets('every kind holds on the smallest phone, by day and in motion '
      'turned off', (tester) async {
    for (final String id in _examples.keys) {
      final AppState app = await readyApp({'knowit.plus': true});
      await _open(
        tester,
        app,
        id,
        size: const Size(320, 568),
        light: Brightness.light,
      );
      expect(tester.takeException(), isNull, reason: id);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }
  });
}
