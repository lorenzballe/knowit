/// A shelf for one thing the reader wants to learn (lib/data/learn_for.dart):
/// cards that train the skill, the books recommended for its area
/// (lib/data/book_areas.dart), and the mini-courses and courses of its
/// themes, under its name and the mark its cards carry: "To learn:
/// Persuasion".
///
/// Explore has one or two a day, the reader's skills in turn
/// (skillsOfDay), each a section of its own with the skill named in it
/// (`"skill": "persuade"`, as lib/explore/daily_rows.dart adds them); a
/// section that names none, as the server could place it, shows the day's
/// first, or with `"index": 1` its second. For every subject only, and only
/// for a reader who said what they want to learn or where they aim.
library;

import 'package:flutter/material.dart';

import '../../../courses/course_progress.dart';
import '../../../courses/courses.dart';
import '../../../courses/courses_screen.dart';
import '../../../data/books.dart';
import '../../../data/genres.dart';
import '../../../data/goals.dart';
import '../../../data/learn_for.dart';
import '../../../data/pill_bank.dart';
import '../../../data/skill_levels.dart';
import '../../../data/skills.dart';
import '../../../l10n/l10n.dart';
import '../../../models/pill.dart';
import '../../../screens/card_path_screen.dart';
import '../../../screens/skills_hub_screen.dart' show SkillScreen;
import '../../../state/app_state.dart';
import '../../../remote/knobs.dart';
import '../../../theme.dart';
import '../../../widgets/explore/card_tiles.dart';
import '../../../widgets/explore/first_shelves.dart';
import '../../explore_block.dart';
import 'books_block.dart' show BookCover, openBookPage, openLibrary;
import 'held.dart';
import 'layout.dart';
import 'learn_block.dart'
    show
        LearnBookCard,
        LearnCourseCard,
        LearnRow,
        MiniCourseTile,
        learnShelf,
        openMiniCourses;
import 'paths_block.dart';

/// The mini-courses of [skill]'s themes (its genres; for a skill of
/// subjects only, General knowledge, the themes of its subjects), each at
/// the part a reader who has [read] those cards has got to, turned weekly
/// from [today]; [limit] at most.
List<CardPath> pathsForSkill(
  Skill skill, {
  required DateTime today,
  Set<String> read = const {},
  int limit = 6,
}) {
  final List<CardPath> all = [];
  for (final MapEntry<String, List<Genre>> subject in kGenres.entries) {
    for (final Genre genre in subject.value) {
      final bool fits = skill.genres.isNotEmpty
          ? skill.genres.contains(genre.id)
          : skill.subjects.contains(subject.key);
      if (!fits) continue;
      final List<CardPath> parts = partsOf(genre, subject.key, PillBank.live);
      if (parts.isEmpty) continue;
      all.add(currentPart(parts, read));
    }
  }
  if (all.isEmpty) return const [];
  final int start = (dayOrdinal(today) ~/ 7) % all.length;
  return [
    for (int i = 0; i < all.length && i < limit; i++)
      all[(start + i) % all.length],
  ];
}

/// The courses that go on from [skill]'s themes (Course.themes), or, for
/// a skill of subjects only, the courses of its subjects.
List<Course> coursesForSkill(Skill skill) => [
  for (final Course c in kCourses)
    if (skill.genres.isNotEmpty
        ? c.themes.any(skill.genres.contains)
        : skill.subjects.contains(c.subject.key))
      c,
];

/// The sections of the reader's shelves of what they want to learn on
/// their day: one for each of the day's skills (skillsOfDay), each naming
/// its skill, for lib/explore/daily_rows.dart to set among the day's rows.
List<ExploreSection> learnForSections(AppState app) => [
  for (final Skill s in skillsOfDay(learnSkillsOf(app), app.today))
    ExploreSection(
      id: 'learn-for-${s.name}',
      block: 'learn-for',
      json: {'skill': s.name},
    ),
];

class LearnForBlock extends ExploreBlock with SectionLayout {
  const LearnForBlock();

  @override
  String get name => 'learn-for';

  /// The skill [section] is for: the one it names, or the day's at its
  /// `index`; null when the reader has none that day.
  static Skill? skillOf(AppState app, ExploreSection section) {
    final List<Skill> skills = learnSkillsOf(app);
    if (skills.isEmpty) return null;
    final Skill? named = Skill.of(section.get<String>('skill') ?? '');
    if (named != null) return skills.contains(named) ? named : null;
    final List<Skill> today = skillsOfDay(skills, app.today);
    final int at = section.get<num>('index')?.toInt() ?? 0;
    return at >= 0 && at < today.length ? today[at] : null;
  }

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    if (host.subject != null) return null;
    final AppState app = host.app;
    final Skill? skill = skillOf(app, section);
    if (skill == null) return null;
    final l = context.l10n;
    CourseProgress.instance.load();
    // Not the cards the area of the day shows: a skill and the area it
    // serves often share cards, and one card in two rows reads as a slip.
    final Set<String> area = {
      for (final Pill p in Goal.ofDayAmong(
        app.aims,
        app.today,
      ).cardsFor(app.today, app.seenIds))
        p.id,
    };
    final List<Pill> cards = held(
      app,
      'learn-for:${skill.name}',
      () => learnForCards(skill, app.today, app.seenIds, skip: area),
    );
    // Not the covers the Books shelf leads with, nor an earlier skill's:
    // one cover met twice a scroll apart reads as a slip.
    final List<CardBook> books = booksOfSkillShelf(skill, app);
    final List<Object> learn = learnShelf(
      pathsForSkill(skill, today: app.today, read: app.seenIds),
      coursesForSkill(skill).take(4).toList(),
    );
    if (cards.length < 3 && books.isEmpty && learn.isEmpty) return null;
    final String? weekly = bookOfTheWeek(PillBank.live, app.today);

    final List<Widget> rows = [];
    void gap() {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 24));
    }

    if (cards.length >= 3) {
      rows.add(
        TileRow(
          key: ValueKey('learn-for-cards-${skill.name}'),
          size: TileSize.m,
          pills: cards,
          isRead: host.isRead,
          onShown: (pill) => host.seen(section, pill),
          onOpen: (shelf, pill) => host.open(section, shelf, pill),
        ),
      );
    }
    if (books.isNotEmpty) {
      gap();
      rows
        ..add(
          _Label(
            l.learnBooksTitle,
            allKey: ValueKey('learn-for-books-all-${skill.name}'),
            onAll: () => openLibrary(context, app, weekly: weekly),
          ),
        )
        ..add(
          LearnRow(
            key: ValueKey('learn-for-books-${skill.name}'),
            count: books.length,
            gap: 14,
            builder: (context, i) => LearnBookCard(
              book: books[i],
              heard: BookCover.canListen(app, books[i]),
              onTap: () {
                host.note(section, 'book opened', {
                  'book': books[i].id,
                  'skill': skill.name,
                });
                openBookPage(context, app, books[i], weekly: weekly);
              },
            ),
          ),
        );
    }
    if (learn.isNotEmpty) {
      gap();
      rows
        ..add(
          _Label(
            l.learnMiniTitle,
            allKey: ValueKey('learn-for-paths-all-${skill.name}'),
            onAll: () => openMiniCourses(context, app),
          ),
        )
        ..add(
          ListenableBuilder(
            key: ValueKey('learn-for-paths-${skill.name}'),
            listenable: CourseProgress.instance,
            builder: (context, _) => LearnRow(
              height: MiniCourseTile.heightFor(context),
              count: learn.length,
              builder: (context, i) {
                final Object item = learn[i];
                if (item is Course) {
                  return LearnCourseCard(
                    course: item,
                    onTap: () {
                      host.note(section, 'course opened', {
                        'course': item.id,
                        'skill': skill.name,
                      });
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
                      'skill': skill.name,
                    });
                    CardPathScreen.open(context, app, path, from: 'learn-for');
                  },
                );
              },
            ),
          ),
        );
    }

    return ShelfFrame(
      title: l.learnForShelf(l.skillName(skill.name)),
      line: l.learnForLine,
      // The mark its cards carry, in the skill's colour: what the shelf is
      // for, at a glance.
      onTitle: () => SkillScreen.open(context, app, skill, from: 'shelf'),
      trailing: SkillShelfEnd(
        key: ValueKey('learn-for-mark-${skill.name}'),
        app: app,
        skill: skill,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    );
  }
}

/// What a row under the shelf's name is: books, mini-courses. The
/// shelf's own type, a step smaller.
class _Label extends StatelessWidget {
  const _Label(this.text, {required this.allKey, required this.onAll});

  final String text;
  final Key allKey;

  /// The way to all of them: on every row (owner, 21 December 2026).
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: AppText.body(
              size: 16,
              weight: FontWeight.w600,
              height: 1.2,
              spacing: -0.2,
              color: context.p.ink,
            ),
          ),
        ),
        ShelfLink(key: allKey, label: context.l10n.learnSeeAll, onTap: onAll),
      ],
    ),
  );
}

/// 1: a skill's mark beside See all on its shelf; 0: the name alone
/// (`skills.shelfMark`).
const RemoteNumber kShelfMark = RemoteNumber(
  'skills.shelfMark',
  fallback: 0,
  min: 0,
  max: 1,
);

/// The end of a skill's shelf head: the mark its cards carry, in the
/// skill's colour, and the way to the skill's own page.
class SkillShelfEnd extends StatelessWidget {
  const SkillShelfEnd({super.key, required this.app, required this.skill});

  final AppState app;
  final Skill skill;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      // The mark opens the page too, with a finger's room around it. Off by
      // default: it floated by See all, tied to neither it nor the name
      // (owner, 23 December 2026).
      if (kShelfMark.value == 1)
      ExcludeSemantics(
        child: GestureDetector(
          key: ValueKey('skill-shelf-mark-${skill.name}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => SkillScreen.open(context, app, skill, from: 'shelf'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
            child: CustomPaint(
              size: const Size.square(18),
              painter: SkillGlyph(skill, skill.mark(context.p.isDark)),
            ),
          ),
        ),
      ),
      ShelfLink(
        label: context.l10n.learnSeeAll,
        onTap: () => SkillScreen.open(context, app, skill, from: 'shelf'),
      ),
    ],
  );
}
