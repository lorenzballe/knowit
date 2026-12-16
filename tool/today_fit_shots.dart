// Photographs Today as a phone shows it — the real shell, its tab bar, the
// status bar's and the home indicator's insets — on four phones, to see
// where the card stands under the word Today and how much of the screen it
// takes.
//
//   flutter test tool/today_fit_shots.dart --update-goldens \
//     --dart-define=FIT_DIR=/some/folder --dart-define=FIT_TAG=after
//
// A camera, not a check: it lives outside test/ so CI never runs it.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/books/player_room.dart';
import 'package:astuto/courses/course_catalog.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/voice.dart';
import 'package:astuto/courses/voice_player_view.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/main.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/account.dart';
import 'package:astuto/sync/board.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/pill_card_stack.dart';

import '../test/explore/core_harness.dart' show readyApp;
import '../test/flutter_test_config.dart' show fixtureCourses;

const String _dir = String.fromEnvironment('FIT_DIR', defaultValue: 'shots');
const String _tag = String.fromEnvironment('FIT_TAG', defaultValue: 'after');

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
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

/// A phone: its size in points and its real top and bottom insets.
typedef _Phone = ({String name, Size size, double top, double bottom});

const List<_Phone> _phones = [
  (name: 'se-375x667', size: Size(375, 667), top: 20, bottom: 0),
  (name: 'iphone-390x844', size: Size(390, 844), top: 47, bottom: 34),
  (name: 'promax-430x932', size: Size(430, 932), top: 59, bottom: 34),
  (name: 'android-412x915', size: Size(412, 915), top: 24, bottom: 24),
];

void main() {
  // The fixture courses the tests start from (test/flutter_test_config.dart).
  CourseCatalog.baseline = fixtureCourses();
  CourseCatalog.reset();
  final Course course = kCourses[3];
  VoicePlayer.audio = false;
  setUpAll(() async {
    await _loadFonts();
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
  });

  for (final _Phone phone in _phones) {
    for (final String card in const ['economics-decoy-options-7', 'playing']) {
      testWidgets('${phone.name} $card', (tester) async {
        final bool playing = card == 'playing';
        BookPlayerRoom.reset();
        VoicePlayer.instance.debugReset();
        if (playing) {
          VoicePlayer.instance.debugShow(course, course.lessons[1]);
        }
        addTearDown(VoicePlayer.instance.debugReset);
        tester.view.physicalSize = phone.size * 2;
        tester.view.devicePixelRatio = 2;
        tester.view.padding = FakeViewPadding(
          top: phone.top * 2,
          bottom: phone.bottom * 2,
        );
        tester.view.viewPadding = tester.view.padding;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
        final AppState app = AppState(clock: () => DateTime(2026, 12, 3, 9));
        await app.init();
        final Pill? wanted = PillBank.byId(
          playing ? 'economics-decoy-options-7' : card,
        );
        if (wanted != null) {
          app.todaysDeck = [
            app.todaysDeck.first,
            wanted,
            ...app.todaysDeck.where((p) => p.id != wanted.id).skip(1).take(3),
          ];
        }
        app.todayIndex = 1;
        app.pillsRead = 3;
        await tester.pumpWidget(
          RepaintBoundary(
            key: const ValueKey('shot'),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: buildAstutoTheme(Brightness.dark),
              navigatorKey: BookPlayerRoom.navigator,
              navigatorObservers: [BookPlayerRoom.routes],
              builder: (context, child) =>
                  VoicePlayerHost(child: child ?? const SizedBox.shrink()),
              home: AstutoShell(
                app: app,
                account: Account(
                  uidOverride: 'me',
                  boardsOverride: MemoryBoardStore(),
                ),
                onSignedOut: () {},
              ),
            ),
          ),
        );
        for (int i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        final Finder deck = find.byType(PillCardStack);
        if (deck.evaluate().isNotEmpty) {
          final Rect r = tester.getRect(deck);
          final Finder title = find.text('Today').first;
          final Rect t = tester.getRect(title);
          // ignore: avoid_print
          print(
            '${phone.name} $card: Today ${t.top.toStringAsFixed(1)}-'
            '${t.bottom.toStringAsFixed(1)}, deck ${r.left.toStringAsFixed(1)},'
            '${r.top.toStringAsFixed(1)} ${r.width.toStringAsFixed(1)}x'
            '${r.height.toStringAsFixed(1)}, gap '
            '${(r.top - t.bottom).toStringAsFixed(1)}',
          );
        }
        final RenderRepaintBoundary b = tester.renderObject(
          find.byKey(const ValueKey('shot')),
        );
        await tester.runAsync(() async {
          final ui.Image img = await b.toImage(pixelRatio: 2);
          final ByteData? png = await img.toByteData(
            format: ui.ImageByteFormat.png,
          );
          Directory(_dir).createSync(recursive: true);
          File('$_dir/${_tag}_${phone.name}_$card.png')
              .writeAsBytesSync(png!.buffer.asUint8List());
        });
      });
    }
  }

  // The paywall scrolled part way, as the owner's own screenshot has it:
  // its ends should fade into the page, not be sliced.
  for (final double by in const [0, 180, 420]) {
    testWidgets('paywall scrolled $by', (tester) async {
      tester.view.physicalSize = const Size(390, 844) * 2;
      tester.view.devicePixelRatio = 2;
      tester.view.padding = const FakeViewPadding(top: 47 * 2, bottom: 34 * 2);
      tester.view.viewPadding = tester.view.padding;
      addTearDown(tester.view.reset);
      final AppState app = await readyApp({'knowit.plus': false});
      await tester.pumpWidget(
        RepaintBoundary(
          key: const ValueKey('shot'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildAstutoTheme(Brightness.dark),
            home: PaywallScreen(app: app, source: 'see the plans'),
          ),
        ),
      );
      for (int i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
      final Finder scroll = find.byType(Scrollable).first;
      if (by > 0) {
        final ScrollableState st = tester.state(scroll);
        st.position.jumpTo(by.clamp(0, st.position.maxScrollExtent));
      }
      for (int i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
      final RenderRepaintBoundary b = tester.renderObject(
        find.byKey(const ValueKey('shot')),
      );
      await tester.runAsync(() async {
        final ui.Image img = await b.toImage(pixelRatio: 2);
        final ByteData? png = await img.toByteData(
          format: ui.ImageByteFormat.png,
        );
        Directory(_dir).createSync(recursive: true);
        File('$_dir/${_tag}_paywall_${by.round()}.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
      });
    });
  }
}
