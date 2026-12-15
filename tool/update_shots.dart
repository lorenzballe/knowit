// Photographs the sheet that says a newer build is out
// (lib/screens/gate_screen.dart, UpdateSheet), at night, on a 402 × 874
// phone, over a stand-in for the app.
//
//   SHOTS=/some/folder LANG_SHOT=en flutter test tool/update_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show ByteData, FontLoader;
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/gate_screen.dart';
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
    loader.addFont(
      File(entry.value).readAsBytes().then((b) => ByteData.view(b.buffer)),
    );
    await loader.load();
  }
}

void main() {
  final String out = Platform.environment['SHOTS'] ?? 'tool/shots';
  final String lang = Platform.environment['LANG_SHOT'] ?? 'en';

  testWidgets('update sheet', (tester) async {
    await tester.runAsync(_loadFonts);
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                key: const ValueKey('open'),
                onPressed: () => showUpdateSheet(context, platform: 'ios'),
                child: const Text('Astute'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/update-sheet-$lang-dark.png'),
    );
  });
}
