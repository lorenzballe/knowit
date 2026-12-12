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

import '../../../courses/course_progress.dart';
import '../../../courses/courses.dart';
import '../../../courses/courses_screen.dart';
import '../../../courses/cover.dart';
import '../../../courses/theme_course.dart';
import '../../../data/books.dart';
import '../../../data/genre_names.dart';
import '../../../data/pill_bank.dart';
import '../../../data/topics.dart';
import '../../../l10n/l10n.dart';
import '../../../screens/card_path_screen.dart';
import '../../../state/app_state.dart';
import '../../../theme.dart';
import '../../explore_block.dart';
import 'books_block.dart' show BookCover, openBookPage, openLibrary;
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

    final List<CardPath> minis = pathsOf(
      PillBank.live,
      today: app.today,
      subject: host.subject,
      limit: section.limit ?? 8,
      read: app.seenIds,
    );

    final String? key = host.subject == null
        ? null
        : (topicKeyForName(host.subject!) ?? host.subject);
    final List<Course> courses = key == null
        ? [for (int i = 0; i < kCourses.length; i += 3) kCourses[i]]
        : coursesOf(key);

    final List<CardBook> allBooks = booksOf(
      PillBank.live,
      today: app.today,
      subject: host.subject,
    );
    final List<CardBook> summarised = [
      for (final CardBook b in allBooks)
        if (PillBank.summaryOf(b.id) != null) b,
    ];
    final List<CardBook> books = (summarised.isEmpty ? allBooks : summarised)
        .take(10)
        .toList();
    final String? weekly = bookOfTheWeek(PillBank.live, app.today);

    if (minis.isEmpty && courses.isEmpty && books.isEmpty) return null;

    final List<Widget> rows = [];
    void gap() {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 26));
    }

    // One shelf of mini-courses and courses together, as a journey: each
    // mini-course (a free taste) followed by the course that goes on from
    // it; a mini-course without one alternates with the other courses, so
    // both kinds show in the first screen width.
    final List<Object> shelf = learnShelf(minis, courses);
    if (shelf.isNotEmpty) {
      rows.add(
        ListenableBuilder(
          key: const ValueKey('learn-shelf'),
          listenable: CourseProgress.instance,
          builder: (context, _) => _Row(
            height: MiniCourseTile.heightFor(context),
            gap: 12,
            count: shelf.length,
            builder: (context, i) {
              final Object item = shelf[i];
              if (item is Course) {
                return _CourseCard(
                  course: item,
                  onTap: () {
                    host.note(section, 'course opened', {'course': item.id});
                    openCourse(context, item);
                  },
                );
              }
              final CardPath path = item as CardPath;
              return MiniCourseTile(
                path: path,
                read: path.cards
                    .where((c) => app.seenIds.contains(c.id))
                    .length,
                locked: !app.isPlus,
                onTap: () {
                  host.note(section, 'mini-course opened', {
                    'genre': path.genre.id,
                    'level': path.part,
                  });
                  CardPathScreen.open(context, app, path, from: 'learn');
                },
              );
            },
          ),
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
            onAll: () => openLibrary(context, app, weekly: weekly),
          ),
        )
        ..add(
          _Row(
            height: _BookCard.height,
            count: books.length,
            gap: 14,
            builder: (context, i) => _BookCard(
              book: books[i],
              onTap: () {
                host.note(section, 'book opened', {'book': books[i].id});
                openBookPage(context, app, books[i], weekly: weekly);
              },
            ),
          ),
        );
    }

    return SectionFrame(
      title: section.title(host.language) ?? l.learnTitle,
      line: section.subtitle(host.language) ?? l.learnLine,
      // The way to every course, as the books' row has to the library.
      trailing: shelf.isEmpty
          ? null
          : IconButton(
              key: const ValueKey('learn-all'),
              tooltip: l.learnSeeAll,
              onPressed: () {
                host.note(section, 'courses opened', const {});
                openCourses(context, subject: key);
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 40, height: 28),
              icon: Icon(
                Icons.arrow_forward_rounded,
                size: 20,
                color: context.p.inkMuted,
              ),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    );
  }
}

/// Mini-courses and courses in one row: each mini-course, then the course
/// that goes on from its theme (where there is one, and only once); a
/// mini-course without one is followed by one of the other courses, so the
/// two kinds alternate; what is left goes at the end.
List<Object> learnShelf(List<CardPath> minis, List<Course> courses) {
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
class _Row extends StatelessWidget {
  const _Row({
    required this.height,
    required this.count,
    required this.builder,
    this.gap = 12,
  });

  final double height;
  final int count;
  final double gap;
  final IndexedWidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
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
    final Palette p = context.p;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 12, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            margin: const EdgeInsets.only(top: 1),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.ink.withValues(alpha: 0.07),
              border: Border.all(color: p.ink.withValues(alpha: 0.12)),
            ),
            child: Icon(icon, size: 18, color: p.ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: AppText.display(
                          size: 20,
                          weight: FontWeight.w600,
                          spacing: -0.4,
                          color: p.ink,
                        ),
                      ),
                    ),
                    GlassChip(
                      label: duration,
                      ink: p.ink,
                      icon: Icons.schedule_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  line,
                  style: AppText.body(size: 13, height: 1.3, color: p.inkMuted),
                ),
              ],
            ),
          ),
          if (onAll != null)
            IconButton(
              tooltip: context.l10n.learnSeeAll,
              onPressed: onAll,
              visualDensity: VisualDensity.compact,
              icon: Icon(
                Icons.arrow_forward_rounded,
                size: 20,
                color: p.inkMuted,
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
      borderRadius: BorderRadius.circular(99),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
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
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.label(
                    size: 10.5,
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

/// The words under a cover on a shelf: a line of 13 and one of 11.5, at the
/// reader's text size, with the bar and the room round them.
double _footHeight(BuildContext context) {
  final TextScaler t = MediaQuery.textScalerOf(context);
  return (10 + 4 + 8 + t.scale(12.5) * 1.3 + 4).ceilToDouble();
}

/// One mini-course, as a book on a shelf: a drawn cover with its theme on
/// it and "Mini-course · 10 cards" in its corner; under it, its ten steps,
/// its level, and whether it leads to a course or is locked.
class MiniCourseTile extends StatelessWidget {
  const MiniCourseTile({
    super.key,
    required this.path,
    required this.read,
    required this.locked,
    required this.onTap,
  });

  final CardPath path;
  final int read;
  final bool locked;
  final VoidCallback onTap;

  static const double width = 138;
  static const double aspect = 1.3;
  static const double coverHeight = width * aspect;

  static double heightFor(BuildContext context) =>
      coverHeight + _footHeight(context);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final TopicStyle style = kTopics[path.topicKey]!;
    final bool course = courseForTheme(path.genre.id) != null;
    final Color tint = p.isDark
        ? style.color
        : Color.lerp(style.color, p.ink, 0.35)!;
    return Semantics(
      button: true,
      label: [
        l.learnMiniKicker,
        l.themeOf(path.genre),
        l.learnLevel(path.part),
        l.learnMiniDuration,
        if (locked) l.pathFree(kPathFree),
      ].join(', '),
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('path-${path.genre.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShelfCover(
                spec: miniCourseCover(context, path),
                width: width,
                aspect: MiniCourseTile.aspect,
                label: l.coverMiniLabel(path.cards.length),
                labelIcon: Icons.bolt_rounded,
              ),
              const SizedBox(height: 10),
              // Ten steps, the read ones filled: the mini-course at a glance.
              Row(
                children: [
                  for (int i = 0; i < path.cards.length; i++) ...[
                    if (i > 0) const SizedBox(width: 2.5),
                    Expanded(
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: i < read
                              ? tint
                              : p.ink.withValues(
                                  alpha: locked && i >= kPathFree ? 0.07 : 0.16,
                                ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.learnLevel(path.part),
                      key: ValueKey('level-${path.genre.id}'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 12.5,
                        weight: FontWeight.w700,
                        height: 1.3,
                        color: p.inkMuted,
                      ),
                    ),
                  ),
                  if (course)
                    Icon(Icons.school_rounded, size: 14, color: p.inkMuted),
                  if (locked) ...[
                    const SizedBox(width: 4),
                    Icon(Icons.lock_rounded, size: 13, color: p.inkMuted),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One course, as a book on a shelf: its drawn cover with "Course" in the
/// corner; under it how far, and its lessons and minutes.
class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, required this.onTap});

  final Course course;
  final VoidCallback onTap;

  static const double width = MiniCourseTile.width;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final List<Lesson> all = course.lessons;
    final int done = CourseProgress.instance.doneIn(all.map((x) => x.id));
    return Semantics(
      button: true,
      label: [
        l.coverCourseLabel,
        course.title,
        l.learnCourseDuration(all.length, course.minutes),
      ].join(', '),
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('course-${course.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShelfCover(
                spec: CoverSpec.of(
                  course,
                  eyebrow: l.subjectName(course.subject.key),
                ),
                width: width,
                aspect: MiniCourseTile.aspect,
                label: l.coverCourseLabel,
                labelIcon: Icons.headphones_rounded,
              ),
              const SizedBox(height: 10),
              // How far, once begun; before, the room it will take.
              if (done == 0)
                const SizedBox(height: 4)
              else
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: done / all.length,
                    minHeight: 4,
                    color: p.isDark
                        ? course.color
                        : Color.lerp(course.color, p.ink, 0.35),
                    backgroundColor: p.ink.withValues(alpha: 0.12),
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                l.learnCourseDuration(all.length, course.minutes),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  size: 12.5,
                  weight: FontWeight.w700,
                  height: 1.3,
                  color: p.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One book: its cover, its title, and its fifteen minutes.
class _BookCard extends StatelessWidget {
  const _BookCard({required this.book, required this.onTap});

  final CardBook book;
  final VoidCallback onTap;

  static const double width = 108;
  static const double height = width * 1.5 + 66;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final bool summary = PillBank.summaryOf(book.id) != null;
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
              Stack(
                children: [
                  BookCover(book: book, width: width),
                  if (summary)
                    Positioned(
                      left: 6,
                      bottom: 6,
                      child: GlassChip(
                        label: '15′',
                        ink: Colors.white,
                        icon: Icons.headphones_rounded,
                        strong: true,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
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
              const SizedBox(height: 2),
              ExcludeSemantics(
                child: Text(
                  book.book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(size: 11.5, color: p.inkMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
