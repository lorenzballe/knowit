// Photographs the challenges on Explore (the day's challenge at the top,
// the challenges further down) and where the Profile tip's "Open Profile"
// lands, at 390 by 844 in Italian and English, for the owner's review.
//
//   flutter test tool/challenges_profile_shots.dart --update-goldens \
//     --dart-define=SHOTS_DIR=/some/folder
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/main.dart';
import 'package:astuto/state/explore_play.dart';

const String _dir = String.fromEnvironment(
  'SHOTS_DIR',
  defaultValue: 'shots/gallery/challenges-profile',
);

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
  setUpAll(_loadFonts);

  Future<void> settle(WidgetTester tester, [int frames = 14]) async {
    for (int f = 0; f < frames; f++) {
      await tester.pump(const Duration(milliseconds: 90));
    }
  }

  Finder down() => find
      .byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      )
      .first;

  Future<void> phone(WidgetTester tester, String lang) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
    tester.view.viewPadding = const FakeViewPadding(
      top: 47 * 3,
      bottom: 34 * 3,
    );
    tester.platformDispatcher.localeTestValue = Locale(lang);
    tester.platformDispatcher.localesTestValue = [Locale(lang)];
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    // ignore: invalid_use_of_visible_for_testing_member
    ExplorePlay.resetForTest();
  }

  for (final String lang in ['en', 'it']) {
    testWidgets('explore challenges $lang', (tester) async {
      await phone(tester, lang);
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({
        'knowit.onboarded': true,
        'knowit.sixtyBest': 5,
      });
      await tester.pumpWidget(const AstutoApp());
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('tab-Explore')));
      await settle(tester);
      Future<void> take(String shot) => expectLater(
        find.byType(MaterialApp).first,
        matchesGoldenFile('$_dir/$lang-$shot.png'),
      );
      await take('explore-top');
      final Finder target = find.byKey(
        const ValueKey('challenge-sixty'),
        skipOffstage: false,
      );
      for (int i = 0; i < 80 && target.evaluate().isEmpty; i++) {
        await tester.drag(down(), const Offset(0, -500));
        await tester.pump();
      }
      await tester.ensureVisible(target);
      await settle(tester);
      final double top = tester.getTopLeft(target).dy;
      await tester.drag(down(), Offset(0, -(top - 260)));
      await settle(tester);
      await take('explore-challenges');
    });
  }

  for (final String lang in ['en', 'it']) {
    testWidgets('profile landing $lang', (tester) async {
      await phone(tester, lang);
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({
        'knowit.onboarded': true,
        'knowit.profileTipShown': true,
      });
      await tester.pumpWidget(const AstutoApp());
      await settle(tester);
      Future<void> take(String shot) => expectLater(
        find.byType(MaterialApp).first,
        matchesGoldenFile('$_dir/$lang-$shot.png'),
      );
      // "Open Profile", as the tip's answer reaches the shell.
      final AstutoShell shell = tester.widget(find.byType(AstutoShell));
      (shell.openTune! as ValueNotifier<int>).value++;
      // Arrived, the subjects brought up and lit.
      await settle(tester, 14);
      await take('profile-landing-1');
      // The skills' turn, then the reminder's.
      await settle(tester, 9);
      await take('profile-landing-2');
      await settle(tester, 16);
      await take('profile-landing-3');
      await settle(tester, 60);
      await take('profile-landing-after');
    });
  }
}
