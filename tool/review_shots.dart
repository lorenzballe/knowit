// The owner's December review, on a phone: the opening from the launch
// screen, the welcome's Twenty topics, the top of a page that scrolls under
// its way back (What you want to learn, against Tune your mix), and a card's
// front without its why line.
//
//   flutter test tool/review_shots.dart --update-goldens
//
// Frames of the opening land in tool/shots/review/launch/, for a GIF.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/card_json.dart';
import 'package:astuto/data/why.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/intro_screen.dart';
import 'package:astuto/screens/tune_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/launch_intro.dart';
import 'package:astuto/widgets/pill_card.dart';
import 'package:astuto/widgets/skills_sheet.dart';
import 'package:astuto/widgets/why_sheet.dart';

const Size phone = Size(402, 874);
const EdgeInsets insets = EdgeInsets.only(top: 62, bottom: 34);

Future<void> _loadFonts() async {
  for (final e in {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
    'MaterialIcons':
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  }.entries) {
    final loader = FontLoader(e.key);
    final bytes = await File(e.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAstutoTheme(Brightness.dark),
  debugShowCheckedModeBanner: false,
  home: MediaQuery(
    data: const MediaQueryData(size: phone, padding: insets),
    child: child,
  ),
);

Future<AppState> _state(WidgetTester tester) async {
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
  return app;
}

Future<void> _images(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final e in tester.elementList(find.byType(Image))) {
      final Image img = e.widget as Image;
      await precacheImage(img.image, e);
    }
  });
  await tester.pump();
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('the opening', (tester) async {
    await tester.binding.setSurfaceSize(phone);
    double t = 0;
    late StateSetter set;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, s) {
            set = s;
            return LaunchFrame(t: t, ground: true);
          },
        ),
      ),
    );
    await _images(tester);
    const int frames = 75; // 3 s at 25 fps
    for (int i = 0; i <= frames; i++) {
      set(() => t = i / frames);
      await tester.pump();
      await expectLater(
        find.byType(LaunchFrame),
        matchesGoldenFile(
          'shots/review/launch/f${i.toString().padLeft(3, '0')}.png',
        ),
      );
    }
  });

  testWidgets('the launch screen and the first frame', (tester) async {
    await tester.binding.setSurfaceSize(phone);
    await tester.pumpWidget(_app(const LaunchMark()));
    await _images(tester);
    await expectLater(
      find.byType(LaunchMark),
      matchesGoldenFile('shots/review/launch-mark.png'),
    );
  });

  testWidgets('the first scene shows the name alone', (tester) async {
    await tester.binding.setSurfaceSize(phone);
    await tester.pumpWidget(
      _app(IntroScreen(onContinue: () {}, onSignIn: (_) async => false)),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    for (int f = 0; f < 40; f++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await expectLater(
      find.byType(IntroScreen),
      matchesGoldenFile('shots/review/welcome-astute.png'),
    );
  });

  testWidgets('twenty topics', (tester) async {
    await tester.binding.setSurfaceSize(phone);
    await tester.pumpWidget(
      _app(IntroScreen(onContinue: () {}, onSignIn: (_) async => false)),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    for (int f = 0; f < 10; f++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    await tester.tapAt(const Offset(200, 300));
    for (final (int ms, String name) in [
      (260, 'a'),
      (260, 'b'),
      (260, 'c'),
      (1800, 'rest'),
    ]) {
      for (int k = 0; k < ms ~/ 20; k++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      await expectLater(
        find.byType(IntroScreen),
        matchesGoldenFile('shots/review/twenty-$name.png'),
      );
    }
  });

  testWidgets('what you want to learn, scrolled', (tester) async {
    await tester.binding.setSurfaceSize(phone);
    final AppState app = await _state(tester);
    await tester.pumpWidget(_app(SkillsSheet(app: app)));
    await tester.pump(const Duration(milliseconds: 500));
    final Finder list = find.byKey(const ValueKey('profile-skills-list'));
    await tester.drag(list, const Offset(0, -420));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.drag(list, const Offset(0, 40));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(
      find.byType(SkillsSheet),
      matchesGoldenFile('shots/review/skills-scrolled.png'),
    );
  });

  testWidgets('tune your mix, scrolled', (tester) async {
    await tester.binding.setSurfaceSize(phone);
    final AppState app = await _state(tester);
    await tester.pumpWidget(
      _app(TuneScreen(app: app, picked: app.pickedTopics)),
    );
    await tester.pump(const Duration(milliseconds: 500));
    final Finder list = find.byKey(const ValueKey('tune-page'));
    await tester.drag(list, const Offset(0, -420));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.drag(list, const Offset(0, 40));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(
      find.byType(TuneScreen),
      matchesGoldenFile('shots/review/tune-scrolled.png'),
    );
  });

  testWidgets('a card dealt at random, its front', (tester) async {
    await tester.binding.setSurfaceSize(phone);
    final pill = cardFromJson(
      (jsonDecode(
                File(
                  'tool/cards/bank/language/language-japanese-4.json',
                ).readAsStringSync(),
              )
              as Map)
          .cast<String, Object?>(),
    );
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            final why = CardWhy(
              kind: WhyKind.random,
              pill: pill,
              level: WhyLevel.some,
            );
            final note = cardNote(AppLocalizations.of(context)!, why);
            return Scaffold(
              backgroundColor: Colors.black,
              body: Padding(
                padding: const EdgeInsets.fromLTRB(18, 130, 18, 120),
                child: PillCard(
                  pill: pill,
                  flipped: false,
                  note: note?.$1,
                  noteIcon: note?.$2,
                  onNote: () {},
                  onSave: () {},
                  onShare: () {},
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await expectLater(
      find.byType(Scaffold).first,
      matchesGoldenFile('shots/review/card-front.png'),
    );
  });
}
