// The first run that opens on a card (`firstRun.contact`, off as built):
// the welcome, one real card, pairs of covers, the three loved lit on what
// was tapped, what the app understood said back, and the day's five.
//
//   flutter test test/first_contact_test.dart
//
// With --update-goldens --dart-define=SHOTS=<folder> it also photographs
// each step into that folder.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/main.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/first_card_screen.dart';
import 'package:astuto/screens/first_contact.dart';
import 'package:astuto/screens/loves_screen.dart';
import 'package:astuto/screens/personalize_screen.dart';
import 'package:astuto/screens/today_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/widgets/pill_card_stack.dart';

const String _shots = String.fromEnvironment('SHOTS');

Future<void> _loadRealFonts() async {
  const faces = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
  };
  for (final face in faces.entries) {
    final loader = FontLoader(face.key);
    final bytes = await File(face.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

Future<void> _settle(WidgetTester tester, [int frames = 10]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  if (_shots.isEmpty) return;
  await expectLater(
    find.byType(AstutoApp),
    matchesGoldenFile('$_shots/$name.png'),
  );
}

void main() {
  setUpAll(_loadRealFonts);

  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(390, 844) * 3;
    view.devicePixelRatio = 3;
    Remote.reset();
    AppState.contactForced = true;
  });

  tearDown(() => AppState.contactForced = false);

  testWidgets('a card first, then the pairs, the loves and the mirror', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);
    await tester.tap(find.text('Start'));
    await _settle(tester);

    // A card in the hand before a single question.
    expect(find.byType(PersonalizeScreen), findsNothing);
    expect(find.byType(FirstCardScreen), findsOneWidget);
    await _shot(tester, '1-card');
    final Rect deck = tester.getRect(find.byType(PillCardStack));
    await tester.flingFrom(
      Offset(deck.center.dx, deck.top + 90),
      const Offset(-320, 0),
      900,
    );
    await _settle(tester, 14);

    // Four pairs: the first cover twice, Neither once, the second once.
    expect(find.byType(FirstPairsScreen), findsOneWidget);
    expect(find.text('Which would you open?'), findsOneWidget);
    await _shot(tester, '2-pairs');
    for (final String key in [
      'first-pairs-cover-0',
      'first-pairs-cover-0',
      'first-pairs-neither',
      'first-pairs-cover-1',
    ]) {
      expect(find.byType(FirstPairsScreen), findsOneWidget);
      await tester.tap(find.byKey(ValueKey(key)));
      await _settle(tester);
    }

    // The three loved, lit on what was tapped.
    expect(find.byType(LovesScreen), findsOneWidget);
    final LovesScreen loves = tester.widget(find.byType(LovesScreen));
    expect(loves.initial, hasLength(3));
    await _shot(tester, '3-loves');
    await tester.tap(find.byKey(const ValueKey('loves-done')));
    await _settle(tester);

    // The few questions, as they always were: passed over here.
    expect(find.byType(PersonalizeScreen), findsOneWidget);
    await _shot(tester, '3b-questions');
    await tester.tap(find.byKey(const ValueKey('personalize-skip')));
    await _settle(tester);

    // Said back, and the reminder's time asked.
    expect(find.byType(FirstMirrorScreen), findsOneWidget);
    final AppState app = tester.widget<AstutoRoot>(find.byType(AstutoRoot)).app;
    expect(app.lovedTopics, loves.initial);
    await tester.tap(find.byKey(const ValueKey('first-mirror-evening')));
    await _settle(tester, 3);
    await _shot(tester, '4-mirror');
    await tester.tap(find.byKey(const ValueKey('first-mirror-done')));
    await _settle(tester, 30);

    expect(find.byType(TodayScreen), findsOneWidget);
    expect(app.onboarded, isTrue);
    expect(app.notifyTime, '20:30');
    expect(app.todaysDeck, hasLength(kPillsPerDay));
    await _shot(tester, '5-today');
  });

  group('the server\'s number of cards comes first (firstRun.cards)', () {
    Future<AppState> start(WidgetTester tester, int cards) async {
      Remote.adopt(
        RemoteConfig.parse(
          jsonEncode({
            'schema': 1,
            'hash': 'cards',
            'app': {
              'tunables': {'firstRun.cards': cards},
            },
          }),
        ),
      );
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await tester.tap(find.text('Start'));
      await _settle(tester);
      return tester.widget<AstutoRoot>(find.byType(AstutoRoot)).app;
    }

    testWidgets('two, counted from the second', (tester) async {
      final AppState app = await start(tester, 2);
      final List<String> played = [for (final p in app.firstRunCards) p.id];
      expect(played, hasLength(2));
      for (final String title in ['Your first card', '2 of 2']) {
        expect(find.byType(FirstCardScreen), findsOneWidget);
        expect(find.text(title), findsOneWidget);
        await _shot(tester, '1-card-$title');
        final Rect deck = tester.getRect(find.byType(PillCardStack));
        await tester.flingFrom(
          Offset(deck.center.dx, deck.top + 90),
          const Offset(-320, 0),
          900,
        );
        await _settle(tester, 14);
      }
      expect(find.byType(FirstPairsScreen), findsOneWidget);
      expect(app.seenIds, containsAll(played));
    });

    testWidgets('or none: the first question at once', (tester) async {
      final AppState app = await start(tester, 0);
      expect(app.firstRunCards, isEmpty);
      expect(find.byType(FirstCardScreen), findsNothing);
      expect(find.byType(FirstPairsScreen), findsOneWidget);
    });
  });

  testWidgets('more than three loves (firstRun.lovesMost) are said back two '
      'by two: the page no taller, its button where three have it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const List<String> six = [
      'space',
      'psychology',
      'food',
      'history',
      'music',
      'economics',
    ];
    double? built;
    for (final int n in [3, 4, 5, 6]) {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: FirstMirrorScreen(
            key: ValueKey(n),
            loved: six.take(n).toList(),
            onDone: (_) {},
            onFix: () {},
          ),
        ),
      );
      await _settle(tester, 2);
      final double foot = tester
          .getRect(find.byKey(const ValueKey('first-mirror-done')))
          .bottom;
      built ??= foot;
      expect(foot, lessThanOrEqualTo(built), reason: '$n loved');
      expect(tester.takeException(), isNull, reason: '$n loved');
    }
  });

  testWidgets('Not me goes back to the loves', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);
    await tester.tap(find.text('Start'));
    await _settle(tester);
    final Rect deck = tester.getRect(find.byType(PillCardStack));
    await tester.flingFrom(
      Offset(deck.center.dx, deck.top + 90),
      const Offset(-320, 0),
      900,
    );
    await _settle(tester, 14);
    await tester.tap(find.text('Skip'));
    await _settle(tester);
    expect(find.byType(LovesScreen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('loves-done')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('personalize-skip')));
    await _settle(tester);
    expect(
      find.text("You're open to everything, so we start wide."),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('first-mirror-fix')));
    await _settle(tester);
    expect(find.byType(LovesScreen), findsOneWidget);
  });
}
