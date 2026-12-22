import 'package:astuto/explore/blocks/core/subject_levels_block.dart'
    show SubjectLevel;
import 'package:astuto/l10n/l10n.dart';
import 'package:astuto/retention/levels_live.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/theme.dart';

// Photographs a subject's new title as it plays, frame after frame.
//
//   SHOTS=/some/dir flutter test tool/title_shots.dart
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

import '../test/explore/core_harness.dart';

/// The day's five.

/// PHONE=375x667 for a small one; the owner's unless it is given.
final Size _phone = () {
  final List<String> p = (Platform.environment['PHONE'] ?? '402x874').split(
    'x',
  );
  return Size(double.parse(p[0]), double.parse(p[1]));
}();

final String _out = Platform.environment['SHOTS'] ?? 'tool/shots/done-five';

/// A picture of the bank's own, from the folder the site serves them from,
/// at the size asked (thumbs/, thumbs/large/, thumbs/shelf/), read once.
final Map<String, ImageProvider> _pictures = {};
ImageProvider _picture(Uri url) {
  final List<String> path = url.pathSegments;
  final String rel = path.sublist(path.indexOf('cards') + 1).join('/');
  return _pictures.putIfAbsent(
    rel,
    () => MemoryImage(File('web/cards/$rel').readAsBytesSync()),
  );
}

/// Waits for the pictures on screen to come, as a phone would: each as the
/// screen asks for it, decoded at the size it is shown, so the shot is
/// taken once the screen is up (the finished day's shelf comes after the
/// app has read its day) and once a card is turned.
Future<void> _pictured(WidgetTester tester) async {
  for (int round = 0; round < 3; round++) {
    await tester.runAsync(() async {
      for (final Element e in find.byType(Image).evaluate().toList()) {
        await precacheImage(
          (e.widget as Image).image,
          e,
          onError: (_, _) {},
        ).timeout(const Duration(seconds: 20), onTimeout: () {});
      }
    });
    await _settle(tester, 6);
  }
}

Future<void> _settle(WidgetTester tester, [int frames = 18]) async {
  for (int f = 0; f < frames; f++) {
    await tester.pump(const Duration(milliseconds: 90));
  }
}

Future<void> _save(WidgetTester tester, String name) async {
  final RenderRepaintBoundary boundary = tester.renderObject(
    find.byKey(const ValueKey('shot')),
  );
  await tester.runAsync(() async {
    final ui.Image image = await boundary.toImage(pixelRatio: 3);
    final ByteData? data = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    image.dispose();
    File('$_out/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
  });
}

Widget _framed(Widget child) =>
    RepaintBoundary(key: const ValueKey('shot'), child: child);

void main() {
  setUpAll(() async {
    await loadFonts();
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
    // The camera lives outside test/, so the analyzer does not count it
    // as one; these two are the test hooks it needs.
    // ignore: invalid_use_of_visible_for_testing_member
    Remote.baseline = const RemoteConfig(
      hash: 'the-build-own',
      schema: kRemoteSchema,
      parts: {},
    );
    // ignore: invalid_use_of_visible_for_testing_member
    Remote.reset();
    CardThumb.image = _picture;
  });

  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = _phone * 3;
    view.devicePixelRatio = 3;
    // The island and the home bar: without them the card stood sixty points
    // taller than on the owner's phone, and showed another picture.
    view.padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    view.viewPadding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
  });

  testWidgets('title', (tester) async {
    for (final (String name, String key, int read) in [
      ('nature', 'nature', 12),
      ('economics', 'economics', 51),
    ]) {
      // Once for its pictures to be read, then again from its first frame.
      for (final int round in [0, 1]) {
        await tester.pumpWidget(
          _framed(
            MaterialApp(
              key: ValueKey('$name$round'),
              debugShowCheckedModeBanner: false,
              theme: buildAstutoTheme(Brightness.dark),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: LevelUpScreen(
                cards: PillBank.cards
                    .where(
                      (p) => p.topic == kTopics[key]!.name && p.web != null,
                    )
                    .skip(4)
                    .take(3)
                    .toList(),
                level: SubjectLevel(key: key, read: read, right: 0),
              ),
            ),
          ),
        );
        await tester.pump();
        if (round == 0) await _pictured(tester);
      }
      int now = 0;
      for (final int at in [250, 500, 800, 1150, 2300, 2750, 3000, 3350, 3600, 4300, 6000, 11000]) {
        await tester.pump(Duration(milliseconds: at - now));
        now = at;
        await _save(tester, '$name-$at');
      }
    }
    expect(tester.takeException(), isNull);
  });
}
