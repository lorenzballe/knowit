// Photographs played scene cards on three phones: the card as it arrives,
// once mid-play, and once played to its end — the scene's own end state on
// the front, which tool/card_shots.dart cannot reach because a scene card
// has no question to answer.
//
//   flutter test tool/scene_shots.dart --update-goldens \
//     --dart-define=CARDS=id1,id2
//
// Pictures land in tool/shots/cards/<id>-<phone>-scene-<stage>.png.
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

const _only = String.fromEnvironment('CARDS');
const _calm = bool.fromEnvironment('CALM');

const _phones = {
  'small': Size(360, 740),
  'medium': Size(390, 844),
  'large': Size(430, 932),
};

Future<void> _loadFonts() async {
  final fonts = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
    'MaterialIcons':
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  };
  for (final entry in fonts.entries) {
    final loader = FontLoader(entry.key);
    final bytes = await File(entry.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

Map<String, Map<String, Object?>> _bank() {
  final out = <String, Map<String, Object?>>{};
  for (final dir in Directory(
    'tool/cards/bank',
  ).listSync().whereType<Directory>()) {
    for (final f in dir.listSync().whereType<File>()) {
      if (!f.path.endsWith('.json')) continue;
      final card = (jsonDecode(f.readAsStringSync()) as Map)
          .cast<String, Object?>();
      out[card['id'] as String] = card;
    }
  }
  return out;
}

Widget _frame(Pill pill) => MaterialApp(
  debugShowCheckedModeBanner: false,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAstutoTheme(Brightness.dark),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: _calm),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 116, 18, 104),
            child: PillCard(
              pill: pill,
              flipped: false,
              onSave: () {},
              onShare: () {},
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  setUpAll(_loadFonts);
  final bank = _bank();

  for (final id in _only.split(',').where((e) => e.isNotEmpty)) {
    final pill = cardFromJson(bank[id]!);
    for (final phone in _phones.entries) {
      testWidgets('$id on ${phone.key}', (tester) async {
        final view = tester.view;
        view.physicalSize = phone.value * 3;
        view.devicePixelRatio = 3;
        addTearDown(view.resetPhysicalSize);
        addTearDown(view.resetDevicePixelRatio);

        Future<void> wait([int frames = 30]) async {
          for (var f = 0; f < frames; f++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
        }

        Future<void> shoot(String stage) => expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('shots/cards/$id-${phone.key}-scene-$stage.png'),
        );

        Future<void> tapText(String t) async {
          final f = find.text(t);
          if (f.evaluate().isEmpty) {
            final g = find.textContaining(t);
            await tester.tap(g.first, warnIfMissed: false);
          } else {
            await tester.tap(f.last, warnIfMissed: false);
          }
        }

        await tester.pumpWidget(_frame(pill));
        await tester.pump(const Duration(milliseconds: 700));
        await shoot('0-arrive');
        await wait(20);
        await shoot('1-start');

        switch (pill.scene) {
          case CountScene(:final options):
            await tapText(options[1].label.split(' ').last);
            await wait(8);
            await shoot('2-mid');
          case SortScene(:final items):
            if (items.isEmpty) break;
            for (var i = 0; i < items.length; i++) {
              final scene = find.byWidgetPredicate(
                (w) => w.runtimeType.toString() == 'SortSceneView',
              );
              final box = tester.getRect(scene);
              await tester.dragFrom(
                Offset(box.center.dx, box.top + box.height * 0.35),
                Offset(i % 3 == 0 ? 170 : -170, 0),
              );
              await wait(i == 1 ? 8 : 48);
              if (i == 1) {
                await shoot('2-mid');
                await wait(40);
              }
            }
          case StoryScene(:final scenes, :final options):
            final strip = tester.getTopLeft(find.byType(PillCard));
            for (var i = 0; i < scenes.length; i++) {
              await tester.tapAt(strip + const Offset(60, 300));
              await wait(14);
              if (i == 0) await shoot('2-mid');
            }
            await shoot('3-ask');
            await tapText(options.first);
          case CluesScene(:final clues, :final options, :final answer):
            await tapText('2 OF ${clues.length}');
            await wait(10);
            await tapText('3 OF ${clues.length}');
            await wait(10);
            await tapText(options[(answer + 1) % options.length]);
            await wait(10);
            await shoot('2-mid');
            await tapText('Lock it in');
          case TranslateScene(:final phrases):
            for (var i = 0; i < phrases.length; i++) {
              await tester.tap(
                find.byKey(ValueKey('translate-phrase-$i')).last,
                warnIfMissed: false,
              );
              await wait(14);
              if (i == 0) await shoot('2-mid');
            }
          case TrickScene(:final headline):
            await tapText(headline);
            await wait(10);
            await shoot('2-mid');
            if (find.text('Show me').evaluate().isNotEmpty) {
              await tapText('Show me');
            }
          case WhyScene(:final ask, :final levels, :final guess):
            for (var i = 0; i < levels.length + 1; i++) {
              if (find.text(ask).evaluate().isEmpty) break;
              await tapText(ask);
              await wait(14);
              if (i == 1) await shoot('2-mid');
            }
            if (guess != null) {
              await shoot('3-ask');
              await tapText(guess.options.first);
            }
          case RankScene():
            await tapText('Lock it in');
          default:
            break;
        }
        await wait(50);
        await shoot('9-end');
      });
    }
  }
}
