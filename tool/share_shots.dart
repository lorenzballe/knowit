// Every share sheet, as the owner sees it: a card's, the link copied, the
// day's, the record's and the invitation — 402 × 874 at night, and a card's
// by day.
//
//   flutter test tool/share_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it.
// SHOTS is where the pictures go (tool/shots/share by default).
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show debugDisableShadows;
import 'package:flutter/services.dart' show FontLoader, SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/invite.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/invite_sheet.dart';
import 'package:astuto/widgets/record_share_sheet.dart';
import 'package:astuto/widgets/share_day.dart';
import 'package:astuto/widgets/share_sheet.dart';
import 'package:astuto/widgets/share_targets.dart';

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

class _Server implements InviteServer {
  @override
  Future<Object?> state({required bool make}) async => {
    'code': 'K7MQ2P',
    'weeks': 1,
    'cap': 8,
    'friends': 1,
    'redeem': 'open',
  };

  @override
  Future<Object?> redeem(String code) async => null;
}

void main() {
  setUpAll(_loadFonts);
  final String out = Platform.environment['SHOTS'] ?? 'shots/share';
  const Size phone = Size(402, 874);

  setUp(() {
    // Real, soft shadows: a test draws them hard by default.
    debugDisableShadows = false;
    shareCanOpen = (_) async => true;
    resetShareApps();
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
    TestWidgetsFlutterBinding.ensureInitialized()
        .defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async => null);
  });

  Future<void> settle(WidgetTester t, [int frames = 12]) async {
    for (var i = 0; i < frames; i++) {
      await t.pump(const Duration(milliseconds: 80));
    }
  }

  /// A page with one button that opens [open], over which the sheet rises.
  Future<void> host(
    WidgetTester t,
    Future<void> Function(BuildContext) open, {
    Brightness b = Brightness.dark,
  }) async {
    await t.binding.setSurfaceSize(phone);
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(b),
        debugShowCheckedModeBanner: false,
        home: MediaQuery(
          data: const MediaQueryData(
            size: phone,
            padding: EdgeInsets.only(top: 62, bottom: 34),
          ),
          child: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => open(context),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await settle(t, 14);
  }

  Future<void> shoot(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('$out/$name.png'),
  );

  Pill card() => PillBank.cards.firstWhere(
    (p) => p.asksSomething && p.challenge is! TakeASide,
  );

  testWidgets('card', variant: TargetPlatformVariant.only(TargetPlatform.iOS), (t) async {
    SharedPreferences.setMockInitialValues({});
    await host(t, (c) => showShareSheet(c, card()));
    await shoot('share-card');
    await t.tap(find.byKey(const ValueKey('share-copy-link')));
    await settle(t, 5);
    await shoot('share-card-copied');
    await t.pump(const Duration(seconds: 2));
    debugDisableShadows = true;
  });

  testWidgets('card by day', variant: TargetPlatformVariant.only(TargetPlatform.iOS), (t) async {
    SharedPreferences.setMockInitialValues({'knowit.theme': 'light'});
    await host(t, (c) => showShareSheet(c, card()), b: Brightness.light);
    await shoot('share-card-light');
    debugDisableShadows = true;
  });

  testWidgets('day', variant: TargetPlatformVariant.only(TargetPlatform.iOS), (t) async {
    SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
    final AppState app = AppState();
    await t.runAsync(app.init);
    await host(t, (c) => ShareDay.send(c, app, from: 'shots'));
    await shoot('share-day');
    debugDisableShadows = true;
  });

  testWidgets('record', variant: TargetPlatformVariant.only(TargetPlatform.iOS), (t) async {
    SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
    final AppState app = AppState();
    await t.runAsync(app.init);
    await host(t, (c) => showRecordShareSheet(c, app));
    await shoot('share-record');
    debugDisableShadows = true;
  });

  testWidgets('invite', variant: TargetPlatformVariant.only(TargetPlatform.iOS), (t) async {
    SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
    // ignore: invalid_use_of_visible_for_testing_member
    Invites.useForTest(
      Invites(
        serverOverride: _Server(),
        reachableOverride: true,
        planOverride: () async {},
      ),
    );
    final AppState app = AppState();
    await t.runAsync(app.init);
    await host(t, (c) => showInviteSheet(c, app));
    await settle(t, 10);
    await shoot('share-invite');
    debugDisableShadows = true;
  });
}
