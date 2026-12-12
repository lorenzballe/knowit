/// Learn (Italian "Impara"): one section, three formats, each saying how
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
import '../../../widgets/subject_icon.dart';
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

    if (minis.isNotEmpty) {
      gap();
      rows
        ..add(
          _FormatHead(
            key: const ValueKey('learn-mini'),
            icon: Icons.bolt_rounded,
            title: l.learnMiniTitle,
            line: l.learnMiniLine,
            duration: l.learnMiniDuration,
          ),
        )
        ..add(
          _Row(
            height: MiniCourseTile.height,
            count: minis.length,
            builder: (context, i) => MiniCourseTile(
              path: minis[i],
              read: minis[i].cards
                  .where((p) => app.seenIds.contains(p.id))
                  .length,
              locked: !app.isPlus,
              onTap: () {
                host.note(section, 'mini-course opened', {
                  'genre': minis[i].genre.id,
                  'level': minis[i].part,
                });
                CardPathScreen.open(context, app, minis[i], from: 'learn');
              },
            ),
          ),
        );
    }
    if (courses.isNotEmpty) {
      gap();
      rows
        ..add(
          _FormatHead(
            key: const ValueKey('learn-courses'),
            icon: Icons.headphones_rounded,
            title: l.learnCoursesTitle,
            line: l.learnCoursesLine,
            duration: l.learnCourseDuration(
              courses.first.lessons.length,
              courses.first.minutes,
            ),
            onAll: () {
              host.note(section, 'courses opened', const {});
              openCourses(context, subject: key);
            },
          ),
        )
        ..add(
          ListenableBuilder(
            listenable: CourseProgress.instance,
            builder: (context, _) => _Row(
              height: _CourseCard.height,
              count: courses.length,
              builder: (context, i) => _CourseCard(
                course: courses[i],
                onTap: () {
                  host.note(section, 'course opened', {
                    'course': courses[i].id,
                  });
                  openCourse(context, courses[i]);
                },
              ),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    );
  }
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

/// One mini-course: its subject's colour and mark, its level, its name, how
/// long it takes, its ten, and how far the reader has gone in it.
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

  static const double height = 214;
  static const double width = 172;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final TopicStyle style = kTopics[path.topicKey]!;
    final Color ink = style.ink;
    final bool course = courseForTheme(path.genre.id) != null;
    final String theme = l.themeOf(path.genre);
    // A long word is set smaller rather than broken in two.
    final int longest = theme
        .split(' ')
        .fold(0, (int m, String w) => w.length > m ? w.length : m);
    return Semantics(
      button: true,
      label: [
        l.learnMiniKicker,
        l.themeOf(path.genre),
        l.learnLevel(path.part),
        l.learnMiniDuration,
        if (locked) l.pathFree(kPathFree),
      ].join(', '),
      child: GestureDetector(
        key: ValueKey('path-${path.genre.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: width,
          height: height,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(style.color, Colors.white, 0.10)!,
                style.color,
                Color.lerp(style.color, Colors.black, 0.10)!,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: style.color.withValues(alpha: 0.28),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SubjectIcon(subject: style.name, size: 18, ink: ink),
                  const Spacer(),
                  GlassChip(
                    key: ValueKey('level-${path.genre.id}'),
                    label: l.learnLevel(path.part),
                    ink: ink,
                    strong: true,
                  ),
                ],
              ),
              const Spacer(),
              Text(
                theme,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppText.display(
                  size: longest > 11 ? 16 : (longest > 9 ? 18 : 20),
                  weight: FontWeight.w700,
                  height: 1.06,
                  spacing: -0.4,
                  color: ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l.subjectOf(style.name).toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.label(
                  size: 9.5,
                  weight: FontWeight.w700,
                  spacing: 1.1,
                  color: ink.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: GlassChip(
                        label: l.learnMiniDuration,
                        ink: ink,
                        strong: true,
                      ),
                    ),
                  ),
                  if (course)
                    Icon(
                      Icons.school_rounded,
                      size: 15,
                      color: ink.withValues(alpha: 0.75),
                    ),
                  if (locked) ...[
                    const SizedBox(width: 4),
                    Icon(
                      Icons.lock_rounded,
                      size: 14,
                      color: ink.withValues(alpha: 0.7),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              // Ten steps, the read ones filled: the mini-course at a glance.
              ExcludeSemantics(
                child: Row(
                  children: [
                    for (int i = 0; i < path.cards.length; i++) ...[
                      if (i > 0) const SizedBox(width: 3),
                      Expanded(
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: ink.withValues(
                              alpha: i < read
                                  ? 0.9
                                  : locked && i >= kPathFree
                                  ? 0.12
                                  : 0.24,
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ],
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

/// One course: its cover, its subject, its name, how long, how far.
class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, required this.onTap});

  final Course course;
  final VoidCallback onTap;

  static const double height = 132;
  static const double width = 286;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final List<Lesson> all = course.lessons;
    final int done = CourseProgress.instance.doneIn(all.map((x) => x.id));
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('course-${course.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: width,
          height: height,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [course.color.withValues(alpha: 0.16), p.surfaceRaised],
            ),
            border: Border.all(color: course.color.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: CourseCover(
                  spec: CoverSpec.of(course),
                  size: 106,
                  radius: 14,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.subjectName(course.subject.key).toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.label(
                        size: 10,
                        weight: FontWeight.w700,
                        // The subject's own colour by night; on paper a
                        // pale subject (yellow) would not read.
                        color: Theme.of(context).brightness == Brightness.dark
                            ? course.color
                            : Color.lerp(course.color, p.ink, 0.55),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      course.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(
                        size: 17,
                        height: 1.1,
                        spacing: -0.3,
                        color: p.ink,
                      ),
                    ),
                    const Spacer(),
                    GlassChip(
                      label: l.learnCourseDuration(all.length, course.minutes),
                      ink: p.ink,
                    ),
                    if (done > 0) ...[
                      const SizedBox(height: 7),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: done / all.length,
                          minHeight: 4,
                          color: course.color,
                          backgroundColor: p.ink.withValues(alpha: 0.1),
                        ),
                      ),
                    ],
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
