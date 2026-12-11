// Frames of the welcome's first two scenes, for a moving picture of them.
//
//   flutter test tool/intro_anim_shots.dart --update-goldens
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/intro_screen.dart';
import 'package:astuto/theme.dart';

void main() {
  const Size phone = Size(402, 874);
  testWidgets('frames', (tester) async {
    await tester.binding.setSurfaceSize(phone);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        debugShowCheckedModeBanner: false,
        home: MediaQuery(
          data: const MediaQueryData(
            size: phone,
            padding: EdgeInsets.only(top: 62, bottom: 34),
          ),
          child: IntroScreen(onContinue: () {}, onSignIn: (_) async => false),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 400)),
    );
    int n = 0;
    Future<void> grab(int frames, int ms) async {
      for (int i = 0; i < frames; i++) {
        await tester.pump(Duration(milliseconds: ms));
        await expectLater(
          find.byType(IntroScreen),
          matchesGoldenFile('anim/f${(n++).toString().padLeft(3, '0')}.png'),
        );
      }
    }

    await grab(30, 200);
    await tester.tapAt(const Offset(200, 300));
    await grab(25, 100);
  });
}
