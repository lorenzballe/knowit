// Photographs the paywall by each of its doors, on a small phone, a common
// one and a large one, at night and on paper: to be looked at whenever the
// paywall changes.
//
//   flutter test tool/paywall_shots.dart --update-goldens
//
// A camera, not a check, like the other shots: it lives outside test/ so CI
// never runs it. The pictures land in tool/shots/paywall/, to be looked at
// and not kept. No store answers here, so the plans are the debug build's
// own, at the prices written into the app.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show debugDisableShadows;
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/courses/courses.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

import '../test/explore/core_harness.dart';

const String _out = String.fromEnvironment(
  'OUT',
  defaultValue: 'shots/paywall',
);

Future<void> _settle(WidgetTester tester, [int frames = 30]) async {
  for (int f = 0; f < frames; f++) {
    await tester.pump(const Duration(milliseconds: 90));
  }
}

/// A reader who has said how sure they were [n] times, right [right] of
/// them, at [sure] percent.
Map<String, Object> _judged(int n, {required int sure, required int right}) => {
  'knowit.judgements': jsonEncode([
    for (var i = 0; i < n; i++)
      {
        'c': sure,
        'k': i < right,
        'p': PillBank.cards[i].id,
        'd': dateKey(DateTime.now()),
      },
  ]),
};

void main() {
  setUpAll(() async {
    await loadFonts();
    CourseCatalog.adopt(
      CoursesDoc.parse(File('web/courses/courses.json').readAsStringSync()),
    );
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
    final Map<String, ImageProvider> covers = {};
    CardThumb.image = (url) => covers.putIfAbsent(
      url.pathSegments.last,
      () => MemoryImage(
        File('web/cards/covers/${url.pathSegments.last}').readAsBytesSync(),
      ),
    );
    // ignore: invalid_use_of_visible_for_testing_member
    Remote.baseline = const RemoteConfig(
      hash: 'the-build-own',
      schema: kRemoteSchema,
      parts: {
        'app': {
          'flags': {'cardAi': true},
        },
      },
    );
    // ignore: invalid_use_of_visible_for_testing_member
    Remote.reset();
  });

  // The phones: an SE, a 16 Pro, a 16 Pro Max, each with its own insets.
  const phones = <(String, Size, EdgeInsets)>[
    ('se', Size(375, 667), EdgeInsets.only(top: 20)),
    ('pro', Size(390, 844), EdgeInsets.only(top: 59, bottom: 34)),
    ('max', Size(440, 956), EdgeInsets.only(top: 62, bottom: 34)),
  ];
  // The small ones: the first SE, and a common small Android.
  const small = <(String, Size, EdgeInsets)>[
    ('old', Size(320, 568), EdgeInsets.only(top: 20)),
    ('droid', Size(360, 640), EdgeInsets.only(top: 24)),
  ];

  Future<void> shoot(
    WidgetTester tester,
    String name, {
    required String source,
    required (String, Size, EdgeInsets) phone,
    Brightness brightness = Brightness.dark,
    Map<String, Object> prefs = const {},
    Locale locale = const Locale('en'),
    int frames = 30,
    double text = 1,
  }) async {
    final view = tester.view;
    view.physicalSize = phone.$2 * 3;
    view.devicePixelRatio = 3;
    view.padding = FakeViewPadding(
      top: phone.$3.top * 3,
      bottom: phone.$3.bottom * 3,
    );
    view.viewPadding = view.padding;
    // The shadows as a phone draws them, not a test's flat ones.
    debugDisableShadows = false;
    final AppState app = await readyApp({'knowit.plus': false, ...prefs});
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(brightness),
        locale: locale,
        debugShowCheckedModeBanner: false,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(text)),
          child: child!,
        ),
        home: PaywallScreen(app: app, source: source),
      ),
    );
    // The drawings are read off the page's own thread.
    for (final Element e in find.byType(Image).evaluate().toList()) {
      await tester.runAsync(() => precacheImage((e.widget as Image).image, e));
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 250)),
    );
    await _settle(tester, frames);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$_out/$name-${phone.$1}.png'),
    );
    debugDisableShadows = true;
  }

  testWidgets('every door, on the three phones', (tester) async {
    addTearDown(tester.view.reset);
    for (final phone in phones) {
      await shoot(tester, '1-plans', source: 'see the plans', phone: phone);
      await shoot(tester, '2-paths', source: 'paths', phone: phone);
    }
    final pro = phones[1];
    await shoot(
      tester,
      '3-record',
      source: 'journey',
      phone: pro,
      prefs: _judged(12, sure: 80, right: 7),
    );
    await shoot(tester, '4-five', source: 'sixth card', phone: pro);
    await shoot(tester, '5-read', source: 'archive', phone: pro);
    for (final phone in phones) {
      await shoot(
        tester,
        '7-plans-it',
        source: 'see the plans',
        phone: phone,
        locale: const Locale('it'),
      );
    }
    // The glint, caught crossing the button: early in its first pass.
    await shoot(
      tester,
      '8-plans-glint',
      source: 'see the plans',
      phone: pro,
      frames: 6,
    );
    await shoot(
      tester,
      '6-plans-paper',
      source: 'see the plans',
      phone: pro,
      brightness: Brightness.light,
    );
  });

  // Every other door, and every language at its own length.
  testWidgets('the doors of the voice, the assistant and the books', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    for (final (String name, String source) in const [
      ('a-listen', 'listen'),
      ('b-ask', 'card ai simply'),
      ('c-books', 'book summary'),
    ]) {
      await shoot(tester, name, source: source, phone: phones[1]);
      await shoot(
        tester,
        '$name-it',
        source: source,
        phone: phones[1],
        locale: const Locale('it'),
      );
    }
  });

  testWidgets('the longest languages', (tester) async {
    addTearDown(tester.view.reset);
    for (final String code in const ['de', 'fr', 'pl', 'ru', 'ja', 'es']) {
      await shoot(
        tester,
        'l-$code',
        source: 'see the plans',
        phone: phones[1],
        locale: Locale(code),
      );
      await shoot(
        tester,
        'r-$code',
        source: 'journey',
        phone: phones[0],
        locale: Locale(code),
        prefs: _judged(12, sure: 80, right: 7),
      );
    }
  });

  testWidgets('the smallest phones, and a reader who reads large', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    for (final phone in small) {
      for (final String code in const ['en', 'de']) {
        await shoot(
          tester,
          's-$code',
          source: 'see the plans',
          phone: phone,
          locale: Locale(code),
        );
      }
    }
    for (final double text in const [1.3, 1.6]) {
      await shoot(
        tester,
        't${(text * 100).round()}',
        source: 'see the plans',
        phone: phones[1],
        text: text,
      );
    }
  });

  // What a reader who scrolls finds, a screen at a time.
  testWidgets('the rest of the page', (tester) async {
    addTearDown(tester.view.reset);
    for (final (String code, Brightness light) in const [
      ('en', Brightness.dark),
      ('it', Brightness.dark),
      ('en', Brightness.light),
    ]) {
      final String name = 'z-$code${light == Brightness.light ? '-paper' : ''}';
      await shoot(
        tester,
        '$name-0',
        source: 'see the plans',
        phone: phones[1],
        locale: Locale(code),
        brightness: light,
      );
      debugDisableShadows = false;
      for (int i = 1; i < 5; i++) {
        await tester.drag(
          find.byKey(const ValueKey('paywall-scroll')),
          const Offset(0, -470),
        );
        await _settle(tester, 14);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$_out/$name-$i.png'),
        );
      }
      debugDisableShadows = true;
    }
  });
}
