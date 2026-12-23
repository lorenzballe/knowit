/// What the remote document says about Explore's themed rows, wherever they
/// stand: placed by the document itself or added by the day's rota
/// (lib/explore/daily_rows.dart).
///
/// The `explore` part of the remote document (remote/explore.json) may say,
/// beside its `sections`:
///
/// ```json
/// "themes": {
///   "origins": {
///     "title": {"en": "Where it all began", "it": "Dove è cominciato"},
///     "subtitle": {"en": "The first time, for things you use daily"},
///     "source": {"ids": ["history-1", "science-relativity-2"]},
///     "size": "l",
///     "dates": [{"from": "2026-12-20", "until": "2026-12-26",
///                "title": {"en": "Where Christmas came from"}}]
///   },
///   "sixty": {"off": true}
/// },
/// "rota": {"order": ["origins", "stories", "debates"], "perDay": 2}
/// ```
///
/// A theme's fields are given to every section its block draws, unless the
/// section says the same field itself: a section's own words are the most
/// particular, the theme's come next, the app's own last. `dates` lays more
/// fields over the theme's on the days from `from` to `until`, both
/// included. `off` takes the block's rows off the page altogether, the
/// document's own and the rota's. `rota` says which themed rows the day
/// turns through, in what order, how many a day, and after which section
/// (`after`, its id; without it they are spread down the page).
///
/// Builds before this one read none of it: they draw the rows as the
/// document places them, with the app's words and the day's cards.
library;

import 'explore_block.dart';

/// The blocks that are themed rows: what `themes` and `rota` may name.
const Set<String> kThemedBlocks = {
  'stories',
  'debates',
  'did-you-know',
  'origins',
  'true-false',
  'practical',
  'sharpest',
  'what-if',
  'series',
  'unmask',
  'how-sure',
  'sixty',
  'surprise',
  'numbers',
};

/// The most themed rows a day may show.
const int kMostPerDay = 6;

/// The fields a theme never gives a section: what makes it the section it
/// is, and who it is for.
const Set<String> _ownOnly = {'id', 'block', 'audience', 'off', 'dates'};

/// The document's word on the themed rows, as it stands on one day.
class ThemeRules {
  const ThemeRules({
    this.fields = const {},
    this.off = const {},
    this.order,
    this.perDay,
    this.after,
  });

  /// No word: every row as the app has it.
  static const ThemeRules none = ThemeRules();

  /// The fields each themed block's sections are given, by block.
  final Map<String, Map<String, Object?>> fields;

  /// The blocks whose rows are off the page.
  final Set<String> off;

  /// The rota's order, by block, when the document gives one.
  final List<String>? order;

  /// How many themed rows the rota adds a day, when the document says.
  final int? perDay;

  /// The section the rota's rows come after, by id; null, spread down the
  /// page.
  final String? after;

  /// The rules of [part] (the `explore` part of the remote document) for
  /// [day]. Anything it cannot read is passed over, the rest stands.
  factory ThemeRules.of(Map<String, Object?> part, DateTime day) {
    final Map<String, Map<String, Object?>> fields = {};
    final Set<String> off = {};
    if (part['themes'] case final Map themes) {
      for (final MapEntry entry in themes.entries) {
        final Object? block = entry.key;
        final Object? rule = entry.value;
        if (block is! String || !kThemedBlocks.contains(block)) continue;
        if (rule is! Map) continue;
        final Map<String, Object?> own = _fieldsOf(rule);
        if (rule['dates'] case final List dates) {
          for (final Object? span in dates) {
            if (span is Map && _within(span, day)) own.addAll(_fieldsOf(span));
          }
        }
        final bool isOff = own.remove('_off') == true;
        if (isOff) {
          off.add(block);
        } else if (own.isNotEmpty) {
          fields[block] = own;
        }
      }
    }
    List<String>? order;
    int? perDay;
    String? after;
    if (part['rota'] case final Map rota) {
      if (rota['order'] case final List names) {
        final List<String> known = [];
        for (final Object? n in names) {
          if (n is String && kThemedBlocks.contains(n) && !known.contains(n)) {
            known.add(n);
          }
        }
        if (known.isNotEmpty) order = known;
      }
      if (rota['perDay'] case final num n when n >= 0) {
        perDay = n.toInt().clamp(0, kMostPerDay);
      }
      if (rota['after'] case final String id) after = id;
    }
    if (fields.isEmpty && off.isEmpty && order == null && perDay == null && after == null) {
      return none;
    }
    return ThemeRules(
      fields: fields,
      off: off,
      order: order,
      perDay: perDay,
      after: after,
    );
  }

  /// The fields of a rule or a span of it, `off` kept as `_off` so it is
  /// never given to a section.
  static Map<String, Object?> _fieldsOf(Map rule) => {
    for (final MapEntry e in rule.entries)
      if (e.key is String && !(e.key as String).startsWith('_'))
        if (e.key == 'off')
          '_off': e.value
        else if (!_ownOnly.contains(e.key))
          e.key as String: e.value,
  };

  /// Whether [day] falls in [span]: from its `from` to its `until`, both
  /// days included, either open when not given. A date it cannot read
  /// puts the day outside it.
  static bool _within(Map span, DateTime day) {
    final String today = _key(day);
    final Object? from = span['from'];
    final Object? until = span['until'];
    if (from != null && (from is! String || !_isDate(from))) return false;
    if (until != null && (until is! String || !_isDate(until))) return false;
    if (from is String && today.compareTo(from) < 0) return false;
    if (until is String && today.compareTo(until) > 0) return false;
    return true;
  }

  static bool _isDate(String s) => RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s);

  static String _key(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// Whether the document says nothing about the themed rows.
  bool get isEmpty =>
      fields.isEmpty && off.isEmpty && order == null && perDay == null;

  /// Whether [block]'s rows are off the page.
  bool isOff(String block) => off.contains(block);

  /// [section] with its theme's fields under its own, or as it is.
  ExploreSection apply(ExploreSection section) {
    final Map<String, Object?>? theme = fields[section.block];
    if (theme == null) return section;
    return ExploreSection(
      id: section.id,
      block: section.block,
      json: {...theme, ...section.json},
    );
  }

  /// [sections] less the rows that are off, each other given its theme.
  List<ExploreSection> applyTo(List<ExploreSection> sections) {
    if (isEmpty) return sections;
    return [
      for (final ExploreSection s in sections)
        if (!isOff(s.block)) apply(s),
    ];
  }
}
