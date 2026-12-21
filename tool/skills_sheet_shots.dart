// The profile's What you want to learn page, on a phone.
//
//   flutter test tool/skills_sheet_shots.dart --update-goldens
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/skills_sheet.dart';

Future<void> _loadFonts() async {
  for (final e in {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
  }.entries) {
    final loader = FontLoader(e.key);
    final bytes = await File(e.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

void main() {
  setUpAll(_loadFonts);
  const Size phone = Size(402, 874);
  testWidgets('skills sheet', (tester) async {
    await tester.binding.setSurfaceSize(phone);
    SharedPreferences.setMockInitialValues({
      'knowit.onboarded': true,
      'knowit.skills': ['money', 'critical'],
    });
    final AppState app = AppState(
      hasPermission: () async => false,
      askPermission: () async => false,
      arm: (_) async {},
      disarm: () async {},
      pushWidget: (_) async {},
    );
    await tester.runAsync(app.init);
    for (final b in [Brightness.dark]) {
      await tester.pumpWidget(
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
            child: SkillsSheet(app: app),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await expectLater(
        find.byType(SkillsSheet),
        matchesGoldenFile('shots/skills-top.png'),
      );
      await tester.drag(
        find.byKey(const ValueKey('profile-skills-list')),
        const Offset(0, -260),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await expectLater(
        find.byType(SkillsSheet),
        matchesGoldenFile('shots/skills-scrolled.png'),
      );
    }
  });

  for (final picked in [
    <String>[],
    ['focus', 'money'],
  ]) {
    testWidgets('first run ${picked.length}', (tester) async {
      tester.view.physicalSize = phone * 2;
      tester.view.devicePixelRatio = 2;
      SharedPreferences.setMockInitialValues({'knowit.skills': picked});
      final AppState app = AppState(
        hasPermission: () async => false,
        askPermission: () async => false,
        arm: (_) async {},
        disarm: () async {},
        pushWidget: (_) async {},
      );
      await tester.runAsync(app.init);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.light),
          debugShowCheckedModeBanner: false,
          home: MediaQuery(
            data: const MediaQueryData(
              size: phone,
              padding: EdgeInsets.only(top: 62, bottom: 34),
            ),
            child: SkillsSheet.firstRun(app: app, onDone: () {}),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await expectLater(
        find.byType(SkillsSheet),
        matchesGoldenFile('shots/skills-first-${picked.length}.png'),
      );
    });
  }
}
