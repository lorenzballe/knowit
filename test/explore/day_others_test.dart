// What the others answered, told on each question of Today's challenge the
// moment it is answered (lib/explore/blocks/bets/day_others.dart): today's
// players as they come in, everybody's answers where today's are too few,
// and plain words where nobody has.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pills_repository.dart' show dateKey;
import 'package:astuto/explore/blocks/bets/answers.dart';
import 'package:astuto/explore/blocks/bets/bets_day.dart';
import 'package:astuto/explore/blocks/bets/daily_deal.dart';
import 'package:astuto/explore/blocks/bets/day_others.dart';
import 'package:astuto/explore/blocks/bets/deal.dart' show answerOf;
import 'package:astuto/explore/blocks/bets/three.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/crowd.dart';
import 'package:astuto/sync/daily_crowd.dart';

import 'bets_host.dart';
import 'core_harness.dart' show serverSays;

/// 2 January 2027: its five ask picks of three, a pair and a share.
final DateTime _day = DateTime(2027, 1, 2, 12);
final List<Pill> _five = DailyDeal.five(_day);
final DailyGame _game = DailyGame.five(dateKey(_day));
final String _key = _game.keyFor([for (final Pill p in _five) p.id]);
final AppLocalizations _l = lookupAppLocalizations(const Locale('en'));

/// [n] players, a quarter of them right on every pick; on a share every one
/// of them guessed nought.
DailyCounts _players(int n) => DailyCounts(
  players: n,
  scores: [n, ...List.filled(50, 0)],
  items: {
    for (final Pill p in _five)
      p.id: switch (p.challenge) {
        PickOne(:final correct, :final options) => DailyItemCounts(
          n: n,
          right: n ~/ 4,
          picks: [
            for (int i = 0; i < options.length; i++)
              i == correct
                  ? n ~/ 4
                  : i == (correct + 1) % options.length
                  ? n - n ~/ 4
                  : 0,
          ],
        ),
        _ => DailyItemCounts(
          n: n,
          right: 0,
          guesses: [n, ...List.filled(10, 0)],
        ),
      },
  },
);

Future<void> _settle(WidgetTester tester) async {
  for (int f = 0; f < 16; f++) {
    await tester.pump(const Duration(milliseconds: 90));
  }
}

/// Today's challenge on Explore, opened on its first question.
Future<BetsTestHost> _open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390 * 2, 3000 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
  BetsDay.resetForTest(clock: () => _day);
  ThreeDays.resetForTest();
  final AppState app = AppState(clock: () => _day);
  await tester.runAsync(app.init);
  await tester.runAsync(BetsDay.instance.load);
  await tester.runAsync(ThreeDays.instance.load);
  final BetsTestHost host = BetsTestHost(app, records: true);
  await tester.pumpWidget(
    betsApp(
      BetsPage(
        host: host,
        sections: [
          ExploreSection.fromJson(const {'id': 'three', 'block': 'three'}),
        ],
      ),
      phone: const Size(390, 3000),
    ),
  );
  await _settle(tester);
  await tester.tap(find.byKey(const ValueKey('five-start')));
  await _settle(tester);
  return host;
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await _settle(tester);
}

/// Answers the question on the screen, right or wrong; a share is said
/// [off] points above its answer.
Future<void> _answer(
  WidgetTester tester,
  Pill p, {
  bool right = true,
  double off = 0,
}) async {
  if (p.challenge case PickOne(:final correct, :final options)) {
    final int at = right ? correct : (correct + 1) % options.length;
    await _tap(tester, 'three-option-${p.id}-$at');
  } else {
    BetsDay.instance.keepDraft(BetsDay.draftKey(kDailyBet, p.id), {
      'g': (answerOf(p)!.value + off).clamp(0, 100),
    });
    await _settle(tester);
  }
  final Finder lock = find.byKey(ValueKey('three-lock-${p.id}'));
  if (lock.evaluate().isNotEmpty) await _tap(tester, 'three-lock-${p.id}');
}

String _whole(int n) => '$n';

void main() {
  setUpAll(loadBetsFonts);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    DailyCrowd.useForTest(null);
    CardCrowd.useForTest(CardCrowd(storeOverride: MemoryCrowdStore()));
  });
  tearDown(() {
    DailyCrowd.useForTest(null, on: false);
    CardCrowd.useForTest(CardCrowd(storeOverride: MemoryCrowdStore()));
  });

  testWidgets('answered, each question says how many got it wrong, and it '
      'moves as others play', (tester) async {
    final MemoryDailyStore store = MemoryDailyStore()..put(_key, _players(40));
    DailyCrowd.useForTest(store);
    await _open(tester);
    int k = 0;
    for (final Pill p in _five) {
      final bool pick = p.challenge is PickOne;
      // Before the answer, nobody else is there.
      expect(find.byType(OthersLine), findsNothing);
      expect(find.byType(OptionShare), findsNothing);
      expect(find.byType(GuessHill), findsNothing);
      final bool right = k++ != 1;
      await _answer(tester, p, right: right, off: 4);
      if (pick) {
        expect(
          find.text(
            right
                ? _l.threeGotWrong(30, _whole(30), _whole(40))
                : _l.threeGotWrongToo(30, _whole(30), _whole(40)),
          ),
          findsOneWidget,
          reason: p.id,
        );
        expect(find.byType(OptionShare), findsWidgets, reason: p.id);
        expect(find.textContaining('75%'), findsWidgets, reason: p.id);
      } else {
        // All forty guessed nought: every one was further off.
        expect(
          find.text(_l.threeCloserThan(40, _whole(40), _whole(40))),
          findsOneWidget,
          reason: p.id,
        );
        expect(find.byType(GuessHill), findsOneWidget, reason: p.id);
      }
      expect(find.byType(LiveDot), findsOneWidget, reason: p.id);
      if (k == 1) {
        // Eight more play while the reader looks at it.
        store.put(_key, _players(48));
        await _settle(tester);
        expect(
          find.text(_l.threeGotWrong(36, _whole(36), _whole(48))),
          findsOneWidget,
        );
        store.put(_key, _players(40));
        await _settle(tester);
      }
      await _tap(tester, 'three-next');
    }
    expect(find.byKey(const ValueKey('three-result')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with few of today, everybody who ever answered the card', (
    tester,
  ) async {
    final Pill first = _five.first;
    final PickOne pick = first.challenge as PickOne;
    DailyCrowd.useForTest(MemoryDailyStore()..put(_key, _players(4)));
    final MemoryCrowdStore cards = MemoryCrowdStore();
    CardCrowd.useForTest(
      CardCrowd(storeOverride: cards)..seed({
        first.id: CrowdStats(
          n: 200,
          right: 50,
          picks: [
            for (int i = 0; i < pick.options.length; i++)
              i == pick.correct ? 50 : 150 ~/ (pick.options.length - 1),
          ],
          scope: CrowdScope.readers,
        ),
      }),
    );
    await _open(tester);
    await _answer(tester, first);
    expect(
      find.text(_l.threeGotWrong(150, _whole(150), _whole(200))),
      findsOneWidget,
    );
    // Not today's: nothing says it is happening now.
    expect(find.byType(LiveDot), findsNothing);
  });

  testWidgets('among the first it says so; without the server, nothing', (
    tester,
  ) async {
    DailyCrowd.useForTest(MemoryDailyStore());
    await _open(tester);
    await _answer(tester, _five.first);
    expect(find.text(_l.threeAmongFirst), findsOneWidget);
    expect(find.byType(OptionShare), findsNothing);

    DailyCrowd.useForTest(null);
    await tester.pumpWidget(const SizedBox());
    await _open(tester);
    await _answer(tester, _five.first);
    expect(find.text(_l.threeAmongFirst), findsNothing);
    expect(find.byType(OptionShare), findsNothing);
    expect(find.byKey(const ValueKey('three-next')), findsOneWidget);
  });

  testWidgets('the document can leave the others out, take the tap for the '
      'answer, and go on by itself', (tester) async {
    serverSays(
      flags: const {'three.others': false, 'three.confirm': false},
      numbers: const {'three.goOn': 3},
    );
    DailyCrowd.useForTest(MemoryDailyStore()..put(_key, _players(40)));
    await _open(tester);
    final Pill first = _five.first;
    await _tap(
      tester,
      'three-option-${first.id}-${(first.challenge as PickOne).correct}',
    );
    // Answered with no second tap, and nobody else on it.
    expect(BetsDay.instance.betOn(kDailyBet, first.id)?.right, isTrue);
    expect(find.byType(OthersLine), findsNothing);
    expect(find.byKey(const ValueKey('three-step-0')), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await _settle(tester);
    expect(find.byKey(const ValueKey('three-step-1')), findsOneWidget);
  });

  test('closer than whom: by tens, the reader’s own ten as half', () {
    final OthersSaid said = OthersSaid(
      stats: CrowdStats(
        n: 20,
        right: 0,
        shares: const [10, 0, 0, 0, 4, 6, 0, 0, 0, 0, 0],
        scope: CrowdScope.today,
      ),
    );
    // The answer is 60: the ten near nought are beaten, the six at 55 not.
    final ({int beaten, int of})? at70 = said.closer(60, 70);
    expect(at70, isNotNull);
    expect(at70!.of, 20);
    expect(at70.beaten, inInclusiveRange(10, 14));
    // Spot on, everybody else was further off but for half of the nearest.
    expect(said.closer(60, 60)!.beaten, greaterThanOrEqualTo(at70.beaten));
    // Furthest of all, nobody was.
    expect(said.closer(0, 100)!.beaten, 0);
    expect(OthersSaid.unknown.closer(60, 60), isNull);
    expect(OthersSaid.unknown.wrong, isNull);
  });

  testWidgets('the light beats while the counts move, then rests', (
    tester,
  ) async {
    Widget dot(Object beat) => Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(),
        child: Center(
          child: LiveDot(color: const Color(0xFFFFFFFF), beat: beat),
        ),
      ),
    );
    await tester.pumpWidget(dot(1));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
    // Lit, not dimmed, once at rest.
    final Container light = tester.widget(find.byType(Container));
    expect((light.decoration! as BoxDecoration).color!.a, closeTo(1, .01));
    await tester.pumpWidget(dot(2));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
  });
}
