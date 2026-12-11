// Second round of Today layouts for the owner: B2 ticks and a glass cross
// fixed above a tall rounded card, D the card edge to edge with ticks over
// it (and a mid-swipe frame: the ticks stay, the card leaves), E a special
// day on B2 with a big drawing.
//
//   flutter test tool/today_options2_shots.dart --update-goldens
//
// Pictures land in tool/shots/today2/; tool/today_options2.py joins them.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/card_json.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/hand_glass.dart' show LiquidGlass;
import 'package:astuto/widgets/pill_card.dart';

const _phone = Size(402, 874);
const _top = 62.0; // status bar of a 402x874 iPhone
const _foot = 34.0;

Future<void> _loadFonts() async {
  final fonts = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
    'MaterialIcons':
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  };
  for (final e in fonts.entries) {
    final loader = FontLoader(e.key);
    final bytes = await File(e.value).readAsBytes();
    loader.addFont(Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
    await loader.load();
  }
}

Pill _card(String id) {
  for (final dir in Directory('tool/cards/bank').listSync().whereType<Directory>()) {
    final f = File('${dir.path}/$id.json');
    if (f.existsSync()) {
      return cardFromJson((jsonDecode(f.readAsStringSync()) as Map).cast());
    }
  }
  throw 'no $id';
}

class _Ticks extends StatelessWidget {
  const _Ticks({this.thin = false, this.over = false});
  final bool thin;
  final bool over;
  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Row(
      children: List.generate(5, (i) {
        final on = i < 2 ? 1.0 : (i == 2 ? 0.45 : 0.0);
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: i == 4 ? 0 : 4),
            height: thin ? 2.5 : 3,
            decoration: BoxDecoration(
              color: over ? Colors.white.withValues(alpha: 0.32) : p.line,
              borderRadius: BorderRadius.circular(9),
            ),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: on,
              child: Container(
                decoration: BoxDecoration(
                  color: over ? Colors.white : p.ink,
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _X extends StatelessWidget {
  const _X({this.size = 34});
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: LiquidGlass(
      circle: true,
      child: Center(
        child: Icon(Icons.close_rounded, size: size * 0.46, color: context.p.ink),
      ),
    ),
  );
}


Widget _pillCard(Pill pill) =>
    PillCard(pill: pill, flipped: false, onSave: () {}, onShare: () {});

Widget _b2(Pill pill) => Padding(
  padding: const EdgeInsets.fromLTRB(12, _top + 4, 12, _foot - 14),
  child: Column(
    children: [
      const Row(
        children: [
          SizedBox(width: 4),
          Expanded(child: _Ticks()),
          SizedBox(width: 12),
          _X(size: 34),
        ],
      ),
      const SizedBox(height: 10),
      Expanded(child: _pillCard(pill)),
    ],
  ),
);

/// The card edge to edge: its own colour fills the screen, so the card's
/// rounded corners melt into it and the page reads as one sheet.
Widget _sheet(Pill pill) => Container(
  color: pill.color,
  padding: const EdgeInsets.only(top: _top + 22, bottom: _foot - 20),
  child: _pillCard(pill),
);

Widget _overlay() => const Positioned(
  left: 16,
  right: 14,
  top: _top + 2,
  child: Row(
    children: [
      Expanded(child: _Ticks(over: true)),
      SizedBox(width: 12),
      _X(size: 30),
    ],
  ),
);

Widget _variant(String v, Pill pill, Pill? next) {
  switch (v) {
    case 'D':
      return Stack(children: [Positioned.fill(child: _sheet(pill)), _overlay()]);
    case 'Dswipe':
      return Stack(
        children: [
          Positioned.fill(child: _sheet(next!)),
          Positioned.fill(
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.identity()
                ..translate(-210.0, 40.0)
                ..rotateZ(-0.12),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(44),
                  boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 40)],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(44),
                  child: _sheet(pill),
                ),
              ),
            ),
          ),
          _overlay(),
        ],
      );
    default:
      return _b2(pill);
  }
}

const _shots = {
  'B2-drawn': ('B2', 'cinema-unfinished-6', null),
  'B2-text': ('B2', 'cinema-biopics-1', null),
  'D-drawn': ('D', 'cinema-unfinished-6', null),
  'D-swipe': ('Dswipe', 'cinema-unfinished-6', 'science-infinity-11'),
  'E-sunflower': ('E', 'science-infinity-11', null),
  'E-io': ('E', 'science-testable-claims-1', null),
};

void main() {
  setUpAll(_loadFonts);
  for (final s in _shots.entries) {
    testWidgets(s.key, (tester) async {
      tester.view.physicalSize = _phone * 3;
      tester.view.devicePixelRatio = 3;
      tester.view.padding = const FakeViewPadding(top: _top * 3, bottom: _foot * 3);
      addTearDown(tester.view.reset);
      final (v, id, next) = s.value;
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: Scaffold(
          backgroundColor: Colors.black,
          body: _variant(v, _card(id), next == null ? null : _card(next)),
        ),
      ));
      for (var f = 0; f < 16; f++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await expectLater(find.byType(MaterialApp),
          matchesGoldenFile('shots/today2/${s.key}.png'));
    });
  }
}
