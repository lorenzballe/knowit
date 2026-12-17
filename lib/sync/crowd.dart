import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../cloud.dart';
import '../models/pill.dart';
import '../remote/knobs.dart';
import '../remote/remote.dart';
import 'daily_crowd.dart';
import 'served.dart';

/// What other readers did with a card, shown once the reader has answered
/// it and never before: how many got it right, which option or side each
/// took, where the numbers fell. Counts only, and nothing about who.
///
/// Two sources, the day's first:
///
/// - the day's challenge (lib/sync/daily_crowd.dart): everybody who played
///   the same cards today, counted the moment each play ends — put here by
///   the result ([CardCrowd.putToday]) so the cards read back after it say
///   how today's players answered;
/// - every reader, ever (functions/src/scorecard.ts, crowdDetailOf): first
///   answers added up once a day, two days behind, one document a subject
///   at explore/crowd-{subject}, read when a card of that subject turns.
///
/// Under the line ([CrowdKnobs.minAnswers], the server's own floor under
/// that) only how many answered is known, and the card says plainly that it
/// is too few to compare rather than show a share of a handful.
enum CrowdScope { today, readers }

/// One card's counts.
@immutable
class CrowdStats {
  const CrowdStats({
    required this.n,
    this.right,
    this.picks = const [],
    this.places = const {},
    this.shares = const [],
    this.shareSum,
    this.scope = CrowdScope.readers,
  });

  /// How many answered.
  final int n;

  /// How many of them were right; null on a card with nothing right about
  /// it, or one too few answered for the server to say.
  final int? right;

  /// By option or side, in the card's order.
  final List<int> picks;

  /// On a number: how many answered in each place, a place `b` standing
  /// for 10^(b/10) ([valueOf], the server's numBucket). Nought is kept as
  /// [zero], numbers below it are not kept.
  final Map<int, int> places;

  /// On a share played in the day's challenge (0–100% on a track): how
  /// many guessed in each ten, 0–9 up to 100.
  final List<int> shares;

  /// Those guesses added up, for the average.
  final double? shareSum;

  final CrowdScope scope;

  /// The place nought is kept under.
  static const int zero = -1000;

  /// What a place stands for.
  static double valueOf(int place) =>
      place == zero ? 0 : math.pow(10, place / 10).toDouble();

  /// The place [v] is counted in: the server's numBucket.
  static int placeOf(num v) {
    if (v == 0) return zero;
    return (10 * math.log(v.abs()) / math.ln10).round().clamp(-90, 190);
  }

  /// The share who were right, 0 to 1.
  double? get rightShare =>
      right == null || n <= 0 ? null : (right! / n).clamp(0, 1).toDouble();

  int get _pickTotal => picks.fold(0, (s, v) => s + v);

  /// The share who took option [i], 0 to 1.
  double? pickShare(int i) {
    final int all = _pickTotal;
    if (all <= 0 || i < 0 || i >= picks.length) return null;
    return picks[i] / all;
  }

  bool get hasPicks => _pickTotal > 0;
  bool get hasPlaces => places.values.any((v) => v > 0);
  bool get hasShares => shares.any((v) => v > 0);

  /// The middle answer: on a number, the place half the answers reach;
  /// on a share, the average guess.
  double? get middle {
    if (hasShares && shareSum != null) {
      final int all = shares.fold(0, (s, v) => s + v);
      return all == 0 ? null : (shareSum! / all).clamp(0, 100).toDouble();
    }
    if (!hasPlaces) return null;
    final List<int> order = places.keys.toList()..sort();
    final int all = places.values.fold(0, (s, v) => s + v);
    int run = 0;
    for (final int b in order) {
      run += places[b]!;
      if (run * 2 >= all) return valueOf(b);
    }
    return valueOf(order.last);
  }

  /// The counts as the server publishes them, one card of
  /// explore/crowd-{subject}: `{n, r, p, v}`.
  static CrowdStats? fromServer(Object? raw) {
    if (raw is! Map) return null;
    final Object? n = raw['n'];
    if (n is! num || n < 0) return null;
    final Object? r = raw['r'];
    final Object? p = raw['p'];
    final Object? v = raw['v'];
    final Map<int, int> places = {};
    if (v is Map) {
      for (final MapEntry<Object?, Object?> e in v.entries) {
        final Object? count = e.value;
        if (count is! num || count <= 0) continue;
        final String key = '${e.key}';
        final int? place = key == 'z' ? zero : int.tryParse(key);
        if (place == null) continue;
        places[place] = count.round();
      }
    }
    return CrowdStats(
      n: n.round(),
      right: r is num && r >= 0 ? r.round().clamp(0, n.round()) : null,
      picks: [
        if (p is List)
          for (final Object? x in p) x is num && x > 0 ? x.round() : 0,
      ],
      places: places,
    );
  }

  /// How today's players answered a card of the day's challenge.
  static CrowdStats fromDaily(DailyItemCounts c) => CrowdStats(
    n: c.n,
    right: c.right,
    picks: c.picks,
    shares: c.guesses,
    shareSum: c.guesses.isEmpty ? null : c.sum,
    scope: CrowdScope.today,
  );
}

/// Where the counts every reader has made are read from.
abstract class CrowdStore {
  /// The cards of [shard] (a subject, the part of a card's id before its
  /// first dash) by id; empty when there are none yet.
  Future<Map<String, CrowdStats>> shard(String shard);
}

/// The server's: explore/crowd-{shard}, which every signed-in phone reads.
class FirestoreCrowdStore implements CrowdStore {
  FirestoreCrowdStore([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  @override
  Future<Map<String, CrowdStats>> shard(String shard) async {
    final DocumentSnapshot<Map<String, dynamic>> snap = await _db
        .collection('explore')
        .doc('crowd-$shard')
        .get();
    final Object? cards = snap.data()?['cards'];
    return parseCards(cards);
  }
}

/// A document's `cards`, read.
Map<String, CrowdStats> parseCards(Object? cards) => {
  if (cards is Map)
    for (final MapEntry<Object?, Object?> e in cards.entries)
      if (e.key is String)
        if (CrowdStats.fromServer(e.value) case final CrowdStats s)
          e.key as String: s,
};

/// Counts kept in memory: for the tests and the camera.
class MemoryCrowdStore implements CrowdStore {
  MemoryCrowdStore([Map<String, CrowdStats>? cards]) : cards = cards ?? {};
  final Map<String, CrowdStats> cards;
  final List<String> asked = [];

  @override
  Future<Map<String, CrowdStats>> shard(String shard) async {
    asked.add(shard);
    return {
      for (final MapEntry<String, CrowdStats> e in cards.entries)
        if (crowdShardOf(e.key) == shard) e.key: e.value,
    };
  }
}

/// The shard a card's counts are kept in: the part of its id before the
/// first dash (functions/src/scorecard.ts, shardOf).
String crowdShardOf(String id) {
  final int dash = id.indexOf('-');
  return dash < 0 ? id : id.substring(0, dash);
}

/// What the server can change about the crowd on the cards, without a
/// release (docs/REMOTE.md).
class CrowdKnobs {
  CrowdKnobs._();

  /// How readers answered, on the back of a card once it is answered.
  static const RemoteFlag cards = RemoteFlag('crowd.cards', fallback: true);

  /// How today's players did, on the day's challenge: the result's lines,
  /// question by question, and the cards read back after it.
  static const RemoteFlag daily = RemoteFlag('crowd.daily', fallback: true);

  /// The kinds of card it is shown on: picks of an option, numbers, and
  /// debates (which side readers took).
  static const RemoteFlag picks = RemoteFlag('crowd.picks', fallback: true);
  static const RemoteFlag numbers = RemoteFlag('crowd.numbers', fallback: true);
  static const RemoteFlag sides = RemoteFlag('crowd.sides', fallback: true);

  /// Under this many answers a card says it is too few to compare. The
  /// server publishes nothing but the count under ten (CROWD_FLOOR), so
  /// ten is as low as it goes.
  static const RemoteNumber minAnswers = RemoteNumber(
    'crowd.minAnswers',
    fallback: 30,
    min: 10,
    max: 100000,
  );

  /// Under this many players today, the day's challenge says it is too
  /// few to set a score among, or a card's answers among.
  static const RemoteNumber dailyMin = RemoteNumber(
    'crowd.dailyMin',
    fallback: 5,
    min: 3,
    max: 100000,
  );

  /// Whether the line under the verdict and the panel behind it say "too
  /// few to compare" on a card under the line, rather than nothing.
  static const RemoteFlag few = RemoteFlag('crowd.few', fallback: true);
}

/// The kind of card, as far as the crowd goes.
enum CrowdKind { pick, number, side }

/// [pill]'s kind, or null for a card the crowd says nothing on: one that
/// asks nothing, or a page that marks its own.
CrowdKind? crowdKindOf(Pill pill) => switch (pill.challenge) {
  PickOne() => CrowdKind.pick,
  TypeNumber() || Estimate() => CrowdKind.number,
  TakeASide() => CrowdKind.side,
  NoChallenge() || PageJudged() => null,
};

/// The counts behind the cards, for every back that is turned.
class CardCrowd extends ChangeNotifier {
  CardCrowd({this.storeOverride, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static CardCrowd instance = CardCrowd();

  @visibleForTesting
  static void useForTest(CardCrowd value) => instance = value;

  final CrowdStore? storeOverride;
  final DateTime Function() _clock;

  /// Who is reading, for the switches' audiences: AppState says, once it
  /// is up.
  RemoteContext Function()? reader;

  RemoteContext get _here =>
      reader?.call() ??
      RemoteContext(
        platform: Remote.platform,
        build: Remote.build,
        language: 'en',
        plus: false,
        daysSinceInstall: 0,
        now: _clock(),
      );

  CrowdStore? get _store {
    if (storeOverride != null) return storeOverride;
    if (!Cloud.ready || FirebaseAuth.instance.currentUser == null) return null;
    return FirestoreCrowdStore();
  }

  /// How long a subject's counts stand before they are read again: they
  /// change once a day.
  static const Duration fresh = Duration(hours: 1);

  final Map<String, Map<String, CrowdStats>> _shards = {};
  final Map<String, DateTime> _readAt = {};
  final Map<String, Future<void>> _reading = {};

  /// Today's players', by card, put by the day's challenge.
  final Map<String, CrowdStats> _today = {};
  String? _todayDay;

  String get _day {
    final DateTime now = _clock();
    return '${now.year}-${now.month}-${now.day}';
  }

  /// How today's players answered [pillId], from the day's challenge.
  void putToday(String pillId, CrowdStats stats) {
    if (_todayDay != _day) {
      _today.clear();
      _todayDay = _day;
    }
    _today[pillId] = stats;
    notifyListeners();
  }

  /// Whether the crowd is shown on [pill] at all: the switch for its
  /// scope, and the one for its kind.
  bool shows(Pill pill, {CrowdScope scope = CrowdScope.readers}) {
    final CrowdKind? kind = crowdKindOf(pill);
    if (kind == null) return false;
    final RemoteContext here = _here;
    final bool on = scope == CrowdScope.today
        ? CrowdKnobs.daily.on(here)
        : CrowdKnobs.cards.on(here);
    if (!on) return false;
    return switch (kind) {
      CrowdKind.pick => CrowdKnobs.picks.on(here),
      CrowdKind.number => CrowdKnobs.numbers.on(here),
      CrowdKind.side => CrowdKnobs.sides.on(here),
    };
  }

  /// Whether the day's challenge shows how today's players answered each
  /// card (`crowd.daily`).
  bool get dailyOn => CrowdKnobs.daily.on(_here);

  /// The fewest answers a card's breakdown is shown from, for [scope].
  int least(CrowdScope scope) => scope == CrowdScope.today
      ? CrowdKnobs.dailyMin.value
      : CrowdKnobs.minAnswers.value;

  /// Whether "too few to compare" is said.
  bool get saysFew => CrowdKnobs.few.on(_here);

  /// What is known of [pill]: today's players first, then every reader;
  /// with the count of the lists Explore already reads for a card whose
  /// subject has not been read. Null when nothing is.
  CrowdStats? of(Pill pill) {
    if (_todayDay == _day) {
      final CrowdStats? today = _today[pill.id];
      if (today != null && shows(pill, scope: CrowdScope.today)) return today;
    }
    if (!shows(pill)) return null;
    final CrowdStats? kept = _shards[crowdShardOf(pill.id)]?[pill.id];
    if (kept != null) return kept;
    // What Explore's own document carries (functions/src/index.ts): how
    // many first answers, and how many right, on cards enough answered.
    final c = Served.instance.lastExplore?.crowd[pill.id];
    if (c != null && c.answers > 0) {
      return CrowdStats(n: c.answers, right: c.right);
    }
    return null;
  }

  /// Reads [pill]'s subject, if it has not been lately. Never throws.
  Future<void> want(Pill pill) {
    if (crowdKindOf(pill) == null) return Future<void>.value();
    final String shard = crowdShardOf(pill.id);
    final DateTime? at = _readAt[shard];
    if (at != null && _clock().difference(at) < fresh) {
      return Future<void>.value();
    }
    final CrowdStore? store = _store;
    if (store == null) return Future<void>.value();
    return _reading[shard] ??= () async {
      try {
        _shards[shard] = await store.shard(shard);
        _readAt[shard] = _clock();
        notifyListeners();
      } catch (error) {
        // Tried again in five minutes, not at every redraw.
        _readAt[shard] = _clock().subtract(fresh - const Duration(minutes: 5));
        debugPrint('Could not read how readers answered $shard: $error');
      } finally {
        _reading.remove(shard);
      }
    }();
  }

  /// Puts [cards] in place of a subject's, for the tests and the camera.
  @visibleForTesting
  void seed(Map<String, CrowdStats> cards) {
    for (final MapEntry<String, CrowdStats> e in cards.entries) {
      final String shard = crowdShardOf(e.key);
      (_shards[shard] ??= {})[e.key] = e.value;
      _readAt[shard] = _clock();
    }
    notifyListeners();
  }
}
