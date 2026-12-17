// The crossword's help, photographed: a grid filled but not right, its
// wrong letters marked; Check's sheet and what a check marks; a word
// revealed. On a 402 by 874 iPhone with its insets, night and day, and on
// a 375 by 667 one in German.
//
//   XW_SHOTS=/some/dir flutter test tool/crossword_shots.dart
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/daily_crossword.dart';
import 'package:astuto/explore/blocks/core/quick_games_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/state/explore_play.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/explore/challenge_screen.dart';
import 'package:astuto/widgets/explore/challenges.dart';
import 'package:astuto/widgets/explore/crossword_game.dart';

import '../test/explore/core_harness.dart';
import '../test/explore/crossword_fixture.dart';

final QuickGame _game = kQuickGames.firstWhere((g) => g.key == 'crossword');

void main() {
  setUpAll(loadFonts);
  // ignore: invalid_use_of_visible_for_testing_member
  setUp(ExplorePlay.resetForTest);
  final String dir = Platform.environment['XW_SHOTS'] ?? 'tool/shots/crossword';

  Future<CrosswordChallenge> pump(
    WidgetTester t,
    Size size,
    Brightness b,
    Locale locale,
  ) async {
    t.view.physicalSize = size * 3;
    t.view.devicePixelRatio = 3;
    t.view.padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    t.view.viewPadding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    addTearDown(t.view.reset);
    final game = CrosswordChallenge(
      daily: DailyCrossword.of(DateTime(2026, 12, 14), crosswordPills()),
      title: "The day's crossword",
    );
    await t.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('shot'),
        child: MaterialApp(
          locale: locale,
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(b),
          home: ChallengeScreen(
            game: game,
            look: ChallengeLook(
              title: "The day's crossword",
              skill: 'Recall',
              line: "Today's news, in a small grid.",
              tone: _game.tone,
              mark: _game.mark,
            ),
            heroTag: 'xw',
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.byKey(const ValueKey('crossword-begin')));
    await t.pumpAndSettle();
    return game;
  }

  Future<void> snap(WidgetTester t, String name) async {
    await t.pumpAndSettle();
    await t.runAsync(() async {
      final RenderRepaintBoundary b = t.renderObject(
        find.byKey(const ValueKey('shot')),
      );
      final image = await b.toImage(pixelRatio: 3);
      final png = await image.toByteData(format: ImageByteFormat.png);
      Directory(dir).createSync(recursive: true);
      File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> put(WidgetTester t, Square s, String letter) async {
    await t.tap(find.byKey(ValueKey('crossword-cell-${s.$1}-${s.$2}')));
    await t.pump();
    await t.enterText(
      find.byKey(const ValueKey('crossword-input')),
      '\u200B$letter',
    );
    await t.pump();
  }

  String other(String right) => right == 'E' ? 'A' : 'E';

  Future<void> toWord(WidgetTester t, CrosswordEntry e) async {
    final String d = e.across ? 'a' : 'd';
    await t.tap(find.byKey(const ValueKey('crossword-clues')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(ValueKey('crossword-tab-$d')));
    await t.pump();
    await t.tap(find.byKey(ValueKey('crossword-sheet-${e.number}$d')));
    await t.pumpAndSettle();
  }

  final List<(String, Size, Brightness, Locale)> looks = [
    ('402-dark', const Size(402, 874), Brightness.dark, const Locale('en')),
    ('402-light', const Size(402, 874), Brightness.light, const Locale('en')),
    ('375-de', const Size(375, 667), Brightness.dark, const Locale('de')),
  ];

  for (final (String tag, Size size, Brightness b, Locale locale) in looks) {
    testWidgets('full but wrong $tag', (t) async {
      final game = await pump(t, size, b, locale);
      final List<Square> cells = game.grid.cells.toList();
      final Square a = cells[1], c = cells[cells.length - 2];
      for (final Square s in cells) {
        final String right = game.grid.solutionAt(s.$1, s.$2)!;
        await put(t, s, s == a || s == c ? other(right) : right);
      }
      await snap(t, '$tag-1-full-wrong');
      // Typed over: the mark goes.
      await put(t, a, 'X');
      await snap(t, '$tag-2-one-typed-over');
    });

    testWidgets('check $tag', (t) async {
      final game = await pump(t, size, b, locale);
      final CrosswordEntry e = game.grid.entries.first;
      for (final (int i, Square s) in e.cells.indexed) {
        final String right = game.grid.solutionAt(s.$1, s.$2)!;
        await put(t, s, i == 2 ? other(right) : right);
      }
      await toWord(t, e);
      await t.tap(find.byKey(const ValueKey('crossword-check')));
      await t.pumpAndSettle();
      await snap(t, '$tag-3-check-sheet');
      await t.tap(find.byKey(const ValueKey('crossword-check-word')));
      await t.pumpAndSettle();
      await snap(t, '$tag-4-after-check');
    });

    testWidgets('reveal word $tag', (t) async {
      final game = await pump(t, size, b, locale);
      final CrosswordEntry e = game.grid.entries[1];
      final Square s = e.cells.first;
      await put(t, s, game.grid.solutionAt(s.$1, s.$2)!);
      await toWord(t, e);
      await t.tap(find.byKey(const ValueKey('crossword-reveal')));
      await t.pumpAndSettle();
      await snap(t, '$tag-5-reveal-sheet');
      await t.tap(find.byKey(const ValueKey('crossword-reveal-word')));
      await t.pumpAndSettle();
      await snap(t, '$tag-6-word-revealed');
    });
  }
}
