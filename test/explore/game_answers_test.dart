// A card met inside one of Explore's games is answered there once, and
// never again for credit: a claim said true or false in Sixty seconds is
// its card's answer, given the moment it is said; a claim the time ran out
// on, two figures compared in Which is bigger, a true claim shown as what
// happened in In order have their answer shown, and the card takes none
// afterwards. Opened from the game, the card says how it went, or comes up
// on its back. A card that comes back for review is asked again, as ever.
//
//   flutter test test/explore/game_answers_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/analytics.dart';
import 'package:astuto/data/dated_lines.dart';
import 'package:astuto/data/explore_mix.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/bets/answers.dart';
import 'package:astuto/explore/blocks/bets/bet_host.dart';
import 'package:astuto/explore/blocks/bets/bets_day.dart';
import 'package:astuto/explore/blocks/bets/bigger.dart';
import 'package:astuto/explore/blocks/bets/deal.dart';
import 'package:astuto/explore/blocks/core/quick_games_block.dart';
import 'package:astuto/explore/blocks/core/shelves.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/explore/blocks/core/shelf_blocks.dart'
    show spotCommitter;
import 'package:astuto/screens/deck_viewer_screen.dart';
import 'package:astuto/screens/pill_detail_screen.dart';
import 'package:astuto/widgets/explore/work_it_out.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/explore_play.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/explore/sixty_seconds.dart';
import 'package:astuto/widgets/explore/time_games.dart';
import 'package:astuto/widgets/pill_card.dart';

import 'core_harness.dart';

/// The Explore screen's own way with a game's answers: recorded as the
/// card's, the card counted read; an answer shown, the card closed to one.
class _Recording extends CoreHost implements BetHost {
  _Recording(super.app);

  @override
  Future<void> commit(Pill pill, String response) async {
    await super.commit(pill, response);
    await app.recordAnswer(pill.id, response);
    await app.markReadElsewhere(pill.id);
  }

  @override
  Future<void> commitSure(Pill pill, String response, int confidence) async {
    answered.add((pill.id, response));
    await app.recordAnswer(pill.id, response, confidence: confidence);
    await app.markReadElsewhere(pill.id);
  }

  @override
  void revealed(ExploreSection section, Pill pill) => app.markRevealed(pill.id);
}

ExploreSection get _challenges =>
    ExploreSection.fromJson({'id': 'quick-games', 'block': 'quick-games'});

/// The response [pill]'s own challenge takes for its right answer.
String _right(Pill pill) => '${(pill.challenge as PickOne).correct}';

/// A true-or-false card nobody has met.
Pill _claim([int skip = 0]) => PillBank.live
    .where((p) => isTrueOrFalse(p) && !p.hasPage && p.scene == null)
    .skip(skip)
    .first;

void main() {
  setUpAll(loadFonts);
  setUp(() {
    // ignore: invalid_use_of_visible_for_testing_member
    ExplorePlay.resetForTest();
    BetsDay.resetForTest();
    Analytics.useForTest(null);
  });

  group('Sixty seconds', () {
    Future<void> pumpChallenges(WidgetTester tester, CoreHost host) async {
      host.pushScreen = (route) => tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(route);
      await pumpSections(tester, host, [_challenges]);
    }

    Pill front(WidgetTester tester) {
      final Finder claim = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('sixty-claim-'),
      );
      final String id = (tester.widget(claim).key! as ValueKey<String>).value
          .substring('sixty-claim-'.length);
      return PillBank.byId(id)!;
    }

    Future<void> say(WidgetTester tester, {required bool right}) async {
      final bool truth = trueOrFalseAnswer(front(tester));
      await tester.tap(
        find.byKey(ValueKey(truth == right ? 'sixty-true' : 'sixty-false')),
      );
      await tester.pump(const Duration(milliseconds: 350));
    }

    testWidgets('each claim said is its card\'s answer, once; the claims the '
        'time ran out on are shown, and closed; nothing said to the cards '
        'afterwards counts', (tester) async {
      final AppState app = await readyApp();
      final _Recording host = _Recording(app);
      final List<Pill> claims = ExploreShelves.of(host).mix.sixty;
      expect(claims, hasLength(8));
      await pumpChallenges(tester, host);
      await tester.tap(find.byKey(const ValueKey('challenge-sixty')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 300));
      for (int i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      // Five said, three right and two wrong; the clock takes the rest.
      for (int i = 0; i < 5; i++) {
        await say(tester, right: i < 3);
      }
      await tester.pump(const Duration(seconds: 60));
      for (int i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byKey(const ValueKey('sixty-end')), findsOneWidget);

      // The five said are the cards' answers, as the cards take them.
      for (int i = 0; i < 5; i++) {
        final Pill p = claims[i];
        final Answer? a = app.answerFor(p.id);
        expect(a, isNotNull, reason: 'claim $i said');
        expect(p.challenge.accepts(a!.response), i < 3);
        expect(a.confidence, isNull);
        expect(app.isRevealed(p.id), isFalse);
      }
      expect(app.judgements, hasLength(5));
      expect(app.puzzlesRight, 3);
      // The three the time ran out on: shown at the end, never answered.
      for (int i = 5; i < 8; i++) {
        expect(app.answerFor(claims[i].id), isNull);
        expect(app.isRevealed(claims[i].id), isTrue);
        expect(app.seenIds, contains(claims[i].id));
      }
      // The round's own score and record stand as they were.
      expect(app.sixtyBest, 3);

      // Every card opened again and answered right, knowing the answer:
      // nothing more is judged, scored or counted right.
      final int score = app.score.total;
      for (final Pill p in claims) {
        await app.recordAnswer(p.id, _right(p), confidence: 90);
      }
      expect(app.judgements, hasLength(5));
      expect(app.puzzlesRight, 3);
      expect(app.score.total, score);
      for (int i = 5; i < 8; i++) {
        expect(app.answerFor(claims[i].id), isNull);
      }
    });

    test('a round counts a claim once, the time\'s run-outs revealed at the '
        'end, and a round shown again as it ended says nothing again', () {
      final List<Pill> pills = [for (int i = 0; i < 8; i++) _claim(i)];
      final List<(String, String)> said = [];
      final List<String> shown = [];
      final SixtyRound round = SixtyRound(
        pills,
        onCommit: (p, r) => said.add((p.id, r)),
        onRevealed: (p) => shown.add(p.id),
      )..start();
      round.answer(true);
      round.answer(false);
      expect(said, [
        (pills[0].id, '${trueOrFalseIndex(pills[0], true)}'),
        (pills[1].id, '${trueOrFalseIndex(pills[1], false)}'),
      ]);
      expect(shown, isEmpty);
      round.finish(60);
      expect(shown, [for (final Pill p in pills.skip(2)) p.id]);
      // Over: nothing more is taken.
      expect(round.answer(true), isFalse);
      expect(said, hasLength(2));

      final List<Object> again = [];
      final SixtyRound kept = SixtyRound(
        pills,
        onCommit: (p, r) => again.add(p),
        onRevealed: again.add,
      );
      expect(kept.restore(), isTrue);
      expect(again, isEmpty);
    });
  });

  group('a card whose answer was shown', () {
    test('takes no answer, keeps none, and stays so after a restart', () async {
      SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
      final AppState app = AppState();
      await app.init();
      final Pill p = _claim();
      await app.markRevealed(p.id);
      expect(app.isRevealed(p.id), isTrue);
      expect(app.seenIds, contains(p.id));
      final int score = app.score.total;
      await app.recordAnswer(p.id, _right(p));
      expect(app.answerFor(p.id), isNull);
      expect(app.judgements, isEmpty);
      expect(app.score.total, score);

      final AppState again = AppState();
      await again.init();
      expect(again.isRevealed(p.id), isTrue);
      await again.recordAnswer(p.id, _right(p));
      expect(again.answerFor(p.id), isNull);
      expect(again.judgements, isEmpty);
    });

    test(
      'a card answered stays answered: revealing it changes nothing',
      () async {
        SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
        final AppState app = AppState();
        await app.init();
        final Pill p = _claim();
        await app.recordAnswer(p.id, _right(p));
        await app.markRevealed(p.id);
        expect(app.isRevealed(p.id), isFalse);
        expect(app.revealedIds, isNot(contains(p.id)));
        expect(app.answerFor(p.id)!.response, _right(p));
      },
    );

    test('a card answered in a game comes back for review and is asked '
        'again then', () async {
      DateTime now = DateTime(2026, 12, 17, 10);
      final AppState app = await readyApp(const {}, () => now);
      final _Recording host = _Recording(app);
      final Pill p = _claim();
      final SixtyRound round = SixtyRound([p], onCommit: host.commit)..start();
      round.answer(trueOrFalseAnswer(p));
      await pumpEventQueue();
      expect(app.judgements, hasLength(1));
      // Not due yet: the game's answer stands.
      await app.recordAnswer(p.id, _right(p));
      expect(app.judgements, hasLength(1));

      now = now.add(Duration(days: kReviewLadder[1] + 1));
      final AppState later = AppState(clock: () => now);
      await later.init();
      expect(later.isDueForReview(p.id), isTrue);
      await later.recordAnswer(p.id, _right(p));
      expect(later.judgements, hasLength(2));
    });
  });

  group('the viewer', () {
    Future<AppState> view(
      WidgetTester tester,
      Pill card,
      Future<void> Function(AppState app) before,
    ) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
      final AppState app = AppState();
      await app.init();
      await before(app);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          home: DeckViewerScreen(
            app: app,
            deck: [card],
            title: 'Explore',
            countsAsRead: true,
            source: 'explore',
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      return app;
    }

    Finder face(Pill card, {required bool back}) => find.byWidgetPredicate(
      (w) => w is PillCard && w.pill.id == card.id && w.flipped == back,
    );

    testWidgets('a claim said in Sixty seconds opens answered, and takes no '
        'other answer', (tester) async {
      final Pill card = _claim();
      final AppState app = await view(
        tester,
        card,
        (app) => app.recordAnswer(card.id, _right(card)),
      );
      expect(
        find.descendant(
          of: face(card, back: false),
          matching: find.text('You got it'),
        ),
        findsOneWidget,
      );
      final PillCard front = tester.widget<PillCard>(face(card, back: false));
      expect(front.onAnswer, isNull);
      expect(app.judgements, hasLength(1));
    });

    testWidgets('a card whose answer a game showed comes up on its back, and '
        'takes no answer', (tester) async {
      final Pill card = _claim();
      final AppState app = await view(
        tester,
        card,
        (app) => app.markRevealed(card.id),
      );
      expect(face(card, back: true), findsOneWidget);
      // Turned to its front, its options take nothing.
      await tester.tap(face(card, back: true));
      await tester.pumpAndSettle();
      final PillCard front = tester.widget<PillCard>(face(card, back: false));
      expect(front.onAnswer, isNull);
      final PickOne pick = card.challenge as PickOne;
      await tester.tap(
        find
            .descendant(
              of: face(card, back: false),
              matching: find.text(pick.options[pick.correct]),
            )
            .first,
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(app.answerFor(card.id), isNull);
      expect(app.judgements, isEmpty);
    });

    testWidgets('a card never shown in a game is answered as ever', (
      tester,
    ) async {
      final Pill card = _claim();
      await view(tester, card, (_) async {});
      expect(face(card, back: true), findsNothing);
      final PillCard front = tester.widget<PillCard>(face(card, back: false));
      expect(front.onAnswer, isNotNull);
    });

    testWidgets('a card turned over unanswered has its answer shown: turned '
        'back, it takes no answer, and none is kept', (tester) async {
      final Pill card = _claim();
      final AppState app = await view(tester, card, (_) async {});
      await tester.tap(face(card, back: false));
      await tester.pumpAndSettle();
      expect(face(card, back: true), findsOneWidget);
      expect(app.isRevealed(card.id), isTrue);
      await tester.tap(face(card, back: true));
      await tester.pumpAndSettle();
      final PillCard front = tester.widget<PillCard>(face(card, back: false));
      expect(front.onAnswer, isNull);
      await app.recordAnswer(card.id, _right(card));
      expect(app.answerFor(card.id), isNull);
      expect(app.judgements, isEmpty);
    });

    testWidgets('a card answered here, then turned, is not revealed: its '
        'answer stands', (tester) async {
      final Pill card = _claim();
      final AppState app = await view(
        tester,
        card,
        (app) => app.recordAnswer(card.id, _right(card)),
      );
      await tester.tap(face(card, back: false));
      await tester.pumpAndSettle();
      expect(app.isRevealed(card.id), isFalse);
      expect(app.judgements, hasLength(1));
    });

    testWidgets('a saved card opened on its page shows its answer: it is '
        'closed to an answer for credit', (tester) async {
      final Pill card = _claim();
      SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
      final AppState app = AppState();
      await app.init();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          home: PillDetailScreen(pill: card, app: app),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(app.isRevealed(card.id), isTrue);
      await app.recordAnswer(card.id, _right(card));
      expect(app.judgements, isEmpty);
    });
  });

  test('Spot the false one: the pick is the card\'s answer, the other three '
      'are shown and closed', () async {
    final AppState app = await readyApp();
    final _Recording host = _Recording(app);
    final List<Pill> claims = [for (int i = 0; i < 4; i++) _claim(i)];
    final SpotTheFalse spot = SpotTheFalse(claims);
    spotCommitter(host, spot)(
      claims[0],
      '${trueOrFalseIndex(claims[0], false)}',
    );
    await pumpEventQueue();
    expect(app.answerFor(claims[0].id), isNotNull);
    for (final Pill p in claims.skip(1)) {
      expect(app.isRevealed(p.id), isTrue);
      await app.recordAnswer(p.id, _right(p));
      expect(app.answerFor(p.id), isNull);
    }
    expect(app.judgements, hasLength(1));
  });

  testWidgets('Work it out: a number a game showed closes its card; a game '
      'not played leaves it open', (tester) async {
    final AppState app = await readyApp();
    final CoreHost host = CoreHost(app);
    final WorkItOutDeal deal = ExploreShelves.of(host).mix.work;
    final List<Pill> slid = [for (final c in deal.slide) c.pill];
    expect(slid, isNotEmpty);
    ExplorePlay.instance.put('slide:${slid.first.id}', {'v': 40, 'ck': true});
    final List<String> shown = [];
    // The whole row on the screen: the day decides where the card stands in it.
    tester.view.physicalSize = const Size(9000, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: Scaffold(
          body: WorkItOut(
            deal: deal,
            isRead: (_) => false,
            onOpen: (_, _) {},
            answerOf: (_) => null,
            onCommit: (_, _) {},
            onRevealed: (p) {
              shown.add(p.id);
              app.markRevealed(p.id);
            },
          ),
        ),
      ),
    );
    await tester.pump();
    expect(shown, [slid.first.id]);
    expect(app.isRevealed(slid.first.id), isTrue);
    await app.recordAnswer(slid.first.id, '40');
    expect(app.answerFor(slid.first.id), isNull);
    for (final Pill p in slid.skip(1)) {
      expect(app.isRevealed(p.id), isFalse);
    }
  });

  test('Which is bigger shows both figures: neither card is answered for '
      'credit afterwards', () async {
    final AppState app = await readyApp();
    final _Recording host = _Recording(app);
    final List<BetAnswer> two = [
      for (final Pill p in PillBank.live)
        if (answerOf(p) case final BetAnswer a) a,
    ].take(2).toList();
    expect(two, hasLength(2));
    final BetSection shelf = BetSection(
      ExploreSection.fromJson({'id': 'bets-bigger', 'block': 'bets-bigger'}),
    );
    await pickBigger(host, shelf, two[0], two[1], 0);
    await pumpEventQueue();
    for (final BetAnswer a in two) {
      expect(app.isRevealed(a.pill.id), isTrue);
      await app.recordAnswer(a.pill.id, '${a.value}');
      expect(app.answerFor(a.pill.id), isNull);
    }
    expect(app.judgements, isEmpty);
  });

  test('In order shows a true claim as what happened: its card is closed to '
      'an answer; a card whose question only names the year is not', () async {
    final AppState app = await readyApp();
    final _Recording host = _Recording(app);
    final QuickGame inOrder = kQuickGames.firstWhere(
      (g) => g.key == 'in-order',
    );
    final ExploreSection inner = inOrder.sectionUnder(_challenges);
    final TimeChallenge? game = inOrder.play(host, inner, '') as TimeChallenge?;
    expect(game, isNotNull);
    game!;
    expect(game.lines, isNotEmpty);
    for (final DatedLine d in game.lines) {
      game.shown(d);
    }
    await pumpEventQueue();
    for (final DatedLine d in game.lines) {
      expect(
        app.isRevealed(d.pill.id),
        isTrueOrFalse(d.pill),
        reason: d.pill.id,
      );
    }
    game.dispose();
  });
}
