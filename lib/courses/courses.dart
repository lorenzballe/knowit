/// Courses: long paths on the main themes of each subject, lesson by lesson,
/// each lesson read, heard or watched. Three courses a subject, sixteen
/// lessons a course, in three parts.
///
/// The lessons' words are placeholders for now, written so a build can be
/// tried end to end; the voice and the films come from the voice service
/// (lib/courses/voice.dart), and until it is switched on a test clip plays.
library;

import 'package:flutter/material.dart';

import '../screens/mix_screen.dart' show MixSubject, kMixSubjects;

/// How a lesson is taken.
enum LessonKind { read, listen, watch }

/// One lesson.
@immutable
class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.kind,
    required this.minutes,
    required this.paragraphs,
  });

  final String id;
  final String title;
  final LessonKind kind;
  final int minutes;
  final List<String> paragraphs;

  /// Everything the voice reads.
  String get script => [title, ...paragraphs].join('\n\n');
}

/// One part of a course: a handful of lessons under a name.
@immutable
class CoursePart {
  const CoursePart(this.title, this.lessons);
  final String title;
  final List<Lesson> lessons;
}

/// One course.
@immutable
class Course {
  const Course({
    required this.id,
    required this.subject,
    required this.title,
    required this.line,
    required this.parts,
  });

  final String id;
  final MixSubject subject;
  final String title;
  final String line;
  final List<CoursePart> parts;

  List<Lesson> get lessons => [for (final p in parts) ...p.lessons];
  int get minutes => lessons.fold(0, (s, l) => s + l.minutes);
  Color get color => subject.color;
}

/// The three main themes of each subject, with the line under each.
const Map<String, List<(String, String)>> _themes = {
  'economics': [
    ('How money works', 'From barter to banks to the coins in your phone.'),
    ('Markets and prices', 'Why things cost what they cost.'),
    ('Booms and crashes', 'The great crises, and what they taught.'),
  ],
  'sport': [
    ('The science of speed', 'What makes a body fast.'),
    ('Great rivalries', 'The duels that changed their sport.'),
    ('How the games were born', 'Football, tennis, the Olympics: the start.'),
  ],
  'nature': [
    ('How a forest lives', 'Roots, fungi and the trees that talk.'),
    ('Animal minds', 'What animals know, and how we found out.'),
    ('The oceans', 'The deep, the currents, the life in them.'),
  ],
  'science': [
    ('The big ideas', 'Atoms, energy, evolution: the pillars.'),
    ('Great experiments', 'The tests that changed what we know.'),
    ('How science goes wrong', 'Errors, frauds, and how they get caught.'),
  ],
  'maths': [
    ('Numbers you meet every day', 'Percentages, odds, averages.'),
    ('The beauty of shapes', 'Geometry from Euclid to fractals.'),
    ('Infinity and paradoxes', 'Where maths stops making sense.'),
  ],
  'language': [
    ('Where words come from', 'The stories hidden in what we say.'),
    ('How languages change', 'From Latin to Italian, and on.'),
    ('Writing that works', 'Clear sentences, strong arguments.'),
  ],
  'technology': [
    ('How the internet works', 'Cables, packets and the cloud.'),
    ('Inventions that changed us', 'Print, steam, the chip.'),
    ('AI, plainly', 'What it does, and what it cannot.'),
  ],
  'space': [
    ('The solar system', 'A tour, planet by planet.'),
    ('Stars and black holes', 'How stars live and die.'),
    ('The race to space', 'Sputnik, Apollo, and what comes next.'),
  ],
  'philosophy': [
    ('The great questions', 'Who we are, what we can know.'),
    ('Ethics for real life', 'How to choose well.'),
    ('Thinkers who changed the world', 'From Socrates to today.'),
  ],
  'cinema': [
    ('How films are made', 'From the script to the screen.'),
    ('The language of the camera', 'Shots, cuts and why they move us.'),
    ('Films that made history', 'The classics, and why they last.'),
  ],
  'psychology': [
    ('How the mind tricks us', 'Biases and shortcuts.'),
    ('Memory', 'How we remember, and why we forget.'),
    ('Habits', 'How they form, and how to change them.'),
  ],
  'music': [
    ('How music works', 'Rhythm, harmony, melody.'),
    ('The story of pop', 'From blues to streaming.'),
    ('The great composers', 'Bach, Mozart, Beethoven and more.'),
  ],
  'weird_facts': [
    ('Strange but true', 'Facts that sound made up.'),
    ('Odd history', 'The stranger side of the past.'),
    ('Nature is weird', 'Creatures that break the rules.'),
  ],
  'art': [
    ('How to look at a painting', 'What to notice, and why.'),
    ('Movements of art', 'From the Renaissance to now.'),
    ('Masterpieces up close', 'The works everyone knows.'),
  ],
  'pop_culture': [
    ('Icons', 'The people who shaped an era.'),
    ('How trends spread', 'Memes, fashions and fads.'),
    ('Games and play', 'From board games to video games.'),
  ],
  'human_body': [
    ('The body as a machine', 'Heart, lungs, muscles.'),
    ('The brain', 'How it works, and how to keep it well.'),
    ('Sleep', 'Why we sleep, and what it does.'),
  ],
  'medicine': [
    ('How medicine began', 'From leeches to vaccines.'),
    ('Germs and immunity', 'The war inside us.'),
    ('Reading health news', 'What studies really say.'),
  ],
  'food': [
    ('The science of cooking', 'What heat does to food.'),
    ('Food around the world', 'Dishes and their stories.'),
    ('Eating well', 'What the evidence says.'),
  ],
  'history': [
    ('Ancient Rome', 'Rise, empire and fall.'),
    ('The modern world', 'Revolutions that made today.'),
    ('The world wars', 'Causes, turns and what followed.'),
  ],
  'life': [
    ('Money for real life', 'Saving, spending, borrowing.'),
    ('Better decisions', 'Thinking clearly when it counts.'),
    ('Getting along', 'Talking, listening, and people.'),
  ],
};

const List<String> _partNames = [
  'The basics',
  'Going deeper',
  'The big picture',
];

const List<String> _lessonStems = [
  'Where it all starts',
  'The first surprise',
  'A story to remember',
  'The key idea',
  'How we found out',
  'A common mistake',
  'The numbers behind it',
  'A closer look',
  'What changed everything',
  'The people involved',
  'An open question',
  'Seeing it in daily life',
  'The hardest part',
  'Putting it together',
  'What experts disagree on',
  'What to remember',
];

/// Placeholder words, the same shape as a real lesson: a hook, the idea,
/// an example, what to keep.
List<String> _placeholder(String course, String lesson) => [
  'This is a sample lesson from "$course". The real text will be written '
      'and checked before launch, with its sources.',
  '$lesson: here the lesson opens with a question that makes you curious, '
      'then explains the idea in plain words, one step at a time.',
  'Then comes an example from real life, so the idea sticks. A good example '
      'is worth more than a page of definitions.',
  'Finally, one sentence to remember, and a link to the next lesson.',
];

LessonKind _kindAt(int i) => switch (i % 4) {
  1 => LessonKind.listen,
  3 => LessonKind.watch,
  _ => LessonKind.read,
};

/// Every course, subject by subject, in the subjects' own order.
final List<Course> kCourses = [
  for (final MixSubject s in kMixSubjects)
    for (final (int t, (String, String) theme)
        in (_themes[s.key] ?? const <(String, String)>[]).indexed)
      _course(s, t, theme.$1, theme.$2),
];

Course _course(MixSubject s, int t, String title, String line) {
  final String id = '${s.key}-$t';
  int n = 0;
  final List<CoursePart> parts = [];
  for (int p = 0; p < _partNames.length; p++) {
    final int count = p == 0 ? 6 : 5;
    parts.add(
      CoursePart(_partNames[p], [
        for (int i = 0; i < count; i++)
          () {
            final int k = n++;
            final LessonKind kind = _kindAt(k);
            final String name = _lessonStems[k % _lessonStems.length];
            return Lesson(
              id: '$id-$k',
              title: name,
              kind: kind,
              minutes: switch (kind) {
                LessonKind.read => 3,
                LessonKind.listen => 6,
                LessonKind.watch => 4,
              },
              paragraphs: _placeholder(title, name),
            );
          }(),
      ]),
    );
  }
  return Course(id: id, subject: s, title: title, line: line, parts: parts);
}

/// The courses of subject [key].
List<Course> coursesOf(String key) => [
  for (final c in kCourses)
    if (c.subject.key == key) c,
];
