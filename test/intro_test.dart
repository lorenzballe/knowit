import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/first_days.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/debug_flags.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/main.dart';
import 'package:astuto/measure/first_steps.dart';
import 'package:astuto/remote/knobs.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/how_screen.dart';
import 'package:astuto/screens/intro_more_scenes.dart';
import 'package:astuto/screens/intro_scenes.dart';
import 'package:astuto/screens/intro_screen.dart';
import 'package:astuto/screens/loves_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/debug_looks.dart';
import 'package:astuto/theme.dart';

Future<void> _settle(WidgetTester tester, [int frames = 10]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Widget _host(Widget child, {bool still = false}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAstutoTheme(Brightness.dark),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: still),
      child: child,
    ),
  ),
);

int _docs = 0;

/// The server's document, with [app] as its app part.
void _take(Map<String, Object?> app) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'intro-${_docs++}',
      'app': app,
      'strings': <String, Object?>{},
      'explore': null,
      'looks': null,
    }),
  ),
);

/// The welcome says what Astute is in three scenes, in one of three looks:
/// real cards, real questions and real sources, not ones written for it.
void main() {
  tearDown(() {
    DebugLooks.reset();
    Remote.reset();
  });

  group('what the welcome shows is the bank\'s', () {
    test('its five cards are live cards of five subjects, drawn, the opener '
        'of a first day among them, each shipped as a picture', () {
      expect(kIntroCards, hasLength(5));
      final Set<String> subjects = {};
      for (final String id in kIntroCards) {
        final card = PillBank.byId(id);
        expect(card, isNotNull, reason: '$id left the bank');
        expect(PillBank.isRetired(id), isFalse, reason: '$id is retired');
        expect(card!.hasPage, isTrue, reason: '$id is not drawn');
        subjects.add(card.topic);
        expect(
          File(introCardAsset(id)).existsSync(),
          isTrue,
          reason: '${introCardAsset(id)} is missing: run tool/intro_cards.py',
        );
      }
      expect(subjects, hasLength(5), reason: 'five subjects, not fewer');
      expect(kIntroCards, contains(kFirstDays.first.id));
      // Nothing else in the folder: a picture no card is shown in is weight
      // the app carries for nothing.
      expect(
        {
          for (final FileSystemEntity f in Directory(
            'assets/welcome',
          ).listSync())
            f.uri.pathSegments.last,
        },
        {for (final String id in kIntroCards) '$id.webp'},
      );
      // Shipped with the app, and made by the script that lists the same
      // five, in the same order.
      expect(
        File('pubspec.yaml').readAsStringSync(),
        contains('- assets/welcome/'),
      );
      final String script = File('tool/intro_cards.py').readAsStringSync();
      expect(
        RegExp(r'"([a-z_0-9-]+)",').allMatches(script).map((m) => m[1]),
        kIntroCards,
      );
    });

    test('the second scene asks the bank\'s question of a card that asks '
        'how sure, and the third shows a card\'s back as the bank has it', () {
      final sure = PillBank.byId(kIntroSureCard)!;
      expect(sure.question, kIntroSureQuestion);
      expect(topicKeyForName(sure.topic), kIntroSureSubject);
      expect(sure.isGraded, isTrue, reason: 'a card that asks how sure');
      expect(kIntroRightOfTen, lessThan(10));
      expect(kIntroSaidSure, inInclusiveRange(50, 90));

      final source = PillBank.byId(kIntroSourceCard)!;
      expect(source.question, kIntroSourceQuestion);
      expect(source.barMove, kIntroSourceMove);
      expect(source.source, kIntroSource);
      expect(topicKeyForName(source.topic), kIntroSourceSubject);
      // The opener of a first day: the welcome promises nothing the first
      // morning does not keep.
      expect(kFirstDays.first.id, kIntroSourceCard);
    });
  });

  group('three scenes, one thing each', () {
    for (final IntroLook look in IntroLook.values) {
      testWidgets('${look.name}: the name and its picture, then how sure, '
          'then the source, with the page on how cards are written', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            IntroScreen(
              look: look,
              onContinue: () {},
              onSignIn: (_) async => false,
            ),
          ),
        );
        await _settle(tester);
        expect(find.byKey(const ValueKey('intro-wordmark')), findsOneWidget);
        expect(find.text('Five cards a day'), findsOneWidget);
        expect(
          find.text(
            'Twenty subjects. Each card asks you a question, and many are '
            'drawn.',
          ),
          findsOneWidget,
        );
        expect(
          find.byType(switch (look) {
            IntroLook.orbits => IntroOrbits,
            IntroLook.deck => IntroDeck,
            IntroLook.twenty => IntroTwenty,
            IntroLook.mix => IntroMix,
          }),
          findsOneWidget,
        );
        expect(find.text('Swipe to see more'), findsOneWidget);
        expect(find.byKey(const ValueKey('intro-how')), findsNothing);

        await tester.tapAt(const Offset(200, 120));
        await _settle(tester, 40);
        expect(find.text('Twenty topics, five cards'), findsOneWidget);
        expect(find.byType(IntroRain), findsOneWidget);

        await tester.tapAt(const Offset(200, 120));
        await _settle(tester, 40);
        expect(find.text('Say how sure you are'), findsOneWidget);
        expect(find.byType(IntroSure), findsOneWidget);
        // The app's own words, as the reader's language has them (English
        // keeps a no-break space before "sure").
        final AppLocalizations l = lookupAppLocalizations(const Locale('en'));
        expect(find.text(l.howSureAreYou), findsOneWidget);
        // What was said and how often right, drawn on the ruler.
        expect(find.byKey(const ValueKey('intro-sure-ruler')), findsOneWidget);
        expect(l.rightOfAsked(kIntroRightOfTen, 10), '7 of 10 right');
        expect(find.text(kIntroSureQuestion), findsOneWidget);

        await tester.tapAt(const Offset(200, 120));
        await _settle(tester, 30);
        expect(find.text('Every card names its source'), findsOneWidget);
        // The honest line: written with AI, then checked.
        expect(
          find.text('The cards are written with AI, then checked.'),
          findsOneWidget,
        );
        expect(find.text(l.sourceLabel(kIntroSource)), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('intro-how')));
        await _settle(tester);
        expect(find.byType(HowScreen), findsOneWidget);
      });
    }

    testWidgets('it starts reading from any scene, and a swipe back from the '
        'first goes round to the last', (tester) async {
      int started = 0;
      await tester.pumpWidget(
        _host(
          IntroScreen(
            onContinue: () => started++,
            onSignIn: (_) async => false,
          ),
        ),
      );
      await _settle(tester);
      await tester.fling(find.byType(IntroScreen), const Offset(300, 0), 900);
      await _settle(tester, 30);
      expect(find.text('Two minutes a day'), findsOneWidget);
      expect(find.byType(IntroTomorrow), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('intro-start')));
      await tester.pump();
      expect(started, 1);
    });
  });

  group('it moves, and it holds still for a phone that asks', () {
    testWidgets('the five cards are dealt out as the welcome opens', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          IntroScreen(
            look: IntroLook.deck,
            onContinue: () {},
            onSignIn: (_) async => false,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 60));
      final Finder outside = find.byKey(
        ValueKey('intro-deck-${kIntroCards.first}'),
      );
      final Offset dealing = tester.getCenter(outside);
      await _settle(tester, 20);
      final Offset dealt = tester.getCenter(outside);
      // Out to the left of the fan, from the middle it was dealt from.
      expect(dealt.dx, lessThan(dealing.dx - 20));
    });

    testWidgets('the mix opens on the orbits, and the five small cards on '
        'them gather into the deck\'s five, fanned', (tester) async {
      Future<Map<String, Rect>> fan(IntroLook look, String prefix) async {
        await tester.pumpWidget(
          _host(
            IntroScreen(
              key: ValueKey(look),
              look: look,
              onContinue: () {},
              onSignIn: (_) async => false,
            ),
          ),
        );
        await _settle(tester, 60);
        return {
          for (final String card in kIntroCards)
            card: tester.getRect(find.byKey(ValueKey('$prefix-$card'))),
        };
      }

      final Map<String, Rect> deck = await fan(IntroLook.deck, 'intro-deck');
      await tester.pumpWidget(const SizedBox());

      await tester.pumpWidget(
        _host(
          IntroScreen(
            look: IntroLook.mix,
            onContinue: () {},
            onSignIn: (_) async => false,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1400));
      // First the orbits: the wheel of the twenty, and the five small, as
      // a planet's moons are, round the mark.
      expect(find.byKey(const ValueKey('intro-wheel')), findsOneWidget);
      final Map<String, Rect> small = {
        for (final String card in kIntroCards)
          card: tester.getRect(find.byKey(ValueKey('intro-mix-$card'))),
      };
      for (final Rect r in small.values) {
        expect(r.width, lessThan(20));
      }
      // Left to right on the orbit as left to right in the fan.
      for (int i = 1; i < kIntroCards.length; i++) {
        expect(
          small[kIntroCards[i]]!.center.dx,
          greaterThan(small[kIntroCards[i - 1]]!.center.dx),
        );
      }
      // Then the five gathered where the deck deals its own, the wheel gone.
      await _settle(tester, 40);
      expect(find.byKey(const ValueKey('intro-wheel')), findsNothing);
      for (final String card in kIntroCards) {
        final Rect r = tester.getRect(find.byKey(ValueKey('intro-mix-$card')));
        expect(r.size.width, closeTo(deck[card]!.width, 4));
        expect(r.center.dx, closeTo(deck[card]!.center.dx, 4));
        expect(r.center.dy, closeTo(deck[card]!.center.dy, 4));
      }
    });

    testWidgets('the mix, still: the five fanned at once, no orbits', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          IntroScreen(
            look: IntroLook.mix,
            onContinue: () {},
            onSignIn: (_) async => false,
          ),
          still: true,
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('intro-wheel')), findsNothing);
      for (final String card in kIntroCards) {
        expect(
          tester.getSize(find.byKey(ValueKey('intro-mix-$card'))).width,
          greaterThan(100),
        );
      }
    });

    for (final IntroLook look in IntroLook.values) {
      testWidgets('${look.name}, still: every scene drawn as it rests, and '
          'nothing in it moving', (tester) async {
        await tester.pumpWidget(
          _host(
            IntroScreen(
              look: look,
              onContinue: () {},
              onSignIn: (_) async => false,
            ),
            still: true,
          ),
        );
        await tester.pump();
        // The first moment is the last: what plays in, has played in.
        List<Rect> drawn() => [
          for (final Element e
              in find
                  .descendant(
                    of: find.byKey(const ValueKey('intro-stage')),
                    matching: find.byType(Container),
                  )
                  .evaluate())
            if (e.renderObject case final RenderBox box)
              box.localToGlobal(Offset.zero) & box.size,
        ];
        final List<Rect> before = drawn();
        expect(before, isNotEmpty);
        await _settle(tester, 30);
        expect(drawn(), before);
        // Every further scene drawn still as well, and how sure read
        // through at once: the choice made, the ruler drawn.
        await tester.tapAt(const Offset(200, 120));
        await tester.pump();
        expect(tester.takeException(), isNull);
        await tester.tapAt(const Offset(200, 120));
        await tester.pump();
        expect(find.byKey(const ValueKey('intro-sure-ruler')), findsOneWidget);
        expect(find.byKey(const ValueKey('intro-sure-chosen')), findsOneWidget);
      });
    }
  });

  group('which welcome a reader sees', () {
    test('the mix, as built', () async {
      SharedPreferences.setMockInitialValues({});
      final AppState app = AppState();
      await app.init();
      expect(DebugLooks.introShips, IntroLook.mix);
      expect(AppState.kIntroLookExperiment.fallback, IntroLook.mix.name);
      expect(app.introLook, IntroLook.mix);
      // Every look the server can name is one the build can draw.
      expect(AppState.kIntroLookExperiment.variants, [
        for (final IntroLook l in IntroLook.values) l.name,
      ]);
    });

    test('the server can give another, and a name it does not know leaves '
        'the build\'s', () async {
      SharedPreferences.setMockInitialValues({});
      final AppState app = AppState();
      await app.init();
      _take({
        'experiments': {
          'intro.look': {
            'variants': ['orbits'],
          },
        },
      });
      expect(app.introLook, IntroLook.orbits);
      _take({
        'experiments': {
          'intro.look': {
            'variants': ['planet'],
          },
        },
      });
      expect(app.introLook, IntroLook.mix);
      Experiments.resetForTest();
    });

    test(
      'the developer tools\' pick wins while they are on, and only then',
      () async {
        final bool tools = debugToolsOn;
        addTearDown(() => debugToolsOn = tools);
        SharedPreferences.setMockInitialValues({
          'knowit.debug.intro': 'twenty',
        });
        final AppState app = AppState();
        await app.init();
        debugToolsOn = true;
        expect(app.introLook, IntroLook.twenty);
        debugToolsOn = false;
        expect(app.introLook, IntroLook.mix);
      },
    );
  });

  group('in the app', () {
    late MemoryStepSink sink;

    setUp(() {
      sink = MemoryStepSink();
      FirstSteps.instance = FirstSteps()..sink = sink;
    });

    tearDown(() => FirstSteps.instance = FirstSteps());

    testWidgets('Start reading leaves the welcome for the three loved, and '
        'the server counts the welcome left, once', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      expect(find.byType(IntroScreen), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('intro-start')));
      await _settle(tester);
      expect(find.byType(LovesScreen), findsOneWidget);
      expect(
        [for (final (s, _) in sink.sent) s],
        [FirstStep.firstOpen, FirstStep.introDone],
      );
    });

    testWidgets('the welcome the developer tools picked is the one the app '
        'opens on', (tester) async {
      final bool tools = debugToolsOn;
      debugToolsOn = true;
      addTearDown(() => debugToolsOn = tools);
      SharedPreferences.setMockInitialValues({'knowit.debug.intro': 'orbits'});
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      expect(find.byType(IntroOrbits), findsOneWidget);
      expect(find.byType(IntroDeck), findsNothing);
    });
  });
}
