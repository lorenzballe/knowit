// The courses as they are published: the shelf's books, the page of all of
// them, each course's own page and each lesson's head.
//
//   flutter test tool/course_art_shots.dart --update-goldens \
//     --dart-define=OUT=/some/dir --dart-define=LIGHT=true
//
// LESSONS=false leaves the lessons out.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/courses_screen.dart';
import 'package:astuto/courses/lesson_page.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/theme.dart';

const String out = String.fromEnvironment('OUT', defaultValue: 'shots');
const bool light = bool.fromEnvironment('LIGHT');
const bool lessons = bool.fromEnvironment('LESSONS', defaultValue: true);
const double ratio = 3;

void main() {
  setUpAll(() async {
    for (final e in {
      'Fraunces': 'assets/fonts/Fraunces.ttf',
      'Figtree': 'assets/fonts/Figtree.ttf',
    }.entries) {
      final loader = FontLoader(e.key);
      final bytes = await File(e.value).readAsBytes();
      loader.addFont(
        Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
      );
      await loader.load();
    }
    CourseCatalog.adopt(
      CoursesDoc.parse(File('web/courses/courses.json').readAsStringSync()),
    );
  });

  Future<void> shot(WidgetTester tester, Widget w, String name) async {
    const Size phone = Size(390, 844);
    tester.view
      ..physicalSize = phone * ratio
      ..devicePixelRatio = ratio;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(light ? Brightness.light : Brightness.dark),
          debugShowCheckedModeBanner: false,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(padding: const EdgeInsets.only(top: 59, bottom: 34)),
              child: w,
            ),
          ),
        ),
      );
      // The drawings are read off the page's own thread.
      for (int i = 0; i < 6; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 60));
        await tester.pump(const Duration(milliseconds: 200));
      }
    });
    await tester.pump(const Duration(seconds: 1));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/$name.png'),
    );
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets('all', (t) => shot(t, const CoursesScreen(), 'all'));
  final List<String> ids = [
    for (final f in Directory('tool/courses/src').listSync())
      if (f.path.endsWith('.json'))
        f.uri.pathSegments.last.replaceAll('.json', ''),
  ]..sort();
  for (final String id in ids) {
    Course find() => kCourses.firstWhere((c) => c.id == id);
    testWidgets(id, (t) async {
      final Course c = find();
      await shot(t, CourseScreen(course: c), 'course-$id');
      for (int i = 0; lessons && i < c.lessons.length; i++) {
        await shot(t, ReadingPage(course: c, at: i), 'lesson-$id-$i');
      }
    });
  }
}
