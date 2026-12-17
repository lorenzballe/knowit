/// The day's crossword on its challenge's screen (challenge_screen.dart):
/// a small grid made this morning from the day's news
/// (lib/data/daily_crossword.dart).
///
/// - First, what it is made from: the day, the grid's shape in miniature,
///   and the stories its words come from, each a tap from its page; Begin.
/// - Then the grid: numbered squares, the clue being solved in a bar under
///   it with the previous and the next a tap either side, the clues all
///   together a tap away, Across and Down, and a keyboard of its own: the
///   phone's never rises over the grid. A clock runs quietly at the top;
///   beside it Check, which marks the wrong letters of a square, a word or
///   the grid without showing what goes there, and Reveal, which shows a
///   square, a word or the grid. Both are counted.
/// - A grid filled but not right says how many letters are off and marks
///   them, their words washed faintly; a letter typed over loses its mark.
/// - Solved, the screen's own report: the time, the letters revealed and
///   the wrong ones pointed out, the grid as it was filled, and the stories
///   again.
///
/// The day's progress is kept as it is played (`ExplorePlay`): a screen
/// opened again opens on the grid as it was left, its clock where it
/// stopped, or on how it went.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../analytics.dart';
import '../../data/daily_crossword.dart';
import '../../data/topics.dart' show legibleOn;
import '../../l10n/l10n.dart';
import '../../models/pill.dart';
import '../../state/explore_play.dart';
import '../../theme.dart';
import '../../utils/share_link.dart';
import '../news/news_story_page.dart';
import 'challenge_kit.dart';
import 'challenge_screen.dart';
import 'challenges.dart';
import 'parts.dart' show upper;
import '../screen_top.dart';

/// A square of the grid: its row and column.
typedef Square = (int, int);

String _squareKey(Square s) => '${s.$1}.${s.$2}';

Square? _squareOf(Object? key) {
  if (key is! String) return null;
  final List<String> parts = key.split('.');
  if (parts.length != 2) return null;
  final int? r = int.tryParse(parts[0]), c = int.tryParse(parts[1]);
  return r == null || c == null ? null : (r, c);
}

/// "3:07", or "1:02:07" past the hour.
String crosswordClock(int seconds) {
  final int h = seconds ~/ 3600, m = (seconds ~/ 60) % 60, s = seconds % 60;
  final String ss = s.toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$ss' : '$m:$ss';
}

/// The day's crossword, as its screen plays it.
class CrosswordChallenge extends ChallengeGame {
  CrosswordChallenge({required this.daily, required this.title, this.onStory}) {
    _restore();
  }

  /// The play's key in the day's store, and the game's keys' prefix.
  static const String key = 'crossword';

  final DailyCrossword daily;
  Crossword get grid => daily.grid;

  /// The game's name, for the score sent on.
  final String title;

  /// Opens a story's page; its own page over the screen when none.
  final void Function(BuildContext context, Pill story)? onStory;

  /// What the reader has put in each square.
  final Map<Square, String> filled = {};

  /// The squares revealed.
  final Set<Square> revealed = {};

  /// The squares marked wrong, by a check or by a grid filled but not
  /// right; a mark stays until its square is typed over.
  final Set<Square> marked = {};

  /// Every square ever marked wrong: the help a check gave, each square
  /// counted once however often it was marked.
  final Set<Square> flagged = {};

  bool _begun = false;
  bool _done = false;
  int _keptMs = 0;
  final Stopwatch _watch = Stopwatch();
  Timer? _tick;

  /// The clock, in whole seconds, for what shows it.
  final ValueNotifier<int> seconds = ValueNotifier<int>(0);

  @override
  String get id => key;

  /// Whether Begin was pressed: the grid is shown, its clock running.
  bool get begun => _begun;

  @override
  bool get over => _done;

  int get elapsedMs => _keptMs + _watch.elapsedMilliseconds;

  /// Today's figure on the tile once solved: the time.
  static String? todayTime() {
    final Object? kept = ExplorePlay.instance[key];
    if (kept is Map && kept['done'] == true && kept['ms'] is int) {
      return crosswordClock((kept['ms'] as int) ~/ 1000);
    }
    return null;
  }

  void _restore() {
    final Object? kept = ExplorePlay.instance[key];
    if (kept is! Map || kept['sig'] != grid.signature) return;
    final Object? f = kept['f'];
    if (f is Map) {
      for (final MapEntry<Object?, Object?> e in f.entries) {
        final Square? s = _squareOf(e.key);
        final Object? v = e.value;
        if (s != null && v is String && grid.solutionAt(s.$1, s.$2) != null) {
          filled[s] = v;
        }
      }
    }
    void squares(Object? list, Set<Square> into) {
      if (list is! List) return;
      for (final Object? k in list) {
        if (_squareOf(k) case final Square s
            when grid.solutionAt(s.$1, s.$2) != null) {
          into.add(s);
        }
      }
    }

    squares(kept['rev'], revealed);
    squares(kept['bad'], marked);
    squares(kept['chk'], flagged);
    _keptMs = kept['ms'] is int ? kept['ms'] as int : 0;
    _begun = kept['b'] == true;
    _done = kept['done'] == true;
    seconds.value = _keptMs ~/ 1000;
  }

  void _keep() => ExplorePlay.instance.put(key, {
    'sig': grid.signature,
    'f': {
      for (final MapEntry<Square, String> e in filled.entries)
        _squareKey(e.key): e.value,
    },
    'rev': [for (final Square s in revealed) _squareKey(s)],
    'bad': [for (final Square s in marked) _squareKey(s)],
    'chk': [for (final Square s in flagged) _squareKey(s)],
    'ms': elapsedMs,
    'b': _begun,
    'done': _done,
  });

  @override
  String rules(AppLocalizations l) => l.xwRules;

  @override
  String playLabel(AppLocalizations l) =>
      filled.isNotEmpty ? l.gameContinue : l.gamePlay;

  @override
  void start() {}

  /// Begin: the grid, and its clock.
  void begin() {
    if (!_begun) {
      _begun = true;
      Analytics.capture('explore crossword started', {
        'news': grid.fromNews,
        'words': grid.entries.length,
      });
    }
    _run();
    _keep();
    notifyListeners();
  }

  void _run() {
    if (_done || _watch.isRunning) return;
    _watch.start();
    _tick ??= Timer.periodic(const Duration(milliseconds: 250), (_) {
      seconds.value = elapsedMs ~/ 1000;
    });
  }

  void _pause() {
    if (_watch.isRunning) {
      _watch.stop();
      _keptMs += _watch.elapsedMilliseconds;
      _watch.reset();
    }
    _tick?.cancel();
    _tick = null;
    seconds.value = _keptMs ~/ 1000;
  }

  @override
  void started({required bool calm}) {
    // A grid left this morning goes on where it was, its clock with it.
    if (_begun && !_done) _run();
  }

  @override
  void leave() {
    _pause();
    _keep();
  }

  @override
  void dispose() {
    _pause();
    if (_begun) _keep();
    seconds.dispose();
    super.dispose();
  }

  /// Every square filled.
  bool get full => grid.cells.every(filled.containsKey);

  /// Every square filled, and right.
  bool get solved =>
      grid.cells.every((s) => filled[s] == grid.solutionAt(s.$1, s.$2));

  /// Whether the letter in [s] is the one that belongs there.
  bool rightAt(Square s) => filled[s] == grid.solutionAt(s.$1, s.$2);

  /// The squares of the grid whose letter is there and wrong.
  Iterable<Square> get _wrong =>
      grid.cells.where((s) => filled.containsKey(s) && !rightAt(s));

  /// Puts [letter] in [s], or empties it; a revealed square keeps its own.
  /// Either way its mark, if it had one, goes.
  void put(Square s, String? letter) {
    if (_done || revealed.contains(s)) return;
    final bool wasFull = full;
    if (letter == null) {
      filled.remove(s);
    } else {
      filled[s] = letter;
    }
    marked.remove(s);
    _settle(wasFull: wasFull);
  }

  /// Shows the letter that belongs in [s].
  void reveal(Square s) => revealAll([s]);

  /// Shows the letters that belong in [squares]; a square already right
  /// stays the reader's own and is not counted. How many were shown.
  int revealAll(Iterable<Square> squares) {
    if (_done) return 0;
    final bool wasFull = full;
    int shown = 0;
    for (final Square s in squares) {
      final String? right = grid.solutionAt(s.$1, s.$2);
      if (right == null || filled[s] == right) continue;
      filled[s] = right;
      revealed.add(s);
      marked.remove(s);
      shown++;
    }
    if (shown > 0) _settle(wasFull: wasFull);
    return shown;
  }

  /// Marks the wrong letters among [squares], without showing what goes
  /// there; an empty square is passed over. How many letters were looked
  /// at, and how many of them are wrong.
  ({int seen, int wrong}) check(Iterable<Square> squares) {
    if (_done) return (seen: 0, wrong: 0);
    int seen = 0, wrong = 0;
    for (final Square s in squares) {
      if (!filled.containsKey(s)) continue;
      seen++;
      if (!rightAt(s)) {
        marked.add(s);
        flagged.add(s);
        wrong++;
      }
    }
    if (wrong > 0) {
      Analytics.capture('explore crossword checked', {'wrong': wrong});
    }
    _keep();
    notifyListeners();
    return (seen: seen, wrong: wrong);
  }

  void _settle({required bool wasFull}) {
    if (full && solved) {
      _pause();
      _done = true;
      marked.clear();
      Analytics.capture('explore crossword finished', {
        'seconds': _keptMs ~/ 1000,
        'revealed': revealed.length,
        'checked': flagged.length,
        'news': grid.fromNews,
      });
    } else if (full && (!wasFull || marked.isEmpty)) {
      // Filled, and not right: the wrong letters are marked, as a check
      // would, when the last square goes in, and again once every mark has
      // been typed over and the grid is still not right; not at each
      // letter in between, so the grid can't be solved by trying letters.
      for (final Square s in _wrong) {
        marked.add(s);
        flagged.add(s);
      }
    }
    _keep();
    notifyListeners();
  }

  void openStory(BuildContext context, Pill story) {
    final open = onStory;
    if (open != null) {
      open(context, story);
    } else {
      NewsStoryPage.open(context, story);
    }
  }

  @override
  Widget play(BuildContext context, GameKit kit) => _begun
      ? CrosswordBoard(game: this, kit: kit)
      : CrosswordOpening(game: this, kit: kit);

  @override
  GameOutcome outcome(BuildContext context, GameKit kit) {
    final l = context.l10n;
    final String time = crosswordClock(_keptMs ~/ 1000);
    final int shown = revealed.length, checked = flagged.length;
    final List<String> lines = [
      if (shown == 0 && checked == 0) l.xwClean,
      if (shown > 0) l.xwHelped(shown),
      if (checked > 0) l.xwChecked(checked),
      if (grid.fromNews) l.xwFromNews,
    ];
    return GameOutcome(
      score: time,
      label: l.xwSolved(time),
      line: lines.join(' '),
      figures: [
        (label: l.xwTime, value: time),
        (label: l.xwWords, value: '${grid.entries.length}'),
        (label: l.xwShown, value: '$shown'),
      ],
      board: Center(
        child: SizedBox(
          width: 220,
          child: CrosswordGrid(game: this, accent: kit.look.tone, maxSide: 220),
        ),
      ),
      reviewTitle: daily.stories.isEmpty ? null : l.xwStories,
      review: [
        for (final Pill story in daily.stories)
          GameReviewItem(
            key: ValueKey('crossword-story-${story.id}'),
            text: _headline(story),
            detail: [
              for (final CrosswordEntry e in grid.entries)
                if (e.word.story == story.id) e.answer,
            ].join(' · '),
            semantics: _headline(story),
            onTap: () => openStory(context, story),
          ),
      ],
    );
  }

  @override
  Future<void> share(BuildContext context) {
    final l = context.l10n;
    final String time = crosswordClock(_keptMs ~/ 1000);
    return shareGame(
      context,
      text: [
        l.gameShareHead(title, gameDate(context)),
        l.xwSolved(time),
        ShareRef.challenges.link,
      ].join('\n'),
      event: 'explore crossword shared',
      facts: {
        'seconds': _keptMs ~/ 1000,
        'revealed': revealed.length,
        'checked': flagged.length,
      },
    );
  }
}

String _headline(Pill p) {
  final scene = p.scene;
  return scene is NewsScene ? scene.headline : p.question;
}

String? _outlet(Pill p) {
  final scene = p.scene;
  return scene is NewsScene && scene.outlet.isNotEmpty ? scene.outlet : null;
}

// ── What it is made from ─────────────────────────────────────────────────

/// Before the grid: the day, the grid's shape, the stories, and Begin.
class CrosswordOpening extends StatelessWidget {
  const CrosswordOpening({super.key, required this.game, required this.kit});

  final CrosswordChallenge game;
  final GameKit kit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = kit.palette;
    final ChallengeRoom room = kit.room;
    final Color tone = legibleOn(kit.look.tone.on(p), p.surface);
    final TextScaler scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.6);
    final Crossword grid = game.grid;
    final List<Pill> stories = game.daily.stories;
    return Padding(
      padding: EdgeInsets.only(bottom: room.foot),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The name in the head, as on every challenge's screen.
          ChallengeRunningHead(id: game.id, room: room, title: kit.look.title),
          Expanded(
            child: SingleChildScrollView(
              key: const ValueKey('crossword-opening'),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    upper(context, gameDate(context)),
                    textScaler: scaler,
                    style: challengeSmallCaps(tone, 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    [
                      l.xwWordCount(grid.entries.length),
                      if (stories.isNotEmpty) l.xwStoryCount(stories.length),
                    ].join(' · '),
                    key: const ValueKey('crossword-title'),
                    textScaler: scaler,
                    style:
                        AppText.display(
                          size: 24,
                          weight: FontWeight.w600,
                          height: 1.15,
                          spacing: -0.4,
                          color: p.ink,
                        ).copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: ExcludeSemantics(
                      child: CustomPaint(
                        size: Size(grid.cols * 28.0, grid.rows * 28.0),
                        painter: _ShapePainter(
                          grid: grid,
                          ink: p.ink,
                          tone: kit.look.tone.vivid,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  if (stories.isNotEmpty) ...[
                    ChallengeRule(colour: tone),
                    const SizedBox(height: 8),
                    GameLabel(l.xwMadeFrom),
                    const SizedBox(height: 6),
                    for (final Pill story in stories)
                      _StoryRow(
                        key: ValueKey('crossword-from-${story.id}'),
                        story: story,
                        onTap: () => game.openStory(context, story),
                      ),
                  ] else
                    Text(
                      l.xwEvergreen,
                      textScaler: scaler,
                      style: AppText.body(
                        size: 16,
                        weight: FontWeight.w500,
                        height: 1.4,
                        color: p.ink.withValues(alpha: 0.86),
                      ),
                    ),
                  const SizedBox(height: 18),
                  Text(
                    '${l.xwRules} ${l.xwHow}',
                    textScaler: scaler,
                    style: AppText.body(
                      size: 15,
                      height: 1.45,
                      color: p.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: GameButton.primary(
              key: const ValueKey('crossword-begin'),
              label: game.playLabel(l),
              onTap: game.begin,
            ),
          ),
        ],
      ),
    );
  }
}

/// One story the grid is made from: its headline in the app's serif, its
/// outlet under it, a tap from its page.
class _StoryRow extends StatelessWidget {
  const _StoryRow({super.key, required this.story, required this.onTap});

  final Pill story;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final String? outlet = _outlet(story);
    final TextScaler scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.6);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: p.line, width: 0.8)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _headline(story),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textScaler: scaler,
                      style: AppText.display(
                        size: 17,
                        weight: FontWeight.w500,
                        height: 1.25,
                        color: p.ink,
                      ),
                    ),
                    if (outlet != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        outlet,
                        textScaler: scaler,
                        style: AppText.body(
                          size: 13,
                          weight: FontWeight.w500,
                          color: p.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.chevron_right_rounded, size: 20, color: p.inkFaint),
            ],
          ),
        ),
      ),
    );
  }
}

/// The grid's shape in miniature: its squares, unnumbered and empty.
class _ShapePainter extends CustomPainter {
  const _ShapePainter({
    required this.grid,
    required this.ink,
    required this.tone,
  });

  final Crossword grid;
  final Color ink;
  final Color tone;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / grid.cols;
    // Filled squares, no outlines: the shape in the page's ink, warmed a
    // touch by the challenge's tone.
    final Paint fill = Paint()..color = ink.withValues(alpha: 0.14);
    for (final Square c in grid.cells) {
      final Rect r = Rect.fromLTWH(c.$2 * s, c.$1 * s, s, s).deflate(1.2);
      final RRect rr = RRect.fromRectAndRadius(r, const Radius.circular(3));
      canvas.drawRRect(rr, fill);
    }
  }

  @override
  bool shouldRepaint(_ShapePainter old) =>
      old.grid != grid || old.ink != ink || old.tone != tone;
}

// ── The grid ─────────────────────────────────────────────────────────────

/// The grid being solved: the clock and the ways aside at the top, the
/// grid, the clue in hand, and the keyboard.
class CrosswordBoard extends StatefulWidget {
  const CrosswordBoard({super.key, required this.game, required this.kit});

  final CrosswordChallenge game;
  final GameKit kit;

  @override
  State<CrosswordBoard> createState() => _CrosswordBoardState();
}

class _CrosswordBoardState extends State<CrosswordBoard> {
  CrosswordChallenge get game => widget.game;
  Crossword get grid => game.grid;

  late Square _at;
  bool _across = true;

  /// What the last check found, said where the grid's own news goes,
  /// until the next letter or square.
  String? _note;
  bool _noteOff = false;

  /// The phone's own keyboard, typing into a field no one sees. A
  /// zero-width space always sits in it, so a backspace has something to
  /// take and is noticed.
  static const String _sentinel = '\u200B';
  final TextEditingController _field = TextEditingController(text: _sentinel);
  final FocusNode _focus = FocusNode(debugLabel: 'crossword-input');

  void _resetField() {
    _field.value = const TextEditingValue(
      text: _sentinel,
      selection: TextSelection.collapsed(offset: _sentinel.length),
    );
  }

  void _onField(String value) {
    if (!value.contains(_sentinel)) {
      _resetField();
      _delete();
      return;
    }
    final String typed = value.replaceAll(_sentinel, '').toUpperCase();
    final Iterable<RegExpMatch> letters = RegExp('[A-Z]').allMatches(typed);
    _resetField();
    if (letters.isNotEmpty) _type(letters.last.group(0)!);
  }

  void _openKeys() {
    if (game.over) return;
    if (_focus.hasFocus) {
      SystemChannels.textInput.invokeMethod<void>('TextInput.show');
    } else {
      _focus.requestFocus();
    }
  }

  @override
  void dispose() {
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !game.over) _focus.requestFocus();
    });
    final CrosswordEntry first = grid.entries.first;
    _across = first.across;
    _at = _firstOpen(first) ?? (first.row, first.col);
  }

  CrosswordEntry get _entry =>
      grid.entryAt(_at.$1, _at.$2, across: _across) ??
      grid.entryAt(_at.$1, _at.$2, across: !_across)!;

  Square? _firstOpen(CrosswordEntry e) {
    for (final Square s in e.cells) {
      if (!game.filled.containsKey(s)) return s;
    }
    return null;
  }

  void _select(Square s) {
    _openKeys();
    setState(() {
      _note = null;
      if (s == _at) {
        if (grid.entryAt(s.$1, s.$2, across: !_across) != null) {
          _across = !_across;
        }
      } else {
        _at = s;
        if (grid.entryAt(s.$1, s.$2, across: _across) == null) {
          _across = !_across;
        }
      }
    });
  }

  void _toEntry(CrosswordEntry e) {
    setState(() {
      _note = null;
      _across = e.across;
      _at = _firstOpen(e) ?? (e.row, e.col);
    });
  }

  void _step(int by) {
    final List<CrosswordEntry> all = grid.entries;
    final int i = all.indexOf(_entry);
    _toEntry(all[(i + by + all.length) % all.length]);
  }

  /// After a letter: the next open square of the word, else of the words
  /// after it.
  void _advance() {
    final CrosswordEntry e = _entry;
    final List<Square> cells = e.cells;
    final int i = cells.indexOf(_at);
    for (int j = i + 1; j < cells.length; j++) {
      if (!game.filled.containsKey(cells[j])) {
        _at = cells[j];
        return;
      }
    }
    final List<CrosswordEntry> all = grid.entries;
    final int k = all.indexOf(e);
    for (int n = 1; n <= all.length; n++) {
      final CrosswordEntry next = all[(k + n) % all.length];
      final Square? open = _firstOpen(next);
      if (open != null) {
        _across = next.across;
        _at = open;
        return;
      }
    }
    if (i + 1 < cells.length) _at = cells[i + 1];
  }

  void _type(String letter) {
    if (game.over) return;
    HapticFeedback.selectionClick();
    setState(() {
      _note = null;
      if (!game.revealed.contains(_at)) game.put(_at, letter);
      if (!game.over) _advance();
    });
    _finishIfDone();
  }

  void _delete() {
    if (game.over) return;
    HapticFeedback.selectionClick();
    setState(() {
      _note = null;
      if (game.filled.containsKey(_at) && !game.revealed.contains(_at)) {
        game.put(_at, null);
        return;
      }
      final List<Square> cells = _entry.cells;
      final int i = cells.indexOf(_at);
      if (i > 0) {
        _at = cells[i - 1];
        game.put(_at, null);
      }
    });
  }

  /// Reveal's square: the one in hand, or, when its letter is already
  /// right, the first of the word's that is not.
  void _revealLetter() {
    if (game.over) return;
    setState(() {
      _note = null;
      Square target = _at;
      final String? right = grid.solutionAt(_at.$1, _at.$2);
      if (game.filled[_at] == right) {
        for (final Square s in _entry.cells) {
          if (game.filled[s] != grid.solutionAt(s.$1, s.$2)) {
            target = s;
            break;
          }
        }
      }
      game.reveal(target);
      _at = target;
      if (!game.over) _advance();
    });
    _finishIfDone();
  }

  /// The squares a check or a reveal is for.
  Iterable<Square> _scope(_Scope scope) => switch (scope) {
    _Scope.letter => [_at],
    _Scope.word => _entry.cells,
    _Scope.grid => grid.cells,
  };

  Future<_Scope?> _ask({required bool check}) async {
    final _Scope? picked = await showModalBottomSheet<_Scope>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _HelpSheet(check: check),
    );
    if (mounted) _openKeys();
    return mounted ? picked : null;
  }

  /// Check: the wrong letters of the square, the word or the grid marked,
  /// and what was found said under the grid.
  Future<void> _check() async {
    if (game.over) return;
    final _Scope? scope = await _ask(check: true);
    if (scope == null || game.over || !mounted) return;
    final l = context.l10n;
    final ({int seen, int wrong}) found = game.check(_scope(scope));
    HapticFeedback.lightImpact();
    setState(() {
      _noteOff = found.wrong > 0;
      _note = found.seen == 0
          ? l.xwCheckEmpty
          : found.wrong == 0
          ? l.xwCheckFine
          : l.xwCheckOff(found.wrong);
    });
  }

  /// Reveal: the square in hand, the word, or the grid, the last of all.
  Future<void> _reveal() async {
    if (game.over) return;
    final _Scope? scope = await _ask(check: false);
    if (scope == null || game.over || !mounted) return;
    if (scope == _Scope.letter) return _revealLetter();
    setState(() {
      _note = null;
      game.revealAll(_scope(scope));
      if (!game.over) _advance();
    });
    _finishIfDone();
  }

  void _finishIfDone() {
    if (!game.over) return;
    HapticFeedback.mediumImpact();
    widget.kit.say(context.l10n.xwSolved(crosswordClock(game.seconds.value)));
    widget.kit.finish(after: const Duration(milliseconds: 700));
  }

  Future<void> _clues() async {
    final CrosswordEntry? picked = await showModalBottomSheet<CrosswordEntry>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          _ClueSheet(game: game, current: _entry, tone: widget.kit.look.tone),
    );
    if (!mounted) return;
    if (picked != null) _toEntry(picked);
    _openKeys();
  }

  String _direction(AppLocalizations l, bool across) =>
      across ? l.xwAcross : l.xwDown;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final GameKit kit = widget.kit;
    final Palette p = kit.palette;
    final ChallengeRoom room = kit.room;
    final CrosswordEntry entry = _entry;
    final bool off = game.full && !game.solved && game.marked.isNotEmpty;
    final String? message = _note ?? (off ? l.xwOff(game.marked.length) : null);
    final bool alarm = _note == null ? off : _noteOff;
    final Color tone = legibleOn(kit.look.tone.on(p), p.surface);
    final TextScaler scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.3);
    final double inset = MediaQuery.viewInsetsOf(context).bottom;
    final double bottom = inset > 0
        ? inset
        : MediaQuery.paddingOf(context).bottom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Unseen: where the phone's keyboard types.
        SizedBox(
          height: 0,
          child: Opacity(
            opacity: 0,
            child: TextField(
              key: const ValueKey('crossword-input'),
              controller: _field,
              focusNode: _focus,
              autocorrect: false,
              enableSuggestions: false,
              enableIMEPersonalizedLearning: false,
              textCapitalization: TextCapitalization.characters,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              showCursor: false,
              enableInteractiveSelection: false,
              readOnly: game.over,
              onChanged: _onField,
              onSubmitted: (_) {
                _step(1);
                _focus.requestFocus();
              },
              decoration: const InputDecoration.collapsed(hintText: null),
              style: const TextStyle(fontSize: 1, color: Color(0x00000000)),
            ),
          ),
        ),
        ChallengeRunningHead(id: game.id, room: room, title: kit.look.title),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: Row(
            children: [
              Icon(Icons.timer_outlined, size: 18, color: p.inkMuted),
              const SizedBox(width: 6),
              ValueListenableBuilder<int>(
                valueListenable: game.seconds,
                builder: (context, s, _) => Text(
                  crosswordClock(s),
                  key: const ValueKey('crossword-clock'),
                  textScaler: scaler,
                  semanticsLabel: '${l.xwTime} ${crosswordClock(s)}',
                  style:
                      AppText.body(
                        size: 17,
                        weight: FontWeight.w600,
                        color: p.ink,
                      ).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: LayoutBuilder(
                  // Three ways aside, named; where their names don't fit,
                  // the clues' goes first, then the others', their icons
                  // staying.
                  builder: (context, box) {
                    final List<(String, IconData, String?, VoidCallback)>
                    asides = [
                      (
                        'clues',
                        Icons.format_list_bulleted_rounded,
                        null,
                        _clues,
                      ),
                      (
                        'check',
                        Icons.spellcheck_rounded,
                        l.xwCheckHint,
                        _check,
                      ),
                      (
                        'reveal',
                        Icons.lightbulb_outline_rounded,
                        l.xwRevealHint,
                        _reveal,
                      ),
                    ];
                    final List<String> names = [
                      l.xwClues,
                      l.xwCheck,
                      l.xwReveal,
                    ];
                    final TextScaler small = MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.2);
                    double width(int named) {
                      double w = 8.0 * (asides.length - 1);
                      for (int i = 0; i < asides.length; i++) {
                        w += _Aside.widthOf(
                          i >= asides.length - named ? names[i] : null,
                          small,
                        );
                      }
                      return w;
                    }

                    int named = asides.length;
                    while (named > 0 && width(named) > box.maxWidth - 4) {
                      named--;
                    }
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        for (int i = 0; i < asides.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          _Aside(
                            key: ValueKey('crossword-${asides[i].$1}'),
                            icon: asides[i].$2,
                            label: names[i],
                            semantics: asides[i].$3,
                            named: i >= asides.length - named,
                            onTap: asides[i].$4,
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: LayoutBuilder(
              // The grid at its own size, never under 30pt a square: when
              // the room above the keys is shorter, it scrolls instead.
              builder: (context, box) {
                final int rows = game.grid.rows;
                final double fit = box.maxHeight / rows;
                final double h = fit < CrosswordGrid.minSide
                    ? CrosswordGrid.minSide * rows
                    : box.maxHeight;
                final Widget board = CrosswordGrid(
                  game: game,
                  accent: kit.look.tone,
                  maxSide: box.maxWidth,
                  maxHeight: h,
                  at: _at,
                  entry: entry,
                  onTap: _select,
                );
                return h > box.maxHeight
                    ? SingleChildScrollView(
                        key: const ValueKey('crossword-grid-scroll'),
                        child: Center(child: board),
                      )
                    : Center(child: board);
              },
            ),
          ),
        ),
        if (message != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                message,
                key: const ValueKey('crossword-not-yet'),
                textAlign: TextAlign.center,
                textScaler: scaler,
                style: AppText.body(
                  size: 14,
                  weight: FontWeight.w600,
                  color: alarm ? p.alert : p.inkMuted,
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: _ClueBar(
            label: l.xwClueHead(entry.number, _direction(l, entry.across)),
            clue: entry.word.clue,
            length: entry.length,
            tone: tone,
            onPrev: () => _step(-1),
            onNext: () => _step(1),
            onTap: () => _select(_at),
          ),
        ),
        SizedBox(height: 8 + bottom),
      ],
    );
  }
}

/// A small way aside at the top: the clues, a check, a reveal. Named,
/// or, where the row is short, its icon alone.
class _Aside extends StatelessWidget {
  const _Aside({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.semantics,
    this.named = true,
  });

  final IconData icon;
  final String label;
  final String? semantics;
  final VoidCallback onTap;
  final bool named;

  static TextStyle _style(Color ink) =>
      AppText.body(size: 14, weight: FontWeight.w600, color: ink);

  /// How wide one is, with [label] or, when none, its icon alone.
  static double widthOf(String? label, TextScaler scaler) {
    if (label == null) return 16 + 20.0;
    final TextPainter tp = TextPainter(
      text: TextSpan(text: label, style: _style(const Color(0xFF000000))),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final double w = 16 + 6 + tp.width + 24 + 1;
    tp.dispose();
    return w;
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Semantics(
      button: true,
      label: semantics ?? label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: named ? 12 : 10,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: p.ink.withValues(alpha: p.isDark ? 0.09 : 0.06),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: p.ink),
                if (named) ...[
                  const SizedBox(width: 6),
                  Text(
                    label,
                    maxLines: 1,
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.2),
                    style: _style(p.ink),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The grid itself, as large as the room allows up to a comfortable size:
/// the squares of the word in hand washed in the challenge's tone, the
/// square in hand more, numbers small in a corner, letters in the serif.
class CrosswordGrid extends StatelessWidget {
  const CrosswordGrid({
    super.key,
    required this.game,
    required this.accent,
    required this.maxSide,
    this.maxHeight = double.infinity,
    this.at,
    this.entry,
    this.onTap,
  });

  final CrosswordChallenge game;
  final ChallengeTone accent;
  final double maxSide;
  final double maxHeight;
  final Square? at;
  final CrosswordEntry? entry;
  final ValueChanged<Square>? onTap;

  /// The smallest a square gets in play; below it the grid scrolls.
  static const double minSide = 30;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final Crossword grid = game.grid;
    final double side = [
      maxSide / grid.cols,
      maxHeight / grid.rows,
      48.0,
    ].reduce((a, b) => a < b ? a : b).floorToDouble();
    // A wash of the ink rather than a colour of its own, so the squares
    // read on the page and on the report's panel alike.
    final Color square = p.ink.withValues(alpha: p.isDark ? 0.12 : 0.08);
    final Color word = Color.alphaBlend(
      accent.vivid.withValues(alpha: p.isDark ? 0.20 : 0.16),
      square,
    );
    final Color here = Color.alphaBlend(
      accent.vivid.withValues(alpha: p.isDark ? 0.48 : 0.42),
      square,
    );
    final Color shown = legibleOn(accent.on(p), p.surface);
    // A wrong letter marked: its square washed in the alert's coral, the
    // letter in it, a small corner of it; the words it is in, fainter.
    final Set<Square> marked = game.marked;
    final Set<Square> offWords = {
      for (final CrosswordEntry e in grid.entries)
        if (e.cells.any(marked.contains)) ...e.cells,
    };
    Color ground(Square s) {
      final Color base = s == at
          ? here
          : (entry?.covers(s.$1, s.$2) ?? false)
          ? word
          : square;
      if (marked.contains(s)) {
        return Color.alphaBlend(
          p.alert.withValues(alpha: p.isDark ? 0.26 : 0.18),
          base,
        );
      }
      if (offWords.contains(s)) {
        return Color.alphaBlend(
          p.alert.withValues(alpha: p.isDark ? 0.09 : 0.06),
          base,
        );
      }
      return base;
    }

    return SizedBox(
      key: const ValueKey('crossword-grid'),
      width: side * grid.cols,
      height: side * grid.rows,
      child: Stack(
        children: [
          for (final Square s in grid.cells)
            Positioned(
              left: s.$2 * side,
              top: s.$1 * side,
              width: side,
              height: side,
              child: _Cell(
                key: ValueKey('crossword-cell-${s.$1}-${s.$2}'),
                side: side,
                number: grid.numberAt(s.$1, s.$2),
                letter: game.filled[s],
                revealed: game.revealed.contains(s),
                marked: marked.contains(s),
                ground: ground(s),
                ink: p.ink,
                shownInk: shown,
                offInk: p.alert,
                label: [
                  l.xwSquare(s.$1 + 1, s.$2 + 1, game.filled[s] ?? l.xwEmpty),
                  if (marked.contains(s)) l.xwMarked,
                ].join(', '),
                onTap: onTap == null ? null : () => onTap!(s),
              ),
            ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    super.key,
    required this.side,
    required this.number,
    required this.letter,
    required this.revealed,
    required this.marked,
    required this.ground,
    required this.ink,
    required this.shownInk,
    required this.offInk,
    required this.label,
    this.onTap,
  });

  final double side;
  final int? number;
  final String? letter;
  final bool revealed;
  final bool marked;
  final Color ground;
  final Color ink;
  final Color shownInk;
  final Color offInk;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final double gap = side > 30 ? 1.5 : 1;
    return Semantics(
      label: label,
      button: onTap != null,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: EdgeInsets.all(gap),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: ground,
              borderRadius: BorderRadius.circular(side * 0.14),
            ),
            child: Stack(
              children: [
                if (marked)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: CustomPaint(
                      key: const ValueKey('crossword-mark'),
                      size: Size.square(side * 0.3),
                      painter: _CornerPainter(
                        colour: offInk,
                        radius: side * 0.14,
                      ),
                    ),
                  ),
                if (number != null)
                  Positioned(
                    left: side * 0.08,
                    top: side * 0.04,
                    child: Text(
                      '$number',
                      textScaler: TextScaler.noScaling,
                      style: AppText.body(
                        size: (side * 0.26).clamp(8.0, 12.0),
                        weight: FontWeight.w600,
                        height: 1,
                        color: ink.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                if (letter != null)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: side * 0.1),
                      child: Text(
                        letter!,
                        textScaler: TextScaler.noScaling,
                        style: AppText.display(
                          size: side * 0.56,
                          weight: FontWeight.w600,
                          height: 1,
                          color: marked
                              ? offInk
                              : revealed
                              ? shownInk
                              : ink,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A wrong letter's mark: the square's top right corner, filled, its
/// curve the square's own.
class _CornerPainter extends CustomPainter {
  const _CornerPainter({required this.colour, required this.radius});

  final Color colour;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, r = radius.clamp(0, w * 0.6).toDouble();
    final Path corner = Path()
      ..moveTo(0, 0)
      ..lineTo(w - r, 0)
      ..arcToPoint(Offset(w, r), radius: Radius.circular(r))
      ..lineTo(w, w)
      ..close();
    canvas.drawPath(corner, Paint()..color = colour);
  }

  @override
  bool shouldRepaint(_CornerPainter old) =>
      old.colour != colour || old.radius != radius;
}

/// What a check or a reveal is for.
enum _Scope { letter, word, grid }

/// Check's or Reveal's choice: the square in hand, its word, or the whole
/// grid, the last.
class _HelpSheet extends StatelessWidget {
  const _HelpSheet({required this.check});

  final bool check;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final String kind = check ? 'check' : 'reveal';
    final TextScaler scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.4);
    final List<(_Scope, IconData, String)> rows = [
      (_Scope.letter, Icons.crop_square_rounded, l.xwThisLetter),
      (_Scope.word, Icons.view_week_outlined, l.xwThisWord),
      (_Scope.grid, Icons.grid_view_outlined, l.xwWholeGrid),
    ];
    return Container(
      key: ValueKey('crossword-$kind-sheet'),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 8, bottom: 16),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.inkFaint,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                check ? l.xwCheck : l.xwReveal,
                textScaler: scaler,
                style: AppText.display(
                  size: 22,
                  weight: FontWeight.w600,
                  spacing: -0.3,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                check ? l.xwCheckLine : l.xwRevealLine,
                textScaler: scaler,
                style: AppText.body(size: 14.5, height: 1.4, color: p.inkMuted),
              ),
              const SizedBox(height: 14),
              for (final (int i, (_Scope, IconData, String) row)
                  in rows.indexed) ...[
                if (i > 0) const SizedBox(height: 8),
                Semantics(
                  button: true,
                  child: Material(
                    color: p.ink.withValues(alpha: p.isDark ? 0.08 : 0.05),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      key: ValueKey('crossword-$kind-${row.$1.name}'),
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.of(context).pop(row.$1),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 52),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Icon(row.$2, size: 20, color: p.ink),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  row.$3,
                                  textScaler: scaler,
                                  style: AppText.body(
                                    size: 16,
                                    weight: FontWeight.w600,
                                    color: p.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The clue in hand: its number and direction, the clue, how many letters;
/// the previous and the next either side. A tap on it turns the word in
/// hand the other way where another crosses there.
class _ClueBar extends StatelessWidget {
  const _ClueBar({
    required this.label,
    required this.clue,
    required this.length,
    required this.tone,
    required this.onPrev,
    required this.onNext,
    required this.onTap,
  });

  final String label;
  final String clue;
  final int length;
  final Color tone;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final TextScaler scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.3);
    return Container(
      key: const ValueKey('crossword-clue-bar'),
      constraints: const BoxConstraints(minHeight: 68),
      decoration: BoxDecoration(
        color: p.isDark
            ? Color.alphaBlend(p.ink.withValues(alpha: 0.07), p.surface)
            : p.surfaceRaised,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _Chevron(
            key: const ValueKey('crossword-prev'),
            icon: Icons.chevron_left_rounded,
            label: l.xwPrev,
            onTap: onPrev,
          ),
          Expanded(
            child: GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      upper(context, label),
                      key: const ValueKey('crossword-clue-label'),
                      maxLines: 1,
                      textScaler: scaler,
                      style: challengeSmallCaps(tone, 12),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$clue ($length)',
                      key: const ValueKey('crossword-clue'),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textScaler: scaler,
                      style: AppText.display(
                        size: 17,
                        weight: FontWeight.w500,
                        height: 1.25,
                        color: p.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _Chevron(
            key: const ValueKey('crossword-next'),
            icon: Icons.chevron_right_rounded,
            label: l.xwNext,
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 44,
        height: 56,
        child: Icon(icon, size: 26, color: context.p.ink),
      ),
    ),
  );
}

/// Every clue at once, Across and Down, the one in hand marked; a tap
/// takes the grid to it.
class _ClueSheet extends StatefulWidget {
  const _ClueSheet({
    required this.game,
    required this.current,
    required this.tone,
  });

  final CrosswordChallenge game;
  final CrosswordEntry current;
  final ChallengeTone tone;

  @override
  State<_ClueSheet> createState() => _ClueSheetState();
}

class _ClueSheetState extends State<_ClueSheet> {
  late bool _across = widget.current.across;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final Crossword grid = widget.game.grid;
    final Color tone = legibleOn(widget.tone.on(p), p.surface);
    final List<CrosswordEntry> shown = [
      for (final e in grid.entries)
        if (e.across == _across) e,
    ];
    final double top = screenTopOf(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height - top - 40,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 8, bottom: 12),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.inkFaint,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  key: const ValueKey('crossword-tabs'),
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: p.ink.withValues(alpha: p.isDark ? 0.08 : 0.05),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    children: [
                      for (final bool across in const [true, false])
                        Expanded(
                          child: Semantics(
                            button: true,
                            selected: _across == across,
                            child: GestureDetector(
                              key: ValueKey(
                                'crossword-tab-${across ? 'a' : 'd'}',
                              ),
                              onTap: () => setState(() => _across = across),
                              child: Container(
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _across == across
                                      ? p.surfaceRaised
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  across ? l.xwAcross : l.xwDown,
                                  style: AppText.body(
                                    size: 14,
                                    weight: FontWeight.w600,
                                    color: p.ink,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  children: [
                    for (final CrosswordEntry e in shown)
                      InkWell(
                        key: ValueKey(
                          'crossword-sheet-${e.number}${e.across ? 'a' : 'd'}',
                        ),
                        onTap: () => Navigator.of(context).pop(e),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 30,
                                child: Text(
                                  '${e.number}',
                                  style: AppText.display(
                                    size: 17,
                                    weight: FontWeight.w600,
                                    color:
                                        e.cells.any(widget.game.marked.contains)
                                        ? p.alert
                                        : e == widget.current
                                        ? tone
                                        : p.ink,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '${e.word.clue} (${e.length})',
                                  style: AppText.body(
                                    size: 15.5,
                                    weight: e == widget.current
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    height: 1.35,
                                    color: _complete(e) ? p.inkMuted : p.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _complete(CrosswordEntry e) =>
      e.cells.every(widget.game.filled.containsKey);
}
