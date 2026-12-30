// The light round the edge, between the last question and the first card
// (lib/screens/crafting_screen.dart), at the instants that matter, at night
// and on paper; or every frame of it, for a film.
//   SHOTS=<folder> [FILM=30] flutter test --update-goldens tool/magic_edge_shots.dart
import 'dart:io';
import 'dart:typed_data';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/crafting_screen.dart';
import 'package:astuto/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    for (final e in {
      'Fraunces': 'assets/fonts/Fraunces.ttf',
      'Figtree': 'assets/fonts/Figtree.ttf',
    }.entries) {
      final b = await File(e.value).readAsBytes();
      await (FontLoader(
            e.key,
          )..addFont(Future.value(ByteData.view(Uint8List.fromList(b).buffer))))
          .load();
    }
  });
  final Map<String, String> env = Platform.environment;
  final String out = env['SHOTS'] ?? 'shots';
  final int fps = int.parse(env['FILM'] ?? '0');
  final double scale = double.parse(env['SCALE'] ?? '3');
  final String lang = env['LANG_SHOT'] ?? 'en';
  for (final Brightness b in Brightness.values) {
    testWidgets('magic edge ${b.name}', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      tester.view.physicalSize = const Size(390, 844) * scale;
      tester.view.devicePixelRatio = scale;
      addTearDown(tester.view.reset);
      final double seconds = CraftingScreen.kMs.value / 1000;
      final AnimationController at = AnimationController(
        vsync: tester,
        duration: Duration(milliseconds: CraftingScreen.kMs.value),
      );
      addTearDown(at.dispose);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(b),
          home: Scaffold(
            backgroundColor: Colors.black,
            body: SizedBox.expand(
              child: CraftingLight(
                at: at,
                seconds: seconds,
                subjects: (env['SUBJECTS'] ?? 'history,space,psychology').split(
                  ',',
                ),
              ),
            ),
          ),
        ),
      );
      final List<double> steps = fps > 0
          ? [
              for (int i = 0; i <= (seconds * fps).round(); i++)
                (i / (seconds * fps)).clamp(0, 1).toDouble(),
            ]
          : const [
              0.06,
              0.12,
              0.18,
              0.24,
              0.32,
              0.4,
              0.48,
              0.6,
              0.72,
              0.84,
              0.92,
              0.97,
            ];
      for (final (int i, double p) in steps.indexed) {
        at.value = p;
        await tester.pump();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$out/${b.name}-${'$i'.padLeft(3, '0')}.png'),
        );
      }
      await tester.pumpWidget(const SizedBox());
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
