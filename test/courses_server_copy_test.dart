// The server reads a lesson aloud from its own copy of the courses
// (functions/data/courses.json, functions/src/voice.ts), never from words a
// phone sends. This keeps that copy the app's own: it fails, naming the
// fix, while the two differ.
//
// Write the copy again with:
//   UPDATE_COURSES=1 flutter test test/courses_server_copy_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:astuto/courses/courses.dart';

String coursesJson() {
  final Map<String, Object?> doc = {
    'note':
        'Written from lib/courses/courses.dart by '
        'test/courses_server_copy_test.dart; read by functions/src/voice.ts.',
    'courses': [
      for (final Course c in kCourses)
        {
          'id': c.id,
          'title': c.title,
          'lessons': [
            for (final Lesson l in c.lessons)
              {'id': l.id, 'title': l.title, 'paragraphs': l.paragraphs},
          ],
        },
    ],
  };
  return '${const JsonEncoder.withIndent(' ').convert(doc)}\n';
}

void main() {
  test('the server reads the lessons the app has', () {
    final File file = File('functions/data/courses.json');
    final String want = coursesJson();
    if (Platform.environment['UPDATE_COURSES'] == '1') {
      file.writeAsStringSync(want);
    }
    expect(
      file.existsSync() ? file.readAsStringSync() : '',
      want,
      reason:
          'functions/data/courses.json differs from lib/courses/courses.dart: '
          'UPDATE_COURSES=1 flutter test test/courses_server_copy_test.dart',
    );
  });

  test('the script the app reads is the title then the paragraphs', () {
    final Lesson l = kCourses.first.lessons.first;
    expect(l.script, [l.title, ...l.paragraphs].join('\n\n'));
  });
}
