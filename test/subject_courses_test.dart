// A subject's courses page (SubjectCoursesScreen): the hero reaches the top,
// each course is a numbered card, the course in progress offers Continue,
// and nothing overflows on a small phone, in either theme.
// SHOTS=<dir> writes screenshots there.
//
//   flutter test test/subject_courses_test.dart

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/courses_screen.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/mix_screen.dart' show kMixSubjects;
import 'package:astuto/theme.dart';

Future<void> _fonts() async {
  const faces = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
  };
  for (final face in faces.entries) {
    final loader = FontLoader(face.key);
    final bytes = await File(face.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

void main() {
  const sizes = {'402x874': Size(402, 874), '375x667': Size(375, 667)};
  for (final String subject in ['maths', 'economics']) {
    for (final String theme in ['dark', 'light']) {
      for (final size in sizes.entries) {
        testWidgets('$subject courses, $theme, ${size.key}', (tester) async {
          await tester.runAsync(_fonts);
          tester.view.physicalSize = size.value * 3;
          tester.view.devicePixelRatio = 3;
          tester.view.padding = FakeViewPadding(
            top: (size.value.height > 700 ? 62 : 20) * 3,
            bottom: (size.value.height > 700 ? 34 : 0) * 3,
          );
          addTearDown(tester.view.reset);
          SharedPreferences.setMockInitialValues({});
          final List<Course> courses = coursesOf(subject);
          // Maths has its second course under way; Economics is untouched.
          if (subject == 'maths') {
            for (final l in courses[1].lessons.take(5)) {
              await tester.runAsync(() => CourseProgress.instance.finish(l.id));
            }
          }
          final GlobalKey frame = GlobalKey();
          await tester.pumpWidget(
            RepaintBoundary(
              key: frame,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                locale: const Locale('en'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                theme: buildAstutoTheme(
                  theme == 'dark' ? Brightness.dark : Brightness.light,
                ),
                home: SubjectCoursesScreen(
                  subject: kMixSubjects.firstWhere((s) => s.key == subject),
                ),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull);
          expect(find.byKey(const ValueKey('courses-back')), findsOneWidget);
          expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
          expect(
            find.byKey(ValueKey('course-${courses.first.id}')),
            findsOneWidget,
          );
          expect(find.text('01'), findsOneWidget);
          expect(
            find.byKey(ValueKey('course-continue-${courses[1].id}')),
            subject == 'maths' ? findsOneWidget : findsNothing,
          );
          // The hero's wash starts at the very top of the screen.
          final Rect list = tester.getRect(
            find.byKey(const ValueKey('subject-courses')),
          );
          expect(list.top, 0);

          final String? dir = Platform.environment['SHOTS'];
          if (dir != null) {
            await tester.runAsync(() async {
              final r =
                  frame.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary;
              final image = await r.toImage(pixelRatio: 2);
              final png = await image.toByteData(format: ImageByteFormat.png);
              File('$dir/$subject-$theme-${size.key}.png')
                  .writeAsBytesSync(png!.buffer.asUint8List());
            });
          }
          // Scroll to the foot: still nothing overflows.
          await tester.drag(
            find.byKey(const ValueKey('subject-courses')),
            const Offset(0, -1200),
          );
          await tester.pump(const Duration(milliseconds: 400));
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
