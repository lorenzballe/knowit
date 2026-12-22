// Photographs the top slot of a subject's page (Today's three) in every state
// it has — before an answer, an answer picked, locked in and explained, the
// third of three, done, a share set on the track — on three phones (375 by
// 667, 402 by 874, 440 by 956), light and dark, in English and with long
// German questions; then Today's challenge on Explore for every subject
// with its "Play"; then, where the build knows the remote slot
// (lib/explore/blocks/bets/daily_slot.dart), the formats and heights it can
// be played in. Three pixels a point.
//
//   SHOTS=/abs/folder flutter test tool/three_slot_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/explore_mix.dart' show subjectKeyOf;
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/bets/answers.dart' show plainResponse;
import 'package:astuto/explore/blocks/bets/bets_day.dart';
import 'package:astuto/explore/blocks/bets/daily_deal.dart';
import 'package:astuto/explore/blocks/bets/deal.dart' show BetSection, answerOf;
import 'package:astuto/explore/blocks/bets/three.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/daily_crowd.dart';

import '../test/explore/bets_host.dart';

final DateTime _now = DateTime(2026, 12, 17, 10);
final String _out = Platform.environment['SHOTS'] ?? '/tmp/three-shots';

Future<void> _settle(WidgetTester tester, [int frames = 14]) async {
  for (int f = 0; f < frames; f++) {
    await tester.pump(const Duration(milliseconds: 90));
  }
}

void _phone(WidgetTester tester, Size size, double top, double bottom) {
  const double ratio = 3;
  tester.view.physicalSize = size * ratio;
  tester.view.devicePixelRatio = ratio;
  final FakeViewPadding padding = FakeViewPadding(
    top: top * ratio,
    bottom: bottom * ratio,
  );
  tester.view.padding = padding;
  tester.view.viewPadding = padding;
  addTearDown(tester.view.reset);
}

/// A card's answer as a reader might give it: right, or off.
String _said(Pill p, bool right) => switch (p.challenge) {
  PickOne(:final correct, :final options) =>
    '${right ? correct : (correct + 1) % options.length}',
  _ => plainResponse(
    ((answerOf(p)?.value ?? 50) + (right ? 2 : 24))
        .roundToDouble()
        .clamp(0, 100)
        .toDouble(),
  ),
};

void _lay(Pill p, int i, int of, String game, {bool right = true}) {
  final String said = _said(p, right);
  BetsDay.instance.place(
    Bet(
      kind: kDailyBet,
      section: 'three',
      pill: p.id,
      said: said,
      right: p.challenge.accepts(said),
      facts: {
        'pts': dailyPoints(p, said),
        'step': i + 1,
        'of': of,
        'game': game,
      },
      at: _now.millisecondsSinceEpoch,
    ),
  );
}

Future<(AppState, BetsTestHost)> _start(
  WidgetTester tester, {
  String? subject,
  String lang = 'en',
}) async {
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
  // ignore: invalid_use_of_visible_for_testing_member
  BetsDay.resetForTest(clock: () => _now);
  // ignore: invalid_use_of_visible_for_testing_member
  ThreeDays.resetForTest();
  final AppState app = AppState(clock: () => _now);
  await tester.runAsync(app.init);
  await tester.runAsync(BetsDay.instance.load);
  await tester.runAsync(ThreeDays.instance.load);
  return (app, BetsTestHost(app, language: lang, subject: subject));
}

Future<void> _show(
  WidgetTester tester,
  BetsTestHost host,
  Map<String, Object?> section, {
  required Size size,
  required Brightness brightness,
  String lang = 'en',
}) async {
  await tester.pumpWidget(
    betsApp(
      Builder(
        builder: (context) => Scaffold(
          body: SafeArea(
            bottom: false,
            child: BetsPage(
              host: host,
              sections: [ExploreSection.fromJson(section)],
            ),
          ),
        ),
      ),
      brightness: brightness,
      locale: Locale(lang),
      phone: size,
    ),
  );
  await _settle(tester);
}

/// The cards on screen, in the order of the game.
List<Pill> _cardsOn(WidgetTester tester, BetsTestHost host, Map section) {
  const ThreeBlock block = ThreeBlock();
  final BetSection shelf = BetSection(
    ExploreSection.fromJson(Map<String, Object?>.from(section)),
  );
  return block.cardsOf(host, shelf, block.gameOf(host)!);
}

const List<(String, Size, double, double)> _phones = [
  ('375', Size(375, 667), 20, 0),
  ('402', Size(402, 874), 62, 34),
  ('440', Size(440, 956), 62, 34),
];

void main() {
  setUpAll(loadBetsFonts);
  // ignore: invalid_use_of_visible_for_testing_member
  setUp(() => DailyCrowd.useForTest(null));
  // ignore: invalid_use_of_visible_for_testing_member
  tearDown(() => DailyCrowd.useForTest(null, on: false));

  // Nature's cards a share is set on, and its longest questions.
  List<Pill> nature() => [
    for (final Pill p in PillBank.cards)
      if (subjectKeyOf(p) == 'nature' && dailyKindOf(p) != null) p,
  ];

  for (final (String name, Size size, double top, double bottom) in _phones) {
    for (final Brightness b in Brightness.values) {
      final String theme = b.name;
      for (final String state in const [
        'unanswered',
        'picked',
        'answered',
        'third',
        'done',
        'share',
      ]) {
        testWidgets('three $state $name $theme', (tester) async {
          _phone(tester, size, top, bottom);
          final (_, BetsTestHost host) = await _start(
            tester,
            subject: 'Nature',
          );
          Map<String, Object?> section = {'id': 'three', 'block': 'three'};
          if (state == 'share') {
            final Pill share = nature().firstWhere(
              (p) => dailyKindOf(p) == DailyKind.share,
            );
            final List<Pill> picks = [
              for (final Pill p in nature())
                if (dailyKindOf(p) == DailyKind.pick) p,
            ];
            section = {
              ...section,
              'source': {
                'ids': [share.id, picks[0].id, picks[1].id],
              },
            };
          }
          final List<Pill> cards = _cardsOn(tester, host, section);
          final String game = 'three';
          switch (state) {
            case 'picked':
              BetsDay.instance.keepDraft(
                BetsDay.draftKey(kDailyBet, cards[0].id),
                cards[0].challenge is PickOne ? {'o': 0} : {'g': 40},
              );
            case 'answered':
              _lay(cards[0], 0, 3, game, right: false);
            case 'third':
              _lay(cards[0], 0, 3, game);
              _lay(cards[1], 1, 3, game, right: false);
              BetsDay.instance.keepDraft('daily:three-nature:at', 2);
            case 'done':
              for (final (int i, Pill p) in cards.indexed) {
                _lay(p, i, 3, game, right: i != 1);
              }
              BetsDay.instance.keepDraft('daily:three-nature:at', 3);
            case 'share':
              BetsDay.instance.keepDraft(
                BetsDay.draftKey(kDailyBet, cards[0].id),
                {'g': 35},
              );
          }
          await _show(tester, host, section, size: size, brightness: b);
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('$_out/three-$state-$name-$theme.png'),
          );
        });
      }
    }
  }

  // German, and the longest of Nature's questions.
  for (final Brightness b in Brightness.values) {
    for (final String state in const ['unanswered', 'answered']) {
      testWidgets('three long de $state ${b.name}', (tester) async {
        _phone(tester, const Size(375, 667), 20, 0);
        final (_, BetsTestHost host) = await _start(
          tester,
          subject: 'Nature',
          lang: 'de',
        );
        final List<Pill> long = [
          for (final Pill p in nature())
            if (dailyKindOf(p) == DailyKind.pick) p,
        ]..sort((a, c) => c.question.length.compareTo(a.question.length));
        final Map<String, Object?> section = {
          'id': 'three',
          'block': 'three',
          'source': {
            'ids': [for (final Pill p in long.take(3)) p.id],
          },
        };
        final List<Pill> cards = _cardsOn(tester, host, section);
        if (state == 'answered') _lay(cards[0], 0, 3, 'three');
        await _show(
          tester,
          host,
          section,
          size: const Size(375, 667),
          brightness: b,
          lang: 'de',
        );
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$_out/three-long-de-$state-${b.name}.png'),
        );
      });
    }
  }

  // Today's challenge on Explore for every subject: the white "Play".
  for (final Brightness b in Brightness.values) {
    testWidgets('five intro ${b.name}', (tester) async {
      _phone(tester, const Size(402, 874), 62, 34);
      final (_, BetsTestHost host) = await _start(tester);
      await _show(
        tester,
        host,
        const {'id': 'three', 'block': 'three'},
        size: const Size(402, 874),
        brightness: b,
      );
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$_out/five-intro-${b.name}.png'),
      );
    });
  }

  // The challenge played in its card on Explore, before and after an answer:
  // a true or false, and the longest question with several answers.
  for (final (String name, Size size, double top, double bottom) in _phones) {
    for (final (String kind, bool long) in const [
      ('short', false),
      ('long', true),
    ]) {
      for (final bool answered in const [false, true]) {
        final String state = answered ? 'answered' : 'open';
        testWidgets('five step $kind $state $name', (tester) async {
          _phone(tester, size, top, bottom);
          final (_, BetsTestHost host) = await _start(tester);
          final List<Pill> all =
              [
                for (final Pill p in PillBank.cards)
                  if (dailyKindOf(p) == DailyKind.pick &&
                      (p.challenge as PickOne).options.length ==
                          (long ? 3 : 2))
                    p,
              ]..sort(
                (a, c) => c.question.length.compareTo(a.question.length),
              );
          final Set<String> subjects = {};
          final List<Pill> five = [
            for (final Pill p in long ? all : all.skip(all.length ~/ 2))
              if (subjects.add(p.topic)) p,
          ].take(5).toList();
          final Map<String, Object?> section = {
            'id': 'three',
            'block': 'three',
            'source': {
              'ids': [for (final Pill p in five) p.id],
            },
          };
          final List<Pill> cards = _cardsOn(tester, host, section);
          BetsDay.instance.keepDraft('daily:five:open', true);
          if (answered) _lay(cards[0], 0, cards.length, 'five', right: false);
          await _show(
            tester,
            host,
            section,
            size: size,
            brightness: Brightness.dark,
          );
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('$_out/five-step-$kind-$state-$name.png'),
          );
        });
      }
    }
  }

  // The remote slot: formats and heights (a build that knows nothing of it
  // shows its own day).
  final List<(String, String?, Map<String, Object?>)> slots = [
    ('quiz-tall', 'Nature', {'format': 'quiz', 'height': 'tall'}),
    ('quiz-hero', 'Nature', {'format': 'quiz', 'height': 'hero'}),
    ('quiz-compact', 'Nature', {'format': 'quiz', 'height': 'compact'}),
    (
      'quiz-one',
      'Nature',
      {
        'format': 'quiz',
        'count': 1,
        'title': {'en': 'One for Christmas'},
      },
    ),
    (
      'video',
      'History',
      {
        'format': 'video',
        'ids': ['video-eratosthenes'],
      },
    ),
    (
      'video-hero',
      'History',
      {
        'format': 'video',
        'ids': ['video-eratosthenes'],
        'height': 'hero',
      },
    ),
    ('story', 'Nature', {'format': 'story', 'count': 1, 'height': 'tall'}),
    (
      'cards',
      'Nature',
      {
        'format': 'card',
        'count': 3,
        'line': {'en': 'Three to read before dinner.'},
      },
    ),
    (
      'link',
      'Nature',
      {
        'format': 'link',
        'count': 1,
        'link': {'courses': 'nature'},
        'subtitle': {'en': 'A short course, in ten cards.'},
      },
    ),
    ('five-hero', null, {'format': 'quiz', 'height': 'hero'}),
    (
      'five-four',
      null,
      {
        'format': 'quiz',
        'filter': {
          'kinds': ['trueOrFalse'],
        },
        'count': 4,
        'title': {'en': 'True or false: four'},
      },
    ),
  ];
  for (final (String name, String? subject, Map<String, Object?> pick)
      in slots) {
    for (final Brightness b in Brightness.values) {
      testWidgets('slot $name ${b.name}', (tester) async {
        _phone(tester, const Size(402, 874), 62, 34);
        final (_, BetsTestHost host) = await _start(tester, subject: subject);
        await _show(
          tester,
          host,
          {
            'id': 'three',
            'block': 'three',
            'slot': {
              'picks': [
                {'subject': subject == null ? 'all' : '*', ...pick},
              ],
            },
          },
          size: const Size(402, 874),
          brightness: b,
        );
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$_out/slot-$name-${b.name}.png'),
        );
      });
    }
  }
}
