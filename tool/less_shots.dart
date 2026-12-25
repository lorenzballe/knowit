// Photographs "less of this" (UnderstoodScreen, lib/widgets/less_more.dart):
// whole, on its way and settled, at night and on paper, on an iPhone and on
// the small phone, in English and German.
//
//   SHOTS=/some/folder flutter test tool/less_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show ByteData, FontLoader;
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/l10n/l10n.dart';
import 'package:astuto/screens/mix_screen.dart' show kMixSubjects;
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/less_more.dart';

void main() {
  final String out = Platform.environment['SHOTS'] ?? 'shots';
  setUpAll(() async {
    for (final f in ['Fraunces', 'Figtree']) {
      final bytes = File('assets/fonts/$f.ttf').readAsBytesSync();
      await (FontLoader(
        f,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
    final icons = File(
      '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ).readAsBytesSync();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.sublistView(icons)))).load();
  });

  Future<void> shoot(
    WidgetTester tester,
    String name,
    ThemeData theme, {
    Size size = const Size(390, 844),
    double top = 59,
    String lang = 'en',
    String less = 'psychology',
    List<String>? wheel,
    List<int> at = const [3000],
  }) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = size * 3;
    tester.view.padding = FakeViewPadding(
      top: top * 3,
      bottom: top > 30 ? 102 : 0,
    );
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme,
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: UnderstoodScreen(
          less: less,
          before: 7,
          after: 4,
          wheel: wheel ?? [for (final s in kMixSubjects) s.key],
        ),
      ),
    );
    int past = 0;
    for (final ms in at) {
      await tester.pump(Duration(milliseconds: ms - past));
      past = ms;
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$out/$name-$ms.png'),
      );
    }
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets('less', (tester) async {
    debugDisableShadows = false;
    await shoot(
      tester,
      'dark',
      buildAstutoTheme(Brightness.dark),
      at: [300, 1000, 1500, 3000],
    );
    await shoot(tester, 'light', buildAstutoTheme(Brightness.light));
    await shoot(
      tester,
      'small-de',
      buildAstutoTheme(Brightness.dark),
      size: const Size(320, 568),
      top: 20,
      lang: 'de',
      less: 'pop_culture',
    );
    await shoot(
      tester,
      'three',
      buildAstutoTheme(Brightness.dark),
      less: 'sport',
      wheel: ['sport', 'history', 'art'],
    );
    debugDisableShadows = true;
  });
}
