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
import 'package:astuto/widgets/pill_card_stack.dart';
import 'package:astuto/l10n/l10n.dart';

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

/// The deck as Today deals it: the real stack, on its third card.
Widget _stack(List<Pill> deck) => PillCardStack(
  deck: deck,
  index: 2,
  onAdvance: () {},
  answerFor: (_) => null,
  onAnswer: (_, _, _, _) {},
  reviewIds: const {},
  isSaved: (_) => false,
  onSave: (_) {},
  onShare: (_) {},
);

/// Today's header as lib/screens/today_screen.dart draws it (_ReadingHeader):
/// the word Today and the streak badge.
class _Title extends StatelessWidget {
  const _Title();
  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(children: [
        Text(context.l10n.tabToday, style: AppText.display(
            size: 20, weight: FontWeight.w600, spacing: -0.4, color: p.ink)),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(999)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 6, height: 6,
                decoration: BoxDecoration(color: p.inverse, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(context.l10n.streakDays(12), style: AppText.body(
                size: 12, weight: FontWeight.w600, color: p.ink)),
          ]),
        ),
      ]),
    );
  }
}

/// The app's tab bar (lib/main.dart, _AstutoTabBar._solidBar, private there
/// so copied), Today lit.
class _Nav extends StatelessWidget {
  const _Nav();
  @override
  Widget build(BuildContext context) {
    final p = context.p;
    const tabs = [
      (Icons.wb_sunny_outlined, Icons.wb_sunny_rounded),
      (Icons.explore_outlined, Icons.explore),
      (Icons.person_outline_rounded, Icons.person_rounded),
    ];
    final labels = [context.l10n.tabToday, context.l10n.tabExplore, context.l10n.tabProfile];
    return Padding(
      padding: EdgeInsets.fromLTRB(18, 4, 18, MediaQuery.of(context).padding.bottom + 8),
      child: Container(
        height: 62,
        decoration: BoxDecoration(
          color: p.surfaceRaised,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: p.line),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: p.isDark ? 0.5 : 0.1),
              blurRadius: 24, offset: const Offset(0, 8))],
        ),
        child: Row(children: List.generate(3, (i) {
          final on = i == 0;
          final c = on ? p.ink : p.inkFaint;
          return Expanded(child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
            child: DecoratedBox(
              decoration: BoxDecoration(color: p.ink.withValues(alpha: on ? 0.09 : 0),
                  borderRadius: BorderRadius.circular(20)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(on ? tabs[i].$2 : tabs[i].$1, size: 22, color: c),
                const SizedBox(height: 2),
                Text(labels[i], style: AppText.body(size: 10.5,
                    weight: on ? FontWeight.w700 : FontWeight.w500, color: c)),
              ]),
            ),
          ));
        })),
      ),
    );
  }
}

/// Today's bars as they are (_ProgressBars), two read, on the third.
class _Bars extends StatelessWidget {
  const _Bars();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: Row(children: List.generate(5, (i) => Expanded(child: Container(
      margin: EdgeInsets.only(right: i == 4 ? 0 : 5),
      height: 3,
      decoration: BoxDecoration(color: i <= 2 ? context.p.ink : context.p.line,
          borderRadius: BorderRadius.circular(9)),
    )))),
  );
}

/// Today as it is now: header, bars, the stack, the tab bar.
Widget _current(List<Pill> deck) => Column(children: [
  Expanded(child: Padding(
    padding: const EdgeInsets.fromLTRB(kDeckMargin, _top + 10, kDeckMargin, 8),
    child: Column(children: [
      const _Title(),
      const SizedBox(height: 16),
      const _Bars(),
      const SizedBox(height: 16),
      Expanded(child: _stack(deck)),
    ]),
  )),
  const _Nav(),
]);

const _tickRow = Row(children: [
  SizedBox(width: 4), Expanded(child: _Ticks()), SizedBox(width: 12), _X(size: 34),
]);

Widget _deck(List<Pill> deck, {bool title = false, bool nav = false, bool below = false}) =>
    Column(children: [
      Expanded(
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, _top + 4, 12, nav ? 8 : _foot - 14),
          child: Column(children: [
            if (title) ...[const _Title(), const SizedBox(height: 14)],
            if (!below) ...[_tickRow, const SizedBox(height: 10)],
            Expanded(child: _stack(deck)),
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

Widget _variant(String v, List<Pill> deck, Pill big) {
  final pill = deck[2];
  switch (v) {
    case 'TN': return _current(deck);
    case 'T': return _deck(deck, title: true);
    case 'N': return _deck(deck, nav: true);
    case '0': return _deck(deck);
    case 'below': return _deck(deck, below: true);
    case 'belowTN': return _deck(deck, title: true, nav: true, below: true);
    case 'full': return Stack(children: [Positioned.fill(child: _sheet(pill)), _overlay()]);
    case 'swipe':
      return Stack(children: [
        Positioned(left: -170, top: 0, bottom: 0, width: 402, child: _sheet(pill)),
        Positioned(left: 232, top: 0, bottom: 0, width: 402, child: _sheet(deck[3])),
        _overlay(),
      ]);
    default: return _current([...deck.take(2), big, ...deck.skip(3)]);
  }
}

/// Today's five: normal single cards, varied colours. The third is on screen.
const _five = [
  'history-straight-lines-3',
  'psychology-why-we-dream-7',
  'science-glass-6',
  'space-fuel-chemistry-7',
  'human_body-taste-1',
];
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
          body: _variant(v, [for (final id in _five) _card(id)], _card(_big)),
        ),
      ));
      for (var f = 0; f < 16; f++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('shots/todayall/$v.png'));
    });
  }
}
