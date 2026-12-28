// Before a reader's own words, or their week's numbers, go to Claude the app
// asks, once: what a yes and a no do, that a card's own questions never ask,
// and that Profile holds the answer from then on.
//
//   flutter test test/ai_words_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/analytics.dart';
import 'package:astuto/data/card_json.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/debug_flags.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/legal.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/screens/journey_screen.dart';
import 'package:astuto/screens/profile_screen.dart';
import 'package:astuto/state/ai_words.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/data/pills_repository.dart' show dateKey;
import 'package:astuto/sync/account.dart';
import 'package:astuto/sync/board.dart';
import 'package:astuto/sync/card_ask.dart';
import 'package:astuto/sync/coach.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/ai_words_sheet.dart';
import 'package:astuto/widgets/deeper_sheet.dart';

import 'profile_settings_door.dart';

/// What the app said to measurement.
class _Said implements AnalyticsSink {
  final List<(String, Map<String, Object>)> events = [];

  Iterable<Map<String, Object>> of(String event) =>
      events.where((e) => e.$1 == event).map((e) => e.$2);

  @override
  Future<void> capture(String event, Map<String, Object> properties) async =>
      events.add((event, properties));

  @override
  Future<void> screen(String name) async {}

  @override
  Future<void> identify(String id, Map<String, Object> properties) async {}

  @override
  Future<void> reset() async {}

  @override
  Future<void> register(String key, Object value) async {}

  @override
  Future<void> setCollecting(bool on) async {}

  @override
  Future<void> setPerson(
    Map<String, Object> set,
    Map<String, Object> setOnce,
  ) async {}

  @override
  Future<void> error(
    Object error,
    StackTrace? stack,
    Map<String, Object> properties,
  ) async {}
}

final Pill _card = cardFromJson({
  'id': 'thinking-deeper',
  'topic': 'thinking',
  'kind': 'read',
  'difficulty': 'easy',
  'question': 'Why do rare illnesses fool good tests?',
  'answer': 'Because the illness is rare.',
  'move': 'Ask how common it is first.',
  'source': 'Kahneman, Thinking, Fast and Slow, 2011',
});

Future<AppState> _app([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues({
    'knowit.onboarded': true,
    'knowit.plus': true,
    ...prefs,
  });
  final AppState app = AppState();
  await app.init();
  return app;
}

Widget _under(Widget home, {Locale? locale, double text = 1}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: locale,
  theme: buildAstutoTheme(Brightness.dark),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(text)),
    child: child!,
  ),
  home: home,
);

Future<void> _loadRealFonts() async {
  for (final face in const {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
  }.entries) {
    final loader = FontLoader(face.key);
    final bytes = await File(face.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

void main() {
  setUpAll(_loadRealFonts);

  final Finder sheet = find.byKey(const ValueKey('ai-words-sheet'));
  final Finder yes = find.byKey(const ValueKey('ai-words-yes'));
  final Finder no = find.byKey(const ValueKey('ai-words-no'));

  late _Said said;
  setUp(() {
    said = _Said();
    Analytics.useForTest(said);
    debugToolsOn = true;
  });
  tearDown(() {
    Analytics.useForTest(null);
    debugToolsOn = false;
  });

  group('on a card', () {
    final Finder box = find.descendant(
      of: find.byKey(const ValueKey('deeper-take')),
      matching: find.byType(TextField),
    );
    const String words = 'I think the test is wrong half the time.';

    late List<(AskMode, String)> asked;
    setUp(() {
      asked = [];
      CardAsk.call = (card, mode, {text = '', required language}) async {
        asked.add((mode, text));
        return AskAnswer('Answer for ${mode.name}.');
      };
    });
    tearDown(
      () =>
          CardAsk.call = (c, m, {text = '', required language}) async =>
              const AskNone(AskWhyNot.later),
    );

    Future<void> open(WidgetTester tester, AppState app) async {
      tester.view.physicalSize = const Size(420, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _under(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showDeeperSheet(context, app, _card),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    Future<void> write(WidgetTester tester) async {
      await tester.enterText(box, words);
      await tester.pump();
      await tester.ensureVisible(find.text('Look at it'));
      await tester.tap(find.text('Look at it'));
      await tester.pumpAndSettle();
    }

    testWidgets('a yes sends the words that were waiting, and is not asked '
        'for again', (tester) async {
      await open(tester, await _app());
      await write(tester);
      expect(sheet, findsOneWidget);
      expect(asked, isEmpty);
      expect(tester.takeException(), isNull);

      await tester.tap(yes);
      await tester.pumpAndSettle();
      expect(asked, [(AskMode.take, words)]);
      expect(AiWords.allowed, isTrue);
      expect(said.of('ai words answered'), [
        {'on': true, 'from': 'card'},
      ]);
      expect(
        (await SharedPreferences.getInstance()).getBool('knowit.aiWords'),
        isTrue,
      );

      // The next card, the next day: never asked again.
      await open(tester, await _app({'knowit.aiWords': true}));
      await write(tester);
      expect(sheet, findsNothing);
      expect(asked, hasLength(2));
    });

    testWidgets('a no sends nothing and leaves the words in the box; the '
        'next Send asks again', (tester) async {
      await open(tester, await _app());
      await write(tester);
      await tester.tap(no);
      await tester.pumpAndSettle();
      expect(asked, isEmpty);
      expect(tester.widget<TextField>(box).controller!.text, words);
      expect(AiWords.answer.value, isFalse);

      await tester.tap(find.text('Look at it'));
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      expect(asked, isEmpty);
    });

    testWidgets('put away without a word, it is no answer', (tester) async {
      await open(tester, await _app());
      await write(tester);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(asked, isEmpty);
      expect(AiWords.answer.value, isNull);
      expect(said.of('ai words answered'), isEmpty);
    });

    testWidgets('the card\'s own questions send no words, and never ask', (
      tester,
    ) async {
      await open(tester, await _app());
      await tester.tap(find.text('Explain it'));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(asked, [(AskMode.simple, '')]);
    });
  });

  testWidgets('the week\'s note asks before the week\'s numbers go', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 9000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Coach.kept.clear();
    int calls = 0;
    Coach.call = (week, language, stats) async {
      calls++;
      return const AskAnswer('A good week.');
    };
    addTearDown(
      () => Coach.call = (w, l, s) async => const AskNone(AskWhyNot.later),
    );
    final DateTime day = DateTime.now();
    final AppState app = await _app({
      'knowit.judgements': jsonEncode([
        for (final Pill p in PillBank.live.take(6))
          {'c': 90, 'k': true, 'p': p.id, 'd': dateKey(day)},
      ]),
    });
    await tester.pumpWidget(_under(JourneyScreen(app: app, onBack: () {})));
    await tester.pump();
    Future<void> frames() async {
      for (int i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.tap(find.byKey(const ValueKey('journey-coach-ask')));
    await frames();
    expect(sheet, findsOneWidget);
    expect(calls, 0);
    await tester.tap(yes);
    await frames();
    expect(calls, 1);
    expect(find.text('A good week.'), findsOneWidget);
    expect(said.of('ai words answered'), [
      {'on': true, 'from': 'week'},
    ]);
  });

  testWidgets('Profile holds the answer, once there is one', (tester) async {
    tester.view.physicalSize = const Size(402, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final Finder row = find.byKey(const ValueKey('profile-ai-words'));
    final AppState app = await _app();
    await tester.pumpWidget(
      _under(
        ProfileScreen(
          app: app,
          account: Account(
            uidOverride: 'me',
            boardsOverride: MemoryBoardStore(),
          ),
          onSignedOut: () {},
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await openProfileSettings(tester);
    // Never asked: no switch for a question the reader has not met.
    expect(row, findsNothing);

    await AiWords.set(true, from: 'card');
    await tester.pump(const Duration(milliseconds: 300));
    expect(row, findsOneWidget);
    await tester.tap(row);
    await tester.pump(const Duration(milliseconds: 300));
    expect(AiWords.allowed, isFalse);
    expect(said.of('ai words answered').last, {'on': false, 'from': 'profile'});
    // Off, the row stays, to be turned on again.
    expect(row, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('the policy it links to has the paragraph, in both languages', () {
    expect(aiPolicyUrl('en'), '$kPrivacyUrl#assistant');
    expect(aiPolicyUrl('it'), '$kPrivacyUrl#assistente');
    expect(aiPolicyUrl('de'), '$kPrivacyUrl#assistant');
    final String page = File('site/privacy.html').readAsStringSync();
    for (final String anchor in kAiPolicyAnchors.values) {
      expect(page, contains('id="$anchor"'), reason: anchor);
    }
  });

  testWidgets('the question fits every language, on the smallest phone and '
      'in large text', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    for (final (Size phone, double text) in const [
      (Size(320, 568), 1.0),
      (Size(390, 844), 1.0),
      (Size(390, 844), 2.0),
    ]) {
      tester.view.physicalSize = phone;
      for (final Locale locale in AppLocalizations.supportedLocales) {
        await tester.pumpWidget(
          _under(
            Builder(
              key: ValueKey('$phone $text $locale'),
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => mayAskClaude(context, from: 'card'),
                  child: const Text('open'),
                ),
              ),
            ),
            locale: locale,
            text: text,
          ),
        );
        AiWords.answer.value = null;
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        final String at = '$phone $text $locale';
        expect(tester.takeException(), isNull, reason: at);
        expect(yes, findsOneWidget, reason: at);
        if (text == 1) {
          expect(
            tester.getBottomLeft(no).dy,
            lessThanOrEqualTo(phone.height),
            reason: at,
          );
        }
        final AppLocalizations l = lookupAppLocalizations(locale);
        expect(find.text(l.aiWordsTitle), findsOneWidget, reason: at);
        tester.state<NavigatorState>(find.byType(Navigator).first).pop();
        await tester.pumpAndSettle();
      }
    }
  });
}
