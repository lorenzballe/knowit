// Explore on a day of a special theme sent from the server (`events`,
// docs/explore/core.md "Special themes"): the Christmas example of the
// catalogue over the live document, on a 402 × 874 phone at 3×, with the
// iPhone's insets, at night and on paper.
//
//   SHOTS=/some/dir flutter test tool/explore_event_shots.dart --update-goldens
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/analytics.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/explore_screen.dart';
import 'package:astuto/sync/served.dart';
import 'package:astuto/sync/trace.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

import '../test/explore/core_harness.dart';
import '../test/web/thumbs_harness.dart' show onePixel;

/// The catalogue's Christmas, as the owner would send it.
Map<String, Object?> christmas() {
  final String doc = File('docs/explore/core.md').readAsStringSync();
  final RegExp block = RegExp(r'```json\n(.*?)\n```', dotAll: true);
  for (final Match m in block.allMatches(doc)) {
    final Object? json = jsonDecode(m.group(1)!);
    if (json is Map<String, Object?> && json['events'] is List) {
      return (json['events']! as List).first as Map<String, Object?>;
    }
  }
  throw StateError('no Christmas in docs/explore/core.md');
}

void main() {
  setUpAll(loadFonts);

  for (final bool paper in [false, true]) {
    testWidgets('explore at Christmas, ${paper ? 'paper' : 'night'}', (
      tester,
    ) async {
      final String out = Platform.environment['SHOTS'] ?? 'shots';
      // ignore: invalid_use_of_visible_for_testing_member
      Analytics.useForTest(null);
      // ignore: invalid_use_of_visible_for_testing_member
      Trace.useForTest(Trace());
      // ignore: invalid_use_of_visible_for_testing_member
      Served.useForTest(Served());
      CardThumb.image = (url) => onePixel;
      final Map<String, Object?> explore = jsonDecode(
        File('remote/explore.json').readAsStringSync(),
      ) as Map<String, Object?>;
      explore['events'] = [christmas()];
      Remote.adopt(
        RemoteConfig.parse(
          jsonEncode({
            'schema': 1,
            'hash': 'christmas-${paper ? 'paper' : 'night'}',
            'app': null,
            'strings': <String, Object?>{},
            'explore': explore,
            'looks': null,
          }),
        ),
      );
      final app = await readyApp(const {}, () => DateTime(2026, 12, 22, 10));
      tester.view.physicalSize = const Size(402, 874) * 3;
      tester.view.devicePixelRatio = 3;
      tester.view.padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(paper ? Brightness.light : Brightness.dark),
          debugShowCheckedModeBanner: false,
          home: Scaffold(body: ExploreScreen(app: app)),
        ),
      );
      for (int f = 0; f < 12; f++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile(
          '$out/explore-christmas-${paper ? 'paper' : 'night'}.png',
        ),
      );
      // Down to the event's own row.
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -1010),
      );
      for (int f = 0; f < 10; f++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile(
          '$out/explore-christmas-${paper ? 'paper' : 'night'}-down.png',
        ),
      );
    });
  }
}
