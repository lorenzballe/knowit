// The courses' pictures (lib/courses/cover_print.dart): the build carries
// those of the courses it ships with; a printed book shows its own and nothing
// over it, its page the one of its own shape, a lesson its scene; the lock
// screen and the player follow.
//
//   flutter test test/course_cover_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:astuto/courses/course_box.dart';
import 'package:astuto/courses/course_catalog.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/cover.dart';
import 'package:astuto/courses/cover_print.dart';
import 'package:astuto/courses/lesson_page.dart';
import 'package:astuto/courses/lesson_stops.dart';
import 'package:astuto/courses/voice_background.dart';
import 'package:astuto/courses/voice_player_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every picture [c] names.
Iterable<String> _pictures(Course c) sync* {
  yield* [?c.front, ?c.head];
  for (final Lesson l in c.lessons) {
    if (l.art case final String art) yield art;
    yield* [for (final d in l.stops.whereType<LessonDrawing>()) d.art];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final Course sleep = CourseCatalog.embedded.courses.firstWhere(
    (c) => c.id == 'body-sleep',
  );

  setUp(() {
    CourseCatalog.adopt(
      CoursesDoc.parse(File('web/courses/courses.json').readAsStringSync()),
    );
  });
  tearDown(CourseCatalog.reset);

  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      home: Center(child: SizedBox(width: 200, height: 299, child: child)),
    ),
  );

  test(
    'the build carries every picture of the courses it ships with',
    () async {
      final List<Course> all = CourseCatalog.embedded.courses;
      expect(all, isNotEmpty);
      for (final Course c in all) {
        expect(c.front, isNotNull, reason: c.id);
        expect(c.head, isNotNull, reason: c.id);
        for (final String ref in _pictures(c)) {
          expect(coursePicture(ref), isA<AssetImage>(), reason: ref);
          final bytes = await rootBundle.load('web/cards/$ref');
          expect(bytes.lengthInBytes, greaterThan(20000), reason: ref);
        }
      }
      // One published after the build comes from the site.
      expect(
        coursePicture('courses/covers/body-sleep-front-00000000.webp'),
        isNot(isA<AssetImage>()),
      );
    },
  );

  testWidgets('a printed book has its picture and nothing over it', (
    tester,
  ) async {
    await pump(
      tester,
      CourseCloth(
        color: sleep.color,
        seed: sleep.id,
        child: CourseObject(course: sleep),
      ),
    );
    final CoverPrint print = tester.widget(find.byType(CoverPrint));
    expect(print.ref, courseById(sleep.id)!.front);
    expect(find.byType(SvgPicture), findsNothing);
    expect(find.byType(SubjectObject), findsNothing);
    expect(coverShadow(sleep.id, 20), isNull);
  });

  testWidgets('its page has the picture of its own shape', (tester) async {
    await pump(
      tester,
      CourseCloth(
        color: sleep.color,
        seed: sleep.id,
        page: true,
        child: const SizedBox(),
      ),
    );
    final CoverPrint print = tester.widget(find.byType(CoverPrint));
    expect(print.ref, courseById(sleep.id)!.head);
    expect(print.shape, kHeadShape);
  });

  testWidgets('a course with no picture keeps the cover the app draws', (
    tester,
  ) async {
    CourseCatalog.reset();
    final Course plain = kCourses.first;
    expect(plain.front, isNull);
    await pump(
      tester,
      CourseCloth(
        color: plain.color,
        seed: plain.id,
        child: CourseObject(course: plain),
      ),
    );
    expect(find.byType(CoverPrint), findsNothing);
    expect(find.byType(SubjectObject), findsOneWidget);
  });

  testWidgets('a lesson shows its scene over its course\'s colour, which stays '
      'where the picture cannot be had', (tester) async {
    await pump(
      tester,
      LessonArt(course: sleep, lesson: courseById(sleep.id)!.lessons.first),
    );
    final CoverPrint scene = tester.widget(find.byType(CoverPrint));
    expect(scene.shape, kSceneShape);
    expect(scene.under, isNotNull);

    const Key under = ValueKey('under');
    await pump(
      tester,
      const CoverPrint(
        'courses/nowhere-00000000.webp',
        under: ColoredBox(key: under, color: Colors.red),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(under), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the lock screen shows the foot of the cover', (tester) async {
    await tester.runAsync(() async {
      final png = await VoiceArtworkFile.renderArtwork(
        CoverSpec.of(courseById(sleep.id)!),
        600,
      );
      final ui.Codec codec = await ui.instantiateImageCodec(
        png!.buffer.asUint8List(),
      );
      final ui.Image image = (await codec.getNextFrame()).image;
      expect((image.width, image.height), (600, 600));
      // A picture, not one colour: its corners and its middle differ.
      final raw = (await image.toByteData())!;
      final Set<int> seen = {
        for (final (int x, int y) in [(20, 20), (300, 200), (300, 560)])
          raw.getUint32((y * 600 + x) * 4),
      };
      expect(seen, hasLength(3));
    });
  });

  testWidgets('the player stands on the course\'s own colour, still', (
    tester,
  ) async {
    await pump(tester, CoverWash(cover: CoverSpec.of(courseById(sleep.id)!)));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CoverPrint), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
    final BoxDecoration ground =
        tester
                .widgetList<DecoratedBox>(find.byType(DecoratedBox))
                .first
                .decoration
            as BoxDecoration;
    expect(
      (ground.gradient! as LinearGradient).colors.first,
      Color.lerp(sleep.color, Colors.black, 0.22),
    );
  });
}
