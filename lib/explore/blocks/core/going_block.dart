/// What to go on with, in one row of pictures: the course under way, the
/// books left halfway, the paths taken up, the last touched first; then the
/// paths that could be next, for the skills and subjects the reader asked
/// for. A tap opens the thing's own page, its disc goes straight on.
///
/// It took the place of two sections that stood one after the other and
/// asked the same question — Continue, a row of grey tiles, and Your paths,
/// three lines of a list (owner, 29 December 2026: Explore is "neither too
/// scattered, nor too confusing, nor too long"). Builds that do not know it
/// keep both (`replacedBy`).
///
/// `"paths": false` leaves the paths out, for the page of books and courses;
/// `books` says how many books at most, so that a reader who opens many does
/// not lose sight of the rest (the library has them all).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../courses/course_progress.dart';
import '../../../courses/courses.dart';
import '../../../courses/cover_print.dart';
import '../../../data/topics.dart';
import '../../../goals/goal_progress.dart';
import '../../../goals/goals.dart';
import '../../../goals/goals_screens.dart' show GoalPicture, goalCount;
import '../../../l10n/l10n.dart';
import '../../../paths/path_cards.dart';
import '../../../paths/path_rows.dart';
import '../../../paths/path_chapter.dart' show goOnPath;
import '../../../paths/path_steps.dart';
import '../../../paths/paths.dart';
import '../../../screens/skills_hub_screen.dart' show SkillScreen;
import '../../../state/app_state.dart';
import '../../../theme.dart';
import '../../../widgets/explore/first_shelves.dart' show ShelfLink;
import '../../../widgets/fit_text.dart';
import '../../../widgets/picture_card.dart';
import '../../explore_block.dart';
import 'books_block.dart';
import 'continue_block.dart';
import 'layout.dart';
import 'learn_block.dart' show LearnRow;

/// The things to go on with, in order: a course, then what was touched last;
/// then the paths that wait. Each a [Started] or a [LearnPath].
List<Object> goingOf(
  AppState app, {
  int limit = 5,
  int books = 2,
  bool paths = true,
}) {
  final PathReader reader = PathReader(app);
  final List<Started> begun = startedOf(
    app,
    limit: 99,
    kinds: const {'course', 'goal', 'book'},
  );
  final Set<String> courses = {for (final Started s in begun) ?s.course?.id};
  final List<LearnPath> all = [
    if (paths)
      for (final LearnPath p in yourPaths(
        app,
        subjectsWanted(app),
        limit: limit + courses.length,
      ))
        // A path whose next step is that very course would say it twice.
        if (reader.next(p) case final PathStep s
            when s is! LessonsStep || !courses.contains(s.course.id))
          p,
  ];
  final List<(int, Object)> touched = [
    for (final Started s in begun.where((s) => s.book != null).take(books))
      (s.at, s),
    for (final LearnPath p in all)
      if (reader.followedAt(p) case final int at when at > 0) (at, p),
  ]..sort((a, b) => b.$1.compareTo(a.$1));
  return [
    for (final Started s in begun)
      if (s.book == null) s,
    for (final (int, Object) t in touched) t.$2,
    for (final LearnPath p in all)
      if (reader.followedAt(p) == 0) p,
  ].take(limit).toList();
}

class GoingBlock extends ExploreBlock with SectionLayout {
  const GoingBlock();

  @override
  String get name => 'going';

  @override
  bool get onSubjectPages => false;

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    GoalProgress.instance.load();
    CourseProgress.instance.load();
    final AppState app = host.app;
    final l = context.l10n;
    final bool paths = section.json['paths'] != false;
    final List<Object> items = goingOf(
      app,
      limit: section.limit ?? 5,
      books: section.get<num>('books')?.toInt() ?? 2,
      paths: paths,
    );
    if (items.isEmpty) return null;
    final PathReader reader = PathReader(app);
    final bool begun = items.any(
      (x) => x is Started || reader.isBegun(x as LearnPath),
    );

    Widget card(Object item) {
      if (item case final Started s) {
        return StartedCard(
          key: ValueKey('continue-${s.kind}-${_idOf(s)}'),
          started: s,
          locked: isLocked(app, s),
          onTap: () => goOn(context, app, s),
        );
      }
      final LearnPath path = item as LearnPath;
      final PathStep step = reader.next(path)!;
      return PathCard(
        key: ValueKey('your-path-${path.id}'),
        path: path,
        reader: reader,
        step: step,
        onTap: () {
          host.note(section, 'path opened', {'path': path.id});
          if (path.skill case final skill?) {
            SkillScreen.open(context, app, skill, from: 'your paths');
          } else {
            host.openSubject(kTopics[path.name]!.name);
          }
        },
        onGo: () => goOnPath(context, app, path, step, from: 'your paths'),
      );
    }

    return SectionFrame(
      title:
          section.title(host.language) ??
          (begun ? l.pathContinue : l.yourPaths),
      // What a path is, said only where nothing else stands among them.
      line: items.every((x) => x is LearnPath)
          ? section.subtitle(host.language)
          : null,
      trailing: paths
          ? ShelfLink(
              key: const ValueKey('your-paths-all'),
              label: l.learnSeeAll,
              onTap: () => EveryPathScreen.open(context, app, from: 'explore'),
            )
          : null,
      child: LayoutBuilder(
        builder: (context, box) {
          final double room = box.maxWidth - 40;
          // One fills the row; more show the next one's edge.
          final double width = items.length == 1
              ? room
              : kGoingWide.value.toDouble().clamp(0, room * 0.88);
          return LearnRow(
            height: PictureCard.heightFor(context),
            gap: 12,
            count: items.length,
            builder: (context, i) =>
                SizedBox(width: width, child: card(items[i])),
          );
        },
      ),
    );
  }
}

String _idOf(Started s) =>
    s.course?.id ?? s.goal?.id ?? s.book?.id ?? s.path!.genre.id;

/// A course or a book the reader has in hand, as a card of the row: the
/// course's own picture, the book's own cover.
class StartedCard extends StatelessWidget {
  const StartedCard({
    super.key,
    required this.started,
    required this.locked,
    required this.onTap,
  });

  final Started started;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Started s = started;
    if (s.course case final Course c?) {
      return PictureCard(
        picture: _CoursePicture(course: c),
        kicker: c.title,
        title: c.lessons[s.next].title,
        line: l.lessonOfTotal(s.next + 1, c.lessons.length),
        shares: [
          for (final Lesson x in c.lessons)
            CourseProgress.instance.isDone(x.id) ? 1 : 0,
        ],
        ground: courseDeep(c),
        solid: true,
        onTap: onTap,
        onGo: onTap,
        goKey: ValueKey('continue-go-${c.id}'),
      );
    }
    if (s.goal case final GoalPath g?) {
      return PictureCard(
        picture: ColoredBox(
          color: Color.lerp(g.color, Colors.black, 0.25)!,
          child: Align(
            alignment: const Alignment(0, -0.6),
            child: SizedBox.square(
              dimension: 130,
              child: GoalPicture(goal: g, printed: true),
            ),
          ),
        ),
        kicker: l.coverCourseLabel,
        title: g.title(l.localeName),
        line: l.doneOf(s.read, goalCount(g).of),
        shares: [s.share],
        onTap: onTap,
        onGo: onTap,
        goKey: ValueKey('continue-go-${g.id}'),
      );
    }
    final CardBook book = s.book!;
    return _BookCard(book: book, read: s.read, onTap: onTap);
  }
}

/// The dark a course's picture goes into at its foot.
Color courseDeep(Course course) =>
    Color.lerp(course.color, const Color(0xFF07060B), 0.8)!;

/// The upper half of the card is the picture of the course's page, from where
/// what is drawn on it begins; the foot is the dark of its colour.
class _CoursePicture extends StatelessWidget {
  const _CoursePicture({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: courseDeep(course),
    child: LayoutBuilder(
      builder: (context, box) {
        final String? ref = course.head ?? course.front;
        if (ref == null) return const SizedBox.shrink();
        final double shape = course.head == null ? kFrontShape : kHeadShape;
        final double tall = box.maxWidth / shape;
        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: -tall * (course.head == null ? 0.42 : 0.35),
              height: tall,
              child: CoverPrint(ref, shape: shape),
            ),
          ],
        );
      },
    ),
  );
}

/// A book begun, in the light of its cover: the cover whole at the left, for
/// it carries the title already and words laid over it read as two titles
/// on one another; who wrote it, what it is called and how far beside it.
class _BookCard extends StatelessWidget {
  const _BookCard({
    required this.book,
    required this.read,
    required this.onTap,
  });

  final CardBook book;
  final int read;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final int of = book.cards.length;
    const Color quiet = Color(0xD6FFFFFF);
    final TextStyle small = AppText.body(
      size: 13.5,
      weight: FontWeight.w600,
      height: 1.3,
      color: quiet,
    );
    return Semantics(
      button: true,
      container: true,
      label:
          '${book.book.author}. ${book.book.title}. '
          '${l.pathReadOf(read, of)}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: rounded(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(child: BookLight(book: book)),
              Pad(
                padding: const EdgeInsets.all(18),
                child: LayoutBuilder(
                  builder: (context, box) => Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ExcludeSemantics(
                        child: Center(
                          child: BookCover(
                            book: book,
                            width: math.min(
                              box.maxHeight / 1.5,
                              box.maxWidth * 0.5,
                            ),
                          ),
                        ),
                      ),
                      const Gap.across(16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ExcludeSemantics(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Flexible(
                                      child: FitText(
                                        book.book.title,
                                        maxLines: 4,
                                        minSize: 13.5,
                                        ellipsis: true,
                                        wholeWords: true,
                                        style: AppText.display(
                                          size: 20,
                                          weight: FontWeight.w600,
                                          height: 1.12,
                                          spacing: -0.4,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const Gap(5),
                                    FitText(
                                      book.book.author,
                                      maxLines: 2,
                                      minSize: 12,
                                      ellipsis: true,
                                      style: small.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Gap(8),
                            Row(
                              children: [
                                Expanded(
                                  child: ExcludeSemantics(
                                    child: Text(
                                      l.pathReadOf(read, of),
                                      maxLines: 2,
                                      style: small,
                                    ),
                                  ),
                                ),
                                const Gap.across(8),
                                PictureGo(
                                  key: ValueKey('continue-go-${book.id}'),
                                  label:
                                      '${l.pathContinue}: ${book.book.title}',
                                  onTap: onTap,
                                ),
                              ],
                            ),
                            const Gap(13),
                            PathBars(
                              shares: [read / of],
                              colour: Colors.white,
                              track: const Color(0x47FFFFFF),
                              height: 3.5,
                            ),
                          ],
                        ),
                      ),
                    ],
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
