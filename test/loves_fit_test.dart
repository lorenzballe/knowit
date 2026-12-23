import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/topics.dart';
import 'package:astuto/l10n/l10n.dart';
import 'package:astuto/screens/loves_screen.dart';
import 'package:astuto/screens/mix_screen.dart';
import 'package:astuto/theme.dart';

/// The three loved, the first run's one question since Your mix left it:
/// twenty tiles under a heading, a button under them. On a 375 by 667 phone
/// with the text set to twice its size the page scrolls, and every subject's
/// name still has to sit whole on its tile, in every language; at the size
/// most readers keep, on the 320-wide phone, the rows keep a finger's height
/// however long the heading runs, and scroll in their own room when they
/// must.
Future<void> _loadRealFonts() async {
  const faces = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
  };
  for (final face in faces.entries) {
    final loader = FontLoader(face.key);
    final bytes = await File(face.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

void main() {
  setUpAll(_loadRealFonts);

  testWidgets('the three loved fit a small phone at double text, in every '
      'language', (tester) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final List<String> problems = [];
    for (final Locale locale in AppLocalizations.supportedLocales) {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          home: LovesScreen(onDone: (_) {}, onSkip: () {}),
        ),
      );
      for (int i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final Object? error = tester.takeException();
      if (error != null) {
        problems.add('[$locale] ${error.toString().split('\n').first}');
      }
      final AppLocalizations l = lookupAppLocalizations(locale);
      for (final MixSubject s in kMixSubjects) {
        // Each tile carries its subject's name in the reader's language.
        final String shown = l.subjectOf(s.name);
        final Finder name = find.text(shown);
        if (name.evaluate().isEmpty) {
          problems.add('[$locale] no tile named $shown');
          continue;
        }
        // The whole name, on one line, inside its tile.
        final RenderParagraph p = tester.renderObject(name);
        if (p.didExceedMaxLines) problems.add('[$locale] $shown is cut');
      }
    }
    expect(problems, isEmpty);
    expect(kMixSubjects.map((s) => s.key), contains('maths'));
    expect(kTopics.keys, contains('maths'));
  });

  testWidgets('on the 320-wide phone the rows keep a finger\'s height in '
      'every language, the grid scrolling where the heading is long', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final List<String> problems = [];
    for (final Locale locale in AppLocalizations.supportedLocales) {
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 568),
              padding: EdgeInsets.only(top: 20),
            ),
            child: LovesScreen(onDone: (_) {}, onSkip: () {}),
          ),
        ),
      );
      for (int i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final Object? error = tester.takeException();
      if (error != null) {
        problems.add('[$locale] ${error.toString().split('\n').first}');
      }
      for (final MixSubject s in kMixSubjects) {
        final double tall = tester
            .getSize(find.byKey(ValueKey('love-${s.key}')))
            .height;
        // Two points under a finger's height where that alone keeps every
        // subject in sight, unscrolled (_LoveGrid).
        if (tall < 32) problems.add('[$locale] ${s.key} is $tall high');
      }
      // The button is on screen, whatever the grid did.
      final Rect done = tester.getRect(
        find.byKey(const ValueKey('loves-done')),
      );
      if (done.bottom > 568) problems.add('[$locale] the button is off');
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
  });
}
