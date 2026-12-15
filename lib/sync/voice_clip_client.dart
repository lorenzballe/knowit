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

  /// What the server is sent.
  Map<String, Object> toJson() => lesson != null
      ? {'kind': 'lesson', 'lesson': lesson!}
      : {'kind': 'news', 'stories': stories, if (brief) 'brief': true};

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

/// The clip, to be played from where it is.
class VoiceClip extends VoiceReply {
  const VoiceClip({required this.url, this.seconds = 0});
  final Uri url;
  final int seconds;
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
  const VoiceNone(this.why, {this.detail});
  final VoiceWhyNot why;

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

/// How a clip is asked for. Replaceable, so tests never reach the server.
typedef VoiceCall = Future<VoiceReply> Function(VoiceAsk ask);

abstract final class VoiceClipClient {
  /// How the app asks: the callable function. Tests replace it.
  static VoiceCall call = _callable;

  /// Whether the server can be asked at all: Firebase up. Tests say yes.
  static bool Function() reachable = () => Cloud.ready;

  /// The clips already given this sitting, by ask: heard again, they cost
  /// the reader none of the day's.
  static final Map<String, VoiceClip> _given = {};

  @visibleForTesting
  static void resetForTest() {
    call = _callable;
    reachable = () => Cloud.ready;
    _given.clear();
  }

  /// [ask]'s clip, or why there is none.
  static Future<VoiceReply> clipFor(VoiceAsk ask) async {
    final VoiceClip? had = _given[ask.key];
    if (had != null) return had;
    final VoiceReply r = await call(ask);
    if (r is VoiceClip) _given[ask.key] = r;
    return r;
  }

  static Future<VoiceReply> _callable(VoiceAsk ask) => _ask(ask, again: true);

  static Future<VoiceReply> _ask(VoiceAsk ask, {required bool again}) async {
    try {
      final result =
          await FirebaseFunctions.instanceFor(region: kFunctionsRegion)
              .httpsCallable(
                'voiceClip',
                options: HttpsCallableOptions(
                  timeout: const Duration(seconds: 110),
                ),
              )
              .call<Object?>(ask.toJson());
      final VoiceReply r = read(result.data);
      // The server reads the plan from the presence the phone last wrote:
      // told "free" while the phone is on Astute+, the phone says so now
      // and asks once more.
      if (r is VoiceLimit &&
          !r.plus &&
          again &&
          Trace.instance.plus &&
          await Trace.instance.sayPresence()) {
        return await _ask(ask, again: false);
      }
      return r;
    } on FirebaseFunctionsException catch (e) {
      return VoiceNone(
        VoiceWhyNot.later,
        detail: '${e.code}: ${e.message ?? ''}',
      );
    } catch (error) {
      return VoiceNone(VoiceWhyNot.later, detail: '$error');
    }
  }

  /// What the server answered, read.
  static VoiceReply read(Object? data) {
    if (data is! Map) return const VoiceNone(VoiceWhyNot.later);
    final Object? url = data['url'];
    final Uri? uri = url is String ? Uri.tryParse(url) : null;
    if (uri != null && uri.scheme == 'https') {
      final Object? seconds = data['seconds'];
      return VoiceClip(url: uri, seconds: seconds is int ? seconds : 0);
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
    return const VoiceNone(VoiceWhyNot.later);
  }

  static DateTime _nextUtcDay(DateTime now) {
    final DateTime u = now.toUtc();
    return DateTime.utc(u.year, u.month, u.day + 1);
  }
}
