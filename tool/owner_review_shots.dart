// Photographs three owner decisions of December 2026 for review
// (assets/brand/review/): Explore tiles read before, which no longer wear a
// tick or go quieter (explore-tick-*); the question before the system's
// notification prompt (notif-preprompt*); and the pill on a card about the
// reader's city, "Near Como" (city-pill-*), on a small and a large phone.
//
//   SHOTS=/some/folder TAG=after flutter test tool/owner_review_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/card_json.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/video_cards.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/models/place.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/explore/card_tiles.dart';
import 'package:astuto/widgets/pill_card.dart';
import 'package:astuto/widgets/reminder_ask.dart';
// NOTIF-IMPORT
import 'package:astuto/widgets/notif_preprompt.dart';

Future<void> _loadFonts() async {
  final fonts = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
    'MaterialIcons':
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  };
  for (final entry in fonts.entries) {
    final loader = FontLoader(entry.key);
    final bytes = await File(entry.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

void main() {
  setUpAll(() async {
    await _loadFonts();
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
  });

  final String out = Platform.environment['SHOTS'] ?? 'shots';
  final String tag = Platform.environment['TAG'] ?? 'after';
  final List<Pill> bank = [
    for (final Pill p in PillBank.cards)
      if (videoCardOf(p) == null) p,
  ];

  Future<AppState> phone(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
    tester.view.viewPadding = const FakeViewPadding(
      top: 47 * 3,
      bottom: 34 * 3,
    );
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
    return await tester.runAsync(() async {
      final AppState a = AppState();
      await a.init();
      return a;
    }) as AppState;
  }

  Widget frame(Widget home, {Brightness b = Brightness.dark, Locale? locale}) =>
      MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(b),
        home: home,
      );

  Future<void> snap(WidgetTester tester, String name) async {
    for (int f = 0; f < 20; f++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/$name.png'),
    );
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets('explore tick', (tester) async {
    await phone(tester, const Size(402, 500));
    debugDisableShadows = false;
    final List<Pill> row = bank.skip(20).take(5).toList();
    await tester.pumpWidget(
      frame(
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.fromLTRB(16, 100, 0, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tiles 2 and 4 read before'),
                const SizedBox(height: 10),
                SizedBox(
                  height: 210,
                  child: TileRow(
                    size: TileSize.m,
                    pills: row,
                    isRead: (p) => p == row[1] || p == row[3],
                    onShown: (_) {},
                    onOpen: (_, _) {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await snap(tester, 'explore-tick-$tag');
    debugDisableShadows = true;
  });

  final Place home = Place.fromJson({
    'country': 'IT',
    'region': 'IT-25',
    'regionName': 'Lombardy',
    'city': 'Como',
    'lat': 45.81,
    'lon': 9.08,
  })!;
  final Pill comoCard = cardFromJson({
    ...cardToJson(bank.firstWhere((p) => p.topic == 'History')),
    'question': 'Why did Como build its silk mills beside the lake?',
    'place': {
      'country': 'IT',
      'region': 'IT-25',
      'city': 'Como',
      'lat': 45.81,
      'lon': 9.08,
      'km': 20,
    },
  });

  for (final (String name, Size size, Size card, Locale locale) in [
    ('small', const Size(360, 740), const Size(324, 520), const Locale('en')),
    ('large', const Size(430, 932), const Size(394, 712), const Locale('en')),
    (
      'small-it',
      const Size(360, 740),
      const Size(324, 520),
      const Locale('it'),
    ),
  ]) {
    testWidgets('city pill $name', (tester) async {
      await phone(tester, size);
      debugDisableShadows = false;
      await tester.pumpWidget(
        frame(
          Scaffold(
            body: Center(
              child: SizedBox.fromSize(
                size: card,
                child: PillCard(pill: comoCard, flipped: false, home: home),
              ),
            ),
          ),
          locale: locale,
        ),
      );
      await snap(tester, 'city-pill-$tag-$name');
      debugDisableShadows = true;
    });
  }

  for (final Brightness b in Brightness.values) {
    testWidgets('notif ${b.name}', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final AppState app = await phone(tester, const Size(402, 874));
      debugDisableShadows = false;
      final Widget sheet = tag == 'before'
          ? ReminderAsk(app: app)
          : NotifPrePrompt(app: app, question: 'Why doesn’t Venice sink?');
      await tester.pumpWidget(
        frame(
          Scaffold(
            body: Stack(
              children: [
                // The finished day under the sheet, dimmed, as it rises.
                Positioned.fill(
                  child: Container(
                    color: b == Brightness.dark
                        ? const Color(0xFF26262A)
                        : const Color(0xFFE9E5DC),
                  ),
                ),
                const Positioned.fill(
                  child: ColoredBox(color: Color(0x8C141416)),
                ),
                Align(alignment: Alignment.bottomCenter, child: sheet),
              ],
            ),
          ),
          b: b,
        ),
      );
      await snap(tester, 'notif-preprompt-$tag-${b.name}');
      debugDisableShadows = true;
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
