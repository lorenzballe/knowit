/// The paths as the build carries them: every subject and every skill has
/// one, whole, and the reader's place in it follows what they read.
library;

import 'dart:convert';
import 'dart:ui' show Color;

import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/skills.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/paths/paths.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/reader_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _reader([Map<String, Object> kept = const {}]) async {
  SharedPreferences.setMockInitialValues(kept);
  final AppState app = AppState();
  await app.init();
  return app;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Remote.adopt(Remote.embedded);
    CourseProgress.instance.resetForTests();
  });
  tearDown(Remote.reset);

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
          expect(
            last.cards.length,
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

  test('the next step follows the reader', () async {
    final AppState app = await _reader();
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

    // One begun further on and left halfway comes first.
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
      }
    }
    expect(reader.isFinished(path), isTrue);
    expect(reader.next(path)!.id, path.deeper!.steps.first.id);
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
          'app': {
            'tunables': {'path.freeSteps': 3},
          },
        }),
      ),
    );
    // The document says nothing of the paths: they are the build's own.
    final LearnPath again = subjectPath('economics')!;
    expect(again.chapters, hasLength(path.chapters.length));
    expect(reader.isLocked(again, again.steps.elementAt(2)), isFalse);
    expect(reader.isLocked(again, again.chapters.first.steps.last), isFalse);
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
