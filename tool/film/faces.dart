// Films the app's own card for the launch film, in the app's own widget: the question side of the
// five cards that turn over, and one card played from the question to the verdict, tap by tap.
//
//   FILM_OUT=dir flutter test tool/film/faces.dart
//
// 366x606 is the card's page in the app; the pictures come out four and a half times that.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:astuto/data/card_json.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/pill_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

const _size = Size(366, 606);
const _scale = 4.5;
final _out = Platform.environment['FILM_OUT'] ?? 'build/film';
final _shot = GlobalKey();

/// The typographic cards of the film, set by the app from their question alone.
const _five = {
  'economics-4': 'economics',
  'thinking-b1': 'thinking',
  'sport-bad-stats-2': 'sport',
  'medicine-risk-explained-1': 'medicine',
  'nature-storms-8': 'nature',
  'philosophy-newcomb-1': 'philosophy',
  'pop_culture-bandwagons-2': 'pop_culture',
};

Pill _bank(String id, String topic, [Map<String, Object?> patch = const {}]) {
  final Map<String, Object?> card = (jsonDecode(
    File('tool/cards/bank/$topic/$id.json').readAsStringSync(),
  ) as Map).cast<String, Object?>();
  return cardFromJson({...card, ...patch}..remove('web')..removeWhere((_, v) => v == null));
}

Future<void> _fonts() async {
  final String root = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter';
  for (final MapEntry<String, String> e in {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
    'MaterialIcons':
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  }.entries) {
    final Uint8List bytes = await File(e.value).readAsBytes();
    await (FontLoader(
      e.key,
    )..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  }
}

Widget _stage(Widget card) => MaterialApp(
  debugShowCheckedModeBanner: false,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAstutoTheme(Brightness.dark),
  home: Scaffold(
    backgroundColor: Colors.black,
    body: Center(
      child: RepaintBoundary(
        key: _shot,
        child: SizedBox.fromSize(size: _size, child: card),
      ),
    ),
  ),
);

Future<void> _save(WidgetTester tester, String name) =>
    tester.runAsync(() async {
      final RenderRepaintBoundary box =
          _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final ui.Image image = await box.toImage(pixelRatio: _scale);
      final ByteData? png = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      File('$_out/$name.png')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
      image.dispose();
    });

const _tick = Duration(microseconds: 16667);

Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 16; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(_fonts);

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(430, 932) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('the question side', (tester) async {
    phone(tester);
    final List<Pill> cards = [
      for (final e in _five.entries) _bank(e.key, e.value, e.key == 'economics-4' ? {'kind': 'read'} : {}),
    ];
    for (final Pill pill in cards) {
      await tester.pumpWidget(
        _stage(
          PillCard(
            key: ValueKey(pill.id),
            pill: pill,
            flipped: false,
            onSave: () {},
            onShare: () {},
          ),
        ),
      );
      await _rest(tester);
      await _save(tester, 'q-${pill.id}');
    }
  });

  testWidgets('one card, from the question to the verdict', (tester) async {
    phone(tester);
    final Pill pill = _bank('maths-averages-4', 'maths', {
      'id': 'maths-dots-on-a-circle',
      'kind': 'pickOne',
      'question': '1, 2, 4, 8, 16. What comes next?',
      'options': ['24', '31', '32'],
      'correct': 1,
      'answer':
          'Join every dot on a circle to every other and count the pieces: 1, 2, 4, 8, 16, then 31, then 57. Five numbers fitted a rule that was never there.',
      'move': 'A pattern is not a proof.',
      'source': 'Moser’s circle problem',
      'trap': null,
      'wrongs': null,
    });
    var n = 0;
    Future<void> film(int frames) async {
      for (var i = 0; i < frames; i++) {
        await _save(tester, 'ask/f${'${n++}'.padLeft(3, '0')}');
        await tester.pump(_tick);
      }
    }

    await tester.pumpWidget(
      _stage(
        PillCard(
          pill: pill,
          flipped: false,
          onSave: () {},
          onShare: () {},
          onAnswer: (_, _, _) {},
        ),
      ),
    );
    await _rest(tester);
    await film(1);
    for (final (String word, int frames) in [('32', 62), ('90%', 24)]) {
      final TestGesture finger = await tester.startGesture(
        tester.getCenter(find.text(word)),
      );
      await film(6);
      await finger.up();
      await film(frames);
      debugPrint('$word ends at $n');
    }

    n = 0;
    await tester.pumpWidget(
      _stage(
        PillCard(
          key: const ValueKey('back'),
          pill: pill,
          flipped: true,
          given: const Answer('2', confidence: 90),
          onSave: () {},
          onShare: () {},
        ),
      ),
    );
    for (var i = 0; i < 45; i++) {
      await _save(tester, 'back/f${'${n++}'.padLeft(3, '0')}');
      await tester.pump(_tick);
    }
    await _rest(tester);
    await _save(tester, 'back/end');
  });
}
