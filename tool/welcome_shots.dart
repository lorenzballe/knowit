// The welcome's five scenes, on the phone the owner holds (390 by 844, with
// its island), as pictures.
//
//   SHOTS=/tmp/shots flutter test tool/welcome_shots.dart
//
// SCALE sets the pixels to the point (3 when not said), LANG_SHOT the
// language. It lives outside test/: a camera, not a check.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/intro_scenes.dart';
import 'package:astuto/screens/intro_screen.dart';
import 'package:astuto/theme.dart';

final Map<String, String> _env = Platform.environment;

Future<void> _loadFonts() async {
  final Map<String, String> faces = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
    'MaterialIcons':
        '${_env['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/'
        'material_fonts/MaterialIcons-Regular.otf',
  };
  for (final MapEntry<String, String> f in faces.entries) {
    final Uint8List bytes = await File(f.value).readAsBytes();
    await (FontLoader(
      f.key,
    )..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  }
}

void main() {
  final double scale = double.tryParse(_env['SCALE'] ?? '') ?? 3;
  final String dir = _env['SHOTS'] ?? 'tool/shots/welcome';
  setUpAll(_loadFonts);

  testWidgets('the welcome, scene by scene', (tester) async {
    debugDisableShadows = false;
    const Size phone = Size(390, 844);
    tester.view.physicalSize = phone * scale;
    tester.view.devicePixelRatio = scale;
    final FakeViewPadding bars = FakeViewPadding(
      top: 59 * scale,
      bottom: 34 * scale,
    );
    tester.view.padding = bars;
    tester.view.viewPadding = bars;
    addTearDown(tester.view.reset);

    const Key frame = ValueKey('frame');
    await tester.pumpWidget(
      RepaintBoundary(
        key: frame,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(_env['LANG_SHOT'] ?? 'en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          home: IntroScreen(onContinue: () {}, onSignIn: (_) async => false),
        ),
      ),
    );
    await tester.runAsync(() async {
      for (final String card in kIntroCards) {
        await precacheImage(
          AssetImage(introCardAsset(card)),
          tester.element(find.byType(IntroScreen)),
        );
      }
    });

    Future<void> shoot(String name) => tester.runAsync(() async {
      final RenderRepaintBoundary b = tester.renderObject(find.byKey(frame));
      final ui.Image image = await b.toImage(pixelRatio: scale);
      final ByteData? png = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      await Directory(dir).create(recursive: true);
      await File('$dir/$name.png').writeAsBytes(png!.buffer.asUint8List());
    });

    for (int scene = 1; scene <= kIntroScenes; scene++) {
      for (int i = 0; i < 48; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        // Before the scene leaves for the next by itself.
        if (scene > 1 && i == 38) break;
      }
      await shoot('welcome-$scene');
      await tester.fling(find.byType(IntroScreen), const Offset(-300, 0), 900);
    }
    debugDisableShadows = true;
  });
}
