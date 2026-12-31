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
import '../data/genre_names.dart' show languageOf;
import '../explore/blocks/core/books_block.dart' show BookCover, openBookPage;
import '../l10n/l10n.dart';
import '../measure/screens.dart';
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import '../widgets/spare_page.dart';
import '../widgets/ui.dart' show BackCircle;
import 'path_chapter.dart';
import 'path_order.dart';
import 'path_steps.dart';
import 'paths.dart';
import 'sign.dart';
import 'thread.dart';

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

/// What the page of a chapter is known by among those open.
const Object _route = 'path chapter';

/// Opens the page of [chapter] of [path]: over the page there is, or in the
/// place of another chapter's, so that back is always the path.
Future<void> openChapterPage(
  BuildContext context,
  AppState app,
  LearnPath path,
  PathChapter chapter, {
  bool note = true,
}) {
  final NavigatorState nav = Navigator.of(context);
  final AstuteRoute<void> page = AstuteRoute<void>(
    settings: const RouteSettings(arguments: _route),
    builder: (_) =>
        ChapterPage(app: app, path: path, chapter: chapter.id, note: note),
  );
  Object? over;
  nav.popUntil((top) {
    over = top.settings.arguments;
    return true;
  });
  return over == _route ? nav.pushReplacement(page) : nav.push(page);
}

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
              tight: safe.top + kPathSignLeast.value * .55,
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
                  kThreadSide,
                  10,
                  kThreadSide,
                  math.max(safe.bottom, 16) + 4,
                ),
                child: note && !app.isPlus && !reader.isWhole(c)
                    ? PathFreeNote(app: app, slim: true)
                    : const SizedBox(width: double.infinity),
              ),
              // The padlocks say it too, where a long chapter needs the room.
              bare: Gap(math.max(safe.bottom, 16) + 4),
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

/// Where the words beside the thread begin.
const double _kWords = kThreadSide + kThreadWords;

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

  /// What [s] answers, as the page is written: in the reader's language, or
  /// left out where the document has it in English alone.
  String? _asks(BuildContext context, PathStep s) {
    if (s is! ActStep || !kPathStepAsk.on(app.remoteHere)) return null;
    final String language = languageOf(context.l10n);
    final String said = s.inLanguage(language).ask;
    return language == 'en' || said != s.act.ask ? said : null;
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
    final Color rest = threadAhead(p);
    final List<PathAside> beside = chapter.beside;
    // The more there is under it, the less of the page its name takes.
    final int parts = count + beside.length + chapter.books.length;
    final double size = kPathChapterTitle.value * (parts > 7 ? 0.8 : 1);
    final List<Widget> rows = [
      for (final (int i, PathStep s) in steps.indexed) ...[
        if (s.id == now?.id)
          ThreadCard(
            key: ValueKey('path-step-${s.id}'),
            name: 'path-sheet-go',
            look: look,
            number: chapter.isDeeper ? null : i + 1,
            sign: Icons.arrow_downward_rounded,
            kicker: [
              if (!chapter.isDeeper) l.pathStepOf(i + 1, count),
              _takes(context, s, begun: true),
            ].join(' · '),
            title: stepTitle(context, s),
            ask: _asks(context, s),
            size: kPathStepTitle.value.toDouble(),
            shut: reader.isWaiting(path, s),
            above: i == 0 ? null : line,
            below: i == count - 1 ? null : rest,
            onTap: () => reader.isWaiting(path, s)
                ? openEarly(context, app, path, s)
                : openStep(context, app, path, s),
          )
        else
          SpareRow(
            child: ThreadRow(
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
        ThreadCard(
          key: const ValueKey('path-next-chapter'),
          name: 'path-next-chapter-go',
          look: lookOf(context, path, after),
          kicker: [
            l.pathChapterOf(at + 2, path.chapters.length),
            l.minutesLabel(after.minutes),
          ].join(' · '),
          title: chapterTitle(context, after),
          sign: Icons.arrow_downward_rounded,
          size: kPathStepTitle.value.toDouble(),
          above: line,
          onTap: () => openChapterPage(context, app, path, after),
        ),
    ];
    return [
      Pad(
        padding: const EdgeInsets.symmetric(horizontal: kThreadSide),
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
                savesLine: kGivesForALine,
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
        Flexible(
          child: Text(
            _takes(context, s),
            textAlign: TextAlign.end,
            style: AppText.body(size: 14.5, color: p.inkFaint),
          ),
        ),
        if (reader.isLocked(path, s)) ...[
          const Gap.across(7),
          Icon(Icons.lock_rounded, size: 14, color: p.inkFaint),
        ],
      ],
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
            padding: const EdgeInsets.fromLTRB(_kWords, 8, kThreadSide, 8),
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
    const double x = kThreadSide + kThreadDisc / 2;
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
            kThreadSide,
            first ? 16 : 6,
            kThreadSide,
            6,
          ),
          child: Row(
            children: [
              SizedBox(
                width: _kWords - kThreadSide,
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
