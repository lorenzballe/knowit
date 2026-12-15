// The day's crossword on its screen (lib/widgets/explore/crossword_game.dart):
// the stories it is made from first, then the grid with its own keyboard,
// solved letter by letter, kept for the day, and the report; and every
// moment whole on a small phone at twice the text size.
//
//   flutter test test/explore/crossword_play_test.dart
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/daily_crossword.dart';
import 'package:astuto/explore/blocks/core/quick_games_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/explore_play.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/explore/challenge_screen.dart';
import 'package:astuto/widgets/explore/challenges.dart';
import 'package:astuto/widgets/explore/crossword_game.dart';

import 'core_harness.dart';
import 'crossword_fixture.dart';

final QuickGame _game = kQuickGames.firstWhere((g) => g.key == 'crossword');

ChallengeLook _look() => ChallengeLook(
  title: "The day's crossword",
  skill: 'Recall',
  line: "Today's news, in a small grid.",
  tone: _game.tone,
  mark: _game.mark,
);

Future<CrosswordChallenge> _pump(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double text = 1,
  List<Pill>? stories,
  List<Pill>? opened,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final game = CrosswordChallenge(
    daily: DailyCrossword.of(
      DateTime(2026, 12, 14),
      stories ?? crosswordPills(),
    ),
    title: "The day's crossword",
    onStory: (_, p) => opened?.add(p),
  );
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(Brightness.dark),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(text),
            disableAnimations: true,
          ),
          child: ChallengeScreen(game: game, look: _look(), heroTag: 'xw'),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
  return game;
}

/// A letter from the phone's keyboard, into the unseen field.
Future<void> _key(WidgetTester tester, String letter) async {
  await tester.enterText(
    find.byKey(const ValueKey('crossword-input')),
    '\u200B$letter',
  );
  await tester.pump();
}

Future<void> _type(WidgetTester tester, CrosswordChallenge game) async {
  // Square by square: a tap on it, and its letter on the keyboard.
  for (final Square s in game.grid.cells.toList()) {
    final String right = game.grid.solutionAt(s.$1, s.$2)!;
    if (game.filled[s] == right) continue;
    await tester.tap(find.byKey(ValueKey('crossword-cell-${s.$1}-${s.$2}')));
    await tester.pump();
    await _key(tester, right);
  }
}

void main() {
  setUpAll(loadFonts);
  setUp(ExplorePlay.resetForTest);

  test('the crossword is among the challenges', () {
    expect(_game.mark.name, 'crossword');
  });

  testWidgets('the stories first, each a tap from its page; then the grid, '
      'solved on the phone keyboard, kept for the day, and the report', (
    tester,
  ) async {
    final List<Pill> opened = [];
    final game = await _pump(tester, opened: opened);
    expect(find.byKey(const ValueKey('crossword-opening')), findsOneWidget);
    final first = game.daily.stories.first;
    await tester.tap(find.byKey(ValueKey('crossword-from-${first.id}')));
    expect(opened, [first]);

    await tester.tap(find.byKey(const ValueKey('crossword-begin')));
    await tester.pump();
    expect(find.byKey(const ValueKey('crossword-grid')), findsOneWidget);
    expect(find.byType(EditableText), findsOneWidget);

    // A revealed letter is counted.
    await tester.tap(find.byKey(const ValueKey('crossword-reveal')));
    await tester.pump();
    expect(game.revealed, hasLength(1));

    // The clues, Across and Down.
    await tester.tap(find.byKey(const ValueKey('crossword-clues')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('crossword-tabs')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('crossword-tab-d')));
    await tester.pump();
    final down = game.grid.entries.firstWhere((e) => !e.across);
    await tester.tap(find.byKey(ValueKey('crossword-sheet-${down.number}d')));
    await tester.pumpAndSettle();

    await _type(tester, game);
    expect(game.over, isTrue);
    expect((ExplorePlay.instance['crossword'] as Map)['done'], isTrue);
    expect(CrosswordChallenge.todayTime(), isNotNull);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('crossword-scorecard')), findsOneWidget);
    expect(find.byKey(ValueKey('crossword-story-${first.id}')), findsOneWidget);
  });

  testWidgets('a grid left half done opens where it was', (tester) async {
    var game = await _pump(tester);
    await tester.tap(find.byKey(const ValueKey('crossword-begin')));
    await tester.pump();
    await _key(tester, 'Q');
    await tester.pumpWidget(const SizedBox());
    game = await _pump(tester);
    expect(game.begun, isTrue);
    expect(game.filled.values, contains('Q'));
    expect(find.byKey(const ValueKey('crossword-grid')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the phone keyboard: a letter goes in, backspace takes it out',
      (tester) async {
    final game = await _pump(tester);
    await tester.tap(find.byKey(const ValueKey('crossword-begin')));
    await tester.pump();
    await _key(tester, 'q');
    expect(game.filled.values, contains('Q'));
    // Backspace takes the sentinel: the field comes back empty.
    await tester.enterText(find.byKey(const ValueKey('crossword-input')), '');
    await tester.pump();
    await tester.enterText(find.byKey(const ValueKey('crossword-input')), '');
    await tester.pump();
    expect(game.filled.values, isNot(contains('Q')));
    await tester.pumpWidget(const SizedBox());
  });

  for (final bool news in [true, false]) {
    testWidgets('whole on a small phone at twice the text '
        '(${news ? 'news' : 'evergreen'})', (tester) async {
      await _pump(
        tester,
        size: const Size(320, 568),
        text: 2,
        stories: news ? null : const [],
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('crossword-begin')));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byKey(const ValueKey('crossword-grid'))).width,
        lessThanOrEqualTo(320),
      );
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final Size size in const [
    Size(375, 667),
    Size(402, 874),
    Size(430, 932),
  ]) {
    testWidgets('above the phone keyboard the grid and clue stay in view '
        '(${size.width.toInt()}x${size.height.toInt()})', (tester) async {
      const double keys = 336;
      tester.view.viewInsets = FakeViewPadding(bottom: keys * 3);
      addTearDown(tester.view.resetViewInsets);
      await _pump(tester, size: size);
      await tester.tap(find.byKey(const ValueKey('crossword-begin')));
      await tester.pump();
      expect(tester.takeException(), isNull);
      final Rect cell = tester.getRect(
        find
            .byWidgetPredicate(
              (w) =>
                  w.key is ValueKey<String> &&
                  (w.key! as ValueKey<String>).value.startsWith(
                    'crossword-cell-',
                  ),
            )
            .first,
      );
      expect(cell.width, greaterThanOrEqualTo(30));
      expect(
        tester.getRect(find.byKey(const ValueKey('crossword-reveal'))).top,
        greaterThanOrEqualTo(0),
      );
      final double top = size.height - keys;
      expect(
        tester.getRect(find.byKey(const ValueKey('crossword-clues'))).bottom,
        lessThanOrEqualTo(top),
      );
      final String? dir = Platform.environment['XW_SHOTS'];
      if (dir != null) {
        await tester.runAsync(() async {
          final RenderRepaintBoundary b = tester.renderObject(
            find.byType(RepaintBoundary).first,
          );
          final image = await b.toImage(pixelRatio: 3);
          final png = await image.toByteData(format: ImageByteFormat.png);
          Directory(dir).createSync(recursive: true);
          File('$dir/xw-kb-${size.width.toInt()}x${size.height.toInt()}.png')
              .writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
      await tester.pumpWidget(const SizedBox());
    });
  }
}
