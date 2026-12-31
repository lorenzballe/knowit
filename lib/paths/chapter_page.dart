/// A chapter of a path, on a page of its own: its sign, as large as its steps
/// let it, its name, and the steps on their thread. The one to take now is
/// open, a card in the chapter's colour, and is the way on; the ones behind it
/// have their tick, the ones ahead their number and how long they take. A
/// course that goes with the chapter leaves the thread to its side, for who
/// likes; the books come after.
///
/// Every size here, and which sign, is the document's (docs/REMOTE.md,
/// `path.sign*`, `path.chapter*`).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../books/dock_foot.dart' show DockFootless;
import '../courses/course_box.dart' show CourseMini;
import '../courses/course_progress.dart';
import '../courses/courses.dart';
import '../courses/courses_screen.dart' show openCourse;
import '../courses/lesson_stops.dart' show CourseObject;
import '../data/books.dart';
import '../explore/blocks/core/books_block.dart' show BookCover, openBookPage;
import '../l10n/l10n.dart';
import '../measure/screens.dart';
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/balanced_text.dart';
import '../widgets/fit_text.dart';
import '../widgets/press_scale.dart';
import '../widgets/spare_page.dart';
import '../widgets/ui.dart' show BackCircle;
import 'path_chapter.dart';
import 'path_order.dart';
import 'path_steps.dart';
import 'paths.dart';
import 'sign.dart';

/// How tall the sign of a chapter stands, in points: at the most, where its
/// steps are few, and at the least, where they are many (`path.signTall`,
/// `path.signLeast`).
const RemoteNumber kPathSignTall = RemoteNumber(
  'path.signTall',
  fallback: 344,
  min: 160,
  max: 520,
);
const RemoteNumber kPathSignLeast = RemoteNumber(
  'path.signLeast',
  fallback: 168,
  min: 100,
  max: 320,
);

/// How large a chapter's name is (`path.chapterTitle`), and the name of the
/// step to take now (`path.stepTitle`).
const RemoteNumber kPathChapterTitle = RemoteNumber(
  'path.chapterTitle',
  fallback: 44,
  min: 28,
  max: 60,
);
const RemoteNumber kPathStepTitle = RemoteNumber(
  'path.stepTitle',
  fallback: 27,
  min: 20,
  max: 36,
);

/// How far apart the steps stand, in points: where there is room for it
/// (`path.stepRow`), and at the least, where there are many of them
/// (`path.stepLeast`).
const RemoteNumber kPathStepRow = RemoteNumber(
  'path.stepRow',
  fallback: 58,
  min: 46,
  max: 80,
);
const RemoteNumber kPathStepLeast = RemoteNumber(
  'path.stepLeast',
  fallback: 44,
  min: 40,
  max: 60,
);

/// Whether the step to take now says what it answers under its name
/// (`path.stepAsk`).
const RemoteFlag kPathStepAsk = RemoteFlag('path.stepAsk', fallback: true);

/// Opens the page of [chapter] of [path].
Future<void> openChapterPage(
  BuildContext context,
  AppState app,
  LearnPath path,
  PathChapter chapter, {
  bool note = true,
}) => Navigator.of(context).push(
  AstuteRoute<void>(
    builder: (_) =>
        ChapterPage(app: app, path: path, chapter: chapter.id, note: note),
  ),
);

class ChapterPage extends StatelessWidget implements NamedScreen {
  const ChapterPage({
    super.key,
    required this.app,
    required this.path,
    required this.chapter,
    this.note = true,
  });

  final AppState app;
  final LearnPath path;

  /// The chapter's id: what is in it is read each time the page is drawn.
  final String chapter;

  /// Whether what is free of the path is said at its foot.
  final bool note;

  @override
  String get screenName => 'path chapter';

  @override
  Widget build(BuildContext context) => ScreenView(
    name: 'path chapter',
    child: DockFootless(
      child: ListenableBuilder(
        listenable: Listenable.merge([
          app,
          CourseProgress.instance,
          CourseCatalog.revision,
        ]),
        builder: _built,
      ),
    ),
  );

  Widget _built(BuildContext context, Widget? _) {
    final Palette p = context.p;
    final PathReader reader = PathReader(app);
    final int at = math.max(
      0,
      path.everyChapter.toList().indexWhere((c) => c.id == chapter),
    );
    final PathChapter c = path.everyChapter.elementAt(at);
    final Color colour = lookOf(context, path, c).colour;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final PathStep? next = reader.next(path);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: p.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        key: const ValueKey('path-chapter-page'),
        backgroundColor: p.surface,
        body: Stack(
          fit: StackFit.expand,
          children: [
            SparePage(
              least: safe.top + kPathSignLeast.value,
              most: safe.top + kPathSignTall.value,
              rowLeast: kPathStepLeast.value.toDouble(),
              // Many steps leave some of it to the sign.
              rowMost: kPathStepRow.value - math.max(0, c.steps.length - 5) * 3,
              head: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: 560,
                    child: SignGlow(colour: colour),
                  ),
                  Positioned.fill(
                    // Clear of the way back, which stands beside it.
                    top: safe.top + 2,
                    left: 62,
                    right: 26,
                    bottom: 6,
                    child: PathSign(
                      path,
                      chapter: c,
                      alignment: Alignment.bottomCenter,
                    ),
                  ),
                ],
              ),
              body: _Walk(
                app: app,
                path: path,
                reader: reader,
                chapter: c,
                at: at,
                next: next,
              ).parts(context),
              foot: Pad(
                padding: EdgeInsets.fromLTRB(
                  kChapterSide,
                  10,
                  kChapterSide,
                  math.max(safe.bottom, 16) + 4,
                ),
                child: note && !app.isPlus && !reader.isWhole(c)
                    ? PathFreeNote(app: app, slim: true)
                    : const SizedBox(width: double.infinity),
              ),
            ),
            Positioned(
              left: 17,
              top: safe.top + 6,
              child: BackCircle(
                floating: true,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The page's own margin, the width of a step's disc, and where the words
/// beside it begin.
const double kChapterSide = 24;
const double _kDisc = 30;
const double _kWords = 74;

/// The chapter's name, and all that is in it.
class _Walk {
  const _Walk({
    required this.app,
    required this.path,
    required this.reader,
    required this.chapter,
    required this.at,
    required this.next,
  });

  final AppState app;
  final LearnPath path;
  final PathReader reader;
  final PathChapter chapter;

  /// Its place among the path's chapters.
  final int at;
  final PathStep? next;

  /// The step that is open here: the path's next, where it is one of the
  /// chapter's, or the first left to do.
  PathStep? get _now {
    for (final PathStep s in chapter.steps) {
      if (s.id == next?.id) return s;
    }
    for (final PathStep s in chapter.steps) {
      if (!reader.isDone(s)) return s;
    }
    return null;
  }

  /// One under the other, as the page has them.
  List<Widget> parts(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final PathLook look = lookOf(context, path, chapter);
    final List<PathStep> steps = chapter.steps;
    final int count = steps.length;
    final PathStep? now = _now;
    // What comes once every step is done: the chapter after this one.
    final PathChapter? after =
        now == null && !chapter.isDeeper && at + 1 < path.chapters.length
        ? path.chapters[at + 1]
        : null;
    final Color line = look.colour;
    final Color rest = p.isDark ? const Color(0xFF3B3A36) : p.lineStrong;
    final double size = kPathChapterTitle.value.toDouble();
    final List<PathAside> beside = chapter.beside;
    final List<Widget> rows = [
      for (final (int i, PathStep s) in steps.indexed) ...[
        if (s.id == now?.id)
          _Open(
            key: ValueKey('path-step-${s.id}'),
            name: 'path-sheet-go',
            look: look,
            number: chapter.isDeeper ? null : i + 1,
            kicker: [
              if (!chapter.isDeeper) l.stepOf(i + 1, count),
              _takes(context, s, begun: true),
            ].join(' · '),
            title: stepTitle(context, s),
            ask: s is ActStep && kPathStepAsk.on(app.remoteHere)
                ? s.act.ask
                : null,
            shut: reader.isWaiting(path, s),
            above: i == 0 ? null : line,
            below: i == count - 1 ? null : rest,
            onTap: () => reader.isWaiting(path, s)
                ? openEarly(context, app, path, s)
                : openStep(context, app, path, s),
          )
        else
          SpareRow(
            child: _Row(
              key: ValueKey('path-step-${s.id}'),
              title: stepTitle(context, s),
              done: reader.isDone(s),
              look: look,
              number: i + 1,
              end: _end(context, s),
              above: i == 0
                  ? null
                  : _behind(steps, i, now)
                  ? line
                  : rest,
              below: i == count - 1
                  ? (after != null ? line : null)
                  : _behind(steps, i + 1, now)
                  ? line
                  : rest,
              onTap: () => reader.isWaiting(path, s)
                  ? openEarly(context, app, path, s)
                  : openStep(context, app, path, s),
            ),
          ),
        for (final PathAside aside in beside)
          if (aside.after == i + 1)
            _Aside(
              course: aside.course,
              thread: i == count - 1
                  ? (after != null ? line : null)
                  : _behind(steps, i + 1, now)
                  ? line
                  : rest,
            ),
      ],
      if (after != null)
        _Open(
          key: const ValueKey('path-next-chapter'),
          name: 'path-next-chapter-go',
          look: lookOf(context, path, after),
          kicker: [
            l.pathChapterOf(at + 2, path.chapters.length),
            l.minutesLabel(after.minutes),
          ].join(' · '),
          title: chapterTitle(context, after),
          above: line,
          onTap: () => Navigator.of(context).pushReplacement(
            AstuteRoute<void>(
              builder: (_) =>
                  ChapterPage(app: app, path: path, chapter: after.id),
            ),
          ),
        ),
    ];
    return [
      Pad(
        padding: const EdgeInsets.symmetric(horizontal: kChapterSide),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              [
                if (chapter.isDeeper)
                  pathName(context, path)
                else
                  l.pathChapterOf(at + 1, path.chapters.length),
                chapterLine(context, reader, chapter, steps: false),
              ].join(' · '),
              style: AppText.body(size: 16, height: 1.3, color: p.inkMuted),
            ),
            const Gap(2),
            Semantics(
              header: true,
              child: FitText(
                chapterTitle(context, chapter),
                key: const ValueKey('path-chapter-title'),
                maxLines: 2,
                minSize: size * 0.78,
                balanced: true,
                style: AppText.display(
                  size: size,
                  height: 1.08,
                  spacing: -0.032 * size,
                  color: p.ink,
                ),
              ),
            ),
          ],
        ),
      ),
      const Gap(14),
      ...rows,
      for (final CardBook b in chapter.books)
        _Book(app: app, book: b, first: b == chapter.books.first),
    ];
  }

  /// Whether the thread is walked as far as step [i]: every step before it is
  /// done, and it is done or the one to take.
  bool _behind(List<PathStep> steps, int i, PathStep? now) {
    if (now == null) return true;
    final int here = steps.indexWhere((s) => s.id == now.id);
    return i <= here;
  }

  /// How long a step takes, or how far the reader is in it.
  String _takes(BuildContext context, PathStep s, {bool begun = false}) {
    final l = context.l10n;
    final int read = reader.read(s);
    if (begun && read > 0 && !reader.isDone(s) && s is! CheckStep) {
      return s is LessonsStep
          ? l.sjLessons(read, reader.of(s))
          : l.pathReadOf(read, reader.of(s));
    }
    return s is CheckStep
        ? l.pathQuestionsCount(reader.of(s))
        : l.minutesLabel(s.minutes);
  }

  /// What a row ends on: how it went, for one that is done; the padlock of
  /// one that is Astute+'s; else how long it takes.
  Widget? _end(BuildContext context, PathStep s) {
    final Palette p = context.p;
    if (reader.isDone(s)) {
      final PathScore? went = reader.score(s);
      return went == null
          ? null
          : Text(
              '${went.right}/${went.of}',
              style: AppText.body(
                size: 14.5,
                weight: FontWeight.w600,
                color: p.inkMuted,
              ),
            );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _takes(context, s),
          style: AppText.body(size: 14.5, color: p.inkFaint),
        ),
        if (reader.isLocked(path, s)) ...[
          const Gap.across(7),
          Icon(Icons.lock_rounded, size: 14, color: p.inkFaint),
        ],
      ],
    );
  }
}

/// The thread the steps are on, as far as a row goes: down to its disc in one
/// colour, and on from it in another.
class _Thread extends CustomPainter {
  const _Thread({this.above, this.below, this.disc});

  final Color? above, below;

  /// How far down the row its disc stands; null, half way.
  final double? disc;

  @override
  void paint(Canvas canvas, Size size) {
    const double x = kChapterSide + _kDisc / 2;
    final double y = disc ?? size.height / 2;
    final Paint paint = Paint()..strokeWidth = 2.5;
    if (above case final Color c) {
      canvas.drawLine(
        Offset.zero.translate(x, 0),
        Offset(x, y),
        paint..color = c,
      );
    }
    if (below case final Color c) {
      canvas.drawLine(Offset(x, y), Offset(x, size.height), paint..color = c);
    }
  }

  @override
  bool shouldRepaint(_Thread old) =>
      old.above != above || old.below != below || old.disc != disc;
}

/// A step's disc: full with its tick once it is done, its number until then.
class _Disc extends StatelessWidget {
  const _Disc({
    this.number,
    this.sign,
    this.fill,
    required this.ink,
    this.ring,
  });

  final int? number;
  final IconData? sign;
  final Color? fill, ring;
  final Color ink;

  @override
  Widget build(BuildContext context) => Container(
    width: _kDisc,
    height: _kDisc,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: fill ?? context.p.surface,
      border: ring == null ? null : Border.all(color: ring!, width: 1.6),
    ),
    child: sign != null
        ? Icon(sign, size: 18, color: ink)
        : Text(
            number == null ? '' : '$number',
            textScaler: TextScaler.noScaling,
            style: AppText.display(size: 14.5, height: 1, color: ink),
          ),
  );
}

/// A step that is behind, or ahead: on one line, a tap from being taken.
class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.title,
    required this.done,
    required this.look,
    required this.number,
    required this.end,
    required this.above,
    required this.below,
    required this.onTap,
  });

  final String title;
  final bool done;
  final PathLook look;
  final int number;
  final Widget? end;
  final Color? above, below;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final Color ink = done ? p.ink : p.ink.withValues(alpha: 0.72);
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: CustomPaint(
          painter: _Thread(above: above, below: below),
          child: Row(
            children: [
              const SizedBox(width: kChapterSide),
              _Disc(
                number: number,
                sign: done ? Icons.check_rounded : null,
                fill: done ? look.colour : null,
                ink: done ? look.ink : p.inkMuted,
                ring: done ? null : p.inkFaint,
              ),
              const SizedBox(width: _kWords - kChapterSide - _kDisc),
              Expanded(
                child: Pad(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: BalancedText(
                    title,
                    style: AppText.display(
                      size: 21,
                      height: 1.16,
                      spacing: -0.4,
                      color: ink,
                    ),
                  ),
                ),
              ),
              if (end != null) ...[const Gap.across(12), end!],
              const SizedBox(width: kChapterSide),
            ],
          ),
        ),
      ),
    );
  }
}

/// The step to take now, open: a card in the chapter's colour, lit from above
/// as its sign is, and all of it is the way on.
class _Open extends StatelessWidget {
  const _Open({
    super.key,
    required this.name,
    required this.look,
    this.number,
    required this.kicker,
    required this.title,
    this.ask,
    this.shut = false,
    this.above,
    this.below,
    required this.onTap,
  });

  final String name;
  final PathLook look;
  final int? number;
  final String kicker, title;

  /// What it answers: the reason to take it.
  final String? ask;

  /// Whether it waits for the ones before it.
  final bool shut;
  final Color? above, below;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double size = kPathStepTitle.value.toDouble();
    const double side = 12;
    return CustomPaint(
      painter: _Thread(above: above, below: below, disc: 60),
      child: Pad(
        padding: const EdgeInsets.fromLTRB(side, 8, side, 12),
        child: Semantics(
          button: true,
          child: PressScale(
            live: true,
            child: GestureDetector(
              key: ValueKey(name),
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: litCard(look.colour),
                  borderRadius: rounded(26),
                ),
                child: Pad(
                  padding: const EdgeInsets.fromLTRB(
                    kChapterSide - side,
                    18,
                    16,
                    20,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                _Disc(
                                  number: number,
                                  sign: number == null
                                      ? Icons.arrow_downward_rounded
                                      : null,
                                  fill: look.ink,
                                  ink: look.colour,
                                ),
                                const SizedBox(
                                  width: _kWords - kChapterSide - _kDisc,
                                ),
                                Expanded(
                                  child: Text(
                                    kicker,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.body(
                                      size: 15,
                                      weight: FontWeight.w600,
                                      height: 1.3,
                                      color: look.ink,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Gap(5),
                            Pad(
                              padding: const EdgeInsetsDirectional.only(
                                start: _kWords - kChapterSide,
                              ),
                              child: FitText(
                                title,
                                maxLines: 2,
                                minSize: size * 0.82,
                                balanced: true,
                                style: AppText.display(
                                  size: size,
                                  height: 1.12,
                                  spacing: -0.024 * size,
                                  color: look.ink,
                                ),
                              ),
                            ),
                            if (ask case final String ask)
                              Pad(
                                padding: const EdgeInsetsDirectional.only(
                                  start: _kWords - kChapterSide,
                                  top: 5,
                                ),
                                child: Text(
                                  countsHeld(ask),
                                  style: AppText.body(
                                    size: 16,
                                    height: 1.32,
                                    color: look.ink.withValues(alpha: .8),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const Gap.across(12),
                      ExcludeSemantics(
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: look.ink,
                          ),
                          child: Icon(
                            shut
                                ? Icons.lock_rounded
                                : Icons.arrow_forward_rounded,
                            size: shut ? 20 : 23,
                            color: look.colour,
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
      ),
    );
  }
}

/// A course that goes with the chapter: it leaves the thread on a line of its
/// own colour, and holds nothing back.
class _Aside extends StatelessWidget {
  const _Aside({required this.course, required this.thread});

  final Course course;

  /// The thread going on past it, to the step after.
  final Color? thread;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final int done = CourseProgress.instance.doneIn(
      course.lessons.map((l) => l.id),
    );
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('path-aside-${course.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => openCourse(context, course),
        child: CustomPaint(
          painter: _Branch(thread: thread, own: course.color),
          child: Pad(
            padding: const EdgeInsets.fromLTRB(_kWords, 8, kChapterSide, 8),
            child: Row(
              children: [
                CourseMini(
                  color: course.color,
                  seed: course.id,
                  object: CourseObject(course: course),
                  width: 42,
                ),
                const Gap.across(14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        [
                          l.coverCourseLabel,
                          done > 0
                              ? l.sjLessons(done, course.lessons.length)
                              : l.lessonsCount(course.lessons.length),
                        ].join(' · '),
                        style: AppText.body(
                          size: 14,
                          height: 1.3,
                          color: p.inkMuted,
                        ),
                      ),
                      const Gap(1),
                      Text(
                        course.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 16.5,
                          weight: FontWeight.w600,
                          height: 1.25,
                          color: p.ink,
                        ),
                      ),
                    ],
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

/// The way to a course from the thread: it goes on down, and a line leaves it
/// for the course's cover.
class _Branch extends CustomPainter {
  const _Branch({required this.thread, required this.own});

  final Color? thread;
  final Color own;

  @override
  void paint(Canvas canvas, Size size) {
    const double x = kChapterSide + _kDisc / 2;
    final double y = size.height / 2;
    if (thread case final Color c) {
      canvas.drawLine(
        const Offset(x, 0),
        Offset(x, size.height),
        Paint()
          ..strokeWidth = 2.5
          ..color = c,
      );
    }
    const double turn = 14;
    canvas.drawPath(
      Path()
        ..moveTo(x, 0)
        ..lineTo(x, y - turn)
        ..quadraticBezierTo(x, y, x + turn, y)
        ..lineTo(_kWords - 7, y),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = own,
    );
  }

  @override
  bool shouldRepaint(_Branch old) => old.thread != thread || old.own != own;
}

/// A book that goes on with the chapter.
class _Book extends StatelessWidget {
  const _Book({required this.app, required this.book, required this.first});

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
          padding: EdgeInsets.fromLTRB(
            kChapterSide,
            first ? 16 : 6,
            kChapterSide,
            6,
          ),
          child: Row(
            children: [
              SizedBox(
                width: _kWords - kChapterSide,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: BookCover(book: book, width: 34),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${book.book.author} · '
                      '${context.l10n.bookIdeas(book.cards.length)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 14,
                        height: 1.3,
                        color: p.inkMuted,
                      ),
                    ),
                    const Gap(1),
                    Text(
                      book.book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 16.5,
                        weight: FontWeight.w600,
                        height: 1.25,
                        color: p.ink,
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
