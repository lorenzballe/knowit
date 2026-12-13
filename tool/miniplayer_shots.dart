// Photographs the docked mini player while a news story plays, above a
// stand-in for the floating tab bar, on a 390 by 844 phone, dark and light.
//
//   flutter test tool/miniplayer_shots.dart --update-goldens
//
// A camera, not a check: the pictures land in tool/shots/miniplayer/.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/books/player_room.dart';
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

class _Page extends StatelessWidget {
  const _Page();

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final double foot = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: p.surface,
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.paddingOf(context).top + 12,
              16,
              0,
            ),
            children: [
              Text('Explore', style: AppText.display(size: 32, color: p.ink)),
              const SizedBox(height: 16),
              for (final Color c in const [
                Color(0xFF3D6FD9),
                Color(0xFFD94F3D),
                Color(0xFF2E9E6A),
                Color(0xFFB07A2A),
              ])
                Container(
                  height: 170,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: LinearGradient(
                      colors: [c, Color.lerp(c, p.surface, 0.6)!],
                    ),
                  ),
                ),
            ],
          ),
          // The floating tab bar: 58 points, a little over the home bar.
          Positioned(
            left: 16,
            right: 16,
            bottom: foot + 10,
            height: 58,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(29),
                color: p.surfaceRaised.withValues(alpha: 0.92),
                border: Border.all(color: p.line),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void main() {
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

  testWidgets('mini player', (tester) async {
    final ValueNotifier<Brightness> look = ValueNotifier(Brightness.dark);
    {
      _phone(tester);
      // ignore: invalid_use_of_visible_for_testing_member
      NewsPaper.reset();
      NewsPaper.clock = () => DateTime.utc(2026, 11, 26, 7, 30);
      NewsPaper.adopt(
        paper['date'] as String?,
        paper['cards']! as List<Object?>,
      );
      final Pill story = NewsPaper.front().first;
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
            builder: (context, child) =>
                VoicePlayerHost(child: child ?? const SizedBox.shrink()),
            home: const _Page(),
          ),
        ),
      );
      // ignore: invalid_use_of_visible_for_testing_member
      VoicePlayer.instance.debugShowStory(
        story,
        (story.scene! as NewsScene).headline,
        at: const Duration(seconds: 50),
      );
      for (int i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      for (int i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
      for (final Brightness b in Brightness.values) {
        look.value = b;
        for (int i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 90));
        }
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('shots/miniplayer/${b.name}.png'),
        );
      }
      await VoicePlayer.instance.stop();
      await tester.pump(const Duration(seconds: 1));
    }
  });
}
