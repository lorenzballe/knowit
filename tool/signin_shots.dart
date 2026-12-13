// Photographs a sign-in under way: the veil over the account's sheet while
// Apple's sheet is up (signin-waiting-*) and the moment it is done
// (signin-done-*), at night and on paper, on a 390 × 844 phone.
//
//   SHOTS=/some/folder flutter test tool/signin_shots.dart
//
// A camera, not a check: it lives outside test/ so CI never runs it. Apple
// and Firebase are stand-ins: the sheet never answers until the camera has
// its picture.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/account.dart';
import 'package:astuto/sync/identity.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/sign_in_sheet.dart';
import 'package:astuto/widgets/sign_in_veil.dart';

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

class _NoOne extends Fake implements FirebaseAuth {
  @override
  User? get currentUser => null;
}

class _Hung extends Identity {
  final Completer<IdentityResult> waiting = Completer<IdentityResult>();
  @override
  Future<IdentityResult> apple() => waiting.future;
  @override
  Future<IdentityResult> google() => waiting.future;
}

/// A page to sign in over: something of the app behind the sheet.
class _Behind extends StatelessWidget {
  const _Behind();

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Scaffold(
      backgroundColor: p.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profile', style: AppText.display(size: 32, color: p.ink)),
              const SizedBox(height: 18),
              for (final (Color c, String t) in const [
                (Color(0xFFFF2E9C), '12 days in a row'),
                (Color(0xFF2B4BFF), '148 cards read'),
                (Color(0xFF00B083), '23 saved'),
              ])
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  height: 92,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: c.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    t,
                    style: AppText.display(size: 20, color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  final String out =
      Platform.environment['SHOTS'] ?? '/tmp/claude-0/s/601910392173';

  setUpAll(_loadFonts);

  for (final Brightness b in Brightness.values) {
    final String name = b == Brightness.dark ? 'dark' : 'light';
    testWidgets('sign-in veil, $name', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      final _Hung sheets = _Hung();
      final Account account = Account(authOverride: _NoOne(), identity: sheets);
      final AppState app = AppState();
      final GlobalKey shot = GlobalKey();
      final ValueNotifier<bool> done = ValueNotifier(false);

      await tester.pumpWidget(
        RepaintBoundary(
          key: shot,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildAstutoTheme(b),
            builder: (context, child) => Stack(
              children: [
                child!,
                ValueListenableBuilder<bool>(
                  valueListenable: done,
                  builder: (context, d, _) => d
                      ? const SignInVeilView(
                          method: 'Apple',
                          phase: SignInVeilPhase.done,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
            home: Builder(
              builder: (context) => GestureDetector(
                onTap: () => showSignInSheet(
                  context,
                  account: account,
                  app: app,
                  door: SignInDoor.profile,
                ),
                child: const _Behind(),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        final BuildContext ctx = tester.element(find.byType(_Behind));
        for (final String a in const [
          'assets/brand/mark-dark.png',
          'assets/brand/mark-light.png',
        ]) {
          await precacheImage(AssetImage(a), ctx);
        }
      });
      await tester.tap(find.byType(_Behind));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('sign-in-apple')));
      for (int i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 40));
      }
      expect(find.byKey(const ValueKey('sign-in-veil')), findsOneWidget);
      await _save(tester, shot, '$out/signin-waiting-$name.png');

      // The done moment, laid over the sheet where the real one would be.
      sheets.waiting.complete(const IdentityResult(IdentityOutcome.cancelled));
      for (int i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 40));
      }
      expect(find.byKey(const ValueKey('sign-in-veil')), findsNothing);
      done.value = true;
      for (int i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 40));
      }
      await _save(tester, shot, '$out/signin-done-$name.png');
      done.value = false;
      await tester.pump(const Duration(seconds: 1));
      debugDefaultTargetPlatformOverride = null;
    });
  }
}

Future<void> _save(WidgetTester tester, GlobalKey key, String path) async {
  await tester.runAsync(() async {
    final RenderRepaintBoundary boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image image = await boundary.toImage(pixelRatio: 1);
    final ByteData? bytes = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    await File(path).writeAsBytes(bytes!.buffer.asUint8List());
  });
}
