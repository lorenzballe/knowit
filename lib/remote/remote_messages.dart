/// Messages from the server (`messages`): a banner, a card or a sheet,
/// placed on Today's finished day, Explore, Profile or the library, or a
/// window or a whole page of ours as the app opens, for the readers an
/// audience lets in, between two dates, as often as the server allows,
/// opening what the server names — a card, a book, a course, a path, the
/// plans, a page of ours, a page of our site.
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
///
/// Its words can name what only the phone knows of the reader, in braces:
/// "Yours until {until}" ([kMessageValues]). One whose value there is not is
/// not shown.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'remote.dart';
import 'remote_screens.dart';

/// Where a message can stand: in a screen, or over the app as it opens and
/// is at rest (`open`), never in the middle of the five.
const List<String> kMessagePlaces = [
  'today',
  'explore',
  'profile',
  'library',
  'open',
];

/// How it can be drawn: a slim row, a card with room for a line and a
/// button; or, once over the place, a sheet, a window with a picture
/// (lib/widgets/astute_window.dart), or a page of ours (remote_pages.dart).
const List<String> kMessageStyles = ['banner', 'card', 'sheet', 'window', 'page'];

/// The ones that rise over the app, and are put away by hand.
const List<String> kMessageRises = ['sheet', 'window', 'page'];

/// What a message's words can name, in braces: the last day of what the
/// reader has for free and how many days are left of it, their streak, the
/// cards they have read, the days they have finished, and what Astute+ costs
/// them a month and a year.
const List<String> kMessageValues = [
  'until',
  'left',
  'streak',
  'read',
  'days',
  'month',
  'year',
];

/// What a message's button can open.
const List<String> kMessageActions = [
  'card',
  'cards',
  'book',
  'course',
  'courses',
  'lesson',
  'subject',
  'path',
  'paths',
  'step',
  'person',
  'skills',
  'saved',
  'liked',
  'archive',
  'notes',
  'library',
  'journey',
  'invite',
  'paywall',
  'page',
  'tab',
  'url',
];

/// The one host a message may send a reader to: our own site.
const String kMessageHost = 'astutetheapp.com';

/// What a message opens.
@immutable
class MessageAction {
  const MessageAction(this.open, {this.id, this.url, this.at = 0, this.title});

  /// One of [kMessageActions].
  final String open;

  /// The card's, book's, course's, lesson's, subject's, path's, founder's or
  /// page's id, or the tab's name, where it names one. The cards of a deck,
  /// one after another with a comma between; a path's chapter after a slash,
  /// `economics/prices`, and so a step of it, `economics/<the step's id>`.
  final String? id;

  /// Which card of a deck it opens on, from 0, and what stands at its head.
  final int at;
  final String? title;

  /// The page, for `url`: on [kMessageHost], https.
  final String? url;

  /// Reads an action, or null for one this build cannot do.
  static MessageAction? parse(Object? raw) {
    if (raw is! Map) return null;
    final Object? open = raw['open'];
    if (open is! String || !kMessageActions.contains(open)) return null;
    final Object? id = raw['id'];
    switch (open) {
      case 'card' ||
          'book' ||
          'course' ||
          'lesson' ||
          'subject' ||
          'path' ||
          'step' ||
          'person' ||
          'page' ||
          'tab':
        if (id is! String || id.isEmpty) return null;
        return MessageAction(open, id: id);
      case 'cards':
        if (id is! String || id.isEmpty) return null;
        final Object? at = raw['at'], title = raw['title'];
        return MessageAction(
          open,
          id: id,
          at: at is num && at.isFinite && at > 0 ? at.round() : 0,
          title: title is String && title.isNotEmpty && title.length <= 40
              ? title
              : null,
        );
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
    this.later,
    this.points = const [],
    this.picture,
    this.page,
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

  /// A window's quiet way out, in its own words; null, the app's.
  final String? later;

  /// What a window has to say, three lines at most.
  final List<({String title, String? line})> points;

  /// A window's picture, on our own site; null, the subject's colour or the
  /// app's own fan of subjects.
  final Uri? picture;

  /// The page of ours a `page` opens.
  final String? page;

  /// Whether it rises over the app rather than stand in a screen.
  bool get rises => kMessageRises.contains(style);
}

/// The subjects a reader keeps, for a message's `subjects`.
typedef SubjectsOf = Set<String> Function();

/// What one of [kMessageValues] is for this reader, or null where there is
/// none.
typedef MessageValue = String? Function(String name);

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

  static final RegExp _named = RegExp(r'\{([a-z]+)\}');

  /// Reads one message for [language], or null for one this build cannot
  /// show whole. [value] fills in what its words name.
  static RemoteMessage? parse(
    Object? raw,
    String language, {
    MessageValue? value,
  }) {
    if (raw is! Map) return null;
    final Object? id = raw['id'], place = raw['place'];
    final Object? style = raw['style'] ?? 'card';
    if (id is! String || !RegExp(r'^[a-z0-9][a-z0-9-]{0,59}$').hasMatch(id)) {
      return null;
    }
    if (place is! String || !kMessagePlaces.contains(place)) return null;
    if (style is! String || !kMessageStyles.contains(style)) return null;
    // It stands in a screen, or it rises over the app: a banner has nowhere
    // to be as the app opens.
    if (place == 'open' && !kMessageRises.contains(style)) return null;
    bool whole = true;
    String? say(Object? words, int max) => remoteText(
      words,
      language,
      max: max,
    )?.replaceAllMapped(_named, (m) {
      final String? said = value?.call(m[1]!);
      if (said == null) whole = false;
      // "January 1" and "44,99 €" stay on one line.
      return said?.replaceAll(' ', '\u00A0') ?? '';
    });
    final String? title = say(raw['title'], 90);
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
    final Object? page = raw['page'], points = raw['points'];
    if (style == 'page' && (page is! String || page.isEmpty)) return null;
    final Object? picture = raw['picture'];
    final Uri? seen = picture is String ? Uri.tryParse(picture) : null;
    final RemoteMessage message = RemoteMessage(
      id: id,
      place: place,
      style: style,
      title: title,
      kicker: say(raw['kicker'], 28),
      body: say(raw['body'], 240),
      button: say(raw['button'], 24),
      later: say(raw['later'], 24),
      points: [
        if (points is List)
          for (final Object? p in points.take(3))
            if (p is Map)
              if (say(p['title'], 60) case final String t)
                (title: t, line: say(p['line'], 120)),
      ],
      picture:
          seen != null &&
              seen.scheme == 'https' &&
              (seen.host == kMessageHost || seen.host == 'www.$kMessageHost')
          ? seen
          : null,
      page: page is String ? page : null,
      subject: subject is String ? subject : null,
      action: action,
      priority: priority is int ? priority : 0,
      times: times is int && times > 0 ? times : null,
      everyDays: every is int && every >= 1 ? every : 1,
      dismissible: raw['dismissible'] != false,
    );
    return whole ? message : null;
  }

  /// The message due in [place] for the reader [at], who keeps
  /// [subjects], or null: the highest priority (the first in the list on a
  /// tie) whose audience and subjects let them in, not put away, under its
  /// cap, and not shown too lately. [known] says whether a subject, a card,
  /// a book or a course the message names is one this phone has, and
  /// [pageKnown] the same of a page of ours. One that rises, with [rises],
  /// is due once a day.
  static RemoteMessage? due(
    String place,
    RemoteContext at, {
    Set<String> subjects = const {},
    bool Function(MessageAction action)? known,
    bool Function(String subject)? subjectKnown,
    bool Function(String page)? pageKnown,
    MessageValue? value,
    bool rises = false,
  }) {
    final Object? part = Remote.config['messages'];
    if (part is! Map) return null;
    final Object? list = part['messages'];
    if (list is! List) return null;
    final String today = _key(at.now);
    RemoteMessage? best;
    for (final Object? raw in list) {
      if (raw is! Map || raw['place'] != place) continue;
      final RemoteMessage? m = parse(raw, at.language, value: value);
      if (m == null) continue;
      if (!Audience.allows(raw['audience'], at, salt: 'message:${m.id}')) {
        continue;
      }
      final Object? wants = raw['subjects'];
      if (wants is List && !wants.any(subjects.contains)) continue;
      if (m.subject != null && !(subjectKnown?.call(m.subject!) ?? true)) {
        continue;
      }
      if (m.action != null && !(known?.call(m.action!) ?? true)) continue;
      if (m.style == 'page' && !(pageKnown?.call(m.page!) ?? true)) continue;
      if (MessageLog.gone(m.id)) continue;
      final String? last = MessageLog.last(m.id);
      if (last == today) {
        if (rises) continue;
      } else {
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
