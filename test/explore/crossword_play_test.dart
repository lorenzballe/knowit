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

Future<void> _type(WidgetTester tester, CrosswordChallenge game) async {
  // Square by square: a tap on it, and its letter on the keyboard.
  for (final Square s in game.grid.cells.toList()) {
    final String right = game.grid.solutionAt(s.$1, s.$2)!;
    if (game.filled[s] == right) continue;
    await tester.tap(find.byKey(ValueKey('crossword-cell-${s.$1}-${s.$2}')));
    await tester.pump();
    await tester.tap(find.byKey(ValueKey('crossword-key-$right')));
    await tester.pump();
  }
}

void main() {
  setUpAll(loadFonts);
  setUp(ExplorePlay.resetForTest);

  test('the crossword is among the challenges', () {
    expect(_game.mark.name, 'crossword');
  });

  testWidgets('the stories first, each a tap from its page; then the grid, '
      'solved on its own keyboard, kept for the day, and the report', (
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
    expect(find.byType(EditableText), findsNothing);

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
    await tester.tap(find.byKey(const ValueKey('crossword-key-Q')));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    game = await _pump(tester);
    expect(game.begun, isTrue);
    expect(game.filled.values, contains('Q'));
    expect(find.byKey(const ValueKey('crossword-grid')), findsOneWidget);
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
      final Size grid = tester.getSize(
        find.byKey(const ValueKey('crossword-grid')),
      );
      expect(grid.width, lessThanOrEqualTo(320));
      expect(
        tester.getBottomLeft(find.byKey(const ValueKey('crossword-key-Z'))).dy,
        lessThanOrEqualTo(568),
      );
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final Size size in const [
    Size(375, 667),
    Size(402, 874),
    Size(430, 932),
  ]) {
    testWidgets('the keyboard spans the phone and the grid fits above it '
        '(${size.width.toInt()}x${size.height.toInt()})', (tester) async {
      await _pump(tester, size: size);
      await tester.tap(find.byKey(const ValueKey('crossword-begin')));
      await tester.pump();
      expect(tester.takeException(), isNull);
      final Rect board = tester.getRect(
        find.byKey(const ValueKey('crossword-keyboard')),
      );
      expect(board.width, size.width);
      expect(board.bottom, lessThanOrEqualTo(size.height));
      final Size q = tester.getSize(
        find.byKey(const ValueKey('crossword-key-Q')),
      );
      // An iPhone's key: 44pt tall, 11pt apart, letters at 22pt.
      final Size cap = tester.getSize(
        find
            .descendant(
              of: find.byKey(const ValueKey('crossword-key-Q')),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(q.height, 55);
      expect(cap.height, 44);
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
      expect(q.width, closeTo((size.width - 6) / 10, 0.5));
      expect(
        tester.getRect(find.byKey(const ValueKey('crossword-grid'))).bottom,
        lessThanOrEqualTo(board.top),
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
