/// The screens from the server: which sections Profile shows and in what
/// order, what the paywall opens on and which of its looks it wears, which
/// steps the first run asks, which games the challenges hold, what the
/// daily nudge says on a given day, and which of the app's finished looks
/// is worn — the parts `profile`, `paywall`, `onboarding`, `games`,
/// `notifications` and `looks` of the remote document (docs/REMOTE.md).
///
/// Nothing here draws. Each part is read here into plain values, and the
/// screen that owns the thing asks for them. Every reader is defensive in
/// the same way as the rest of the document: no part, a part that is not an
/// object, a key this build does not know, a value of the wrong kind or an
/// id it has never heard of, and the screen is exactly as built — one key
/// at a time, never the whole part.
///
/// A part can say one thing for everybody, or say it for some readers:
///
/// ```json
/// {"layouts": [
///   {"audience": {"plus": false, "minDays": 7}, "order": ["plus", "top"]},
///   {"order": ["top"]}]}
/// ```
///
/// The first layout whose audience lets the reader in is theirs; a part
/// with no `layouts` is one layout, aimed by its own `audience` when it has
/// one. Who the reader is comes from [Remote.who].
library;

import '../data/paywall_reviews.dart' show PaywallReview;
import 'knobs.dart' show RemoteParts;
import 'remote.dart';

/// Words from the document: one string for every language, or one per
/// language, `{"en": "…", "it": "…"}`, English for a language left out.
/// Null for nothing, empty words, or words past [max] characters.
String? remoteText(Object? raw, String language, {int max = 600}) {
  String? fit(Object? v) =>
      v is String && v.trim().isNotEmpty && v.length <= max ? v : null;
  if (raw is String) return fit(raw);
  if (raw is Map) return fit(raw[language]) ?? fit(raw['en']);
  return null;
}

/// The reader the document is aimed at now, or null before the app's state
/// has been read: then only what is said for everybody applies.
RemoteContext? _here() {
  try {
    return Remote.who?.call();
  } catch (_) {
    return null;
  }
}

/// The layout of the part [name] for the reader [at] (or [Remote.who]):
/// the first of its `layouts` whose audience lets them in, else the part
/// itself when its own audience does. Null when nothing applies.
Map<Object?, Object?>? remoteLayout(String name, {RemoteContext? at}) {
  final Object? part = Remote.config[name];
  if (part is! Map) return null;
  final RemoteContext? who = at ?? _here();
  bool lets(Map<Object?, Object?> m, String salt) {
    final Object? audience = m['audience'];
    if (audience == null) return true;
    if (who == null) return false;
    return Audience.allows(audience, who, salt: salt);
  }

  final Object? layouts = part['layouts'];
  if (layouts is List) {
    for (final (int i, Object? l) in layouts.indexed) {
      if (l is Map && lets(l, '$name:$i')) return l;
    }
  }
  return lets(part, name) ? part : null;
}

/// A list of words from [raw], or empty.
List<String> _strings(Object? raw) => raw is List
    ? [
        for (final Object? v in raw)
          if (v is String) v,
      ]
    : const [];

/// [built], ids and items in the build's order, put in the order the
/// server names in [order] — the named ids first, in that order, then every
/// other in the build's — without those in [hidden], unless they are in
/// [keep]: what may never be taken away. An id the build does not have is
/// passed over; an id named twice counts once.
List<T> arrangeRemote<T>(
  List<(String, T)> built, {
  List<String> order = const [],
  Set<String> hidden = const {},
  Set<String> keep = const {},
}) {
  final Map<String, T> byId = {for (final (String id, T t) in built) id: t};
  final List<String> ids = [
    for (final String id in order)
      if (byId.containsKey(id)) id,
  ];
  final List<String> seen = <String>[];
  for (final String id in [...ids, for (final (String id, _) in built) id]) {
    if (!seen.contains(id)) seen.add(id);
  }
  return [
    for (final String id in seen)
      if (keep.contains(id) || !hidden.contains(id)) byId[id] as T,
  ];
}

// ── Profile ────────────────────────────────────────────────────────────

/// Profile's sections, as the server orders, hides and names them
/// (`profile`): `{"order": [...], "hidden": [...], "titles": {id: words},
/// "settings": [...]}`.
abstract final class ProfileLayout {
  /// Profile's sections, in the build's own order: what `order` and
  /// `hidden` name (lib/screens/profile_screen.dart builds each).
  static const List<String> sections = [
    'top',
    'messages',
    'plus',
    'library',
    'cards',
    'notes',
    'topics',
    'takeaways',
    'learn',
    'calibration',
    'invite',
    'nudge',
    'appearance',
    'more',
    'account',
    'about',
  ];

  /// The sections kept off Profile, on a page of their own behind the gear
  /// at its top (`settings`, a list of ids; an empty one puts them all back
  /// on Profile): what is set once and left alone, which used to double the
  /// length of the page about the reader.
  static const Set<String> builtSettings = {
    'nudge',
    'appearance',
    'more',
    'account',
    'about',
  };

  /// The ids behind the gear, as the server says or as built. The record at
  /// the top of Profile, where the gear is, never goes behind it.
  static Set<String> settings({RemoteContext? at}) {
    final Object? given = remoteLayout('profile', at: at)?['settings'];
    if (given is! List) return builtSettings;
    return {
      for (final String id in _strings(given))
        if (id != 'top' && sections.contains(id)) id,
    };
  }

  /// What can never be hidden: the plan and the way to sign out, the
  /// privacy policy and the terms (and, after every section, deleting the
  /// account, which is not a section and does not move).
  static const Set<String> kept = {'account', 'about'};

  /// The sections whose head can be given other words in `titles`.
  static const Set<String> titled = {
    'appearance',
    'topics',
    'calibration',
    'nudge',
    'library',
    'cards',
    'account',
    'about',
  };

  /// The ids in the order the server gives (the rest after, as built).
  static List<String> order({RemoteContext? at}) =>
      _strings(remoteLayout('profile', at: at)?['order']);

  /// The ids the server hides, less what can never be hidden.
  static Set<String> hidden({RemoteContext? at}) => {
    for (final String id in _strings(
      remoteLayout('profile', at: at)?['hidden'],
    ))
      if (!kept.contains(id)) id,
  };

  /// The head of section [id] in [language], or null for the build's own.
  static String? title(String id, String language, {RemoteContext? at}) {
    if (!titled.contains(id)) return null;
    final Object? titles = remoteLayout('profile', at: at)?['titles'];
    return titles is Map ? remoteText(titles[id], language, max: 40) : null;
  }

  /// [built], ordered and thinned as the server says.
  static List<T> arrange<T>(List<(String, T)> built, {RemoteContext? at}) =>
      arrangeRemote(
        built,
        order: order(at: at),
        hidden: hidden(at: at),
        keep: kept,
      );
}

// ── Paywall ────────────────────────────────────────────────────────────

/// What the paywall opens on, from the server (`paywall`): never a price,
/// a trial or a term — those are the store's, through RevenueCat — nor the
/// renewal terms Apple asks for, which are the build's own words and stay.
///
/// ```json
/// {"look": "c", "plan": "year", "offering": "winter",
///  "points": ["ask", "books"], "cards": ["nature-2"],
///  "below": ["compare", "features", "faq"],
///  "headlines": {"*": {"title": {"en": "…"}, "mark": {"en": "…"}, "line": {"en": "…"}},
///                "journey": {…}}}
/// ```
abstract final class PaywallRemote {
  /// The looks a paywall can wear (PaywallLook's names).
  static const List<String> looks = ['a', 'b', 'c', 'd'];

  /// The look the server gives this reader, or null for the build's.
  static String? look({RemoteContext? at}) {
    final Object? raw = remoteLayout('paywall', at: at)?['look'];
    return raw is String && looks.contains(raw) ? raw : null;
  }

  /// The plan the paywall opens with picked, `year` or `month`, or null
  /// for the reader's own.
  static String? plan({RemoteContext? at}) {
    final Object? raw = remoteLayout('paywall', at: at)?['plan'];
    return raw == 'year' || raw == 'month' ? raw as String : null;
  }

  /// The RevenueCat offering to sell from, by its identifier, in place of
  /// the dashboard's current one; null for the current. An offering the
  /// store does not have leaves the current.
  static String? offering({RemoteContext? at}) {
    final Object? raw = remoteLayout('paywall', at: at)?['offering'];
    return raw is String && RegExp(r'^[A-Za-z0-9_.\-]{1,64}$').hasMatch(raw)
        ? raw
        : null;
  }

  /// The things Astute+ gives that the first screen can name, by the names
  /// the server uses for them (`points`).
  static const List<String> things = [
    'ask',
    'books',
    'five',
    'listen',
    'coach',
    'gap',
    'read',
  ];

  /// The things named under the headline, in the server's order; empty for
  /// the build's.
  static List<String> points({RemoteContext? at}) => [
    for (final String name in _names('points', at))
      if (things.contains(name)) name,
  ];

  /// The ids the hand over the headline is dealt from, in place of the
  /// build's: its cards, its courses, its books. Empty for the build's, and
  /// one the phone does not have is passed over.
  static List<String> cards({RemoteContext? at}) => _names('cards', at);
  static List<String> courses({RemoteContext? at}) => _names('courses', at);
  static List<String> books({RemoteContext? at}) => _names('books', at);

  /// What stands under the first screen, in the build's own order: how the
  /// free days go (where the store gives any), what Astute+ gives, the
  /// evidence for it, the free plan beside it, readers' words (where there
  /// are any) and the questions. Never here what must always be there: the
  /// plans, the price and its terms, the way back to a purchase, the way
  /// out.
  static const List<String> under = [
    'timeline',
    'features',
    'science',
    'compare',
    'reviews',
    'faq',
  ];

  /// The parts under the first screen in the server's order (`below`), the
  /// ones it leaves out gone; the build's own while it names none.
  static List<String> below({RemoteContext? at}) => RemoteParts.arrange(
    remoteLayout('paywall', at: at)?['below'],
    fallback: under,
  );

  /// The stores a review can have been left on.
  static const List<String> reviewStores = ['apple', 'google'];

  /// Readers' reviews, as they were left on a store (`reviews`), in
  /// [language] where the server has it so: only ever real ones, quoted as
  /// written, or translated with the language they were written in named
  /// (`original`). One without its stars, its words, its name or its store is
  /// passed over.
  static List<PaywallReview> reviews(String language, {RemoteContext? at}) {
    final Object? raw = remoteLayout('paywall', at: at)?['reviews'];
    if (raw is! List) return const [];
    final List<PaywallReview> out = [];
    for (final Object? r in raw) {
      if (r is! Map) continue;
      final Object? stars = r['stars'], name = r['name'], store = r['store'];
      final String? quote = remoteText(r['quote'], language, max: 240);
      if (stars is! int || stars < 1 || stars > 5) continue;
      if (name is! String || name.trim().isEmpty || name.length > 40) continue;
      if (quote == null || !reviewStores.contains(store)) continue;
      final Object? original = r['original'];
      out.add(
        PaywallReview(
          stars: stars,
          quote: quote,
          name: name,
          store: store! as String,
          original: original is String ? original : null,
        ),
      );
    }
    return out;
  }

  static List<String> _names(String key, RemoteContext? at) {
    final Object? raw = remoteLayout('paywall', at: at)?[key];
    return raw is List
        ? {
            for (final Object? v in raw)
              if (v is String) v,
          }.toList()
        : const [];
  }

  /// The headline for the door [source] in [language]: the door's own, or
  /// `*`'s for every door the part does not name; null for the build's.
  /// The painted word ([mark]) must stand in the title, or nothing is
  /// painted; a title without a line keeps the build's line.
  static ({String title, String? mark, String? line})? headline(
    String source,
    String language, {
    RemoteContext? at,
  }) {
    final Object? all = remoteLayout('paywall', at: at)?['headlines'];
    if (all is! Map) return null;
    final Object? door = all[source] ?? all['*'];
    if (door is! Map) return null;
    final String? title = remoteText(door['title'], language, max: 80);
    if (title == null) return null;
    final String? mark = remoteText(door['mark'], language, max: 40);
    return (
      title: title,
      mark: mark != null && title.contains(mark) ? mark : null,
      line: remoteText(door['line'], language, max: 220),
    );
  }
}

// ── Onboarding ─────────────────────────────────────────────────────────

/// The first run's steps, from the server (`onboarding`):
/// `{"steps": ["personalize", "loves"], "personalize": ["why", "time", "when", "goal"]}`.
/// The welcome is always first and the day always last; what comes
/// between them after the questions (a first card, the gift, the trial)
/// is the switches' (`trial.firstRun`, `trial.reverse`).
abstract final class OnboardingRemote {
  /// The question steps, in the build's order.
  static const List<String> steps = ['personalize', 'loves', 'skips', 'skills'];

  /// The pages of the few questions, in the build's order.
  static const List<String> pages = ['why', 'time', 'when', 'goal'];

  /// The steps the server asks, in its order; null for the build's. An
  /// empty list asks none: the welcome goes straight to the day.
  static List<String>? stepsFor({RemoteContext? at}) {
    final Object? raw = remoteLayout('onboarding', at: at)?['steps'];
    if (raw is! List) return null;
    final List<String> out = [];
    for (final String s in _strings(raw)) {
      if (steps.contains(s) && !out.contains(s)) out.add(s);
    }
    return out;
  }

  /// The pages the few questions ask, in the server's order; the build's
  /// four when it names none it knows.
  static List<String> pagesFor({RemoteContext? at}) {
    final List<String> out = [];
    for (final String s in _strings(
      remoteLayout('onboarding', at: at)?['personalize'],
    )) {
      if (pages.contains(s) && !out.contains(s)) out.add(s);
    }
    return out.isEmpty ? pages : out;
  }

  /// The opening's cards as the server lists them, each with its day (1 to
  /// 3; 0 for the ones kept for a reader's own subjects), in its order:
  /// `{"opening": {"1": [ids], "2": [ids], "3": [ids], "more": [ids]}}`.
  /// Null when it lists none, and the build's own list stands
  /// (lib/data/first_days.dart).
  static List<(String, int)>? opening({RemoteContext? at}) {
    final Object? raw = remoteLayout('onboarding', at: at)?['opening'];
    if (raw is! Map) return null;
    final List<(String, int)> out = [];
    final Set<String> seen = {};
    for (final (String key, int day) in const [
      ('1', 1),
      ('2', 2),
      ('3', 3),
      ('more', 0),
    ]) {
      for (final String id in _strings(raw[key])) {
        if (seen.add(id)) out.add((id, day));
      }
    }
    return out.isEmpty ? null : out;
  }

  /// The step that follows [step] (null for the welcome), or null when the
  /// questions are over. [lovesOn] is the switch `firstRun.loves`, which a
  /// build without this part reads alone; [skillsOn], `firstRun.skills`;
  /// [skipsOn], `firstRun.skips`.
  static String? next(
    String? step, {
    required bool lovesOn,
    bool skillsOn = false,
    bool skipsOn = false,
    RemoteContext? at,
  }) {
    final List<String> asked = [
      for (final String s in stepsFor(at: at) ?? steps)
        if ((s != 'loves' || lovesOn) &&
            (s != 'skips' || skipsOn) &&
            (s != 'skills' || skillsOn))
          s,
    ];
    if (step == null) return asked.isEmpty ? null : asked.first;
    final int i = asked.indexOf(step);
    return i < 0 || i + 1 >= asked.length ? null : asked[i + 1];
  }
}

// ── Games ──────────────────────────────────────────────────────────────

/// The challenges' games, from the server (`games`):
///
/// ```json
/// {"order": ["crossword", "sixty"], "off": ["bets-range"],
///  "games": {"sixty": {"title": {"en": "…"}, "skill": {…}, "asks": {…},
///                      "audience": {…},
///                      "picks": [{"date": "2026-12-24", "ids": [8 ids]}]},
///            "bets-bigger": {"limit": 4}}}
/// ```
abstract final class GamesRemote {
  static Map<Object?, Object?>? get _part => remoteLayout('games');

  static Map<Object?, Object?> _game(String key) {
    final Object? games = _part?['games'];
    final Object? g = games is Map ? games[key] : null;
    return g is Map ? g : const {};
  }

  /// The games' keys in the server's order, then the rest as built,
  /// without those switched off or aimed at somebody else.
  static List<String> arrange(List<String> built, {RemoteContext? at}) {
    final RemoteContext? who = at ?? _here();
    final Map<Object?, Object?>? part = _part;
    final Set<String> off = {..._strings(part?['off'])};
    for (final String key in built) {
      final Object? audience = _game(key)['audience'];
      if (audience != null &&
          (who == null || !Audience.allows(audience, who, salt: 'game:$key'))) {
        off.add(key);
      }
    }
    return arrangeRemote(
      [for (final String k in built) (k, k)],
      order: _strings(part?['order']),
      hidden: off,
    );
  }

  /// Whether the game [key] is on: not in `off` and its audience allows.
  static bool on(String key, {RemoteContext? at}) =>
      arrange([key], at: at).isNotEmpty;

  /// The game's words of [kind] (`title`, `skill`, `asks`) in [language],
  /// or null for the build's.
  static String? words(String key, String kind, String language) =>
      remoteText(_game(key)[kind], language, max: kind == 'asks' ? 90 : 32);

  /// How many rounds a game of bets deals, 1 to 12, or null for its own.
  static int? limit(String key) {
    final Object? raw = _game(key)['limit'];
    return raw is int && raw >= 1 && raw <= 12 ? raw : null;
  }

  /// The cards the server picked for the game [key] on [day] (a date key,
  /// `2026-12-24`), or null for the day's own deal.
  static List<String>? picks(String key, String day) {
    final Object? raw = _game(key)['picks'];
    if (raw is! List) return null;
    for (final Object? p in raw) {
      if (p is Map && p['date'] == day) {
        final List<String> ids = _strings(p['ids']);
        return ids.isEmpty ? null : ids;
      }
    }
    return null;
  }
}

// ── Notifications ──────────────────────────────────────────────────────

/// The daily nudge, from the server (`notifications`): what it says on a
/// given day, and which of the lapse's own messages are sent. The warning
/// before a trial's charge is never the server's to change.
///
/// ```json
/// {"days": [{"date": "2026-12-24", "title": {"en": "…"}, "body": {"en": "… {question}"}},
///           {"weekdays": [4], "title": {"en": "Your next step"}, "body": {"en": "{chapter}: {step}"}}],
///  "off": ["book"]}
/// ```
///
/// What its words can name is [kNudgeValues]: a day whose words name what
/// this reader has not got (a step, with no path begun) is not theirs.
abstract final class NudgeRemote {
  /// The lapse's messages the server can switch off.
  static const List<String> kinds = [
    'freeze',
    'sure',
    'twoWeeks',
    'book',
    'answer',
  ];

  /// Whether the nudge's message [kind] is sent.
  static bool on(String kind, {RemoteContext? at}) =>
      !_strings(remoteLayout('notifications', at: at)?['off']).contains(kind);

  /// What the words can name, besides the day's question: the reader's next
  /// step on the path they follow, its chapter and its path, and how many
  /// days in a row, cards read and days finished they have.
  static const List<String> kNudgeValues = [
    'question',
    'step',
    'chapter',
    'path',
    'streak',
    'read',
    'days',
  ];

  static final RegExp _named = RegExp(r'\{(\w+)\}');

  /// The nudge for [day] (a date key) in [language], with `{question}` in
  /// its words as the day's question and the others of [kNudgeValues] as
  /// [value] says them; null for the build's own. A title with no body keeps
  /// the day's question as the body. One that stands every week (`weekdays`)
  /// gives way where the day has something of its own to say ([special]); one
  /// written for its date does not.
  static ({String title, String body})? forDay(
    String day,
    String language, {
    required String question,
    String? Function(String name)? value,
    bool special = false,
    RemoteContext? at,
  }) {
    final Object? days = remoteLayout('notifications', at: at)?['days'];
    if (days is! List) return null;
    final RemoteContext? who = at ?? _here();
    final int? weekday = DateTime.tryParse(day)?.weekday;
    for (final Object? d in days) {
      if (d is! Map) continue;
      final Object? dates = d['dates'], weekly = d['weekdays'];
      final bool named =
          d['date'] == day ||
          (dates is List && dates.contains(day)) ||
          (!special && weekly is List && weekly.contains(weekday));
      if (!named) continue;
      final Object? audience = d['audience'];
      if (audience != null &&
          (who == null ||
              !Audience.allows(audience, who, salt: 'nudge:$day'))) {
        continue;
      }
      bool whole = true;
      String? say(Object? words, int max) =>
          remoteText(words, language, max: max)?.replaceAllMapped(_named, (m) {
            final String? said = m[1] == 'question'
                ? question
                : value?.call(m[1]!);
            if (said == null) whole = false;
            return said ?? '';
          });
      final String? title = say(d['title'], 60);
      final String body = say(d['body'], 180) ?? question;
      if (title == null || !whole) continue;
      return (title: title, body: body);
    }
    return null;
  }
}

// ── Looks ──────────────────────────────────────────────────────────────

/// Which of the app's finished looks is worn, from the server (`looks`):
/// `{"shareDay": "b", "sharePicture": "c", "hardCards": "ringed",
///   "firstDayEnd": "celebration", "learn": "mix", "cardFoot": "d",
///   "deeper": "app", "profileTop": "auto", "doneHead": "none"}`,
/// each a look's name or `{"look": "…", "audience": {…}}`. Every look is
/// one the build carries (lib/state/debug_looks.dart); the developer tools'
/// pick still wins on a phone that has them on. The paywall's look is the
/// `paywall` part's (`look`), beside the rest of what it opens on.
abstract final class LooksRemote {
  /// Each look the server can pick, and the names it takes.
  static const Map<String, List<String>> kinds = {
    'shareDay': ['a', 'b', 'c', 'd'],
    'sharePicture': ['a', 'b', 'c'],
    'hardCards': ['today', 'ringed'],
    'firstDayEnd': ['celebration', 'asBefore'],
    'learn': [
      'today',
      'score',
      'aim',
      'profile',
      'aimProfile',
      'weekly',
      'mix',
    ],
    // How a card's foot is set (SourceFoot, lib/widgets/source_foot.dart).
    'cardFoot': ['a', 'b', 'c', 'd'],
    // How Go deeper's parts are set (DeeperStyle, lib/widgets/deeper/
    // editorial.dart).
    'deeper': ['app', 'playful', 'column', 'panels', 'magazine'],
    // What Profile opens on (ProfileTop, lib/widgets/profile_top.dart):
    // auto is the plan's own.
    'profileTop': ['auto', 'a', 'b', 'c'],
    // What stands over the finished day's cards (DoneHead,
    // lib/screens/today_done_view.dart).
    'doneHead': ['none', 'title', 'masthead'],
  };

  /// The look named for [kind], or null for the build's.
  static String? of(String kind, {RemoteContext? at}) {
    final Object? part = Remote.config['looks'];
    if (part is! Map) return null;
    Object? raw = part[kind];
    if (raw is Map) {
      final Object? audience = raw['audience'];
      final RemoteContext? who = at ?? _here();
      if (audience != null &&
          (who == null ||
              !Audience.allows(audience, who, salt: 'look:$kind'))) {
        return null;
      }
      raw = raw['look'];
    }
    return raw is String && (kinds[kind]?.contains(raw) ?? false) ? raw : null;
  }
}
