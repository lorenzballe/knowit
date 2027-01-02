/// A chapter of a path, open: its steps one under the other on their line and
/// the books to go on with. It stands under its name where the path is told
/// in words (path_view.dart), and on a sheet of its own over the path's
/// picture (path_road.dart).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../analytics.dart';
import '../courses/course_box.dart' show CourseMini;
import '../courses/course_page.dart' show CourseStep;
import '../courses/course_progress.dart';
import '../courses/courses.dart';
import '../courses/lesson_stops.dart' show CourseObject;
import '../data/books.dart';
import '../data/topics.dart' show legibleOn;
import '../explore/blocks/core/books_block.dart' show BookCover, openBookPage;
import '../l10n/l10n.dart';
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/astute_sheet.dart';
import '../widgets/balanced_text.dart';
import '../widgets/chunky.dart';
import '../widgets/premium.dart';
import '../widgets/sheet_actions.dart';
import 'act_icon.dart';
import 'chapter_page.dart';
import 'path_order.dart';
import 'path_road.dart' show PathCrop;
import 'path_steps.dart';
import 'paths.dart';
import 'whole_page.dart' show lessonWhere, openWholePath;
import 'sign.dart';

/// Whether a step of a chapter has what it is drawn on its mark: cards, a
/// page to read, a match, an order (`path.signs`). Off, its number.
const RemoteFlag kPathSigns = RemoteFlag('path.signs', fallback: true);

/// How many steps a chapter may have and still set them with room around
/// (`path.roomy`): over it the rows stand closer, so that all of them are in
/// sight at once.
const RemoteNumber kPathRoomy = RemoteNumber(
  'path.roomy',
  fallback: 5,
  min: 0,
  max: 12,
);

/// How tall the picture at the head of a chapter's sheet stands at the most,
/// in points (`path.sheetHead`); a long chapter takes from it, so that its
/// steps are in view whole.
const RemoteNumber kPathSheetHead = RemoteNumber(
  'path.sheetHead',
  fallback: 216,
  min: 132,
  max: 340,
);

/// The colour of what is drawn thin on the page: the path's own, or the ink
/// where that would be lost on the paper, as yellow is.
Color pathLine(BuildContext context, LearnPath path) {
  final Color c = lookOf(context, path).colour;
  return legibleOn(c, context.p.surface, min: 1.9) == c ? c : context.p.ink;
}

/// How a chapter stands: how it went, how far it is, or what it takes.
String chapterLine(
  BuildContext context,
  PathReader reader,
  PathChapter chapter, {
  bool steps = true,
}) {
  final l = context.l10n;
  final int done = reader.doneIn(chapter), of = chapter.steps.length;
  if (chapter.isDeeper) {
    // Books alone, where the path's own chapters took every step.
    if (of == 0) return l.libraryBooks(chapter.books.length);
    return done > 0 ? l.doneOf(done, of) : l.pathMoreSteps(of);
  }
  if (reader.isWhole(chapter)) {
    final PathStep last = chapter.steps.last;
    final PathScore? s = last is CheckStep ? reader.score(last) : null;
    return [
      l.areaStepDone,
      if (s != null) l.gameShareScore(s.right, s.of),
    ].join(' · ');
  }
  if (done > 0) return l.doneOf(done, of);
  final String takes = l.minutesLabel(chapter.minutes);
  return steps ? '${l.pathStepsCount(of)} · $takes' : takes;
}

/// Whether a path is always gone into by its chapter (`path.byChapter`): the
/// button under the road and the arrow on Explore name the chapter the reader
/// is in, the one the road names, and open its page, where the steps are.
/// Off, they name the next step and go straight into it.
const RemoteFlag kPathByChapter = RemoteFlag('path.byChapter', fallback: true);

/// What the way on with [next] is called: its chapter, or the step itself.
String wayTitle(
  BuildContext context,
  PathReader reader,
  LearnPath path,
  PathStep next,
) => path.whole == null && kPathByChapter.on(reader.app.remoteHere)
    ? chapterTitle(context, reader.chapterOf(path, next))
    : stepTitle(context, next);

/// Where [chapter] is on [path]: "Chapter 1 of 4", "Topic 1 of 7".
String chapterPlace(BuildContext context, LearnPath path, PathChapter chapter) {
  final int at = path.chapters.indexOf(chapter) + 1, of = path.chapters.length;
  return chapter.topic == null
      ? context.l10n.pathChapterOf(at, of)
      : context.l10n.pathTopicOf(at, of);
}

/// Where the chapter of [next] is on the path and how far the reader is in
/// it: "Chapter 1 of 4 · 1 of 5 done".
String chapterWhere(
  BuildContext context,
  PathReader reader,
  LearnPath path,
  PathStep next,
) {
  final PathChapter chapter = reader.chapterOf(path, next);
  // The lesson is what is next: the topic says where it is.
  if (chapter.topic != null) {
    return [
      chapterTitle(context, chapter),
      lessonWhere(context, reader, next),
    ].join(' · ');
  }
  return [
    if (chapter.isDeeper)
      context.l10n.deeperTitle
    else
      chapterPlace(context, path, chapter),
    chapterLine(context, reader, chapter, steps: false),
  ].join(' · ');
}

/// On with [path]: the page of the chapter [next] is in, or [next] itself.
Future<void> goOnPath(
  BuildContext context,
  AppState app,
  LearnPath path,
  PathStep next, {
  bool note = true,
  String from = 'path',
}) => path.whole == null && kPathByChapter.on(app.remoteHere)
    ? openChapter(
        context,
        app,
        path,
        PathReader(app).chapterOf(path, next),
        note: note,
        from: from,
      )
    : openStep(context, app, path, next, from: from);

/// Opens [chapter] of [path], what is in it and the way into each of its
/// steps: on a page of its own (chapter_page.dart), or, for a path without a
/// sign, on a sheet over the one it is taken from. A step read to its end
/// comes back here.
Future<void> openChapter(
  BuildContext context,
  AppState app,
  LearnPath path,
  PathChapter chapter, {
  bool note = true,
  String from = 'path',
}) {
  // A topic is a piece of the whole road, and is seen on it.
  if (chapter.topic != null) {
    return openWholePath(context, app, path, chapter: chapter.id, from: from);
  }
  Analytics.capture('path chapter opened', {
    'from': from,
    'path': path.id,
    'chapter': chapter.id,
    'is_plus': app.isPlus,
  });
  if (hasSign(app, path)) {
    return openChapterPage(context, app, path, chapter, note: note);
  }
  return showAstuteSheet<void>(
    context,
    builder: dressed(
      'sheet chapter',
      (_) => AstuteSheet(
        glow: const [],
        bleed: true,
        whole: kSheetWhole.on(app.remoteHere),
        child: _ChapterSheet(
          app: app,
          path: path,
          chapter: chapter.id,
          note: note,
        ),
      ),
    ),
  );
}

class _ChapterSheet extends StatelessWidget {
  const _ChapterSheet({
    required this.app,
    required this.path,
    required this.chapter,
    required this.note,
  });

  final AppState app;
  final LearnPath path;
  final String chapter;
  final bool note;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      app,
      CourseProgress.instance,
      CourseCatalog.revision,
    ]),
    builder: (context, _) {
      final Palette p = context.p;
      final l = context.l10n;
      final PathReader reader = PathReader(app);
      final int at = math.max(
        0,
        path.everyChapter.toList().indexWhere((c) => c.id == chapter),
      );
      final PathChapter c = path.everyChapter.elementAt(at);
      return SheetPage(
        key: const ValueKey('path-chapter-sheet'),
        least: 132,
        most: kPathSheetHead.value.toDouble(),
        head: _Head(
          path: path,
          line: [
            if (!c.isDeeper) l.pathChapterOf(at + 1, path.chapters.length),
            chapterLine(context, reader, c),
          ].join(' · '),
          title: chapterTitle(context, c),
        ),
        body: Pad(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
          child: ChapterSteps(
            app: app,
            path: path,
            reader: reader,
            chapter: c,
            next: reader.next(path),
            rest: p.isDark ? const Color(0xFF2C2C33) : const Color(0xFFEBE7DE),
          ),
        ),
        foot: _Foot(
          app: app,
          path: path,
          reader: reader,
          chapter: c,
          note: note,
          whole: kSheetWhole.on(app.remoteHere),
        ),
      );
    },
  );
}

/// The one way on from a chapter's sheet: the step to take now, in the
/// chapter's colour; or, where what is left of it is Astute+'s, the way to
/// all of it, and what is free over it. Nothing where the chapter is done.
class _Foot extends StatelessWidget {
  const _Foot({
    required this.app,
    required this.path,
    required this.reader,
    required this.chapter,
    required this.note,
    required this.whole,
  });

  final AppState app;
  final LearnPath path;
  final PathReader reader;
  final PathChapter chapter;

  /// Whether the way to Astute+ is said here: not where the page under it
  /// says it already.
  final bool note;

  /// Whether the sheet stands on the screen's foot, with the home bar in it.
  final bool whole;

  /// The step to take from here: the path's next, where it is one of the
  /// chapter's, or the first left to do.
  PathStep? get _step {
    final PathStep? next = reader.next(path);
    for (final PathStep s in chapter.steps) {
      if (s.id == next?.id) return s;
    }
    for (final PathStep s in chapter.steps) {
      if (!reader.isDone(s)) return s;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final PathStep? step = _step;
    final bool shut =
        step != null &&
        (reader.isLocked(path, step) || reader.isWaiting(path, step));
    final PathLook look = lookOf(context, path, chapter);
    final double bar = MediaQuery.paddingOf(context).bottom;
    final Widget? button = step == null || shut && !note
        ? null
        : shut
        ? SheetPrimary(
            key: const ValueKey('path-open-all'),
            label: l.pathOpenAll,
            onTap: () => requirePlus(context, app, () {}, source: 'path'),
          )
        : ChunkyButton(
            key: const ValueKey('path-sheet-go'),
            label: reader.read(step) > 0 && step is! CheckStep
                ? l.pathContinue
                : l.goalStart,
            fill: look.colour,
            ink: look.ink,
            height: SheetPrimary.height,
            onPressed: () => openStep(context, app, path, step),
          );
    return Pad(
      padding: EdgeInsets.fromLTRB(
        22,
        button == null ? 0 : 10,
        22,
        whole ? math.max(bar + 6, 16) : 16,
      ),
      child: button == null
          ? const SizedBox(width: double.infinity)
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (shut) ...[
                  Text(
                    l.pathFreeNote,
                    textAlign: TextAlign.center,
                    style: AppText.body(
                      size: 14,
                      height: 1.4,
                      color: p.inkMuted,
                    ),
                  ),
                  const Gap(10),
                ],
                button,
              ],
            ),
    );
  }
}

/// The head of a chapter's sheet: the path's own picture where its sun goes
/// up, and the chapter's name on the land under it.
class _Head extends StatelessWidget {
  const _Head({required this.path, required this.line, required this.title});

  final LearnPath path;
  final String line;
  final String title;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: AlignmentDirectional.bottomStart,
    children: [
      Positioned.fill(child: PathCrop(path, top: 0.165)),
      Pad(
        // Clear of the sheet's handle, and of what is brightest up there.
        padding: const EdgeInsets.only(top: 20),
        child: DecoratedBox(
          // The dark comes up behind the words as high as they stand, and no
          // higher: on a low phone, or under a long name, too.
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, 0.4, 1],
              colors: [Color(0x00000000), Color(0x94000000), Color(0xCC000000)],
            ),
          ),
          child: Pad(
            padding: const EdgeInsets.fromLTRB(22, 38, 22, 16),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line,
                    style: AppText.body(
                      size: 14,
                      weight: FontWeight.w600,
                      height: 1.3,
                      color: const Color(0xE6FFFFFF),
                    ),
                  ),
                  const Gap(4),
                  Semantics(
                    header: true,
                    child: BalancedText(
                      title,
                      style: AppText.display(
                        size: 27,
                        weight: FontWeight.w600,
                        height: 1.1,
                        spacing: -0.6,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

/// A chapter's steps, in order, each a tap from being taken; then its books.
class ChapterSteps extends StatelessWidget {
  const ChapterSteps({
    super.key,
    required this.app,
    required this.path,
    required this.reader,
    required this.chapter,
    required this.next,
    this.rest,
  });

  final AppState app;
  final LearnPath path;
  final PathReader reader;
  final PathChapter chapter;
  final PathStep? next;

  /// What the marks of the steps to come are made of, where the page's own
  /// raised tone would not be seen.
  final Color? rest;

  @override
  Widget build(BuildContext context) {
    final PathLook look = lookOf(context, path, chapter);
    final int count = chapter.steps.length;
    return Pad(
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
              sign: kPathSigns.on(app.remoteHere)
                  ? (ink, size) =>
                        StepIcon(sign: stepSign(s), size: size, ink: ink)
                  : null,
              dense: count > kPathRoomy.value,
              color: look.colour,
              ink: look.ink,
              now: s.id == next?.id,
              done: reader.isDone(s),
              locked: reader.isWaiting(path, s),
              first: i == 0,
              last: i == count - 1,
              trailing: _end(context, s),
              rest: rest,
              onTap: () => reader.isWaiting(path, s)
                  ? openEarly(context, app, path, s)
                  : openStep(context, app, path, s),
            ),
          for (final CardBook b in chapter.books)
            _BookRow(app: app, book: b, first: b == chapter.books.first),
        ],
      ),
    );
  }

  /// What a row ends on: the course's cover, or the padlock of a step that
  /// Astute+ opens whole. One that waits for its turn has it on its mark.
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
    // With what the step is on its mark, the padlock of one that waits for
    // its turn is here too; a free one that only waits has none, or it would
    // read as one to pay for.
    return reader.isLocked(path, step) &&
            (kPathSigns.on(app.remoteHere) || !reader.isWaiting(path, step))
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
        child: Pad(
          padding: EdgeInsets.only(top: first ? 14 : 8, bottom: 8),
          child: Row(
            children: [
              BookCover(book: book, width: 44),
              const Gap.across(16),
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
                    const Gap(3),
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
class PathFreeNote extends StatelessWidget {
  const PathFreeNote({super.key, required this.app, this.slim = false});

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
    return Pad(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.pathFreeNote,
            textAlign: TextAlign.center,
            style: AppText.body(size: 14.5, height: 1.4, color: p.inkMuted),
          ),
          const Gap(12),
          SheetPrimary(
            key: const ValueKey('path-open-all'),
            label: context.l10n.pathOpenAll,
            onTap: () => requirePlus(context, app, () {}, source: 'path'),
          ),
        ],
      ),
    );
  }
}
