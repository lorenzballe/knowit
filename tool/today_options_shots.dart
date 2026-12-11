// Three ways the Today deck could be laid out, side by side, for the owner
// to choose from: A the current layout polished, B ticks and a glass cross
// with a bigger card, C the card full screen with the ticks over it.
//
//   flutter test tool/today_options_shots.dart --update-goldens
//
// Pictures land in tool/shots/today/; tool/today_options.py joins them.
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

const _cards = {'drawn': 'cinema-unfinished-6', 'text': 'cinema-biopics-1'};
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

Widget _variant(String v, Pill pill) {
  return Builder(
    builder: (context) {
      final p = context.p;
      switch (v) {
        case 'A':
          return Padding(
            padding: const EdgeInsets.fromLTRB(18, _top + 10, 18, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Today',
                        style: AppText.display(size: 17, weight: FontWeight.w600, spacing: -0.3, color: p.ink)),
                    const SizedBox(width: 8),
                    Text('· Day 12',
                        style: AppText.body(size: 12.5, weight: FontWeight.w600, color: p.inkMuted)),
                  ],
                ),
                const SizedBox(height: 12),
                const _Ticks(),
                const SizedBox(height: 14),
                Expanded(child: _pillCard(pill)),
                const SizedBox(height: 12),
                // The tab bar, where it still sits in A.
                Container(
                  height: 62,
                  decoration: BoxDecoration(
                    color: p.surfaceRaised,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: p.line),
                  ),
                  child: Row(
                    children: [
                      for (final (i, ic, l) in [
                        (0, Icons.wb_sunny_rounded, 'Today'),
                        (1, Icons.explore_outlined, 'Explore'),
                        (2, Icons.person_outline_rounded, 'Profile'),
                      ])
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(ic, size: 22, color: i == 0 ? p.ink : p.inkFaint),
                              Text(l, style: AppText.body(size: 10.5, color: i == 0 ? p.ink : p.inkFaint)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: _foot - 4),
              ],
            ),
          );
        case 'B':
          return Padding(
            padding: const EdgeInsets.fromLTRB(14, _top + 6, 14, _foot - 6),
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(child: _Ticks()),
                    const SizedBox(width: 12),
                    const _X(size: 32),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(child: _pillCard(pill)),
              ],
            ),
          );
        default:
          return Stack(
            children: [
              Positioned.fill(
                top: _top - 6,
                bottom: _foot - 20,
                child: MediaQuery.removePadding(context: context, removeTop: true, child: _pillCard(pill)),
              ),
              Positioned(
                left: 14,
                right: 14,
                top: _top + 2,
                child: Row(
                  children: [
                    const Expanded(child: _Ticks(thin: true, over: true)),
                    const SizedBox(width: 10),
                    const _X(size: 26),
                  ],
                ),
              ),
            ],
          );
      }
    },
  );
}

void main() {
  setUpAll(_loadFonts);
  for (final v in ['A', 'B', 'C']) {
    for (final c in _cards.entries) {
      testWidgets('$v ${c.key}', (tester) async {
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
            body: _variant(v, _card(c.value)),
          ),
        ));
        for (var f = 0; f < 16; f++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await expectLater(find.byType(MaterialApp),
            matchesGoldenFile('shots/today/$v-${c.key}.png'));
      });
    }
  }
}
