import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/screens/deck_viewer_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/pill_card.dart';

/// Today's cards read again once the day is done: an answered card shows
/// the reader's own answer, the right one and how it went before anything
/// is touched; a tap on one of its options is never dead; a card passed by
/// can still be answered.
void main() {
  final Pill card = PillBank.cards.firstWhere(
    (p) =>
        !p.hasPage &&
        p.scene == null &&
        p.challenge is PickOne &&
        (p.challenge as PickOne).options.length == 3,
  );
  final PickOne pick = card.challenge as PickOne;

  Future<AppState> open(WidgetTester tester, String? response) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'knowit.onboarded': true,
      'knowit.seenIds': [card.id],
      if (response != null)
        'knowit.answersJson': jsonEncode({
          card.id: {'r': response, 'c': 70},
        }),
    });
    final AppState app = AppState();
    await app.init();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: DeckViewerScreen(
          app: app,
          deck: [card, ...PillBank.cards.where((p) => p != card).take(2)],
          title: 'Today',
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    return app;
  }

  Finder onFront(Finder f) => find.descendant(
    of: find.byWidgetPredicate(
      (w) => w is PillCard && w.pill.id == card.id && !w.flipped,
    ),
    matching: f,
  );

  testWidgets('a wrong answer read again: the pick marked, the right one '
      'ticked, and how it went', (tester) async {
    final int wrong = (pick.correct + 1) % pick.options.length;
    await open(tester, '$wrong');
    expect(onFront(find.text('Not this time')), findsOneWidget);
    expect(onFront(find.text('YOUR ANSWER')), findsOneWidget);
    expect(onFront(find.byIcon(Icons.check_rounded)), findsOneWidget);
    expect(onFront(find.byIcon(Icons.close_rounded)), findsOneWidget);
    expect(onFront(find.text('Tap an answer to see why.')), findsOneWidget);
    // The reader's own option carries the tag.
    expect(
      find.ancestor(
        of: onFront(find.text('YOUR ANSWER')),
        matching: find.byWidgetPredicate(
          (w) => w is Column && w.children.whereType<Text>().any(
            (t) => t.data == pick.options[wrong],
          ),
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a right answer read again says so', (tester) async {
    await open(tester, '${pick.correct}');
    expect(onFront(find.text('You got it')), findsOneWidget);
    expect(onFront(find.text('YOUR ANSWER')), findsOneWidget);
    expect(onFront(find.byIcon(Icons.close_rounded)), findsNothing);
  });

  testWidgets('a tap on an option of an answered card turns it to its why',
      (tester) async {
    final AppState app = await open(tester, '${pick.correct}');
    final List<MethodCall> haptics = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') haptics.add(call);
        return null;
      },
    );
    await tester.tap(onFront(find.text(pick.options[pick.correct])));
    await tester.pump();
    expect(haptics, isNotEmpty, reason: 'felt at once');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (w) => w is PillCard && w.pill.id == card.id && w.flipped,
      ),
      findsOneWidget,
    );
    // The answer stands as it was.
    expect(app.answerFor(card.id)!.response, '${pick.correct}');
  });

  testWidgets('a card passed by says so, and can be answered now',
      (tester) async {
    final AppState app = await open(tester, null);
    expect(onFront(find.text('You skipped this one')), findsOneWidget);
    await tester.tap(onFront(find.text(pick.options[0])));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    // A card that asks how sure asks it first; answer it if so.
    final Finder level = find.text('70%');
    if (level.evaluate().isNotEmpty) {
      await tester.tap(level.first);
      await tester.pumpAndSettle();
    }
    expect(app.answerFor(card.id)?.response, '0');
  });
}
