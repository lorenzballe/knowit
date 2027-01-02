// The paths of topics as a reader meets them: the map on a subject's page,
// the whole road from its sun to its foot, a lesson of it, and the courses'
// own pages and lessons, which wear the same dress.
//
//   OUT=/some/dir WHO=economics,space ONLY=map,whole,lesson,course,read \
//     DONE=3 AT=<topic id> PAPER=true PLUS=true TONGUE=it TALL=844 WIDE=390 \
//     DPR=2 TEXT=1.3 COURSE=<course id> LESSON=2 DOWN=600 \
//     flutter test tool/whole_shots.dart --update-goldens
//
// DONE is how many lessons of the path are behind; `long` is the whole page
// on one picture; DOWN, how far down a lesson is scrolled.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show debugDisableShadows;
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/courses_screen.dart' show CourseScreen;
import 'package:astuto/courses/lesson_page.dart' show ReadingPage, courseReader;
import 'package:astuto/data/topics.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/paths/paths.dart';
import 'package:astuto/paths/whole.dart';
import 'package:astuto/paths/whole_page.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/subject_home_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/web/card_thumb.dart' show CardThumb;

String _asked(String name, String fallback) =>
    Platform.environment[name] ?? fallback;

final String out = _asked('OUT', 'shots');
final List<String> who = _asked('WHO', 'economics').split(',');
final List<String> only = _asked('ONLY', 'map,whole,lesson').split(',');
final bool paper = _asked('PAPER', '') == 'true';
final bool plus = _asked('PLUS', '') == 'true';
final String tongue = _asked('TONGUE', 'en');
final double tall = double.parse(_asked('TALL', '844'));
final double wide = double.parse(_asked('WIDE', '390'));
final double dpr = double.parse(_asked('DPR', '2'));
final double text = double.parse(_asked('TEXT', '1'));
final int behind = int.parse(_asked('DONE', '0'));
final double down = double.parse(_asked('DOWN', '0'));

final Map<String, ImageProvider> _pictures = {};
ImageProvider _served(Uri url) {
  final List<String> path = url.pathSegments;
  final String rel = path.sublist(path.indexOf('cards') + 1).join('/');
  return _pictures.putIfAbsent(rel, () {
    final File file = File('web/cards/$rel');
    return MemoryImage(
      file.existsSync() ? file.readAsBytesSync() : Uint8List(0),
    );
  });
}

void main() {
  setUpAll(() async {
    for (final e in {
      'Fraunces': 'assets/fonts/Fraunces.ttf',
      'Figtree': 'assets/fonts/Figtree.ttf',
      'MaterialIcons':
          '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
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

  Future<void> settle(WidgetTester tester, [int times = 8]) =>
      tester.runAsync(() async {
        for (int i = 0; i < times; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 40));
          await tester.pump(const Duration(milliseconds: 250));
        }
      });

  Future<void> shot(
    WidgetTester tester,
    String name,
    Widget Function(AppState app) page, {
    double? high,
    double by = 0,
    String scroll = 'lesson-body',
  }) async {
    final double height = high ?? tall;
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final bool small = tall < 700;
    tester.view
      ..physicalSize = Size(wide, height) * dpr
      ..devicePixelRatio = dpr
      ..padding = FakeViewPadding(
        top: (small ? 20 : 47) * dpr,
        bottom: (small ? 0 : 34) * dpr,
      );
    addTearDown(tester.view.reset);
    debugDisableShadows = false;
    CardThumb.image = _served;
    CourseProgress.instance.resetForTests();
    SharedPreferences.setMockInitialValues({
      'knowit.onboarded': true,
      if (plus) 'knowit.plus': true,
    });
    DayGround.on = paper;
    final AppState app = AppState();
    await tester.runAsync(() async {
      await app.init();
      courseReader = app;
      for (final String subject in who) {
        final LearnPath path = subjectPath(subject)!;
        // Seen before: it opens where the reader is.
        app.pathMarks['seen:${path.id}'] = '1';
        for (final PathStep s in path.steps.take(behind)) {
          if (s is ReadStep) {
            await CourseProgress.instance.finish(s.topic.readKey(s.at));
          }
        }
      }
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(tongue),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(paper ? Brightness.light : Brightness.dark),
          debugShowCheckedModeBanner: false,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(text)),
              child: page(app),
            ),
          ),
        ),
      );
    });
    await settle(tester);
    if (by > 0) {
      await tester.drag(
        find.byKey(ValueKey(scroll)),
        Offset(0, -by),
        warnIfMissed: false,
      );
      await settle(tester);
    }
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/$name.png'),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 8));
    debugDefaultTargetPlatformOverride = null;
    debugDisableShadows = true;
  }

  final String as =
      '${paper ? 'light' : 'dark'}${tongue == 'en' ? '' : '-$tongue'}';
  for (final String id in who) {
    if (only.contains('map')) {
      testWidgets('$id map', (t) async {
        await shot(
          t,
          '$id-map-$as',
          (app) => SubjectHomeScreen(app: app, topicKey: id),
        );
      });
    }
    if (only.contains('whole')) {
      testWidgets('$id whole', (t) async {
        await shot(
          t,
          '$id-whole-$as',
          (app) => WholePathPage(
            app: app,
            path: subjectPath(id)!,
            chapter: _asked('AT', '').isEmpty ? null : _asked('AT', ''),
          ),
        );
      });
    }
    if (only.contains('long')) {
      testWidgets('$id long', (t) async {
        final PathWhole whole = subjectPath(id)!.whole!;
        await shot(
          t,
          '$id-long-$as',
          (app) => WholePathPage(app: app, path: subjectPath(id)!),
          high: whole.tall * wide / kWholeGrid + 97 + 152,
        );
      });
    }
    if (only.contains('lesson')) {
      testWidgets('$id lesson', (t) async {
        final List<ReadStep> all = subjectPath(
          id,
        )!.steps.whereType<ReadStep>().toList();
        final ReadStep step = all[behind];
        await shot(
          t,
          '$id-lesson-$behind-$as',
          (app) =>
              ReadingPage(course: step.topic.courseIn(tongue), at: step.at),
          by: down,
        );
      });
    }
  }
  final String asked = _asked('COURSE', '');
  Course course() => asked.isEmpty
      ? kCourses.first
      : kCourses.firstWhere((c) => c.id == asked);
  if (only.contains('course')) {
    testWidgets('a course', (t) async {
      await shot(
        t,
        'course-$as${asked.isEmpty ? '' : '-$asked'}',
        (app) => CourseScreen(course: course()),
        by: down,
        scroll: 'course-lessons',
      );
    });
  }
  if (only.contains('read')) {
    final int at = int.parse(_asked('LESSON', '0'));
    testWidgets('a lesson of a course', (t) async {
      await shot(
        t,
        'read-$as-$at-${down.round()}${asked.isEmpty ? '' : '-$asked'}',
        (app) => ReadingPage(course: course(), at: at),
        high: _asked('LONG', '').isEmpty ? null : double.parse(_asked('LONG', '')),
        by: down,
      );
    });
  }
}
