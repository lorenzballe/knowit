import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/balanced_text.dart' show countsHeld;
import 'package:astuto/widgets/pill_card.dart';

/// A card rising from under the top of the deck (no onAnswer yet) and the
/// same card once on top (onAnswer given) are laid out identically: the
/// owner's recording showed the ikigai and Maxwell cards arrive with a
/// bigger question that shrank and rewrapped a moment later.
///
///   SHOTS=1 flutter test test/card_arrival_stable_test.dart
Future<void> _fonts() async {
  for (final f in {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
  }.entries) {
    final l = FontLoader(f.key);
    final b = await File(f.value).readAsBytes();
    l.addFont(Future.value(ByteData.view(Uint8List.fromList(b).buffer)));
    await l.load();
  }
}

void main() {
  setUpAll(_fonts);
  final key = GlobalKey();

  Future<void> pump(WidgetTester t, Pill pill, {required bool top}) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: Scaffold(
          body: Center(
            child: RepaintBoundary(
              key: key,
              child: SizedBox(
                width: 354,
                height: 624,
                child: PillCard(
                  pill: pill,
                  flipped: false,
                  onAnswer: top ? (_, _, _) {} : null,
                  controlsLive: top,
                  onSave: () {},
                  onShare: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pump();
  }

  Rect question(WidgetTester t, Pill pill) =>
      t.getRect(find
          .textContaining(
            countsHeld(pill.question).split(' ').take(3).join(' '),
          )
          .first);

  Future<void> shot(WidgetTester t, String name) async {
    if (Platform.environment['SHOTS'] != '1') return;
    await t.runAsync(() async {
      final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final img = await b.toImage();
      final png = await img.toByteData(format: ImageByteFormat.png);
      File('assets/brand/review/$name-${Platform.environment['TAG'] ?? 'after'}.png')
          .writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  for (final id in ['language-japanese-4', 'art-first-photos-5']) {
    testWidgets('$id arrives in its final layout', (t) async {
      addTearDown(t.view.reset);
      final pill = PillBank.byId(id)!;
      await pump(t, pill, top: false);
      final arriving = question(t, pill);
      await shot(t, 'flicker-$id-arriving');
      await pump(t, pill, top: true);
      final settled = question(t, pill);
      await shot(t, 'flicker-$id-settled');
      expect(arriving, settled);
    });
  }

  testWidgets('every asking card: arriving == settled', (t) async {
    addTearDown(t.view.reset);
    final bad = <String>[];
    for (final pill in PillBank.cards.where((p) =>
        p.web == null && p.scene == null && p.diagram == null &&
        (p.challenge is PickOne || p.challenge is TakeASide))) {
      await pump(t, pill, top: false);
      final a = question(t, pill);
      await pump(t, pill, top: true);
      if (question(t, pill) != a) bad.add(pill.id);
    }
    expect(bad, isEmpty);
  });
}
