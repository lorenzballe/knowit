// Films the welcome as it moves, thirty frames a second, for the launch
// film (tool/film/README.md): the opening's fan and ring, then the welcome's
// scenes one after another, each swiped in like a thumb would.
//
//   FILM_OUT=/some/folder flutter test tool/film/onboarding_film.dart
//
// A camera, not a check: it lives outside test/ so CI never runs it.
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
import 'package:astuto/widgets/launch_intro.dart';

const Size _phone = Size(402, 874);

void main() {
  setUpAll(() async {
    for (final String f in ['Fraunces', 'Figtree']) {
      final Uint8List bytes = await File('assets/fonts/$f.ttf').readAsBytes();
      final FontLoader loader = FontLoader(f)
        ..addFont(Future.value(ByteData.view(bytes.buffer)));
      await loader.load();
    }
  });

  testWidgets('film', (tester) async {
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final Directory out = Directory(
      Platform.environment['FILM_OUT'] ?? 'build/film',
    )..createSync(recursive: true);
    final GlobalKey cut = GlobalKey();
    Widget app(Widget home) => RepaintBoundary(
      key: cut,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        debugShowCheckedModeBanner: false,
        home: MediaQuery(
          data: const MediaQueryData(
            size: _phone,
            devicePixelRatio: 2,
            padding: EdgeInsets.only(top: 62, bottom: 34),
          ),
          child: home,
        ),
      ),
    );

    // The cards' pictures are read before the clock starts, so none pops in.
    await tester.pumpWidget(app(const SizedBox()));
    await tester.runAsync(() async {
      for (final String c in kIntroCards) {
        await precacheImage(AssetImage(introCardAsset(c)), cut.currentContext!);
      }
    });
    await tester.pumpWidget(
      app(
        LaunchIntro(
          child: IntroScreen(onContinue: () {}, onSignIn: (_) async => false),
        ),
      ),
    );

    int n = 0;
    Future<void> film(double seconds) async {
      for (int i = 0; i < (seconds * 30).round(); i++) {
        await tester.pump(const Duration(microseconds: 33333));
        await tester.runAsync(() async {
          final RenderRepaintBoundary b =
              cut.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final ui.Image image = await b.toImage(pixelRatio: 2);
          final ByteData? png = await image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          image.dispose();
          File('${out.path}/f${(n++).toString().padLeft(5, '0')}.png')
              .writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
    }

    Future<void> swipe() async {
      final TestGesture g = await tester.startGesture(const Offset(330, 330));
      for (int i = 0; i < 6; i++) {
        await g.moveBy(const Offset(-42, 0));
        await film(1 / 30);
      }
      await g.up();
    }

    await film(6);
    for (int scene = 0; scene < 5; scene++) {
      // ignore: avoid_print
      print('scene ${scene + 1} from frame $n');
      await swipe();
      await film(4.4);
    }
  });
}
