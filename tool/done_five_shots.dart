// Photographs the finished day's five as the owner's phone shows them, a
// card in words beside a drawn one, plain and hard, fronts and backs: to
// see that margins, heads and feet stand in one place on every card.
//
//   SHOTS=/some/dir flutter test tool/done_five_shots.dart
//
// SIXTH=plus, or SIXTH=free, photographs the card after the five instead,
// with the document the phones read: with Astute+, or on the free plan's
// EVENING (7 unless given). THEME=light by day.
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart' show dateKey;
import 'package:astuto/main.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

import '../test/explore/core_harness.dart';

/// The day's five.
final List<String> _ids =
    (Platform.environment['IDS'] ??
            'psychology-effort-means-learning,economics-fees-that-grow-1,'
                'philosophy-socrates-8,economics-slot-payback,music-acoustics-1')
        .split(',');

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

Map<String, Object> _prefs(
  List<Pill> deck, {
  required bool dark,
  required int read,
}) {
  final DateTime now = DateTime.now();
  return {
    'knowit.onboarded': true,
    'knowit.pushAsked': true,
    'knowit.theme': dark ? 'dark' : 'light',
    'knowit.streak': 6,
    'knowit.todayDate': dateKey(now),
    'knowit.todayDeckIds': [for (final p in deck) p.id],
    'knowit.todayIndex': read,
    'knowit.seenIds': [for (final p in deck) p.id],
    'knowit.savedIds': [for (final p in deck) p.id],
    if (read == deck.length) ...{
      'knowit.lastCompletionDate': dateKey(now),
      'knowit.completedDates': [dateKey(now)],
    },
  };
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

  final String? sixth = Platform.environment['SIXTH'];

  testWidgets('sixth', skip: sixth == null, (tester) async {
    final List<Pill> five = [for (final id in _ids) PillBank.byId(id)!];
    final bool dark = Platform.environment['THEME'] != 'light';
    final String evening = Platform.environment['EVENING'] ?? '7';
    // ignore: invalid_use_of_visible_for_testing_member
    Remote.adopt(Remote.embedded);
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({
      ..._prefs(five, dark: dark, read: five.length),
      'knowit.skills': (Platform.environment['SKILLS'] ?? 'money,talk').split(
        ',',
      ),
      'knowit.topics': ['economics', 'psychology', 'history'],
      'knowit.plus': sixth == 'plus',
      'knowit.sixthEvening': '${dateKey(DateTime.now())}|$evening',
      'knowit.installedOn': '2020-01-01',
      'knowit.partsOffer': 'done',
      // MARKS=follow:skill.money: taken up already.
      if (Platform.environment['MARKS'] case final String marks)
        'knowit.pathMarks': jsonEncode({
          for (final m in marks.split(',')) m: '1',
        }),
    });
    // TONGUE=de: the phone in that language.
    if (Platform.environment['TONGUE'] case final String tongue) {
      tester.platformDispatcher.localesTestValue = [Locale(tongue)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    }
    // Shadows as a phone draws them, not the blocks a test does.
    debugDisableShadows = false;
    await tester.pumpWidget(_framed(const AstutoApp()));
    await _settle(tester, 30);
    for (int i = 0; i < five.length; i++) {
      await tester.timedDragFrom(
        const Offset(300, 300),
        const Offset(-240, 0),
        const Duration(milliseconds: 200),
      );
      await _settle(tester, 12);
    }
    await _pictured(tester);
    await _save(tester, 'sixth-$sixth-${dark ? 'dark' : 'light'}');
    debugDisableShadows = true;
    expect(tester.takeException(), isNull);
  });

  testWidgets('five', skip: sixth != null, (tester) async {
    final List<Pill> five = [for (final id in _ids) PillBank.byId(id)!];
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({
      ..._prefs(five, dark: true, read: five.length),
      'knowit.skills': ['focus', 'numbers'],
      // LIKED=1: as on a phone some days in, its hint gone and the card risen.
      if (Platform.environment['LIKED'] == '1') ...{
        'knowit.partsOffer': 'done',
        'knowit.likedIds': [for (final p in five) p.id],
        'knowit.completedDates': [
          for (int d = 9; d >= 0; d--)
            dateKey(DateTime.now().subtract(Duration(days: d))),
        ],
      },
    });
    await tester.pumpWidget(_framed(const AstutoApp()));
    await _settle(tester, 30);
    await _pictured(tester);
    for (int i = 0; i < five.length; i++) {
      await _save(tester, '$i-front');
      await tester.tapAt(const Offset(200, 260));
      await _settle(tester, 12);
      await _pictured(tester);
      await _save(tester, '$i-back');
      await tester.tapAt(const Offset(200, 260));
      await _settle(tester, 10);
      await tester.timedDragFrom(
        const Offset(300, 300),
        const Offset(-240, 0),
        const Duration(milliseconds: 200),
      );
      await _settle(tester, 12);
      await _pictured(tester);
    }
    expect(tester.takeException(), isNull);
  });
}
