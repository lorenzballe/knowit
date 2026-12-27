/// The card after the fifth on the evenings it does not offer Astute+
/// (lib/state/sixth_line.dart says which): the same card, with something to
/// open tonight that is the reader's already — a course, the week's free
/// book, or Explore from its top.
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
import '../explore/blocks/core/books_block.dart' show BookCover, openBookPage;
import '../l10n/l10n.dart';
import '../remote/knobs.dart';
import '../screens/today_done_view.dart' show weekNoteOf;
import '../state/app_state.dart';
import '../state/sixth_line.dart';
import 'magic_card.dart';
import 'sixth_card.dart' show DayFive;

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
        final (SixthInvite turn, int before) = sixthInviteOn(
          app.sixthEvening,
          kSixthSellNights.value,
        );
        // One of the courses not begun, another each time it is their turn.
        final int at = before ~/ 2;
        return switch (turn) {
              SixthInvite.course => _course(context, at) ?? _book(context),
              SixthInvite.book => _book(context) ?? _course(context, at),
              SixthInvite.explore => null,
            } ??
            _explore(context);
      },
    );
  }

  void _went(String to, {String? id}) => Analytics.capture(
    'sixth card opened',
    {'to': to, 'evening': app.sixthEvening, 'id': ?id},
  );

  /// The course under way, or one the reader has not begun, those of the
  /// subjects they love first: only one whose next lesson the plan opens.
  Widget? _course(BuildContext context, int at) {
    final l = context.l10n;
    final List<Course> begun = coursesBegun();
    final List<Course> all = shelfCourses();
    int next(Course c) =>
        c.lessons.indexWhere((x) => !CourseProgress.instance.isDone(x.id));
    final Course? going = begun.reversed
        .where((c) => next(c) >= 0 && lessonOpen(c, next(c)))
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
    final int lesson = next(course);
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

  /// The week's book, whole for everybody this week, unless it is read.
  Widget? _book(BuildContext context) {
    final l = context.l10n;
    final String? weekly = bookOfTheWeek(PillBank.live, app.today);
    if (weekly == null) return null;
    final List<CardBook> books = booksOf(PillBank.live, today: app.today);
    final CardBook? week = books.where((b) => b.id == weekly).firstOrNull;
    if (week == null) return null;
    final int read = week.cards.where((p) => app.seenIds.contains(p.id)).length;
    if (read >= week.cards.length) return null;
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
        openBookPage(context, app, week, weekly: weekly, from: 'sixth card');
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
                        decoration: const BoxDecoration(
                          boxShadow: [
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
