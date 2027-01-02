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
import 'package:astuto/screens/mix_screen.dart' show MixSubject, kMixSubjects;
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
            // The new start's wall is its own folder (lib/start/).
            if (f is File) f.uri.pathSegments.last,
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
      // The welcome sets its apostrophes as a book does; the bank's are
      // typed.
      expect(sure.question, kIntroSureQuestion.replaceAll('’', "'"));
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
            'Answer, say how sure you are, find out if you were right.',
          ),
          findsOneWidget,
        );
        expect(find.byType(IntroRibbon), findsOneWidget);
        expect(find.text('Swipe to see more'), findsOneWidget);
        expect(find.byKey(const ValueKey('intro-how')), findsNothing);

        await tester.tapAt(const Offset(200, 120));
        await _settle(tester, 40);
        expect(find.text('Twenty subjects'), findsOneWidget);
        expect(find.byType(IntroTwentyChips), findsOneWidget);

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
        // The honest line: written with AI, and how they are checked.
        expect(
          find.text('The cards are written with AI. Here is how we check them.'),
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
      // The few questions after the welcome, passed over.
      if (find
          .byKey(const ValueKey('personalize-skip'))
          .evaluate()
          .isNotEmpty) {
        await tester.tap(find.byKey(const ValueKey('personalize-skip')));
        await tester.pump();
      }
      expect(started, 1);
    });
  });

  group('it moves, and it holds still for a phone that asks', () {
    testWidgets('the twenty flow past as a ribbon, and stand still for a '
        'phone that asks for less motion', (tester) async {
      Future<Offset> where(bool still, int frames) async {
        await tester.pumpWidget(
          _host(
            IntroScreen(onContinue: () {}, onSignIn: (_) async => false),
            still: still,
          ),
        );
        // The wheel first, then the ribbon unwound from it.
        for (int i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        final Finder card = find.byKey(const ValueKey('intro-ribbon-science'));
        final Offset first = tester.getCenter(card);
        for (int i = 0; i < frames; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        return tester.getCenter(card) - first;
      }

      expect((await where(false, 20)).distance, greaterThan(10));
      await tester.pumpWidget(const SizedBox());
      expect((await where(true, 20)).distance, lessThan(0.5));
    });

    testWidgets('the second scene shows all twenty subjects', (tester) async {
      await tester.pumpWidget(
        _host(IntroScreen(onContinue: () {}, onSignIn: (_) async => false)),
      );
      await tester.pump();
      await tester.tapAt(const Offset(200, 300));
      await _settle(tester, 30);
      for (final MixSubject s in kMixSubjects) {
        expect(find.byKey(ValueKey('intro-chip-${s.key}')), findsOneWidget);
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
      // The few questions after the welcome, passed over.
      if (find
          .byKey(const ValueKey('personalize-skip'))
          .evaluate()
          .isNotEmpty) {
        await tester.tap(find.byKey(const ValueKey('personalize-skip')));
        await _settle(tester);
      }
      expect(find.byType(LovesScreen), findsOneWidget);
      expect(
        [for (final (s, _) in sink.sent) s],
        [
          FirstStep.firstOpen,
          FirstStep.introDone,
          FirstStep.pageWhy,
          FirstStep.pageLoves,
        ],
      );
    });
  });
}
