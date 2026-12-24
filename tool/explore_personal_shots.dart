// Photographs Explore made the reader's own, on three days running: a reader
// who picked three things to learn (Persuasion, Money and saving, Better
// decisions), and one who picked nothing. For each day, the whole page at a
// point a pixel, and the phone's screen (402 by 874 points, three pixels a
// point, dark) at "Useful for", at each shelf of what the reader wants to
// learn and at the day's themed rows.
//
//   flutter test tool/explore_personal_shots.dart --update-goldens \
//     --dart-define=SHOTS_DIR=/abs/path
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/analytics.dart';
import 'package:astuto/data/news_paper.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/daily_rows.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/explore_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/served.dart';
import 'package:astuto/sync/trace.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

import '../test/explore/core_harness.dart';

const String _dirGiven = String.fromEnvironment('SHOTS_DIR');
const String _dir = _dirGiven == '' ? 'shots/explore-personal' : _dirGiven;
const String _lang = String.fromEnvironment('SHOTS_LANG', defaultValue: 'en');
/// The whole page's height and its pixels a point.
const int _tall = int.fromEnvironment('SHOTS_TALL', defaultValue: 12000);
const int _ratio = int.fromEnvironment('SHOTS_RATIO', defaultValue: 1);
const Size _phone = Size(402, 874);
const EdgeInsets _insets = EdgeInsets.only(top: 62, bottom: 34);

final Map<String, ImageProvider> _pictures = {};
ImageProvider _picture(Uri url) {
  final List<String> path = url.pathSegments;
  final String rel = path.sublist(path.indexOf('cards') + 1).join('/');
  return _pictures.putIfAbsent(rel, () {
    final File file = File('web/cards/$rel');
    return MemoryImage(
      file.existsSync() ? file.readAsBytesSync() : Uint8List(0),
    );
  });
}

Future<void> _settle(WidgetTester tester, [int frames = 12]) async {
  for (int f = 0; f < frames; f++) {
    await tester.pump(const Duration(milliseconds: 90));
  }
}

Future<void> _decodeShown(WidgetTester tester) async {
  final Set<ImageProvider> shown = {
    for (final Image image in tester.widgetList<Image>(find.byType(Image)))
      image.image,
  };
  if (shown.isEmpty) return;
  final BuildContext context = tester.element(find.byType(MaterialApp).first);
  await tester.runAsync(() async {
    for (final ImageProvider p in shown) {
      await precacheImage(
        p,
        context,
        onError: (_, _) {},
      ).timeout(const Duration(seconds: 10), onTimeout: () {});
    }
  });
  await _settle(tester, 5);
}

Future<AppState> _open(
  WidgetTester tester,
  Map<String, Object> prefs,
  DateTime day, {
  required double height,
  required double ratio,
}) async {
  final view = tester.view;
  view.physicalSize = Size(_phone.width, height) * ratio;
  view.devicePixelRatio = ratio;
  view.padding = FakeViewPadding(
    top: _insets.top * ratio,
    bottom: _insets.bottom * ratio,
  );
  view.viewPadding = view.padding;
  addTearDown(view.reset);
  // A morning's paper (tool/news/paper.json, a fixture), so the news stands
  // on the page as it does on a phone with a signal.
  final Map<String, Object?> paper = jsonDecode(
    File('tool/news/paper.json').readAsStringSync(),
  ) as Map<String, Object?>;
  // ignore: invalid_use_of_visible_for_testing_member
  NewsPaper.reset();
  NewsPaper.clock = () => DateTime.utc(2026, 11, 26, 7, 30);
  NewsPaper.adopt(paper['date'] as String?, paper['cards']! as List<Object?>);
  final AppState app = await readyApp(prefs, () => day);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale(_lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(Brightness.dark),
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: ExploreScreen(app: app)),
    ),
  );
  await _settle(tester, 20);
  return app;
}

Future<void> _take(WidgetTester tester, String name) async {
  await _decodeShown(tester);
  await expectLater(
    find.byType(MaterialApp).first,
    matchesGoldenFile('$_dir/$name.png'),
  );
}

void main() {
  setUpAll(() async {
    await loadFonts();
    PillBank.fetch = (url) async => null;
    Remote.build = 99;
    CardThumb.image = _picture;
    Analytics.useForTest(null);
    Trace.useForTest(Trace());
    Served.useForTest(Served());
  });

  final Map<String, Map<String, Object>> readers = {
    'skills': {
      'knowit.skills': ['persuade', 'money', 'decisions'],
    },
    'none': {},
  };
  final List<DateTime> days = [
    for (int i = 0; i < 3; i++) DateTime(2026, 12, 21 + i, 9),
  ];

  for (final MapEntry<String, Map<String, Object>> reader in readers.entries) {
    for (final (int i, DateTime day) in days.indexed) {
      final String name = '${reader.key}-day${i + 1}';
      testWidgets('page $name', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        await _open(tester, reader.value, day, height: _tall.toDouble(), ratio: _ratio.toDouble());
        await _take(tester, '$name-page');
        debugDefaultTargetPlatformOverride = null;
      });

      testWidgets('screens $name', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        final AppState app = await _open(
          tester,
          reader.value,
          day,
          height: _phone.height,
          ratio: 3,
        );
        final Finder down = find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .first;
        final List<String> ids = [
          if (app.aims.isNotEmpty) 'goal' else 'day-goal',
          for (final String s in app.skills) 'learn-for-$s',
          for (final String b in dailyBlocks(day)) 'day-$b',
        ];
        for (final String id in ids) {
          final Finder at = find.byKey(ValueKey('section-$id'));
          final ScrollableState list = tester.state(down);
          list.position.jumpTo(0);
          await _settle(tester, 3);
          try {
            await tester.scrollUntilVisible(
              at,
              400,
              scrollable: down,
              maxScrolls: 80,
            );
          } catch (_) {
            continue;
          }
          await _settle(tester, 4);
          final double top = tester.getRect(at.first).top;
          list.position.jumpTo(
            (list.position.pixels + top - _insets.top - 40).clamp(
              0,
              list.position.maxScrollExtent,
            ),
          );
          await _settle(tester);
          await _take(tester, '$name-$id');
        }
        debugDefaultTargetPlatformOverride = null;
      });
    }
  }
}
