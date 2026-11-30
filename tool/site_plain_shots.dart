// Photographs the plain cards the landing page's phone shows beside the
// drawn ones (site/index.html, PLAIN): each card's front, in the app's own
// widget, at the size the phone's shelf shows a card (366 by 606 points) and
// two and a half pixels a point, the size of a drawn card's large picture.
//
//   SHOTS=/some/folder flutter test tool/site_plain_shots.dart --update-goldens
//   python3 tool/site/plain_shots.py /some/folder
//
// The second writes each one, as WebP, to site/assets/plain/<id>-front.webp.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/pill_card.dart';

final String _out = Platform.environment['SHOTS'] ?? 'tool/shots/site_plain';

/// The ids in the page's PLAIN list, read from the page itself.
List<String> _plain() {
  final String page = File('site/index.html').readAsStringSync();
  final int from = page.indexOf('const PLAIN = [');
  final String list = page.substring(from, page.indexOf('];', from));
  return [
    for (final RegExpMatch m in RegExp(
      r'\["([a-z_]+-[a-z0-9-]+)", "',
    ).allMatches(list))
      m.group(1)!,
  ];
}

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

  for (final String id in _plain()) {
    testWidgets(id, (tester) async {
      final pill = PillBank.byId(id)!;
      final view = tester.view;
      view.physicalSize = const Size(366, 606) * 2.5;
      view.devicePixelRatio = 2.5;
      addTearDown(view.resetPhysicalSize);
      addTearDown(view.resetDevicePixelRatio);
      debugDisableShadows = false;
      addTearDown(() => debugDisableShadows = true);

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          home: Scaffold(
            backgroundColor: Colors.black,
            body: PillCard(
              pill: pill,
              flipped: false,
              onSave: () {},
              onShare: () {},
              onAnswer: (r, c, w) {},
            ),
          ),
        ),
      );
      for (var f = 0; f < 16; f++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$_out/$id-front.png'),
      );
    });
  }
}
