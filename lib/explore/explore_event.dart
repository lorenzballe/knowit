/// A special theme for Explore on some days — Christmas, a summer week, the
/// day of an eclipse — sent from the server with the remote document, not
/// with a build.
///
/// The `explore` part may list `events` beside its `sections`:
///
/// ```json
/// "events": [{
///   "id": "christmas",
///   "audience": {"from": "2026-12-20", "until": "2026-12-26"},
///   "accent": "#B3122E",
///   "tint": "#1E5B3A",
///   "banner": {"kicker": {"en": "Christmas week"},
///              "title": {"en": "Twelve cards of Christmas"},
///              "subtitle": {"en": "Where the tree, the carols and the cards came from"},
///              "art": "snow"},
///   "after": "cover",
///   "sections": [{"id": "xmas-origins", "block": "origins",
///                 "source": {"ids": ["…"]}}],
///   "themes": {"origins": {"title": {"en": "Where Christmas came from"}}}
/// }]
/// ```
///
/// The first event whose `audience` lets the reader in (the same rule every
/// section is aimed with, `from` and `until` among it; docs/REMOTE.md) is
/// the day's. Its banner opens the page ([ExploreEvent.bannerSection], the
/// `event` block), its own sections follow `after` the section it names (or
/// the banner), each drawn in its accent unless it gives a colour of its
/// own, its `themes` lie over the document's for those days
/// (lib/explore/theme_rules.dart), and its `tint` washes the top of the
/// page. When the event's days are over, all of it is gone with them.
///
/// Builds before this one read no `events`: Explore is the document's as
/// it is, any day.
library;

import '../remote/remote.dart';
import 'daily_rows.dart';
import 'explore_block.dart';
import 'theme_rules.dart';

/// One special theme, as the document gives it.
class ExploreEvent {
  const ExploreEvent(this.id, this.json);

  /// Its name, what its banner and its sections are measured under.
  final String id;

  /// Everything it says.
  final Map<String, Object?> json;

  /// The day's event in [part] (the `explore` part) for the reader [who],
  /// or null: the first whose audience lets them in. One that cannot be
  /// read is passed over.
  static ExploreEvent? of(Map<String, Object?> part, RemoteContext who) {
    final Object? events = part['events'];
    if (events is! List) return null;
    for (final Object? raw in events) {
      if (raw is! Map<String, Object?>) continue;
      final Object? id = raw['id'];
      if (id is! String || id.isEmpty) continue;
      if (!Audience.allows(raw['audience'], who, salt: id)) continue;
      return ExploreEvent(id, raw);
    }
    return null;
  }

  /// The colour of its banner and of its own sections' names, `#RRGGBB`.
  String? get accent => _string('accent');

  /// The colour the top of the page is washed in, `#RRGGBB`.
  String? get tint => _string('tint');

  String? _string(String key) {
    final Object? raw = json[key];
    return raw is String && raw.isNotEmpty ? raw : null;
  }

  /// The banner that opens the page, or null when the event says
  /// `"banner": false`.
  ExploreSection? get bannerSection {
    final Object? raw = json['banner'];
    if (raw == false) return null;
    final Map<String, Object?> banner = raw is Map<String, Object?>
        ? raw
        : const {};
    return ExploreSection(
      id: 'event-$id',
      block: 'event',
      json: {'id': 'event-$id', 'block': 'event', 'accent': ?accent, ...banner},
    );
  }

  /// Its own sections, each in its accent unless it says otherwise.
  List<ExploreSection> get sections {
    final Object? list = json['sections'];
    if (list is! List) return const [];
    final String? colour = accent;
    return [
      for (final Object? raw in list)
        if (raw is Map<String, Object?>)
          if (_read(raw) case final ExploreSection s)
            colour == null || s.style.containsKey('accent')
                ? s
                : ExploreSection(
                    id: s.id,
                    block: s.block,
                    json: {
                      ...s.json,
                      'style': {...s.style, 'accent': colour},
                    },
                  ),
    ];
  }

  static ExploreSection? _read(Map<String, Object?> json) {
    try {
      return ExploreSection.fromJson(json);
    } on FormatException {
      return null;
    }
  }

  /// [page] with the banner at its top and the event's sections after the
  /// section its `after` names, or after the banner. A section whose id the
  /// page uses already is left out: the page's own stands.
  List<ExploreSection> into(List<ExploreSection> page) {
    final Set<String> ids = {for (final ExploreSection s in page) s.id};
    final ExploreSection? banner = bannerSection;
    final List<ExploreSection> own = [
      for (final ExploreSection s in sections)
        if (!ids.contains(s.id) && s.id != banner?.id) s,
    ];
    final List<ExploreSection> out = [
      if (banner != null && !ids.contains(banner.id)) banner,
      ...page,
    ];
    final String? after = _string('after');
    final int found = after == null ? -1 : out.indexWhere((s) => s.id == after);
    final int at = found >= 0 ? found + 1 : (banner != null ? 1 : 0);
    out.insertAll(at.clamp(0, out.length), own);
    return out;
  }

  /// [part] with the event's `themes` laid over its own, block by block,
  /// field by field: what ThemeRules reads for the event's days.
  Map<String, Object?> overPart(Map<String, Object?> part) {
    final Object? mine = json['themes'];
    if (mine is! Map) return part;
    final Object? theirs = part['themes'];
    final Map<String, Object?> themes = {
      if (theirs is Map)
        for (final MapEntry e in theirs.entries)
          if (e.key is String) e.key as String: e.value,
    };
    for (final MapEntry e in mine.entries) {
      if (e.key is! String) continue;
      final Object? before = themes[e.key];
      final Object? now = e.value;
      themes[e.key as String] = before is Map && now is Map
          ? {...before, ...now}
          : now;
    }
    return {...part, 'themes': themes};
  }
}

/// Explore's list for [day] from the document's [sections] and its
/// `explore` [part]: the themed rows as `themes` and `rota` say (with
/// [event]'s themes over them on its days), the day's own rows where the
/// document asks (`"daily": true`, lib/explore/daily_rows.dart), and
/// [event]'s banner and sections. The event's sections are its own: the
/// day's turn never takes them away as it takes the document's themed rows,
/// and adds no row of a block they show already.
List<ExploreSection> dayPage(
  List<ExploreSection> sections,
  Map<String, Object?> part,
  DateTime day, {
  ExploreEvent? event,
  required bool goalPicked,
  bool Function(ExploreSection)? shown,
  List<ExploreSection> personal = const [],
}) {
  final ThemeRules rules = ThemeRules.of(event?.overPart(part) ?? part, day);
  final List<ExploreSection> page = part['daily'] == true
      ? withDailyRows(
          sections,
          day,
          goalPicked: goalPicked,
          shown: shown,
          themes: part['dailyThemes'] == true,
          personal: personal,
          rules: rules,
          taken: {
            for (final ExploreSection s in event?.sections ?? const []) s.block,
          },
        )
      : rules.applyTo(sections);
  return event == null ? page : rules.applyTo(event.into(page));
}
