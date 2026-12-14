// The day's crossword (lib/data/daily_crossword.dart): words taken from the
// day's stories, each clued with its own sentence, laid out the same way
// for the same day, every word crossing another and no two letters side by
// side unless a word runs through them; a thin paper gives the evergreen
// grid.
//
//   flutter test test/explore/daily_crossword_test.dart
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/daily_crossword.dart';

import 'crossword_fixture.dart';

/// Checks [x] is a true crossword: letters agree where words cross, words
/// do not run on into each other, every square beside a word is either
/// empty or part of a word that crosses it, and the grid is in one piece.
void expectValid(Crossword x) {
  final Map<(int, int), String> grid = {};
  for (final CrosswordEntry e in x.entries) {
    expect(RegExp(r'^[A-Z]{4,8}$').hasMatch(e.answer), isTrue, reason: e.answer);
    expect(e.word.clue.contains('___') || !x.fromNews, isTrue);
    for (final (int i, (int, int) c) in e.cells.indexed) {
      expect(c.$1, inInclusiveRange(0, x.rows - 1));
      expect(c.$2, inInclusiveRange(0, x.cols - 1));
      final String? had = grid[c];
      if (had != null) expect(had, e.answer[i], reason: 'clash at $c');
      grid[c] = e.answer[i];
    }
  }
  // Every run of two or more letters, across or down, is an entry.
  final Set<String> runs = {};
  for (final bool across in [true, false]) {
    for (int a = 0; a < (across ? x.rows : x.cols); a++) {
      String run = '';
      int start = 0;
      for (int b = 0; b <= (across ? x.cols : x.rows); b++) {
        final String? ch = across ? grid[(a, b)] : grid[(b, a)];
        if (ch != null) {
          if (run.isEmpty) start = b;
          run += ch;
        } else {
          if (run.length > 1) {
            runs.add('${across ? 'a' : 'd'}$a.$start:$run');
          }
          run = '';
        }
      }
    }
  }
  expect(runs, {
    for (final e in x.entries)
      '${e.across ? 'a${e.row}.${e.col}' : 'd${e.col}.${e.row}'}:${e.answer}',
  });
  // In one piece: every word reached from the first through crossings.
  final Set<CrosswordEntry> seen = {x.entries.first};
  bool grew = true;
  while (grew) {
    grew = false;
    for (final CrosswordEntry e in x.entries) {
      if (seen.contains(e)) continue;
      if (seen.any((s) => s.cells.any(e.cells.contains))) {
        seen.add(e);
        grew = true;
      }
    }
  }
  expect(seen, hasLength(x.entries.length));
  // Numbers in reading order, from 1.
  final List<int> numbers = {for (final e in x.entries) e.number}.toList()
    ..sort();
  expect(numbers.first, 1);
}

void main() {
  final DateTime day = DateTime(2026, 12, 14);

  test('the words of a story are its own, each clued by a sentence of it '
      'with the word blanked', () {
    final words = DailyCrossword.harvest(crosswordPills());
    final webb = words.firstWhere((w) => w.answer == 'WEBB');
    expect(webb.clue, '___ Space Telescope reveals billion-pixel panoramas');
    expect(webb.story, 'news-2026-12-14-webb');
    for (final w in words) {
      expect(w.clue, contains('___'));
      expect(
        RegExp('\\b${w.answer}\\b').hasMatch(w.clue.toUpperCase()),
        isFalse,
      );
      expect(RegExp(r'^[A-Z]{4,8}$').hasMatch(w.answer), isTrue);
    }
    // What the story is about comes first.
    expect(words.first.tier, 0);
  });

  test('the same day lays out the same grid; another day another', () {
    final a = DailyCrossword.of(day, crosswordPills());
    final b = DailyCrossword.of(day, crosswordPills());
    expect(a.grid.fromNews, isTrue);
    expect(a.grid.signature, b.grid.signature);
    expect(a.grid.entries.length, inInclusiveRange(5, 8));
    expect(a.grid.rows, lessThanOrEqualTo(9));
    expect(a.grid.cols, lessThanOrEqualTo(9));
    expect(a.stories, isNotEmpty);
    final others = {
      for (int d = 1; d <= 6; d++)
        DailyCrossword.of(day.add(Duration(days: d)), crosswordPills())
            .grid
            .signature,
    };
    expect(others.length, greaterThan(1));
  });

  test('every grid is a true crossword, news or evergreen, day after day',
      () {
    for (int d = 0; d < 60; d++) {
      final DateTime on = day.add(Duration(days: d));
      final news = DailyCrossword.of(on, crosswordPills()).grid;
      expectValid(news);
      expect(news.crossings, greaterThanOrEqualTo(news.entries.length - 1));
      final green = DailyCrossword.of(on, const []).grid;
      expect(green.fromNews, isFalse);
      expect(green.entries.length, inInclusiveRange(5, 8));
      expectValid(green);
    }
  });

  test('a thin paper gives the evergreen grid', () {
    final one = DailyCrossword.of(day, crosswordPills().take(1).toList());
    // One story may still give enough words; if not, the evergreen grid.
    expect(one.grid.entries.length, greaterThanOrEqualTo(5));
    final none = DailyCrossword.of(day, const []);
    expect(none.grid.fromNews, isFalse);
    expect(none.stories, isEmpty);
  });
}
