// Photographs a card published from the server (remote/cards/, docs/REMOTE.md)
// where a reader meets it: on Today, under a cover, then on the whole screen
// before and after it is answered, and on Explore's shelves; on a 402 by 874
// phone and a 375 by 667 one, at night and on paper. The worked example
// (remote/examples/cards-first-light/) unless CARD_FOLDER names another.
//
// The page itself is drawn by a browser, not by Flutter: where it would be,
// the camera sets a photograph of it taken at that very size by
// tool/remote/card_shots.cjs. So it runs twice — once to learn the sizes
// (written to PAGE_SHOTS/sizes.json), then, once they are photographed, to
// take the pictures:
//
//   SHOTS=out PAGE_SHOTS=pages flutter test tool/remote_card_shots.dart
//   for each "<w>x<h>-<look>" in pages/sizes.json:
//     node tool/remote/card_shots.cjs <page> <card.json> pages \
//       --name <w>x<h>-<look> --size <w>x<h> --scale 3 --theme <look>
//   SHOTS=out PAGE_SHOTS=pages flutter test tool/remote_card_shots.dart
//
// A camera, not a check: it lives outside test/ so CI never runs it.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/card_page_store_base.dart';
import 'package:astuto/data/card_pages.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart' show dateKey;
import 'package:astuto/data/story_day.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/remote/remote_cards.dart';
import 'package:astuto/screens/explore_screen.dart';
import 'package:astuto/screens/today_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/served.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/today_cover.dart';
import 'package:astuto/widgets/web/card_kit.dart';
import 'package:astuto/widgets/web/card_thumb.dart';
import 'package:astuto/widgets/web/fake_web_surface.dart';
import 'package:astuto/widgets/web/page_messages.dart';
import 'package:astuto/widgets/web/web_surface.dart';

import '../test/explore/core_harness.dart' show loadFonts, readyApp;
import '../test/web/thumbs_harness.dart' show onePixel;

final DateTime _day = () {
  var d = DateTime(2026, 12, 2, 9);
  while (storyDayOn(d)) {
    d = d.add(const Duration(days: 1));
  }
  return d;
}();

/// The card as the bundler publishes it, its page, and its two pictures.
late Map<String, Object?> _card;
late String _id, _page;
final Map<String, Uint8List> _thumbs = {};

Future<void> _load() async {
  final String folder =
      Platform.environment['CARD_FOLDER'] ??
      'remote/examples/cards-first-light';
  final ProcessResult run = await Process.run('python3', [
    '-c',
    'import json, sys; from pathlib import Path; '
        'sys.path.insert(0, "tool/remote"); from parts import cards; '
        'doc = cards.load(Path(sys.argv[1])); '
        'print(json.dumps({"cards": cards.published(doc)["cards"], '
        '"pages": {k: v for k, v in cards.pages_of(doc).items() '
        'if isinstance(v, str)}}))',
    folder,
  ]);
  if (run.exitCode != 0) throw StateError('${run.stderr}');
  final Map<String, Object?> doc =
      jsonDecode(run.stdout as String) as Map<String, Object?>;
  _card = (doc['cards']! as List).first as Map<String, Object?>;
  _id = _card['id']! as String;
  _page = ((doc['pages']! as Map).values.first) as String;
  final Directory thumbs = Directory('$folder/$_id/thumbs');
  for (final String side in ['front', 'back']) {
    final File f = File('${thumbs.path}/$side.webp');
    if (f.existsSync()) _thumbs[side] = f.readAsBytesSync();
  }
}

class _InstantKit extends CardKit {
  @override
  Future<String> page(String html, PageEnv env) => Future.value(html);
}

/// A few of the bank's cards of the same subject, beside it on a shelf.
List<String> _neighbours() => [
  for (final p in PillBank.cards.where(
    (p) => p.topic == 'Space' && p.web?.thumbs != null,
  ))
    p.id,
].take(4).toList();

void _serve() => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'remote-card-shots',
      'app': <String, Object?>{},
      'strings': <String, Object?>{},
      'looks': null,
      'cards': {
        'cards': [_card],
      },
      'today': {
        'days': [
          {
            'date': dateKey(_day),
            'cards': [
              {
                'id': _id,
                'present': 'full',
                'cover': {
                  'kicker': {'en': 'New today'},
                },
              },
              {'dealt': true},
              {'dealt': true},
              {'dealt': true},
              {'dealt': true},
            ],
          },
        ],
      },
      'explore': {
        'sections': [
          {'id': 'nothing', 'block': 'nothing-here'},
          {
            'id': 'new-hero',
            'block': 'hero',
            'size': 'm',
            'title': {'en': 'New from the server'},
            'source': {
              'ids': [_id],
            },
          },
          {
            'id': 'new-row',
            'block': 'carousel',
            'size': 'l',
            'title': {'en': 'Space, this week'},
            'source': {
              'ids': [_id, ..._neighbours()],
            },
          },
        ],
      },
    }),
  ),
);

class _Phone {
  const _Phone(this.size, this.top, this.bottom);
  final Size size;
  final double top, bottom;
  String get name => '${size.width.round()}x${size.height.round()}';
}

const List<_Phone> _phones = [
  _Phone(Size(402, 874), 62, 34),
  _Phone(Size(375, 667), 20, 0),
];

/// The sizes the page was drawn at, by `<w>x<h>-<look>`.
final Set<String> _sizes = {};
String _side = 'front';
String _look = 'dark';
final Map<String, MemoryImage> _photos = {};

String? get _pages => Platform.environment['PAGE_SHOTS'];

MemoryImage? _photo(String key, String side) {
  final String? dir = _pages;
  if (dir == null) return null;
  return _photos.putIfAbsent('$key-$side', () {
    final File f = File('$dir/$key-$side.png');
    return MemoryImage(f.existsSync() ? f.readAsBytesSync() : Uint8List(0));
  });
}

Widget _face(FakeWebSurface surface) => LayoutBuilder(
  builder: (context, box) {
    final String key =
        '${box.maxWidth.round()}x${box.maxHeight.round()}-$_look';
    _sizes.add(key);
    final MemoryImage? photo = _photo(key, _side);
    if (photo == null || photo.bytes.isEmpty) {
      return ColoredBox(color: surface.background ?? Colors.black);
    }
    return Image(image: photo, fit: BoxFit.fill, gaplessPlayback: true);
  },
);

Future<void> _frames(WidgetTester tester, int n) async {
  for (int i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _settle() async {
  for (int i = 0; i < 6; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// Decodes every photograph of the page now drawn, so the frame shows it.
Future<void> _develop(WidgetTester tester) async {
  await tester.runAsync(() async {
    final BuildContext context = tester.element(find.byType(Scaffold).first);
    for (final MemoryImage i in _photos.values) {
      if (i.bytes.isNotEmpty) await precacheImage(i, context);
    }
  });
  await _frames(tester, 2);
}

Future<void> _shoot(WidgetTester tester, String name) async {
  final String? dir = Platform.environment['SHOTS'];
  if (dir == null) return;
  await _develop(tester);
  final RenderRepaintBoundary b = tester.renderObject(
    find.byKey(const ValueKey('shot')),
  );
  await tester.runAsync(() async {
    final ui.Image image = await b.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await Directory(dir).create(recursive: true);
    await File('$dir/$name.png').writeAsBytes(data!.buffer.asUint8List());
  });
}

void _phone(WidgetTester tester, _Phone phone) {
  tester.view.physicalSize = phone.size * 3;
  tester.view.devicePixelRatio = 3;
  final FakeViewPadding pad = FakeViewPadding(
    top: phone.top * 3,
    bottom: phone.bottom * 3,
  );
  tester.view.padding = pad;
  tester.view.viewPadding = pad;
  addTearDown(tester.view.reset);
}

Widget _app(Brightness light, Widget screen) => RepaintBoundary(
  key: const ValueKey('shot'),
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildAstutoTheme(light),
    home: Scaffold(body: SafeArea(child: screen)),
  ),
);

void main() {
  setUpAll(() async {
    await loadFonts();
    await _load();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => Directory.systemTemp.path,
        );
  });
  tearDownAll(() async {
    final String? dir = _pages;
    if (dir == null) return;
    await Directory(dir).create(recursive: true);
    await File('$dir/sizes.json')
        .writeAsString(jsonEncode(_sizes.toList()..sort()));
  });
  setUp(() {
    Remote.reset();
    PillBank.reset();
    RemoteCards.reset();
    Served.useForTest(Served());
    Remote.fetch = (_) async => null;
    CardPages.instance = CardPages(
      fetch: (url) async =>
          url.path.endsWith('/remote/$_id.html') ? _page : null,
      store: MemoryPageStore(),
    );
    CardKit.instance = _InstantKit();
    FakeWebSurface.reset();
    WebSurfaces.debugUse(() => FakeWebSurface(face: _face));
    // The card's own pictures from its folder; the bank's, as their stand-in.
    CardThumb.image = (url) {
      for (final MapEntry<String, Uint8List> t in _thumbs.entries) {
        if (url.path.endsWith('/remote/$_id-${t.key}.webp')) {
          return MemoryImage(t.value);
        }
      }
      return onePixel;
    };
    _side = 'front';
  });
  tearDown(() {
    WebSurfaces.debugUse(null);
    CardKit.instance = CardKit();
    RemoteCards.reset();
  });

  for (final _Phone phone in _phones) {
    for (final Brightness light in Brightness.values) {
      final String look = light == Brightness.dark ? 'dark' : 'light';

      testWidgets('today ${phone.name} $look', (tester) async {
        _look = look;
        _phone(tester, phone);
        final AppState app = await tester.runAsync(() async {
          _serve();
          SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
          final AppState app = AppState(clock: () => _day);
          await app.init();
          await _settle();
          return app;
        }) as AppState;
        await tester.pumpWidget(_app(light, TodayScreen(app: app)));
        await _frames(tester, 12);
        expect(find.byType(TodayCover), findsOneWidget);
        await _shoot(tester, 'today-cover-${phone.name}-$look');
        await tester.tap(find.byType(TodayCover));
        await _frames(tester, 10);
        await tester.runAsync(_settle);
        await _frames(tester, 10);
        await _shoot(tester, 'today-open-${phone.name}-$look');
        final FakeWebSurface page = FakeWebSurface.made.lastWhere(
          (s) => s.html != null && s.html == _page,
        );
        _side = 'back';
        page.say(
          const PageAnswer(choice: '8 minutes', correct: true, sure: 80),
        );
        await _frames(tester, 12);
        await _shoot(tester, 'today-answered-${phone.name}-$look');
        expect(app.judgements.where((j) => j.pillId == _id).length, 1);
        expect(tester.takeException(), isNull);
      });

      testWidgets('explore ${phone.name} $look', (tester) async {
        _look = look;
        _phone(tester, phone);
        final AppState app = await tester.runAsync(() async {
          _serve();
          final AppState app = await readyApp(const {}, () => _day);
          await _settle();
          _serve();
          return app;
        }) as AppState;
        await tester.pumpWidget(_app(light, ExploreScreen(app: app)));
        await _frames(tester, 12);
        await tester.runAsync(() async {
          final BuildContext context = tester.element(
            find.byType(ExploreScreen),
          );
          for (final Uint8List t in _thumbs.values) {
            await precacheImage(MemoryImage(t), context);
          }
        });
        await _frames(tester, 6);
        await _shoot(tester, 'explore-${phone.name}-$look');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
