/// An Explore deck that does not end.
///
/// A row opened from Explore ("Useful for: People", the sharpest, a
/// subject's cards) used to be the row and nothing more: "10/62", then a
/// card that said the deck was done. Explore is for wandering, so a deck
/// opened there keeps dealing: the row's own cards first, then more of the
/// same subjects and kinds, then the subjects around them (the same area of
/// life), then the whole bank. Within each ring, the cards never read come
/// first, then those read longest ago. No card comes twice until every card
/// that can be dealt has been; then the round starts again, never with a
/// card just seen.
///
/// The rings went by how near a card was and never by how good: past the
/// row, nine cards in ten were ones nobody had chosen. With a [FlowReader]
/// to deal for, each card is chosen as it comes ([NextCards]): the good ones
/// first, those near the row sooner than the others, bent by what the reader
/// opens, keeps and throws down on the way. A deck opened on one subject's
/// page stays in the subject while it has a card not read yet.
library;

import '../data/goals.dart';
import '../data/next_cards.dart';
import '../data/pill_bank.dart';
import '../data/pills_repository.dart' show dealableOn;
import '../data/video_cards.dart';
import '../models/pill.dart';

/// Deals the cards after a row, as many at a time as asked, forever.
class EndlessDeal {
  /// A dealer after [shelf], over [bank] (the dealable bank when not
  /// given). [done] says whether a card was read or answered already;
  /// [lastSeen] the day it was last read, as a number that grows with the
  /// date (none for a card never dated, which counts as the oldest).
  ///
  /// With [reader], who they are by now, the cards are chosen for them;
  /// without, they come in the rings' order. [within] is the one subject the
  /// deck was opened in, by the name its cards carry.
  EndlessDeal({
    required List<Pill> shelf,
    required bool Function(Pill) done,
    int? Function(Pill)? lastSeen,
    List<Pill>? bank,
    DateTime? day,
    this.recent = 12,
    FlowReader Function()? reader,
    this.within,
  }) : _done = done,
       _lastSeen = lastSeen ?? ((_) => null),
       _bank = [
         for (final Pill p in bank ?? PillBank.cards)
           if (videoCardOf(p) == null && (day == null || dealableOn(p, day))) p,
       ],
       _seed = day == null ? 0 : day.difference(DateTime(2026)).inDays {
    _dealt.addAll(shelf.map((p) => p.id));
    _history.addAll(shelf.map((p) => p.id));
    _topics.addAll(shelf.map((p) => p.topic));
    _genres.addAll(shelf.map((p) => p.genre));
    for (final Pill p in shelf) {
      if (Goal.bestFor(p) case final Goal g) _areas.add(g);
    }
    if (reader == null) return;
    _before.addAll(shelf);
    _choose = NextCards(
      seed: 'deck:$_seed:${shelf.firstOrNull?.id ?? ''}',
      reader: reader,
      near: (p) => _kNear[_rings[p.id] ?? 3],
      rank: (p) => _ranks[p.id] ?? 0,
    );
  }

  /// How much sooner a card comes for being near the row, by ring.
  static const List<double> _kNear = [16, 10, 3, 1];

  /// Who chooses the cards; null, they come in the rings' order.
  NextCards? _choose;

  /// The subject the deck stays in while it can; null, none.
  final String? within;

  /// The row and the cards dealt after it, for the ones like them to keep
  /// their distance.
  final List<Pill> _before = [];

  /// The cards of the round not dealt yet, and for each its ring, and what
  /// it waits for: the subject's own first, then the others not read, then
  /// the ones read, the longest ago first.
  List<Pill>? _left;
  final Map<String, int> _rings = {};
  final Map<String, int> _ranks = {};

  List<Pill> _round() {
    _rings.clear();
    _ranks.clear();
    return [
      for (final Pill p in _bank)
        if (!_dealt.contains(p.id)) _placed(p),
    ];
  }

  Pill _placed(Pill p) {
    _rings[p.id] = _ring(p);
    _ranks[p.id] = _done(p)
        ? 1000000 + (_lastSeen(p) ?? -1)
        : within != null && p.topic != within
        ? 1
        : 0;
    return p;
  }

  List<Pill> _chosen(NextCards choose, int count) {
    final List<Pill> out = [];
    if (_bank.isEmpty) return out;
    for (var tries = 0; out.length < count && tries < 2;) {
      final List<Pill> left = _left ??= _round();
      final Pill? next = choose.of(left, before: _before);
      if (next == null) {
        _newRound();
        _left = null;
        tries++;
        continue;
      }
      tries = 0;
      left.remove(next);
      _dealt.add(next.id);
      _history.add(next.id);
      _before.add(next);
      out.add(next);
    }
    return out;
  }

  /// Every card dealt once: starts again, holding back the last few so the
  /// first of the new round is not one just read.
  void _newRound() {
    final Iterable<String> last = _history.skip(
      _history.length > recent ? _history.length - recent : 0,
    );
    _dealt
      ..clear()
      ..addAll(_bank.length > recent ? last : const <String>[]);
  }

  final bool Function(Pill) _done;
  final int? Function(Pill) _lastSeen;
  final List<Pill> _bank;
  final int _seed;

  /// How many of the last cards dealt a new round never opens with.
  final int recent;

  final Set<String> _topics = {};
  final Set<String> _genres = {};
  final Set<Goal> _areas = {};
  final Set<String> _dealt = {};
  final List<String> _history = [];
  List<Pill>? _order;
  int _at = 0;

  /// How near a card is to the row: 0 its kind in its subject, 1 its
  /// subject or its kind, 2 the same area of life, 3 anything.
  int _ring(Pill p) {
    final bool topic = _topics.contains(p.topic);
    final bool genre = _genres.contains(p.genre);
    if (topic && genre) return 0;
    if (topic || genre) return 1;
    if (_areas.isNotEmpty && _areas.contains(Goal.bestFor(p))) return 2;
    return 3;
  }

  int _mix(String id) {
    var h = 0x811c9dc5 ^ _seed;
    for (final int c in id.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0xffffffff;
    }
    return h;
  }

  /// The bank in the order it is dealt: by ring, unread first, then the
  /// longest since read, then the day's own order.
  List<Pill> _sorted() {
    final List<(int, int, int, int, Pill)> keyed = [
      for (final Pill p in _bank)
        (_ring(p), _done(p) ? 1 : 0, _lastSeen(p) ?? -1, _mix(p.id), p),
    ];
    keyed.sort((a, b) {
      if (a.$1 != b.$1) return a.$1 - b.$1;
      if (a.$2 != b.$2) return a.$2 - b.$2;
      if (a.$3 != b.$3) return a.$3.compareTo(b.$3);
      return a.$4.compareTo(b.$4);
    });
    return [for (final k in keyed) k.$5];
  }

  /// The next [count] cards: never one dealt this round, never empty while
  /// the bank holds a card.
  List<Pill> next(int count) {
    if (_choose case final NextCards choose) return _chosen(choose, count);
    final List<Pill> out = [];
    if (_bank.isEmpty) return out;
    var tries = 0;
    while (out.length < count && tries < 2) {
      final List<Pill> order = _order ??= _sorted();
      var gotAny = false;
      while (out.length < count && _at < order.length) {
        final Pill p = order[_at++];
        if (_dealt.add(p.id)) {
          out.add(p);
          _history.add(p.id);
          gotAny = true;
        }
      }
      if (out.length < count) {
        _newRound();
        _order = null;
        _at = 0;
        tries = gotAny ? 0 : tries + 1;
      }
    }
    return out;
  }
}
