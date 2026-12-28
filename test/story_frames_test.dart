// The frames of the true stories: every story written to be played has a
// drawn frame for every stop, each drawn without a fault on a small phone
// and a large one, the question's outcomes as filled pills.
//
// With SHOTS set to a folder, the frames of a few stories are written there
// as PNGs as well:
//
//   SHOTS=/tmp/shots flutter test test/story_frames_test.dart
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/story_art.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/explore/story_art.dart';
import 'package:astuto/widgets/explore/story_picture.dart';
import 'package:astuto/widgets/explore/story_player.dart';

import 'stories_back.dart';

Future<void> _loadFonts() async {
  const faces = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
  };
  for (final face in faces.entries) {
    final loader = FontLoader(face.key);
    final bytes = await File(face.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

void _phone(WidgetTester tester, Size size) {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  final bool notched = size.height > 700;
  final FakeViewPadding bars = FakeViewPadding(
    top: (notched ? 59 : 20) * 2,
    bottom: notched ? 34 * 2 : 0,
  );
  tester.view.padding = bars;
  tester.view.viewPadding = bars;
  addTearDown(tester.view.reset);
}

const _shotsKey = ValueKey('shot');

Widget _host(Widget child) => RepaintBoundary(
  key: _shotsKey,
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildAstutoTheme(Brightness.dark),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child,
      ),
    ),
  ),
);

/// The stories written to be played, those retired among them: one still
/// opens where a reader holds it.
List<Pill> get _stories => [
  for (final Pill p in PillBank.cards)
    if (p.scene is StoryScene) p,
];

Future<void> _shoot(WidgetTester tester, String name) async {
  final String? dir = Platform.environment['SHOTS'];
  if (dir == null) return;
  final RenderRepaintBoundary b = tester.renderObject(find.byKey(_shotsKey));
  await tester.runAsync(() async {
    final ui.Image image = await b.toImage(pixelRatio: 2);
    final ByteData? png = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    await Directory(dir).create(recursive: true);
    await File('$dir/$name.png').writeAsBytes(png!.buffer.asUint8List());
  });
}

/// Plays [p] by tapping, calling [at] on every stop.
Future<void> _play(
  WidgetTester tester,
  Pill p,
  Future<void> Function(int stop) at,
) async {
  final StoryScene s = p.scene! as StoryScene;
  final Size screen = tester.view.physicalSize / tester.view.devicePixelRatio;
  for (int stop = 0; stop < s.stops; stop++) {
    await tester.pump(const Duration(milliseconds: 50));
    await at(stop);
    if (stop == s.askAt) {
      await tester.tap(find.byKey(ValueKey('story-option-${s.answer}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    } else {
      await tester.tapAt(Offset(screen.width * 0.85, screen.height * 0.3));
      await tester.pump();
    }
  }
}

void main() {
  setUpAll(_loadFonts);
  setUp(() => PillBank.adopt(bankWithStories));
  tearDown(PillBank.reset);

  test('every story written to be played has a frame for every scene', () {
    expect(_stories, isNotEmpty);
    for (final Pill p in _stories) {
      final StoryScene s = p.scene! as StoryScene;
      final StoryFrames? f = kStoryFrames[p.id];
      expect(f, isNotNull, reason: '${p.id} has no frames');
      expect(f!.scenes.length, s.scenes.length, reason: p.id);
      for (int stop = 0; stop < s.stops; stop++) {
        expect(storyArtFor(p.id, s, stop).items, isNotEmpty);
      }
    }
    // Frames kept for a card that is no story are a typo.
    final Set<String> ids = {for (final Pill p in _stories) p.id};
    expect(kStoryFrames.keys.where((k) => !ids.contains(k)), isEmpty);
  });

  test('every story is told over a painting the site carries', () {
    for (final Pill p in _stories) {
      final StoryPicture? pic = (p.scene! as StoryScene).picture;
      expect(pic, isNotNull, reason: p.id);
      expect(pic!.credit, isNotEmpty, reason: p.id);
      expect(
        File('web/cards/${pic.image}').existsSync(),
        isTrue,
        reason: '${p.id}: ${pic.image}',
      );
    }
  });

  test('a painting written wrong is no painting, never a fault', () {
    for (final Object? raw in [
      null,
      3,
      'x',
      <String, Object?>{},
      {'image': 4},
    ]) {
      expect(StoryPicture.parse(raw), isNull, reason: '$raw');
    }
  });

  test('every glyph draws a scene of its own', () {
    for (final StoryGlyph g in StoryGlyph.values) {
      expect(fallbackArt(g).items, isNotEmpty, reason: g.name);
    }
  });

  for (final Size phone in const [Size(375, 667), Size(430, 932)]) {
    testWidgets('every frame of every story draws whole on a '
        '${phone.width.round()} wide phone', (tester) async {
      _phone(tester, phone);
      for (final Pill p in _stories) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(_host(StoryPlayer(pill: p)));
        await _play(tester, p, (stop) async {
          expect(tester.takeException(), isNull, reason: '${p.id} @$stop');
          // Its painting, or its drawing where there is none.
          final int seen =
              find.byType(StoryArtView).evaluate().length +
              find.byType(StoryPictureView).evaluate().length;
          expect(seen, 1, reason: '${p.id} @$stop shows nothing');
        });
      }
    });
  }

  testWidgets('the outcomes are filled pills, no outlines', (tester) async {
    _phone(tester, const Size(375, 667));
    final Pill p = PillBank.byId('economics-corruption-2')!;
    final StoryScene s = p.scene! as StoryScene;
    await tester.pumpWidget(_host(StoryPlayer(pill: p)));
    await _play(tester, p, (stop) async {
      if (stop != s.askAt) return;
      for (int i = 0; i < s.options.length; i++) {
        final Finder box = find.descendant(
          of: find.byKey(ValueKey('story-option-$i')),
          matching: find.byType(AnimatedContainer),
        );
        final BoxDecoration d =
            tester.widget<AnimatedContainer>(box).decoration! as BoxDecoration;
        expect(d.border, isNull);
        expect(d.color, isNotNull);
      }
    });
  });

  testWidgets('frames of a few stories, for the eye', (tester) async {
    if (Platform.environment['SHOTS'] == null) return;
    for (final (Size phone, String tag) in const [
      (Size(402, 874), 'iphone'),
      (Size(375, 667), 'se'),
    ]) {
      _phone(tester, phone);
      for (final String id in const [
        'economics-corruption-2',
        'medicine-doctors-who-were-right-1',
        'technology-chatbots-2',
        'space-reusable-boosters-6',
      ]) {
        if (tag == 'se' && id != 'economics-corruption-2') continue;
        final Pill p = PillBank.byId(id)!;
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(_host(StoryPlayer(pill: p)));
        await _play(tester, p, (stop) => _shoot(tester, '$id-$tag-$stop'));
      }
    }
  });
}
