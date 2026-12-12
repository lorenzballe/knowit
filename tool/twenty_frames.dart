// A strip of frames across the welcome's "Twenty topics" scene, from the
// swipe that brings it in to the rest it ends at, to judge the motion whole.
//
//   TWENTY_OUT=assets/brand/review/twenty-after.png \
//     flutter test tool/twenty_frames.dart
// TWENTY_SIZE=375x667|390x844|430x932 and TWENTY_LOCALE=en|it pick others.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/intro_screen.dart';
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

const List<int> _times = [0, 150, 300, 450, 600, 800, 1000, 1300, 1700, 3000];

void main() {
  final env = Platform.environment;
  final String out = env['TWENTY_OUT'] ?? 'build/twenty.png';
  final List<String> wh = (env['TWENTY_SIZE'] ?? '390x844').split('x');
  final Size phone = Size(double.parse(wh[0]), double.parse(wh[1]));
  final EdgeInsets safe = phone.height < 700
      ? const EdgeInsets.only(top: 20)
      : const EdgeInsets.only(top: 59, bottom: 34);
  final Locale locale = Locale(env['TWENTY_LOCALE'] ?? 'en');
  testWidgets('twenty topics, frame strip', (tester) async {
    await tester.runAsync(_loadFonts);
    await tester.binding.setSurfaceSize(phone);
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        debugShowCheckedModeBanner: false,
        home: MediaQuery(
          data: MediaQueryData(size: phone, padding: safe, viewPadding: safe),
          child: RepaintBoundary(
            key: key,
            child: IntroScreen(onContinue: () {}, onSignIn: (_) async => false),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 4));
    await tester.tapAt(Offset(phone.width / 2, 200));
    final List<ui.Image> frames = [];
    int at = 0;
    for (final int t in _times) {
      await tester.pump(Duration(milliseconds: t - at));
      at = t;
      final RenderRepaintBoundary b =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      frames.add(
        await tester.runAsync(() => b.toImage(pixelRatio: 0.6)) as ui.Image,
      );
    }
    await tester.runAsync(() async {
      final int fw = frames.first.width, fh = frames.first.height;
      const int gap = 6;
      final rec = ui.PictureRecorder();
      final canvas = Canvas(rec);
      final int w = frames.length * (fw + gap) - gap;
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w.toDouble(), fh + 22.0),
        Paint()..color = const Color(0xFF444444),
      );
      for (int i = 0; i < frames.length; i++) {
        canvas.drawImage(frames[i], Offset(i * (fw + gap) + 0.0, 22), Paint());
        final tp = TextPainter(
          text: TextSpan(
            text: '${_times[i]} ms',
            style: const TextStyle(
              fontFamily: 'Figtree',
              fontSize: 13,
              color: Colors.white,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(i * (fw + gap) + 4.0, 3));
      }
      final img = await rec.endRecording().toImage(w, fh + 22);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      File(out)
        ..createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
    });
  });
}
