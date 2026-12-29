// Explore made the reader's own and new every day: "Useful for" turns
// through the reader's areas (lib/data/goals.dart, Goal.ofDayAmong); the
// themed rows turn through a rota of thirteen (lib/explore/daily_rows.dart),
// the weekday rows of the document handing over to it; one or two shelves a
// day of what the reader wants to learn (lib/data/learn_for.dart,
// lib/explore/blocks/core/learn_for_block.dart), with the books of its area
// (lib/data/book_areas.dart); why the reader learns stands for an area while
// they have picked none (PersonalAnswers.goalsOf).
//
//   flutter test test/explore/learn_for_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/book_areas.dart';
import 'package:astuto/data/books.dart';
import 'package:astuto/data/goals.dart';
import 'package:astuto/data/learn_for.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/skill_levels.dart';
import 'package:astuto/data/skills.dart';
import 'package:astuto/explore/blocks/core/learn_for_block.dart';
import 'package:astuto/explore/daily_rows.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/skills_hub_screen.dart' show SkillScreen;
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/personal_answers.dart';
import 'package:astuto/widgets/explore/explore_engine.dart' show isReplaced;

import 'core_harness.dart';

/// Fourteen days running, from a Monday.
final List<DateTime> _fortnight = [
  for (int i = 0; i < 14; i++) DateTime(2026, 12, 14 + i, 9),
];

/// The sections of remote/explore.json, and its explore part.
(List<ExploreSection>, Map<String, Object?>) _document() {
  final Map<String, Object?> part = jsonDecode(
    File('remote/explore.json').readAsStringSync(),
  ) as Map<String, Object?>;
  return (
    [
      for (final Object? s in part['sections']! as List)
        ExploreSection.fromJson(s! as Map<String, Object?>),
    ],
    part,
  );
}

RemoteContext _who(
  DateTime now, {
  String platform = 'android',
  int build = 60,
}) => RemoteContext(
  platform: platform,
  build: build,
  language: 'en',
  plus: false,
  daysSinceInstall: 10,
  now: now,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  tearDown(PersonalAnswers.reset);

  group('Useful for', () {
    test('turns through the reader\'s areas a day each: never the same two '
        'days running, every one in each turn', () {
      for (final List<Goal> aims in [
        [Goal.money, Goal.people],
        [Goal.decide, Goal.news, Goal.health],
      ]) {
        final List<Goal> days = [
          for (final DateTime d in _fortnight) Goal.ofDayAmong(aims, d),
        ];
        for (int i = 1; i < days.length; i++) {
          expect(days[i], isNot(days[i - 1]), reason: '$aims day $i');
        }
        for (int i = 0; i + aims.length <= days.length; i++) {
          expect(
            days.sublist(i, i + aims.length).toSet(),
            aims.toSet(),
            reason: 'every area in each run of ${aims.length} days',
          );
        }
        // The same all day.
        expect(
          Goal.ofDayAmong(aims, DateTime(2026, 12, 15, 0, 5)),
          Goal.ofDayAmong(aims, DateTime(2026, 12, 15, 23, 55)),
        );
      }
      // One area: that one, every day.
      expect(
        {
          for (final d in _fortnight) Goal.ofDayAmong(const [Goal.money], d),
        },
        {Goal.money},
      );
      // None: every area in turn, six days for six.
      expect({
        for (final d in _fortnight.take(6)) Goal.ofDayAmong(const [], d),
      }, Goal.values.toSet());
    });

    test('a change of the clocks never makes two days one', () {
      // The last Sunday of March and of October, and the days around them.
      for (final DateTime d in [
        DateTime(2026, 3, 28),
        DateTime(2026, 10, 24),
      ]) {
        final List<int> n = [
          for (int i = 0; i < 4; i++)
            dayOrdinal(DateTime(d.year, d.month, d.day + i)),
        ];
        expect([for (int i = 1; i < 4; i++) n[i] - n[i - 1]], [1, 1, 1]);
      }
    });
  });

  group('the themed rows of the day', () {
    test('three a day; two days running never share one; every row of the '
        'rota, Pick a side among them, comes back within five days', () {
      expect(kDailyPool, contains('debates'));
      final List<List<String>> days = [
        for (final DateTime d in _fortnight) dailyBlocks(d),
      ];
      for (final List<String> day in days) {
        expect(day, hasLength(perDay));
        expect(day.toSet(), hasLength(perDay));
      }
      for (int i = 1; i < days.length; i++) {
        expect(days[i].toSet().intersection(days[i - 1].toSet()), isEmpty);
      }
      final Map<String, List<int>> when = {};
      for (final (int i, List<String> day) in days.indexed) {
        for (final String b in day) {
          when.putIfAbsent(b, () => []).add(i);
        }
      }
      expect(when.keys.toSet(), kDailyPool.toSet());
      for (final MapEntry<String, List<int>> e in when.entries) {
        expect(e.value.length, greaterThanOrEqualTo(3), reason: e.key);
        for (int i = 1; i < e.value.length; i++) {
          expect(
            e.value[i] - e.value[i - 1],
            lessThanOrEqualTo(5),
            reason: e.key,
          );
        }
      }
    });

    test('on the document as it is sent: the weekday row hands over to the '
        'rota, no block twice on the page, the day\'s rows met down it, the '
        'feed last', () {
      final (List<ExploreSection> sections, Map<String, Object?> part) =
          _document();
      expect(part['daily'], isTrue);
      expect(part['dailyThemes'], isTrue);
      final List<Set<String>> pages = [];
      for (final DateTime day in _fortnight) {
        final RemoteContext who = _who(day);
        bool shown(ExploreSection s) =>
            Audience.allows(s.audience, who, salt: s.id) && !isReplaced(s);
        final List<ExploreSection> out = withDailyRows(
          sections,
          day,
          goalPicked: false,
          shown: shown,
          themes: true,
          personal: const [
            ExploreSection(
              id: 'learn-for-money',
              block: 'learn-for',
              json: {'skill': 'money'},
            ),
          ],
        );
        final List<ExploreSection> seen = out.where(shown).toList();
        final List<String> blocks = [for (final s in seen) s.block];
        // One shelf of every kind: the reader's paths, the courses, what
        // founders read, the books, the top list, the day's themed row. The
        // week's puzzle is a daily card too, of another kind than the day's.
        final List<String> kinds = [
          for (final s in seen) s.id == 'daily-week' ? s.id : s.block,
        ];
        expect(kinds.toSet(), hasLength(kinds.length), reason: '$day');
        // The day's skill is a path of the reader's: its own shelf is not
        // brought back beside it.
        expect(blocks, isNot(contains('learn-for')));
        expect(
          blocks,
          containsAll([
            'news-today',
            'going',
            'learn',
            'founders',
            'books',
            'top',
          ]),
        );
        expect({for (final s in out) s.id}, hasLength(out.length));
        expect(blocks.last, 'feed');
        // None of the weekday rows: the rota's three in their place.
        expect(seen.where((s) => s.id.startsWith('surprise-')), isEmpty);
        final Set<String> themed = {
          for (final b in blocks)
            if (kDailyPool.contains(b)) b,
        };
        expect(themed, dailyBlocks(day).toSet());
        expect(blocks, contains('goal'));
        // Not in a clump: between the day's rows, a section of the page's.
        final List<int> at = [
          for (final (int i, ExploreSection s) in seen.indexed)
            if (s.id.startsWith('day-') && s.block != 'goal') i,
        ];
        for (int i = 1; i < at.length; i++) {
          expect(at[i] - at[i - 1], greaterThan(1), reason: '$day $blocks');
        }
        pages.add(themed);
      }
      for (int i = 1; i < pages.length; i++) {
        expect(pages[i], isNot(pages[i - 1]));
      }
    });

    test('a build of 54 or older on an iPhone keeps its own rows; a document '
        'that does not hand its rows over keeps them, and the rota passes '
        'over what they show', () {
      final (List<ExploreSection> sections, _) = _document();
      final DateTime wednesday = DateTime(2026, 12, 16, 9);
      final RemoteContext old = _who(wednesday, platform: 'ios', build: 54);
      bool oldShown(ExploreSection s) =>
          Audience.allows(s.audience, old, salt: s.id);
      // The legacy rows reach it: a day's row is never of a kind they show
      // already, and none of its own is taken away.
      final List<ExploreSection> legacy = withDailyRows(
        sections,
        wednesday,
        goalPicked: false,
        shown: oldShown,
        themes: false,
      );
      expect(
        legacy.where(
          (s) =>
              s.id.startsWith('day-') &&
              sections.any((o) => o.block == s.block && oldShown(o)),
        ),
        isEmpty,
      );
      expect(
        legacy.where(oldShown).map((s) => s.id),
        containsAll(['signature-debates', 'series']),
      );
      // Without the handover, Wednesday's Pick a side stays, and the rota's
      // three are of the others.
      final RemoteContext now = _who(wednesday);
      bool shown(ExploreSection s) =>
          Audience.allows(s.audience, now, salt: s.id) && !isReplaced(s);
      final List<ExploreSection> kept = withDailyRows(
        sections,
        wednesday,
        goalPicked: true,
        shown: shown,
      );
      // The week's puzzle is a daily card too, beside the day's own.
      final List<String> blocks = [
        for (final s in kept.where(shown))
          if (s.json['per'] != 'week') s.block,
      ];
      expect(blocks.where((b) => b == 'debates'), hasLength(1));
      expect(kept.where(shown).map((s) => s.id), contains('surprise-wed'));
      expect(
        blocks.where((b) => kDailyPool.contains(b) && b != 'debates'),
        hasLength(perDay),
      );
      blocks.removeWhere((b) => b == 'learn-for');
      expect(blocks.toSet(), hasLength(blocks.length));
    });
  });

  group('what the reader wants to learn', () {
    test('one shelf a day of one or two skills, two of three or more, in '
        'turn: every skill comes back, no day is the one before', () {
      for (final int n in [1, 2, 3, 4, 5]) {
        final List<Skill> skills = Skill.values.take(n).toList();
        final List<List<Skill>> days = [
          for (final DateTime d in _fortnight) skillsOfDay(skills, d),
        ];
        expect(days.first, hasLength(n >= 3 ? 2 : 1));
        expect({for (final d in days) ...d}, skills.toSet(), reason: '$n');
        if (n >= 2) {
          for (int i = 1; i < days.length; i++) {
            expect(days[i].toSet(), isNot(days[i - 1].toSet()), reason: '$n');
            expect(days[i].first, isNot(days[i - 1].first), reason: '$n');
          }
        }
      }
      expect(skillsOfDay(const [], _fortnight.first), isEmpty);
    });

    test('the skills picked, or with none the skills of the areas aimed at; '
        'with neither, none', () async {
      final AppState picked = await readyApp({
        'knowit.skills': ['persuade', 'money', 'culture'],
      });
      expect(learnSkillsOf(picked), [
        Skill.persuade,
        Skill.money,
        Skill.culture,
      ]);
      final AppState aimed = await readyApp({
        'knowit.goals': ['business'],
      });
      expect(learnSkillsOf(aimed), [Skill.lead]);
      final AppState none = await readyApp();
      expect(learnSkillsOf(none), isEmpty);
      expect(learnForSections(none), isEmpty);
      PersonalAnswers.current = const PersonalAnswers(why: LearnWhy.work);
      expect(learnSkillsOf(none), [
        Skill.critical,
        Skill.decisions,
        Skill.lead,
      ]);
    });

    test('a skill\'s shelf shows no cover the Books shelf leads with, nor '
        'one an earlier skill\'s shelf shows', () async {
      final AppState app = await readyApp({
        'knowit.skills': ['persuade', 'people', 'critical', 'decisions'],
        'knowit.goals': ['people', 'decide'],
      });
      final List<CardBook> all = booksOf(PillBank.live, today: app.today);
      final Set<String> lead = booksShelfLead(
        all,
        freeBooksOf(PillBank.live, app.today),
        app.aims,
      );
      expect(lead, isNotEmpty);
      final List<Skill> day = skillsOfDay(learnSkillsOf(app), app.today);
      expect(day, hasLength(2));
      final List<Set<String>> shelves = [
        for (final Skill s in day)
          {for (final CardBook b in booksOfSkillShelf(s, app)) b.id},
      ];
      for (final Set<String> ids in shelves) {
        expect(ids, isNotEmpty);
        expect(ids.intersection(lead), isEmpty);
      }
      expect(shelves[0].intersection(shelves[1]), isEmpty);
      // Its own first, then the other books of its subjects.
      final List<CardBook> near = booksNearSkill(Skill.persuade, all);
      final List<CardBook> own = booksForSkill(Skill.persuade, all);
      expect(near.take(own.length).map((b) => b.id), own.map((b) => b.id));
      expect(near.map((b) => b.id).toSet(), hasLength(near.length));
    });

    test('every book in pills has its areas, and every area its books', () {
      final List<CardBook> books = booksOf(
        PillBank.live,
        today: DateTime(2026, 12, 16),
      );
      expect(books, isNotEmpty);
      for (final CardBook b in books) {
        expect(kBookAreas.containsKey(b.id), isTrue, reason: b.id);
      }
      for (final String id in kBookAreas.keys) {
        expect(books.any((b) => b.id == id), isTrue, reason: '$id is no book');
      }
      for (final Goal g in Goal.values) {
        expect(
          books.where((b) => areasOfBook(b.id).contains(g)).length,
          greaterThanOrEqualTo(4),
          reason: g.key,
        );
      }
      // Each skill has books, the closest first.
      for (final Skill s in Skill.values) {
        expect(booksForSkill(s, books), isNotEmpty, reason: s.name);
      }
      expect(
        booksForSkill(Skill.persuade, books).map((b) => b.id),
        contains('influence'),
      );
      expect(
        booksForSkill(Skill.money, books).first.id,
        isIn(const [
          'rich-dad-poor-dad',
          'the-intelligent-investor',
          'the-little-book-of-common-sense-investing',
          'the-psychology-of-money',
          'business-adventures',
        ]),
      );
      expect(
        booksForSkill(Skill.culture, books).map((b) => b.id),
        containsAll(['the-story-of-art', 'cosmos']),
      );
      expect(booksForSkill(Skill.persuade, books).first.id, 'influence');
      for (final List<String> ids in kSkillBooks.values) {
        for (final String id in ids) {
          expect(kBookAreas.containsKey(id), isTrue, reason: id);
        }
      }
      // The reader's own first, the turn kept among the rest.
      final List<CardBook> mine = favouring(books, const [Goal.health]);
      final int own = books
          .where((b) => isBookFor(b, const [Goal.health]))
          .length;
      expect(
        mine.take(own).every((b) => isBookFor(b, const [Goal.health])),
        isTrue,
      );
      expect(favouring(books, const []), same(books));
    });

    test('a skill\'s cards train it, none read, none a book\'s, none the area '
        'of the day shows', () {
      final DateTime day = DateTime(2026, 12, 16);
      for (final Skill s in Skill.values) {
        final Set<String> skip = {
          for (final p in Goal.ofDay(day).cardsFor(day, const {})) p.id,
        };
        final cards = learnForCards(s, day, const {}, skip: skip);
        expect(cards, hasLength(10), reason: s.name);
        expect(cards.every(s.trains), isTrue);
        expect(
          cards.any((p) => p.book != null || skip.contains(p.id)),
          isFalse,
        );
      }
    });

    testWidgets('the shelf: its name and its cards; its books and courses are '
        'on their own shelves', (tester) async {
      final AppState app = await readyApp({
        'knowit.skills': ['persuade'],
      });
      final CoreHost host = CoreHost(app);
      await pumpSections(tester, host, [
        const ExploreSection(
          id: 'learn-for-persuade',
          block: 'learn-for',
          json: {'skill': 'persuade'},
        ),
      ], size: const Size(402, 874));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('To learn: Persuasion'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('learn-for-cards-persuade')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('learn-for-books-persuade')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('learn-for-paths-persuade')),
        findsNothing,
      );
      expect(find.text('See all'), findsOneWidget);
      // The shelf's name opens the skill's page (its mark is off by default).
      for (final Finder at in [find.text('To learn: Persuasion')]) {
        await tester.tap(at);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.byType(SkillScreen), findsOneWidget);
        Navigator.of(tester.element(find.byType(SkillScreen))).pop();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
      }
      // A skill the reader did not pick has no shelf.
      expect(
        LearnForBlock.skillOf(
          app,
          const ExploreSection(
            id: 'x',
            block: 'learn-for',
            json: {'skill': 'money'},
          ),
        ),
        isNull,
      );
      // A section that names none shows the day's.
      expect(
        LearnForBlock.skillOf(
          app,
          const ExploreSection(id: 'x', block: 'learn-for'),
        ),
        Skill.persuade,
      );
    });
  });

  group('why the reader learns', () {
    test(
      'stands for an area while they pick none: work is business and '
      'decisions, to impress is people and the news, curiosity none',
      () async {
        final AppState app = await readyApp();
        expect(app.aims, isEmpty);
        PersonalAnswers.current = const PersonalAnswers(why: LearnWhy.work);
        expect(app.aims, [Goal.business, Goal.decide]);
        PersonalAnswers.current = const PersonalAnswers(why: LearnWhy.impress);
        expect(app.aims, [Goal.people, Goal.news]);
        PersonalAnswers.current = const PersonalAnswers(
          why: LearnWhy.curiosity,
        );
        expect(app.aims, isEmpty);
        // It leans the deals as a pick would.
        PersonalAnswers.current = const PersonalAnswers(why: LearnWhy.work);
        final Map<String, double> lean = app.leanedWeights;
        expect(lean['economics'], closeTo(AppState.kGoalLean, 1e-9));
        // A subject not its own: at most the moves' gentle lean.
        expect(lean['space'], inInclusiveRange(1.0, AppState.kMoveLean));
        // A pick is the reader's word: why never takes its place.
        await app.setGoals(['health']);
        expect(app.aims, [Goal.health]);
        expect(app.goals, ['health']);
        await app.setSkills(['money']);
        expect(app.aims, [Goal.health]);
      },
    );

    test(
      'the goals\' genres and moves lean the subjects near them, gently',
      () async {
        final AppState app = await readyApp();
        await app.setGoals(['business']);
        final Map<String, double> lean = app.leanedWeights;
        // Life holds business's Work and career: a little more, never as much
        // as business's own subjects.
        expect(lean['life'], greaterThan(1.0));
        expect(lean['life'], lessThan(lean['economics']!));
        expect(lean['economics'], closeTo(AppState.kGoalLean, 1e-9));
        for (final double w in AppState.aimNudges(const [
          Goal.business,
        ]).values) {
          expect(w, inInclusiveRange(1.0, AppState.kMoveLean));
        }
      },
    );
  });
}
