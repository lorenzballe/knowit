// The news and the courses read aloud by the server (lib/sync/
// voice_clip_client.dart, functions/src/voice.ts): what the phone asks, how
// it reads the answer, and what the reader is told past their day's clips.
//
// With SHOTS=<dir>, the limit sheet is also drawn on a 402x874 phone (status
// bar 62, home indicator 34), free and Astute+, light and dark, into <dir>.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/books/player_room.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/voice.dart';
import 'package:astuto/courses/voice_limit_sheet.dart';
import 'package:astuto/courses/voice_player_view.dart';
import 'package:astuto/sync/voice_clip_client.dart';
import 'package:astuto/theme.dart';

void main() {
  final Course course = kCourses[0];
  final Lesson lesson = course.lessons.first;
  final List<VoiceAsk> asked = [];
  final List<int> partsAsked = [];

  setUp(() {
    VoiceMotion.enabled = false;
    VoicePlayer.audio = false;
    SharedPreferences.setMockInitialValues({});
    VoiceMemory.instance.reset();
    VoicePlayer.instance.debugReset();
    BookPlayerRoom.reset();
    VoiceClipClient.resetForTest();
    VoiceClipClient.reachable = () => true;
    asked.clear();
    partsAsked.clear();
  });

  tearDown(VoiceClipClient.resetForTest);

  void answer(VoiceReply Function(VoiceAsk) with_) {
    VoiceClipClient.call = (VoiceAsk a, int part) async {
      asked.add(a);
      partsAsked.add(part);
      return with_(a);
    };
  }

  group('the ask', () {
    test('names ids, never words', () {
      expect(const VoiceAsk.lesson('economics-0-0').toJson(), {
        'kind': 'lesson',
        'lesson': 'economics-0-0',
      });
      expect(const VoiceAsk.news(['a', 'b']).toJson(), {
        'kind': 'news',
        'stories': ['a', 'b'],
      });
      expect(const VoiceAsk.news(['a'], brief: true).toJson(), {
        'kind': 'news',
        'stories': ['a'],
        'brief': true,
      });
    });
  });

  group('the answer', () {
    test('a clip', () {
      final VoiceReply r = VoiceClipClient.read({
        'url': 'https://firebasestorage.googleapis.com/v0/b/x/o/voice%2Fk.mp3',
        'seconds': 42,
      });
      expect(r, isA<VoiceClip>());
      expect((r as VoiceClip).seconds, 42);
    });

    test('the limit, with the plan and when the day turns', () {
      final VoiceReply free = VoiceClipClient.read({
        'none': 'limit',
        'plan': 'free',
        'perDay': 5,
        'resets': '2026-12-16T00:00:00.000Z',
      });
      expect(free, isA<VoiceLimit>());
      expect((free as VoiceLimit).plus, isFalse);
      expect(free.resets, DateTime.utc(2026, 12, 16));
      expect(free.perDay, 5);
      for (final String plan in ['plus', 'trial']) {
        final VoiceReply r = VoiceClipClient.read({
          'none': 'limit',
          'plan': plan,
          'resets': '2026-12-16T00:00:00.000Z',
        });
        expect((r as VoiceLimit).plus, isTrue, reason: plan);
      }
    });

    test('nothing to play, and why', () {
      VoiceWhyNot why(Map<String, Object?> m) =>
          (VoiceClipClient.read(m) as VoiceNone).why;
      expect(why({'none': 'not-configured'}), VoiceWhyNot.notConfigured);
      expect(why({'none': 'nothing'}), VoiceWhyNot.nothing);
      expect(
        why({'none': 'unavailable', 'why': 'spent'}),
        VoiceWhyNot.unavailable,
      );
      expect(
        why({'none': 'unavailable', 'why': 'address', 'until': 'tomorrow'}),
        VoiceWhyNot.tomorrow,
      );
      expect(why({'url': 'http://insecure'}), VoiceWhyNot.unavailable);
      expect(VoiceClipClient.read(null), isA<VoiceNone>());
    });

    test(
      'a clip given is kept for the sitting: heard again, not asked',
      () async {
        answer((_) => VoiceClip(url: Uri.parse('https://x/clip.mp3')));
        await VoiceClipClient.clipFor(const VoiceAsk.lesson('l-1'));
        await VoiceClipClient.clipFor(const VoiceAsk.lesson('l-1'));
        expect(asked, hasLength(1));
      },
    );
  });

  group('the player', () {
    test('a lesson asks the server for the lesson, by its id', () async {
      answer((_) => VoiceClip(url: Uri.parse('https://x/clip.mp3')));
      await VoicePlayer.instance.playLesson(course, lesson);
      expect(asked.single, VoiceAsk.lesson(lesson.id));
      expect(VoicePlayer.instance.current, lesson.id);
      expect(VoicePlayer.instance.notice.value, isNull);
    });

    test('a story asks for the story', () async {
      answer((_) => VoiceClip(url: Uri.parse('https://x/clip.mp3')));
      await VoicePlayer.instance.play(
        'news-1',
        'words',
        title: 'Headline',
        ask: const VoiceAsk.news(['news-1']),
      );
      expect(asked.single, const VoiceAsk.news(['news-1']));
    });

    test('past the day, the player lets go and the limit is raised', () async {
      answer(
        (_) => VoiceLimit(plus: false, resets: DateTime.utc(2026, 12, 16)),
      );
      await VoicePlayer.instance.playLesson(course, lesson);
      expect(VoicePlayer.instance.current, isNull);
      expect(VoicePlayer.instance.miniShown, isFalse);
      final VoiceNotice? n = VoicePlayer.instance.notice.value;
      expect(n?.limit?.plus, isFalse);
    });

    test('not available: the player lets go, said calmly', () async {
      answer((_) => const VoiceNone(VoiceWhyNot.unavailable));
      await VoicePlayer.instance.play(
        'news-1',
        'words',
        ask: const VoiceAsk.news(['news-1']),
      );
      expect(VoicePlayer.instance.current, isNull);
      expect(VoicePlayer.instance.notice.value?.unavailable, isTrue);
    });

    test('a connection past its day is told when it is back', () {
      final VoiceNotice n = VoiceNotice.of(
        const VoiceNone(VoiceWhyNot.tomorrow),
      );
      expect((n.unavailable, n.tomorrow, n.offline), (true, true, false));
      expect(
        VoiceNotice.of(const VoiceNone(VoiceWhyNot.unavailable)).offline,
        isFalse,
      );
    });

    test('a text the server does not hold is not heard', () async {
      answer((_) => VoiceClip(url: Uri.parse('https://x/clip.mp3')));
      await VoicePlayer.instance.play('free-text', 'anything at all');
      expect(asked, isEmpty);
      expect(VoicePlayer.instance.notice.value?.unavailable, isTrue);
    });
  });

  group('a part at a time', () {
    const int parts = 6;
    const List<int> chars = [900, 900, 900, 900, 900, 600];

    /// Answers every part of a long lesson, or [refuse] for the parts it names.
    void long({Map<int, VoiceReply> refuse = const {}}) {
      VoiceClipClient.call = (VoiceAsk a, int part) async {
        asked.add(a);
        partsAsked.add(part);
        return refuse[part] ??
            VoiceClip(
              url: Uri.parse('https://x/part-$part.mp3'),
              seconds: 60,
              part: part,
              parts: parts,
              partChars: chars,
            );
      };
    }

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('the ask names the part; an older ask names none', () {
      expect(const VoiceAsk.lesson('l').toJson(part: 2), {
        'kind': 'lesson',
        'lesson': 'l',
        'part': 2,
      });
      expect(const VoiceAsk.lesson('l').toJson().containsKey('part'), isFalse);
      final VoiceClip c = VoiceClipClient.read({
        'url': 'https://x/p.mp3',
        'seconds': 58,
        'part': 1,
        'parts': 3,
        'partChars': [900, 900, 400],
        'totalChars': 2200,
      }) as VoiceClip;
      expect((c.part, c.parts), (1, 3));
      expect(c.partChars, [900, 900, 400]);
      // A server from before the parts: one part, the whole.
      final VoiceClip whole = VoiceClipClient.read({
        'url': 'https://x/w.mp3',
        'seconds': 400,
      }) as VoiceClip;
      expect((whole.part, whole.parts), (0, 1));
    });

    test('the first part plays, the next is asked for while it plays, '
        'and no further', () async {
      long();
      await VoicePlayer.instance.playLesson(course, lesson);
      await settle();
      final VoicePlayer v = VoicePlayer.instance;
      expect(partsAsked, [0, 1]);
      expect(v.partCount, parts);
      expect(v.partPlaying, 0);
      // The whole is shown: five minutes and forty seconds, told from the
      // characters at the pace of the parts heard.
      expect(v.duration, const Duration(seconds: 340));
      expect(v.notice.value, isNull);
    });

    test('a seek past the parts made asks for that part only', () async {
      long();
      await VoicePlayer.instance.playLesson(course, lesson);
      await settle();
      final VoicePlayer v = VoicePlayer.instance;
      await v.seek(const Duration(minutes: 3, seconds: 30));
      await settle();
      expect(v.partPlaying, 3);
      expect(v.position, const Duration(minutes: 3, seconds: 30));
      expect(partsAsked, [0, 1, 3, 4]);
      // Back fifteen seconds from the start of a part: into the one before,
      // asked for now.
      await v.seek(const Duration(minutes: 3));
      await v.skip(const Duration(seconds: -15));
      await settle();
      expect(v.partPlaying, 2);
      expect(v.position, const Duration(minutes: 2, seconds: 45));
      expect(partsAsked, [0, 1, 3, 4, 2]);
      // Back to a part had: not asked again.
      await v.seek(const Duration(seconds: 10));
      expect(v.partPlaying, 0);
      expect(partsAsked, [0, 1, 3, 4, 2]);
    });

    test('a lesson picks up where the reader stopped, in its part', () async {
      long();
      await VoiceMemory.instance.load();
      await VoiceMemory.instance.remember(
        lesson.id,
        const Duration(minutes: 2, seconds: 32),
        const Duration(seconds: 340),
      );
      await VoicePlayer.instance.playLesson(course, lesson);
      await settle();
      final VoicePlayer v = VoicePlayer.instance;
      expect(v.partPlaying, 2);
      expect(v.position, const Duration(minutes: 2, seconds: 30));
      expect(partsAsked, [0, 2, 3]);
    });

    test('a later part not to be had: it stops where it got to, and says '
        'why', () async {
      long(
        refuse: {
          1: VoiceLimit(plus: false, resets: DateTime.utc(2026, 12, 17)),
        },
      );
      await VoicePlayer.instance.playLesson(course, lesson);
      await settle();
      final VoicePlayer v = VoicePlayer.instance;
      // Asked ahead and refused: nothing said yet, the first part plays.
      expect(v.notice.value, isNull);
      expect(v.current, lesson.id);
      await v.debugPartEnded();
      expect(v.notice.value?.limit, isNotNull);
      expect(v.current, lesson.id, reason: 'kept, to pick up later');
      expect(v.playing, isFalse);
      expect(v.loading, isFalse);
    });

    test('a short story is one part, asked once', () async {
      answer((_) => VoiceClip(url: Uri.parse('https://x/clip.mp3')));
      await VoicePlayer.instance.play(
        'news-1',
        'words',
        ask: const VoiceAsk.news(['news-1']),
      );
      await settle();
      expect(partsAsked, [0]);
      expect(VoicePlayer.instance.partCount, 1);
    });

    test('a part given is kept for the sitting, part by part', () async {
      long();
      await VoiceClipClient.clipFor(const VoiceAsk.lesson('l-1'), part: 2);
      await VoiceClipClient.clipFor(const VoiceAsk.lesson('l-1'), part: 2);
      await VoiceClipClient.clipFor(const VoiceAsk.lesson('l-1'), part: 3);
      expect(partsAsked, [2, 3]);
    });
  });

  group('the parts in time', () {
    test('told from characters, then from what is known', () {
      final VoiceParts p = VoiceParts([1500, 1500, 750]);
      expect(p.total, const Duration(seconds: 250));
      expect(p.partAt(const Duration(seconds: 150)), (
        1,
        const Duration(seconds: 50),
      ));
      p.known[0] = const Duration(seconds: 120);
      // The pace of the part heard: 12.5 characters a second.
      expect(p.lengthOf(1), const Duration(seconds: 120));
      expect(p.total, const Duration(seconds: 300));
      expect(p.partAt(const Duration(hours: 1)), (
        2,
        const Duration(seconds: 60),
      ));
      expect(VoiceParts().count, 1);
    });
  });

  group('the sheet', () {
    Widget host({Brightness b = Brightness.light}) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(b),
      navigatorKey: BookPlayerRoom.navigator,
      navigatorObservers: [BookPlayerRoom.routes],
      builder: (context, child) =>
          VoicePlayerHost(child: child ?? const SizedBox.shrink()),
      home: const Scaffold(body: SizedBox.expand()),
    );

    testWidgets('free: today is heard, Astute+ offered', (tester) async {
      await tester.pumpWidget(host());
      answer(
        (_) => VoiceLimit(plus: false, resets: DateTime.utc(2026, 12, 16)),
      );
      unawaited(VoicePlayer.instance.playLesson(course, lesson));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('voice-limit-free')), findsOneWidget);
      expect(find.text("That's today's free listening"), findsOneWidget);
      expect(find.text('Keep listening with Astute+'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('voice-limit-not-now')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('voice-limit-free')), findsNothing);
      expect(VoicePlayer.instance.notice.value, isNull);
    });

    testWidgets('Astute+: when it is back, nothing to buy', (tester) async {
      await tester.pumpWidget(host());
      final DateTime resets = DateTime.now().add(const Duration(days: 1));
      answer((_) => VoiceLimit(plus: true, resets: resets));
      unawaited(VoicePlayer.instance.playLesson(course, lesson));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('voice-limit-plus')), findsOneWidget);
      expect(
        find.textContaining('Listening is back tomorrow at'),
        findsOneWidget,
      );
      expect(find.text('Keep listening with Astute+'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('voice-limit-ok')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('voice-limit-plus')), findsNothing);
    });

    testWidgets('no connection is said as such, with what to do', (
      tester,
    ) async {
      await tester.pumpWidget(host());
      answer((_) => const VoiceNone(VoiceWhyNot.later));
      unawaited(
        VoicePlayer.instance.play(
          'news-1',
          'words',
          ask: const VoiceAsk.news(['news-1']),
        ),
      );
      await tester.pumpAndSettle();
      expect(VoicePlayer.instance.current, isNull);
      expect(find.text("Can't reach Astute right now"), findsOneWidget);
      expect(
        find.text('Check your connection, then tap play again.'),
        findsOneWidget,
      );
    });

    testWidgets('later today reads "at"', (tester) async {
      late String said;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              said = VoiceNoticeSheet.backAt(
                context,
                DateTime(2026, 12, 15, 16),
                DateTime(2026, 12, 15, 9),
              );
              return const SizedBox();
            },
          ),
        ),
      );
      expect(said, 'at 4:00 PM');
    });

    testWidgets('every language lays the sheet out', (tester) async {
      tester.view.physicalSize = const Size(320, 640) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      for (final Locale locale in AppLocalizations.supportedLocales) {
        for (final (VoiceNotice n, bool upsell) in [
          (
            VoiceNotice.limit(
              VoiceLimit(plus: false, resets: DateTime.utc(2026, 12, 16)),
            ),
            true,
          ),
          (
            VoiceNotice.limit(
              VoiceLimit(plus: true, resets: DateTime.utc(2026, 12, 16)),
            ),
            false,
          ),
          (const VoiceNotice.unavailable(), false),
          (const VoiceNotice.unavailable(offline: true), false),
          (const VoiceNotice.unavailable(tomorrow: true), false),
        ]) {
          await tester.pumpWidget(
            MaterialApp(
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: buildAstutoTheme(Brightness.light),
              home: Scaffold(
                body: Align(
                  alignment: Alignment.bottomCenter,
                  child: VoiceNoticeSheet(
                    notice: n,
                    upsell: upsell,
                    now: DateTime(2026, 12, 15, 9),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull, reason: '$locale');
        }
      }
    });

    final String? shots = Platform.environment['SHOTS'];
    for (final Brightness b in Brightness.values) {
      for (final bool free in [true, false]) {
        testWidgets(
          'shot: ${free ? 'free' : 'plus'} ${b.name}',
          skip: shots == null,
          (tester) async {
            tester.view.physicalSize = const Size(402, 874) * 3;
            tester.view.devicePixelRatio = 3;
            tester.view.padding = const FakeViewPadding(
              top: 62 * 3,
              bottom: 34 * 3,
            );
            tester.view.viewPadding = const FakeViewPadding(
              top: 62 * 3,
              bottom: 34 * 3,
            );
            addTearDown(tester.view.reset);
            final GlobalKey shot = GlobalKey();
            await tester.pumpWidget(
              RepaintBoundary(
                key: shot,
                child: MaterialApp(
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  theme: buildAstutoTheme(b),
                  debugShowCheckedModeBanner: false,
                  navigatorKey: BookPlayerRoom.navigator,
                  navigatorObservers: [BookPlayerRoom.routes],
                  builder: (context, child) =>
                      VoicePlayerHost(child: child ?? const SizedBox.shrink()),
                  home: Builder(
                    builder: (context) {
                      final Palette p = context.p;
                      return Scaffold(
                        backgroundColor: p.surface,
                        body: SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              course.title,
                              style: AppText.display(size: 34, color: p.ink),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
            await tester.runAsync(() async {
              for (final String f in ['Fraunces', 'Figtree', 'MaterialIcons']) {
                await _loadFont(f);
              }
            });
            answer(
              (_) => VoiceLimit(
                plus: !free,
                resets: DateTime.now().add(const Duration(hours: 20)),
              ),
            );
            unawaited(VoicePlayer.instance.playLesson(course, lesson));
            await tester.pumpAndSettle();
            await tester.runAsync(() async {
              final RenderRepaintBoundary boundary =
                  shot.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary;
              final image = await boundary.toImage(pixelRatio: 3);
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              final File out = File(
                '$shots/voice-limit-${free ? 'free' : 'plus'}-${b.name}.png',
              )..createSync(recursive: true);
              out.writeAsBytesSync(bytes!.buffer.asUint8List());
            });
          },
        );
      }
    }
  });
}

Future<void> _loadFont(String family) async {
  final String path = family == 'MaterialIcons'
      ? '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'
      : 'assets/fonts/$family.ttf';
  final File f = File(path);
  if (!f.existsSync()) return;
  final FontLoader loader = FontLoader(family)
    ..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
  await loader.load();
}
