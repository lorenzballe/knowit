// Photographs the question asked before a reader's own words go to Claude,
// and the row in Profile that holds the answer, dark and light, at 390x844.
//
//   SHOTS=/some/folder flutter test tool/ai_words_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/card_json.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/debug_flags.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/profile_screen.dart';
import 'package:astuto/state/ai_words.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/account.dart';
import 'package:astuto/sync/board.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/deeper_sheet.dart';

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

final Pill _card = cardFromJson({
  'id': 'thinking-deeper',
  'topic': 'thinking',
  'kind': 'read',
  'difficulty': 'easy',
  'question': 'Why do rare illnesses fool good tests?',
  'answer': 'Because the illness is rare.',
  'move': 'Ask how common it is first.',
  'source': 'Kahneman, Thinking, Fast and Slow, 2011',
});

void main() {
  final String out = Platform.environment['SHOTS'] ?? 'shots';

  setUpAll(() async {
    await _loadFonts();
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
    debugToolsOn = false;
  });

  Future<AppState> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
    tester.view.viewPadding = const FakeViewPadding(
      top: 47 * 3,
      bottom: 34 * 3,
    );
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'knowit.onboarded': true,
      'knowit.plus': true,
    });
    return await tester.runAsync(() async {
      final AppState a = AppState();
      await a.init();
      return a;
    }) as AppState;
  }

  Widget frame(Widget home, Brightness b, Locale locale) => MaterialApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    theme: buildAstutoTheme(b),
    home: home,
  );

  Future<void> snap(WidgetTester tester, String name) async {
    for (int f = 0; f < 20; f++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/$name.png'),
    );
  }

  for (final (String lang, Brightness b) in const [
    ('en', Brightness.dark),
    ('it', Brightness.dark),
    ('it', Brightness.light),
  ]) {
    final String at = '$lang-${b.name}';
    testWidgets('the question $at', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final AppState app = await phone(tester);
      await tester.pumpWidget(
        frame(
          Builder(
            builder: (context) => Scaffold(
              backgroundColor: context.p.surface,
              body: Center(
                child: TextButton(
                  onPressed: () => showDeeperSheet(context, app, _card),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
          b,
          Locale(lang),
        ),
      );
      await tester.tap(find.text('open'));
      for (int f = 0; f < 20; f++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      final Finder box = find.descendant(
        of: find.byKey(const ValueKey('deeper-take')),
        matching: find.byType(TextField),
      );
      await tester.enterText(
        box,
        lang == 'it'
            ? 'Secondo me il test sbaglia metà delle volte.'
            : 'I think the test is wrong half the time.',
      );
      await tester.pump();
      final AppLocalizations l = lookupAppLocalizations(Locale(lang));
      await tester.ensureVisible(find.text(l.deeperAnalyse));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(l.deeperAnalyse));
      await snap(tester, 'question-$at');
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('the row in Profile $at', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final AppState app = await phone(tester);
      await AiWords.set(true, from: 'card');
      await tester.pumpWidget(
        frame(
          Scaffold(
            body: ProfileScreen(
              app: app,
              account: Account(
                uidOverride: 'me',
                boardsOverride: MemoryBoardStore(),
              ),
              onSignedOut: () {},
            ),
          ),
          b,
          Locale(lang),
        ),
      );
      for (int f = 0; f < 10; f++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final Finder row = find.byKey(const ValueKey('profile-ai-words'));
      await tester.scrollUntilVisible(
        row,
        500,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(tester.element(row), alignment: .5);
      await snap(tester, 'profile-$at');
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
