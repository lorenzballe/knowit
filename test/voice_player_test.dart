import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astuto/l10n/app_localizations.dart';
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
    VoicePlayer.audio = false;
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

  group('queue', () {
    test('follows the course until changed by hand', () {
      final VoicePlayer v = VoicePlayer.instance;
      v.debugShow(course, lessons[0]);
      expect(v.queueSet, isFalse);
      expect(v.upcoming.length, lessons.length - 1);
      v.setAutoContinue(false);
      expect(v.upcoming, isEmpty);
      v.setAutoContinue(true);
      v.playNext(VoiceItem.of(course, lessons[5]));
      expect(v.queueSet, isTrue);
      expect(v.upcoming.first.id, lessons[5].id);
      expect(v.upcoming.where((i) => i.id == lessons[5].id).length, 1);
    });
    test('remove, move, add', () {
      final VoicePlayer v = VoicePlayer.instance;
      v.debugShow(course, lessons[0]);
      v.removeFromQueue(0);
      expect(v.upcoming.first.id, lessons[2].id);
      v.moveInQueue(0, 2);
      expect(v.upcoming.map((i) => i.id).take(3), [
        lessons[3].id,
        lessons[4].id,
        lessons[2].id,
      ]);
      const VoiceItem card = VoiceItem(
        id: 'card-1',
        title: 'A card',
        text: 'x',
      );
      v.addToQueue(card);
      expect(v.upcoming.last, card);
      expect(card.minutes, isNull);
    });
    test('next and previous walk the queue', () async {
      final VoicePlayer v = VoicePlayer.instance;
      v.debugShow(course, lessons[0]);
      expect(v.hasPrevious, isFalse);
      await v.skipToNext();
      expect(v.current, lessons[1].id);
      expect(v.history.single.id, lessons[0].id);
      await v.skipToPrevious();
      expect(v.current, lessons[0].id);
      expect(v.upcoming.first.id, lessons[1].id);
      await v.stop();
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
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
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

    testWidgets('never shows without a name', (t) async {
      await t.pumpWidget(app());
      await VoicePlayer.instance.play('blank', 'words', title: '  ');
      await t.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('mini-voice-player')), findsNothing);
      await VoicePlayer.instance.stop();
    });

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
      expect(find.textContaining(course.title), findsOneWidget);
      expect(opacity(t), 1);
    });

    testWidgets("stays over Today's deck, which makes room for it; steps "
        'aside for a screen of cards', (t) async {
      await t.pumpWidget(app());
      VoicePlayer.instance.debugShow(course, lessons[1]);
      await t.pump();
      BookPlayerRoom.todayDeck.value = true;
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(opacity(t), 1);
      BookPlayerRoom.todayDeck.value = false;
      BookPlayerRoom.cardsOpened();
      await t.pump();
      expect(opacity(t), 0);
      BookPlayerRoom.cardsClosed();
      await t.pump();
      expect(opacity(t), 1);
    });

    testWidgets('steps aside for a screen whose foot is its own, as the '
        "paywall's button to buy and its links are", (t) async {
      await t.pumpWidget(app());
      VoicePlayer.instance.debugShow(course, lessons[1]);
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(opacity(t), 1);
      BookPlayerRoom.navigator.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const PlayerAway(child: Scaffold(body: SizedBox())),
        ),
      );
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      expect(opacity(t), 0);
      BookPlayerRoom.navigator.currentState!.pop();
      // The page goes at the end of its way out, and says so after that
      // frame.
      for (int i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(BookPlayerRoom.footTaken.value, 0);
      expect(opacity(t), 1);
    });

    testWidgets('a swipe down stops it and it goes', (t) async {
      await t.pumpWidget(app());
      VoicePlayer.instance.debugShow(course, lessons[1]);
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      await t.fling(
        find.byKey(const ValueKey('mini-voice-player')),
        const Offset(0, 300),
        1500,
      );
      await t.pumpAndSettle();
      expect(VoicePlayer.instance.current, isNull);
      expect(find.byKey(const ValueKey('mini-voice-player')), findsNothing);
    });

    testWidgets('flicked down, it glides all the way off the screen and '
        'only then stops', (t) async {
      // An iPhone's screen, which is where "off the screen" is measured.
      t.view.physicalSize = const Size(402, 874) * 3;
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(app());
      VoicePlayer.instance.debugShow(course, lessons[1]);
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      final Finder mini = find.byKey(const ValueKey('mini-voice-player'));
      // Inside what moves: the capsule's own box stays where it was laid out.
      final Finder face = find.byKey(const ValueKey('mini-voice-open'));
      Duration at = Duration.zero;
      final TestGesture g = await t.startGesture(t.getCenter(face));
      // Past the touch slop, so the drag is the capsule's.
      at += const Duration(milliseconds: 16);
      await g.moveBy(const Offset(0, 20), timeStamp: at);
      await t.pump(const Duration(milliseconds: 16));
      final double held = t.getRect(face).top;
      for (int i = 0; i < 3; i++) {
        at += const Duration(milliseconds: 16);
        await g.moveBy(const Offset(0, 8), timeStamp: at);
        await t.pump(const Duration(milliseconds: 16));
      }
      // It follows the finger.
      expect(t.getRect(face).top, closeTo(held + 24, 1));
      at += const Duration(milliseconds: 16);
      await g.moveBy(const Offset(0, 20), timeStamp: at);
      await g.up(timeStamp: at + const Duration(milliseconds: 4));
      // After the finger, it keeps going down, frame after frame, without
      // stopping part way, until it is under the foot of the screen.
      double last = t.getRect(face).top;
      bool under = false;
      for (int f = 0; f < 40 && !under; f++) {
        await t.pump(const Duration(milliseconds: 16));
        if (face.evaluate().isEmpty) break;
        final double y = t.getRect(face).top;
        expect(y, greaterThan(last), reason: 'stalled on frame $f');
        last = y;
        under = y >= 874;
        if (!under) expect(VoicePlayer.instance.current, isNotNull);
      }
      expect(under, isTrue);
      await t.pump(const Duration(milliseconds: 16));
      await t.pumpAndSettle();
      expect(VoicePlayer.instance.current, isNull);
      expect(mini, findsNothing);
    });

    testWidgets('pulled down a little and let go, it springs back and plays '
        'on', (t) async {
      await t.pumpWidget(app());
      VoicePlayer.instance.debugShow(course, lessons[1]);
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      // Inside what moves: the capsule's own box stays where it was laid out.
      final Finder face = find.byKey(const ValueKey('mini-voice-open'));
      final double rest = t.getRect(face).top;
      final TestGesture g = await t.startGesture(t.getCenter(face));
      // Past the touch slop, then a little further, slowly.
      await g.moveBy(const Offset(0, 20));
      await t.pump(const Duration(milliseconds: 200));
      await g.moveBy(const Offset(0, 10));
      await t.pump(const Duration(milliseconds: 200));
      // Held a little way down, under the finger.
      expect(t.getRect(face).top, closeTo(rest + 10, 1));
      await g.up();
      await t.pumpAndSettle();
      expect(t.getRect(face).top, closeTo(rest, 0.5));
      expect(VoicePlayer.instance.current, lessons[1].id);
    });

    testWidgets('the queue opens in place of the cover, and trims', (t) async {
      await t.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app());
      VoicePlayer.instance.debugShow(course, lessons[1]);
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.byKey(const ValueKey('mini-voice-open')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('now-playing-queue')));
      await t.pumpAndSettle();
      expect(find.text('Playing next'), findsOneWidget);
      expect(find.byKey(ValueKey('queue-${lessons[2].id}')), findsOneWidget);
      await t.tap(find.byKey(ValueKey('queue-more-${lessons[2].id}')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('queue-action-remove')));
      await t.pumpAndSettle();
      expect(find.byKey(ValueKey('queue-${lessons[2].id}')), findsNothing);
      expect(VoicePlayer.instance.upcoming.first.id, lessons[3].id);
    });

    testWidgets('play all queues a course', (t) async {
      await t.pumpWidget(
        MaterialApp(
          theme: buildAstutoTheme(Brightness.dark),
          home: Scaffold(
            body: Center(
              child: PlayAllButton(
                items: [
                  for (final l in lessons.take(3)) VoiceItem.of(course, l),
                ],
              ),
            ),
          ),
        ),
      );
      await t.tap(find.byKey(const ValueKey('play-all')));
      await t.pump();
      final VoicePlayer v = VoicePlayer.instance;
      expect(v.current, lessons[0].id);
      expect(v.queueSet, isTrue);
      expect(v.upcoming.map((i) => i.id), [lessons[1].id, lessons[2].id]);
      await v.stop();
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
      expect(find.byKey(const ValueKey('now-playing-next')), findsOneWidget);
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
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const Scaffold(body: ContinueListeningCard()),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('CONTINUE LISTENING'), findsOneWidget);
    expect(find.text(lessons[2].title), findsOneWidget);
    expect(find.text('4 min left'), findsOneWidget);
  });
}
