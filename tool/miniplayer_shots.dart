// ignore_for_file: invalid_use_of_visible_for_testing_member
// Photographs the docked mini player over a stand-in for Explore and the
// app's own tab bar: a news story, a book, a lesson restored paused, on a 390 by 844 phone, dark and light.
//
//   flutter test tool/miniplayer_shots.dart --update-goldens
//
// A camera, not a check: the pictures land in tool/shots/miniplayer/.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show debugDisableShadows;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/books/book_player_view.dart' show bookPlayerRoom;
import 'package:astuto/books/player_room.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/mini_dock.dart';
import 'package:astuto/data/books.dart';
import 'package:astuto/explore/blocks/core/books_block.dart' show BookCover;
import 'package:astuto/main.dart' show debugTabBar;
import 'package:astuto/courses/voice.dart';
import 'package:astuto/courses/voice_player_view.dart';
import 'package:astuto/data/news_paper.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/theme.dart';

import '../test/explore/core_harness.dart';

const String _lang = String.fromEnvironment('NEWS_LANG', defaultValue: 'it');

void _phone(WidgetTester tester) {
  final view = tester.view;
  view.physicalSize = const Size(390, 844) * 3;
  view.devicePixelRatio = 3;
  view.padding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
  view.viewPadding = view.padding;
  addTearDown(view.reset);
}

/// A stand-in for Explore, as the reader sees it: a search field, shelves
/// of cards with names and lines under them, running on under the bar,
/// and the app's own floating tab bar at its foot.
class _Page extends StatelessWidget {
  const _Page();

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final double top = MediaQuery.paddingOf(context).top;
    Widget shelf(String name, List<(Color, String, String)> cards) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
          child: Text(
            name,
            style: AppText.display(
              size: 21,
              weight: FontWeight.w700,
              color: p.ink,
            ),
          ),
        ),
        SizedBox(
          height: 214,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              for (final (Color c, String t, String s) in cards)
                Container(
                  width: 158,
                  margin: const EdgeInsets.only(right: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 150,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [c, Color.lerp(c, Colors.black, 0.35)!],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 14,
                          weight: FontWeight.w600,
                          color: p.ink,
                        ),
                      ),
                      Text(
                        s,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(size: 12.5, color: p.inkMuted),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    return Scaffold(
      backgroundColor: p.surface,
      extendBody: true,
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          0,
          top + 8,
          0,
          120 + bookPlayerRoom(context),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Esplora',
              style: AppText.display(
                size: 34,
                weight: FontWeight.w700,
                color: p.ink,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 40,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: p.ink.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.centerLeft,
            child: Text(
              'Cerca argomenti, libri, corsi',
              style: AppText.body(size: 15, color: p.inkFaint),
            ),
          ),
          shelf('Libri in 15 minuti', const [
            (Color(0xFF8A5A3C), 'Sapiens', 'Yuval Noah Harari'),
            (Color(0xFF2F5D8A), 'Pensieri lenti e veloci', 'Daniel Kahneman'),
            (Color(0xFF4F7A4A), 'Il gene egoista', 'Richard Dawkins'),
          ]),
          shelf('Corsi', const [
            (Color(0xFF3D6FD9), 'Come funziona il clima', '8 lezioni'),
            (Color(0xFFD94F3D), 'Roma antica', '6 lezioni'),
            (Color(0xFFB07A2A), 'Economia in tasca', '7 lezioni'),
          ]),
          shelf('Scienza', const [
            (Color(0xFF2E9E6A), 'Perché il cielo è blu', 'Fisica'),
            (Color(0xFF7A4FB0), 'Il sonno', 'Biologia'),
          ]),
        ],
      ),
      bottomNavigationBar: debugTabBar(ValueNotifier(const [0.0, 1.0, 0.0])),
    );
  }
}

/// The book's capsule as the host places it, from a book with no player
/// behind it (the camera has no audio).
class _BookDock extends StatelessWidget {
  const _BookDock({required this.book});
  final CardBook book;

  @override
  Widget build(BuildContext context) => Positioned(
    left: MiniDock.side(),
    right: MiniDock.side(),
    bottom: MiniDock.bottom(context, onTabs: true),
    child: Material(
      type: MaterialType.transparency,
      child: MiniDockCapsule(
        dismissKey: const ValueKey('book'),
        art: FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: BookCover(book: book, width: 40),
        ),
        title: 'La rivoluzione cognitiva',
        subtitle: book.book.title,
        playing: true,
        progress: 0.34,
        accent: book.first.color,
        onToggle: () {},
        onForward: () {},
        onClose: () {},
      ),
    ),
  );
}

void main() {
  // Courses are published with the site; these shots use the tests' fixture.
  CourseCatalog.adopt(
    CoursesDoc.parse(File('test/data/courses_fixture.json').readAsStringSync()),
  );
  late Map<String, Object?> paper;

  setUpAll(() async {
    await loadFonts();
    final String home = Platform.environment['HOME'] ?? '/root';
    final File cup = File(
      '$home/.pub-cache/hosted/pub.dev/cupertino_icons-1.0.9/assets/CupertinoIcons.ttf',
    );
    if (cup.existsSync()) {
      final FontLoader l = FontLoader('packages/cupertino_icons/CupertinoIcons')
        ..addFont(Future.value(ByteData.sublistView(cup.readAsBytesSync())));
      await l.load();
    }
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
    paper = jsonDecode(
      File('tool/news/paper.json').readAsStringSync(),
    ) as Map<String, Object?>;
    VoicePlayer.audio = false;
  });

  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 90));
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 90));
    }
  }

  testWidgets('mini player', (tester) async {
    final ValueNotifier<Brightness> look = ValueNotifier(Brightness.dark);
    final ValueNotifier<CardBook?> showBook = ValueNotifier(null);
    _phone(tester);
    // ignore: invalid_use_of_visible_for_testing_member
    NewsPaper.reset();
    NewsPaper.clock = () => DateTime.utc(2026, 11, 26, 7, 30);
    NewsPaper.adopt(paper['date'] as String?, paper['cards']! as List<Object?>);
    final Pill story = NewsPaper.front().first;
    final CardBook book = CardBook(
      const PillBook(
        id: 'sapiens',
        title: 'Sapiens',
        author: 'Yuval Noah Harari',
        year: 2011,
        part: 1,
      ),
      [story],
    );
    await tester.pumpWidget(
      ValueListenableBuilder<Brightness>(
        valueListenable: look,
        builder: (context, b, _) => MaterialApp(
          locale: const Locale(_lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(b),
          debugShowCheckedModeBanner: false,
          navigatorKey: BookPlayerRoom.navigator,
          navigatorObservers: [BookPlayerRoom.routes],
          builder: (context, child) => ValueListenableBuilder<CardBook?>(
            valueListenable: showBook,
            builder: (context, bk, _) => Stack(
              fit: StackFit.expand,
              children: [
                VoicePlayerHost(child: child ?? const SizedBox.shrink()),
                if (bk != null) _BookDock(book: bk),
              ],
            ),
          ),
          home: const _Page(),
        ),
      ),
    );
    final VoicePlayer v = VoicePlayer.instance;
    final Map<String, void Function()> states = {
      'story': () {
        showBook.value = null;
        // ignore: invalid_use_of_visible_for_testing_member
        v.debugShowStory(
          story,
          (story.scene! as NewsScene).headline,
          at: const Duration(seconds: 50),
        );
      },
      'book': () {
        // ignore: invalid_use_of_visible_for_testing_member
        v.debugReset();
        showBook.value = book;
      },
      'restored': () {
        showBook.value = null;
        // ignore: invalid_use_of_visible_for_testing_member
        v.debugShow(
          kCourses[3],
          kCourses[3].lessons[2],
          at: const Duration(minutes: 2, seconds: 10),
          playing: false,
        );
      },
    };
    final String out =
        Platform.environment['SHOTS_OUT'] ?? 'tool/shots/miniplayer';
    for (final MapEntry<String, void Function()> s in states.entries) {
      s.value();
      await settle(tester);
      for (final Brightness b in Brightness.values) {
        look.value = b;
        await settle(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$out/mp2-${s.key}-${b.name}.png'),
        );
      }
    }
    // "Now playing", full, on the story.
    debugDisableShadows = false;
    VoiceMotion.enabled = false;
    states['story']!();
    await settle(tester);
    showNowPlaying(BookPlayerRoom.navigator.currentContext!);
    await settle(tester);
    for (final Brightness b in Brightness.values) {
      look.value = b;
      await settle(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$out/now-playing-${b.name}.png'),
      );
    }
    BookPlayerRoom.navigator.currentState!.pop();
    await settle(tester);
    debugDisableShadows = true;
    v.debugReset();
    showBook.value = null;
    await tester.pump(const Duration(seconds: 1));
  });
}
