// Every Today deck layout side by side for the owner: title x tab bar,
// ticks above / below the card, full-screen stories (rest + mid-swipe),
// and a special day with a big drawing.
//
//   flutter test tool/today_all_shots.dart --update-goldens
//
// Pictures land in tool/shots/todayall/; tool/today_all.py joins them.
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

class _Title extends StatelessWidget {
  const _Title();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 0, 4, 12),
    child: Row(children: [
      Text('Today', style: TextStyle(fontFamily: 'Fraunces', fontSize: 30,
          fontWeight: FontWeight.w600, color: context.p.ink)),
      Text('  ·  Day 12', style: TextStyle(fontFamily: 'Figtree', fontSize: 17,
          color: context.p.inkMuted)),
    ]),
  );
}

class _Nav extends StatelessWidget {
  const _Nav();
  @override
  Widget build(BuildContext context) {
    final p = context.p;
    Widget item(IconData i, String l, bool on) => Expanded(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(i, size: 24, color: on ? p.ink : p.inkFaint),
        const SizedBox(height: 3),
        Text(l, style: TextStyle(fontFamily: 'Figtree', fontSize: 11,
            fontWeight: FontWeight.w600, color: on ? p.ink : p.inkFaint)),
      ]),
    );
    return Container(
      padding: const EdgeInsets.only(top: 10, bottom: _foot - 6),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: p.line))),
      child: Row(children: [
        item(Icons.wb_sunny_rounded, 'Today', true),
        item(Icons.explore_outlined, 'Explore', false),
        item(Icons.bookmark_border_rounded, 'Saved', false),
        item(Icons.person_outline_rounded, 'You', false),
      ]),
    );
  }
}

const _tickRow = Row(children: [
  SizedBox(width: 4), Expanded(child: _Ticks()), SizedBox(width: 12), _X(size: 34),
]);

Widget _deck(Pill pill, {bool title = false, bool nav = false, bool below = false}) =>
    Column(children: [
      Expanded(
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, _top + 4, 12, nav ? 10 : _foot - 14),
          child: Column(children: [
            if (title) const _Title(),
            if (!below) ...[_tickRow, const SizedBox(height: 10)],
            Expanded(child: _pillCard(pill)),
            if (below) ...[const SizedBox(height: 12), _tickRow],
          ]),
        ),
      ),
      if (nav) const _Nav(),
    ]);

Widget _sheet(Pill pill) => Container(
  color: pill.color,
  padding: const EdgeInsets.only(top: _top + 22, bottom: _foot - 20),
  child: _pillCard(pill),
);

Widget _overlay() => const Positioned(
  left: 16, right: 14, top: _top + 2,
  child: Row(children: [
    Expanded(child: _Ticks(over: true)), SizedBox(width: 12), _X(size: 30),
  ]),
);

Widget _variant(String v, Pill pill, Pill next) {
  switch (v) {
    case 'TN': return _deck(pill, title: true, nav: true);
    case 'T': return _deck(pill, title: true);
    case 'N': return _deck(pill, nav: true);
    case '0': return _deck(pill);
    case 'below': return _deck(pill, below: true);
    case 'belowTN': return _deck(pill, title: true, nav: true, below: true);
    case 'full': return Stack(children: [Positioned.fill(child: _sheet(pill)), _overlay()]);
    case 'swipe':
      return Stack(children: [
        Positioned(left: -170, top: 0, bottom: 0, width: 402, child: _sheet(pill)),
        Positioned(left: 232, top: 0, bottom: 0, width: 402, child: _sheet(next)),
        _overlay(),
      ]);
    default: return _deck(next, title: true, nav: true);
  }
}

const _drawn = 'cinema-unfinished-6';
const _big = 'science-infinity-11';
const _shots = ['TN', 'T', 'N', '0', 'below', 'belowTN', 'full', 'swipe', 'special'];

void main() {
  setUpAll(_loadFonts);
  for (final v in _shots) {
    testWidgets(v, (tester) async {
      tester.view.physicalSize = _phone * 3;
      tester.view.devicePixelRatio = 3;
      tester.view.padding = const FakeViewPadding(top: _top * 3, bottom: _foot * 3);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: Scaffold(
          backgroundColor: Colors.black,
          body: _variant(v, _card(_drawn), _card(_big)),
        ),
      ));
      for (var f = 0; f < 16; f++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('shots/todayall/$v.png'));
    });
  }
}
