/// Messages from the server (`messages`): a banner, a card or a sheet,
/// placed on Today's finished day, Explore, Profile or the library, for the
/// readers an audience lets in, between two dates, as often as the server
/// allows, opening what the server names — a card, a book, a course, a
/// subject, the plans, a page of our site.
///
/// ```json
/// {"messages": [
///   {"id": "winter-books", "place": "explore", "style": "card",
///    "subject": "history",
///    "kicker": {"en": "This week", "it": "Questa settimana"},
///    "title": {"en": "Three books for the long nights", "it": "…"},
///    "body": {"en": "…", "it": "…"},
///    "button": {"en": "Open the library", "it": "Apri la libreria"},
///    "action": {"open": "library"},
///    "audience": {"from": "2026-12-20", "until": "2027-01-06", "minDays": 3},
///    "subjects": ["history", "art"],
///    "times": 3, "everyDays": 2, "priority": 10}]}
/// ```
///
/// Read here into [RemoteMessage]s, one at a time: a message this build
/// cannot show whole — a place, a style or an action it does not know, no
/// title, an action naming something it has not got — is passed over, and
/// the rest stand. What a reader has seen and put away is kept on the
/// phone ([MessageLog]), so a message capped at three days is three days.
/// The views are in lib/widgets/remote_message.dart.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'remote.dart';
import 'remote_screens.dart';

/// Where a message can stand.
const List<String> kMessagePlaces = ['today', 'explore', 'profile', 'library'];

/// How it can be drawn: a slim row, a card with room for a line and a
/// button, or a sheet that rises once over the place.
const List<String> kMessageStyles = ['banner', 'card', 'sheet'];

/// What a message's button can open.
const List<String> kMessageActions = [
  'card',
  'book',
  'course',
  'courses',
  'subject',
  'library',
  'journey',
  'paywall',
  'url',
];

/// The one host a message may send a reader to: our own site.
const String kMessageHost = 'astutetheapp.com';

/// What a message opens.
@immutable
class MessageAction {
  const MessageAction(this.open, {this.id, this.url});

  /// One of [kMessageActions].
  final String open;

  /// The card's, book's, course's or subject's id, where it names one.
  final String? id;

  /// The page, for `url`: on [kMessageHost], https.
  final String? url;

  /// Reads an action, or null for one this build cannot do.
  static MessageAction? parse(Object? raw) {
    if (raw is! Map) return null;
    final Object? open = raw['open'];
    if (open is! String || !kMessageActions.contains(open)) return null;
    final Object? id = raw['id'];
    switch (open) {
      case 'card' || 'book' || 'course' || 'subject':
        if (id is! String || id.isEmpty) return null;
        return MessageAction(open, id: id);
      case 'url':
        final Object? url = raw['url'];
        if (url is! String) return null;
        final Uri? uri = Uri.tryParse(url);
        if (uri == null ||
            uri.scheme != 'https' ||
            (uri.host != kMessageHost && uri.host != 'www.$kMessageHost')) {
          return null;
        }
        return MessageAction(open, url: url);
      default:
        return MessageAction(open, id: id is String ? id : null);
    }
  }
}

/// One message, in the reader's language.
@immutable
class RemoteMessage {
  const RemoteMessage({
    required this.id,
    required this.place,
    required this.style,
    required this.title,
    this.kicker,
    this.body,
    this.button,
    this.subject,
    this.action,
    this.priority = 0,
    this.times,
    this.everyDays = 1,
    this.dismissible = true,
  });

  final String id;
  final String place;
  final String style;
  final String title;
  final String? kicker;
  final String? body;
  final String? button;

  /// The subject whose colour and mark it wears; none, the app's ink.
  final String? subject;
  final MessageAction? action;

  /// The higher first, when two are due in one place.
  final int priority;

  /// On how many days at most it is shown; null, every day it is due.
  final int? times;

  /// The days from one showing to the next: 1, every day.
  final int everyDays;

  /// Whether the reader can put it away for good.
  final bool dismissible;
}

/// The subjects a reader keeps, for a message's `subjects`.
typedef SubjectsOf = Set<String> Function();

/// What a reader has seen of each message: on how many days, the last of
/// them, and whether they put it away. Kept on the phone.
class MessageLog {
  MessageLog._();

  static const String _kKey = 'knowit.messages';
  static SharedPreferences? _prefs;
  static Map<String, Object?> _log = {};

  /// Reads what this phone keeps.
  static void restore(SharedPreferences prefs) {
    _prefs = prefs;
    try {
      final Object? raw = jsonDecode(prefs.getString(_kKey) ?? '{}');
      _log = raw is Map<String, Object?> ? raw : {};
    } catch (_) {
      _log = {};
    }
  }

  static Map<Object?, Object?> _of(String id) {
    final Object? e = _log[id];
    return e is Map ? e : const {};
  }

  static void _write(String id, Map<String, Object?> entry) {
    _log = {..._log, id: entry};
    // A log that only grows is cut to the hundred newest.
    if (_log.length > 100) {
      _log = Map.fromEntries(_log.entries.skip(_log.length - 100));
    }
    _prefs?.setString(_kKey, jsonEncode(_log));
  }

  /// The days it has been shown on.
  static int days(String id) => (_of(id)['days'] as num?)?.toInt() ?? 0;

  /// The last day it was shown, as a date key.
  static String? last(String id) => _of(id)['last'] as String?;

  /// Whether the reader put it away.
  static bool gone(String id) => _of(id)['gone'] == true;

  /// It is on screen on [day]: one more day, once a day.
  static void shown(String id, String day) {
    if (last(id) == day) return;
    _write(id, {'days': days(id) + 1, 'last': day, 'gone': gone(id)});
  }

  /// Put away for good.
  static void dismiss(String id) =>
      _write(id, {'days': days(id), 'last': last(id), 'gone': true});

  /// Forgets everything. Tests, and nothing else.
  @visibleForTesting
  static void resetForTest() {
    _log = {};
    _prefs = null;
  }
}

/// The messages of the document, as this reader is to be shown them.
abstract final class RemoteMessages {
  static String _key(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static int _daysBetween(String a, String b) {
    final DateTime? x = DateTime.tryParse(a), y = DateTime.tryParse(b);
    if (x == null || y == null) return 1 << 20;
    return DateTime.utc(y.year, y.month, y.day)
        .difference(DateTime.utc(x.year, x.month, x.day))
        .inDays;
  }

  /// Reads one message for [language], or null for one this build cannot
  /// show whole.
  static RemoteMessage? parse(Object? raw, String language) {
    if (raw is! Map) return null;
    final Object? id = raw['id'], place = raw['place'];
    final Object? style = raw['style'] ?? 'card';
    if (id is! String || !RegExp(r'^[a-z0-9][a-z0-9-]{0,59}$').hasMatch(id)) {
      return null;
    }
    if (place is! String || !kMessagePlaces.contains(place)) return null;
    if (style is! String || !kMessageStyles.contains(style)) return null;
    final String? title = remoteText(raw['title'], language, max: 90);
    if (title == null) return null;
    MessageAction? action;
    if (raw.containsKey('action')) {
      action = MessageAction.parse(raw['action']);
      // A message that cannot do what it says is not shown at all.
      if (action == null) return null;
    }
    final Object? subject = raw['subject'];
    final Object? priority = raw['priority'];
    final Object? times = raw['times'];
    final Object? every = raw['everyDays'];
    return RemoteMessage(
      id: id,
      place: place,
      style: style,
      title: title,
      kicker: remoteText(raw['kicker'], language, max: 28),
      body: remoteText(raw['body'], language, max: 240),
      button: remoteText(raw['button'], language, max: 24),
      subject: subject is String ? subject : null,
      action: action,
      priority: priority is int ? priority : 0,
      times: times is int && times > 0 ? times : null,
      everyDays: every is int && every >= 1 ? every : 1,
      dismissible: raw['dismissible'] != false,
    );
  }

  /// The message due in [place] for the reader [at], who keeps
  /// [subjects], or null: the highest priority (the first in the list on a
  /// tie) whose audience and subjects let them in, not put away, under its
  /// cap, and not shown too lately. [known] says whether a subject, a card,
  /// a book or a course the message names is one this phone has.
  static RemoteMessage? due(
    String place,
    RemoteContext at, {
    Set<String> subjects = const {},
    bool Function(MessageAction action)? known,
    bool Function(String subject)? subjectKnown,
  }) {
    final Object? part = Remote.config['messages'];
    if (part is! Map) return null;
    final Object? list = part['messages'];
    if (list is! List) return null;
    final String today = _key(at.now);
    RemoteMessage? best;
    for (final Object? raw in list) {
      final RemoteMessage? m = parse(raw, at.language);
      if (m == null || m.place != place) continue;
      if (raw is! Map) continue;
      if (!Audience.allows(raw['audience'], at, salt: 'message:${m.id}')) {
        continue;
      }
      final Object? wants = raw['subjects'];
      if (wants is List && !wants.any(subjects.contains)) continue;
      if (m.subject != null && !(subjectKnown?.call(m.subject!) ?? true)) {
        continue;
      }
      if (m.action != null && !(known?.call(m.action!) ?? true)) continue;
      if (MessageLog.gone(m.id)) continue;
      final String? last = MessageLog.last(m.id);
      if (last != today) {
        if (m.times != null && MessageLog.days(m.id) >= m.times!) continue;
        if (last != null && _daysBetween(last, today) < m.everyDays) continue;
      }
      if (best == null || m.priority > best.priority) best = m;
    }
    return best;
  }

  /// Notes that [message] was on screen today.
  static void shown(RemoteMessage message, DateTime now) =>
      MessageLog.shown(message.id, _key(now));
}
