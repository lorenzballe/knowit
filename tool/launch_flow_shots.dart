// Frames of a first open, from the A the phone's launch screen drew into
// the welcome's first scene, for a strip to look at the motion whole.
//
//   flutter test tool/launch_flow_shots.dart --update-goldens
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/intro_screen.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/launch_intro.dart';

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
  const Size phone = Size(402, 874);
  testWidgets('launch into the welcome', (tester) async {
    await tester.runAsync(_loadFonts);
    await tester.binding.setSurfaceSize(phone);
    final key = GlobalKey();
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
          child: RepaintBoundary(
            key: key,
            child: LaunchIntro(
              child: IntroScreen(
                onContinue: () {},
                onSignIn: (_) async => false,
              ),
            ),
          ),
        ),
      ),
    );
    // The pictures, read for real, as the app reads them before its first
    // frame.
    for (final String a in [
      'assets/brand/launch-a.png',
      'assets/brand/launch-hull.png',
    ]) {
      final ImageStream stream = AssetImage(a)
          .resolve(ImageConfiguration.empty);
      await tester.runAsync(() async {
        final c = Completer<void>();
        final l = ImageStreamListener((_, _) => c.complete());
        stream.addListener(l);
        await c.future.timeout(const Duration(seconds: 5), onTimeout: () {});
      });
    }
    // Thirty frames over the glide and the hand-over, 60 ms apart.
    await tester.pump(const Duration(milliseconds: 650));
    int n = 0;
    for (int i = 0; i < 30; i++) {
      await expectLater(
        find.byKey(key),
        matchesGoldenFile(
          'launch_flow/f${(n++).toString().padLeft(3, '0')}.png',
        ),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
  });
}
