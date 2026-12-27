// ignore_for_file: invalid_use_of_visible_for_testing_member
// Lessons heard: the small player over a tab, "Now playing", the sleep
// timer, and the lock screen's artwork.
//
//   flutter test tool/audio_shots.dart --update-goldens
//   SHOTS=/some/folder LANG_SHOT=it,de DPR=3 flutter test tool/audio_shots.dart --update-goldens
//
// Written to assets/brand/audio/, or to SHOTS; in English, or once for each
// language LANG_SHOT names, whose code then goes before the picture's name.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugDisableShadows;
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/books/player_room.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/courses_screen.dart'
    show CourseScreen, CourseTile;
import 'package:astuto/courses/voice.dart';
import 'package:astuto/courses/voice_player_view.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/theme.dart';

final String _out = Platform.environment['SHOTS'] ?? '../assets/brand/audio';
final List<String> _langs = (Platform.environment['LANG_SHOT'] ?? '')
    .split(',')
    .where((l) => l.isNotEmpty)
    .toList();
final double _ratio = double.parse(Platform.environment['DPR'] ?? '1');

Future<void> _loadFonts() async {
  for (final e in {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
    'packages/cupertino_icons/CupertinoIcons':
        '${Platform.environment['HOME']}/.pub-cache/hosted/pub.dev/cupertino_icons-1.0.9/assets/CupertinoIcons.ttf',
    'MaterialIcons':
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  }.entries) {
    final loader = FontLoader(e.key);
    final bytes = await File(e.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

/// A stand-in for the app's floating tab bar, as Android draws it.
class _TabBar extends StatelessWidget {
  const _TabBar();

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    Widget tab(IconData i, String l, bool lit) => Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(i, size: 24, color: lit ? p.ink : p.inkFaint),
          const SizedBox(height: 2),
          Text(
            l,
            style: AppText.body(
              size: 11,
              weight: FontWeight.w600,
              color: lit ? p.ink : p.inkFaint,
            ),
          ),
        ],
      ),
    );
    return Positioned(
      left: 22,
      right: 22,
      bottom: 34 + 8,
      height: 58,
      child: Container(
        decoration: BoxDecoration(
          color: p.surfaceRaised.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(29),
          border: Border.all(color: p.ink.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            tab(Icons.wb_sunny_outlined, 'Today', false),
            tab(Icons.explore, 'Explore', true),
            tab(Icons.person_outline_rounded, 'Profile', false),
          ],
        ),
      ),
    );
  }
}

class _Explore extends StatelessWidget {
  const _Explore();

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Scaffold(
      backgroundColor: p.surface,
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.only(top: 62 + 10, bottom: 200),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                child: Text(
                  'Explore',
                  style: AppText.display(size: 34, color: p.ink),
                ),
              ),
              const ContinueListeningCard(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                child: Text(
                  'Courses',
                  style: AppText.display(size: 22, color: p.ink),
                ),
              ),
              for (final Course c in [kCourses[3], kCourses[4]])
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: SizedBox(
                    height: 196,
                    child: CourseTile(course: c, onTap: () {}),
                  ),
                ),
            ],
          ),
          const _TabBar(),
        ],
      ),
    );
  }
}

void main() {
  // Courses are published with the site; these shots use the tests' fixture,
  // or the document COURSES names (web/courses/courses.json).
  CourseCatalog.adopt(
    CoursesDoc.parse(
      File(Platform.environment['COURSES'] ?? 'test/data/courses_fixture.json')
          .readAsStringSync(),
    ),
  );
  setUpAll(() async {
    VoiceMotion.enabled = false;
    VoicePlayer.audio = false;
    await _loadFonts();
  });

  const Size phone = Size(402, 874);
  final Course course = kCourses[2];
  final Lesson lesson = course.lessons[2];

  // The language of the pictures being taken; empty for the phone's own.
  String lang = '';

  Future<void> frame(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = phone * _ratio;
    tester.view.devicePixelRatio = _ratio;
    // Real shadows: the test binding draws them as hard slabs otherwise.
    debugDisableShadows = false;
    BookPlayerRoom.reset();
    VoiceMemory.instance.reset();
    VoicePlayer.instance.debugReset();
    SharedPreferences.setMockInitialValues({
      'knowit.voice.positions': '{"${lesson.id}": 134000}',
      'knowit.voice.lengths': '{"${lesson.id}": 372000}',
      'knowit.voice.last': lesson.id,
    });
    await tester.pumpWidget(
      MaterialApp(
        locale: lang.isEmpty ? null : Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        debugShowCheckedModeBanner: false,
        navigatorKey: BookPlayerRoom.navigator,
        navigatorObservers: [BookPlayerRoom.routes],
        builder: (context, child) => MediaQuery(
          data: const MediaQueryData(
            size: phone,
            padding: EdgeInsets.only(top: 62, bottom: 34),
            viewPadding: EdgeInsets.only(top: 62, bottom: 34),
          ),
          child: VoicePlayerHost(child: child ?? const SizedBox.shrink()),
        ),
        home: home,
      ),
    );
    await VoiceMemory.instance.load();
    VoicePlayer.instance.debugShow(
      course,
      lesson,
      at: const Duration(minutes: 2, seconds: 14),
      length: const Duration(minutes: 6, seconds: 12),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> snap(WidgetTester tester, String name) async {
    // The covers are pictures: read for real, then given their frame.
    for (int i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 90)),
      );
      await tester.pump(const Duration(milliseconds: 120));
    }
    try {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$_out/${lang.isEmpty ? '' : '$lang-'}$name.png'),
      );
    } finally {
      debugDisableShadows = true;
    }
  }

  for (final String l in _langs.isEmpty ? [''] : _langs) {
    String named(String title) => l.isEmpty ? title : '$title, $l';

    testWidgets(named('mini player over a tab'), (t) async {
      lang = l;
      await frame(t, const _Explore());
      await snap(t, 'mini-player');
    });

    testWidgets(named('now playing'), (t) async {
      lang = l;
      await frame(t, const _Explore());
      await t.tap(find.byKey(const ValueKey('mini-voice-open')));
      await t.pumpAndSettle();
      await snap(t, 'now-playing');
    });

    testWidgets(named('now playing, the queue'), (t) async {
      lang = l;
      await frame(t, const _Explore());
      VoicePlayer.instance.setSleep(after: const Duration(minutes: 30));
      VoicePlayer.instance.playNext(
        VoiceItem.of(kCourses[4], kCourses[4].lessons[0]),
      );
      VoicePlayer.instance.addToQueue(
        const VoiceItem(
          id: 'card-octopus',
          title: 'Why an octopus has three hearts',
          text: '',
        ),
      );
      await t.tap(find.byKey(const ValueKey('mini-voice-open')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('now-playing-queue')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      await snap(t, 'now-playing-queue');
      VoicePlayer.instance.cancelSleep();
    });

    testWidgets(named('now playing, a queued lesson\'s menu'), (t) async {
      lang = l;
      await frame(t, const _Explore());
      await t.tap(find.byKey(const ValueKey('mini-voice-open')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('now-playing-queue')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(ValueKey('queue-more-${course.lessons[3].id}')));
      await t.pumpAndSettle();
      await snap(t, 'queue-menu');
    });

    testWidgets(named('play all on a course'), (t) async {
      lang = l;
      await frame(t, CourseScreen(course: kCourses[4]));
      VoicePlayer.instance.debugReset();
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      await snap(t, 'play-all');
    });

    testWidgets(named('now playing, scrubbing'), (t) async {
      lang = l;
      await frame(t, const _Explore());
      await t.tap(find.byKey(const ValueKey('mini-voice-open')));
      await t.pumpAndSettle();
      final Finder bar = find.byKey(const ValueKey('now-playing-seek'));
      final TestGesture g = await t.startGesture(t.getCenter(bar));
      await g.moveBy(const Offset(40, 0));
      await g.moveBy(const Offset(30, 0));
      await t.pumpAndSettle();
      await snap(t, 'now-playing-scrubbing');
      await g.up();
      await t.pumpAndSettle();
    });

    testWidgets(named('sleep timer'), (t) async {
      lang = l;
      await frame(t, const _Explore());
      VoicePlayer.instance.setSleep(after: const Duration(minutes: 15));
      await t.tap(find.byKey(const ValueKey('mini-voice-open')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('now-playing-sleep')));
      await t.pumpAndSettle();
      await snap(t, 'sleep-timer');
      VoicePlayer.instance.cancelSleep();
    });
  }

  testWidgets('covers', (t) async {
    await t.binding.setSurfaceSize(const Size(402, 560));
    t.view.devicePixelRatio = 1;
    await t.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ColoredBox(
          color: Colors.black,
          child: Center(
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final int i in [0, 4, 9, 13, 21, 25, 33, 38, 45])
                  CourseCover(
                    spec: CoverSpec.of(kCourses[i % kCourses.length]),
                    size: 118,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$_out/covers.png'),
    );
  });

  testWidgets('lock screen artwork', (t) async {
    await t.binding.setSurfaceSize(const Size(402, 402));
    t.view.devicePixelRatio = 1;
    await t.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Center(
          child: CourseCover(spec: CoverSpec.of(course), size: 402, radius: 0),
        ),
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$_out/lock-screen-artwork.png'),
    );
  });
}
