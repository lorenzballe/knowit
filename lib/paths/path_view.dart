/// A path as the reader sees it: what they will be able to do at its end,
/// how far they are, the one thing to do next, and its contents, chapter by
/// chapter, the one they are in open. The same on a subject's page in
/// Explore, on the subject's own page and on a skill's.
library;

import 'package:flutter/material.dart';

import '../courses/course_box.dart' show CourseMini;
import '../courses/course_page.dart' show CourseStep;
import '../courses/courses.dart';
import '../courses/course_progress.dart';
import '../courses/lesson_stops.dart' show CourseObject;
import '../data/books.dart';
import '../data/topics.dart';
import '../explore/blocks/core/books_block.dart' show BookCover, openBookPage;
import '../l10n/l10n.dart';
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/balanced_text.dart';
import '../widgets/premium.dart';
import 'path_steps.dart';
import 'paths.dart';

/// The size of what a path promises, over it (`path.titleSize`): a
/// chapter's of Explore, which it opens the page as.
const RemoteNumber kPathTitleSize = RemoteNumber(
  'path.titleSize',
  fallback: 30,
  min: 22,
  max: 42,
);

/// Whether a subject's page in Explore has its path as a page of contents:
/// what it promises, the next step, and its chapters a line each, none open
/// until it is asked for. Off, it is there as it is on the subject's own
/// page, with the chapter the reader is in open under it: a screen and a
/// half, with everything else the page holds after it (owner, 29 December
/// 2026: a study of Explore, one page at a time).
const RemoteFlag kPathContents = RemoteFlag('path.contents', fallback: true);

/// The size of a chapter's name in that page of contents
/// (`path.contentsSize`).
const RemoteNumber kPathContentsSize = RemoteNumber(
  'path.contentsSize',
  fallback: 19,
  min: 15,
  max: 25,
);

class PathView extends StatefulWidget {
  const PathView({
    super.key,
    required this.app,
    required this.path,
    this.promise = true,
    this.note = true,
    this.side = 20,
    this.chapter,
    this.contents = false,
  });

  final AppState app;
  final LearnPath path;

  /// Whether a reader on the free plan is told under it what is open and
  /// offered the rest: not where the page offers Astute+ itself.
  final bool note;

  /// The page's margin either side; none on a page that has its own.
  final double side;

  /// The id of the chapter it opens on, where the reader asked for that one
  /// (the search); null, the one they are in.
  final String? chapter;

  /// Whether what the reader can do at its end stands over it: not where the
  /// page has said it already.
  final bool promise;

  /// Whether its chapters are a line each, all closed, as in a page of
  /// contents: where the path is one of several things on the page.
  final bool contents;

  @override
  State<PathView> createState() => _PathViewState();
}

class _PathViewState extends State<PathView> {
  late PathReader _reader = PathReader(widget.app);

  /// The chapters the reader opened or closed; of the others, the one they
  /// asked for is open, or the one they are in.
  final Map<String, bool> _open = {};

  @override
  void didUpdateWidget(PathView old) {
    super.didUpdateWidget(old);
    if (old.app != widget.app) _reader = PathReader(widget.app);
    if (old.path.id != widget.path.id) _open.clear();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      widget.app,
      CourseProgress.instance,
      CourseCatalog.revision,
    ]),
    builder: (context, _) => _built(context),
  );

  Widget _built(BuildContext context) {
    final Palette p = context.p;
    final LearnPath path = widget.path;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reader.settle(path);
    });
    final PathStep? next = _reader.next(path);
    final PathChapter now = _reader.chapterNow(path);
    final bool contents = widget.contents;
    // As a page of contents only the chapter that was asked for is open: the
    // step to take now is already the button over them.
    final String? shown = path.everyChapter.any((c) => c.id == widget.chapter)
        ? widget.chapter!
        : contents
        ? null
        : now.id;
    final bool free = !widget.app.isPlus;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: widget.side),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.promise) ...[
            Semantics(
              header: true,
              child: BalancedText(
                pathPromise(context, path),
                key: const ValueKey('path-promise'),
                style: AppText.display(
                  size: kPathTitleSize.value.toDouble(),
                  weight: FontWeight.w600,
                  height: 1.1,
                  spacing: -0.8,
                  color: p.ink,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
          _Where(path: path, reader: _reader, now: now),
          if (next != null) ...[
            const SizedBox(height: 18),
            _NextStep(
              path: path,
              reader: _reader,
              step: next,
              onTap: () => openStep(context, widget.app, path, next),
            ),
          ],
          const SizedBox(height: 10),
          for (final PathChapter c in path.everyChapter)
            _Chapter(
              key: ValueKey('path-chapter-${c.id}'),
              app: widget.app,
              path: path,
              reader: _reader,
              chapter: c,
              next: next,
              slim: contents,
              open: _open[c.id] ?? c.id == shown,
              onToggle: () =>
                  setState(() => _open[c.id] = !(_open[c.id] ?? c.id == shown)),
            ),
          if (free && widget.note) _FreeNote(app: widget.app, slim: contents),
        ],
      ),
    );
  }
}

/// The colour of what is drawn thin on the page: the path's own, or the ink
/// where that would be lost on the paper, as yellow is.
Color pathLine(BuildContext context, LearnPath path) {
  final Color c = lookOf(context, path).colour;
  return legibleOn(c, context.p.surface, min: 1.9) == c ? c : context.p.ink;
}

/// How far the reader is: a bar a chapter, and which they are in. Its name
/// is under it, over its steps.
class _Where extends StatelessWidget {
  const _Where({required this.path, required this.reader, required this.now});

  final LearnPath path;
  final PathReader reader;
  final PathChapter now;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final int at = path.chapters.indexOf(now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PathBars(
          shares: [for (final c in path.chapters) reader.shareOf(c)],
          colour: pathLine(context, path),
          track: p.ink.withValues(alpha: p.isDark ? 0.16 : 0.12),
        ),
        const SizedBox(height: 11),
        Text(
          at < 0 || reader.isFinished(path)
              ? l.pathWalked
              : l.pathChapterOf(at + 1, path.chapters.length),
          key: const ValueKey('path-where'),
          style: AppText.body(size: 14.5, height: 1.35, color: p.inkMuted),
        ),
      ],
    );
  }
}

/// The one thing to do now, in the path's own colour.
class _NextStep extends StatelessWidget {
  const _NextStep({
    required this.path,
    required this.reader,
    required this.step,
    required this.onTap,
  });

  final LearnPath path;
  final PathReader reader;
  final PathStep step;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final PathLook look = lookOf(context, path);
    final String verb = reader.read(step) > 0 && step is! CheckStep
        ? l.pathContinue
        : reader.isBegun(path)
        ? l.nextStep
        : l.goalStart;
    return Semantics(
      button: true,
      child: GestureDetector(
        key: const ValueKey('path-go'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 84),
          padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 16, 15),
          decoration: BoxDecoration(
            color: look.colour,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$verb · ${stepLine(context, reader, path, step)}',
                      style: AppText.body(
                        size: 13.5,
                        weight: FontWeight.w600,
                        height: 1.3,
                        color: quieter(look.ink),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stepTitle(context, step),
                      style: AppText.display(
                        size: 24,
                        weight: FontWeight.w600,
                        height: 1.1,
                        spacing: -0.5,
                        color: look.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.arrow_forward_rounded, size: 26, color: look.ink),
            ],
          ),
        ),
      ),
    );
  }
}

/// A chapter: its title, how long it is or how it went, and, open, its
/// steps one under the other on their line, then the books to go on with.
class _Chapter extends StatelessWidget {
  const _Chapter({
    super.key,
    required this.app,
    required this.path,
    required this.reader,
    required this.chapter,
    required this.next,
    required this.open,
    required this.onToggle,
    this.slim = false,
  });

  final AppState app;
  final LearnPath path;
  final PathReader reader;
  final PathChapter chapter;
  final PathStep? next;
  final bool open;
  final VoidCallback onToggle;

  /// A line of a page of contents: its name, and at the end of the line how
  /// long it takes or how far it has gone.
  final bool slim;

  String _line(BuildContext context) {
    final l = context.l10n;
    final int done = reader.doneIn(chapter), of = chapter.steps.length;
    if (chapter.isDeeper) {
      // Books alone, where the path's own chapters took every step.
      if (of == 0) return l.libraryBooks(chapter.books.length);
      return done > 0 ? l.doneOf(done, of) : l.pathMoreSteps(of);
    }
    if (done == of) {
      final PathStep last = chapter.steps.last;
      final PathScore? s = last is CheckStep ? reader.score(last) : null;
      return [
        l.areaStepDone,
        if (s != null) l.gameShareScore(s.right, s.of),
      ].join(' · ');
    }
    if (done > 0) return l.doneOf(done, of);
    final String takes = l.minutesLabel(chapter.minutes);
    return slim ? takes : '${l.pathStepsCount(of)} · $takes';
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final bool whole = !chapter.isDeeper && reader.isWhole(chapter);
    final bool still = MediaQuery.disableAnimationsOf(context);
    final double size = slim ? kPathContentsSize.value.toDouble() : 25;
    final Widget name = Text(
      chapterTitle(context, chapter),
      style: AppText.display(
        size: size,
        weight: FontWeight.w600,
        height: 1.14,
        spacing: -0.024 * size,
        color: p.ink,
      ),
    );
    final Widget line = Row(
      mainAxisSize: slim ? MainAxisSize.min : MainAxisSize.max,
      children: [
        if (whole) ...[
          Icon(Icons.check_rounded, size: 17, color: pathLine(context, path)),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(
            _line(context),
            style: AppText.body(
              size: slim ? 14 : 14.5,
              height: 1.3,
              color: p.inkMuted,
            ),
          ),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: open,
          child: GestureDetector(
            key: ValueKey('path-open-${chapter.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: slim ? 13 : 18),
              child: Row(
                children: [
                  if (slim) ...[
                    Expanded(child: name),
                    const SizedBox(width: 14),
                    line,
                  ] else
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [name, const SizedBox(height: 4), line],
                      ),
                    ),
                  SizedBox(width: slim ? 6 : 12),
                  AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: Duration(milliseconds: still ? 0 : 220),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: slim ? 22 : 26,
                      color: p.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: Duration(milliseconds: still ? 0 : 260),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: open
              ? _steps(context)
              : const SizedBox(width: double.infinity),
        ),
        ColoredBox(color: p.line, child: const SizedBox(height: 1)),
      ],
    );
  }

  Widget _steps(BuildContext context) {
    final PathLook look = lookOf(context, path);
    final int count = chapter.steps.length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (int i, PathStep s) in chapter.steps.indexed)
            CourseStep(
              key: ValueKey('path-step-${s.id}'),
              title: stepTitle(context, s),
              line: stepLine(context, reader, path, s),
              number: i + 1,
              color: look.colour,
              ink: look.ink,
              now: s.id == next?.id,
              done: reader.isDone(s),
              locked: false,
              first: i == 0,
              last: i == count - 1,
              trailing: _end(context, s),
              onTap: () => openStep(context, app, path, s),
            ),
          for (final CardBook b in chapter.books)
            _BookRow(app: app, book: b, first: b == chapter.books.first),
        ],
      ),
    );
  }

  /// What a row ends on: the course's cover, or the padlock of a step that
  /// Astute+ opens whole.
  Widget? _end(BuildContext context, PathStep step) {
    if (step is LessonsStep) {
      final Course c = step.course;
      return CourseMini(
        color: c.color,
        seed: c.id,
        object: CourseObject(course: c),
        width: 38,
      );
    }
    return reader.isLocked(path, step)
        ? Icon(Icons.lock_rounded, size: 16, color: context.p.inkFaint)
        : null;
  }
}

/// A book that goes on with a chapter: its cover where the steps have their
/// mark.
class _BookRow extends StatelessWidget {
  const _BookRow({required this.app, required this.book, required this.first});

  final AppState app;
  final CardBook book;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('path-book-${book.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => openBookPage(context, app, book, from: 'path'),
        child: Padding(
          padding: EdgeInsets.only(top: first ? 14 : 8, bottom: 8),
          child: Row(
            children: [
              BookCover(book: book, width: 44),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(
                        size: 19,
                        weight: FontWeight.w600,
                        height: 1.18,
                        spacing: -0.3,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${book.book.author} · '
                      '${context.l10n.bookIdeas(book.cards.length)}',
                      style: AppText.body(
                        size: 14.5,
                        height: 1.3,
                        color: p.inkMuted,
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
}

/// What is free here, and the way to the rest.
class _FreeNote extends StatelessWidget {
  const _FreeNote({required this.app, this.slim = false});

  final AppState app;

  /// In one run of words, the way to the rest at the end of them.
  final bool slim;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    if (slim) {
      return Semantics(
        button: true,
        child: GestureDetector(
          key: const ValueKey('path-open-all'),
          behavior: HitTestBehavior.opaque,
          onTap: () => requirePlus(context, app, () {}, source: 'path'),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            alignment: AlignmentDirectional.centerStart,
            child: Text.rich(
              TextSpan(
                text: '${context.l10n.pathFreeNote} ',
                children: [
                  TextSpan(
                    // On a line of its own where it does not fit whole.
                    text: context.l10n.pathOpenAll.replaceAll(' ', '\u00A0'),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: p.link,
                    ),
                  ),
                ],
              ),
              style: AppText.body(size: 14, height: 1.4, color: p.inkMuted),
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.pathFreeNote,
            textAlign: TextAlign.center,
            style: AppText.body(size: 14.5, height: 1.4, color: p.inkMuted),
          ),
          Semantics(
            button: true,
            child: GestureDetector(
              key: const ValueKey('path-open-all'),
              behavior: HitTestBehavior.opaque,
              onTap: () => requirePlus(context, app, () {}, source: 'path'),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                child: Text(
                  context.l10n.pathOpenAll,
                  textAlign: TextAlign.center,
                  style: AppText.body(
                    size: 15,
                    weight: FontWeight.w700,
                    color: p.link,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
