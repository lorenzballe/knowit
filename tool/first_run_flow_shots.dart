// The whole first run, one picture a step, at the owner's phone.
//   SHOTS=<folder> flutter test --update-goldens tool/first_run_flow_shots.dart
import 'dart:io';
import 'dart:typed_data';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/loves_screen.dart';
import 'package:astuto/screens/personalize_screen.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/skills_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

import '../test/explore/core_harness.dart';

void main() {
  setUpAll(() async {
    for (final e in {
      'Fraunces': 'assets/fonts/Fraunces.ttf',
      'Figtree': 'assets/fonts/Figtree.ttf',
      // The phone's own letters, by their nearest kin on this machine.
      'Roboto': '/usr/share/fonts/opentype/inter/Inter-Regular.otf',
      'MaterialIcons':
          '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    }.entries) {
      final File f = File(e.value);
      if (!f.existsSync()) continue;
      final b = await f.readAsBytes();
      final FontLoader face = FontLoader(e.key)
        ..addFont(Future.value(ByteData.view(Uint8List.fromList(b).buffer)));
      if (e.key == 'Roboto') {
        final Uint8List bold = File(
          e.value.replaceAll('Regular', 'SemiBold'),
        ).readAsBytesSync();
        face.addFont(Future.value(ByteData.view(bold.buffer)));
      }
      await face.load();
    }
  });
  final String out = Platform.environment['SHOTS'] ?? 'shots';
  testWidgets('first run', (tester) async {
    tester.view.physicalSize = const Size(402, 874) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final app = (await tester.runAsync(() => readyApp({})))!;
    // The app's icon on the notification, decoded ahead of the first picture.
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => precacheImage(
        const AssetImage('assets/brand/mark-light.png'),
        tester.element(find.byType(SizedBox)),
      ),
    );
    Future<void> take(String name, Widget page, {String? tap}) async {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(name),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          debugShowCheckedModeBanner: false,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(top: 62, bottom: 34),
            ),
            child: child!,
          ),
          home: page,
        ),
      );
      for (int i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
      if (tap != null) {
        await tester.tap(find.byKey(ValueKey(tap)));
        for (int i = 0; i < (tap.contains('why') ? 4 : 14); i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$out/$name.png'),
      );
    }

    for (final (int i, String n) in ['why', 'time', 'when', 'goal'].indexed) {
      await take(
        '${i + 1}-$n',
        PersonalizeScreen(app: app, onDone: () {}, startAt: i, after: 2),
      );
    }
    // The answers as they are being picked, before the page turns.
    for (final (int i, String key, String n) in const [
      (0, 'personal-why-curiosity', 'why-picked'),
      (1, 'personal-minutes-10', 'time-picked'),
      (2, 'personal-when-morning', 'when-morning'),
      (2, 'personal-when-lunch', 'when-lunch'),
      (3, 'personal-goal-30', 'goal-30'),
      (3, 'personal-goal-3', 'goal-3'),
    ]) {
      await take(
        '${i + 1}-$n',
        PersonalizeScreen(app: app, onDone: () {}, startAt: i, after: 2),
        tap: key,
      );
    }
    LovesScreen loves(List<String> picked) => LovesScreen(
      initial: picked,
      onDone: (_) {},
      onSkip: () {},
      last: false,
    );
    await take('5-loves', loves(const []));
    await take('5-loves-picked', loves(const ['space', 'history']));
    await take('6-skills', SkillsSheet.firstRun(app: app, onDone: () {}, onBack: () {}));
    app.setSkills(['money', 'focus', 'critical']);
    await take('6-skills-picked', SkillsSheet.firstRun(app: app, onDone: () {}, onBack: () {}));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });
}
