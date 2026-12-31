// What the server can have rise over the app as it is opened
// (lib/main.dart, `_considerOpening`; lib/widgets/remote_message.dart): a
// window once, at a moment that costs the reader nothing, one thing asked a
// sitting; never in the middle of the five; and the doors its button opens,
// a step of a path among them. And the audiences written for it: the gift
// and its days, a day done, a streak, cards read.
//
//   flutter test test/remote_opening_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart' show dateKey;
import 'package:astuto/main.dart';
import 'package:astuto/models/pill.dart' show Pill;
import 'package:astuto/paths/act_screen.dart';
import 'package:astuto/paths/path_rows.dart' show EveryPathScreen;
import 'package:astuto/remote/gate.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/remote/remote_messages.dart';
import 'package:astuto/widgets/astute_window.dart';
import 'package:astuto/widgets/remote_action.dart';

import 'explore/core_harness.dart' show readyApp;

typedef Json = Map<String, Object?>;

Json _file(String path) => jsonDecode(File(path).readAsStringSync()) as Json;

/// The step of a path the tests open: one of the examples', put in the
/// chapter on prices whatever the document of the day has there.
const String _kStep = 'price-words';
const String _kThere = 'economics/$_kStep';

int _docs = 0;

/// The app's own document saying [messages], with [app] over its switches.
RemoteConfig _doc(List<Json> messages, {Json app = const {}}) {
  final Json doc = _file('web/remote/config.json');
  final Json examples =
      _file('remote/examples/steps-one-of-each.json')['steps']! as Json;
  doc['steps'] = {
    'steps': {_kStep: examples.values.first},
  };
  void put(Object? o) {
    if (o is Json) {
      final Object? own = o['steps'];
      if (own is List && own.any((s) => s is String)) {
        // A chapter's own walk would be read before its steps.
        o.remove('walk');
        o['steps'] = [
          if (o['id'] == 'prices') 'step:$_kStep',
          for (final Object? s in own)
            if (s is! String || !s.startsWith('step:')) s,
        ];
      }
      o.values.forEach(put);
    } else if (o is List) {
      o.forEach(put);
    }
  }

  put(doc['paths']);
  doc
    ..['hash'] = 'opening-${_docs++}'
    ..['app'] = {...doc['app']! as Json, 'gate': null, ...app}
    ..['messages'] = {'messages': messages};
  return RemoteConfig.parse(jsonEncode(doc));
}

Json _window({
  String id = 'news',
  String place = 'open',
  Json extra = const {},
}) => {
  'id': id,
  'place': place,
  'style': 'window',
  'subject': 'psychology',
  'title': {'en': 'Learn one thing from start to finish'},
  'points': [
    {
      'title': {'en': 'Short lessons'},
      'line': {'en': 'Five pages, two minutes, one idea you keep.'},
    },
  ],
  'button': {'en': 'Try one'},
  'later': {'en': 'Another time'},
  'action': {'open': 'paths'},
  ...extra,
};

Future<void> _settle(WidgetTester tester, {int frames = 12}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

RemoteContext _reader({
  bool plus = false,
  bool gift = false,
  bool lapsed = false,
  int? freeLeft,
  bool doneToday = false,
  int doneDays = 0,
  int streak = 0,
  int read = 0,
}) => RemoteContext(
  platform: 'ios',
  build: 60,
  language: 'en',
  plus: plus,
  daysSinceInstall: 5,
  now: DateTime(2026, 12, 30, 10),
  gift: gift,
  lapsed: lapsed,
  freeLeft: freeLeft,
  doneToday: doneToday,
  doneDays: doneDays,
  streak: streak,
  read: read,
);

void main() {
  setUp(() {
    Remote.reset();
    Remote.fetch = (url) async => null;
    Remote.seedForTest = 'seed-opening';
    Remote.build = 60;
    UpdateGate.resetForTest();
    MessageLog.resetForTest();
  });

  tearDown(() {
    Remote.reset();
    Remote.build = 0;
    Remote.who = null;
    UpdateGate.resetForTest();
    MessageLog.resetForTest();
  });

  group('as the app is opened', () {
    setUp(() {
      final view =
          TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
      view.physicalSize = const Size(402, 874) * 3;
      view.devicePixelRatio = 3;
    });

    tearDown(() {
      final view =
          TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });

    Future<void> open(
      WidgetTester tester,
      RemoteConfig says, {
      Map<String, Object> prefs = const {},
    }) async {
      const channel = MethodChannel('astut/widget');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => call.method == 'installed' ? const <Object?>[] : null,
      );
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      SharedPreferences.setMockInitialValues({
        'knowit.onboarded': true,
        'knowit.installedOn': '2020-01-01',
        ...prefs,
      });
      Remote.adopt(says);
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester, frames: 30);
    }

    final Finder rose = find.byKey(const ValueKey('message-news'));

    testWidgets('a window rises, says what it says, and once put away is gone '
        'for good', (tester) async {
      await open(tester, _doc([_window()]));
      expect(rose, findsOneWidget);
      expect(find.byType(AstuteWindow), findsOneWidget);
      expect(find.text('Short lessons'), findsOneWidget);
      expect(find.text('Another time'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('message-later')));
      await _settle(tester);
      expect(rose, findsNothing);
      expect(MessageLog.gone('news'), isTrue);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester, frames: 30);
      expect(rose, findsNothing);
    });

    testWidgets('its button goes where it says, and it does not come back', (
      tester,
    ) async {
      await open(
        tester,
        _doc([
          // Shown on three days, had it been closed: acted on, it is done.
          _window(extra: {'times': 3}),
        ]),
      );
      await tester.tap(find.byKey(const ValueKey('message-go')));
      await _settle(tester, frames: 20);
      expect(rose, findsNothing);
      expect(find.byType(EveryPathScreen), findsOneWidget);
      expect(MessageLog.gone('news'), isTrue);
    });

    testWidgets('it can open one thing to do on a path, by its name', (
      tester,
    ) async {
      await open(
        tester,
        _doc([
          _window(
            extra: {
              'action': {'open': 'step', 'id': _kThere},
            },
          ),
        ]),
      );
      expect(rose, findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('message-go')));
      await _settle(tester, frames: 20);
      expect(find.byType(ActScreen), findsOneWidget);
    });

    testWidgets('never in the middle of the five', (tester) async {
      await open(
        tester,
        _doc([_window()]),
        prefs: {
          'knowit.todayDate': dateKey(DateTime.now()),
          'knowit.todayDeckIds': [
            for (final Pill p in PillBank.live.take(5)) p.id,
          ],
          'knowit.todayIndex': 2,
        },
      );
      expect(rose, findsNothing);
      expect(MessageLog.gone('news'), isFalse);
    });

    testWidgets('one thing a sitting: a newer build is said first', (
      tester,
    ) async {
      await open(
        tester,
        _doc(
          [_window()],
          app: {
            'gate': {
              'suggestBuild': {'android': 61},
            },
          },
        ),
      );
      expect(find.byKey(const ValueKey('update-later')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('update-later')));
      await _settle(tester, frames: 30);
      expect(rose, findsNothing);
    });

    testWidgets('a button can lead to a tab of the app', (tester) async {
      await open(
        tester,
        _doc([
          _window(
            extra: {
              'action': {'open': 'tab', 'id': 'explore'},
            },
          ),
        ]),
      );
      final List<String> asked = [];
      final ValueChanged<String>? shell = TabDoor.open;
      expect(shell, isNotNull, reason: 'the shell answers for its tabs');
      TabDoor.open = asked.add;
      addTearDown(() => TabDoor.open = null);
      await tester.tap(find.byKey(const ValueKey('message-go')));
      await _settle(tester, frames: 20);
      expect(asked, ['explore']);
    });

    testWidgets('one meant for others, or for another place, does not', (
      tester,
    ) async {
      await open(
        tester,
        _doc([
          _window(
            extra: {
              'audience': {'plus': true},
            },
          ),
          _window(id: 'elsewhere', place: 'library'),
        ]),
      );
      expect(find.byType(AstuteWindow), findsNothing);
    });
  });

  group('the doors', () {
    test('a tab there is, and none there is not', () async {
      final app = await readyApp();
      MessageAction tab(String id) =>
          MessageAction.parse({'open': 'tab', 'id': id})!;
      for (final String name in TabDoor.names) {
        expect(canRun(app, tab(name)), isTrue, reason: name);
      }
      expect(canRun(app, tab('cellar')), isFalse);
    });

    test('a step goes by its name alone or whole; one there is not, and a '
        'path there is not, open nothing', () async {
      final app = await readyApp();
      Remote.adopt(_doc(const []));
      MessageAction at(String id) =>
          MessageAction.parse({'open': 'step', 'id': id})!;
      expect(canRun(app, at(_kThere)), isTrue);
      expect(canRun(app, at('economics/step:$_kStep')), isTrue);
      expect(canRun(app, at('economics/no-such-step')), isFalse);
      expect(canRun(app, at('economics')), isFalse);
      expect(canRun(app, at('no-such-path/$_kStep')), isFalse);
    });
  });

  group('who a message can be for', () {
    test('the gift, and its last days', () {
      const rule = {
        'gift': true,
        'freeLeft': [1, 3],
      };
      expect(
        Audience.allows(rule, _reader(plus: true, gift: true, freeLeft: 2)),
        isTrue,
      );
      expect(
        Audience.allows(rule, _reader(plus: true, gift: true, freeLeft: 5)),
        isFalse,
      );
      // A trial of the store's is not the gift.
      expect(Audience.allows(rule, _reader(plus: true, freeLeft: 2)), isFalse);
      expect(Audience.allows(rule, _reader()), isFalse);
      expect(Audience.allows({'freeLeft': 1}, _reader()), isFalse);
    });

    test('who had Astute+ and has it no more', () {
      expect(Audience.allows({'lapsed': true}, _reader(lapsed: true)), isTrue);
      expect(Audience.allows({'lapsed': true}, _reader()), isFalse);
      expect(Audience.allows({'lapsed': false}, _reader()), isTrue);
    });

    test('a day done, the days done, the streak, the cards read', () {
      final at = _reader(doneToday: true, doneDays: 4, streak: 3, read: 25);
      expect(Audience.allows({'doneToday': true}, at), isTrue);
      expect(Audience.allows({'doneToday': false}, at), isFalse);
      expect(Audience.allows({'doneDays': 4}, at), isTrue);
      expect(Audience.allows({'doneDays': 3}, at), isTrue, reason: 'at least');
      expect(Audience.allows({'doneDays': 5}, at), isFalse);
      expect(
        Audience.allows({
          'doneDays': [4, 4],
        }, at),
        isTrue,
      );
      expect(
        Audience.allows({
          'doneDays': [3, 3],
        }, at),
        isFalse,
      );
      expect(
        Audience.allows({
          'streak': [2, 3],
        }, at),
        isTrue,
      );
      expect(
        Audience.allows({
          'streak': [4, 9],
        }, at),
        isFalse,
      );
      expect(Audience.allows({'read': 20}, at), isTrue);
      expect(Audience.allows({'read': '20'}, at), isFalse);
    });
  });
}
