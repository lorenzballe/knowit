// Photographs Today played by hand from the server (lib/remote/
// today_plan.dart), for the owner: for each way a card can be shown under a
// cover — on the whole screen, as a story, as a film — the cover on the
// deck and what a tap opens, at night and on paper, on a 402 by 874 phone
// and a 375 by 667 one. No server and no network: the film's player shows
// its first frame.
//
//   FLUTTER_ROOT=… SHOTS=/some/folder flutter test tool/today_remote_shots.dart
//
// A camera, not a check: it lives outside test/ so CI never runs it.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart' show dateKey;
import 'package:astuto/data/story_day.dart';
import 'package:astuto/data/video_cards.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/today_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/today_cover.dart';

import '../test/explore/bets_host.dart' show loadBetsFonts;

final DateTime _day = () {
  var d = DateTime(2026, 12, 2, 9);
  while (storyDayOn(d)) {
    d = d.add(const Duration(days: 1));
  }
  return d;
}();

/// A player that shows the film's first frame and plays nothing.
class _Player extends VideoPlayerPlatform {
  final Map<int, StreamController<VideoEvent>> _events = {};
  int _next = 1;

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    final int id = _next++;
    final StreamController<VideoEvent> events = StreamController();
    _events[id] = events;
    scheduleMicrotask(
      () => events.add(
        VideoEvent(
          eventType: VideoEventType.initialized,
          duration: const Duration(milliseconds: 52700),
          size: const Size(1080, 2340),
        ),
      ),
    );
    return id;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _events[playerId]!.stream;
  @override
  Future<void> dispose(int playerId) async => _events[playerId]?.close();
  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> play(int playerId) async {}
  @override
  Future<void> pause(int playerId) async {}
  @override
  Future<void> setVolume(int playerId, double volume) async {}
  @override
  Future<void> seekTo(int playerId, Duration to) async {}
  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}
  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;
  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.shrink();
  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}
  @override
  Future<void> setPreventsDisplaySleepDuringVideoPlayback(
    int playerId,
    bool preventsDisplaySleepDuringVideoPlayback,
  ) async {}
}

/// A card in words that tells, with a question short enough to read at a
/// glance, from [topic].
Pill _telling(String topic) => PillBank.cards.firstWhere(
  (p) =>
      p.topic == topic &&
      p.web == null &&
      p.scene == null &&
      !p.asksSomething &&
      p.place == null &&
      p.question.length < 80,
);

Pill _asking(String topic) => PillBank.cards.firstWhere(
  (p) =>
      p.topic == topic &&
      p.web == null &&
      p.scene == null &&
      p.asksSomething &&
      p.place == null &&
      p.question.length < 80,
);

void _serve(Map<String, Object?> slot) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'today-shots-${jsonEncode(slot).hashCode}',
      'app': <String, Object?>{},
      'strings': <String, Object?>{},
      'explore': null,
      'looks': null,
      'today': {
        'days': [
          {
            'date': dateKey(_day),
            'cards': [
              slot,
              {'dealt': true},
              {'dealt': true},
              {'dealt': true},
              {'dealt': true},
            ],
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

Future<void> _frames(WidgetTester tester, int n) async {
  for (int i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _shoot(WidgetTester tester, String name) async {
  final String? dir = Platform.environment['SHOTS'];
  if (dir == null) return;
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

void main() {
  setUpAll(() async {
    await loadBetsFonts();
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => Directory.systemTemp.path,
        );
  });
  setUp(() {
    Remote.reset();
    PillBank.reset();
    VideoPlayerPlatform.instance = _Player();
  });

  final Map<String, Map<String, Object?> Function()> modes = {
    'full': () => {'id': _asking('Space').id, 'present': 'full'},
    'story': () => {'id': _telling('History').id, 'present': 'story'},
    'video': () => {'id': 'video-eratosthenes', 'present': 'video'},
    'custom': () => {
      'id': _telling('Science').id,
      'present': 'full',
      'cover': {
        'kicker': {'en': 'Up close', 'it': 'Da vicino'},
        'button': {'en': 'Open it', 'it': 'Aprila'},
      },
    },
  };

  for (final MapEntry<String, Map<String, Object?> Function()> mode
      in modes.entries) {
    for (final _Phone phone in _phones) {
      for (final Brightness light in Brightness.values) {
        final String look = light == Brightness.dark ? 'dark' : 'light';
        testWidgets('${mode.key} ${phone.name} $look', (tester) async {
          tester.view.physicalSize = phone.size * 3;
          tester.view.devicePixelRatio = 3;
          final FakeViewPadding pad = FakeViewPadding(
            top: phone.top * 3,
            bottom: phone.bottom * 3,
          );
          tester.view.padding = pad;
          tester.view.viewPadding = pad;
          addTearDown(tester.view.reset);
          _serve(mode.value());
          SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
          final AppState app = AppState(clock: () => _day);
          await tester.runAsync(app.init);
          await tester.pumpWidget(
            RepaintBoundary(
              key: const ValueKey('shot'),
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                theme: buildAstutoTheme(light),
                home: Scaffold(
                  body: SafeArea(child: TodayScreen(app: app)),
                ),
              ),
            ),
          );
          final VideoCard film = kVideoCards.first;
          await tester.runAsync(() async {
            final BuildContext context = tester.element(
              find.byType(TodayScreen),
            );
            await precacheImage(AssetImage(film.posterFor('en')), context);
          });
          await _frames(tester, 12);
          expect(find.byType(TodayCover), findsOneWidget);
          await _shoot(tester, '${mode.key}-cover-${phone.name}-$look');
          await tester.tap(find.byType(TodayCover));
          await _frames(tester, 12);
          await _shoot(tester, '${mode.key}-open-${phone.name}-$look');
          if (mode.key == 'story') {
            await tester.tapAt(
              Offset(phone.size.width * 0.85, phone.size.height * 0.4),
            );
            await _frames(tester, 10);
            await _shoot(tester, '${mode.key}-beat-${phone.name}-$look');
          }
          if (mode.key == 'full' || mode.key == 'custom') {
            final Finder face = find.byKey(const ValueKey('full-card-face'));
            if (mode.key == 'custom') {
              await tester.tap(face);
              await _frames(tester, 8);
              await _shoot(tester, '${mode.key}-back-${phone.name}-$look');
            }
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
