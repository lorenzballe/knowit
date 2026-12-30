// The courses as a reader meets them, everywhere they show: the shelf, the
// page of all of them, a course's page, a lesson from its head to its
// sources, the course's end, the skill's and the subject's pages, and what
// plays while a lesson is heard.
//
//   flutter test tool/course_shots.dart --update-goldens \
//     --dart-define=OUT=/some/dir [--dart-define=DOC=web/courses/courses.json]
//     [--dart-define=ONLY=next] [--name light]
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/courses/course_box.dart';
import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/courses_screen.dart';
import 'package:astuto/courses/cover.dart';
import 'package:astuto/courses/lesson_page.dart';
import 'package:astuto/courses/voice_background.dart';
import 'package:astuto/data/skills.dart';
import 'package:astuto/explore/blocks/core/learn_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/skills_hub_screen.dart';
import 'package:astuto/screens/subject_home_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';

const String out = String.fromEnvironment('OUT', defaultValue: 'shots');
const String doc = String.fromEnvironment(
  'DOC',
  defaultValue: 'web/courses/courses.json',
);
const String only = String.fromEnvironment('ONLY');
const bool small = bool.fromEnvironment('SMALL');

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
    CourseCatalog.adopt(CoursesDoc.parse(File(doc).readAsStringSync()));
  });

  Future<void> settle(WidgetTester tester) => tester.runAsync(() async {
    for (int i = 0; i < 6; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 200));
    }
  });

  Future<void> shot(
    WidgetTester tester,
    Brightness b,
    String name,
    Widget Function(AppState app) page, {
    Size? phone,
    Finder? to,
    bool plus = false,
  }) async {
    // As on the iPhone: its own back arrow, its own way of scrolling.
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final Size size =
        phone ?? (small ? const Size(320, 568) : const Size(390, 844));
    tester.view
      ..physicalSize = size * 3
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'knowit.onboarded': true,
      if (plus) 'knowit.plus': true,
    });
    final AppState app = AppState();
    await tester.runAsync(() async {
      await app.init();
      courseReader = app;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(b),
          debugShowCheckedModeBanner: false,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                padding: EdgeInsets.only(
                  top: small ? 20 : 47,
                  bottom: small ? 0 : 34,
                ),
              ),
              child: page(app),
            ),
          ),
        ),
      );
    });
    await settle(tester);
    if (to != null) {
      await tester.runAsync(() async {
        await tester.ensureVisible(to);
        await tester.pump(const Duration(seconds: 1));
      });
      await settle(tester);
    }
    await tester.pump(const Duration(seconds: 1));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/$name-${b.name}.png'),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    debugDefaultTargetPlatformOverride = null;
  }

  final List<String> ids = [
    for (final f in Directory('tool/courses/src').listSync())
      if (f.path.endsWith('.json'))
        f.uri.pathSegments.last.replaceAll('.json', ''),
  ]..sort();

  void group(
    String kind,
    String title,
    Future<void> Function(WidgetTester) go,
  ) {
    if (only.isEmpty || only.split(',').contains(kind)) testWidgets(title, go);
  }

  for (final Brightness b in [Brightness.dark, Brightness.light]) {
    group('all', 'all ${b.name}', (t) async {
      await shot(t, b, 'all', (app) => MiniCoursesScreen(app: app));
    });
    group('shelf', 'shelf ${b.name}', (t) async {
      await shot(
        t,
        b,
        'shelf',
        (app) => Builder(
          builder: (context) {
            final Size box = courseBoxSize(context);
            final List<Course> all = shelfCourses();
            return Scaffold(
              backgroundColor: context.p.surface,
              body: Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: LearnRow(
                    height: box.height,
                    gap: 10,
                    count: all.length,
                    builder: (context, i) => SizedBox(
                      width: box.width,
                      child: LearnCourseCard(course: all[i], onTap: () {}),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        phone: const Size(390, 270),
      );
    });
    for (final String id in ids) {
      Course find1() => courseById(id)!;
      group('page', 'page $id ${b.name}', (t) async {
        await shot(t, b, 'page-$id', (app) => CourseScreen(course: find1()));
        // Two lessons in: their ticks.
        CourseProgress.instance.resetForTests([
          for (final l in find1().lessons.take(2)) l.id,
        ]);
        addTearDown(CourseProgress.instance.resetForTests);
        await shot(t, b, 'page-$id-mid', (app) => CourseScreen(course: find1()));
      });
      group('head', 'head $id ${b.name}', (t) async {
        for (int i = 0; i < find1().lessons.length; i++) {
          await shot(
            t,
            b,
            'head-$id-$i',
            (app) => ReadingPage(course: find1(), at: i),
          );
        }
      });
      group('next', 'next $id ${b.name}', (t) async {
        for (int i = 0; i < find1().lessons.length; i++) {
          await shot(
            t,
            b,
            'next-$id-$i',
            (app) => ReadingPage(course: find1(), at: i),
            to: find.byKey(const ValueKey('lesson-sources')).evaluate().isEmpty
                ? find.byKey(const ValueKey('lesson-done'))
                : find.byKey(const ValueKey('lesson-sources')),
          );
        }
      });
      group('end', 'end $id ${b.name}', (t) async {
        await shot(t, b, 'end-$id', (app) => CourseEndPage(course: find1()));
      });
    }
    group('skill', 'skill ${b.name}', (t) async {
      await shot(
        t,
        b,
        'skill',
        (app) => SkillScreen(app: app, skill: Skill.values.first),
        phone: const Size(390, 1300),
      );
    });
    group('subject', 'subject ${b.name}', (t) async {
      await shot(
        t,
        b,
        'subject',
        (app) => SubjectHomeScreen(app: app, topicKey: 'economics'),
        phone: const Size(390, 2000),
        plus: true,
      );
    });
    group('covers', 'covers ${b.name}', (t) async {
      await shot(
        t,
        b,
        'covers',
        (app) => Builder(
          builder: (context) => ColoredBox(
            color: context.p.surface,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final Course c in kCourses) ...[
                    CourseCover(spec: CoverSpec.of(c), size: 200, radius: 14),
                    CourseCover(spec: CoverSpec.of(c), size: 54, radius: 8),
                    CourseCover(spec: CoverSpec.of(c), size: 40, radius: 8),
                  ],
                ],
              ),
            ),
          ),
        ),
        phone: const Size(720, 680),
      );
    });
  }

  group('lock', 'lock screen', (t) async {
    await t.runAsync(() async {
      for (final Course c in kCourses) {
        final ByteData? png = await VoiceArtworkFile.renderArtwork(
          CoverSpec.of(c),
          600,
        );
        File('$out/lock-${c.id}.png')
          ..parent.createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      }
    });
  });
}
