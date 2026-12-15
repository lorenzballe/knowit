/// The voice: words read aloud by ElevenLabs, for lessons, films and cards.
///
/// The app never holds the ElevenLabs key, nor sends words to be read. It
/// asks Astute's server for the clip of a lesson or of stories of the news by
/// their ids (voiceClip, functions/src/voice.ts, through
/// lib/sync/voice_clip_client.dart), and plays what comes back. A reader past
/// their clips of the day, or a clip not available right now, is told so by
/// the sheet of lib/courses/voice_limit_sheet.dart ([VoicePlayer.notice]);
/// the short test clip (assets/audio/voice_test.m4a) plays only in a debug
/// build with no server behind it.
///
/// A lesson heard is a lesson of a course: the player knows the course, so
/// the phone's lock screen and Control Center can name it, the next lesson
/// follows on its own, and where the reader stopped in each lesson is kept
/// ([VoiceMemory]) so a lesson picks up there and "Continue listening" can
/// offer it again. It plays on with the screen locked
/// (lib/courses/voice_background.dart).
library;

import 'dart:async';
import 'dart:convert';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pill.dart';
import '../models/scenes/news.dart' show NewsScene;
import '../sync/voice_clip_client.dart';
import 'cover.dart';
import 'listen_controls.dart';
import 'courses.dart';
import 'voice_background.dart';

/// Asks the server for the clip of what is to be heard.
abstract final class VoiceClient {
  /// [ask]'s clip, or why there is none (voiceClip on the server).
  static Future<VoiceReply> clipFor(VoiceAsk ask) =>
      VoiceClipClient.clipFor(ask);

  /// Whether the server can be asked: Firebase up.
  static bool get reachable => VoiceClipClient.reachable();
}

/// What the reader is told when something cannot be heard: their clips of
/// the day are heard ([VoiceLimit]), or it is not available right now.
@immutable
class VoiceNotice {
  const VoiceNotice.limit(VoiceLimit this.limit) : unavailable = false;
  const VoiceNotice.unavailable() : limit = null, unavailable = true;
  final VoiceLimit? limit;
  final bool unavailable;
}

/// The lesson after [lesson] in [course], or null at the course's end.
Lesson? nextLessonOf(Course course, Lesson lesson) {
  final List<Lesson> all = course.lessons;
  final int i = all.indexWhere((l) => l.id == lesson.id);
  return i < 0 || i + 1 >= all.length ? null : all[i + 1];
}

/// The lessons still to come after [lesson] in [course].
List<Lesson> upNextOf(Course course, Lesson lesson) {
  final List<Lesson> all = course.lessons;
  final int i = all.indexWhere((l) => l.id == lesson.id);
  return i < 0 ? all : all.sublist(i + 1);
}

/// Where to start a lesson the reader stopped at [saved] in, of [length]:
/// a couple of seconds back, so the sentence is picked up; from the top
/// when it was all but finished, or barely begun.
Duration resumePoint(Duration saved, Duration length) {
  if (saved < const Duration(seconds: 3)) return Duration.zero;
  if (length > Duration.zero && saved >= length - const Duration(seconds: 5)) {
    return Duration.zero;
  }
  final Duration back = saved - const Duration(seconds: 2);
  return back < Duration.zero ? Duration.zero : back;
}

/// The course and lesson a lesson id belongs to.
(Course, Lesson)? findLesson(String lessonId) {
  for (final Course c in kCourses) {
    for (final Lesson l in c.lessons) {
      if (l.id == lessonId) return (c, l);
    }
  }
  return null;
}

/// What the reader last heard, to offer it again: the lesson, where in it,
/// and how long it is.
@immutable
class ListenedLesson {
  const ListenedLesson({
    required this.course,
    required this.lesson,
    required this.position,
    required this.length,
  });
  final Course course;
  final Lesson lesson;
  final Duration position;
  final Duration length;

  double get share {
    final int d = length.inMilliseconds;
    return d == 0 ? 0 : (position.inMilliseconds / d).clamp(0.0, 1.0);
  }
}

/// Where the reader stopped in each lesson, kept on the phone.
class VoiceMemory extends ChangeNotifier {
  VoiceMemory._();

  static final VoiceMemory instance = VoiceMemory._();

  static const String _positionsKey = 'knowit.voice.positions';
  static const String _lengthsKey = 'knowit.voice.lengths';
  static const String _lastKey = 'knowit.voice.last';

  final Map<String, int> _positions = {};
  final Map<String, int> _lengths = {};
  String? _last;
  bool _loaded = false;
  Future<void>? _loading;

  bool get loaded => _loaded;

  Future<void> load() => _loading ??= _read();

  Future<void> _read() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      _positions
        ..clear()
        ..addAll(_map(prefs.getString(_positionsKey)));
      _lengths
        ..clear()
        ..addAll(_map(prefs.getString(_lengthsKey)));
      _last = prefs.getString(_lastKey);
    } catch (_) {
      // No storage (a test without mocks): start empty.
    }
    _loaded = true;
    notifyListeners();
  }

  static Map<String, int> _map(String? raw) {
    if (raw == null) return {};
    try {
      final Object? m = jsonDecode(raw);
      if (m is! Map) return {};
      return {
        for (final e in m.entries)
          if (e.value is num) '${e.key}': (e.value as num).toInt(),
      };
    } catch (_) {
      return {};
    }
  }

  /// Forgets everything. For the tests.
  @visibleForTesting
  void reset() {
    _positions.clear();
    _lengths.clear();
    _last = null;
    _loaded = false;
    _loading = null;
  }

  /// Where the reader stopped in [lessonId].
  Duration positionOf(String lessonId) =>
      Duration(milliseconds: _positions[lessonId] ?? 0);

  /// How long [lessonId] was when last heard.
  Duration lengthOf(String lessonId) =>
      Duration(milliseconds: _lengths[lessonId] ?? 0);

  /// Keeps [position] in [lessonId], and that it was the last heard.
  Future<void> remember(
    String lessonId,
    Duration position,
    Duration length,
  ) async {
    _positions[lessonId] = position.inMilliseconds;
    if (length > Duration.zero) _lengths[lessonId] = length.inMilliseconds;
    _last = lessonId;
    notifyListeners();
    await _write();
  }

  /// A lesson heard to the end: nothing to pick up in it.
  Future<void> finished(String lessonId) async {
    _positions.remove(lessonId);
    if (_last == lessonId) _last = null;
    notifyListeners();
    await _write();
  }

  /// The lesson to offer under "Continue listening", if any.
  ListenedLesson? get last {
    final String? id = _last;
    if (id == null) return null;
    final (Course, Lesson)? found = findLesson(id);
    if (found == null) return null;
    return ListenedLesson(
      course: found.$1,
      lesson: found.$2,
      position: positionOf(id),
      length: lengthOf(id) > Duration.zero
          ? lengthOf(id)
          : Duration(minutes: found.$2.minutes),
    );
  }

  Future<void> _write() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_positionsKey, jsonEncode(_positions));
      await prefs.setString(_lengthsKey, jsonEncode(_lengths));
      final String? last = _last;
      if (last == null) {
        await prefs.remove(_lastKey);
      } else {
        await prefs.setString(_lastKey, last);
      }
    } catch (_) {}
  }
}

/// One thing to hear, in the queue: a lesson of a course, or any text read
/// aloud (a card, a page).
@immutable
class VoiceItem {
  const VoiceItem({
    required this.id,
    required this.title,
    this.text = '',
    this.course,
    this.lesson,
    this.minutes,
    this.story,
    this.ask,
  });

  /// [lesson] of [course].
  VoiceItem.of(Course this.course, Lesson this.lesson)
    : id = lesson.id,
      title = lesson.title,
      text = lesson.script,
      minutes = lesson.minutes,
      story = null,
      ask = VoiceAsk.lesson(lesson.id);

  final String id;
  final String title;
  final String text;
  final Course? course;
  final Lesson? lesson;

  /// The news story it reads, when it is one: kept with the item so the
  /// queue and "previous" bring back its art and its desk.
  final Pill? story;

  /// How long it runs, roughly, when known.
  final int? minutes;

  /// What the server is asked to read for it: null for a text the server
  /// does not hold, which then cannot be heard.
  final VoiceAsk? ask;

  /// Its cover: the course's, or the app's.
  CoverSpec get cover {
    final Course? c = course;
    return c == null ? CoverSpec.astute : CoverSpec.of(c);
  }

  @override
  bool operator ==(Object other) => other is VoiceItem && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// The one player the whole app speaks through: one thing at a time, and
/// what it is, so any screen can show it.
class VoicePlayer extends ChangeNotifier implements ListenControls {
  VoicePlayer._();

  /// The app's player.
  static final VoicePlayer instance = VoicePlayer._();

  /// The clip played in a debug build with no server behind it.
  static const String testClip = 'assets/audio/voice_test.m4a';

  /// Raised when something asked for cannot be heard: the reader's clips of
  /// the day are heard, or it is not available right now. The host
  /// (VoicePlayerHost) shows it as a sheet and sets it back to null.
  final ValueNotifier<VoiceNotice?> notice = ValueNotifier<VoiceNotice?>(null);

  /// The speeds offered, slowest first.
  static const List<double> speeds = ListenControls.speeds;

  /// Whether a real audio player is made. Off in the tests, which have no
  /// platform behind them: loading then only says what is on.
  @visibleForTesting
  static bool audio = true;

  /// How far the skip buttons go, here and on the lock screen.
  static const Duration skipBy = Duration(seconds: 15);

  AudioPlayer? _player;
  final List<StreamSubscription<Object?>> _subs = [];

  /// What is playing, by the caller's own id.
  String? current;

  /// What is playing, in words, for the mini player.
  String? title;

  /// The news story playing, when it is one: the mini player draws its
  /// desk's art and names its desk.
  Pill? story;
  Pill? _nextStory;

  /// The course and lesson playing, when it is a lesson.
  Course? course;
  Lesson? lesson;

  /// What was heard before this, oldest first, for "previous".
  final List<VoiceItem> history = [];

  /// The queue set by hand ("play all", "play next"); while [_queueSet] is
  /// false the queue is the rest of the course, when autoplay is on.
  final List<VoiceItem> _queue = [];
  bool _queueSet = false;
  String _text = '';
  VoiceAsk? _ask;

  /// What plays after this, in order.
  List<VoiceItem> get upcoming {
    if (_queueSet) return List.unmodifiable(_queue);
    final Course? c = course;
    final Lesson? l = lesson;
    if (!autoContinue || c == null || l == null) return const [];
    return [for (final Lesson n in upNextOf(c, l)) VoiceItem.of(c, n)];
  }

  /// Whether the queue was set by hand rather than following the course.
  bool get queueSet => _queueSet;

  /// What is playing, as a queue item.
  VoiceItem? get currentItem {
    final String? id = current;
    if (id == null) return null;
    final Course? c = course;
    final Lesson? l = lesson;
    if (c != null && l != null) return VoiceItem.of(c, l);
    return VoiceItem(
      id: id,
      title: displayTitle ?? '',
      text: _text,
      story: story,
      ask: _ask,
    );
  }

  bool get hasNext => upcoming.isNotEmpty;
  bool get hasPrevious => history.isNotEmpty;

  /// Fixes the queue as it stands, so it can be changed by hand.
  void _fix() {
    if (_queueSet) return;
    _queue
      ..clear()
      ..addAll(upcoming);
    _queueSet = true;
  }

  void _clearQueue() {
    _queue.clear();
    _queueSet = false;
  }

  /// Plays [items] in order, the first now: a course or a row, all of it.
  Future<void> playAll(List<VoiceItem> items) async {
    if (items.isEmpty) return;
    final VoiceItem? was = currentItem;
    _queue
      ..clear()
      ..addAll(items.skip(1));
    _queueSet = true;
    if (was != null && was.id != items.first.id) history.add(was);
    _changed();
    await _playItem(items.first);
  }

  /// Puts [item] first in the queue.
  void playNext(VoiceItem item) {
    _fix();
    _queue
      ..removeWhere((i) => i.id == item.id)
      ..insert(0, item);
    _changed();
  }

  /// Puts [item] at the end of the queue.
  void addToQueue(VoiceItem item) {
    _fix();
    _queue
      ..removeWhere((i) => i.id == item.id)
      ..add(item);
    _changed();
  }

  /// Takes the [index]th item out of the queue.
  void removeFromQueue(int index) {
    _fix();
    if (index < 0 || index >= _queue.length) return;
    _queue.removeAt(index);
    _changed();
  }

  /// Moves the item at [from] so it ends up at [to].
  void moveInQueue(int from, int to) {
    _fix();
    if (from < 0 || from >= _queue.length) return;
    final VoiceItem it = _queue.removeAt(from);
    _queue.insert(to.clamp(0, _queue.length), it);
    _changed();
  }

  /// Plays the [index]th item of the queue now, dropping those before it.
  Future<void> playFromQueue(int index) async {
    _fix();
    if (index < 0 || index >= _queue.length) return;
    final VoiceItem it = _queue[index];
    _queue.removeRange(0, index + 1);
    final VoiceItem? was = currentItem;
    if (was != null) history.add(was);
    await _playItem(it);
  }

  Future<void> _playItem(VoiceItem it) {
    final Course? c = it.course;
    final Lesson? l = it.lesson;
    if (c != null && l != null) return _playLesson(c, l);
    _nextStory = it.story;
    return _playText(it.id, it.text, it.title, it.ask);
  }

  bool playing = false;
  bool loading = false;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  @override
  double speed = 1;

  @override
  String get endLabel => 'End of this lesson';

  /// Whether the next lesson of the course follows on its own.
  bool autoContinue = true;

  void setAutoContinue(bool on) {
    autoContinue = on;
    _changed();
  }

  /// When the sleep timer stops the voice, if it is set to a time.
  DateTime? sleepAt;

  /// How long the sleep timer was set for, when it is set to a time.
  @override
  Duration? sleepFor;

  /// Whether the sleep timer stops the voice at the end of this lesson.
  @override
  bool sleepAtEnd = false;
  Timer? _sleep;
  DateTime _savedAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _ending = false;

  /// Whether [id] is the one loaded.
  bool isOn(String id) => current == id;

  double get progress {
    final int d = duration.inMilliseconds;
    return d == 0 ? 0 : (position.inMilliseconds / d).clamp(0.0, 1.0);
  }

  /// The lesson after this one, if there is one.
  Lesson? get next {
    final List<VoiceItem> u = upcoming;
    return u.isEmpty ? null : u.first.lesson;
  }

  /// What is playing, named for the mini player and the lock screen: its
  /// own title, else the story's headline, the lesson's, the course's.
  /// Null when there is nothing worth naming: then no mini player shows.
  String? get displayTitle {
    if (current == null) return null;
    for (final String? t in [
      title,
      _headline(story),
      lesson?.title,
      course?.title,
    ]) {
      final String? v = t?.trim();
      if (v != null && v.isNotEmpty) return v;
    }
    return null;
  }

  /// Whether the mini player has something to show: loaded, and named.
  bool get miniShown => displayTitle != null;

  static String? _headline(Pill? p) {
    if (p == null) return null;
    final Object? s = p.scene;
    if (s is NewsScene && s.headline.trim().isNotEmpty) return s.headline;
    return p.question;
  }

  /// The cover of what is playing.
  CoverSpec get cover {
    final Course? c = course;
    return c == null ? CoverSpec.astute : CoverSpec.of(c);
  }

  /// The words on the lock screen and the mini player under the title.
  String get subtitle {
    final Course? c = course;
    return c == null ? 'Astute' : 'Astute · ${c.title}';
  }

  /// What the sleep timer has left, or null when it is off or set to the
  /// lesson's end.
  @override
  Duration? get sleepLeft {
    final DateTime? at = sleepAt;
    if (at == null) return null;
    final Duration d = at.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  AudioPlayer _ensure() {
    final AudioPlayer? had = _player;
    if (had != null) return had;
    final AudioPlayer p = AudioPlayer();
    _subs
      ..add(
        p.playerStateStream.listen((s) {
          final bool was = playing;
          playing = s.playing && s.processingState != ProcessingState.completed;
          loading =
              s.processingState == ProcessingState.loading ||
              s.processingState == ProcessingState.buffering;
          if (s.processingState == ProcessingState.completed) {
            position = duration;
            unawaited(_ended());
          } else if (was && !playing) {
            unawaited(_save(force: true));
          }
          _changed();
        }),
      )
      ..add(
        p.positionStream.listen((d) {
          position = d;
          unawaited(_save());
          _changed();
        }),
      )
      ..add(
        p.durationStream.listen((d) {
          duration = d ?? Duration.zero;
          _changed();
        }),
      );
    return _player = p;
  }

  void _changed() {
    notifyListeners();
    VoiceBackground.update(this);
  }

  /// Plays [lesson] of [course], from where the reader stopped in it.
  /// Anything played this way starts afresh: the queue follows the course.
  Future<void> playLesson(Course course, Lesson lesson) async {
    if (current == lesson.id) return resume();
    final VoiceItem? was = currentItem;
    if (was != null) history.add(was);
    _clearQueue();
    return _playLesson(course, lesson);
  }

  Future<void> _playLesson(Course course, Lesson lesson) async {
    if (current == lesson.id) return resume();
    await _save(force: true);
    this.course = course;
    this.lesson = lesson;
    await VoiceMemory.instance.load();
    return _load(
      lesson.id,
      lesson.script,
      lesson.title,
      VoiceAsk.lesson(lesson.id),
      from: VoiceMemory.instance.positionOf(lesson.id),
    );
  }

  /// Plays or pauses [lesson] of [course].
  Future<void> toggleLesson(Course course, Lesson lesson) async {
    if (current == lesson.id && playing) return pause();
    return playLesson(course, lesson);
  }

  /// Reads [text] aloud as [id], or goes on with it if it is the one
  /// loaded: what the server is [ask]ed to read, by ids.
  Future<void> play(
    String id,
    String text, {
    String? title,
    Pill? story,
    VoiceAsk? ask,
  }) async {
    if (current == id) return resume();
    final (Course, Lesson)? found = findLesson(id);
    if (found != null) return playLesson(found.$1, found.$2);
    final VoiceItem? was = currentItem;
    if (was != null) history.add(was);
    _clearQueue();
    _nextStory = story;
    return _playText(id, text, title, ask);
  }

  Future<void> _playText(
    String id,
    String text,
    String? title,
    VoiceAsk? ask,
  ) async {
    if (current == id) return resume();
    await _save(force: true);
    course = null;
    lesson = null;
    _text = text;
    return _load(id, text, title, ask);
  }

  /// The clip of [ask]: the server's; in a debug build with no server, the
  /// test clip (null); or the notice to raise, when there is none.
  Future<(Uri?, VoiceNotice?)> _clipOf(VoiceAsk? ask) async {
    if (!VoiceClient.reachable) {
      return kDebugMode
          ? (null, null)
          : (null, const VoiceNotice.unavailable());
    }
    if (ask == null) return (null, const VoiceNotice.unavailable());
    final VoiceReply r = await VoiceClient.clipFor(ask);
    return switch (r) {
      VoiceClip(:final url) => (url, null),
      VoiceLimit() => (null, VoiceNotice.limit(r)),
      VoiceNone(:final why, :final detail) => () {
        debugPrint('voice: none ($why) ${detail ?? ''}');
        return (null, const VoiceNotice.unavailable());
      }(),
    };
  }

  /// Nothing can be heard for [id]: the player lets go of it, and the
  /// reader is told why.
  void _cannot(String id, VoiceNotice why) {
    if (current != id) return;
    current = null;
    title = null;
    story = null;
    course = null;
    lesson = null;
    _ask = null;
    playing = false;
    loading = false;
    position = Duration.zero;
    duration = Duration.zero;
    _clearQueue();
    _changed();
    VoiceBackground.stopped();
    notice.value = why;
  }

  Future<void> _load(
    String id,
    String text,
    String? title,
    VoiceAsk? ask, {
    Duration from = Duration.zero,
  }) async {
    current = id;
    _ask = ask;
    this.title = title;
    story = _nextStory;
    _nextStory = null;
    position = Duration.zero;
    duration = Duration.zero;
    loading = true;
    _ending = false;
    _changed();
    // The clip is asked for first: a reader past their day's, or a clip
    // not available, is told so and nothing plays.
    final (Uri? clip, VoiceNotice? none) = await _clipOf(ask);
    if (current != id) return;
    if (none != null) return _cannot(id, none);
    if (!audio) {
      loading = false;
      _changed();
      return;
    }
    try {
      await VoiceBackground.ensure(this);
      final AudioSession session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
      final AudioPlayer p = _ensure();
      final Duration? length = clip != null
          ? await p.setUrl(clip.toString())
          : await p.setAsset(testClip);
      final Duration start = resumePoint(from, length ?? Duration.zero);
      if (start > Duration.zero) await p.seek(start);
      await p.setSpeed(speed);
      await session.setActive(true);
      unawaited(p.play());
    } catch (e) {
      // No player on this platform (a test), or the clip could not load:
      // the screen stays as it is, quietly.
      debugPrint('voice: $e');
      loading = false;
      playing = false;
      _changed();
      // A clip of the server's that would not play: said, not left silent.
      if (clip != null) _cannot(id, const VoiceNotice.unavailable());
    }
  }

  /// A lesson heard to its end: forgotten as a place to pick up, and the
  /// next one follows, unless the sleep timer said to stop here.
  Future<void> _ended() async {
    if (_ending) return;
    _ending = true;
    final Lesson? l = lesson;
    if (l != null) await VoiceMemory.instance.finished(l.id);
    if (sleepAtEnd) {
      cancelSleep();
      return;
    }
    if (autoContinue && hasNext) await skipToNext();
  }

  Future<void> _save({bool force = false}) async {
    final Lesson? l = lesson;
    if (_ending || l == null || current != l.id) return;
    if (position == Duration.zero) return;
    final DateTime now = DateTime.now();
    if (!force && now.difference(_savedAt) < const Duration(seconds: 5)) {
      return;
    }
    _savedAt = now;
    await VoiceMemory.instance.remember(l.id, position, duration);
  }

  Future<void> resume() async {
    final AudioPlayer? p = _player;
    if (p == null) return;
    if (p.processingState == ProcessingState.completed) {
      _ending = false;
      await p.seek(Duration.zero);
    }
    unawaited(p.play());
  }

  Future<void> pause() async {
    await _player?.pause();
    await _save(force: true);
  }

  Future<void> toggle(String id, String text, {String? title}) async {
    if (current == id && playing) return pause();
    return play(id, text, title: title);
  }

  Future<void> seekTo(double share) async {
    final AudioPlayer? p = _player;
    if (p == null || duration == Duration.zero) return;
    await p.seek(duration * share.clamp(0.0, 1.0));
  }

  Future<void> seek(Duration to) async => _player?.seek(to);

  Future<void> skip(Duration by) async {
    final AudioPlayer? p = _player;
    if (p == null) return;
    Duration to = position + by;
    if (to < Duration.zero) to = Duration.zero;
    if (to > duration) to = duration;
    await p.seek(to);
  }

  /// On to the next in the queue, if there is one.
  Future<void> skipToNext() async {
    if (!hasNext) return;
    _fix();
    final VoiceItem it = _queue.removeAt(0);
    final VoiceItem? was = currentItem;
    if (was != null) history.add(was);
    await _playItem(it);
  }

  /// Back to the start of this one; at its start (the first three
  /// seconds), back to the one before.
  Future<void> skipToPrevious() async {
    if (position > const Duration(seconds: 3) || history.isEmpty) {
      position = Duration.zero;
      _changed();
      await _player?.seek(Duration.zero);
      return;
    }
    _fix();
    final VoiceItem back = history.removeLast();
    final VoiceItem? was = currentItem;
    if (was != null) _queue.insert(0, was);
    await _playItem(back);
  }

  @override
  Future<void> setSpeed(double value) async {
    speed = value;
    _changed();
    await _player?.setSpeed(value);
  }

  /// The next speed along, round to the slowest after the fastest.
  double get nextSpeed {
    final int i = speeds.indexOf(speed);
    return speeds[(i + 1) % speeds.length];
  }

  /// Stops the voice after [after]; or, with [atEnd], when this lesson ends.
  @override
  void setSleep({Duration? after, bool atEnd = false}) {
    _sleep?.cancel();
    sleepAtEnd = atEnd;
    sleepAt = after == null ? null : DateTime.now().add(after);
    sleepFor = after;
    if (after != null) {
      _sleep = Timer(after, () {
        sleepAt = null;
        sleepFor = null;
        unawaited(pause());
        _changed();
      });
    }
    _changed();
  }

  @override
  void cancelSleep() {
    _sleep?.cancel();
    _sleep = null;
    sleepAt = null;
    sleepFor = null;
    sleepAtEnd = false;
    _changed();
  }

  /// Stops and forgets what was loaded.
  Future<void> stop() async {
    await _save(force: true);
    current = null;
    title = null;
    story = null;
    course = null;
    lesson = null;
    playing = false;
    position = Duration.zero;
    history.clear();
    _clearQueue();
    cancelSleep();
    await _player?.stop();
    VoiceBackground.stopped();
  }

  /// Shows [lesson] of [course] as loaded, at [at] of [length], without a
  /// player: for the tests and the screenshots.
  @visibleForTesting
  void debugShow(
    Course course,
    Lesson lesson, {
    Duration at = Duration.zero,
    Duration length = const Duration(minutes: 6),
    bool playing = true,
  }) {
    this.course = course;
    this.lesson = lesson;
    current = lesson.id;
    title = lesson.title;
    position = at;
    duration = length;
    this.playing = playing;
    loading = false;
    notifyListeners();
  }

  /// Shows [pill] as playing, without loading anything. For the tests.
  @visibleForTesting
  void debugShowStory(
    Pill pill,
    String title, {
    Duration at = Duration.zero,
    Duration length = const Duration(minutes: 3),
    bool playing = true,
  }) {
    course = null;
    lesson = null;
    current = pill.id;
    this.title = title;
    story = pill;
    position = at;
    duration = length;
    this.playing = playing;
    loading = false;
    notifyListeners();
  }

  /// As at a launch. For the tests.
  @visibleForTesting
  void debugReset() {
    current = null;
    _ask = null;
    notice.value = null;
    title = null;
    story = null;
    course = null;
    lesson = null;
    playing = false;
    loading = false;
    position = Duration.zero;
    duration = Duration.zero;
    speed = 1;
    autoContinue = true;
    history.clear();
    _clearQueue();
    _sleep?.cancel();
    sleepAt = null;
    sleepAtEnd = false;
    notifyListeners();
  }
}
