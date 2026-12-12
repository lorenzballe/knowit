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
  testWidgets('twenty topics, over time', (tester) async {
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
            child: IntroScreen(onContinue: () {}, onSignIn: (_) async => false),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.tapAt(const Offset(200, 300));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 1500));
      await expectLater(find.byKey(key), matchesGoldenFile('twenty/t$i.png'));
    }
  });
}
