// Photographs what says a newer version is out (lib/screens/gate_screen.dart):
// the window that suggests it, over a stand-in for the app, the full screen
// that asks for it before anything else, and the pause.
//
//   $S/cam.sh tool/update_shots.dart --dart-define=OUT=/some/folder
//
// PHONE=big|se|max|pad, LANG_SHOT=en, LIGHT=1, TEXT=1.3, and SAYS=1 for the
// words, the picture and the lines the remote document can bring.
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show ByteData, FontLoader;
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/gate.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/gate_screen.dart';
import 'package:astuto/theme.dart';

const String _out = String.fromEnvironment('OUT', defaultValue: 'tool/shots');
const String _phone = String.fromEnvironment('PHONE', defaultValue: 'big');
const String _lang = String.fromEnvironment('LANG_SHOT', defaultValue: 'en');
const bool _light = String.fromEnvironment('LIGHT') == '1';
const bool _says = String.fromEnvironment('SAYS') == '1';
const String _text = String.fromEnvironment('TEXT', defaultValue: '1');

const Map<String, (Size, EdgeInsets, double)> _phones = {
  'big': (Size(390, 844), EdgeInsets.only(top: 47, bottom: 34), 3),
  'max': (Size(440, 956), EdgeInsets.only(top: 62, bottom: 34), 3),
  'se': (Size(375, 667), EdgeInsets.only(top: 20), 2),
  'pad': (Size(1032, 1376), EdgeInsets.only(top: 32, bottom: 20), 2),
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
    loader.addFont(
      File(entry.value).readAsBytes().then((b) => ByteData.view(b.buffer)),
    );
    await loader.load();
  }
}

Widget _app(Widget home) {
  final (Size size, EdgeInsets bars, double dpr) = _phones[_phone]!;
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale(_lang),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildAstutoTheme(_light ? Brightness.light : Brightness.dark),
    builder: (context, child) => MediaQuery(
      data: MediaQueryData(
        size: size,
        padding: bars,
        viewPadding: bars,
        devicePixelRatio: dpr,
        textScaler: TextScaler.linear(double.parse(_text)),
      ),
      child: child!,
    ),
    home: home,
  );
}

Future<void> _shoot(WidgetTester tester, String name) async {
  // The shadows as a phone blurs them, not the blocks a test draws.
  debugDisableShadows = false;
  addTearDown(() => debugDisableShadows = true);
  for (final Element e in find.byType(Image).evaluate()) {
    await tester.runAsync(
      () => precacheImage((e.widget as Image).image, e),
    );
  }
  await tester.pump(const Duration(milliseconds: 1200));
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('$_out/$name-$_phone-$_lang${_light ? '-light' : ''}${_says ? '-says' : ''}.png'),
  );
  debugDisableShadows = true;
}

void main() {
  // What the server can say of a new version: three lines of what it brings.
  if (_says) {
    Remote.adopt(
      RemoteConfig(
        hash: 'camera',
        schema: kRemoteSchema,
        parts: const {
          'app': {
            'gate': {
              'news': [
                {
                  'title': {
                    'en': 'See where everyone stands',
                    'it': 'Guarda da che parte stanno gli altri',
                  },
                  'line': {
                    'en': 'Lock your answer in, and theirs come up at once.',
                    'it': 'Conferma la tua risposta: arrivano subito le loro.',
                  },
                },
                {
                  'title': {
                    'en': 'Questions that settle later',
                    'it': 'Domande che si decidono dopo',
                  },
                  'line': {
                    'en': 'Guess today. The answer comes in a few days.',
                    'it': 'Rispondi oggi. La soluzione arriva tra qualche giorno.',
                  },
                },
                {
                  'title': {
                    'en': 'New widgets',
                    'it': 'Widget nuovi',
                  },
                  'line': {
                    'en': 'Your day on the Home Screen, drawn again.',
                    'it': 'La tua giornata sulla Home, ridisegnata.',
                  },
                },
              ],
            },
          },
        },
      ),
    );
  }

  Future<void> phone(WidgetTester tester) async {
    await tester.runAsync(_loadFonts);
    final (Size size, _, double dpr) = _phones[_phone]!;
    tester.view.physicalSize = size * dpr;
    tester.view.devicePixelRatio = dpr;
    addTearDown(tester.view.reset);
  }

  testWidgets('suggested', (tester) async {
    await phone(tester);
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                key: const ValueKey('open'),
                onPressed: () => showUpdateSheet(context, platform: 'ios'),
                child: const Text('Astute'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await _shoot(tester, 'suggested');
  });

  for (final (String name, GateKind kind) in [
    ('asked', GateKind.update),
    ('pause', GateKind.pause),
  ]) {
    testWidgets(name, (tester) async {
      await phone(tester);
      await tester.pumpWidget(
        _app(
          GateScreen(
            verdict: GateVerdict(kind),
            platform: 'ios',
            onUpdate: () {},
            onRetry: () async => true,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 800));
      await _shoot(tester, name);
    });
  }
}
