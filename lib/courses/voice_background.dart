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
import 'package:flutter_svg/flutter_svg.dart';
import 'package:path_provider/path_provider.dart';

import '../l10n/l10n.dart';
import 'cover.dart';
import 'cover_print.dart';
import 'courses.dart';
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
      final AppLocalizations l = phoneWords();
      _handler = await AudioService.init<_VoiceHandler>(
        builder: () => _VoiceHandler(player),
        config: AudioServiceConfig(
          androidNotificationChannelId: 'com.astuto.app.voice',
          // What Android's settings call these controls.
          androidNotificationChannelName: l.notifyVoiceName,
          androidNotificationChannelDescription: l.notifyVoiceLine,
          androidNotificationOngoing: true,
          androidStopForegroundOnPause: true,
          fastForwardInterval: VoicePlayer.skipBy,
          rewindInterval: VoicePlayer.skipBy,
          notificationColor: const Color(0xFF141416),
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
      final Course? course = player.course;
      final CoverSpec spec = course == null
          ? CoverSpec.astute
          : CoverSpec.of(course);
      unawaited(
        VoiceArtworkFile.of(spec).then((uri) {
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
        '${player.next != null}${player.hasNext}${player.hasPrevious}';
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
          if (player.hasPrevious) MediaControl.skipToPrevious,
          MediaControl.rewind,
          if (player.playing) MediaControl.pause else MediaControl.play,
          MediaControl.fastForward,
          if (player.hasNext) MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
          MediaAction.rewind,
          MediaAction.fastForward,
        },
        androidCompactActionIndices: player.hasPrevious
            ? const [1, 2, 3]
            : const [0, 1, 2],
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
    title: player.displayTitle ?? 'Astute',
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
  Future<void> skipToPrevious() => player.skipToPrevious();

  @override
  Future<void> setSpeed(double speed) => player.setSpeed(speed);
}

/// The lock screen's artwork: the course's cover (lib/courses/cover.dart),
/// drawn once per course and kept as a PNG. A printed one is the foot of its
/// picture, a flat one its colour and its own drawing, as everywhere else.
abstract final class VoiceArtworkFile {
  static final Map<String, Future<Uri?>> _made = {};

  static Future<Uri?> of(CoverSpec spec) {
    // A cover changed on the site has another picture, so another file.
    final String? front = courseById(spec.seed)?.front;
    final String key = front == null
        ? spec.seed
        : front.split('/').last.replaceAll('.webp', '');
    return _made[key] ??= _make(key, spec);
  }

  static Future<Uri?> _make(String key, CoverSpec spec) async {
    try {
      final Directory dir = await getTemporaryDirectory();
      final File file = File('${dir.path}/voice_art_$key.png');
      final ByteData? png = await renderArtwork(spec, 600);
      if (png == null) return null;
      await file.writeAsBytes(png.buffer.asUint8List(), flush: true);
      return file.uri;
    } catch (e) {
      debugPrint('voice artwork: $e');
      return null;
    }
  }

  /// The picture [ref], [wide] pixels across; null where it cannot be had.
  static Future<ui.Image?> _picture(String ref, int wide) {
    final Completer<ui.Image?> done = Completer<ui.Image?>();
    final ImageStream stream = ResizeImage(
      coursePicture(ref),
      width: wide,
    ).resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    void end(ui.Image? picture) {
      stream.removeListener(listener);
      if (!done.isCompleted) done.complete(picture);
    }

    listener = ImageStreamListener((info, _) {
      final ui.Image picture = info.image.clone();
      info.dispose();
      end(picture);
    }, onError: (_, _) => end(null));
    stream.addListener(listener);
    return done.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () => null,
    );
  }

  /// The artwork, [size] pixels a side, as PNG bytes.
  static Future<ByteData?> renderArtwork(CoverSpec spec, int size) async {
    final ui.PictureRecorder rec = ui.PictureRecorder();
    final Canvas canvas = Canvas(rec);
    final Course? course = courseById(spec.seed);
    if (course?.front case final String front) {
      final ui.Image? print = await _picture(front, size);
      if (print != null) {
        final double wide = print.width.toDouble();
        canvas.drawImageRect(
          print,
          Rect.fromLTWH(0, print.height - wide, wide, wide),
          Offset.zero & Size.square(size.toDouble()),
          Paint()..filterQuality = FilterQuality.medium,
        );
        final ui.Image square = await rec.endRecording().toImage(size, size);
        print.dispose();
        return square.toByteData(format: ui.ImageByteFormat.png);
      }
    }
    final String? art = course?.cover;
    if (course != null && course.flat && (art?.startsWith('<svg') ?? false)) {
      final PictureInfo drawing = await vg.loadPicture(
        SvgStringLoader(art!),
        null,
      );
      final double k = size * kSquareObject / drawing.size.longestSide;
      canvas
        ..drawRect(
          Offset.zero & Size.square(size.toDouble()),
          Paint()..color = course.color,
        )
        ..translate(
          (size - drawing.size.width * k) / 2,
          (size - drawing.size.height * k) / 2,
        )
        ..scale(k)
        ..drawPicture(drawing.picture);
      final ui.Image flat = await rec.endRecording().toImage(size, size);
      drawing.picture.dispose();
      return flat.toByteData(format: ui.ImageByteFormat.png);
    }
    paintCover(canvas, Size.square(size.toDouble()), spec);
    final ui.Image img = await rec.endRecording().toImage(size, size);
    return img.toByteData(format: ui.ImageByteFormat.png);
  }
}
