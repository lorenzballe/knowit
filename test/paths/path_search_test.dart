/// The search over the paths: what the reader types, in their own language
/// or in English, finds a way through the thing before the cards that
/// mention it.
///
/// It reads the paths the build embeds and looks for their own words, so a
/// title changed in the document (remote/paths.json) changes nothing here.
library;

import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/data/genre_names.dart';
import 'package:astuto/data/skills.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/l10n/l10n.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/paths/chapter_page.dart';
import 'package:astuto/paths/path_search.dart';
import 'package:astuto/paths/path_steps.dart';
import 'package:astuto/paths/path_view.dart';
import 'package:astuto/paths/paths.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/deck_viewer_screen.dart';
import 'package:astuto/screens/explore_screen.dart';
import 'package:astuto/screens/skills_hub_screen.dart';
import 'package:astuto/screens/subject_home_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/explore/first_shelves.dart' show CardRow;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../explore/core_harness.dart';

AppLocalizations _in(String language) =>
    lookupAppLocalizations(Locale(language));

Future<void> _settle(WidgetTester tester, [int times = 10]) async {
  for (int i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 80));
  }
}

/// The build's own document, with [find] for the words people type and
/// [small] for those a search passes over.
void _adoptFinders(Map<String, Object?> find, {Map<String, Object?>? small}) =>
    Remote.adopt(
      RemoteConfig(
        hash: 'words-${find.hashCode}',
        schema: kRemoteSchema,
        parts: {
          ...Remote.embedded.parts,
          'paths': {
            ...Remote.embedded.parts['paths']! as Map<String, Object?>,
            'find': find,
            'small': ?small,
          },
        },
      ),
    );

/// The themes a chapter was made of before it was walked another way
/// (`walk`): the builds that came before still find them there, and their
/// words in the document are for those builds.
Set<String> _before() {
  final Object? paths = Remote.embedded.parts['paths'];
  return {
    if (paths case {
      'subjects': final Map<String, Object?> subjects,
      'skills': final Map<String, Object?> skills,
    })
      for (final MapEntry(key: name, value: path) in {
        ...subjects,
        ...skills,
      }.entries)
        if (path case {'chapters': final List<Object?> chapters})
          for (final Object? chapter in chapters)
            if (chapter case {
              'walk': List<Object?> _,
              'steps': final List<Object?> steps,
            })
              for (final Object? step in steps)
                if (step is String && !step.contains(':'))
                  step.contains('.') ? step : '$name.$step',
  };
}

/// Explore, its search open, with [asked] typed in it.
Future<void> _search(
  WidgetTester tester,
  AppState app,
  String asked, {
  String language = 'en',
}) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(Brightness.dark),
      home: Scaffold(body: ExploreScreen(app: app)),
    ),
  );
  await _settle(tester);
  await tester.tap(find.byKey(const ValueKey('explore-search')));
  await _settle(tester);
  await tester.enterText(find.byType(TextField).first, asked);
  await _settle(tester);
}

void main() {
  setUpAll(loadFonts);
  setUp(() {
    Remote.adopt(Remote.embedded);
    CourseProgress.instance.resetForTests();
  });
  tearDown(Remote.reset);

  group('what is found', () {
    test('a chapter by its title, in every language the app speaks', () async {
      final AppState app = await readyApp();
      for (final Locale locale in AppLocalizations.supportedLocales) {
        final AppLocalizations l = lookupAppLocalizations(locale);
        final String language = languageOf(l);
        for (final LearnPath path in [
          everySubjectPath().first,
          everySkillPath().last,
        ]) {
          final PathChapter chapter = path.chapters.last;
          final String title = pathWords(chapter.title, language)!;
          final List<PathFound> found = pathsFound(title, app, l);
          expect(found, isNotEmpty, reason: '$language: $title');
          expect(
            found.map(
              (f) => f.step == null && f.chapter != null
                  ? pathWords(f.chapter!.title, language)
                  : null,
            ),
            contains(title),
            reason: '$language: $title',
          );
        }
      }
    });

    test('a step by its theme, a path by its name, first', () async {
      final AppState app = await readyApp();
      for (final String language in const ['en', 'it', 'de', 'ja']) {
        final AppLocalizations l = _in(language);
        final LearnPath path = everySubjectPath().firstWhere(
          (p) => p.steps.first is CardsStep,
        );
        final CardsStep step = path.steps.first as CardsStep;
        final String theme = l.themeOf(step.path.genre);
        expect(
          pathsFound(theme, app, l).map((f) => f.step?.id),
          contains(step.id),
          reason: '$language: $theme',
        );
        final Skill skill = Skill.values.first;
        final PathFound first = pathsFound(
          l.skillName(skill.name),
          app,
          l,
        ).first;
        expect(first.path.skill, skill, reason: language);
        expect(first.chapter, isNull, reason: language);
      }
    });

    test('in English too, whatever the app speaks', () async {
      final AppState app = await readyApp();
      final String name = kTopics.values.first.name;
      final List<PathFound> found = pathsFound(name, app, _in('ko'));
      expect(found.first.path.name, kTopics.keys.first);
    });

    test('each once, and no more than the document says', () async {
      final AppState app = await readyApp();
      final AppLocalizations l = _in('en');
      for (final LearnPath path in [
        ...everySubjectPath(),
        ...everySkillPath(),
      ]) {
        for (final PathChapter c in path.chapters) {
          final List<PathFound> found = pathsFound(
            pathWords(c.title, 'en')!,
            app,
            l,
          );
          expect(found.length, lessThanOrEqualTo(kSearchPaths.value));
          expect(
            found.map((f) => f.id).toSet().length,
            found.length,
            reason: '$c',
          );
        }
      }
      Remote.adopt(
        RemoteConfig(
          hash: 'no-paths-in-search',
          schema: kRemoteSchema,
          parts: {
            ...Remote.embedded.parts,
            'app': {
              'tunables': {'search.paths': 0},
            },
          },
        ),
      );
      expect(pathsFound(l.skillName(Skill.values.first.name), app, l), isEmpty);
    });

    test('a word where one begins, in any of its forms, and no little '
        'words', () async {
      final AppState app = await readyApp();
      final AppLocalizations l = _in('en');
      // "art" is Art, and not the heart or a start.
      for (final PathFound f in pathsFound('art', app, l)) {
        final String said = switch ((f.step, f.chapter)) {
          (CardsStep(:final path, title: null), _) => path.genre.label,
          (_, final PathChapter c) => pathWords(c.title, 'en') ?? '',
          _ => l.subjectOf(kTopics[f.path.name]?.name ?? ''),
        };
        expect(
          said.toLowerCase(),
          matches(RegExp(r'(^|[^a-z])arti?')),
          reason: said,
        );
      }
      String? first(String asked, [String language = 'en']) =>
          pathsFound(asked, app, _in(language)).firstOrNull?.path.name;
      expect(first('economy'), 'economics');
      expect(first('ECONOMICS'), 'economics');
      // No accent typed, one in the name.
      expect(first('economie', 'fr'), 'economics');
      for (final String nothing in const ['a', 'of', 'to be', '  ', '?']) {
        expect(pathsFound(nothing, app, l), isEmpty, reason: nothing);
      }
      // Two letters that are a word: the technology's own initials.
      expect(first('ai'), 'technology');
      expect(first('IA', 'it'), 'technology');
      expect(first('KI', 'de'), 'technology');
    });

    test('the words people type for a thing find it where the document says, '
        'in their language and in English', () async {
      final AppState app = await readyApp();
      _adoptFinders({
        'space': {
          'en': ['zorbing'],
          'de': ['chefkoch', 'quuxerei'],
        },
        'skill.money': {
          'en': ['quux bargain'],
        },
      });
      List<String> ids(String asked, [String language = 'en']) => [
        for (final PathFound f in pathsFound(asked, app, _in(language))) f.id,
      ];
      expect(ids('Zorbing'), ['space']);
      expect(ids('zorb'), ['space'], reason: 'as it is being typed');
      expect(ids('zor'), isEmpty);
      expect(ids('bargain quux'), ['skill.money']);
      expect(ids('quuxerei', 'de'), ['space']);
      expect(ids('quuxerei'), isEmpty, reason: 'German to an English reader');
      expect(ids('zorbing', 'de'), ['space']);
    });

    test('more words than one: all of them, or the first of each; what is '
        'wrapped round a thing left out', () async {
      final AppState app = await readyApp();
      _adoptFinders({
        'space': {
          'en': ['zorbing'],
        },
        'skill.money': {
          'en': ['quuxing'],
        },
      });
      List<String> ids(String asked) => [
        for (final PathFound f in pathsFound(asked, app, _in('en'))) f.id,
      ];
      expect(ids('zorbing quuxing'), ['space', 'skill.money']);
      expect(ids('how to get better at zorbing'), ['space']);
      expect(ids('zorbing blorp'), ['space']);
    });

    test('the small words of the document are passed over, in the reader\'s '
        'language and in English; alone, they are looked for', () async {
      final AppState app = await readyApp();
      _adoptFinders(
        {
          'space': {
            'en': ['zorbing'],
          },
          'skill.money': {
            'en': ['gleeb'],
            'it': ['frulla in fretta'],
          },
          'skill.talk': {
            'en': ['quax'],
            'it': ['spiff'],
          },
        },
        small: {
          'en': ['gleeb'],
          'it': ['frulla', 'fretta', 'spiff'],
        },
      );
      List<String> ids(String asked, [String language = 'en']) => [
        for (final PathFound f in pathsFound(asked, app, _in(language))) f.id,
      ];
      expect(ids('gleeb zorbing'), ['space']);
      expect(ids('gleeb'), ['skill.money']);
      expect(ids('spiff zorbing', 'it'), ['space']);
      expect(ids('gleeb zorbing', 'it'), ['space']);
      // Small words are all there is: the phrase they make, with one more in
      // it, and not what each of them finds.
      expect(ids('frulla spiff in fretta', 'it'), ['skill.money']);
    });

    test('the closest and no more: what only begins as a word typed whole does '
        'is no answer to it, nor what has six letters of it', () async {
      final AppState app = await readyApp();
      _adoptFinders({
        'space': {
          'en': ['zorb'],
          'de': ['quuxxabcdefgh'],
        },
        'skill.money': {
          'en': ['zorbiton'],
          'de': ['quuxxa'],
        },
      });
      List<String> ids(String asked, [String language = 'en']) => [
        for (final PathFound f in pathsFound(asked, app, _in(language))) f.id,
      ];
      expect(ids('zorb'), ['space']);
      expect(ids('zorbi'), ['skill.money'], reason: 'as it is being typed');
      expect(ids('quuxxabcdefghi', 'de'), ['space']);
    });

    test('where no space stands between the words: what was typed holds the '
        'name, or is cut at the small words; one character is a word of its '
        'own', () async {
      final AppState app = await readyApp();
      _adoptFinders(
        {
          'space': {
            'en': ['zorbing'],
            'ja': ['飛行船'],
            'ko': ['비행선'],
          },
          'skill.money': {
            'en': ['quuxing'],
            'ja': ['風車の旅'],
            'zh': ['风车'],
          },
          'skill.talk': {
            'en': ['gleeb'],
            'ja': ['凧あげ'],
          },
        },
        small: {
          'en': ['better'],
          'ja': ['を', 'の', '作る', '方法'],
          'ko': ['만들기'],
          'zh': ['如何', '的'],
        },
      );
      List<String> ids(String asked, String language) => [
        for (final PathFound f in pathsFound(asked, app, _in(language))) f.id,
      ];
      expect(ids('飛行船を作る方法', 'ja'), ['space']);
      expect(ids('飛行船操縦', 'ja'), ['space']);
      expect(ids('風車を作る方法', 'ja'), ['skill.money']);
      expect(ids('凧', 'ja'), isEmpty);
      expect(ids('如何作风车', 'zh'), ['skill.money']);
      expect(ids('비행선만들기', 'ko'), ['space']);
    });

    test('every course is found with its subject, each once', () {
      expect(
        coursesFound().map((f) => (f.step! as LessonsStep).course.id).toSet(),
        kCourses.map((c) => c.id).toSet(),
      );
      expect(coursesFound(), hasLength(kCourses.length));
    });

    test('a page of Explore is asked for by its name and by its words', () {
      final AppLocalizations it = _in('it');
      const List<String> names = ['Libri e corsi', 'Books & courses', 'libri'];
      expect(asksFor('libri', names, it, itself: true), isTrue);
      expect(asksFor('Books & courses', names, it, itself: true), isTrue);
      expect(asksFor('libri di storia', names, it), isTrue);
      expect(asksFor('libri di storia', names, it, itself: true), isFalse);
      expect(asksFor('course', names, it), isTrue, reason: 'in any form');
      expect(asksFor('libro', names, it, itself: true), isTrue);
      expect(asksFor('corso', names, it), isTrue);
      expect(asksFor('corsa', names, it), isFalse, reason: 'another word');
      for (final String no in const ['storia', 'e', '', 'librarsi']) {
        expect(asksFor(no, names, it), isFalse, reason: no);
      }
    });

    test('every word the document says to find leads somewhere, in every '
        'language', () async {
      final AppState app = await readyApp();
      final Map<String, Map<String, List<String>>> finders = pathFinders();
      expect(finders, isNotEmpty);
      final Set<String> there = {
        for (final LearnPath path in [
          ...everySubjectPath(),
          ...everySkillPath(),
        ]) ...{
          path.id,
          for (final PathChapter c in path.chapters) ...{
            '${path.id}/${c.id}',
            for (final PathStep s in c.steps)
              if (s is CardsStep) s.path.genre.id,
          },
        },
        ..._before(),
      };
      for (final MapEntry(key: target, value: by) in finders.entries) {
        // A course is on a path of the build's own courses, not the tests'.
        if (target.startsWith('course:')) continue;
        expect(there, contains(target));
        for (final MapEntry(key: language, value: words) in by.entries) {
          final AppLocalizations l = _in(language);
          for (final String word in words) {
            expect(
              pathsFound(word, app, l),
              isNotEmpty,
              reason: '$target, $language: $word',
            );
          }
        }
      }
    });

    test('among those as close, the reader\'s own path first', () async {
      final AppState app = await readyApp();
      final AppLocalizations l = _in('en');
      // A step that two paths have.
      final (LearnPath, LearnPath, PathStep) shared = () {
        for (final LearnPath s in everySkillPath()) {
          for (final PathStep step in s.steps) {
            if (step is! CardsStep || step.title != null) continue;
            for (final LearnPath t in everySubjectPath()) {
              if (t.steps.any((x) => x.id == step.id)) return (s, t, step);
            }
          }
        }
        throw StateError('no step is on two paths');
      }();
      final (LearnPath skill, LearnPath subject, PathStep step) = shared;
      final String theme = l.themeOf((step as CardsStep).path.genre);
      PathFound found() =>
          pathsFound(theme, app, l).firstWhere((f) => f.step?.id == step.id);
      app.followPath(skill.id);
      expect(found().path.id, skill.id);
      app.markPaths({'follow:${subject.id}': '99999999999'});
      expect(found().path.id, subject.id);
    });
  });

  group('in Explore', () {
    testWidgets('in Italian, where no card has the word, the paths answer: a '
        'step opens at once', (tester) async {
      final AppState app = await readyApp({'knowit.plus': true});
      final AppLocalizations it = _in('it');
      // A theme of the bank, which the app itself names in every language.
      final CardsStep step = everySubjectPath()
          .firstWhere((p) => p.chapters.first.steps.length > 2)
          .steps
          .whereType<CardsStep>()
          .firstWhere((s) => s.title == null);
      await _search(tester, app, it.themeOf(step.path.genre), language: 'it');
      expect(find.byKey(const ValueKey('search-start')), findsNothing);
      final Finder row = find.byKey(ValueKey('search-path-${step.id}'));
      expect(row, findsOneWidget);
      // Under them the cards they are made of, not those whose English words
      // happen to begin as the Italian one does.
      final List<PathFound> found = pathsFound(
        it.themeOf(step.path.genre),
        app,
        it,
      );
      final Set<String> theirs = {
        for (final PathFound f in found)
          for (final Pill p in f.cards) p.id,
      };
      final Iterable<CardRow> rows = tester.widgetList<CardRow>(
        find.byType(CardRow),
      );
      expect(rows, isNotEmpty);
      expect(theirs, containsAll(rows.map((r) => r.pill.id)));
      expect(find.text(it.kindCards(theirs.length)), findsOneWidget);
      await tester.tap(row);
      await _settle(tester);
      final DeckViewerScreen deck = tester.widget(
        find.byType(DeckViewerScreen),
      );
      expect(deck.deck, step.cards);
      expect((deck.end! as PathStepEnd).home, isFalse);
    });

    testWidgets('a chapter opens its path\'s page, on that chapter', (
      tester,
    ) async {
      final AppState app = await readyApp();
      final LearnPath path = everySubjectPath().firstWhere(
        (p) => p.chapters.length > 2,
      );
      final PathChapter last = path.chapters.last;
      await _search(tester, app, pathWords(last.title, 'en')!);
      await tester.tap(
        find.byKey(ValueKey('search-path-${path.id}/${last.id}')),
      );
      await _settle(tester);
      final PathView view = tester.widget(
        find.byType(PathView, skipOffstage: false),
      );
      expect(view.path.id, path.id);
      expect(view.chapter, last.id);
      // The chapter's own page, with its steps and nobody else's...
      final ChapterPage page = tester.widget(find.byType(ChapterPage));
      expect(page.path.id, path.id);
      expect(page.chapter, last.id);
      expect(
        find.byKey(
          ValueKey('path-step-${last.steps.first.id}'),
          skipOffstage: false,
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(
          ValueKey('path-step-${path.steps.first.id}'),
          skipOffstage: false,
        ),
        findsNothing,
      );
      // ...and behind it the subject's, where going back leads.
      expect(find.byType(SubjectHomeScreen), findsNothing);
      Navigator.of(tester.element(find.byType(ChapterPage))).pop();
      await _settle(tester);
      expect(find.byType(ChapterPage), findsNothing);
      expect(find.byType(SubjectHomeScreen), findsOneWidget);
    });

    testWidgets('a skill opens its page', (tester) async {
      final AppState app = await readyApp();
      final Skill skill = Skill.values.first;
      await _search(tester, app, _in('en').skillName(skill.name));
      await tester.tap(find.byKey(ValueKey('search-path-skill.${skill.name}')));
      await _settle(tester);
      expect(find.byType(SkillScreen), findsOneWidget);
    });

    testWidgets('fits a small phone in the longest languages at large text', (
      tester,
    ) async {
      final AppState app = await readyApp();
      for (final String language in const ['de', 'ru', 'fr']) {
        final AppLocalizations l = _in(language);
        final List<PathFound> found = [
          for (final LearnPath path in everySubjectPath().take(8)) ...[
            PathFound(path),
            PathFound(path, chapter: path.chapters.last),
            PathFound(
              path,
              chapter: path.chapters.first,
              step: path.steps.first,
            ),
          ],
        ];
        await tester.pumpWidget(
          MaterialApp(
            locale: l.localeName == '' ? null : Locale(language),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildAstutoTheme(Brightness.light),
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 568),
                textScaler: TextScaler.linear(1.6),
              ),
              child: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: 280,
                    child: ListView(
                      children: [
                        for (final PathFound f in found)
                          PathFoundRow(app: app, found: f),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await _settle(tester, 3);
        expect(tester.takeException(), isNull, reason: language);
      }
    });
  });
}
