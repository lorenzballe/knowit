/// The card after the fifth on the evenings it does not offer Astute+
/// (lib/state/sixth_line.dart says which), and every evening on Astute+: the
/// same card, with something to open tonight that is the reader's already —
/// a course, the week's free book, the next step of their path, or Explore
/// from its top.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../analytics.dart';
import '../courses/course_box.dart';
import '../courses/course_catalog.dart';
import '../courses/course_progress.dart';
import '../courses/courses.dart';
import '../courses/courses_screen.dart' show openCourse;
import '../courses/lesson_page.dart'
    show coursesBegun, kCoursesFree, lessonOpen;
import '../courses/lesson_stops.dart' show CourseObject;
import '../data/books.dart';
import '../data/pill_bank.dart';
import '../data/topics.dart';
import '../explore/blocks/core/books_block.dart'
    show BookCover, openBookPage, weekBooks;
import '../l10n/l10n.dart';
import '../paths/path_chapter.dart' show chapterPlace;
import '../paths/act_icon.dart';
import '../paths/path_rows.dart' show subjectsWanted;
import '../paths/path_steps.dart';
import '../paths/paths.dart';
import '../remote/knobs.dart';
import '../screens/today_done_view.dart' show weekNoteOf;
import '../state/app_state.dart';
import '../state/personal_answers.dart';
import '../state/sixth_line.dart';
import '../theme.dart';
import 'magic_card.dart';
import 'scaled_text.dart';
import 'sixth_card.dart' show DayFive;
import 'subject_icon.dart';

/// The card that invites, on [app]'s reader's evening. [onExplore] goes to
/// Explore, at its top.
class SixthInviteCard extends StatelessWidget {
  const SixthInviteCard({
    super.key,
    required this.app,
    required this.onExplore,
  });

  final AppState app;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    CourseProgress.instance.load();
    return ListenableBuilder(
      listenable: Listenable.merge([
        CourseProgress.instance,
        CourseCatalog.revision,
      ]),
      builder: (context, _) {
        // Astute+ is offered nothing: every evening is the path's.
        if (app.isPlus) return _path(context) ?? _explore(context);
        final (SixthInvite turn, int before) = sixthInviteOn(
          app.sixthEvening,
          kSixthSellNights.value,
        );
        // One of the courses not begun, another each time it is their turn.
        final int at = before ~/ 2;
        // What the minutes they said they have hold (the start's own page):
        // five, an idea from a book; ten, a lesson.
        final int said = PersonalAnswers.current.minutes ?? 0;
        final SixthInvite now = turn == SixthInvite.explore
            ? turn
            : said >= 10
            ? SixthInvite.course
            : said >= 5
            ? SixthInvite.book
            : turn;
        return switch (now) {
              SixthInvite.course => _course(context, at) ?? _book(context),
              SixthInvite.book => _book(context) ?? _course(context, at),
              SixthInvite.explore => _path(context),
            } ??
            _explore(context);
      },
    );
  }

  void _went(String to, {String? id}) => Analytics.capture(
    'sixth card opened',
    {'to': to, 'evening': app.sixthEvening, 'id': ?id, 'is_plus': app.isPlus},
  );

  /// The course's lesson that is next; -1 where all are done.
  static int _nextOf(Course c) =>
      c.lessons.indexWhere((x) => !CourseProgress.instance.isDone(x.id));

  /// The reader's own path, at the step that is next. The one they took up
  /// last, for as long as it goes on; before any is, those of what they
  /// want to learn, a day each. Null with none, and where the plan would
  /// stop at the first cards of every step that is next: this card never
  /// opens onto an offer.
  Widget? _path(BuildContext context) {
    if (!kSixthPath.on(app.remoteHere)) return null;
    final PathReader reader = PathReader(app);
    bool opens(LearnPath path, PathStep step) =>
        !reader.isLocked(path, step) &&
        (step is! LessonsStep || lessonOpen(step.course, _nextOf(step.course)));
    final List<(LearnPath, PathStep)> open = [
      for (final LearnPath p in yourPaths(app, subjectsWanted(app), limit: 6))
        if (reader.next(p) case final PathStep s when opens(p, s)) (p, s),
    ];
    if (open.isEmpty) return null;
    final (LearnPath path, PathStep step) = reader.followedAt(open.first.$1) > 0
        ? open.first
        : open[app.daysSinceInstall % open.length];
    final List<PathStep> after = [
      ...path.steps.skipWhile((s) => s.id != step.id).skip(1),
      ...path.steps.takeWhile((s) => s.id != step.id),
    ];
    final PathChapter chapter = reader.chapterOf(path, step);
    final int at = path.chapters.indexOf(chapter);
    return MagicCard(
      key: const ValueKey('sixth-path'),
      eyebrow: [
        pathName(context, path),
        if (at >= 0) chapterPlace(context, path, chapter),
      ].join(' · '),
      eyebrowShort: pathName(context, path),
      rim: MagicCard.kRim.on(app.remoteHere),
      note: weekNoteOf(context, app),
      headline: chapterTitle(context, chapter),
      headlineSize: 36,
      headlineLines: 3,
      line:
          '${stepTitle(context, step)}\n'
          '${stepLine(context, reader, path, step)}',
      pictureMost: kSixthInviteMost.value.toDouble(),
      picture: _Fan(
        shape: step is LessonsStep ? kCourseWide.value / 100 : 0.74,
        front: (wide) => _stepFace(context, path, step, wide),
        behind: [
          for (final (int i, PathStep s) in after.take(2).indexed)
            (wide) => _stepFace(context, path, s, wide, behind: i + 1),
        ],
      ),
      action: context.l10n.pathNextStep,
      onAction: () {
        _went('path', id: step.id);
        openStep(context, app, path, step, from: 'sixth card');
      },
    );
  }

  /// A step as a card of its colour: its mark, and what it opens on. The
  /// ones [behind], the first at the left and the second at the right, are
  /// a shade darker and only wear their mark, on the side that shows.
  Widget _stepFace(
    BuildContext context,
    LearnPath path,
    PathStep step,
    double wide, {
    int behind = 0,
  }) {
    if (step is LessonsStep) return _courseBook(step.course, wide);
    final TopicStyle? own = step is CardsStep
        ? kTopics[step.path.topicKey]
        : null;
    final PathLook look = own == null
        ? lookOf(context, path)
        : (colour: own.color, ink: own.ink);
    final Widget mark = step is ActStep
        ? StepIcon(sign: stepSign(step), size: wide * 0.18, ink: look.ink)
        : own == null
        ? PathMark(path: path, size: wide * 0.16, ink: look.ink)
        : SubjectIcon(subject: own.name, size: wide * 0.16, ink: look.ink);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color.lerp(look.colour, const Color(0xFF000000), behind * 0.16),
        borderRadius: rounded(wide * 0.12),
      ),
      child: Pad(
        padding: EdgeInsets.all(wide * 0.1),
        child: Column(
          crossAxisAlignment: behind == 2
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            mark,
            SizedBox(height: wide * 0.06),
            if (behind == 0)
              Expanded(
                child: MediaQuery.withNoTextScaling(
                  child: ScaledText(
                    text: step is CheckStep
                        ? context.l10n.pathCheck
                        : stepAsks(app, step),
                    min: 11,
                    max: wide * 0.15,
                    alignment: Alignment.bottomLeft,
                    styleFor: (size) => AppText.display(
                      size: size,
                      weight: FontWeight.w600,
                      height: 1.12,
                      spacing: -0.018 * size,
                      color: look.ink,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// The course under way, or one the reader has not begun, those of the
  /// subjects they love first: only one whose next lesson the plan opens.
  Widget? _course(BuildContext context, int at) {
    final l = context.l10n;
    final List<Course> begun = coursesBegun();
    final List<Course> all = shelfCourses(most: null);
    final Course? going = begun.reversed
        .where((c) => _nextOf(c) >= 0 && lessonOpen(c, _nextOf(c)))
        .firstOrNull;
    final List<Course> fresh = [
      for (final Course c in all)
        if (!begun.contains(c) && c.lessons.isNotEmpty && lessonOpen(c, 0)) c,
    ];
    final List<Course> turn = [
      ...fresh.where((c) => app.lovedTopics.contains(c.subject.key)),
      ...fresh.where((c) => !app.lovedTopics.contains(c.subject.key)),
    ];
    if (going == null && turn.isEmpty) return null;
    final Course course = going ?? turn[at % turn.length];
    final int lesson = _nextOf(course);
    // Its title is on its cover, so the words are what the cover does not
    // say: that the first course is free, or the lesson that is next, or
    // what the course teaches.
    final (String headline, String line) = going != null
        ? (
            course.lessons[lesson].title,
            l.lessonsDoneOf(
              course.lessons
                  .where((x) => CourseProgress.instance.isDone(x.id))
                  .length,
              course.lessons.length,
            ),
          )
        : begun.isEmpty && kCoursesFree.value > 0
        ? (l.sixthCourseFree, course.line)
        : (
            course.line,
            l.learnCourseDuration(course.lessons.length, course.minutes),
          );
    return MagicCard(
      key: const ValueKey('sixth-course'),
      eyebrow: l.tabExplore,
      rim: MagicCard.kRim.on(app.remoteHere),
      note: weekNoteOf(context, app),
      headline: headline,
      headlineSize: going != null || begun.isNotEmpty ? 34 : 40,
      headlineLines: 3,
      line: line,
      pictureMost: kSixthInviteMost.value.toDouble(),
      picture: _Fan(
        shape: kCourseWide.value / 100,
        front: (wide) => _courseBook(course, wide),
        behind: [
          for (final Course c in [
            for (final Course c in all)
              if (c != course) c,
          ].take(2))
            (wide) => _courseBook(c, wide),
        ],
      ),
      action: going != null
          ? l.courseContinueLesson(lesson + 1)
          : l.courseStart,
      onAction: () {
        _went('course', id: course.id);
        openCourse(context, course);
      },
    );
  }

  Widget _courseBook(Course course, double wide) => CourseBox(
    title: course.title,
    color: course.color,
    seed: course.id,
    object: CourseObject(course: course),
    shape: 1,
    onTap: () {},
  );

  /// The first of the week's books not read yet, whole for everybody.
  Widget? _book(BuildContext context) {
    final l = context.l10n;
    final List<CardBook> books = booksOf(PillBank.live, today: app.today);
    int readOf(CardBook b) =>
        b.cards.where((p) => app.seenIds.contains(p.id)).length;
    final CardBook? week = weekBooks(
      app,
      books,
    ).where((b) => readOf(b) < b.cards.length).firstOrNull;
    if (week == null) return null;
    final int read = readOf(week);
    return MagicCard(
      key: const ValueKey('sixth-book'),
      eyebrow: l.tabExplore,
      rim: MagicCard.kRim.on(app.remoteHere),
      note: weekNoteOf(context, app),
      headline: l.nudgeBookTitle,
      line: l.nudgeBookBody(
        week.book.title,
        week.book.author,
        bookMinutes(week),
      ),
      pictureMost: kSixthInviteMost.value.toDouble(),
      picture: _Fan(
        shape: 2 / 3,
        front: (wide) => BookCover(book: week, width: wide),
        behind: [
          for (final CardBook b in books.where((b) => b != week).take(2))
            (wide) => BookCover(book: b, width: wide),
        ],
      ),
      action: read > 0 ? l.bookContinue : l.bookStart,
      onAction: () {
        _went('book', id: week.id);
        openBookPage(context, app, week, from: 'sixth card');
      },
    );
  }

  Widget _explore(BuildContext context) => sixthMoreCard(
    context,
    app,
    onExplore: () {
      _went('explore');
      onExplore();
    },
  );
}

/// Whether the card after the fifth gives the reader's path, at its next
/// step, where it would only send them to Explore (`sixth.path`): every
/// evening on Astute+, one of the invitations on the free plan.
const RemoteFlag kSixthPath = RemoteFlag('sixth.path', fallback: true);

/// The card that says the day goes on, and opens Explore: on Astute+, where
/// nothing is sold, and on the free plan's evenings with no one thing to
/// open.
MagicCard sixthMoreCard(
  BuildContext context,
  AppState app, {
  required VoidCallback onExplore,
}) {
  final l = context.l10n;
  return MagicCard(
    key: const ValueKey('sixth-more'),
    eyebrow: app.isPlus ? l.plusNameCaps : l.tabExplore,
    rim: MagicCard.kRim.on(app.remoteHere),
    note: weekNoteOf(context, app),
    headline: l.sixthMore,
    line: l.sixthMoreLine,
    picture: DayFive(random: 0, own: [...app.lovedTopics, ...app.pickedTopics]),
    action: l.exploreTodaysBest,
    onAction: onExplore,
  );
}

/// The most points tall the book in front stands on the card that invites
/// to it (`sixth.inviteMost`); less where the words need the room, or where
/// the two behind it would leave the card.
const RemoteNumber kSixthInviteMost = RemoteNumber(
  'sixth.inviteMost',
  fallback: 270,
  min: 84,
  max: 320,
);

/// One in front and two of its kind behind it, as a hand holds them. Each
/// is built for the width it is given; [shape] is the width to the height.
class _Fan extends StatelessWidget {
  const _Fan({required this.shape, required this.front, required this.behind});

  final double shape;
  final Widget Function(double wide) front;
  final List<Widget Function(double wide)> behind;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) {
          // As tall as the room, unless the two at the sides would then
          // leave the card.
          final double tall = math.min(
            box.maxHeight,
            box.maxWidth / (shape * 1.74),
          );
          final double wide = tall * shape;
          Widget at(int side, Widget Function(double) make) {
            final double size = side == 0 ? 1 : 0.84;
            final double w = wide * size, h = tall * size;
            return Positioned(
              left: box.maxWidth / 2 - w / 2 + side * wide * 0.42,
              top: (box.maxHeight - h) / 2 + (side == 0 ? 0 : tall * 0.02),
              width: w,
              height: h,
              child: Transform.rotate(
                angle: side * 0.1,
                child: side == 0
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: rounded(w * 0.1),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x66000000),
                              blurRadius: 22,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: make(w),
                      )
                    : make(w),
              ),
            );
          }

          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final (int i, Widget Function(double) make)
                  in behind.take(2).indexed)
                at(i == 0 ? -1 : 1, make),
              at(0, front),
            ],
          );
        },
      ),
    ),
  );
}
