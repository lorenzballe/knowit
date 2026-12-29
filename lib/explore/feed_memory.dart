/// What Explore's feed remembers: today's, band by band, and what it showed
/// before.
///
/// The feed is chosen as the reader scrolls (lib/data/next_cards.dart), so
/// it cannot be worked out again from the day alone: laid once, it is
/// written down, and a reader who leaves the app and comes back finds the
/// page they left (owner, 24 December 2026). And the cards it showed wait
/// behind the ones it has not, so tomorrow, and a pull at the top of the
/// page, bring others.
library;

import 'dart:convert';

/// A band as it was laid: the name of its shape, and its cards in the order
/// of its boxes.
typedef BandNote = ({String shape, List<String> cards});

/// The feed's own memory.
class FeedMemory {
  FeedMemory({
    this.dealt = '',
    Map<String, List<BandNote>>? pages,
    List<String>? before,
  }) : pages = pages ?? {},
       before = before ?? [];

  /// The day, and the pull, the bands of [pages] are of
  /// (ExploreShelves.dealtOn).
  String dealt;

  /// The bands laid since, by page: the whole of Explore, a subject's.
  final Map<String, List<BandNote>> pages;

  /// The cards shown before them, the last one last.
  final List<String> before;

  /// The bands of [page] as [dealt] left them; none when they were another
  /// day's.
  List<BandNote> bandsOf(String page, {required String dealt}) =>
      dealt == this.dealt ? pages[page] ?? const [] : const [];

  /// Starts on [dealt], when it is not the one it is on: what its pages
  /// showed goes with what was shown before, of which the last [keep] are
  /// kept. Whether anything moved.
  bool turnTo(String dealt, {required int keep}) {
    if (dealt == this.dealt) return false;
    final List<String> shown = [
      for (final List<BandNote> bands in pages.values)
        for (final BandNote b in bands) ...b.cards,
    ];
    this.dealt = dealt;
    pages.clear();
    // Once each, by the last time it was shown.
    final Set<String> last = {};
    for (final String id in [...before, ...shown]) {
      last
        ..remove(id)
        ..add(id);
    }
    before
      ..clear()
      ..addAll(last.skip(last.length > keep ? last.length - keep : 0));
    return true;
  }

  String encode() => jsonEncode({
    'on': dealt,
    'pages': {
      for (final MapEntry<String, List<BandNote>> e in pages.entries)
        e.key: [
          for (final BandNote b in e.value) '${b.shape}:${b.cards.join(',')}',
        ],
    },
    'before': before,
  });

  /// Reads what [encode] wrote; anything else is a feed that remembers
  /// nothing.
  static FeedMemory decode(String? raw) {
    if (raw == null || raw.isEmpty) return FeedMemory();
    try {
      final Object? json = jsonDecode(raw);
      if (json is! Map<String, Object?>) return FeedMemory();
      final Object? pages = json['pages'];
      final Object? before = json['before'];
      return FeedMemory(
        dealt: json['on'] is String ? json['on']! as String : '',
        pages: {
          if (pages is Map<String, Object?>)
            for (final MapEntry<String, Object?> e in pages.entries)
              if (e.value case final List<Object?> bands)
                e.key: [
                  for (final Object? b in bands)
                    if (b is String && b.contains(':'))
                      (
                        shape: b.substring(0, b.indexOf(':')),
                        cards: [
                          for (final String id
                              in b.substring(b.indexOf(':') + 1).split(','))
                            if (id.isNotEmpty) id,
                        ],
                      ),
                ],
        },
        before: [
          if (before is List)
            for (final Object? id in before)
              if (id is String) id,
        ],
      );
    } on FormatException {
      return FeedMemory();
    }
  }
}
