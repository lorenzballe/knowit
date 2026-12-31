/// The paths as the build carries them: every subject and every skill has
/// one, whole, and the reader's place in it follows what they read.
library;

import 'dart:convert';
import 'dart:ui' show Color, Locale;

import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/skills.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/explore/blocks/core/paths_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/paths/path_steps.dart';
import 'package:astuto/paths/paths.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/reader_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'plain.dart';

Future<AppState> _reader([Map<String, Object> kept = const {}]) async {
  SharedPreferences.setMockInitialValues(kept);
  final AppState app = AppState();
  await app.init();
  return app;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Remote.adopt(plain);
    CourseProgress.instance.resetForTests();
  });
  tearDown(Remote.reset);

  test('the reminder can name the next step of the path taken up last, and '
      'nothing before one is', () async {
    final AppLocalizations l = lookupAppLocalizations(const Locale('en'));
    expect(nextStepIn(await _reader(), l), isNull);

    final AppState app = await _reader();
    final LearnPath older = subjectPath('economics')!;
    final LearnPath path = subjectPath('psychology')!;
    await app.markPaths({
      'follow:${older.id}': '100',
      'follow:${path.id}': '200',
    });
    final NextStep said = nextStepIn(app, l)!;
    final PathStep step = PathReader(app).next(path)!;
    expect(said.path, 'Psychology');
    expect(said.step, stepTitleIn(l, step));
    expect(said.chapter, chapterTitleIn(l, path.chapters.first));
    expect(said.step, isNotEmpty);
  });

  test('every subject and every skill has a path that can be walked', () {
    // Chapters with nothing to be asked on: only Thinking's, whose cards
    // are most of them opinions.
    final List<String> unasked = [];
    expect(everySubjectPath(), hasLength(kTopics.length));
    expect(everySkillPath(), hasLength(Skill.values.length));
    for (final LearnPath path in [...everySubjectPath(), ...everySkillPath()]) {
      expect(path.chapters.length, inInclusiveRange(3, 5), reason: path.id);
      for (final PathChapter c in path.chapters) {
        expect(
          pathWords(c.title, 'it'),
          isNotNull,
          reason: '${path.id} ${c.id}',
        );
        // Never a chapter of one thing: something to read, then the check.
        expect(
          c.steps.length,
          greaterThanOrEqualTo(2),
          reason: '${path.id} ${c.id}',
        );
        final PathStep last = c.steps.last;
        if (last is! CheckStep) unasked.add(path.name);
        if (last is CheckStep) {
          // Its own questions, or the cards' of its themes.
          expect(
            last.own > 0 ? last.own : last.cards.length,
            greaterThanOrEqualTo(kPathQuestions.value),
            reason: '${path.id} ${c.id}',
          );
        }
        for (final PathStep s in c.steps) {
          expect(s.minutes, greaterThan(0));
        }
      }
      final List<String> ids = [
        for (final PathChapter c in path.everyChapter)
          for (final PathStep s in c.steps) s.id,
      ];
      expect(ids.toSet(), hasLength(ids.length), reason: '${path.id} repeats');
      if (path.skill == null) {
        expect(pathWords(path.line, 'ja'), isNotNull, reason: path.id);
      }
    }
    expect(unasked.toSet().difference({'thinking'}), isEmpty);
  });

  test('a subject’s path leaves none of its themes out', () {
    for (final LearnPath path in everySubjectPath()) {
      if (path.name == 'thinking') continue;
      final Set<String> placed = {
        for (final PathChapter c in path.everyChapter)
          for (final PathStep s in c.steps)
            if (s is CardsStep) ...s.cards.map((p) => p.genre),
      };
      final Map<String, int> bank = {};
      for (final Pill p in PillBank.live) {
        if (p.book == null && topicKeyForName(p.topic) == path.name) {
          bank[p.genre] = (bank[p.genre] ?? 0) + 1;
        }
      }
      for (final MapEntry<String, int> e in bank.entries) {
        if (e.key.isEmpty || e.value < 10) continue;
        expect(placed, contains(e.key), reason: path.id);
      }
    }
  });

  test('the first step of every path is told, or the best of it, made by hand, '
      'whose cards do not come back', () {
    int again = 0;
    for (final LearnPath path in [...everySubjectPath(), ...everySkillPath()]) {
      if (path.steps.first case ActStep(:final act)) {
        expect(act.kind, 'story', reason: path.id);
        continue;
      }
      final List<CardsStep> steps = path.steps.whereType<CardsStep>().toList();
      final CardsStep first = steps.first;
      expect(first.title, isNotNull, reason: path.id);
      expect(first.cards.every((p) => p.pick > 0), isTrue, reason: path.id);
      for (int i = 1; i < first.cards.length; i++) {
        expect(
          isWordsAlone(first.cards[i]) && isWordsAlone(first.cards[i - 1]),
          isFalse,
          reason: '${path.id} $i',
        );
      }
      final Set<String> met = {for (final Pill p in first.cards) p.id};
      // A small theme may need one of them to make its ten: it closes it.
      for (final CardsStep step in steps.skip(1)) {
        if (step.title != null) continue;
        final int fresh = step.cards.takeWhile((p) => met.add(p.id)).length;
        expect(fresh, greaterThan(kPathFree), reason: '${path.id} ${step.id}');
        again += step.cards.length - fresh;
      }
    }
    expect(again, lessThan(10));
  });

  test('a theme’s tens are the same on its path and wherever it is opened', () {
    for (final LearnPath path in everySubjectPath()) {
      for (final CardsStep step in path.steps.whereType<CardsStep>()) {
        if (step.title != null) continue;
        final CardPath ten = step.path;
        expect(
          step.cards,
          partsOf(ten.genre, ten.topicKey, PillBank.live)[ten.part - 1].cards,
          reason: step.id,
        );
      }
    }
  });

  test('the next step follows the reader', () async {
    final AppState app = await _reader({'knowit.plus': true});
    final PathReader reader = PathReader(app);
    final LearnPath path = subjectPath('economics')!;
    final List<PathStep> steps = path.steps.toList();
    final CardsStep first = steps[0] as CardsStep,
        second = steps[1] as CardsStep;

    expect(reader.next(path), same(first));
    expect(reader.isBegun(path), isFalse);

    // Read anywhere in the app, a card counts here.
    app.seenIds.addAll(first.cards.take(4).map((p) => p.id));
    expect(reader.read(first), 4);
    expect(reader.next(path), same(first));

    // One begun further on and left halfway comes first, with Astute+ (the
    // free plan takes a path in its order: the tests above).
    final CardsStep later = path.chapters[2].steps.first as CardsStep;
    app.seenIds.add(later.cards.first.id);
    await app.notePathOpened(later.path.genre.id, 'economics', 1);
    expect(reader.next(path)!.id, later.id);
    expect(reader.chapterNow(path).id, path.chapters[2].id);

    app.seenIds.addAll(later.cards.map((p) => p.id));
    app.seenIds.addAll(first.cards.map((p) => p.id));
    expect(reader.next(path), same(second));

    // Done stays done, though the bank gives the step another card after.
    reader.settle(path);
    app.seenIds.remove(first.cards.first.id);
    expect(reader.isDone(first), isTrue);
  });

  test('a chapter ends on its questions, and the path on its last', () async {
    final AppState app = await _reader();
    final PathReader reader = PathReader(app);
    final LearnPath path = subjectPath('maths')!;
    for (final PathStep s in path.steps) {
      switch (s) {
        case CardsStep():
          app.seenIds.addAll(s.cards.map((p) => p.id));
        case LessonsStep():
          for (final l in s.course.lessons) {
            await CourseProgress.instance.finish(l.id);
          }
        case CheckStep():
          expect(reader.next(path), same(s));
          final List<Pill> asked = reader.questions(s);
          expect(asked, hasLength(5));
          expect(asked.every((p) => p.isGraded), isTrue);
          expect(asked.map((p) => p.id).toSet(), hasLength(5));
          expect(asked.map((p) => p.genre).toSet().length, greaterThan(1));
          expect(
            reader.questions(s, turn: 1).map((p) => p.id),
            isNot(asked.map((p) => p.id)),
          );
          await app.markPaths({'check:${s.id}': '4/5'});
          expect(reader.score(s), (right: 4, of: 5));
        case ActStep():
          fail('${s.id}: these paths have none');
      }
    }
    expect(reader.isFinished(path), isTrue);
    // On to what goes deeper, where the subject has more than its chapters.
    expect(reader.next(path)?.id, path.deeper?.steps.firstOrNull?.id);
  });

  test('on the free plan the first step is whole, the others open', () async {
    final AppState app = await _reader();
    final PathReader reader = PathReader(app);
    final LearnPath path = subjectPath('economics')!;
    final List<PathStep> steps = path.steps.toList();
    expect(reader.isLocked(path, steps[0]), isFalse);
    expect(reader.isLocked(path, steps[1]), isTrue);
    expect(reader.isLocked(path, path.chapters.first.steps.last), isTrue);
    Remote.adopt(
      RemoteConfig.parse(
        jsonEncode({
          'schema': 1,
          'hash': 'x',
          'paths': plain['paths'],
          'app': {
            // Every step of cards of its first chapter.
            'tunables': {'path.freeSteps': 4},
          },
        }),
      ),
    );
    final LearnPath again = subjectPath('economics')!;
    expect(again.chapters, hasLength(path.chapters.length));
    expect(reader.isLocked(again, again.steps.elementAt(2)), isFalse);
    expect(reader.isLocked(again, again.chapters.first.steps.last), isFalse);
  });

  /// The build's own document with [flags] and [tunables] of its own.
  void says(
    String hash, {
    Map<String, Object> flags = const {},
    Map<String, Object> tunables = const {},
  }) => Remote.adopt(
    RemoteConfig.parse(
      jsonEncode({
        'schema': 1,
        'hash': hash,
        'paths': plain['paths'],
        'app': {'flags': flags, 'tunables': tunables},
      }),
    ),
  );

  test('on the free plan a step opens once the one before it is done, and '
      'with Astute+ in any order', () async {
    final AppState app = await _reader();
    final PathReader reader = PathReader(app);
    final LearnPath path = subjectPath('economics')!;
    final List<PathStep> steps = path.steps.toList();
    List<int> waiting() => [
      for (final (int i, PathStep s) in steps.indexed)
        if (reader.isWaiting(path, s)) i,
    ];
    void done(PathStep s) => app.pathMarks['done:${s.id}'] = '1';

    expect(waiting(), [for (int i = 1; i < steps.length; i++) i]);
    expect(reader.isShut(path, path.chapters[0]), isFalse);
    expect(reader.isShut(path, path.chapters[1]), isTrue);
    expect(reader.isShut(path, path.deeper!), isTrue);
    done(steps[0]);
    expect(waiting(), [for (int i = 2; i < steps.length; i++) i]);
    // A step done out of its turn, in a day or with Astute+, stays open, and
    // does not open the ones after it.
    done(steps[2]);
    expect(waiting(), [for (int i = 3; i < steps.length; i++) i]);

    // How many more are open, and the order itself, are the document's.
    says('ahead', tunables: {'path.ahead': 2});
    expect(waiting(), [for (int i = 5; i < steps.length; i++) i]);
    says('any order', flags: {'path.inOrder': false});
    expect(waiting(), isEmpty);
    expect(reader.isShut(path, path.chapters[1]), isFalse);

    Remote.reset();
    final AppState plus = await _reader({'knowit.plus': true});
    expect(steps.any((s) => PathReader(plus).isWaiting(path, s)), isFalse);
    expect(PathReader(plus).isShut(path, path.deeper!), isFalse);
  });

  test('a step begun out of its turn stays open, and is not where the path '
      'goes on', () async {
    final AppState app = await _reader();
    final PathReader reader = PathReader(app);
    final LearnPath path = subjectPath('economics')!;
    final CardsStep later = path.chapters[1].steps.first as CardsStep;
    // Cards of it that came up in a day begin nothing.
    app.seenIds.addAll(later.cards.take(2).map((p) => p.id));
    expect(reader.isWaiting(path, later), isTrue);
    app.notePathOpened(
      later.path.genre.id,
      later.path.topicKey,
      later.path.part,
    );
    expect(reader.isWaiting(path, later), isFalse);
    // Its free cards are read, and the first step is free and still to do.
    expect(reader.next(path), same(path.steps.first));
    // Taken in any order, it is the one left halfway.
    says('any order', flags: {'path.inOrder': false});
    expect(reader.next(path), same(later));
  });

  test('a path the server breaks is read from the build', () {
    Remote.adopt(
      RemoteConfig.parse(
        jsonEncode({
          'schema': 1,
          'hash': 'y',
          'paths': {
            'subjects': {
              'economics': {
                'chapters': [
                  {
                    'id': 'a',
                    'title': {'en': 'A'},
                    'steps': ['no_such_theme'],
                  },
                ],
              },
              'maths': {
                'chapters': [
                  {
                    'id': 'only',
                    'title': {'en': 'Only'},
                    'steps': ['statistics', 'no_such_theme', 'statistics'],
                  },
                ],
              },
            },
          },
        }),
      ),
    );
    expect(subjectPath('economics')!.chapters, hasLength(4));
    final LearnPath maths = subjectPath('maths')!;
    expect(maths.chapters, hasLength(1));
    expect(maths.steps.whereType<CardsStep>(), hasLength(1));
    // What it no longer names is still there, further on.
    expect(
      maths.deeper!.steps.map((s) => s.id),
      contains('maths.everyday_maths/1'),
    );
  });

  test('every picture has its colours, and a document’s that has none leaves '
      'the path its own', () {
    for (final LearnPath path in [...everySubjectPath(), ...everySkillPath()]) {
      expect(path.art, isNotNull, reason: path.id);
      expect(path.tone, hasLength(kPathTones), reason: path.id);
    }
    expect(
      pathTone(['#0a141e', ...List.filled(5, '#FFFFFF')])!.first,
      const Color(0xFF0A141E),
    );
    expect(pathTone(List.filled(5, '#0a141e')), isNull);
    expect(pathTone([...List.filled(5, '#0a141e'), 'red']), isNull);
    expect(pathTone('#0a141e'), isNull);

    // Another picture from the server comes with its own colours, or none:
    // never with the ones of the build's.
    void says(Map<String, Object> path) => Remote.adopt(
      RemoteConfig.parse(
        jsonEncode({
          'schema': 1,
          'hash': 'tone-${path.length}',
          'paths': {
            'subjects': {
              'maths': {
                ...path,
                'chapters': [
                  {
                    'id': 'only',
                    'title': {'en': 'Only'},
                    'steps': ['statistics'],
                  },
                ],
              },
            },
          },
        }),
      ),
    );
    final LearnPath ours = subjectPath('maths')!;
    says({'art': 'paths/maths-00000000.webp'});
    expect(subjectPath('maths')!.art, 'paths/maths-00000000.webp');
    expect(subjectPath('maths')!.tone, isNull);
    says({});
    expect(subjectPath('maths')!.art, ours.art);
    expect(subjectPath('maths')!.tone, ours.tone);
  });

  test('every chapter after the first has its shade of its subject, and the '
      'ink reads on it', () {
    double contrast(Color a, Color b) {
      final double x = a.computeLuminance(), y = b.computeLuminance();
      return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
    }

    for (final LearnPath path in everySubjectPath()) {
      final TopicStyle style = kTopics[path.name]!;
      expect(path.chapters.first.shade, isNull, reason: path.id);
      final Set<Color> worn = {style.color};
      for (final PathChapter c in path.chapters.skip(1)) {
        expect(c.shade, isNotNull, reason: '${path.id} ${c.id}');
        expect(worn.add(c.shade!), isTrue, reason: '${path.id} ${c.id}');
        // No worse than the palest of the subjects written in white.
        expect(
          contrast(c.shade!, style.ink),
          greaterThan(3.2),
          reason: '${path.id} ${c.id}',
        );
      }
      expect(path.deeper?.shade, isNull, reason: path.id);
    }
    // A skill's cards are of many subjects, each in its own colour.
    for (final LearnPath path in everySkillPath()) {
      expect(path.chapters.every((c) => c.shade == null), isTrue);
    }
  });

  test('a shade that is no colour is passed over, and the chapter stays', () {
    for (final (Object? said, Color? worn) in <(Object?, Color?)>[
      ('#123456', const Color(0xFF123456)),
      ('blue', null),
      (12, null),
      (null, null),
    ]) {
      Remote.adopt(
        RemoteConfig.parse(
          jsonEncode({
            'schema': 1,
            'hash': 'shade-$said',
            'paths': {
              'subjects': {
                'maths': {
                  'chapters': [
                    {
                      'id': 'only',
                      'title': {'en': 'Only'},
                      'shade': said,
                      'steps': ['statistics'],
                    },
                  ],
                },
              },
            },
          }),
        ),
      );
      expect(subjectPath('maths')!.chapters.single.shade, worn);
    }
  });

  test('your paths: the ones taken up, then the ones asked for', () async {
    final AppState app = await _reader();
    expect(yourPaths(app, ['space', 'art']).map((p) => p.id), ['space', 'art']);
    await app.markPaths({'follow:food': '10', 'follow:skill.money': '20'});
    expect(yourPaths(app, ['space', 'food']).map((p) => p.id), [
      'skill.money',
      'food',
      'space',
    ]);
  });

  test('a chapter on two paths is answered once', () async {
    final PathReader reader = PathReader(await _reader());
    const CheckStep here = CheckStep('economics/prices', [], own: 9);
    const CheckStep there = CheckStep('skill.money/prices', [], own: 9);
    reader.answered(here, [true, true, false, true, true]);
    expect(reader.isDone(there), isTrue);
    expect(reader.score(there), (right: 4, of: 5));
    // Taken again on the other, it is the last time that counts, on both.
    reader.answered(there, [true, true, true, true, true]);
    expect(reader.score(here), (right: 5, of: 5));

    // Asked from the cards, the questions are each path's own.
    reader.answered(const CheckStep('economics/odds', []), [true]);
    expect(reader.isDone(const CheckStep('maths/odds', [])), isFalse);
  });

  test('the marks come back, on this phone and on another', () async {
    final AppState app = await _reader();
    await app.markPaths({'check:economics/prices': '4/5'});
    await CourseProgress.instance.finish('a-lesson');
    final AppState again = AppState();
    await again.init();
    expect(again.pathMarks, {'check:economics/prices': '4/5'});

    final ReaderSnapshot sent = ReaderSnapshot.fromJson(
      jsonDecode(jsonEncode(app.snapshot().toJson())) as Map<String, dynamic>,
    );
    CourseProgress.instance.resetForTests();
    final AppState other = await _reader();
    await other.markPaths({'follow:maths': '5'});
    await other.adopt(mergeSnapshots(other.snapshot(), sent));
    expect(other.pathMarks, {
      'follow:maths': '5',
      'check:economics/prices': '4/5',
    });
    expect(CourseProgress.instance.isDone('a-lesson'), isTrue);
  });
}
