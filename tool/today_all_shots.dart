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
import 'package:astuto/widgets/pill_card.dart';
import 'package:astuto/widgets/pill_card_stack.dart';
import 'package:astuto/l10n/l10n.dart';

const _phone = Size(402, 874);
const _top = 59.0; // safe area top of a 402x874 iPhone 17 Pro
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

Pill _load(String id) {
  for (final dir in Directory('tool/cards/bank').listSync().whereType<Directory>()) {
    final f = File('${dir.path}/$id.json');
    if (f.existsSync()) {
      return cardFromJson((jsonDecode(f.readAsStringSync()) as Map).cast());
    }
  }
  throw 'no $id';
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

// ---- The prototypes' own parts --------------------------------------------

const _m = 16.0; // one side margin for every prototype

/// Liquid Glass over a colour or over the dark: a clear disc with a bright
/// rim and a soft shadow, the mark in [ink].
class _Glass extends StatelessWidget {
  const _Glass({required this.icon, required this.ink, this.size = 48, this.dark = false});
  final IconData icon;
  final Color ink;
  final double size;
  final bool dark;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: dark
            ? [const Color(0xFF3A3A40), const Color(0xFF232327)]
            : [Colors.white.withValues(alpha: 0.42), Colors.white.withValues(alpha: 0.16)],
      ),
      border: Border.all(color: Colors.white.withValues(alpha: dark ? 0.14 : 0.55)),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 14, offset: const Offset(0, 4)),
      ],
    ),
    child: Icon(icon, size: size * 0.44, color: ink),
  );
}

/// The day's five: five bars, the read ones and the one being read lit,
/// and where you are said in words at the end of the row.
class _Progress extends StatelessWidget {
  const _Progress({this.ink, this.track});
  final Color? ink;
  final Color? track;
  @override
  Widget build(BuildContext context) {
    final on = ink ?? context.p.ink;
    final off = track ?? context.p.line;
    return Row(children: [
      for (var i = 0; i < 5; i++) ...[
        Expanded(
          child: Container(
            height: 4,
            decoration: BoxDecoration(
              color: i <= 2 ? on : off,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        if (i < 4) const SizedBox(width: 6),
      ],
      const SizedBox(width: 12),
      Text('3 of 5', style: AppText.body(size: 13, weight: FontWeight.w700, color: on)),
    ]);
  }
}

/// A card as the prototypes deal it: the next card peeking under it, the
/// question set to [scale] for the height there is, and save and share as
/// two glass buttons of [btn] in its corner.
Widget _card(Pill pill, Pill next, {double scale = 1, double btn = 48, bool peek = true}) =>
    Builder(
      builder: (context) => Stack(clipBehavior: Clip.none, children: [
        if (peek)
          Positioned(
            left: 14,
            right: 14,
            bottom: -8,
            height: 60,
            child: DecoratedBox(
              decoration: BoxDecoration(color: next.color, borderRadius: BorderRadius.circular(30)),
            ),
          ),
        Positioned.fill(
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
            child: PillCard(pill: pill, flipped: false),
          ),
        ),
        Positioned(
          right: 18,
          bottom: 18,
          child: Row(children: [
            _Glass(icon: Icons.bookmark_border_rounded, ink: pill.ink, size: btn),
            const SizedBox(width: 10),
            _Glass(icon: Icons.ios_share_rounded, ink: pill.ink, size: btn),
          ]),
        ),
      ]),
    );

Widget _profileBtn(BuildContext c) =>
    _Glass(icon: Icons.person_rounded, ink: c.p.ink, size: 40, dark: true);

/// 2-6: the deck on the dark, with or without a title and a tab bar, the
/// five above or below the card.
Widget _deck(List<Pill> d, {bool title = false, bool nav = false, bool below = false}) =>
    Builder(builder: (context) {
      final double scale = switch ((title, nav)) {
        (true, true) => 1.0,
        (false, false) => 1.14,
        _ => 1.08,
      };
      final double btn = nav ? 46 : 52;
      const progress = Padding(padding: EdgeInsets.symmetric(horizontal: 4), child: _Progress());
      return Column(children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(_m, _top + 8, _m, nav ? 14 : _foot),
            child: Column(children: [
              if (title) ...[
                SizedBox(
                  height: 40,
                  child: Row(children: [
                    const Expanded(child: _Title()),
                    if (!nav) _profileBtn(context),
                  ]),
                ),
                const SizedBox(height: 14),
              ] else if (!nav && !below) ...[
                // No title, no bar: the five and the way to the rest share a row.
                SizedBox(
                  height: 40,
                  child: Row(children: [
                    const SizedBox(width: 4),
                    const Expanded(child: _Progress()),
                    const SizedBox(width: 14),
                    _profileBtn(context),
                  ]),
                ),
                const SizedBox(height: 14),
              ] else if (!nav && below) ...[
                Align(alignment: Alignment.centerRight, child: _profileBtn(context)),
                const SizedBox(height: 12),
              ],
              if (!below && (title || nav)) ...[progress, const SizedBox(height: 16)],
              Expanded(child: _card(d[2], d[3], scale: scale, btn: btn)),
              if (below) ...[const SizedBox(height: 26), progress, const SizedBox(height: 4)],
            ]),
          ),
        ),
        if (nav) const _Nav(),
      ]);
    });

/// The five over a full-screen card: in a dark glass capsule, so they read
/// on any colour and across the seam of a swipe, the way out beside them.
Widget _topBar() => Positioned(
  left: _m,
  right: _m,
  top: _top + 6,
  child: Row(children: [
    Expanded(
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.34),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        alignment: Alignment.center,
        child: _Progress(ink: Colors.white, track: Colors.white.withValues(alpha: 0.28)),
      ),
    ),
    const SizedBox(width: 10),
    Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.black.withValues(alpha: 0.34),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: const Icon(Icons.close_rounded, size: 20, color: Colors.white),
    ),
  ]),
);

/// A card filling the phone: its colour the page, the question set large.
Widget _full(Pill pill) => Container(
  color: pill.color,
  padding: const EdgeInsets.only(top: _top + 44, bottom: _foot - 12),
  child: _card(pill, pill, scale: 1.2, btn: 56, peek: false),
);

/// 10: only the card, as big as the safe area lets it be. With [stack],
/// the two still to come show as their edges under it, and that is all
/// that says how much of the day is left.
Widget _solo(List<Pill> d, {bool stack = false}) => Padding(
  padding: EdgeInsets.fromLTRB(14, _top + 6, 14, _foot + (stack ? 30 : 14)),
  child: Stack(clipBehavior: Clip.none, children: [
    if (stack)
      for (final (i, inset, drop) in [(4, 26.0, -26.0), (3, 13.0, -13.0)])
        Positioned(
          left: inset,
          right: inset,
          bottom: drop,
          height: 80,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: d[i].color,
              borderRadius: BorderRadius.circular(32),
              boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 2))],
            ),
          ),
        ),
    Positioned.fill(child: _card(d[2], d[3], scale: 1.18, btn: 56, peek: !stack)),
  ]),
);

Widget _variant(String v, List<Pill> deck, Pill big) {
  final pill = deck[2];
  switch (v) {
    case 'TN':
      return _current(deck);
    case 'T':
      return _deck(deck, title: true);
    case 'N':
      return _deck(deck, nav: true);
    case '0':
      return _deck(deck);
    case 'below':
      return _deck(deck, below: true);
    case 'belowTN':
      return _deck(deck, title: true, nav: true, below: true);
    case 'full':
      return Stack(children: [Positioned.fill(child: _full(pill)), _topBar()]);
    case 'swipe':
      return Stack(children: [
        Positioned(left: -170, top: 0, bottom: 0, width: 402, child: _full(pill)),
        Positioned(left: 232, top: 0, bottom: 0, width: 402, child: _full(deck[3])),
        _topBar(),
      ]);
    case 'solo':
      return _solo(deck);
    case 'solo2':
      return _solo(deck, stack: true);
    default:
      return _current([...deck.take(2), big, ...deck.skip(3)]);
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
const _shots = ['TN', 'T', 'N', '0', 'below', 'belowTN', 'full', 'swipe', 'special', 'solo', 'solo2'];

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
          body: _variant(v, [for (final id in _five) _load(id)], _load(_big)),
        ),
      ));
      for (var f = 0; f < 16; f++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('shots/todayall/$v.png'));
    });
  }
}
