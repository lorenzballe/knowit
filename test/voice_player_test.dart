import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/books/player_room.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/voice.dart';
import 'package:astuto/courses/voice_player_view.dart';
import 'package:astuto/theme.dart';

void main() {
  final Course course = kCourses[3];
  final List<Lesson> lessons = course.lessons;

  setUp(() {
    VoiceMotion.enabled = false;
    SharedPreferences.setMockInitialValues({});
    VoiceMemory.instance.reset();
    VoicePlayer.instance.debugReset();
    BookPlayerRoom.reset();
  });

  group('resume position', () {
    test('picks up two seconds back', () {
      expect(
        resumePoint(const Duration(seconds: 90), const Duration(minutes: 5)),
        const Duration(seconds: 88),
      );
    });
    test('from the top when barely begun or all but finished', () {
      expect(
        resumePoint(const Duration(seconds: 2), const Duration(minutes: 5)),
        Duration.zero,
      );
      expect(
        resumePoint(
          const Duration(minutes: 4, seconds: 57),
          const Duration(minutes: 5),
        ),
        Duration.zero,
      );
    });

    test('is kept per lesson, across a restart', () async {
      await VoiceMemory.instance.load();
      await VoiceMemory.instance.remember(
        lessons[2].id,
        const Duration(seconds: 75),
        const Duration(minutes: 6),
      );
      VoiceMemory.instance.reset();
      await VoiceMemory.instance.load();
      expect(
        VoiceMemory.instance.positionOf(lessons[2].id),
        const Duration(seconds: 75),
      );
      expect(VoiceMemory.instance.positionOf(lessons[1].id), Duration.zero);
      final ListenedLesson? last = VoiceMemory.instance.last;
      expect(last?.lesson.id, lessons[2].id);
      expect(last?.course.id, course.id);
      expect(last?.share, closeTo(75 / 360, 0.001));
    });

    test('a lesson heard to the end is no longer offered', () async {
      await VoiceMemory.instance.load();
      await VoiceMemory.instance.remember(
        lessons[0].id,
        const Duration(seconds: 30),
        const Duration(minutes: 6),
      );
      await VoiceMemory.instance.finished(lessons[0].id);
      expect(VoiceMemory.instance.last, isNull);
      expect(VoiceMemory.instance.positionOf(lessons[0].id), Duration.zero);
    });
  });

  group('next lesson', () {
    test('follows in the course, across its parts', () {
      expect(nextLessonOf(course, lessons[0])?.id, lessons[1].id);
      final int endOfPart = course.parts.first.lessons.length - 1;
      expect(
        nextLessonOf(course, lessons[endOfPart])?.id,
        lessons[endOfPart + 1].id,
      );
      expect(nextLessonOf(course, lessons.last), isNull);
    });
    test('up next is the rest of the course', () {
      expect(upNextOf(course, lessons[3]).length, lessons.length - 4);
      expect(upNextOf(course, lessons.last), isEmpty);
    });
    test('the player knows its next and names the course', () {
      final VoicePlayer v = VoicePlayer.instance;
      v.debugShow(course, lessons[4]);
      expect(v.next?.id, lessons[5].id);
      expect(v.subtitle, 'Astute · ${course.title}');
      expect(findLesson(lessons[4].id)?.$1.id, course.id);
    });
  });

  group('sleep timer', () {
    test('set, at the end, and off', () {
      final VoicePlayer v = VoicePlayer.instance;
      v.setSleep(after: const Duration(minutes: 15));
      expect(v.sleepLeft!.inMinutes, greaterThanOrEqualTo(14));
      v.setSleep(atEnd: true);
      expect(v.sleepLeft, isNull);
      expect(v.sleepAtEnd, isTrue);
      v.cancelSleep();
      expect(v.sleepAtEnd, isFalse);
    });
    test('speeds go round', () {
      expect(VoicePlayer.speeds.first, 0.8);
      expect(VoicePlayer.speeds.last, 2);
      expect(speedLabel(1), '1×');
      expect(speedLabel(1.25), '1.25×');
      expect(speedLabel(0.8), '0.8×');
    });
  });

  group('mini-player', () {
    Widget app() => MaterialApp(
      theme: buildAstutoTheme(Brightness.dark),
      navigatorKey: BookPlayerRoom.navigator,
      navigatorObservers: [BookPlayerRoom.routes],
      builder: (context, child) =>
          VoicePlayerHost(child: child ?? const SizedBox.shrink()),
      home: const Scaffold(body: SizedBox.expand()),
    );

    double opacity(WidgetTester t) => t
        .widget<AnimatedOpacity>(
          find
              .ancestor(
                of: find.byType(AnimatedSlide),
                matching: find.byType(AnimatedOpacity),
              )
              .first,
        )
        .opacity;

    testWidgets('hidden while nothing plays', (t) async {
      await t.pumpWidget(app());
      await t.pump();
      expect(find.byKey(const ValueKey('mini-voice-player')), findsNothing);
    });

    testWidgets('shows a lesson with its course', (t) async {
      await t.pumpWidget(app());
      VoicePlayer.instance.debugShow(course, lessons[1]);
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('mini-voice-player')), findsOneWidget);
      expect(find.text(lessons[1].title), findsOneWidget);
      expect(find.text(course.title), findsOneWidget);
      expect(opacity(t), 1);
    });

    testWidgets("steps aside for Today's deck and a card", (t) async {
      await t.pumpWidget(app());
      VoicePlayer.instance.debugShow(course, lessons[1]);
      await t.pump();
      BookPlayerRoom.todayDeck.value = true;
      await t.pump();
      expect(opacity(t), 0);
      BookPlayerRoom.todayDeck.value = false;
      BookPlayerRoom.cardsOpened();
      await t.pump();
      expect(opacity(t), 0);
      BookPlayerRoom.cardsClosed();
      await t.pump();
      expect(opacity(t), 1);
    });

    testWidgets('the cross stops it and it goes', (t) async {
      await t.pumpWidget(app());
      VoicePlayer.instance.debugShow(course, lessons[1]);
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.byKey(const ValueKey('mini-voice-stop')));
      await t.pump();
      expect(VoicePlayer.instance.current, isNull);
      expect(find.byKey(const ValueKey('mini-voice-player')), findsNothing);
    });

    testWidgets('a tap opens Now playing, with up next', (t) async {
      await t.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app());
      VoicePlayer.instance.debugShow(course, lessons[1]);
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.byKey(const ValueKey('mini-voice-open')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('now-playing')), findsOneWidget);
      expect(find.text('Up next'), findsWidgets);
      // Under the sheet, the small player steps aside.
      expect(opacity(t), 0);
    });
  });

  testWidgets('continue listening offers the last lesson', (t) async {
    SharedPreferences.setMockInitialValues({
      'knowit.voice.positions': '{"${lessons[2].id}": 120000}',
      'knowit.voice.lengths': '{"${lessons[2].id}": 360000}',
      'knowit.voice.last': lessons[2].id,
    });
    await t.pumpWidget(
      MaterialApp(
        theme: buildAstutoTheme(Brightness.dark),
        home: const Scaffold(body: ContinueListeningCard()),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('CONTINUE LISTENING'), findsOneWidget);
    expect(find.text(lessons[2].title), findsOneWidget);
    expect(find.text('4 min left'), findsOneWidget);
  });
}
