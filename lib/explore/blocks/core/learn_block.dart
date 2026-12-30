/// Learn (Italian "Impara"): one section, mini-courses and courses on one
/// shelf (each mini-course followed by its course), books on their own row, each saying how
/// long it takes, so a reader picks by the time they have.
///
/// - Mini-courses: ten cards of one theme, easy to hard, about ten
///   minutes; a theme with more goes on in Level 2 and Level 3
///   (paths_block.dart, where they are still called paths inside).
/// - Courses: long lessons to read, listen to and watch (lib/courses/).
/// - Books: a whole book in about fifteen minutes, read or listened to
///   (books_block.dart and lib/books/).
///
/// Replaces the separate "courses" and "paths" shelves, which told the
/// same thing two ways. A mini-course whose theme has a real course says
/// so, and its page ends on "Continue with the course".
library;

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../courses/lesson_stops.dart' show CourseObject;
import '../../../courses/course_progress.dart';
import '../../../courses/course_wide.dart';
import '../../../courses/courses.dart';
import '../../../courses/courses_screen.dart';
import '../../../courses/course_box.dart';
import '../../../courses/theme_course.dart';
import '../../../data/books.dart';
import '../../../data/learn_for.dart';
import '../../../data/skill_levels.dart';
import '../../../data/skills.dart';
import '../../../goals/goal_progress.dart';
import '../../../goals/goals.dart';
import '../../../goals/goals_screens.dart';
import '../../../models/pill.dart';
import '../../../data/genre_names.dart';
import '../../../data/goals.dart' show dayOrdinal;
import '../../../data/pill_bank.dart';
import '../../../models/book_summary.dart' show SummaryRef;
import '../../../data/topics.dart';
import '../../../l10n/l10n.dart';
import '../../../remote/knobs.dart' show RemoteNumber;
import '../../../screens/card_path_screen.dart';
import '../../../state/app_state.dart';
import '../../../theme.dart';
import '../../../analytics.dart';
import '../../../widgets/quick_return.dart' show BackHeaderPage;
import '../../../widgets/subject_icon.dart' show SubjectIcon;
import '../../../widgets/ui.dart' show BackCircle;
import '../../../widgets/scaled_text.dart';
import '../../explore_block.dart';
import 'books_block.dart'
    show BookCover, SubjectChips, openBookPage, openLibrary;
import '../../../widgets/explore/explore_engine.dart' show seeAllPage;
import '../../../widgets/explore/first_shelves.dart' show ShelfLink;
import 'continue_block.dart' show goalsUnderWay, kContinueCourses;
import 'layout.dart';
import 'paths_block.dart';

/// The block: see the library's own words.
class LearnBlock extends ExploreBlock with SectionLayout {
  const LearnBlock();

  @override
  String get name => 'learn';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final AppState app = host.app;
    final l = context.l10n;
    CourseProgress.instance.load();

    GoalProgress.instance.load();
    final Object? first = section.json['first'];
    final List<Object> shelf = courseShelf(
      app,
      subject: host.subject,
      limit: section.limit ?? 12,
      first: first is List ? [...first.whereType<String>()] : const [],
    );

    final List<CardBook> allBooks = booksOf(
      PillBank.live,
      today: app.today,
      subject: host.subject,
    );
    final List<CardBook> summarised = [
      for (final CardBook b in allBooks)
        if (PillBank.summaryOf(b.id) != null) b,
    ];
    // On the page for every subject, the covers the Books shelf and the
    // shelves of what the reader wants to learn showed higher up come last.
    // The document can leave the books to the Books shelf (`"books":
    // false`): on one page the same covers under three names read as
    // filler (owner, 20 December 2026).
    final List<CardBook> books = section.json['books'] == false
        ? const []
        : shownLast(
            summarised.isEmpty ? allBooks : summarised,
            host.subject == null ? booksShownOnPage(app) : const {},
          ).take(10).toList();

    if (shelf.isEmpty && books.isEmpty) return null;

    final List<Widget> rows = [];
    void gap() {
      if (rows.isNotEmpty) rows.add(const Gap(26));
    }

    final bool wide =
        kCoursesWide.on(app.remoteHere) && shelf.every((x) => x is Course);
    if (shelf.isNotEmpty && wide) {
      rows.add(
        _WideCourses(
          key: const ValueKey('learn-shelf'),
          courses: shelf.cast<Course>(),
          subject: host.subject == null,
          note: (event, what) => host.note(section, event, what),
        ),
      );
    } else if (shelf.isNotEmpty) {
      final Size box = courseBoxSize(context);
      rows.add(
        ListenableBuilder(
          key: const ValueKey('learn-shelf'),
          listenable: Listenable.merge([
            CourseProgress.instance,
            GoalProgress.instance,
          ]),
          builder: (context, _) {
            Widget tile(Object item) => SizedBox(
              width: box.width,
              child: courseTile(
                context,
                app,
                item,
                from: 'learn',
                note: (event, what) => host.note(section, event, what),
              ),
            );
            if (shelf case [final Course only]) {
              return _CourseAlone(
                course: only,
                size: box,
                cover: tile(only),
                onTap: () {
                  host.note(section, 'course opened', {'course': only.id});
                  openCourse(context, only);
                },
              );
            }
            return LearnRow(
              height: box.height,
              gap: 10,
              count: shelf.length,
              builder: (context, i) => tile(shelf[i]),
            );
          },
        ),
      );
    }
    if (books.isNotEmpty) {
      gap();
      rows
        ..add(
          _FormatHead(
            key: const ValueKey('learn-books'),
            icon: Icons.menu_book_rounded,
            title: l.learnBooksTitle,
            line: l.learnBooksLine,
            duration: l.learnBookDuration,
            onAll: () => openLibrary(context, app),
          ),
        )
        ..add(
          LearnRow(
            height: LearnBookCard.heightOf(context),
            count: books.length,
            gap: 14,
            builder: (context, i) => LearnBookCard(
              book: books[i],
              heard: BookCover.canListen(app, books[i]),
              onTap: () {
                host.note(section, 'book opened', {'book': books[i].id});
                openBookPage(context, app, books[i]);
              },
            ),
          ),
        );
    }

    return SectionFrame(
      title: section.title(host.language) ?? l.learnTitle,
      line: section.quiet
          ? null
          : section.subtitle(host.language) ?? l.learnLine,
      // The way to all of them, on a page of their own.
      trailing: shelf.isEmpty
          ? null
          : ShelfLink(
              key: const ValueKey('learn-all'),
              label: l.learnSeeAll,
              onTap: () {
                host.note(section, 'mini-courses opened', const {});
                final String? page = seeAllPage(host, section);
                page != null
                    ? host.openPage(page)
                    : openMiniCourses(context, app, subject: host.subject);
              },
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    );
  }
}

/// The courses of a shelf, wide, the next one showing; one alone takes the
/// whole row.
class _WideCourses extends StatelessWidget {
  const _WideCourses({
    super.key,
    required this.courses,
    required this.subject,
    required this.note,
  });

  final List<Course> courses;

  /// Whether each says its subject.
  final bool subject;
  final void Function(String event, Map<String, Object?> what) note;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: CourseProgress.instance,
    builder: (context, _) => LayoutBuilder(
      builder: (context, box) {
        final double room = box.maxWidth - 40;
        final double width = courses.length == 1
            ? room
            : kCourseWideRow.value.toDouble().clamp(0, room * 0.88);
        return LearnRow(
          height: CourseWide.heightFor(context, width),
          gap: 12,
          count: courses.length,
          builder: (context, i) => courseWide(
            context,
            courses[i],
            width,
            subject: subject,
            note: note,
          ),
        );
      },
    ),
  );
}

/// [course] wide, [width] across, opening its own page; [note] is told.
Widget courseWide(
  BuildContext context,
  Course course,
  double width, {
  bool subject = true,
  void Function(String event, Map<String, Object?> what)? note,
}) => SizedBox(
  width: width,
  height: CourseWide.heightFor(context, width),
  child: CourseWide(
    key: ValueKey('course-${course.id}'),
    course: course,
    subject: subject,
    onTap: () {
      note?.call('course opened', {'course': course.id});
      openCourse(context, course);
    },
  ),
);

/// The one course of a shelf, as most subjects have: what it gives and how
/// long it is stand beside its cover, where a row of covers would have the
/// next one. A cover alone left the rest of the page's width black.
class _CourseAlone extends StatelessWidget {
  const _CourseAlone({
    required this.course,
    required this.cover,
    required this.size,
    required this.onTap,
  });

  final Course course;

  /// The course's own tile, as it stands in a row, and its size.
  final Widget cover;
  final Size size;
  final VoidCallback onTap;

  static const double _gap = 20;

  /// The least width its words are set in, at the reader's text size: a
  /// small phone set to large text has the cover alone.
  static const double _least = 100;

  @override
  Widget build(BuildContext context) => Pad(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: LayoutBuilder(
      builder: (context, room) =>
          room.maxWidth - size.width - _gap <
              MediaQuery.textScalerOf(context).scale(_least)
          ? Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox(height: size.height, child: cover),
            )
          : _withWords(context, size.height),
    ),
  );

  Widget _withWords(BuildContext context, double height) => SizedBox(
    height: height,
    child: Row(
      children: [
        cover,
        const SizedBox(width: _gap),
        Expanded(
          // The cover says all of it already, to a screen reader and as a
          // button: this is more room to tap.
          child: ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: SizedBox(
                height: height,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      child: ScaledText(
                        text: course.line,
                        min: 15,
                        max: 21,
                        alignment: Alignment.bottomLeft,
                        even: true,
                        styleFor: (size) => AppText.display(
                          size: size,
                          weight: FontWeight.w600,
                          height: 1.2,
                          spacing: -0.4,
                          color: context.p.ink,
                        ),
                      ),
                    ),
                    const Gap(10),
                    Text(
                      context.l10n.learnCourseDuration(
                        course.lessons.length,
                        course.minutes,
                      ),
                      style: AppText.body(
                        size: 13.5,
                        height: 1.3,
                        color: context.p.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Mini-courses and courses in one row: each mini-course, then the course
/// that goes on from its theme (where there is one, and only once); a
/// mini-course without one is followed by one of the other courses, so the
/// two kinds alternate; what is left goes at the end.
List<Object> learnShelf(List<CardPath> minis, List<Course> courses) {
  // Ten cards of a theme are not a course: nowhere a course is offered,
  // where there are courses to offer (kCourseDecks).
  if (kCourseDecks.value == 0 && kCourses.isNotEmpty) minis = const [];
  final Set<String> used = {};
  final List<Course> rest = [...courses];
  final List<Object> out = [];
  // Those that lead to a course first, so the journey shows at once.
  minis = [
    ...minis.where((m) => courseForTheme(m.genre.id) != null),
    ...minis.where((m) => courseForTheme(m.genre.id) == null),
  ];
  final Set<String> paired = {
    for (final CardPath m in minis) ?courseForTheme(m.genre.id)?.id,
  };
  rest.removeWhere((c) => paired.contains(c.id));
  for (final CardPath m in minis) {
    out.add(m);
    final Course? next = courseForTheme(m.genre.id);
    if (next != null && used.add(next.id)) {
      out.add(next);
      continue;
    }
    while (rest.isNotEmpty) {
      final Course c = rest.removeAt(0);
      if (used.add(c.id)) {
        out.add(c);
        break;
      }
    }
  }
  for (final Course c in rest) {
    if (used.add(c.id)) out.add(c);
  }
  return out;
}

/// A horizontal row at the page's gutter.
class LearnRow extends StatelessWidget {
  const LearnRow({
    super.key,
    this.height,
    required this.count,
    required this.builder,
    this.gap = 12,
  });

  /// How tall the row stands; null for as tall as its tallest card, so
  /// short names leave no hole under them.
  final double? height;
  final int count;
  final double gap;
  final IndexedWidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    if (height == null) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: margins(context, const EdgeInsets.symmetric(horizontal: 20)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < count; i++) ...[
              if (i > 0) SizedBox(width: gap),
              builder(context, i),
            ],
          ],
        ),
      );
    }
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: margins(context, const EdgeInsets.symmetric(horizontal: 20)),
        itemCount: count,
        separatorBuilder: (_, _) => SizedBox(width: gap),
        itemBuilder: builder,
      ),
    );
  }
}

/// A format's head: its mark, its name, how long it takes, and the way to
/// all of them.
class _FormatHead extends StatelessWidget {
  const _FormatHead({
    super.key,
    required this.icon,
    required this.title,
    required this.line,
    required this.duration,
    this.onAll,
  });

  final IconData icon;
  final String title;
  final String line;
  final String duration;
  final VoidCallback? onAll;

  @override
  Widget build(BuildContext context) {
    // Set as every shelf's head (ShelfFrame): the name, the way to all of
    // them level with it, the line under both. How long a book takes is
    // in its line and on each cover, so the head carries no chip of its own.
    return Pad(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: AppText.body(
                      size: 19,
                      weight: FontWeight.w700,
                      height: 1.15,
                      spacing: -0.45,
                      color: context.p.ink,
                    ),
                  ),
                ),
              ),
              if (onAll != null) ...[
                const Gap.across(12),
                ShelfLink(label: context.l10n.learnSeeAll, onTap: onAll!),
              ],
            ],
          ),
          const Gap(4),
          Text(
            line,
            style: AppText.body(
              size: 13,
              height: 1.3,
              color: context.p.ink.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small frosted chip: the time a thing takes, a level.
class GlassChip extends StatelessWidget {
  const GlassChip({
    super.key,
    required this.label,
    required this.ink,
    this.icon,
    this.strong = false,
  });

  final String label;
  final Color ink;
  final IconData? icon;

  /// A brighter fill, for a chip on a subject's colour.
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: rounded(99),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: margins(
            context,
            const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
          ),
          decoration: BoxDecoration(
            borderRadius: rounded(99),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: strong ? 0.34 : 0.10),
                Colors.white.withValues(alpha: strong ? 0.16 : 0.03),
              ],
            ),
            border: Border.all(
              color: (strong ? Colors.white : ink).withValues(
                alpha: strong ? 0.45 : 0.16,
              ),
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 11, color: ink.withValues(alpha: 0.85)),
                const Gap.across(4),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.label(
                    size: 12,
                    weight: FontWeight.w700,
                    spacing: 0.2,
                    color: ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One theme in ten cards, in the box every course comes in.
class MiniCourseTile extends StatelessWidget {
  const MiniCourseTile({
    super.key,
    required this.path,
    required this.read,
    required this.onTap,
  });

  final CardPath path;
  final int read;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final TopicStyle style = kTopics[path.topicKey]!;
    final String title = l.themeOf(path.genre);
    return CourseBox(
      key: ValueKey('path-${path.genre.id}'),
      title: title,
      color: style.color,
      seed: courseSeed(path),
      shape: 1,
      object: SubjectObject(subject: style.name, ink: Colors.white),
      progress: read == 0 ? null : read / path.cards.length,
      done: read >= path.cards.length,
      label: [title, l.learnLevel(path.part), l.learnMiniDuration].join(', '),
      onTap: onTap,
    );
  }
}

/// One course of lessons, in the same box.
class LearnCourseCard extends StatelessWidget {
  const LearnCourseCard({super.key, required this.course, required this.onTap});

  final Course course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final List<Lesson> all = course.lessons;
    final int done = CourseProgress.instance.doneIn(all.map((x) => x.id));
    return CourseBox(
      key: ValueKey('course-${course.id}'),
      title: course.title,
      color: course.color,
      seed: course.id,
      shape: 1,
      object: CourseObject(course: course),
      progress: done == 0 ? null : done / all.length,
      done: done == all.length,
      label: [
        course.title,
        l.learnCourseDuration(all.length, course.minutes),
      ].join(', '),
      onTap: onTap,
    );
  }
}

/// Whether ten cards of a theme, and the courses of cards with a goal, stand
/// with the courses (`courses.decks`: 1 they do, 0 only the courses of
/// lessons).
const RemoteNumber kCourseDecks = RemoteNumber(
  'courses.decks',
  fallback: 0,
  min: 0,
  max: 1,
);

/// From how many courses the page of all of them has its subjects over it,
/// to choose one (`courses.filters`).
const RemoteNumber kCoursesFilters = RemoteNumber(
  'courses.filters',
  fallback: 2,
  min: 2,
  max: 200,
);

/// From how many courses the page of all of them has them by subject, a row
/// each, the reader's own subjects first (`courses.bySubject`); under it, one
/// after the other. Narrowed to a subject they always stand one after the
/// other.
const RemoteNumber kCoursesBySubject = RemoteNumber(
  'courses.bySubject',
  fallback: 12,
  min: 2,
  max: 400,
);

/// How many days Explore's shelf of courses keeps its order before another
/// subject leads it (`courses.turnDays`); 0, it never turns.
const RemoteNumber kCoursesTurn = RemoteNumber(
  'courses.turnDays',
  fallback: 7,
  min: 0,
  max: 60,
);

/// Every course there is for this reader, in the order they are offered: the
/// one under way, then those with a goal, then lessons, then the best themes
/// (kBestThemes), those that train what the reader wants to learn first,
/// turning weekly; what is finished last. [every] for the page of all of
/// them, and for a subject's: the other themes too, after the best. [first]
/// names the courses the document puts before the others.
List<Object> courseShelf(
  AppState app, {
  String? subject,
  bool every = false,
  int? limit,
  List<String> first = const [],
}) {
  final String? key = subject == null
      ? null
      : (topicKeyForName(subject) ?? subject);
  final List<String> best = kBestThemes;
  final Set<String> mine = {
    for (final Skill s in learnSkillsOf(app)) ...s.genres,
  };
  int read(CardPath m) =>
      m.cards.where((Pill c) => app.seenIds.contains(c.id)).length;
  int rank(CardPath m) => read(m) >= m.cards.length
      ? 3
      : !best.contains(m.genre.id)
      ? 2
      : mine.contains(m.genre.id)
      ? 0
      : 1;
  // Ten cards of a theme are not a course (owner, 24 December 2026): they
  // stand with the courses only where the document says so, or where there is
  // no course at all.
  final bool decks = kCourseDecks.value == 1 || kCourses.isEmpty;
  final List<CardPath> minis = [
    for (final CardPath m in pathsOf(
      PillBank.live,
      today: app.today,
      subject: subject,
      limit: 400,
      read: app.seenIds,
    ))
      if (decks && (every || key != null || rank(m) < 2)) m,
  ];
  final List<GoalPath> goals = decks ? goalsFor(topicKey: key) : const [];
  // The course under way leads, what is finished waits at the end.
  int stage(Course c) {
    final int n = CourseProgress.instance.doneIn(c.lessons.map((x) => x.id));
    return n == 0
        ? 1
        : n < c.lessons.length
        ? 0
        : 2;
  }

  // On Explore the course under way stands in Continue, at the top of the
  // page: here its place goes to something new, and it waits after the best.
  final bool shelf = key == null && !every;
  // The reader's own subjects first. The shelf turns, so each subject leads
  // it in time, and with another of its courses; the page of all of them
  // keeps its order, and leaves none out.
  final int days = kCoursesTurn.value;
  final Set<Course> courses = {
    for (final String id in first)
      if (courseById(id) case final Course c
          when key == null || c.subject.key == key)
        c,
    ...key != null
        ? coursesOf(key)
        : every
        ? shelfCourses(most: null, mine: app.pickedTopics)
        : shelfCourses(
            mine: app.pickedTopics,
            turn: days == 0 ? 0 : dayOrdinal(app.today) ~/ days,
          ),
  };
  final List<Course> lessons = [
    for (final int s
        in shelf && kContinueCourses.value > 0
            ? const [1, 0, 2]
            : const [0, 1, 2])
      for (final Course c in courses)
        if (stage(c) == s) c,
  ];
  bool reached(GoalPath g) => GoalProgress.instance.of(g.id).reached;
  final Set<GoalPath> going = {
    if (shelf) ...goalsUnderWay().take(kContinueCourses.value),
  };
  final List<Object> out = [
    for (final GoalPath g in goals)
      if (!reached(g) && !going.contains(g)) g,
    ...lessons,
    for (int r = 0; r < 3; r++)
      for (final CardPath m in minis)
        if (rank(m) == r) m,
    for (final GoalPath g in going)
      if (!reached(g)) g,
    for (final GoalPath g in goals)
      if (reached(g)) g,
    for (final CardPath m in minis)
      if (rank(m) == 3) m,
  ];
  return limit == null ? out : out.take(limit).toList();
}

/// One of [courseShelf], in its box, opening what it is. [from] says where
/// it was met; [note] is told what was opened.
Widget courseTile(
  BuildContext context,
  AppState app,
  Object item, {
  required String from,
  void Function(String event, Map<String, Object?> what)? note,
}) {
  switch (item) {
    case final GoalPath g:
      return GoalTile(
        key: ValueKey('goal-${g.id}'),
        goal: g,
        onTap: () => GoalScreen.open(context, app, g, from: from),
      );
    case final Course c:
      return LearnCourseCard(
        course: c,
        onTap: () {
          note?.call('course opened', {'course': c.id});
          openCourse(context, c);
        },
      );
    default:
      final CardPath path = item as CardPath;
      return MiniCourseTile(
        path: path,
        read: path.cards.where((c) => app.seenIds.contains(c.id)).length,
        onTap: () {
          note?.call('mini-course opened', {
            'genre': path.genre.id,
            'level': path.part,
          });
          CardPathScreen.open(context, app, path, from: from);
        },
      );
  }
}

/// One book: its cover, its title, and its fifteen minutes.
class LearnBookCard extends StatelessWidget {
  const LearnBookCard({
    super.key,
    required this.book,
    required this.onTap,
    this.heard = false,
  });

  final CardBook book;
  final VoidCallback onTap;

  /// Whether it can be heard ([BookCover.canListen]): headphones on its
  /// chip only then, so the chip and the book's Listen agree.
  final bool heard;

  static const double width = 108;

  /// The cover, and under it two lines of title, the author and the minutes,
  /// at the reader's text size.
  static double heightOf(BuildContext context) =>
      width * 1.5 + MediaQuery.textScalerOf(context).scale(80);

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final SummaryRef? ref = PillBank.summaryOf(book.id);
    final bool summary = ref != null;
    return Semantics(
      button: true,
      label: '${book.book.title}, ${l.learnBookDuration}',
      child: GestureDetector(
        key: ValueKey('learn-book-${book.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCover(book: book, width: width, listenMark: heard),
              const Gap(8),
              ExcludeSemantics(
                child: Text(
                  book.book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(
                    size: 13,
                    weight: FontWeight.w700,
                    height: 1.2,
                    color: p.ink,
                  ),
                ),
              ),
              const Gap(2),
              ExcludeSemantics(
                child: Text(
                  book.book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(size: 12, color: p.inkMuted),
                ),
              ),
              // Under it, never over the cover's own words.
              if (summary) ...[
                const Gap(3),
                ExcludeSemantics(
                  child: Row(
                    children: [
                      Text(
                        l.bookMinutes(ref.minutes),
                        style: AppText.body(size: 12, color: p.inkMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Every mini-course on a page of its own, two across: what Learn's "See
/// all" opens where there is no course to go to.
void openMiniCourses(BuildContext context, AppState app, {String? subject}) {
  Navigator.of(context).push(
    AstuteRoute<void>(
      builder: (_) => MiniCoursesScreen(app: app, subject: subject),
    ),
  );
}

/// Every course on one page: its name, the subjects to choose one by, and
/// the courses under them, wide, one to a row (two on a tablet). Where the
/// wide ones are off, or themes stand with the courses ([kCourseDecks]),
/// their covers two across, as they were.
class MiniCoursesScreen extends StatefulWidget implements NamedScreen {
  const MiniCoursesScreen({super.key, required this.app, this.subject});

  final AppState app;
  final String? subject;

  @override
  String get screenName => 'mini courses';

  @override
  State<MiniCoursesScreen> createState() => _MiniCoursesScreenState();
}

class _MiniCoursesScreenState extends State<MiniCoursesScreen> {
  /// The subject the page is narrowed to by its chips, by name.
  String? _picked;
  final ScrollController _scroll = ScrollController();

  AppState get app => widget.app;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Narrows the page to the subject [name], or widens it to them all, and
  /// starts it from its first course wherever it was.
  void _pick(String? name) {
    setState(() => _picked = name);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// The courses of the subject [name] in one row, under its name: the way
  /// to them alone beside it, where there are more than one. They open on a
  /// page of their own, so the way back leads here, to the same row.
  Widget _row(BuildContext context, String name, List<Course> own) {
    final l = context.l10n;
    return Pad(
      padding: const EdgeInsets.only(bottom: 30),
      child: SectionFrame(
        key: ValueKey('courses-of-$name'),
        title: l.subjectOf(name),
        trailing: own.length == 1
            ? null
            : ShelfLink(
                key: ValueKey('courses-all-of-$name'),
                label: l.learnSeeAll,
                onTap: () => openMiniCourses(context, app, subject: name),
              ),
        child: _WideCourses(
          courses: own,
          subject: false,
          note: Analytics.capture,
        ),
      ),
    );
  }

  static String? _nameOf(Object item) => kTopics[_topicOf(item)]?.name;

  static String _topicOf(Object item) => switch (item) {
    final GoalPath g => g.topicKey,
    final Course c => c.subject.key,
    _ => (item as CardPath).topicKey,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return Scaffold(
      backgroundColor: p.surface,
      body: ListenableBuilder(
        listenable: Listenable.merge([
          app,
          CourseProgress.instance,
          GoalProgress.instance,
        ]),
        builder: (context, _) {
          final List<Object> every = courseShelf(
            app,
            subject: widget.subject,
            every: true,
          );
          // A subject with none of its own shows them all.
          if (every.isEmpty && widget.subject != null) {
            every.addAll(courseShelf(app, every: true));
          }
          // The subjects there is something of, in the order they stand
          // under them: the reader's own first.
          final List<String> subjects = widget.subject != null
              ? const []
              : [for (final Object i in every) ?_nameOf(i)].toSet().toList();
          final String? only = subjects.contains(_picked) ? _picked : null;
          final List<Object> items = [
            for (final Object i in every)
              if (only == null || kTopics[_topicOf(i)]?.name == only) i,
          ];
          final bool wide =
              kCoursesWide.on(app.remoteHere) &&
              items.every((x) => x is Course);
          // Many of them stand by subject, a row each, in the order they are
          // offered: the subject of the one under way leads.
          final Map<String, List<Course>> bySubject = {};
          if (wide &&
              only == null &&
              subjects.length > 1 &&
              items.length >= kCoursesBySubject.value) {
            for (final Course c in items.cast<Course>()) {
              (bySubject[c.subject.name] ??= []).add(c);
            }
          }
          final String? named = kTopics[widget.subject]?.name ?? widget.subject;
          // Whose they are where the page is one subject's: said once over
          // them, by its name or by its chip, and not again on each.
          final String? of = every.every((i) => _nameOf(i) == named)
              ? named
              : null;
          return LayoutBuilder(
            builder: (context, box) {
              const double side = 20;
              final double gap = wide ? 14 : 10;
              final double scale =
                  MediaQuery.textScalerOf(context).scale(10) / 10;
              final int across =
                  (box.maxWidth >= 600 ? 4 : 2) ~/ (wide ? 2 : 1);
              final double width =
                  (box.maxWidth - side * 2 - gap * (across - 1)) / across;
              final int rows = bySubject.isNotEmpty
                  ? bySubject.length
                  : (items.length + across - 1) ~/ across;
              final List<Widget> head = [
                // A subject's own page of them says whose they are.
                if (of != null) ...[
                  Row(
                    children: [
                      SubjectIcon(
                        subject: of,
                        size: 17,
                        ink: legibleOn(
                          kTopics[topicKeyForName(of)]?.color ?? p.ink,
                          p.surface,
                        ),
                      ),
                      const Gap.across(8),
                      Text(
                        l.subjectOf(of),
                        style: AppText.body(
                          size: 14,
                          weight: FontWeight.w600,
                          color: p.inkMuted,
                        ),
                      ),
                    ],
                  ),
                  const Gap(8),
                ],
                Text(
                  l.goalsTitle,
                  style: AppText.display(
                    size: 34,
                    weight: FontWeight.w600,
                    height: 1.05,
                    spacing: -1,
                    color: p.ink,
                  ),
                ),
                const Gap(14),
                if (subjects.length > 1 &&
                    every.length >= kCoursesFilters.value)
                  SubjectChips(subjects: subjects, picked: only, onPick: _pick),
              ];
              final List<String> names = [...bySubject.keys];
              return BackHeaderPage(
                header: Row(
                  children: [
                    BackCircle(onPressed: () => Navigator.of(context).pop()),
                  ],
                ),
                builder: (context, top) => ListView.builder(
                  key: const ValueKey('mini-courses-all'),
                  controller: _scroll,
                  padding: margins(
                    context,
                    EdgeInsets.fromLTRB(
                      names.isEmpty ? side : 0,
                      top + 14,
                      names.isEmpty ? side : 0,
                      MediaQuery.paddingOf(context).bottom + 24,
                    ),
                  ),
                  itemCount: rows + head.length,
                  itemBuilder: (context, at) {
                    if (at < head.length) {
                      return names.isEmpty
                          ? head[at]
                          : Pad(
                              padding: const EdgeInsets.symmetric(
                                horizontal: side,
                              ),
                              child: head[at],
                            );
                    }
                    if (names.isNotEmpty) {
                      final String name = names[at - head.length];
                      return _row(context, name, bySubject[name]!);
                    }
                    final int first = (at - head.length) * across;
                    return Pad(
                      padding: EdgeInsets.only(bottom: wide ? gap : gap + 6),
                      child: SizedBox(
                        height: wide
                            ? CourseWide.heightFor(context, width)
                            : width * 100 / kCourseWide.value * scale,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (int c = 0; c < across; c++) ...[
                              if (c > 0) SizedBox(width: gap),
                              SizedBox(
                                width: width,
                                child: first + c >= items.length
                                    ? null
                                    : wide
                                    ? courseWide(
                                        context,
                                        items[first + c] as Course,
                                        width,
                                        subject: of == null && only == null,
                                        note: Analytics.capture,
                                      )
                                    : courseTile(
                                        context,
                                        app,
                                        items[first + c],
                                        from: 'learn all',
                                        note: Analytics.capture,
                                      ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
