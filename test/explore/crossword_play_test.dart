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

/// Check or Reveal, and one of its choices: letter, word or grid.
Future<void> _help(WidgetTester tester, String kind, String scope) async {
  await tester.tap(find.byKey(ValueKey('crossword-$kind')));
  await tester.pumpAndSettle();
  expect(find.byKey(ValueKey('crossword-$kind-sheet')), findsOneWidget);
  await tester.tap(find.byKey(ValueKey('crossword-$kind-$scope')));
  await tester.pumpAndSettle();
}

/// A letter that is not [right].
String _other(String right) => right == 'Q' ? 'Z' : 'Q';

/// [s] tapped, and [letter] typed into it.
Future<void> _put(WidgetTester tester, Square s, String letter) async {
  await tester.tap(find.byKey(ValueKey('crossword-cell-${s.$1}-${s.$2}')));
  await tester.pump();
  await _key(tester, letter);
}

/// The grid taken to [entry] by way of the clues.
Future<void> _toWord(WidgetTester tester, CrosswordEntry entry) async {
  final String d = entry.across ? 'a' : 'd';
  await tester.tap(find.byKey(const ValueKey('crossword-clues')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey('crossword-tab-$d')));
  await tester.pump();
  await tester.tap(find.byKey(ValueKey('crossword-sheet-${entry.number}$d')));
  await tester.pumpAndSettle();
}

String _message(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('crossword-not-yet'))).data!;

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
    await _help(tester, 'reveal', 'letter');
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

  testWidgets('a grid filled but not right says how many letters are off, '
      'marks them, and a letter typed over loses its mark', (tester) async {
    final game = await _pump(tester);
    await tester.tap(find.byKey(const ValueKey('crossword-begin')));
    await tester.pump();
    final List<Square> cells = game.grid.cells.toList();
    final Square a = cells[1], b = cells[cells.length - 2];
    String right(Square s) => game.grid.solutionAt(s.$1, s.$2)!;
    for (final Square s in cells) {
      await _put(tester, s, s == a || s == b ? _other(right(s)) : right(s));
    }
    expect(game.full, isTrue);
    expect(game.over, isFalse);
    expect(game.marked, {a, b});
    expect(_message(tester), 'Not quite: 2 letters are off.');
    expect(find.byKey(const ValueKey('crossword-mark')), findsNWidgets(2));
    // The answers stay hidden.
    expect(game.filled[a], _other(right(a)));
    expect(game.revealed, isEmpty);

    // Typed over, wrong again: its mark goes, the other's stays.
    await _put(tester, a, right(a) == 'X' ? 'K' : 'X');
    expect(game.marked, {b});
    expect(_message(tester), 'Not quite: 1 letter is off.');
    // The last mark typed over, the grid still not right: marked again.
    await _put(tester, b, right(b));
    expect(game.marked, {a});
    // Kept for the day, marks and all.
    expect((ExplorePlay.instance['crossword'] as Map)['bad'], [
      '${a.$1}.${a.$2}',
    ]);
    await _put(tester, a, right(a));
    expect(game.over, isTrue);
    expect(game.marked, isEmpty);
    expect(game.flagged, {a, b});
    expect(game.revealed, isEmpty);
    await tester.pump(const Duration(seconds: 1));
    // Pointed out, so not a clean solve: said so in the report.
    expect(
      find.textContaining('2 wrong letters were pointed out'),
      findsOneWidget,
    );
    expect(find.textContaining('Every square your own'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Check marks a wrong letter, a word or the grid without '
      'showing the answers', (tester) async {
    final game = await _pump(tester);
    await tester.tap(find.byKey(const ValueKey('crossword-begin')));
    await tester.pump();
    final entry = game.grid.entries.first;
    final Square first = entry.cells.first, second = entry.cells[1];
    String right(Square s) => game.grid.solutionAt(s.$1, s.$2)!;

    // Nothing in the square yet.
    await tester.tap(
      find.byKey(ValueKey('crossword-cell-${first.$1}-${first.$2}')),
    );
    await tester.pump();
    await _help(tester, 'check', 'letter');
    expect(_message(tester), 'Nothing to check yet.');
    expect(game.marked, isEmpty);

    await _put(tester, first, _other(right(first)));
    await _put(tester, second, right(second));
    await tester.tap(
      find.byKey(ValueKey('crossword-cell-${second.$1}-${second.$2}')),
    );
    await tester.pump();
    await _help(tester, 'check', 'letter');
    expect(_message(tester), 'All right so far.');
    expect(game.marked, isEmpty);

    await _toWord(tester, entry);
    await _help(tester, 'check', 'word');
    expect(game.marked, {first});
    expect(_message(tester), '1 letter is off.');
    expect(game.filled[first], _other(right(first)));
    expect(game.revealed, isEmpty);
    expect(find.byKey(const ValueKey('crossword-mark')), findsOneWidget);

    await _help(tester, 'check', 'grid');
    expect(game.marked, {first});
    expect(game.flagged, {first});

    // Typed over: the mark, and what the check said, go.
    await _put(tester, first, right(first));
    expect(game.marked, isEmpty);
    expect(find.byKey(const ValueKey('crossword-mark')), findsNothing);
    expect(find.byKey(const ValueKey('crossword-not-yet')), findsNothing);
    expect(game.flagged, {first});
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Reveal shows a letter, a word, or the grid, each counted', (
    tester,
  ) async {
    final game = await _pump(tester);
    await tester.tap(find.byKey(const ValueKey('crossword-begin')));
    await tester.pump();
    final entry = game.grid.entries.first;
    final Square first = entry.cells.first;
    String right(Square s) => game.grid.solutionAt(s.$1, s.$2)!;

    await _put(tester, first, _other(right(first)));
    await _put(tester, entry.cells[2], right(entry.cells[2]));
    await _toWord(tester, entry);
    await _help(tester, 'check', 'word');
    expect(game.marked, {first});
    await tester.tap(
      find.byKey(ValueKey('crossword-cell-${first.$1}-${first.$2}')),
    );
    await tester.pump();
    await _help(tester, 'reveal', 'letter');
    expect(game.revealed, {first});
    expect(game.filled[first], right(first));
    expect(game.marked, isEmpty);

    // The word: its squares not yet right shown, the rest left the
    // reader's own.
    final Square own = entry.cells[1];
    await _put(tester, own, right(own));
    await _toWord(tester, entry);
    await _help(tester, 'reveal', 'word');
    for (final Square s in entry.cells) {
      expect(game.filled[s], right(s));
    }
    expect(game.revealed, {...entry.cells}..removeAll([own, entry.cells[2]]));
    expect(game.over, isFalse);

    // The whole grid, the last: solved, every letter shown counted.
    await _help(tester, 'reveal', 'grid');
    expect(game.over, isTrue);
    expect(game.revealed.length, game.grid.cells.length - 2);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox());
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

  testWidgets('the phone keyboard: a letter goes in, backspace takes it out', (
    tester,
  ) async {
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
