/// The layer that sharpens, drawn (lib/models/book_sharpen.dart): the check
/// at the foot of each part in the reader, the week's exercise and the line
/// taken away on the reader's last page, the review that comes back in
/// Explore's books, and the lines kept, in the profile. Filled surfaces and
/// type, no outlines: the reader's own editorial look.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../analytics.dart';
import '../data/book_sharpen_content.dart';
import '../data/sharpen_shelf.dart';
import '../l10n/l10n.dart';
import '../models/book_sharpen.dart';
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../theme.dart';

/// Whether a book asks: a question after each part of its summary, and the
/// two that come back days after it is finished (`books.check`).
const RemoteFlag kBookCheck = RemoteFlag('books.check', fallback: true);

/// Whether a book read to its end offers one thing to do this week
/// (`books.exercise`), and whether it offers a line to take away
/// (`books.takeaway`). What the reader took on or kept stays theirs.
const RemoteFlag kBookExercise = RemoteFlag('books.exercise', fallback: true);
const RemoteFlag kBookTakeaway = RemoteFlag('books.takeaway', fallback: true);

/// The questions of finished books due back today, none while books do not
/// ask ([kBookCheck]).
List<DueReview> bookReviewsDue(AppState app) => kBookCheck.on(app.remoteHere)
    ? app.sharpen.due(app.today)
    : const <DueReview>[];

const Color _kRight = Color(0xFF2F7D5B);

Widget _eyebrow(BuildContext context, String text) => Text(
  text.toUpperCase(),
  style: AppText.label(
    size: 12,
    weight: FontWeight.w800,
    spacing: 1.4,
    height: 1.1,
    color: context.p.ink.withValues(alpha: 0.5),
  ),
);

BoxDecoration _panel(Palette p) => BoxDecoration(
  color: p.surfaceRaised,
  borderRadius: BorderRadius.circular(22),
);

/// A question answered once: its options, then the reason for the one
/// picked, and the right one's when the pick was wrong. [picked] is a pick
/// already kept; [onPick] keeps a new one.
class SharpenQuestionView extends StatelessWidget {
  const SharpenQuestionView({
    super.key,
    required this.eyebrow,
    required this.question,
    required this.picked,
    required this.onPick,
  });

  final String eyebrow;
  final SharpenQuestion question;
  final int? picked;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    // A pick of a question the server has since written with fewer answers is
    // no pick of this one.
    final int? at = (picked ?? 0) < question.options.length ? picked : null;
    final SharpenOption? chosen = at == null ? null : question.options[at];
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: _panel(p),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _eyebrow(context, eyebrow),
          const SizedBox(height: 8),
          Text(
            question.prompt,
            style: AppText.display(
              size: 19,
              weight: FontWeight.w600,
              height: 1.25,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < question.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _OptionTile(
                key: ValueKey('sharpen-option-$i'),
                text: question.options[i].text,
                state: at == null
                    ? _Tile.open
                    : question.options[i].right
                    ? _Tile.right
                    : i == at
                    ? _Tile.wrong
                    : _Tile.faded,
                onTap: at == null ? () => onPick(i) : null,
              ),
            ),
          if (chosen != null) ...[
            const SizedBox(height: 6),
            Text(
              chosen.right ? l.sharpenCheckRight : l.sharpenCheckNotQuite,
              key: const ValueKey('sharpen-verdict'),
              style: AppText.body(
                size: 15,
                weight: FontWeight.w700,
                color: chosen.right ? _kRight : p.alert,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              chosen.why,
              style: AppText.body(size: 15, height: 1.45, color: p.ink),
            ),
            if (!chosen.right && question.right >= 0) ...[
              const SizedBox(height: 8),
              Text(
                _alone(question.options[question.right].why),
                style: AppText.body(
                  size: 15,
                  height: 1.45,
                  color: p.ink.withValues(alpha: 0.75),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// The right answer's reason, said after a wrong pick: without its "Yes".
String _alone(String why) {
  final String t = why.replaceFirst(RegExp(r'^Yes[.:]\s*'), '');
  return t.isEmpty ? why : t[0].toUpperCase() + t.substring(1);
}

enum _Tile { open, right, wrong, faded }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    super.key,
    required this.text,
    required this.state,
    this.onTap,
  });

  final String text;
  final _Tile state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final (Color bg, Color fg) = switch (state) {
      _Tile.open => (p.surface, p.ink),
      _Tile.right => (_kRight, Colors.white),
      _Tile.wrong => (p.alert, Colors.white),
      _Tile.faded => (p.surface, p.ink.withValues(alpha: 0.45)),
    };
    return Semantics(
      button: onTap != null,
      selected: state == _Tile.right || state == _Tile.wrong,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
            child: Text(
              text,
              style: AppText.body(
                size: 15.5,
                weight: FontWeight.w500,
                height: 1.35,
                color: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The check at the foot of part [part] of [book]'s summary, if it has one.
class ChapterCheck extends StatelessWidget {
  const ChapterCheck({
    super.key,
    required this.app,
    required this.book,
    required this.part,
  });

  final AppState app;
  final String book;
  final int part;

  @override
  Widget build(BuildContext context) {
    final SharpenQuestion? q = sharpenOf(book)?.checkAfter(part);
    if (q == null || !kBookCheck.on(app.remoteHere)) {
      return const SizedBox.shrink();
    }
    return ListenableBuilder(
      listenable: app.sharpen,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: SharpenQuestionView(
          key: ValueKey('sharpen-check-$part'),
          eyebrow: context.l10n.sharpenCheckEyebrow,
          question: q,
          picked: app.sharpen.of(book).answers[part],
          onPick: (i) {
            unawaited(
              app.sharpen.answer(book, part, i, of: q.options.length),
            );
            Analytics.capture('book check answered', {
              'book': book,
              'part': part + 1,
              'right': q.options[i].right,
            });
          },
        ),
      ),
    );
  }
}

/// The week's exercise: taken on, then done.
class ExerciseCard extends StatelessWidget {
  const ExerciseCard({super.key, required this.app, required this.book});

  final AppState app;
  final String book;

  @override
  Widget build(BuildContext context) {
    final BookExercise? ex = sharpenOf(book)?.exercise;
    if (ex == null ||
        ex.steps.isEmpty ||
        !kBookExercise.on(app.remoteHere)) {
      return const SizedBox.shrink();
    }
    final Palette p = context.p;
    final l = context.l10n;
    return ListenableBuilder(
      listenable: app.sharpen,
      builder: (context, _) {
        final SharpenRecord r = app.sharpen.of(book);
        final bool taken = r.exerciseAt != null;
        return Container(
          key: const ValueKey('sharpen-exercise'),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          decoration: BoxDecoration(
            color: p.inverse,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.sharpenExerciseEyebrow.toUpperCase(),
                style: AppText.label(
                  size: 12,
                  weight: FontWeight.w800,
                  spacing: 1.4,
                  color: p.onInverse.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                ex.title,
                style: AppText.display(
                  size: 23,
                  weight: FontWeight.w600,
                  height: 1.15,
                  color: p.onInverse,
                ),
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < ex.steps.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 22,
                        child: Text(
                          '${i + 1}',
                          style: AppText.display(
                            size: 15,
                            weight: FontWeight.w600,
                            color: p.onInverse.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          ex.steps[i],
                          style: AppText.body(
                            size: 15,
                            height: 1.42,
                            color: p.onInverse,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              if (r.exerciseDone)
                Text(
                  l.sharpenExerciseDoneSaid,
                  style: AppText.body(
                    size: 15,
                    weight: FontWeight.w700,
                    color: p.onInverse,
                  ),
                )
              else
                Row(
                  children: [
                    if (taken)
                      Expanded(
                        child: Text(
                          l.sharpenExerciseTaken,
                          style: AppText.body(
                            size: 14,
                            color: p.onInverse.withValues(alpha: 0.75),
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    FilledButton(
                      key: const ValueKey('sharpen-exercise-act'),
                      style: FilledButton.styleFrom(
                        backgroundColor: p.surface,
                        foregroundColor: p.ink,
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () {
                        if (taken) {
                          unawaited(app.sharpen.exerciseDone(book));
                        } else {
                          unawaited(app.sharpen.takeExercise(book, app.today));
                        }
                        Analytics.capture(
                          taken ? 'book exercise done' : 'book exercise taken',
                          {'book': book},
                        );
                      },
                      child: Text(
                        taken ? l.sharpenExerciseDone : l.sharpenExerciseTake,
                        style: AppText.body(size: 15, weight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

/// "What you take away": a line picked or written, kept for the profile.
class TakeawayCard extends StatefulWidget {
  const TakeawayCard({super.key, required this.app, required this.book});

  final AppState app;
  final String book;

  @override
  State<TakeawayCard> createState() => _TakeawayCardState();
}

class _TakeawayCardState extends State<TakeawayCard> {
  late final TextEditingController _text = TextEditingController(
    text: widget.app.sharpen.of(widget.book).takeaway ?? '',
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _keep() {
    FocusScope.of(context).unfocus();
    unawaited(
      widget.app.sharpen.keepTakeaway(
        widget.book,
        _text.text,
        widget.app.today,
      ),
    );
    Analytics.capture('book takeaway kept', {'book': widget.book});
  }

  @override
  Widget build(BuildContext context) {
    final BookSharpen? s = sharpenOf(widget.book);
    if (s == null ||
        s.takeaways.isEmpty ||
        !kBookTakeaway.on(widget.app.remoteHere)) {
      return const SizedBox.shrink();
    }
    final Palette p = context.p;
    final l = context.l10n;
    return ListenableBuilder(
      listenable: Listenable.merge([widget.app.sharpen, _text]),
      builder: (context, _) {
        final String? kept = widget.app.sharpen.of(widget.book).takeaway;
        final bool same = kept != null && kept == _text.text.trim();
        return Container(
          key: const ValueKey('sharpen-takeaway'),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          decoration: _panel(p),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.sharpenTakeawayTitle,
                style: AppText.display(
                  size: 21,
                  weight: FontWeight.w600,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l.sharpenTakeawayLine,
                style: AppText.body(size: 14, height: 1.4, color: p.inkMuted),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (int i = 0; i < s.takeaways.length; i++)
                    Material(
                      color: _text.text.trim() == s.takeaways[i]
                          ? p.inverse
                          : p.surface,
                      shape: const StadiumBorder(),
                      child: InkWell(
                        key: ValueKey('sharpen-takeaway-$i'),
                        customBorder: const StadiumBorder(),
                        onTap: () => _text.text = s.takeaways[i],
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
                          child: Text(
                            s.takeaways[i],
                            style: AppText.body(
                              size: 14,
                              weight: FontWeight.w600,
                              color: _text.text.trim() == s.takeaways[i]
                                  ? p.onInverse
                                  : p.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('sharpen-takeaway-field'),
                controller: _text,
                maxLength: 140,
                minLines: 1,
                maxLines: 3,
                style: AppText.display(
                  size: 18,
                  weight: FontWeight.w500,
                  height: 1.3,
                  color: p.ink,
                ),
                decoration: InputDecoration(
                  hintText: l.sharpenTakeawayHint,
                  counterText: '',
                  filled: true,
                  fillColor: p.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: same
                    ? Text(
                        l.sharpenTakeawayKept,
                        key: const ValueKey('sharpen-takeaway-kept'),
                        style: AppText.body(
                          size: 14,
                          weight: FontWeight.w700,
                          color: _kRight,
                        ),
                      )
                    : FilledButton(
                        key: const ValueKey('sharpen-takeaway-keep'),
                        style: FilledButton.styleFrom(
                          backgroundColor: p.inverse,
                          foregroundColor: p.onInverse,
                          shape: const StadiumBorder(),
                        ),
                        onPressed: _text.text.trim().isEmpty ? null : _keep,
                        child: Text(
                          l.sharpenTakeawayKeep,
                          style: AppText.body(
                            size: 15,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The review that has come back, the oldest first: answered here, then
/// gone. Nothing when none is due.
class BookReviewCard extends StatefulWidget {
  const BookReviewCard({super.key, required this.app, required this.titleOf});

  final AppState app;

  /// A book's title, by its id.
  final String Function(String book) titleOf;

  @override
  State<BookReviewCard> createState() => _BookReviewCardState();
}

class _BookReviewCardState extends State<BookReviewCard> {
  /// The review answered on this card, kept in view with its reason until
  /// the card is next built from scratch.
  DueReview? _answered;
  int? _picked;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.app.sharpen,
      builder: (context, _) {
        final List<DueReview> due = bookReviewsDue(widget.app);
        final DueReview? r = _answered ?? due.firstOrNull;
        if (r == null) return const SizedBox.shrink();
        return SharpenQuestionView(
          key: const ValueKey('sharpen-review'),
          eyebrow: context.l10n.sharpenReviewEyebrow(widget.titleOf(r.book)),
          question: r.question,
          picked: _answered == null ? null : _picked,
          onPick: (i) {
            setState(() {
              _answered = r;
              _picked = i;
            });
            unawaited(widget.app.sharpen.review(r.book, r.index));
            Analytics.capture('book review answered', {
              'book': r.book,
              'review': r.index + 1,
              'right': r.question.options[i].right,
            });
          },
        );
      },
    );
  }
}

/// The lines kept from books, for the profile; nothing until one is kept.
class TakeawaysBox extends StatelessWidget {
  const TakeawaysBox({super.key, required this.app, required this.titleOf});

  final AppState app;
  final String Function(String book) titleOf;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app.sharpen,
      builder: (context, _) {
        final List<Takeaway> all = app.sharpen.takeaways;
        if (all.isEmpty) return const SizedBox.shrink();
        final Palette p = context.p;
        return Padding(
          padding: const EdgeInsets.only(top: 22),
          child: Container(
            key: const ValueKey('profile-takeaways'),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
            decoration: _panel(p),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _eyebrow(context, context.l10n.sharpenTakeawaysProfile),
                const SizedBox(height: 10),
                for (final Takeaway t in all)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '“${t.line}”',
                          style: AppText.display(
                            size: 18,
                            weight: FontWeight.w500,
                            height: 1.3,
                            color: p.ink,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          titleOf(t.book),
                          style: AppText.body(size: 13, color: p.inkMuted),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
