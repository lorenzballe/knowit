// Photographs Explore's decks that do not end and its done marks
// (lib/screens/deck_viewer_screen.dart, lib/explore/endless_deck.dart,
// lib/widgets/explore/card_tiles.dart): a card opened from a row with a
// path's door under it, then one with the line about the gesture under it
// (the card the same size in both), a card read before with its tick, and
// a row of tiles, two of them done.
//
//   SHOTS=/some/folder flutter test tool/explore_endless_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/video_cards.dart';
import 'package:astuto/explore/endless_deck.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/deck_viewer_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/explore/card_tiles.dart';
import 'package:astuto/widgets/path_door.dart' show pathOfCard;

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
  final List<Pill> bank = [
    for (final Pill p in PillBank.cards)
      if (videoCardOf(p) == null) p,
  ];

  Future<AppState> setUp(WidgetTester tester, Set<String> seen) async {
    tester.view.physicalSize = const Size(402, 874) * 3;
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
    tester.view.viewPadding = const FakeViewPadding(
      top: 47 * 3,
      bottom: 34 * 3,
    );
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'knowit.onboarded': true,
      'knowit.seenIds': seen.toList(),
    });
    return await tester.runAsync(() async {
          final AppState a = AppState();
          await a.init();
          return a;
        })
        as AppState;
  }

  Widget frame(Widget home) => MaterialApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildAstutoTheme(Brightness.dark),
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

  final Pill inPath = bank.firstWhere((p) => pathOfCard(p) != null);
  final List<Pill> row = [
    inPath,
    ...bank.where((p) => p.topic == inPath.topic && p != inPath).take(9),
  ];

  Future<void> viewer(
    WidgetTester tester,
    String name,
    int at, {
    Set<String> seen = const {},
  }) async {
    final AppState app = await setUp(tester, seen);
    final deal = EndlessDeal(shelf: row, done: (_) => false, bank: bank);
    debugDisableShadows = false;
    await tester.pumpWidget(
      frame(
        DeckViewerScreen(
          app: app,
          deck: row,
          title: 'Useful for: People',
          initialIndex: at,
          countsAsRead: true,
          source: 'explore',
          more: deal.next,
        ),
      ),
    );
    await snap(tester, name);
    debugDisableShadows = true;
  }

  testWidgets('explore endless', (tester) async {
    await viewer(tester, 'explore-viewer-door', 0);
    final int plain = row.indexWhere((p) => pathOfCard(p) == null);
    await viewer(tester, 'explore-viewer-hint', plain < 0 ? 1 : plain);
    await viewer(tester, 'explore-viewer-last', row.length - 1,
        seen: {row.last.id});
    final AppState app = await setUp(tester, const {});
    debugDisableShadows = false;
    await tester.pumpWidget(
      frame(
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.fromLTRB(16, 120, 0, 0),
            child: SizedBox(
              height: 210,
              child: TileRow(
                size: TileSize.m,
                pills: row.take(5).toList(),
                isRead: (p) => p == row[1] || p == row[3],
                onShown: (_) {},
                onOpen: (_, _) {},
              ),
            ),
          ),
        ),
      ),
    );
    await snap(tester, 'explore-tiles-done');
    debugDisableShadows = true;
    expect(app, isNotNull);
  });
}
