/// The day's crossword: a small criss-cross grid made on the phone each
/// morning from the day's news (news_paper.dart), the same for everyone who
/// has the same paper. Every answer is a word of one of the stories, four
/// to eight letters of A to Z, and its clue is the story's own sentence
/// with the word taken out: "___ Space Telescope reveals billion-pixel
/// panoramas".
///
/// The words come first from what the paper says the story is about (a
/// card's `keywords`), then from the names in its headline and summary,
/// then from its longer words. The grid is laid out by [Crossword.layout],
/// seeded by the day, so the day's grid is the same on every phone and
/// every run: five to eight words, each crossing another, in a box of nine
/// squares a side at most.
///
/// A morning whose news gives too few words (a thin paper, a language whose
/// words are not written in A to Z) has a grid of words that stay true,
/// written by hand ([evergreenWords]), laid out by the same seed.
library;

import '../models/pill.dart';

/// One answer and its clue, and the story it came from, if any.
class CrosswordWord {
  const CrosswordWord(this.answer, this.clue, {this.story, this.tier = 0});

  /// A to Z, four to eight letters.
  final String answer;

  /// The clue, the answer blanked where the story's sentence said it.
  final String clue;

  /// The id of the story the word came from; none for an evergreen word.
  final String? story;

  /// How good a word it is for the grid, 0 the best: what the story is
  /// about, then a name in it, then any longer word of it.
  final int tier;
}

/// A word set in the grid.
class CrosswordEntry {
  CrosswordEntry(this.word, this.row, this.col, this.across);

  final CrosswordWord word;
  final int row;
  final int col;
  final bool across;

  /// The number its first square carries.
  int number = 0;

  String get answer => word.answer;
  int get length => word.answer.length;

  /// Its squares, first to last.
  List<(int, int)> get cells => [
    for (int i = 0; i < length; i++) across ? (row, col + i) : (row + i, col),
  ];

  bool covers(int r, int c) => across
      ? r == row && c >= col && c < col + length
      : c == col && r >= row && r < row + length;
}

/// A laid-out grid.
class Crossword {
  Crossword._(this.rows, this.cols, this.entries, this.fromNews);

  final int rows;
  final int cols;

  /// Across first, then down, each by number.
  final List<CrosswordEntry> entries;

  /// Whether its words are the day's news, or the evergreen ones.
  final bool fromNews;

  late final Map<(int, int), String> _letters = {
    for (final CrosswordEntry e in entries)
      for (final (int i, (int, int) cell) in e.cells.indexed) cell: e.answer[i],
  };

  /// The letter that belongs at [r], [c], or null for no square.
  String? solutionAt(int r, int c) => _letters[(r, c)];

  /// Every square that holds a letter.
  Iterable<(int, int)> get cells => _letters.keys;

  /// The number shown in a square, or null.
  int? numberAt(int r, int c) {
    for (final CrosswordEntry e in entries) {
      if (e.row == r && e.col == c) return e.number;
    }
    return null;
  }

  /// The entry through [r], [c] running [across], or null.
  CrosswordEntry? entryAt(int r, int c, {required bool across}) {
    for (final CrosswordEntry e in entries) {
      if (e.across == across && e.covers(r, c)) return e;
    }
    return null;
  }

  /// The stories the words came from, each once, in the grid's order.
  List<String> get stories => [
    ...{
      for (final CrosswordEntry e in entries)
        if (e.word.story case final String id) id,
    },
  ];

  /// Squares where two words cross.
  int get crossings {
    final Map<(int, int), int> seen = {};
    for (final CrosswordEntry e in entries) {
      for (final (int, int) c in e.cells) {
        seen[c] = (seen[c] ?? 0) + 1;
      }
    }
    return seen.values.where((n) => n > 1).length;
  }

  /// What tells one day's grid from another's: its answers in order.
  String get signature => [
    for (final CrosswordEntry e in entries)
      '${e.answer}${e.across ? 'a' : 'd'}${e.row}.${e.col}',
  ].join(',');

  /// Lays out a grid from [pool], the same for the same [seed]: up to
  /// [most] words, each crossing one already set, in a box of [span]
  /// squares a side at most. Null when fewer than [least] words would go
  /// in.
  static Crossword? layout(
    List<CrosswordWord> pool, {
    required int seed,
    int least = 5,
    int most = 8,
    int span = 9,
    bool fromNews = true,
  }) {
    final List<CrosswordWord> words = [
      for (final CrosswordWord w in pool)
        if (_fit(w.answer)) w,
    ];
    if (words.length < least) return null;
    final _Rng rng = _Rng(seed);
    _Grid? best;
    for (int attempt = 0; attempt < 48; attempt++) {
      final List<CrosswordWord> order = [...words];
      _shuffle(order, rng);
      // The better words first, a little mixed after the first tries.
      final Map<CrosswordWord, double> weight = {
        for (final CrosswordWord w in order)
          w: w.tier + (attempt == 0 ? 0 : rng.next() * 1.6),
      };
      order.sort((a, b) => weight[a]!.compareTo(weight[b]!));
      final _Grid? grid = _build(order, most: most, span: span);
      if (grid != null && (best == null || grid.score > best.score)) {
        best = grid;
      }
    }
    if (best == null || best.placed.length < least) return null;
    return best.finish(fromNews);
  }

  static _Grid? _build(
    List<CrosswordWord> order, {
    required int most,
    required int span,
  }) {
    // The first: the longest of the first few, across.
    int first = 0;
    for (int i = 1; i < order.length && i < 4; i++) {
      if (order[i].answer.length > order[first].answer.length) first = i;
    }
    final _Grid grid = _Grid();
    grid.put(order[first], 0, 0, true);
    final List<CrosswordWord> rest = [...order]..removeAt(first);
    bool added = true;
    while (added && grid.placed.length < most) {
      added = false;
      for (final CrosswordWord w in [...rest]) {
        if (grid.placed.length >= most) break;
        if (grid.has(w.answer) || grid.givesAway(w)) {
          rest.remove(w);
          continue;
        }
        final _Spot? spot = grid.bestSpot(w.answer, span);
        if (spot == null) continue;
        grid.put(w, spot.row, spot.col, spot.across);
        rest.remove(w);
        added = true;
      }
    }
    return grid;
  }
}

bool _fit(String a) =>
    a.length >= 4 && a.length <= 8 && RegExp(r'^[A-Z]+$').hasMatch(a);

class _Spot {
  const _Spot(this.row, this.col, this.across, this.score);
  final int row;
  final int col;
  final bool across;
  final double score;
}

class _Grid {
  final Map<(int, int), String> cells = {};
  final List<CrosswordEntry> placed = [];
  int minR = 0, maxR = 0, minC = 0, maxC = 0;

  bool has(String answer) => placed.any((e) => e.answer == answer);

  /// Whether [w]'s clue says a word already in, or a clue in says [w]:
  /// two clues that answer each other.
  bool givesAway(CrosswordWord w) {
    bool says(String clue, String answer) => RegExp(
      '(?<![A-Za-z])$answer(?![A-Za-z])',
      caseSensitive: false,
    ).hasMatch(clue);
    return placed.any(
      (e) => says(w.clue, e.answer) || says(e.word.clue, w.answer),
    );
  }

  void put(CrosswordWord w, int r, int c, bool across) {
    final CrosswordEntry e = CrosswordEntry(w, r, c, across);
    if (placed.isEmpty) {
      minR = maxR = r;
      minC = maxC = c;
    }
    for (final (int i, (int, int) cell) in e.cells.indexed) {
      cells[cell] = w.answer[i];
      minR = cell.$1 < minR ? cell.$1 : minR;
      maxR = cell.$1 > maxR ? cell.$1 : maxR;
      minC = cell.$2 < minC ? cell.$2 : minC;
      maxC = cell.$2 > maxC ? cell.$2 : maxC;
    }
    placed.add(e);
  }

  bool _empty(int r, int c) => !cells.containsKey((r, c));

  /// Where [a] crosses best: the most crossings, then the squarest box.
  _Spot? bestSpot(String a, int span) {
    _Spot? best;
    for (final MapEntry<(int, int), String> cell in cells.entries) {
      for (int i = 0; i < a.length; i++) {
        if (a[i] != cell.value) continue;
        for (final bool across in const [true, false]) {
          final int r = across ? cell.key.$1 : cell.key.$1 - i;
          final int c = across ? cell.key.$2 - i : cell.key.$2;
          final int? crossing = _fits(a, r, c, across);
          if (crossing == null) continue;
          final int r2 = across ? r : r + a.length - 1;
          final int c2 = across ? c + a.length - 1 : c;
          final int h = (r2 > maxR ? r2 : maxR) - (r < minR ? r : minR) + 1;
          final int w = (c2 > maxC ? c2 : maxC) - (c < minC ? c : minC) + 1;
          if (h > span || w > span) continue;
          final double score =
              crossing * 6.0 - (h * w) / 8.0 - (h - w).abs() * 0.7;
          if (best == null || score > best.score) {
            best = _Spot(r, c, across, score);
          }
        }
      }
    }
    return best;
  }

  /// How many squares [a] would share at [r], [c], or null where it cannot
  /// go: a clash, a word running on into another, a letter beside one.
  int? _fits(String a, int r, int c, bool across) {
    final int dr = across ? 0 : 1, dc = across ? 1 : 0;
    if (!_empty(r - dr, c - dc)) return null;
    if (!_empty(r + dr * a.length, c + dc * a.length)) return null;
    int crossing = 0;
    for (int i = 0; i < a.length; i++) {
      final int rr = r + dr * i, cc = c + dc * i;
      final String? there = cells[(rr, cc)];
      if (there != null) {
        if (there != a[i]) return null;
        // A square crossed already, both ways, cannot be crossed again.
        if (placed.any((e) => e.across == across && e.covers(rr, cc))) {
          return null;
        }
        crossing++;
      } else {
        // Nothing beside a new letter, across the way it runs.
        if (!_empty(rr + dc, cc + dr) || !_empty(rr - dc, cc - dr)) {
          return null;
        }
      }
    }
    return crossing == 0 ? null : crossing;
  }

  double get score {
    final int area = (maxR - minR + 1) * (maxC - minC + 1);
    int crossings = 0;
    final Map<(int, int), int> seen = {};
    for (final CrosswordEntry e in placed) {
      for (final (int, int) c in e.cells) {
        seen[c] = (seen[c] ?? 0) + 1;
      }
    }
    crossings = seen.values.where((n) => n > 1).length;
    final int stories = {for (final e in placed) e.word.story}.length;
    return placed.length * 100.0 +
        crossings * 12 +
        stories * 8 -
        area * 0.6 -
        ((maxR - minR) - (maxC - minC)).abs() * 2;
  }

  Crossword finish(bool fromNews) {
    final List<CrosswordEntry> out = [
      for (final CrosswordEntry e in placed)
        CrosswordEntry(e.word, e.row - minR, e.col - minC, e.across),
    ];
    // Numbered in reading order, a square that starts two words once.
    final List<(int, int)> starts = [
      ...{for (final e in out) (e.row, e.col)},
    ]..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
    for (final CrosswordEntry e in out) {
      e.number = starts.indexOf((e.row, e.col)) + 1;
    }
    out.sort((a, b) {
      if (a.across != b.across) return a.across ? -1 : 1;
      return a.number - b.number;
    });
    return Crossword._(maxR - minR + 1, maxC - minC + 1, out, fromNews);
  }
}

/// A small generator of numbers that is the same on every platform.
class _Rng {
  _Rng(int seed) : _s = seed & 0xFFFFFFFF;
  int _s;

  /// Mulberry32: 0 to 1.
  double next() {
    _s = (_s + 0x6D2B79F5) & 0xFFFFFFFF;
    int t = _s;
    t = _imul(t ^ (t >>> 15), t | 1);
    t ^= (t + _imul(t ^ (t >>> 7), t | 61)) & 0xFFFFFFFF;
    t &= 0xFFFFFFFF;
    return ((t ^ (t >>> 14)) & 0xFFFFFFFF) / 4294967296.0;
  }

  int below(int n) => (next() * n).floor().clamp(0, n - 1);

  static int _imul(int a, int b) {
    final int aHi = (a >> 16) & 0xFFFF, aLo = a & 0xFFFF;
    final int bHi = (b >> 16) & 0xFFFF, bLo = b & 0xFFFF;
    return (aLo * bLo + (((aHi * bLo + aLo * bHi) << 16) & 0xFFFFFFFF)) &
        0xFFFFFFFF;
  }
}

void _shuffle<T>(List<T> list, _Rng rng) {
  for (int i = list.length - 1; i > 0; i--) {
    final int j = rng.below(i + 1);
    final T t = list[i];
    list[i] = list[j];
    list[j] = t;
  }
}

/// The day's seed: the same number for the same day, on every phone.
int crosswordSeed(DateTime day) {
  final String key =
      '${day.year}-${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';
  int h = 0x811C9DC5;
  for (final int unit in key.codeUnits) {
    h ^= unit;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

/// The day's grid: from [stories], the day's news, or the evergreen words
/// when they give too few.
class DailyCrossword {
  const DailyCrossword(this.grid, this.stories);

  final Crossword grid;

  /// The stories its words came from, in the grid's order.
  final List<Pill> stories;

  static DailyCrossword of(DateTime day, List<Pill> stories) {
    final int seed = crosswordSeed(day);
    final List<CrosswordWord> words = harvest(stories);
    final Crossword? news = Crossword.layout(words, seed: seed);
    if (news != null) {
      final Map<String, Pill> byId = {for (final p in stories) p.id: p};
      return DailyCrossword(news, [
        for (final String id in news.stories)
          if (byId[id] case final Pill p) p,
      ]);
    }
    return DailyCrossword(
      Crossword.layout(evergreenWords, seed: seed, fromNews: false)!,
      const [],
    );
  }

  /// The words [stories] give, each answer once, the best first.
  static List<CrosswordWord> harvest(List<Pill> stories) {
    final Map<String, CrosswordWord> out = {};
    for (final Pill p in stories) {
      for (final CrosswordWord w in wordsOf(p)) {
        final CrosswordWord? had = out[w.answer];
        if (had == null || w.tier < had.tier) out[w.answer] = w;
      }
    }
    return [...out.values]..sort((a, b) => a.tier - b.tier);
  }

  /// The words of one story, with clues from its own sentences.
  static List<CrosswordWord> wordsOf(Pill p) {
    final scene = p.scene;
    if (scene is! NewsScene) return const [];
    final List<String> sentences = [
      scene.headline,
      ..._sentences(scene.summary),
      ...scene.points,
    ].where((s) => s.trim().isNotEmpty).toList();
    if (sentences.isEmpty) return const [];
    final List<CrosswordWord> out = [];
    final Set<String> taken = {};

    void consider(String word, int tier) {
      final String answer = word.toUpperCase();
      if (!_fit(answer) || _stop.contains(answer) || !taken.add(answer)) {
        return;
      }
      final String? clue = _clueFor(word, sentences);
      if (clue == null) return;
      out.add(CrosswordWord(answer, clue, story: p.id, tier: tier));
    }

    for (final String k in p.keywords) {
      for (final String w in k.split(RegExp(r'[\s\-]+'))) {
        consider(w, 0);
      }
    }
    for (final String s in sentences.take(2)) {
      final List<String> tokens = _words(s);
      for (int i = 1; i < tokens.length; i++) {
        final String t = tokens[i];
        if (t.isNotEmpty &&
            t[0] == t[0].toUpperCase() &&
            t[0] != t[0].toLowerCase()) {
          consider(t, 1);
        }
      }
    }
    for (final String t in _words(scene.headline)) {
      if (t.length >= 5) consider(t, 2);
    }
    return out;
  }

  static List<String> _words(String s) => [
    for (final Match m in RegExp(r"[A-Za-z]+(?:['’][A-Za-z]+)?").allMatches(s))
      m.group(0)!,
  ];

  static List<String> _sentences(String text) => [
    for (final String s in text.split(RegExp(r'(?<=[.!?])\s+')))
      if (s.trim().isNotEmpty) s.trim(),
  ];

  /// The first of [sentences] that says [word] as a word of its own, with
  /// it blanked, cut to the clause it is in where the sentence runs long.
  static String? _clueFor(String word, List<String> sentences) {
    final RegExp whole = RegExp(
      '(?<![A-Za-z])${RegExp.escape(word)}(?![A-Za-z])',
      caseSensitive: false,
    );
    for (final String s in sentences) {
      if (!whole.hasMatch(s)) continue;
      String clue = s.replaceAll(whole, '___').trim();
      if (clue.length > 110) {
        final String? part = clue
            .split(RegExp(r'[,;:]\s+|\s+[—–-]\s+'))
            .where((c) => c.contains('___') && c.length >= 24)
            .firstOrNull;
        if (part == null) continue;
        clue = part.trim();
      }
      clue = clue.replaceFirst(RegExp(r'[.]$'), '');
      // A clue that is only the blank is no clue.
      if (clue.replaceAll('___', '').trim().length < 12) continue;
      return clue;
    }
    return null;
  }

  /// Words too common to be an answer.
  static const Set<String> _stop = {
    'THIS',
    'THAT',
    'THESE',
    'THOSE',
    'WITH',
    'FROM',
    'INTO',
    'ONTO',
    'OVER',
    'UNDER',
    'AFTER',
    'BEFORE',
    'ABOUT',
    'AGAINST',
    'AMONG',
    'WHAT',
    'WHEN',
    'WHERE',
    'WHICH',
    'WHILE',
    'WHOSE',
    'THEIR',
    'THEY',
    'THEM',
    'THERE',
    'THEN',
    'THAN',
    'HAVE',
    'HAS',
    'HAVING',
    'BEEN',
    'BEING',
    'WERE',
    'WILL',
    'WOULD',
    'COULD',
    'SHOULD',
    'MIGHT',
    'MUST',
    'SAYS',
    'SAID',
    'SAYING',
    'MORE',
    'MOST',
    'LESS',
    'SOME',
    'MANY',
    'MUCH',
    'EVERY',
    'EACH',
    'ALSO',
    'JUST',
    'ONLY',
    'EVEN',
    'STILL',
    'YEAR',
    'YEARS',
    'TIME',
    'TIMES',
    'FIRST',
    'LAST',
    'NEXT',
    'THREE',
    'FOUR',
    'FIVE',
    'SEVEN',
    'EIGHT',
    'NINE',
    'MILLION',
    'BILLION',
    'DOZEN',
    'WHY',
    'HOW',
    'NEW',
    'NEWS',
    'TODAY',
    'MAKES',
    'MAKE',
    'MADE',
    'TAKES',
    'TAKE',
    'GIVES',
    'GIVE',
    'COMES',
    'COME',
    'GOES',
    'AMID',
    'AMIDST',
    'DESPITE',
    'THROUGH',
    'WITHOUT',
    'WITHIN',
    'UNTIL',
    'SINCE',
    'OTHER',
    'ANOTHER',
    'PEOPLE',
    'WEEK',
    'WEEKS',
    'MONTH',
    'MONTHS',
    'DAYS',
    'ACROSS',
    'AROUND',
    'BETWEEN',
    'NEARLY',
    'ALMOST',
    'COULDN',
    'DOESN',
    'ISN',
    'WASN',
    'AREN',
    'YOUR',
    'OURS',
  };
}

/// The words that stay true, for a morning whose news gives too few: each
/// a plain fact, as a clue the app could stand behind any day.
const List<CrosswordWord> evergreenWords = [
  CrosswordWord('OXYGEN', 'The gas that makes up about a fifth of the air'),
  CrosswordWord('ORBIT', 'The path the Moon keeps round the Earth'),
  CrosswordWord('ATLAS', 'A book of maps'),
  CrosswordWord('DELTA', "A river's fan of channels where it meets the sea"),
  CrosswordWord('NILE', 'The river that runs north through Egypt'),
  CrosswordWord('PRISM', 'Glass that splits white light into colours'),
  CrosswordWord('ATOM', 'The smallest part of an element'),
  CrosswordWord('ECLIPSE', 'The Moon passing in front of the Sun'),
  CrosswordWord('TIDE', "The sea's rise and fall, pulled by the Moon"),
  CrosswordWord('LENS', 'The curved glass in a camera or an eye'),
  CrosswordWord('MAGMA', 'Molten rock while it is still underground'),
  CrosswordWord('OPERA', 'A drama told in song'),
  CrosswordWord('SONNET', 'A poem of fourteen lines'),
  CrosswordWord('CENSUS', 'The official count of a population'),
  CrosswordWord('TARIFF', 'A tax on goods coming into a country'),
  CrosswordWord('ESTUARY', 'Where a river widens into the sea'),
  CrosswordWord('GLACIER', 'A slow river of ice'),
  CrosswordWord('METEOR', 'A shooting star'),
  CrosswordWord('ENZYME', 'A protein that speeds up a reaction in the body'),
  CrosswordWord('NEURON', 'A nerve cell'),
  CrosswordWord('ALLOY', 'A metal made by mixing metals, like bronze'),
  CrosswordWord('SENATE', 'The upper house of many parliaments'),
  CrosswordWord('VETO', 'The power to block a decision alone'),
  CrosswordWord('QUORUM', 'The fewest members a vote needs to count'),
  CrosswordWord(
    'EQUATOR',
    'The line round the Earth halfway between the poles',
  ),
  CrosswordWord('CANAL', 'A waterway dug by hand or machine'),
  CrosswordWord('MOSAIC', 'A picture made of small tiles'),
  CrosswordWord('FRESCO', 'A painting made on wet plaster'),
  CrosswordWord('RADAR', 'Finding things by bouncing radio waves off them'),
  CrosswordWord('SATIRE', 'Humour that mocks the powerful'),
  CrosswordWord('AORTA', "The body's largest artery"),
  CrosswordWord('ISOTOPE', 'An atom with a different number of neutrons'),
  CrosswordWord('REACTOR', 'Where a nuclear chain reaction is controlled'),
  CrosswordWord('OASIS', 'Water and green in the middle of a desert'),
  CrosswordWord('TREATY', 'A written agreement between countries'),
  CrosswordWord('LATITUDE', 'How far north or south of the equator'),
  CrosswordWord('ALGEBRA', 'Mathematics with letters for numbers'),
  CrosswordWord('GENOME', 'All of the DNA of a living thing'),
  CrosswordWord('ODYSSEY', "Homer's poem of a long voyage home"),
  CrosswordWord('ARCHIVE', 'Where old records are kept'),
  CrosswordWord('TUNDRA', 'Treeless land where the subsoil stays frozen'),
];
