/// The news and the courses read aloud, asked of the server (voiceClip,
/// functions/src/voice.ts): the address of a clip, made once by ElevenLabs
/// for every reader and kept in Storage.
///
/// Only ids go: a lesson's, or the stories' of the news. The server reads
/// its own copy of the words, so what is heard is what is read, and no
/// phone can have anything else read aloud. Each reader may ask for so many
/// clips a day by their plan (the server's knobs `voice.freePerDay`,
/// `voice.trialPerDay`, `voice.plusPerDay`, tunable from the remote
/// document); past them the reply says so, with the plan and when the day
/// turns, and the app raises the limit sheet (lib/courses/voice_limit_sheet.dart).
///
/// A long text (a lesson, the week's briefing) comes a part of about a
/// minute at a time: the player asks for part 0, plays it, and asks for the
/// next while it plays (lib/courses/voice.dart). The parts of one thing count
/// as one of the day's clips. A server from before the parts answers with
/// the whole clip, which plays as one part.
library;

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

import '../cloud.dart';
import 'served.dart' show kFunctionsRegion;
import 'trace.dart';

/// What is asked to be read aloud: a lesson, or stories of the news.
@immutable
class VoiceAsk {
  /// Lesson [id] of a course (lib/courses/courses.dart).
  const VoiceAsk.lesson(String id)
    : lesson = id,
      stories = const [],
      brief = false;

  /// [stories] of the news, by id, one after another; or, with [brief], the
  /// week's briefing of them (headlines and lines, desk by desk).
  const VoiceAsk.news(this.stories, {this.brief = false}) : lesson = null;

  /// The most stories one ask may name (MOST_STORIES in
  /// functions/src/voice.ts).
  static const int mostStories = 16;

  final String? lesson;
  final List<String> stories;
  final bool brief;

  /// What the server is sent: with [part], that part of it.
  Map<String, Object> toJson({int? part}) => {
    ...lesson != null
        ? {'kind': 'lesson', 'lesson': lesson!}
        : {'kind': 'news', 'stories': stories, if (brief) 'brief': true},
    'part': ?part,
  };

  /// One key per ask, to keep its clip for the sitting.
  String get key => lesson != null
      ? 'lesson:$lesson'
      : '${brief ? 'week' : 'news'}:${stories.join(',')}';

  @override
  bool operator ==(Object other) => other is VoiceAsk && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// What came back.
sealed class VoiceReply {
  const VoiceReply();
}

/// The clip, to be played from where it is: one [part] of [parts], with the
/// characters of every part ([partChars]), so the length of the whole can be
/// told before every part is made. A clip of the whole is part 0 of 1.
class VoiceClip extends VoiceReply {
  const VoiceClip({
    required this.url,
    this.seconds = 0,
    this.part = 0,
    this.parts = 1,
    this.partChars = const [],
  });
  final Uri url;
  final int seconds;
  final int part;
  final int parts;
  final List<int> partChars;
}

/// The reader's clips of the day are all heard: [plus] when their plan is
/// Astute+ or a trial (nothing to offer them), and when the day turns.
class VoiceLimit extends VoiceReply {
  const VoiceLimit({required this.plus, required this.resets, this.perDay = 0});
  final bool plus;
  final DateTime resets;
  final int perDay;
}

/// Why there is nothing to play.
class VoiceNone extends VoiceReply {
  const VoiceNone(this.why, {this.detail, this.retry = false});
  final VoiceWhyNot why;

  /// Nothing came, and asking once more at once may bring it.
  final bool retry;

  /// What the server said, for the logs, never for the reader.
  final String? detail;
}

enum VoiceWhyNot {
  /// The server has no ElevenLabs key.
  notConfigured,

  /// The server does not hold what was asked (a story gone from the week).
  nothing,

  /// Not right now: the month's characters spent, no credit, busy.
  unavailable,

  /// The connection's new audio of the day is spent: tomorrow.
  tomorrow,

  /// Nothing came: no network, a server that did not answer.
  later,
}

/// How a part of a clip is asked for. Replaceable, so tests never reach the
/// server.
typedef VoiceCall = Future<VoiceReply> Function(VoiceAsk ask, int part);

abstract final class VoiceClipClient {
  /// How the app asks: the callable function. Tests replace it.
  static VoiceCall call = _callable;

  /// Whether the server can be asked at all: Firebase up. Tests say yes.
  static bool Function() reachable = () => Cloud.ready;

  /// The parts already given this sitting, by ask and part: heard again,
  /// they are not asked again.
  static final Map<String, VoiceClip> _given = {};

  /// What the server says when it failed on its side (voiceClip in
  /// functions/src/index.ts).
  static const String _serverBusy = 'Try again in a moment.';

  /// How long one ask may take: a part is read in seconds, and the server
  /// waits up to half a minute for another reader making the same part.
  static const Duration timeout = Duration(seconds: 50);

  @visibleForTesting
  static void resetForTest() {
    call = _callable;
    reachable = () => Cloud.ready;
    _given.clear();
  }

  /// [part] of [ask]'s clip, or why there is none.
  static Future<VoiceReply> clipFor(VoiceAsk ask, {int part = 0}) async {
    final String key = '${ask.key}#$part';
    final VoiceClip? had = _given[key];
    if (had != null) return had;
    final VoiceReply r = await call(ask, part);
    if (r is VoiceClip) _given[key] = r;
    return r;
  }

  static Future<VoiceReply> _callable(VoiceAsk ask, int part) async {
    final VoiceReply r = await _ask(ask, part, again: true);
    // A connection that dropped for a moment is tried once more, at once:
    // a train going through a tunnel is not "not available".
    if (r is VoiceNone && r.why == VoiceWhyNot.later && r.retry) {
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      return _ask(ask, part, again: false);
    }
    return r;
  }

  static Future<VoiceReply> _ask(
    VoiceAsk ask,
    int part, {
    required bool again,
  }) async {
    try {
      final result =
          await FirebaseFunctions.instanceFor(region: kFunctionsRegion)
              .httpsCallable(
                'voiceClip',
                options: HttpsCallableOptions(timeout: timeout),
              )
              .call<Object?>(ask.toJson(part: part));
      final VoiceReply r = read(result.data);
      // The server reads the plan from the presence the phone last wrote:
      // told "free" while the phone is on Astute+, the phone says so now
      // and asks once more.
      if (r is VoiceLimit &&
          !r.plus &&
          again &&
          Trace.instance.plus &&
          await Trace.instance.sayPresence()) {
        return await _ask(ask, part, again: false);
      }
      return r;
    } on FirebaseFunctionsException catch (e) {
      // The server's own "try again" is not available; anything else is the
      // way there: no network, or no answer in time. Out of time is not
      // tried again: the server may still be reading.
      final bool server = e.message == _serverBusy;
      return VoiceNone(
        server ? VoiceWhyNot.unavailable : VoiceWhyNot.later,
        detail: '${e.code}: ${e.message ?? ''}',
        retry: !server && (e.code == 'unavailable' || e.code == 'internal'),
      );
    } catch (error) {
      return VoiceNone(VoiceWhyNot.later, detail: '$error', retry: true);
    }
  }

  /// What the server answered, read.
  static VoiceReply read(Object? data) {
    if (data is! Map) return const VoiceNone(VoiceWhyNot.unavailable);
    final Object? url = data['url'];
    final Uri? uri = url is String ? Uri.tryParse(url) : null;
    if (uri != null && uri.scheme == 'https') {
      final Object? seconds = data['seconds'];
      final Object? part = data['part'];
      final Object? parts = data['parts'];
      final Object? chars = data['partChars'];
      final List<int> partChars = chars is List
          ? [for (final Object? c in chars) c is num ? c.toInt() : 0]
          : const [];
      final int count = parts is int && parts > 0 ? parts : 1;
      return VoiceClip(
        url: uri,
        seconds: seconds is num ? seconds.round() : 0,
        part: part is int && part >= 0 && part < count ? part : 0,
        parts: count,
        partChars: partChars.length == count ? partChars : const [],
      );
    }
    final Object? why = data['why'];
    switch (data['none']) {
      case 'limit':
        final Object? resets = data['resets'];
        final Object? perDay = data['perDay'];
        return VoiceLimit(
          plus: data['plan'] == 'plus' || data['plan'] == 'trial',
          resets:
              (resets is String ? DateTime.tryParse(resets) : null) ??
              _nextUtcDay(DateTime.now()),
          perDay: perDay is int ? perDay : 0,
        );
      case 'not-configured':
        return const VoiceNone(VoiceWhyNot.notConfigured);
      case 'nothing':
        return const VoiceNone(VoiceWhyNot.nothing);
      case 'unavailable':
        return VoiceNone(
          data['until'] == 'tomorrow'
              ? VoiceWhyNot.tomorrow
              : VoiceWhyNot.unavailable,
          detail: why is String ? why : null,
        );
    }
    return const VoiceNone(VoiceWhyNot.unavailable);
  }

  static DateTime _nextUtcDay(DateTime now) {
    final DateTime u = now.toUtc();
    return DateTime.utc(u.year, u.month, u.day + 1);
  }
}
