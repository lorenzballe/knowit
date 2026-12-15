// Courses: the list, a course, a lesson of each kind.
//
//   flutter test tool/courses_shots.dart --update-goldens
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/courses_screen.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/theme.dart';

Future<void> _loadFonts() async {
  for (final e in {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
  }.entries) {
    final loader = FontLoader(e.key);
    final bytes = await File(e.value).readAsBytes();
    loader.addFont(Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
    await loader.load();
  }
}

void main() {
  // Courses are published with the site; these shots use the tests' fixture.
  CourseCatalog.adopt(
    CoursesDoc.parse(File('test/data/courses_fixture.json').readAsStringSync()),
  );
  setUpAll(_loadFonts);
  const Size phone = Size(402, 874);
  Future<void> shot(WidgetTester tester, Widget w, String name) async {
    await tester.binding.setSurfaceSize(phone);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        debugShowCheckedModeBanner: false,
        home: MediaQuery(
          data: const MediaQueryData(
            size: phone,
            padding: EdgeInsets.only(top: 62, bottom: 34),
          ),
          child: w,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(find.byWidget(w), matchesGoldenFile('shots/$name.png'));
  }

  final Course c = kCourses[2];
  testWidgets('list', (t) => shot(t, const CoursesScreen(), 'courses-list'));
  testWidgets('course', (t) => shot(t, CourseScreen(course: c), 'course'));
  testWidgets('course progressed', (t) async {
    SharedPreferences.setMockInitialValues({
      'knowit.courses.done': [for (final l in c.lessons.take(3)) l.id],
    });
    await CourseProgress.instance.load();
    for (final l in c.lessons.take(3)) {
      await CourseProgress.instance.finish(l.id);
    }
    await shot(t, CourseScreen(course: c), 'course-progressed');
  });
  for (final k in LessonKind.values) {
    testWidgets('lesson $k', (t) => shot(
      t,
      LessonScreen(course: c, lesson: c.lessons.firstWhere((l) => l.kind == k)),
      'lesson-${k.name}',
    ));
  }
}
