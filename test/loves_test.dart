// The three subjects the reader loves: the first run's one question since
// Your mix left it (lib/screens/loves_screen.dart), which can be skipped and
// says where to change it (the picks seed the mix's weights, which Profile
// changes); the welcome's look, picked in Profile's
// developer tools; and the day dealt to a reader who never touched the mix,
// which is every subject, the loves leading.
//
//   flutter test test/loves_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/daily.dart' show dealDay, resetCalendar;
import 'package:astuto/data/first_days.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/debug_flags.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/main.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/screens/intro_scenes.dart';
import 'package:astuto/screens/intro_screen.dart';
import 'package:astuto/screens/loves_screen.dart';
import 'package:astuto/screens/mix_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/debug_looks.dart';
import 'package:astuto/theme.dart';

import 'past_the_light.dart';

Future<void> _settle(WidgetTester tester, [int frames = 10]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Widget _host(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAstutoTheme(Brightness.light),
  home: child,
);

/// A reader on the third day running, today's five read: Today is the
/// shelf, and nothing is asked over it.
Map<String, Object> _finished({List<String> loved = const []}) {
  final DateTime now = DateTime.now();
  String day(int back) => dateKey(now.subtract(Duration(days: back)));
  final List<String> deck = dealDay(date: now).cards
      .take(kPillsPerDay)
      .map((p) => p.id)
      .toList();
  return {
    'knowit.onboarded': true,
    'knowit.pushAsked': true,
    'knowit.widgetAsked': true,
    'knowit.accountOffered': true,
    'knowit.reviewAsked': true,
    'knowit.goalAsked': true,
    'knowit.placeAsks': 9,
    'knowit.todayDate': day(0),
    'knowit.todayDeckIds': deck,
    'knowit.todayIndex': deck.length,
    'knowit.streak': 3,
    'knowit.bestStreak': 3,
    'knowit.lastCompletionDate': day(0),
    'knowit.completedDates': [day(2), day(1), day(0)],
    'knowit.seenIds': deck,
    'knowit.loved': loved,
  };
}

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(390, 844) * 3;
    view.devicePixelRatio = 3;
  });

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset();
    DebugLooks.reset();
  });

  group('the first run\'s one question', () {
    testWidgets('can be skipped while nothing is picked', (tester) async {
      final List<List<String>> done = [];
      int skipped = 0;
      await tester.pumpWidget(
        _host(LovesScreen(onDone: done.add, onSkip: () => skipped++)),
      );
      await _settle(tester);
      expect(find.text('Pick the three you love'), findsOneWidget);
      // The question alone, no line under it (loves_screen.dart).
      expect(find.textContaining('any time in Profile'), findsNothing);
      // Every subject, not the ones a mix kept: there is no mix before it.
      for (final MixSubject s in kMixSubjects) {
        expect(find.byKey(ValueKey('love-${s.key}')), findsOneWidget);
      }
      // English phone, English cards: nothing to say about it.
      expect(
        find.byKey(const ValueKey('loves-cards-in-english')),
        findsNothing,
      );

      // Skip, in the corner, while nothing is picked.
      AnimatedOpacity skip() => tester.widget<AnimatedOpacity>(
        find.ancestor(
          of: find.byKey(const ValueKey('loves-skip')),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      expect(skip().opacity, 1);
      await tester.tap(find.text('Skip'));
      await tester.pump();
      expect(skipped, 1);

      // A subject lit: the button carries it, and Skip goes, so it cannot
      // throw the pick away.
      await tester.tap(find.byKey(const ValueKey('love-art')));
      await _settle(tester);
      expect(skip().opacity, 0);
      await tester.tap(find.text('Skip'), warnIfMissed: false);
      await tester.pump();
      expect(skipped, 1);
      await tester.tap(find.byKey(const ValueKey('loves-done')));
      await tester.pump();
      expect(done, [
        ['art'],
      ]);
    });

    testWidgets('says, on a phone in another language, that the cards are '
        'in English for now', (tester) async {
      await tester.pumpWidget(
        _host(
          LovesScreen(onDone: (_) {}, onSkip: () {}),
          locale: const Locale('it'),
        ),
      );
      await _settle(tester);
      expect(
        find.text(
          'Le carte, per ora, sono in inglese; l’app parla la tua lingua.',
        ),
        findsOneWidget,
      );
      expect(find.text('Salta'), findsOneWidget);
    });

    testWidgets('starts from the three an account brought back', (
      tester,
    ) async {
      final List<List<String>> done = [];
      await tester.pumpWidget(
        _host(
          LovesScreen(
            onDone: done.add,
            onSkip: () {},
            initial: const ['music', 'space'],
          ),
        ),
      );
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('loves-done')));
      await tester.pump();
      expect(done.single, ['music', 'space']);
    });

    testWidgets('a sign-in from the welcome lands on the question with the '
        'account\'s three picked, and Skip keeps none of them', (tester) async {
      SharedPreferences.setMockInitialValues({
        'knowit.loved': ['history', 'art'],
      });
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
      // With two picked there is no Skip to throw them away.
      final AnimatedOpacity skip = tester.widget<AnimatedOpacity>(
        find.ancestor(
          of: find.byKey(const ValueKey('loves-skip')),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      expect(skip.opacity, 0);
      await tester.tap(find.byKey(const ValueKey('loves-done')));
      await _settle(tester);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('knowit.loved'), ['history', 'art']);
    });

    testWidgets('skipped in the app, the first run ends on the day with none '
        'loved', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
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
      // The subjects are the only question: What you want to learn is asked at
      // the end of the fourth day (AppState.skillsAskDue).
      await tester.tap(find.text('Skip'));
      await _settle(tester);
      expect(find.byKey(const ValueKey('profile-skills-sheet')), findsNothing);
      await pastTheLight(tester);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('knowit.onboarded'), isTrue);
      expect(prefs.getStringList('knowit.loved'), isEmpty);
      expect(prefs.getString('knowit.topicWeights'), isNull);
    });
  });

  group('the welcome, picked in the developer tools', () {
    late bool tools;

    setUp(() => tools = debugToolsOn);
    tearDown(() => debugToolsOn = tools);

    test('kept on the phone, read back at the next start, and kept through '
        'the wipe', () async {
      SharedPreferences.setMockInitialValues(_finished());
      debugToolsOn = true;
      await DebugLooks.setIntro(IntroLook.twenty);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('knowit.debug.intro'), 'twenty');

      DebugLooks.reset();
      expect(DebugLooks.intro.value, isNull);
      final AppState app = AppState();
      await app.init();
      expect(DebugLooks.intro.value, IntroLook.twenty);
      expect(app.introLook, IntroLook.twenty);

      await app.signOut();
      expect(prefs.getString('knowit.debug.intro'), 'twenty');

      debugToolsOn = false;
      expect(DebugLooks.introPicked, isNull);
      expect(app.introLook, DebugLooks.introShips);
    });
  });

  group('a reader who never touched the mix', () {
    setUp(() {
      PillBank.reset();
      resetCalendar();
    });

    test('is dealt as built: no mix made up, every subject on the deck, and '
        'the three loved leading the first three days', () async {
      SharedPreferences.setMockInitialValues({});
      DateTime now = DateTime(2026, 11, 30, 9);
      final AppState app = AppState(clock: () => now);
      await app.init();
      await app.passedIntro();
      await app.setLoved(const ['space', 'history', 'music']);
      await app.completeOnboarding();

      // The three seed the wheel: full for them, half for every other
      // subject, which the reader can see and move in Profile.
      expect(app.topicWeights['space'], 1.0);
      expect(app.topicWeights['sport'], 0.5);
      expect(app.topicWeights.containsKey('thinking'), isFalse);
      expect(app.pickedTopics, kTopicOrder.toSet());
      expect(app.profile.loved, ['space', 'history', 'music']);
      expect(app.profile.claimed, {'space', 'history', 'music'});

      // The first three days open on the three loved, a card of each a
      // day, as lib/data/first_days.dart deals them.
      final Set<String> seen = {};
      for (int day = 0; day < kOpeningDays; day++) {
        final List<Pill> five = app.todaysDeck;
        final Set<String> subjects = {
          for (final Pill p in five) ?topicKeyForName(p.topic),
        };
        expect(
          subjects,
          containsAll(const ['space', 'history', 'music']),
          reason: 'day ${day + 1}: ${five.map((p) => p.id).join(', ')}',
        );
        seen.addAll(subjects);
        for (int i = 0; i < 12 && !app.todayCompleted; i++) {
          await app.advance();
        }
        now = now.add(const Duration(days: 1));
        await app.turnDayIfDue();
      }
      // And the days after the first week reach every subject of the
      // twenty, not the three alone: the mix is every subject, evenly.
      for (int day = kOpeningDays; day < 40; day++) {
        seen.addAll({
          for (final Pill p in app.todaysDeck) ?topicKeyForName(p.topic),
        });
        for (int i = 0; i < 12 && !app.todayCompleted; i++) {
          await app.advance();
        }
        now = now.add(const Duration(days: 1));
        await app.turnDayIfDue();
      }
      expect(
        seen.where((key) => key != 'thinking').length,
        greaterThanOrEqualTo(16),
        reason: 'subjects met in forty days: ${seen.join(', ')}',
      );
    });

    test('and one who skipped the question opens on the opening as built, '
        'the first day the opener\'s', () async {
      SharedPreferences.setMockInitialValues({});
      final AppState app = AppState(clock: () => DateTime(2026, 11, 30, 9));
      await app.init();
      await app.setLoved(const [], by: 'skip');
      await app.completeOnboarding();
      expect(app.topicWeights, isEmpty);
      expect(app.profile.loved, isEmpty);
      expect(app.todaysDeck.map((p) => p.id), contains(kFirstDays.first.id));
      expect(app.todaysDeck.map((p) => p.id), contains(kIntroSourceCard));
    });
  });
}
