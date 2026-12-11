/// The voice: words read aloud by ElevenLabs, for lessons, films and cards.
///
/// The app never holds the ElevenLabs key. It asks Astute's server for the
/// clip of a text (`/voice`, which calls ElevenLabs text-to-speech and keeps
/// the result), and plays what comes back. Until the server's switch is on,
/// [VoiceClient.clipFor] answers nothing and a short test clip plays in its
/// place (assets/audio/voice_test.m4a), so every place that speaks can be
/// tried in a build already.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Asks the server for the clip of a text.
abstract final class VoiceClient {
  /// The voice used for lessons (an ElevenLabs voice id).
  static const String lessonVoice = 'astute-narrator';

  /// Whether the server reads aloud yet. Off: the test clip plays.
  static bool live = false;

  /// The clip of [text], or null when there is none (yet).
  static Future<Uri?> clipFor(String text, {String voice = lessonVoice}) async {
    if (!live) return null;
    // The real call: POST /voice {text, voice} -> {url}. Wired with the
    // server; until then nothing is asked.
    return null;
  }
}

/// The one player the whole app speaks through: one thing at a time, and
/// what it is, so any screen can show it.
class VoicePlayer extends ChangeNotifier {
  VoicePlayer._();

  /// The app's player.
  static final VoicePlayer instance = VoicePlayer._();

  /// The clip played while the voice is not live.
  static const String testClip = 'assets/audio/voice_test.m4a';

  AudioPlayer? _player;
  final List<StreamSubscription<Object?>> _subs = [];

  /// What is playing, by the caller's own id.
  String? current;

  /// What is playing, in words, for the mini player.
  String? title;

  bool playing = false;
  bool loading = false;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  double speed = 1;

  /// Whether [id] is the one loaded.
  bool isOn(String id) => current == id;

  double get progress {
    final int d = duration.inMilliseconds;
    return d == 0 ? 0 : (position.inMilliseconds / d).clamp(0.0, 1.0);
  }

  AudioPlayer _ensure() {
    final AudioPlayer? had = _player;
    if (had != null) return had;
    final AudioPlayer p = AudioPlayer();
    _subs
      ..add(
        p.playerStateStream.listen((s) {
          playing = s.playing && s.processingState != ProcessingState.completed;
          loading =
              s.processingState == ProcessingState.loading ||
              s.processingState == ProcessingState.buffering;
          if (s.processingState == ProcessingState.completed) {
            position = duration;
          }
          notifyListeners();
        }),
      )
      ..add(
        p.positionStream.listen((d) {
          position = d;
          notifyListeners();
        }),
      )
      ..add(
        p.durationStream.listen((d) {
          duration = d ?? Duration.zero;
          notifyListeners();
        }),
      );
    return _player = p;
  }

  /// Reads [text] aloud as [id], or goes on with it if it is the one
  /// loaded.
  Future<void> play(String id, String text, {String? title}) async {
    if (current == id) return resume();
    current = id;
    this.title = title;
    position = Duration.zero;
    duration = Duration.zero;
    loading = true;
    notifyListeners();
    try {
      final AudioPlayer p = _ensure();
      final Uri? clip = await VoiceClient.clipFor(text);
      if (clip != null) {
        await p.setUrl(clip.toString());
      } else {
        await p.setAsset(testClip);
      }
      await p.setSpeed(speed);
      unawaited(p.play());
    } catch (e) {
      // No player on this platform (a test), or the clip could not load:
      // the screen stays as it is, quietly.
      debugPrint('voice: $e');
      loading = false;
      playing = false;
      notifyListeners();
    }
  }

  Future<void> resume() async {
    final AudioPlayer? p = _player;
    if (p == null) return;
    if (p.processingState == ProcessingState.completed) {
      await p.seek(Duration.zero);
    }
    unawaited(p.play());
  }

  Future<void> pause() async => _player?.pause();

  Future<void> toggle(String id, String text, {String? title}) async {
    if (current == id && playing) return pause();
    return play(id, text, title: title);
  }

  Future<void> seekTo(double share) async {
    final AudioPlayer? p = _player;
    if (p == null || duration == Duration.zero) return;
    await p.seek(duration * share.clamp(0.0, 1.0));
  }

  Future<void> skip(Duration by) async {
    final AudioPlayer? p = _player;
    if (p == null) return;
    Duration to = position + by;
    if (to < Duration.zero) to = Duration.zero;
    if (to > duration) to = duration;
    await p.seek(to);
  }

  Future<void> setSpeed(double value) async {
    speed = value;
    notifyListeners();
    await _player?.setSpeed(value);
  }

  /// Stops and forgets what was loaded.
  Future<void> stop() async {
    current = null;
    title = null;
    playing = false;
    position = Duration.zero;
    notifyListeners();
    await _player?.stop();
  }
}
