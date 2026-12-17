// How the other readers answered a card, on its back once it is answered:
// read as the server writes it, shown only after an answer, under the line
// only as "too few", each kind behind its switch, and fitting the card on
// the smallest phone.
//
//   flutter test test/crowd_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/sync/crowd.dart';
import 'package:astuto/sync/daily_crowd.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/pill_card.dart';

int _docs = 0;

void _take(Map<String, Object?> app) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'crowd-${_docs++}',
      'app': app,
      'strings': <String, Object?>{},
      'explore': null,
      'looks': null,
    }),
  ),
);

Future<void> _loadRealFonts() async {
  final faces = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
    'MaterialIcons':
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  };
  for (final face in faces.entries) {
    final file = File(face.value);
    if (!file.existsSync()) continue;
    final loader = FontLoader(face.key);
    final bytes = await file.readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

Pill _first(bool Function(Pill p) test) =>
    PillBank.cards.firstWhere((p) => p.web == null && test(p));

final Pill _pick = _first(
  (p) => p.challenge is PickOne && (p.challenge as PickOne).options.length == 3,
);
final Pill _side = _first((p) => p.challenge is TakeASide);
final Pill _number = _first(
  (p) => p.challenge is TypeNumber && (p.challenge as TypeNumber).answer > 10,
);

/// What twelve thousand readers did with [_pick]: 64% right.
CrowdStats _bigPick() {
  final int c = (_pick.challenge as PickOne).correct;
  final List<int> picks = List.filled(3, 0);
  picks[c] = 7680;
  picks[(c + 1) % 3] = 3000;
  picks[(c + 2) % 3] = 1320;
  return CrowdStats(n: 12000, right: 7680, picks: picks);
}

void main() {
  setUpAll(_loadRealFonts);
  setUp(() {
    CardCrowd.useForTest(CardCrowd(storeOverride: MemoryCrowdStore()));
  });
  tearDown(Remote.reset);

  group('the counts', () {
    test('are read as the server writes them', () {
      final CrowdStats s = CrowdStats.fromServer({
        'n': 40,
        'r': 26,
        'p': [26, 10, 4],
        'v': {'15': 7, '16': 3, 'z': 1, 'x': 9},
      })!;
      expect(s.n, 40);
      expect(s.rightShare, closeTo(0.65, 1e-9));
      expect(s.pickShare(1), closeTo(0.25, 1e-9));
      expect(s.places, {15: 7, 16: 3, CrowdStats.zero: 1});
      // Under the floor: how many, and nothing else.
      final CrowdStats few = CrowdStats.fromServer({'n': 7})!;
      expect(few.right, isNull);
      expect(few.hasPicks, isFalse);
      expect(CrowdStats.fromServer({'r': 3}), isNull);
    });

    test('a number is placed as the server places it', () {
      expect(CrowdStats.placeOf(100), 20);
      expect(CrowdStats.placeOf(126), 21);
      expect(CrowdStats.placeOf(1000), 30);
      expect(CrowdStats.placeOf(0), CrowdStats.zero);
      expect(CrowdStats.valueOf(20), closeTo(100, 1e-9));
    });

    test('the middle guess is where half the answers reach', () {
      final CrowdStats s = CrowdStats(
        n: 10,
        right: 4,
        places: {14: 2, 15: 4, 20: 4},
      );
      expect(s.middle, closeTo(CrowdStats.valueOf(15), 1e-9));
      final CrowdStats share = CrowdStats.fromDaily(
        const DailyItemCounts(n: 4, right: 1, guesses: [0, 0, 2, 2], sum: 100),
      );
      expect(share.scope, CrowdScope.today);
      expect(share.middle, 25);
    });
  });

  group('what a card knows', () {
    test('today\'s players first, then every reader', () {
      final CardCrowd crowd = CardCrowd.instance;
      crowd.seed({_pick.id: _bigPick()});
      expect(crowd.of(_pick)!.scope, CrowdScope.readers);
      crowd.putToday(
        _pick.id,
        CrowdStats.fromDaily(const DailyItemCounts(n: 300, right: 120)),
      );
      expect(crowd.of(_pick)!.scope, CrowdScope.today);
      expect(crowd.of(_pick)!.n, 300);
    });

    test('each switch takes its part away, and the line moves', () {
      final CardCrowd crowd = CardCrowd.instance;
      crowd.seed({
        _pick.id: _bigPick(),
        _side.id: CrowdStats(n: 50, picks: [30, 20]),
      });
      expect(crowd.least(CrowdScope.readers), 30);
      expect(crowd.least(CrowdScope.today), 5);
      _take({
        'flags': {'crowd.picks': false},
        'tunables': {'crowd.minAnswers': 100, 'crowd.dailyMin': 50},
      });
      expect(crowd.of(_pick), isNull);
      expect(crowd.of(_side), isNotNull);
      expect(crowd.least(CrowdScope.readers), 100);
      expect(crowd.least(CrowdScope.today), 50);
      _take({
        'flags': {'crowd.cards': false},
        // Under the server's floor is not taken.
        'tunables': {'crowd.minAnswers': 3},
      });
      expect(crowd.of(_side), isNull);
      expect(crowd.least(CrowdScope.readers), 30);
    });

    test('a subject is read once, from its shard', () async {
      final MemoryCrowdStore store = MemoryCrowdStore({_pick.id: _bigPick()});
      final CardCrowd crowd = CardCrowd(storeOverride: store);
      CardCrowd.useForTest(crowd);
      await crowd.want(_pick);
      await crowd.want(_pick);
      expect(store.asked, [crowdShardOf(_pick.id)]);
      expect(crowd.of(_pick)!.n, 12000);
    });
  });

  group('on the back', () {
    Future<void> pump(
      WidgetTester tester,
      Pill pill, {
      Answer? given,
      bool flipped = true,
      Size card = const Size(351, 517),
      Size phone = const Size(375, 667),
    }) async {
      tester.view.physicalSize = phone * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.light),
          home: Scaffold(
            body: Center(
              child: SizedBox.fromSize(
                size: card,
                child: PillCard(
                  key: ValueKey((pill.id, given?.response, flipped)),
                  pill: pill,
                  flipped: flipped,
                  given: given,
                  onSave: () {},
                  onShare: () {},
                ),
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> open(WidgetTester tester) async {
      await tester.ensureVisible(find.byKey(const ValueKey('crowd-toggle')));
      await tester.tap(find.byKey(const ValueKey('crowd-toggle')));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('a pick: everybody\'s options, the reader\'s and the right '
        'one picked out — only once answered', (tester) async {
      CardCrowd.instance.seed({_pick.id: _bigPick()});
      final PickOne c = _pick.challenge as PickOne;
      final int wrong = (c.correct + 1) % 3;
      // Not before: a card not answered says nothing of anybody.
      await pump(tester, _pick, flipped: false);
      expect(find.byKey(const ValueKey('crowd-toggle')), findsNothing);
      expect(find.byKey(const ValueKey('crowd-panel')), findsNothing);

      await pump(tester, _pick, given: Answer('$wrong', confidence: 70));
      expect(find.byKey(const ValueKey('crowd-toggle')), findsOneWidget);
      // Beside the verdict, as it always was: wrong, and not alone.
      expect(
        find.textContaining('36% of readers got it wrong too'),
        findsOneWidget,
      );
      await open(tester);
      expect(find.byKey(const ValueKey('crowd-panel')), findsOneWidget);
      expect(find.text('64% got it right'), findsOneWidget);
      expect(find.text('12,000 answers'), findsOneWidget);
      for (int i = 0; i < 3; i++) {
        expect(find.byKey(ValueKey('crowd-bar-$i')), findsOneWidget);
      }
      expect(find.text('64%'), findsOneWidget);
      expect(find.text('25%'), findsOneWidget);
      expect(find.text('11%'), findsOneWidget);
      expect(
        tester.getSemantics(find.byKey(ValueKey('crowd-bar-$wrong'))).label,
        contains('You'),
      );
      expect(
        tester
            .getSemantics(find.byKey(ValueKey('crowd-bar-${c.correct}')))
            .label,
        contains('Right answer'),
      );
      await tester.tap(find.byKey(const ValueKey('back-to-answer')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('crowd-panel')), findsNothing);
    });

    testWidgets('under the line it says so, plainly, and how many so far', (
      tester,
    ) async {
      CardCrowd.instance.seed({_pick.id: const CrowdStats(n: 7)});
      await pump(
        tester,
        _pick,
        given: Answer('${(_pick.challenge as PickOne).correct}'),
      );
      // No share beside the verdict: a share of seven says nothing.
      expect(find.textContaining('of readers got it'), findsNothing);
      await open(tester);
      expect(find.byKey(const ValueKey('crowd-few')), findsOneWidget);
      expect(find.text('7 readers have answered so far.'), findsOneWidget);
      expect(find.byKey(const ValueKey('crowd-bar-0')), findsNothing);
    });

    testWidgets('with "too few" switched off, under the line there is '
        'nothing at all', (tester) async {
      _take({
        'flags': {'crowd.few': false},
      });
      CardCrowd.instance.seed({_pick.id: const CrowdStats(n: 7)});
      await pump(tester, _pick, given: const Answer('0'));
      expect(find.byKey(const ValueKey('crowd-toggle')), findsNothing);
    });

    testWidgets('a debate: which side readers took, never right or wrong', (
      tester,
    ) async {
      CardCrowd.instance.seed({
        _side.id: const CrowdStats(n: 9000, picks: [5220, 3780]),
      });
      await pump(tester, _side, given: const Answer('0'));
      expect(find.text('What others say'), findsOneWidget);
      await open(tester);
      expect(find.text('58% took your side'), findsOneWidget);
      expect(find.text('58%'), findsOneWidget);
      expect(find.text('42%'), findsOneWidget);
      expect(find.textContaining('got it right'), findsNothing);
    });

    testWidgets('a number: where the guesses fell, and the middle one', (
      tester,
    ) async {
      final num answer = (_number.challenge as TypeNumber).answer;
      final int at = CrowdStats.placeOf(answer);
      CardCrowd.instance.seed({
        _number.id: CrowdStats(
          n: 4000,
          right: 1400,
          places: {
            at - 6: 300,
            at - 2: 900,
            at: 1400,
            at + 2: 1000,
            at + 9: 400,
          },
        ),
      });
      await pump(tester, _number, given: Answer('${answer * 2}'));
      await open(tester);
      expect(find.text('35% got it right'), findsOneWidget);
      expect(find.textContaining('Middle guess:'), findsOneWidget);
      expect(find.text('Answer'), findsOneWidget);
    });
  });

  group('fits the card on the smallest phone', () {
    // The backs with the most to say, among the cards with options or
    // sides: the longest options, the longest answers.
    final List<Pill> fullest = () {
      final List<Pill> asks = [
        for (final p in PillBank.cards)
          if (p.web == null &&
              (p.challenge is PickOne || p.challenge is TakeASide))
            p,
      ];
      int options(Pill p) => switch (p.challenge) {
        PickOne(:final options) => options.join().length,
        TakeASide(:final positions) => positions.join().length,
        _ => 0,
      };
      final List<Pill> byOptions = [...asks]
        ..sort((a, b) => options(b).compareTo(options(a)));
      final List<Pill> byAnswer = [...asks]
        ..sort((a, b) => b.answer.length.compareTo(a.answer.length));
      return {...byOptions.take(12), ...byAnswer.take(8)}.toList();
    }();

    testWidgets('the panel opened never makes the back scroll', (tester) async {
      tester.view.physicalSize = const Size(375, 667) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final List<String> scrolled = [];
      for (final Pill pill in fullest) {
        final int n = switch (pill.challenge) {
          PickOne(:final options) => options.length,
          TakeASide(:final positions) => positions.length,
          _ => 2,
        };
        CardCrowd.instance.seed({
          pill.id: CrowdStats(
            n: 12000,
            right: pill.isGraded ? 6000 : null,
            picks: [for (int i = 0; i < n; i++) 12000 ~/ n],
          ),
        });
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildAstutoTheme(Brightness.dark),
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 351,
                  height: 517,
                  child: PillCard(
                    key: ValueKey(pill.id),
                    pill: pill,
                    flipped: true,
                    given: const Answer('1', confidence: 70),
                    onSave: () {},
                    onShare: () {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 600));
        double needed() {
          double extent = 0;
          for (final e
              in find
                  .descendant(
                    of: find.byType(PillCard),
                    matching: find.byType(Scrollable),
                  )
                  .evaluate()) {
            final p =
                ((e as StatefulElement).state as ScrollableState).position;
            if (p.hasContentDimensions && p.axis == Axis.vertical) {
              extent += p.maxScrollExtent;
            }
          }
          return extent;
        }

        // The line that opens it costs the answer no scrolling either.
        if (needed() > 0) scrolled.add('${pill.id} answer (+${needed()})');
        await tester.tap(find.byKey(const ValueKey('crowd-toggle')));
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.byKey(const ValueKey('crowd-panel')), findsOneWidget);
        double extent = 0;
        for (final e
            in find
                .descendant(
                  of: find.byType(PillCard),
                  matching: find.byType(Scrollable),
                )
                .evaluate()) {
          final p = ((e as StatefulElement).state as ScrollableState).position;
          if (p.hasContentDimensions && p.axis == Axis.vertical) {
            extent += p.maxScrollExtent;
          }
        }
        if (extent > 0) scrolled.add('${pill.id} (+${extent.round()})');
      }
      expect(scrolled, isEmpty);
    });
  });
}
