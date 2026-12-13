// Photographs the answers at the foot of sheets and dialogs (SheetActions):
// the place sheet, a destructive confirmation and the reminder sheet, dark
// and light, at 390x844.
//
//   SHOTS=/some/folder flutter test tool/button_pair_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/notif_preprompt.dart';
import 'package:astuto/widgets/place_ask.dart';
import 'package:astuto/widgets/sheet_actions.dart';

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

/// A stand-in Today: a coloured card, a round button at its foot, the bar.
class _Deck extends StatelessWidget {
  const _Deck();

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return ColoredBox(
      color: p.surface,
      child: Stack(
        children: [
          Positioned(
            left: 16,
            right: 16,
            top: 110,
            bottom: 130,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF2F6BFF),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                'Why doesn’t Venice sink?',
                style: AppText.display(size: 34, color: Colors.white),
              ),
            ),
          ),
          Positioned(
            right: 34,
            bottom: 150,
            child: Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF111114),
              ),
            ),
          ),
          Positioned(
            left: 22,
            right: 22,
            bottom: 22,
            height: 64,
            child: Container(
              decoration: BoxDecoration(
                color: p.surfaceRaised,
                borderRadius: BorderRadius.circular(32),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// CONFIRM-BEGIN
Future<void> _confirm(BuildContext context) => showConfirmDialog(
  context,
  title: 'Delete your account?',
  body:
      'Everything Astute keeps for you goes: your answers, your streak and '
      'your notes. A subscription is managed in the App Store.',
  confirm: 'Delete account',
  cancel: 'Cancel',
  destructive: true,
);
// CONFIRM-END

void main() {
  setUpAll(() async {
    await _loadFonts();
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
  });
  final String out = Platform.environment['SHOTS'] ?? 'shots';

  Future<AppState> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
    tester.view.viewPadding = const FakeViewPadding(
      top: 47 * 3,
      bottom: 34 * 3,
    );
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
    return await tester.runAsync(() async {
      final AppState a = AppState();
      await a.init();
      return a;
    }) as AppState;
  }

  Widget frame(Widget home, Brightness b) => MaterialApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildAstutoTheme(b),
    home: home,
  );

  Future<void> snap(WidgetTester tester, String name) async {
    for (int f = 0; f < 30; f++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/$name.png'),
    );
    await tester.pumpWidget(const SizedBox());
  }

  for (final Brightness b in Brightness.values) {
    final String t = b == Brightness.dark ? 'dark' : 'light';
    testWidgets('place $t', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await phone(tester);
      await tester.pumpWidget(
        frame(
          const Scaffold(
            body: Stack(
              children: [
                Positioned.fill(child: _Deck()),
                Positioned.fill(child: ColoredBox(color: Color(0x8C141416))),
                Align(alignment: Alignment.bottomCenter, child: PlaceAsk()),
              ],
            ),
          ),
          b,
        ),
      );
      await snap(tester, 'place-$t');
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('delete $t', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await phone(tester);
      await tester.pumpWidget(
        frame(
          Scaffold(
            body: Builder(
              builder: (context) => Stack(
                children: [
                  const Positioned.fill(child: _Deck()),
                  Center(
                    child: GestureDetector(
                      key: const ValueKey('go'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _confirm(context),
                      child: const SizedBox(width: 40, height: 40),
                    ),
                  ),
                ],
              ),
            ),
          ),
          b,
        ),
      );
      await tester.tap(find.byKey(const ValueKey('go')));
      await snap(tester, 'delete-$t');
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('remind $t', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final AppState app = await phone(tester);
      await tester.pumpWidget(
        frame(
          Scaffold(
            body: Stack(
              children: [
                const Positioned.fill(child: _Deck()),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: NotifPrePrompt(
                    app: app,
                    question: 'Why doesn’t Venice sink?',
                  ),
                ),
              ],
            ),
          ),
          b,
        ),
      );
      await snap(tester, 'remind-$t');
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
