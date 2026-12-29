/// The update gate: what the server says about the build this phone runs.
///
/// It is the `gate` of the remote document's `app` part, and it can say
/// three things, each read on its own so that one written wrong does not
/// take the others with it:
///
/// * **update** — `minBuild` (`{"ios": 7, "android": 7}`) and `blocked`
///   (`[5, 6]`, or the same per platform): a build below the one, or named
///   in the other, can no longer be used. A full screen asks the reader to
///   update and nothing of the app is under it.
/// * **suggest** — `suggestBuild` (`{"ios": 8}`): a newer build is out and
///   worth having. A window says so, and says it again after `again` days,
///   `times` times at most for the same build.
/// * **pause** — `{"on": true, "audience": {…}}`: the app is closed for a
///   while, for an emergency the app cannot ride out — a backend that is
///   down, a release that does damage — with a way to try again.
///
/// `title` and `message` hold the server's own words for each screen, by
/// language (`{"pause": {"it": "…", "en": "…"}}`), said in place of the
/// build's title and of the line under it; the buttons are the build's, and
/// change, as every string does, through the `strings` part. `news` is what
/// the new version brings, three lines at most (`[{"title": {"en": "…"},
/// "line": {"en": "…"}}]`), and `picture` a picture of it from our site, in
/// place of the fan of cards.
///
/// It is decided from what the phone knows before anything else is read —
/// its platform, its build, its language and the document kept from the
/// last run — so it holds on a phone that is offline and on one whose
/// state never finished loading. A pause aimed by the plan or by the days
/// since the install waits for that state to be read (see [stateKnown] on
/// [UpdateGate.verdict]). docs/REMOTE.md has the whole of it.
library;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'remote.dart';
import 'remote_screens.dart' show remoteText;

/// The one host a picture of the gate's may come from: our own site.
const String _kHost = 'astutetheapp.com';

/// What the gate does to the app.
enum GateKind {
  /// Nothing: the app as it is.
  open,

  /// This build can no longer be used: update it.
  update,

  /// The app is closed for a while: try again later.
  pause,
}

/// The gate's word for this phone now: what it does, and the server's own
/// words for it, if it sent some in the reader's language.
@immutable
class GateVerdict {
  const GateVerdict(this.kind, {this.message, this.reason});

  /// The gate is open: the app as it is.
  static const GateVerdict open = GateVerdict(GateKind.open);

  final GateKind kind;

  /// What the server wrote for this screen in the reader's language, said
  /// in place of the build's line; null for the build's own.
  final String? message;

  /// Why, for measurement: `min build` or `blocked` for an update, `pause`
  /// for a pause.
  final String? reason;

  /// Whether the app is closed behind it.
  bool get closes => kind != GateKind.open;

  @override
  bool operator ==(Object other) =>
      other is GateVerdict &&
      other.kind == kind &&
      other.message == message &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(kind, message, reason);
}

/// The gate, read from the document in use (Remote.config).
abstract final class UpdateGate {
  /// The highest build the window has been shown for, on which day last and
  /// how many times: a suggestion is made again some days later, and from
  /// the start when a newer build is out.
  static const String _kSuggested = 'knowit.updateSuggested';
  static const String _kSuggestedOn = 'knowit.updateSuggestedOn';
  static const String _kSuggestedTimes = 'knowit.updateSuggestedTimes';

  /// The days before the window comes back for a build it was shown for,
  /// and how many times at most, where the server does not say.
  static const int kAgain = 7;
  static const int kTimes = 3;

  static SharedPreferences? _prefs;
  static int _suggestedUpTo = 0;
  static int _suggestedTimes = 0;
  static String? _suggestedOn;

  /// Reads what the phone keeps for the gate: the builds already suggested.
  /// From main(), with the document itself (Remote.restore).
  static void restore(SharedPreferences prefs) {
    _prefs = prefs;
    _suggestedUpTo = prefs.getInt(_kSuggested) ?? 0;
    _suggestedOn = prefs.getString(_kSuggestedOn);
    _suggestedTimes =
        prefs.getInt(_kSuggestedTimes) ?? (_suggestedUpTo > 0 ? 1 : 0);
  }

  /// Forgets what [restore] read. Tests, and nothing else.
  @visibleForTesting
  static void resetForTest() {
    _prefs = null;
    _suggestedUpTo = 0;
    _suggestedTimes = 0;
    _suggestedOn = null;
  }

  /// The gate as the document in use writes it, or nothing.
  static Map<Object?, Object?> get _gate {
    final Object? raw = Remote.config.part('app')['gate'];
    return raw is Map ? raw : const {};
  }

  /// What the gate does for the phone [at] describes, now.
  ///
  /// An update first: it is the one thing the reader can do about either.
  /// A build the phone could not read (0) is never sent to update. A pause
  /// whose audience asks about the plan or the days since the install is
  /// decided only once those are known, with [stateKnown]: before then the
  /// app is not shown either — the splash is up — and a guess could close
  /// the app on a reader it was never aimed at.
  static GateVerdict verdict(RemoteContext at, {bool stateKnown = true}) {
    final Map<Object?, Object?> gate = _gate;
    final String? updating = _updateReason(gate, at);
    if (updating != null) {
      return GateVerdict(
        GateKind.update,
        message: message('hard', at.language),
        reason: updating,
      );
    }
    final Object? pause = gate['pause'];
    if (pause is Map && pause['on'] == true) {
      final Object? who = pause['audience'];
      if ((stateKnown || !_asksState(who)) &&
          Audience.allows(who, at, salt: 'gate.pause')) {
        return GateVerdict(
          GateKind.pause,
          message: message('pause', at.language),
          reason: 'pause',
        );
      }
    }
    return GateVerdict.open;
  }

  static String? _updateReason(Map<Object?, Object?> gate, RemoteContext at) {
    if (at.build < 1) return null;
    final int? min = _forPlatform(gate['minBuild'], at.platform);
    if (min != null && at.build < min) return 'min build';
    final Object? blocked = gate['blocked'];
    final Object? list = blocked is Map ? blocked[at.platform] : blocked;
    if (list is List && list.any((b) => _whole(b) == at.build)) {
      return 'blocked';
    }
    return null;
  }

  /// The newer build the server suggests to the phone [at] describes, shown
  /// already or not: what the row in Profile stands on. Null while there is
  /// none, or while the gate closes the app.
  static int? newer(RemoteContext at) {
    if (at.build < 1 || verdict(at).closes) return null;
    final int? suggested = _forPlatform(_gate['suggestBuild'], at.platform);
    return suggested == null || suggested <= at.build ? null : suggested;
  }

  /// The build the window says is out, when this is a day to say it: a newer
  /// one than the phone runs ([newer]), not said yet, or said `again` days
  /// ago or more and fewer than `times` times. Never on the first day: a
  /// reader who just installed has the newest build the store had for them,
  /// and owes the app nothing yet.
  static int? suggestion(RemoteContext at) {
    if (at.daysSinceInstall < 1) return null;
    final int? suggested = newer(at);
    if (suggested == null || suggested < _suggestedUpTo) return null;
    if (suggested == _suggestedUpTo) {
      final int again = _whole(_gate['again']) ?? kAgain;
      final int times = _whole(_gate['times']) ?? kTimes;
      if (_suggestedTimes >= times) return null;
      final DateTime? on = DateTime.tryParse(_suggestedOn ?? '');
      final DateTime day = DateTime.utc(at.now.year, at.now.month, at.now.day);
      if (on != null &&
          day.difference(DateTime.utc(on.year, on.month, on.day)).inDays <
              again) {
        return null;
      }
    }
    return suggested;
  }

  /// The window was shown for [build] at [now]: once more for it, or the
  /// first time for a newer one.
  static Future<void> noteSuggested(int build, {DateTime? now}) async {
    if (build < _suggestedUpTo) return;
    _suggestedTimes = build == _suggestedUpTo ? _suggestedTimes + 1 : 1;
    _suggestedUpTo = build;
    final DateTime at = now ?? DateTime.now();
    _suggestedOn =
        '${at.year.toString().padLeft(4, '0')}-'
        '${at.month.toString().padLeft(2, '0')}-'
        '${at.day.toString().padLeft(2, '0')}';
    try {
      final SharedPreferences prefs =
          _prefs ?? await SharedPreferences.getInstance();
      await prefs.setInt(_kSuggested, build);
      await prefs.setString(_kSuggestedOn, _suggestedOn!);
      await prefs.setInt(_kSuggestedTimes, _suggestedTimes);
    } catch (_) {
      // Not remembering costs one more window, at the next launch at most.
    }
  }

  /// The server's own title for [screen] — `hard`, `soft` or `pause` — in
  /// [language], or null for the build's.
  static String? title(String screen, String language) =>
      _words('title', screen, language);

  /// What the new version brings, in [language] or in English: three lines
  /// at most, each a few words and, where there is one, a line on them.
  static List<({String title, String? line})> news(String language) {
    final Object? list = _gate['news'];
    if (list is! List) return const [];
    return [
      for (final Object? raw in list.take(3))
        if (raw is Map)
          if (remoteText(raw['title'], language, max: 60) case final String t)
            (title: t, line: remoteText(raw['line'], language, max: 120)),
    ];
  }

  /// A picture of the new version from our site, or null for the app's own.
  static Uri? get picture {
    final Object? raw = _gate['picture'];
    final Uri? uri = raw is String ? Uri.tryParse(raw) : null;
    return uri != null &&
            uri.scheme == 'https' &&
            (uri.host == _kHost || uri.host == 'www.$_kHost')
        ? uri
        : null;
  }

  /// The server's own words for [screen] — `hard`, `soft` or `pause` — in
  /// [language], or null for the build's.
  static String? message(String screen, String language) =>
      _words('message', screen, language);

  static String? _words(String kind, String screen, String language) {
    final Object? all = _gate[kind];
    if (all is! Map) return null;
    final Object? forScreen = all[screen];
    if (forScreen is! Map) return null;
    final Object? text = forScreen[language];
    return text is String && text.trim().isNotEmpty ? text.trim() : null;
  }

  /// A build number for [platform] from `{"ios": 7, "android": 7}`.
  static int? _forPlatform(Object? perPlatform, String platform) =>
      perPlatform is Map ? _whole(perPlatform[platform]) : null;

  static int? _whole(Object? value) {
    if (value is int) return value;
    if (value is double && value.isFinite && value == value.roundToDouble()) {
      return value.toInt();
    }
    return null;
  }

  /// Whether [rule] asks about anything only the app's state can answer:
  /// the plan, or the days since the install.
  static bool _asksState(Object? rule) {
    if (rule is! Map) return false;
    for (final MapEntry<Object?, Object?> e in rule.entries) {
      switch (e.key) {
        case 'plus' || 'minDays' || 'maxDays':
          return true;
        case 'all' || 'any':
          final Object? rules = e.value;
          if (rules is List && rules.any(_asksState)) return true;
        case 'not':
          if (_asksState(e.value)) return true;
      }
    }
    return false;
  }
}
