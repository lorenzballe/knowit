// Photographs Today's cards read again once the day is done
// (lib/screens/deck_viewer_screen.dart over lib/widgets/pill_card.dart): a
// card of three answered right, one answered wrong, one skipped, a true or
// false answered, and an answered card a moment after a tap on one of its
// options.
//
//   SHOTS=/some/folder flutter test tool/review_cards_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/deck_viewer_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';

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

  bool pick3(Pill p) =>
      !p.hasPage &&
      p.scene == null &&
      p.challenge is PickOne &&
      (p.challenge as PickOne).options.length == 3;
  final Pill three = PillBank.cards.firstWhere(
    (p) => pick3(p) && p.question.contains('Charlie Parker'),
    orElse: () => PillBank.cards.firstWhere(pick3),
  );
  final Pill tf = PillBank.cards.firstWhere(
    (p) =>
        !p.hasPage &&
        p.scene == null &&
        p.challenge is PickOne &&
        (p.challenge as PickOne).options.length == 2 &&
        p.question.length < 90,
  );

  Future<void> shoot(
    WidgetTester tester,
    String name,
    Pill pill,
    String? response, {
    bool tap = false,
  }) async {
    tester.view.physicalSize = const Size(402, 874) * 3;
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    tester.view.viewPadding = const FakeViewPadding(
      top: 62 * 3,
      bottom: 34 * 3,
    );
    addTearDown(tester.view.reset);
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({
      'knowit.onboarded': true,
      'knowit.seenIds': [pill.id],
      if (response != null)
        'knowit.answersJson': jsonEncode({
          pill.id: {'r': response, 'c': 70},
        }),
    });
    final AppState app = await tester.runAsync(() async {
      final AppState a = AppState();
      await a.init();
      return a;
    }) as AppState;
    debugDisableShadows = false;
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: DeckViewerScreen(
          app: app,
          deck: [pill, ...PillBank.cards.take(4)],
          title: 'Today',
        ),
      ),
    );
    for (int f = 0; f < 20; f++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    if (tap) {
      final options = (pill.challenge as PickOne).options;
      await tester.tap(find.text(options[response == '0' ? 1 : 0]).first);
      await tester.pump(const Duration(milliseconds: 160));
    }
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/$name.png'),
    );
    await tester.pumpWidget(const SizedBox());
    for (int f = 0; f < 20; f++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    debugDisableShadows = true;
  }

  testWidgets('review cards', (tester) async {
    final PickOne c = three.challenge as PickOne;
    final String right = '${c.correct}';
    final String wrong = '${(c.correct + 1) % c.options.length}';
    final PickOne t = tf.challenge as PickOne;
    await shoot(tester, 'cards-review-right', three, right);
    await shoot(tester, 'cards-review-wrong', three, wrong);
    await shoot(tester, 'cards-review-skipped', three, null);
    await shoot(tester, 'cards-review-truefalse', tf, '${1 - t.correct}');
    await shoot(tester, 'cards-review-tap', three, wrong, tap: true);
  });
}
