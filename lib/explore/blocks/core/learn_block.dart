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
import '../../../data/learn_for.dart';
import '../../../data/genre_names.dart';
import '../../../data/pill_bank.dart';
import '../../../models/book_summary.dart' show SummaryRef;
import '../../../data/topics.dart';
import '../../../l10n/l10n.dart';
import '../../../remote/knobs.dart';
import '../../../screens/card_path_screen.dart';
import '../../../state/app_state.dart';
import '../../../theme.dart';
import '../../../analytics.dart';
import '../../../widgets/quick_return.dart' show BackHeaderPage;
import '../../../widgets/ui.dart' show BackCircle;
import '../../explore_block.dart';
import 'books_block.dart'
    show BookCover, SubjectChips, openBookPage, openLibrary;
import '../../../widgets/explore/first_shelves.dart' show ShelfLink;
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
    final List<Course> courses = key == null ? shelfCourses() : coursesOf(key);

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
          builder: (context, _) => LearnRow(
            height: MiniCourseTile.heightFor(context),
            gap: 12,
            count: shelf.length,
            builder: (context, i) {
              final Object item = shelf[i];
              if (item is Course) {
                return LearnCourseCard(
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
          LearnRow(
            height: LearnBookCard.height,
            count: books.length,
            gap: 14,
            builder: (context, i) => LearnBookCard(
              book: books[i],
              heard: BookCover.canListen(app, books[i]),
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
      // The way to every course, as the books' row has to the library; none
      // while there is no course to go to.
      // Always a way to all of it (owner, 20 December 2026: a Learn of
      // mini-courses alone had none): the courses where there are any, or
      // every mini-course on a page of their own.
      trailing: courses.isEmpty && minis.isEmpty
          ? null
          : ShelfLink(
              key: const ValueKey('learn-all'),
              label: l.learnSeeAll,
              onTap: () {
                if (courses.isEmpty || MiniCoursesScreen.kMerged.value == 1) {
                  host.note(section, 'mini-courses opened', const {});
                  openMiniCourses(context, app, subject: host.subject);
                  return;
                }
                host.note(section, 'courses opened', const {});
                openCourses(context, subject: key);
              },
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
        padding: const EdgeInsets.symmetric(horizontal: 20),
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
    // Set as every shelf's head (ShelfFrame): the name, the way to all of
    // them level with it, the line under both. How long a book takes is
    // in its line and on each cover, so the head carries no chip of its own.
    return Padding(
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
                const SizedBox(width: 12),
                ShelfLink(label: context.l10n.learnSeeAll, onTap: onAll!),
              ],
            ],
          ),
          const SizedBox(height: 4),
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

  /// Whether a mini-course not paid for carries a lock under its cover
  /// (1) or not (0). Its first cards are free whoever reads, and a shelf of
  /// locks reads as a row of shut doors (owner, 21 December 2026): the
  /// lock stays inside, on the cards it does shut.
  static const RemoteNumber kCoverLock = RemoteNumber(
    'learn.coverLock',
    fallback: 0,
    min: 0,
    max: 1,
  );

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
                  if (locked && kCoverLock.value == 1) ...[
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
class LearnCourseCard extends StatelessWidget {
  const LearnCourseCard({super.key, required this.course, required this.onTap});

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

  /// The cover, and under it two lines of title, the author and the minutes.
  static const double height = width * 1.5 + 80;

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
              BookCover(book: book, width: width),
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
                  style: AppText.body(size: 12, color: p.inkMuted),
                ),
              ),
              // Under it, never over the cover's own words.
              if (summary) ...[
                const SizedBox(height: 3),
                ExcludeSemantics(
                  child: Row(
                    children: [
                      Icon(
                        heard
                            ? Icons.headphones_rounded
                            : Icons.menu_book_rounded,
                        size: 13,
                        color: p.inkMuted,
                      ),
                      const SizedBox(width: 4),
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
    MaterialPageRoute<void>(
      builder: (_) => MiniCoursesScreen(app: app, subject: subject),
    ),
  );
}

class MiniCoursesScreen extends StatefulWidget {
  const MiniCoursesScreen({super.key, required this.app, this.subject});

  final AppState app;
  final String? subject;

  /// Whether this page holds the courses too (1), under the subjects' row
  /// and over the mini-courses, and Learn's "See all" always leads here;
  /// 0: the mini-courses alone, the courses on their own page (owner, 21
  /// December 2026: one place for both).
  static const RemoteNumber kMerged = RemoteNumber(
    'learn.merged',
    fallback: 1,
    min: 0,
    max: 1,
  );

  @override
  State<MiniCoursesScreen> createState() => _MiniCoursesScreenState();
}

class _MiniCoursesScreenState extends State<MiniCoursesScreen> {
  /// The subject the page is narrowed to by its chips, by name.
  String? _picked;

  AppState get app => widget.app;

  Widget _label(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12, top: 4),
    child: Text(text, style: AppText.display(size: 22, color: context.p.ink)),
  );

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final bool merged = MiniCoursesScreen.kMerged.value == 1;
    return Scaffold(
      backgroundColor: p.surface,
      body: ListenableBuilder(
        listenable: Listenable.merge([app, CourseProgress.instance]),
        builder: (context, _) {
          final List<CardPath> every = pathsOf(
            PillBank.live,
            today: app.today,
            subject: widget.subject,
            limit: 400,
            read: app.seenIds,
          );
          // The subjects there is something of, in the app's own order.
          final List<String> subjects = widget.subject != null || !merged
              ? const []
              : [
                  for (final MapEntry<String, TopicStyle> t in kTopics.entries)
                    if (every.any((m) => m.topicKey == t.key) ||
                        coursesOf(t.key).isNotEmpty)
                      t.value.name,
                ];
          final String? only = subjects.contains(_picked) ? _picked : null;
          final String? name = widget.subject ?? only;
          final String? key = name == null
              ? null
              : (topicKeyForName(name) ?? name);
          final List<CardPath> minis = [
            for (final CardPath m in every)
              if (only == null || m.topicKey == key) m,
          ];
          final List<Course> courses = !merged
              ? const []
              : key == null
              ? kCourses
              : coursesOf(key);
          return LayoutBuilder(
            builder: (context, box) {
              const double side = 20, gap = 14;
              final int across = box.maxWidth >= 600 ? 4 : 2;
              final double width =
                  (box.maxWidth - side * 2 - gap * (across - 1)) / across;
              final double k = width / MiniCourseTile.width;
              final double height = MiniCourseTile.heightFor(context) * k;
              final int rows = (minis.length + across - 1) ~/ across;
              final List<Widget> head = [
                if (subjects.length > 1)
                  SubjectChips(
                    subjects: subjects,
                    picked: only,
                    onPick: (s) => setState(() => _picked = s),
                  ),
                if (courses.isNotEmpty) ...[
                  _label(context, context.l10n.learnCoursesTitle),
                  for (final Course c in courses)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: CourseTile(
                        course: c,
                        onTap: () => openCourse(context, c),
                      ),
                    ),
                  const SizedBox(height: 14),
                  if (minis.isNotEmpty)
                    _label(context, context.l10n.learnMiniTitle),
                ],
              ];
              return BackHeaderPage(
                header: Row(
                  children: [
                    BackCircle(onPressed: () => Navigator.of(context).pop()),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Center(
                        child: Text(
                          merged
                              ? context.l10n.learnTitle
                              : context.l10n.learnMiniTitle,
                          style: AppText.body(
                            size: 17,
                            weight: FontWeight.w700,
                            color: p.ink,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 56),
                  ],
                ),
                builder: (context, top) => ListView.builder(
                  key: const ValueKey('mini-courses-all'),
                  padding: EdgeInsets.fromLTRB(
                    side,
                    top + 12,
                    side,
                    MediaQuery.paddingOf(context).bottom + 24,
                  ),
                  itemCount: rows + head.length,
                  itemBuilder: (context, at) {
                    if (at < head.length) return head[at];
                    final int r = at - head.length;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Row(
                        children: [
                          for (int c = 0; c < across; c++) ...[
                            if (c > 0) const SizedBox(width: gap),
                            SizedBox(
                              width: width,
                              height: height,
                              child: r * across + c >= minis.length
                                  ? null
                                  : FittedBox(
                                      alignment: Alignment.topLeft,
                                      child: SizedBox(
                                        width: MiniCourseTile.width,
                                        height: MiniCourseTile.heightFor(
                                          context,
                                        ),
                                        child: _mini(
                                          context,
                                          minis[r * across + c],
                                        ),
                                      ),
                                    ),
                            ),
                          ],
                        ],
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

  Widget _mini(BuildContext context, CardPath path) => MiniCourseTile(
    path: path,
    read: path.cards.where((c) => app.seenIds.contains(c.id)).length,
    locked: !app.isPlus,
    onTap: () {
      Analytics.capture('mini-course opened', {
        'genre': path.genre.id,
        'level': path.part,
        'from': 'learn all',
      });
      CardPathScreen.open(context, app, path, from: 'learn all');
    },
  );
}
