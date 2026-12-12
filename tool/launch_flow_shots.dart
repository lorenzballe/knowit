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

// Phones, each with its safe area. On a real iPhone the safe area can come
// a frame or two after the first one; the shots give it late too, so the
// opening has to find the welcome where it ends up, not where it started.
const List<(String, Size, EdgeInsets)> _phones = [
  ('402x874', Size(402, 874), EdgeInsets.only(top: 62, bottom: 34)),
  ('390x844', Size(390, 844), EdgeInsets.only(top: 59, bottom: 34)),
  ('430x932', Size(430, 932), EdgeInsets.only(top: 59, bottom: 34)),
  ('375x667', Size(375, 667), EdgeInsets.only(top: 20)),
];

void main() {
  for (final (String name, Size phone, EdgeInsets safe) in _phones) {
    testWidgets('launch into the welcome, $name', (tester) async {
      LaunchIntro.played = false;
      await tester.runAsync(_loadFonts);
      await tester.binding.setSurfaceSize(phone);
      final key = GlobalKey();
      final ValueNotifier<EdgeInsets> padding = ValueNotifier(EdgeInsets.zero);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          debugShowCheckedModeBanner: false,
          home: ValueListenableBuilder<EdgeInsets>(
            valueListenable: padding,
            builder: (context, p, child) => MediaQuery(
              data: MediaQueryData(size: phone, padding: p, viewPadding: p),
              child: child!,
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
      // The pictures, read for real, as the app reads them before its
      // first frame.
      for (final String a in [
        'assets/brand/launch-a.png',
        'assets/brand/launch-hull.png',
        'assets/brand/mark-light.png',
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
      int n = 0;
      Future<void> shot() => expectLater(
        find.byKey(key),
        matchesGoldenFile(
          'launch_flow/$name/f${(n++).toString().padLeft(3, '0')}.png',
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await shot();
      // The fan, and the safe area arriving late, after the welcome is laid.
      await tester.pump(const Duration(milliseconds: 500));
      padding.value = safe;
      await tester.pump(const Duration(milliseconds: 50));
      // The glide and the hand-over, 80 ms apart, past the end.
      for (int i = 0; i < 22; i++) {
        await shot();
        await tester.pump(const Duration(milliseconds: 80));
      }
      await tester.pump(const Duration(milliseconds: 400));
      await shot();
    });
  }
}
