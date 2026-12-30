/// What makes a book sharpen the reader instead of only informing them: after
/// each chapter of its summary a question that asks how the idea would be
/// used (with the reason each answer is right or wrong), one thing to try
/// this week, two questions that come back three days and two weeks after
/// the book is finished, and the line the reader takes away.
///
/// The content is written per book in lib/data/book_sharpen_content.dart,
/// keyed by the book's id and the summary's parts in order; the reader's
/// side of it is kept by [SharpenShelf] (lib/data/sharpen_shelf.dart).
library;

/// One answer to a question, and why it is right or not.
class SharpenOption {
  const SharpenOption(this.text, this.why, {this.right = false});

  final String text;

  /// Said once it is picked: the reasoning, never just "right" or "wrong".
  final String why;
  final bool right;
}

/// A question that asks how an idea would be used.
class SharpenQuestion {
  const SharpenQuestion(this.prompt, this.options);

  final String prompt;
  final List<SharpenOption> options;

  /// The index of the right answer.
  int get right => options.indexWhere((o) => o.right);
}

/// One thing to do this week, in a few steps.
class BookExercise {
  const BookExercise(this.title, this.steps);

  final String title;
  final List<String> steps;
}

/// A book's layer that sharpens: one check per part of its summary.
class BookSharpen {
  const BookSharpen({
    required this.book,
    required this.checks,
    required this.exercise,
    required this.reviews,
    required this.takeaways,
  });

  /// The book's id, as its cards and summary name it.
  final String book;

  /// After part i of the summary, [checks][i].
  final List<SharpenQuestion> checks;
  final BookExercise exercise;

  /// What comes back: the first three days after the book is finished, the
  /// second two weeks after.
  final List<SharpenQuestion> reviews;

  /// Lines a reader might take away, offered to pick or to write over.
  final List<String> takeaways;

  /// The check after part [part], if there is one.
  SharpenQuestion? checkAfter(int part) =>
      part >= 0 && part < checks.length ? checks[part] : null;

  /// [book]'s layer as the server writes it (`sharpen` of a book of the
  /// remote document, held to its shape by tool/remote/parts/books.py):
  ///
  ///     {"checks": [{"prompt": "…", "options": [
  ///         {"text": "…", "why": "…", "right": true}, …]}, …],
  ///      "exercise": {"title": "…", "steps": ["…", …]},
  ///      "reviews": [ … ], "takeaways": ["…", …]}
  ///
  /// What it says stands over [built], and a part it leaves out stays the
  /// build's. A part this build cannot take whole (a question with no right
  /// answer, a list that is none) is passed over, never half read. With
  /// nothing it can take, [built].
  static BookSharpen? read(String book, Object? raw, {BookSharpen? built}) {
    if (raw is! Map) return built;
    final List<SharpenQuestion>? checks = _all(raw['checks'], _question);
    final List<SharpenQuestion>? reviews = _all(raw['reviews'], _question);
    final List<String>? takeaways = _all(raw['takeaways'], _words);
    final Object? ex = raw['exercise'];
    final String? title = ex is Map ? _words(ex['title']) : null;
    final List<String>? steps = ex is Map ? _all(ex['steps'], _words) : null;
    final BookExercise? exercise = title == null || steps == null
        ? null
        : BookExercise(title, steps);
    if (checks == null &&
        reviews == null &&
        takeaways == null &&
        exercise == null) {
      return built;
    }
    return BookSharpen(
      book: book,
      checks: checks ?? built?.checks ?? const [],
      exercise: exercise ?? built?.exercise ?? const BookExercise('', []),
      reviews: reviews ?? built?.reviews ?? const [],
      takeaways: takeaways ?? built?.takeaways ?? const [],
    );
  }

  /// Every item of [raw] as [one] reads it, or null when it is no list, an
  /// empty one, or holds one thing [one] cannot read.
  static List<T>? _all<T extends Object>(Object? raw, T? Function(Object?) one) {
    if (raw is! List || raw.isEmpty) return null;
    final List<T> out = [for (final Object? item in raw) ?one(item)];
    return out.length == raw.length ? out : null;
  }

  static String? _words(Object? raw) =>
      raw is String && raw.trim().isNotEmpty ? raw.trim() : null;

  static SharpenQuestion? _question(Object? raw) {
    if (raw is! Map) return null;
    final String? prompt = _words(raw['prompt']);
    final List<SharpenOption>? options = _all(raw['options'], _option);
    if (prompt == null || options == null || options.length < 2) return null;
    if (options.where((o) => o.right).length != 1) return null;
    return SharpenQuestion(prompt, options);
  }

  static SharpenOption? _option(Object? raw) {
    if (raw is! Map) return null;
    final String? text = _words(raw['text']);
    final String? why = _words(raw['why']);
    if (text == null || why == null) return null;
    return SharpenOption(text, why, right: raw['right'] == true);
  }
}

/// When each review comes back, after the book is finished.
const List<Duration> kReviewAfter = [Duration(days: 3), Duration(days: 14)];
