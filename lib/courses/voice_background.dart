/// The voice behind the lock screen: the phone's own media controls for a
/// lesson heard (the lock screen and Control Center on the iPhone, the
/// media notification on Android), with the lesson's title, "Astute · " and
/// the course, a square artwork in the subject's colour with the Astute A,
/// play and pause, fifteen seconds back and on, the next lesson, and a bar
/// to seek along.
///
/// audio_service holds the session; [VoicePlayer] keeps playing through
/// just_audio as before and tells this side what it is doing. Started on the
/// first lesson played, not at launch, so a reader who never listens never
/// starts a media service. Nothing here runs in the tests or on the web.
library;

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../theme.dart';
import 'voice.dart';

/// The bridge between [VoicePlayer] and the phone's media controls.
abstract final class VoiceBackground {
  static _VoiceHandler? _handler;
  static Future<void>? _starting;

  /// Whether the phone's controls are wired. Off in the tests.
  static bool enabled =
      !kIsWeb && !Platform.environment.containsKey('FLUTTER_TEST');

  /// Starts the media session, once.
  static Future<void> ensure(VoicePlayer player) {
    if (!enabled) return Future<void>.value();
    return _starting ??= _start(player);
  }

  static Future<void> _start(VoicePlayer player) async {
    try {
      _handler = await AudioService.init<_VoiceHandler>(
        builder: () => _VoiceHandler(player),
        config: const AudioServiceConfig(
          androidNotificationChannelId: 'com.astuto.app.voice',
          androidNotificationChannelName: 'Lessons read aloud',
          androidNotificationChannelDescription:
              'What is playing, with its controls.',
          androidNotificationOngoing: true,
          androidStopForegroundOnPause: true,
          fastForwardInterval: VoicePlayer.skipBy,
          rewindInterval: VoicePlayer.skipBy,
          notificationColor: Color(0xFF141416),
        ),
      );
      update(player);
    } catch (e) {
      // No media service (a platform without one): the voice plays on in
      // the app all the same.
      debugPrint('voice background: $e');
    }
  }

  static String? _shownId;
  static String? _pushedState;
  static DateTime? _pushedAt;
  static Duration _pushedPosition = Duration.zero;
  static Uri? _shownArt;

  /// Says what [player] is doing to the phone.
  static void update(VoicePlayer player) {
    final _VoiceHandler? h = _handler;
    if (h == null) return;
    final String? id = player.current;
    if (id == null) return;
    final Duration? length = player.duration > Duration.zero
        ? player.duration
        : null;
    if (_shownId != id || h.mediaItem.value?.duration != length) {
      _shownId = id;
      h.mediaItem.add(_item(player, _shownArt));
      final String key = player.course?.subject.key ?? 'astute';
      final Color color = player.course?.color ?? const Color(0xFF6E6AF7);
      unawaited(
        VoiceArtworkFile.of(key, color).then((uri) {
          if (uri == null || player.current != id) return;
          _shownArt = uri;
          h.mediaItem.add(_item(player, uri));
        }),
      );
    }
    // Said again only when something the phone cannot work out for itself
    // has changed: it moves the bar on its own from the last position.
    final String state =
        '$id ${player.playing} ${player.loading} ${player.speed} '
        '${player.next != null}';
    final DateTime now = DateTime.now();
    final Duration expected = _pushedAt == null || !player.playing
        ? _pushedPosition
        : _pushedPosition + (now.difference(_pushedAt!) * player.speed);
    final int drift = (player.position - expected).inMilliseconds.abs();
    if (state == _pushedState && drift < 1500) return;
    _pushedState = state;
    _pushedAt = now;
    _pushedPosition = player.position;
    h.playbackState.add(
      PlaybackState(
        controls: [
          MediaControl.rewind,
          if (player.playing) MediaControl.pause else MediaControl.play,
          MediaControl.fastForward,
          if (player.next != null) MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
          MediaAction.rewind,
          MediaAction.fastForward,
        },
        androidCompactActionIndices: const [0, 1, 2],
        processingState: player.loading
            ? AudioProcessingState.loading
            : AudioProcessingState.ready,
        playing: player.playing,
        updatePosition: player.position,
        speed: player.speed,
      ),
    );
  }

  static MediaItem _item(VoicePlayer player, Uri? art) => MediaItem(
    id: player.current ?? '',
    title: player.title ?? 'Astute',
    artist: player.subtitle,
    album: player.course?.title,
    duration: player.duration > Duration.zero ? player.duration : null,
    artUri: art,
  );

  /// Nothing loaded any more: the controls go.
  static void stopped() {
    final _VoiceHandler? h = _handler;
    _shownId = null;
    _pushedState = null;
    if (h == null) return;
    h.playbackState.add(
      PlaybackState(processingState: AudioProcessingState.idle),
    );
  }
}

class _VoiceHandler extends BaseAudioHandler with SeekHandler {
  _VoiceHandler(this.player);
  final VoicePlayer player;

  @override
  Future<void> play() => player.resume();

  @override
  Future<void> pause() => player.pause();

  @override
  Future<void> stop() => player.stop();

  @override
  Future<void> seek(Duration position) => player.seek(position);

  @override
  Future<void> fastForward() => player.skip(VoicePlayer.skipBy);

  @override
  Future<void> rewind() => player.skip(-VoicePlayer.skipBy);

  @override
  Future<void> skipToNext() => player.skipToNext();

  @override
  Future<void> setSpeed(double speed) => player.setSpeed(speed);
}

/// The lock screen's artwork: a square in the subject's colour with the
/// white Astute A, drawn once per subject and kept as a PNG.
abstract final class VoiceArtworkFile {
  static final Map<String, Future<Uri?>> _made = {};

  static Future<Uri?> of(String key, Color color) =>
      _made[key] ??= _make(key, color);

  static Future<Uri?> _make(String key, Color color) async {
    try {
      final Directory dir = await getTemporaryDirectory();
      final File file = File('${dir.path}/voice_art_$key.png');
      final ByteData? png = await renderArtwork(color, 600);
      if (png == null) return null;
      await file.writeAsBytes(png.buffer.asUint8List(), flush: true);
      return file.uri;
    } catch (e) {
      debugPrint('voice artwork: $e');
      return null;
    }
  }

  /// The artwork, [size] pixels a side, as PNG bytes.
  static Future<ByteData?> renderArtwork(Color color, int size) async {
    final ui.PictureRecorder rec = ui.PictureRecorder();
    final Canvas canvas = Canvas(rec);
    paintArtwork(canvas, Size.square(size.toDouble()), color);
    final ui.Image img = await rec.endRecording().toImage(size, size);
    return img.toByteData(format: ui.ImageByteFormat.png);
  }
}

/// Paints the artwork: the subject's colour, deepening toward a corner, a
/// soft light at the top, and the A in white, centred on its optical middle.
void paintArtwork(Canvas canvas, Size size, Color color) {
  final Rect r = Offset.zero & size;
  final HSLColor hsl = HSLColor.fromColor(color);
  final Color deep = hsl
      .withLightness((hsl.lightness * 0.52).clamp(0.0, 1.0))
      .withSaturation((hsl.saturation * 0.95).clamp(0.0, 1.0))
      .toColor();
  canvas.drawRect(
    r,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color.lerp(color, Colors.white, 0.06)!, deep],
      ).createShader(r),
  );
  canvas.drawRect(
    r,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.55, -0.7),
        radius: 0.9,
        colors: [
          Colors.white.withValues(alpha: 0.22),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(r),
  );
  final TextPainter a = TextPainter(
    text: TextSpan(
      text: 'A',
      style:
          AppText.display(
            size: size.height * 0.56,
            weight: FontWeight.w600,
            height: 1,
            color: Colors.white,
          ).copyWith(
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: size.height * 0.05,
                offset: Offset(0, size.height * 0.015),
              ),
            ],
          ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  a.paint(
    canvas,
    Offset((size.width - a.width) / 2, (size.height - a.height) / 2),
  );
}
