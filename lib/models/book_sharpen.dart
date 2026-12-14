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
}

/// When each review comes back, after the book is finished.
const List<Duration> kReviewAfter = [Duration(days: 3), Duration(days: 14)];
