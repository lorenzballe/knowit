// Photographs the crowd on the cards as it will look once there are many
// readers: a made-up crowd of twelve thousand, never shown to anybody, set
// in the stores the app reads (MemoryDailyStore, CardCrowd) — a close split
// and a lopsided one on picks, a share played on the track, a number,
// a debate, and a card too few have answered.
//
// The day's challenge at its result, "Question by question", and its cards
// read back after it ("See the why"); a card of Today's and one of
// Explore's turned over with the crowd open; a debate's back and the Pick a
// side shelf once leant; the card under the line. On a 402×874 phone (62
// over, 34 under) and a 375×667 one (20 over), light and dark, in Italian
// and English.
//
//   SHOTS=/some/folder flutter test tool/crowd_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart' show dateKey;
import 'package:astuto/data/themed_shelves.dart';
import 'package:astuto/explore/blocks/bets/answers.dart' show plainResponse;
import 'package:astuto/explore/blocks/bets/bets_day.dart';
import 'package:astuto/explore/blocks/bets/daily_deal.dart';
import 'package:astuto/explore/blocks/bets/deal.dart' show answerOf;
import 'package:astuto/explore/blocks/bets/three.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/screens/deck_viewer_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/crowd.dart';
import 'package:astuto/sync/daily_crowd.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/pill_card.dart';
import 'package:astuto/widgets/signature_shelves.dart';

import '../test/explore/bets_host.dart';

final String _out =
    Platform.environment['SHOTS'] ??
    '/tmp/claude-0/s/601910392173/scratchpad/crowd';

/// The phones: size, the bar over and the bar under.
const List<(String, Size, double, double)> _phones = [
  ('402', Size(402, 874), 62, 34),
  ('375', Size(375, 667), 20, 0),
];

const List<String> _langs = ['en', 'it'];

/// A day whose five have two picks and a share at least, so every kind the
/// day's challenge asks is on the pictures.
final DateTime _day = () {
  for (int d = 0; d < 120; d++) {
    final DateTime at = DateTime(2026, 10, 18 + d, 12);
    final List<Pill> five = DailyDeal.five(at);
    final int picks = five.where((p) => p.challenge is PickOne).length;
    if (picks >= 2 && picks < five.length) return at;
  }
  return DateTime(2026, 10, 18, 12);
}();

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

// ── The made-up crowd ────────────────────────────────────────────────────

const int _players = 12000;

/// [total] spread over [n] places as a bell round [mean], [sd] wide.
List<int> _bell(int n, double mean, double sd, int total) {
  final List<double> w = [
    for (int i = 0; i < n; i++)
      math.exp(-math.pow(i - mean, 2) / (2 * sd * sd)),
  ];
  final double all = w.fold(0, (s, v) => s + v);
  final List<int> out = [for (final v in w) (v / all * total).floor()];
  final int left = total - out.fold(0, (s, v) => s + v);
  out[mean.round().clamp(0, n - 1)] += left;
  return out;
}

/// The options of a pick, as [shares] of the crowd: the right one first.
List<int> _split(PickOne c, List<double> shares, int total) {
  final List<int> out = List.filled(c.options.length, 0);
  int k = 0;
  for (int i = 0; i < c.options.length; i++) {
    final int at = (c.correct + i) % c.options.length;
    out[at] = (shares[k++ % shares.length] * total).round();
  }
  return out;
}

/// Twelve thousand players of [five]: the first pick split close, the
/// second lopsided, every share guessed a little high.
DailyCounts _dayCrowd(List<Pill> five) {
  final Map<String, DailyItemCounts> items = {};
  int picks = 0;
  for (final Pill p in five) {
    switch (p.challenge) {
      case PickOne c:
        final List<double> shares = picks++ == 0
            ? (c.options.length == 2 ? [0.52, 0.48] : [0.44, 0.41, 0.15])
            : (c.options.length == 2 ? [0.87, 0.13] : [0.81, 0.13, 0.06]);
        final List<int> by = _split(c, shares, _players - 1);
        items[p.id] = DailyItemCounts(
          n: _players - 1,
          right: by[c.correct],
          picks: by,
        );
      default:
        final double answer = answerOf(p)?.value ?? 40;
        final List<int> by = _bell(11, (answer + 9) / 10, 1.5, _players - 1);
        double sum = 0;
        for (int i = 0; i < 11; i++) {
          sum += by[i] * math.min(100, i * 10 + 5);
        }
        final int near = by[(answer / 10).floor().clamp(0, 10)];
        items[p.id] = DailyItemCounts(
          n: _players - 1,
          right: near,
          guesses: by,
          sum: sum,
        );
    }
  }
  return DailyCounts(
    players: _players - 1,
    scores: _bell(51, 27, 9, _players - 1),
    items: items,
  );
}

({bool right, int points, int? pick, double? guess}) _judge(
  String id,
  String said,
) {
  final Pill p = PillBank.byId(id)!;
  final bool pick = p.challenge is PickOne;
  return (
    right: p.challenge.accepts(said),
    points: dailyPoints(p, said),
    pick: pick ? int.parse(said) : null,
    guess: pick ? null : double.parse(said),
  );
}

/// Today's five played as a reader might, four of them right.
Future<void> _playedFive(AppState app, List<Pill> five) async {
  for (final (int i, Pill p) in five.indexed) {
    final bool aim = i != 2;
    final String said = switch (p.challenge) {
      PickOne(:final correct, :final options) =>
        '${aim ? correct : (correct + 1) % options.length}',
      _ => plainResponse(
        ((answerOf(p)?.value ?? 50) + (aim ? 2 : 30))
            .roundToDouble()
            .clamp(0, 100)
            .toDouble(),
      ),
    };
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
          'of': five.length,
          'game': 'five',
        },
      ),
    );
    await app.recordAnswer(p.id, said);
  }
  BetsDay.instance.keepDraft('daily:five:at', five.length);
}

// ── The cards of every reader, outside the day ──────────────────────────

Pill _card(bool Function(Pill p) test, {int skip = 0}) => PillBank.cards
    .where((p) => p.web == null && p.scene == null && test(p))
    .elementAt(skip);

/// A lopsided pick, met on Today: most readers right, this one not.
final Pill _todayPick = _card(
  (p) =>
      p.challenge is PickOne &&
      (p.challenge as PickOne).options.length == 3 &&
      p.answer.length < 260,
  skip: 4,
);

/// A number, met on Explore.
final Pill _exploreNumber = _card(
  (p) =>
      p.challenge is TypeNumber &&
      (p.challenge as TypeNumber).answer >= 20 &&
      p.answer.length < 240,
  skip: 2,
);

/// A debate.
final Pill _debate = _card(
  (p) => p.challenge is TakeASide && p.answer.length < 260,
  skip: 1,
);

/// A card too few have answered.
final Pill _fresh = _card(
  (p) => p.challenge is PickOne && p.answer.length < 240,
  skip: 9,
);

Map<String, CrowdStats> _everyReader() {
  final PickOne pick = _todayPick.challenge as PickOne;
  final List<int> picks = _split(pick, [0.86, 0.09, 0.05], 12480);
  final num answer = (_exploreNumber.challenge as TypeNumber).answer;
  final int at = CrowdStats.placeOf(answer);
  final List<int> spread = _bell(17, 9.5, 2.6, 8240);
  final Map<int, int> places = {
    for (int i = 0; i < 17; i++)
      if (spread[i] > 0) at - 8 + i: spread[i],
  };
  final int nearby = [for (int d = -1; d <= 1; d++) places[at + d] ?? 0]
      .fold(0, (s, v) => s + v);
  return {
    _todayPick.id: CrowdStats(
      n: 12480,
      right: picks[pick.correct],
      picks: picks,
    ),
    _exploreNumber.id: CrowdStats(n: 8240, right: nearby, places: places),
    _debate.id: const CrowdStats(n: 9120, picks: [4742, 4378]),
    _fresh.id: const CrowdStats(n: 7),
  };
}

// ── The frame ────────────────────────────────────────────────────────────

Widget _app(Widget home, Brightness b, String lang) =>
    betsApp(home, brightness: b, locale: Locale(lang));

/// [pill] turned over, as the deck holds it on [phone].
Widget _cardOn(
  BuildContext context,
  Pill pill,
  Answer given,
  Size phone,
  double top,
  double bottom,
) {
  final double w = phone.width - 24;
  final double h = phone.height - top - bottom - 150;
  return Scaffold(
    backgroundColor: context.p.surface,
    body: Padding(
      padding: EdgeInsets.only(top: top + 70, bottom: bottom + 80),
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: w,
          height: h,
          child: PillCard(
            key: ValueKey(pill.id),
            pill: pill,
            flipped: true,
            given: given,
            onSave: () {},
            onShare: () {},
          ),
        ),
      ),
    ),
  );
}

Future<void> _openCrowd(WidgetTester tester) async {
  final Finder toggle = find.byKey(const ValueKey('crowd-toggle'));
  expect(toggle, findsOneWidget);
  await tester.ensureVisible(toggle);
  await tester.tap(toggle, warnIfMissed: false);
  await _settle(tester, 10);
  expect(find.byKey(const ValueKey('crowd-panel')), findsOneWidget);
}

Future<void> _shoot(WidgetTester tester, String name) async {
  expect(tester.takeException(), isNull);
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('$_out/$name.png'),
  );
}

void main() {
  setUpAll(() async {
    await loadBetsFonts();
    // Where the app keeps files, which a test has no plugin for.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => Directory.systemTemp.createTempSync('crowd').path,
        );
  });
  tearDown(() {
    // ignore: invalid_use_of_visible_for_testing_member
    DailyCrowd.useForTest(null, on: false);
  });

  for (final (String phone, Size size, double top, double bottom) in _phones) {
    for (final Brightness b in Brightness.values) {
      for (final String lang in _langs) {
        final String tag = '$phone-${b.name}-$lang';

        Future<(AppState, BetsTestHost, List<Pill>)> day(
          WidgetTester tester,
        ) async {
          _phone(tester, size, top, bottom);
          // ignore: invalid_use_of_visible_for_testing_member
          SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
          // ignore: invalid_use_of_visible_for_testing_member
          BetsDay.resetForTest(clock: () => _day);
          // ignore: invalid_use_of_visible_for_testing_member
          ThreeDays.resetForTest();
          // ignore: invalid_use_of_visible_for_testing_member
          CardCrowd.useForTest(CardCrowd(storeOverride: MemoryCrowdStore()));
          final AppState app = AppState(clock: () => _day);
          await tester.runAsync(app.init);
          await tester.runAsync(BetsDay.instance.load);
          await tester.runAsync(ThreeDays.instance.load);
          final List<Pill> five = DailyDeal.five(_day);
          final MemoryDailyStore store = MemoryDailyStore(judge: _judge);
          store.put(
            DailyGame.five(dateKey(_day)).keyFor([for (final p in five) p.id]),
            _dayCrowd(five),
          );
          // ignore: invalid_use_of_visible_for_testing_member
          DailyCrowd.useForTest(store);
          await tester.runAsync(() => _playedFive(app, five));
          return (app, BetsTestHost(app, language: lang), five);
        }

        Widget result(BetsTestHost host) => Scaffold(
          body: SafeArea(
            child: BetsPage(
              host: host,
              sections: [
                ExploreSection.fromJson(const {
                  'id': 'three',
                  'block': 'three',
                }),
              ],
            ),
          ),
        );

        testWidgets('the day\'s result, $tag', (tester) async {
          final (_, BetsTestHost host, _) = await day(tester);
          await tester.pumpWidget(_app(result(host), b, lang));
          await _settle(tester, 20);
          await _shoot(tester, 'day-result-$tag');
          // Question by question, and the first two of them.
          await tester.tap(find.byKey(const ValueKey('three-each')));
          await _settle(tester, 16);
          await _shoot(tester, 'day-review-$tag');
          await tester.drag(
            find.byType(DraggableScrollableSheet),
            const Offset(0, -520),
          );
          await _settle(tester, 16);
          await _shoot(tester, 'day-review-more-$tag');
        });

        for (final String which in ['pick', 'share']) {
          testWidgets('see the why, a $which, $tag', (tester) async {
            final (AppState app, BetsTestHost host, List<Pill> five) =
                await day(tester);
            // The result once, so today's players reach the cards.
            await tester.pumpWidget(_app(result(host), b, lang));
            await _settle(tester, 20);
            final int at = five.indexWhere(
              (p) => (p.challenge is PickOne) == (which == 'pick'),
            );
            await tester.pumpWidget(
              _app(
                DeckViewerScreen(
                  app: app,
                  deck: five,
                  title: 'Explore',
                  initialIndex: at,
                  countsAsRead: true,
                  source: 'explore review',
                ),
                b,
                lang,
              ),
            );
            await _settle(tester, 16);
            // Turned over: a tap on the card.
            final Rect card = tester.getRect(find.byType(PillCard).first);
            await tester.tapAt(Offset(card.center.dx, card.top + 60));
            await _settle(tester, 16);
            await _openCrowd(tester);
            await _shoot(tester, 'why-$which-$tag');
          });
        }

        Future<void> back(
          WidgetTester tester,
          Pill pill,
          Answer given,
          String name, {
          bool open = true,
        }) async {
          _phone(tester, size, top, bottom);
          // ignore: invalid_use_of_visible_for_testing_member
          CardCrowd.useForTest(CardCrowd(storeOverride: MemoryCrowdStore()));
          // ignore: invalid_use_of_visible_for_testing_member
          CardCrowd.instance.seed(_everyReader());
          await tester.pumpWidget(
            _app(
              Builder(
                builder: (context) =>
                    _cardOn(context, pill, given, size, top, bottom),
              ),
              b,
              lang,
            ),
          );
          await _settle(tester, 16);
          if (open) await _openCrowd(tester);
          await _shoot(tester, '$name-$tag');
        }

        testWidgets('a card of Today, turned, $tag', (tester) async {
          final PickOne c = _todayPick.challenge as PickOne;
          final Answer wrong = Answer(
            '${(c.correct + 1) % c.options.length}',
            confidence: 70,
          );
          await back(tester, _todayPick, wrong, 'today-back-line', open: false);
          await back(tester, _todayPick, wrong, 'today-back');
        });

        testWidgets('a number on Explore, turned, $tag', (tester) async {
          final num answer = (_exploreNumber.challenge as TypeNumber).answer;
          await back(
            tester,
            _exploreNumber,
            Answer(plainResponse((answer * 1.6).roundToDouble())),
            'explore-number',
          );
        });

        testWidgets('a debate, turned, $tag', (tester) async {
          await back(
            tester,
            _debate,
            const Answer('0', confidence: 75),
            'debate-back',
          );
        });

        testWidgets('too few yet, $tag', (tester) async {
          await back(
            tester,
            _fresh,
            Answer('${(_fresh.challenge as PickOne).correct}'),
            'few',
          );
        });

        testWidgets('the Pick a side shelf, leant, $tag', (tester) async {
          _phone(tester, size, top, bottom);
          // ignore: invalid_use_of_visible_for_testing_member
          CardCrowd.useForTest(CardCrowd(storeOverride: MemoryCrowdStore()));
          final List<Pill> sides = [
            _debate,
            ...PillBank.cards
                .where((p) => p.challenge is TakeASide && p.id != _debate.id)
                .take(2),
          ];
          // ignore: invalid_use_of_visible_for_testing_member
          CardCrowd.instance.seed({
            for (final (int i, Pill p) in sides.indexed)
              p.id: CrowdStats(
                n: 9120 - i * 1300,
                picks: [
                  [4742, 2190, 6100][i],
                  [4378, 5630, 1720 - i * 1300 + 1300][i],
                ],
              ),
          });
          final Map<String, Answer> given = {
            sides[0].id: const Answer('0', confidence: 75),
            sides[1].id: const Answer('1', confidence: 90),
          };
          await tester.pumpWidget(
            _app(
              Builder(
                builder: (context) => Scaffold(
                  backgroundColor: context.p.surface,
                  body: Padding(
                    padding: EdgeInsets.only(top: top + 40),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: SignatureRow(
                        shelf: ThemedShelf(ShelfTheme.debates, 0, sides),
                        isRead: (_) => false,
                        onOpen: (_, _) {},
                        answerOf: (p) => given[p.id],
                        onLean: (_, _, _) {},
                      ),
                    ),
                  ),
                ),
              ),
              b,
              lang,
            ),
          );
          await _settle(tester, 30);
          await _shoot(tester, 'debate-shelf-$tag');
        });
      }
    }
  }
}
