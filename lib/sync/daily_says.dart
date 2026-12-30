import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../cloud.dart';
import '../remote/knobs.dart';
import 'served.dart' show kFunctionsRegion;

/// Whether the things of the day the reader answers (Explore: a claim to stand
/// on, a number to guess, a question with a few answers) show what everybody
/// else said once the reader has.
const RemoteFlag kDailyOthers = RemoteFlag('daily.others', fallback: true);

/// How many others must have said before their part is told; under it the
/// card says the reader is among the first.
const RemoteNumber kDailyOthersMin = RemoteNumber(
  'daily.othersMin',
  fallback: 5,
  min: 1,
  max: 1000,
);

/// Every how many seconds a card that has told the others asks again, while
/// it is being looked at, so that they come in as they answer; 0 never.
const RemoteNumber kDailyLive = RemoteNumber(
  'daily.live',
  fallback: 20,
  min: 0,
  max: 600,
);

/// What everybody said on one thing of the day, as the server counts it
/// (functions/src/says.ts): how many at each place, 0 at one end of a line
/// and 100 at the other, or the answers of a question from 0, and nothing
/// about who.
@immutable
class SayCounts {
  const SayCounts(this.at);

  static const SayCounts none = SayCounts({});

  /// How many stand at each place; places nobody is at are not there.
  final Map<int, int> at;

  int get n => at.values.fold(0, (a, b) => a + b);

  /// The counts as the server writes them, or a document of `daily/`; null
  /// when they are not counts.
  static SayCounts? parse(Object? raw) {
    if (raw is! Map) return null;
    final Object? places = raw['at'];
    if (places is! Map) return null;
    final Map<int, int> at = {};
    for (final MapEntry<Object?, Object?> e in places.entries) {
      final int? place = int.tryParse('${e.key}');
      final Object? many = e.value;
      if (place == null || place < 0 || place > 100) continue;
      if (many is! num || many <= 0) continue;
      at[place] = many.round();
    }
    return SayCounts(at);
  }

  /// These without the one at [place]: the others, to whoever is there.
  SayCounts without(int place) {
    final int here = at[place] ?? 0;
    if (here == 0) return this;
    return SayCounts({
      for (final MapEntry(:key, :value) in at.entries)
        if (key != place) key: value else if (here > 1) key: here - 1,
    });
  }

  /// These with one more at [place].
  SayCounts plus(int place) => SayCounts({...at, place: (at[place] ?? 0) + 1});

  /// The part of them, 0 to 1, at the places [where] is true of.
  double share(bool Function(int place) where) {
    final int all = n;
    if (all == 0) return 0;
    int some = 0;
    at.forEach((place, many) {
      if (where(place)) some += many;
    });
    return some / all;
  }

  @override
  bool operator ==(Object other) =>
      other is SayCounts && mapEquals(other.at, at);

  @override
  int get hashCode => Object.hashAllUnordered(
    at.entries.map((e) => Object.hash(e.key, e.value)),
  );
}

/// Where what is said is counted.
abstract class SaysStore {
  /// What everybody said on [key] so far; [SayCounts.none] when nobody has.
  Future<SayCounts?> of(String key);

  /// Counts the reader at [at] on [kind] and [id], once; the counts after it.
  Future<SayCounts?> say(String kind, String id, int at);
}

/// The server's: said through `sayDaily`, read from `daily/{key}`.
class FirebaseSaysStore implements SaysStore {
  FirebaseSaysStore([FirebaseFirestore? firestore, FirebaseFunctions? fn])
    : _db = firestore ?? FirebaseFirestore.instance,
      _fn = fn ?? FirebaseFunctions.instanceFor(region: kFunctionsRegion);

  final FirebaseFirestore _db;
  final FirebaseFunctions _fn;

  static const Duration wait = Duration(seconds: 10);

  @override
  Future<SayCounts?> of(String key) async {
    final DocumentSnapshot<Map<String, dynamic>> kept = await _db
        .collection('daily')
        .doc(key)
        .get()
        .timeout(wait);
    return kept.exists ? SayCounts.parse(kept.data()) : SayCounts.none;
  }

  @override
  Future<SayCounts?> say(String kind, String id, int at) async {
    final HttpsCallableResult<Object?> result = await _fn
        .httpsCallable('sayDaily', options: HttpsCallableOptions(timeout: wait))
        .call<Object?>({'kind': kind, 'id': id, 'at': at});
    final Object? data = result.data;
    return SayCounts.parse(data is Map ? data['counts'] : null);
  }
}

/// Counts kept in memory, for tests and the camera.
class MemorySaysStore implements SaysStore {
  MemorySaysStore([Map<String, SayCounts>? counts]) : counts = counts ?? {};

  final Map<String, SayCounts> counts;
  final Map<String, int> _mine = {};

  /// What was sent, for a test to read.
  final List<(String, int)> said = [];

  /// Whether the server cannot be reached.
  bool failing = false;

  @override
  Future<SayCounts?> of(String key) async {
    if (failing) throw StateError('unavailable');
    return counts[key] ?? SayCounts.none;
  }

  @override
  Future<SayCounts?> say(String kind, String id, int at) async {
    if (failing) throw StateError('unavailable');
    final String key = DailySays.keyOf(kind, id);
    said.add((key, at));
    SayCounts now = counts[key] ?? SayCounts.none;
    if (_mine[key] case final int was) now = now.without(was);
    _mine[key] = at;
    return counts[key] = now.plus(at);
  }
}

/// What everybody said on the things of the day, asked for before it is needed
/// so it is there the moment the reader confirms, and what the reader said,
/// sent once and again at the next run if it could not go.
class DailySays {
  DailySays._();

  /// The name a thing's counts are kept under: the server's sayKey, character
  /// for character.
  static String keyOf(String kind, String id) => '$kind~$id';

  static SaysStore? _override;
  static bool _overridden = false;

  /// A store in place of the server's, for tests and the camera; null for
  /// none at all. [on] false goes back to the server's.
  @visibleForTesting
  static void useForTest(SaysStore? store, {bool on = true}) {
    _override = store;
    _overridden = on;
    _known.clear();
    _asked.clear();
    _unsent = null;
    _counted = null;
  }

  /// The store, or null when there is none to count in.
  static SaysStore? get store {
    if (_overridden) return _override;
    if (!Cloud.ready) return null;
    if (FirebaseAuth.instance.currentUser == null) return null;
    return FirebaseSaysStore();
  }

  /// Told whenever counts have come in.
  static Listenable get revision => _revision;
  static final _Told _revision = _Told();

  static final Map<String, SayCounts> _known = {};
  static final Set<String> _asked = {};

  /// What everybody else said on [key], the reader left out once they are
  /// counted; null while it is not known.
  static SayCounts? others(String key) {
    final SayCounts? all = _known[key];
    final int? me = _counted?[key];
    return me == null ? all : all?.without(me);
  }

  /// Asks for what was said on [kind] and [id], once a run. [me] is where the
  /// reader stands if they have said already, in another run: said before
  /// anybody counted, it is counted now.
  static Future<void> want(String kind, String id, {int? me}) async {
    final SaysStore? s = store;
    final String key = keyOf(kind, id);
    if (s == null || !_asked.add(key)) return;
    await _load();
    if (me != null && !_counted!.containsKey(key)) {
      return say(kind, id, _unsent![key] ?? me);
    }
    try {
      final SayCounts? counts = await s.of(key);
      // What the reader's own answer came back with is newer.
      if (counts != null && !_known.containsKey(key)) _take(key, counts);
    } catch (_) {
      // Not known: asked again when the card is next built, or with the
      // reader's answer.
      _asked.remove(key);
    }
  }

  /// Asks again, for a card that is being looked at while others answer.
  static Future<void> again(String key) async {
    final SaysStore? s = store;
    if (s == null || !_known.containsKey(key)) return;
    try {
      final SayCounts? counts = await s.of(key);
      if (counts != null) _take(key, counts);
    } catch (_) {
      // As it was.
    }
  }

  static void _take(String key, SayCounts counts) {
    if (_known[key] == counts) return;
    _known[key] = counts;
    _revision.tell();
  }

  /// Has the reader counted at [at] on [kind] and [id]. Never throws: an
  /// answer that cannot go is kept, and goes at the next run.
  static Future<void> say(String kind, String id, int at) async {
    await _load();
    final String key = keyOf(kind, id);
    _asked.add(key);
    _unsent![key] = at;
    await _keep();
    await _send(key, kind, id, at);
  }

  /// Sends what could not go before: at most a handful a run.
  static Future<void> resend() async {
    if (store == null) return;
    await _load();
    for (final MapEntry(:key, value: int at) in [..._unsent!.entries].take(8)) {
      final int cut = key.indexOf('~');
      if (cut > 0) {
        await _send(key, key.substring(0, cut), key.substring(cut + 1), at);
      }
    }
  }

  static Future<void> _send(String key, String kind, String id, int at) async {
    final SaysStore? s = store;
    if (s == null) return;
    try {
      final SayCounts? counts = await s.say(kind, id, at);
      _counted![key] = at;
      if (_unsent![key] == at) _unsent!.remove(key);
      if (counts != null) _take(key, counts);
    } on FirebaseFunctionsException catch (e) {
      // Nothing asked by that name any more: never to be counted.
      if (e.code == 'invalid-argument') _unsent!.remove(key);
    } catch (_) {
      // Kept for the next run.
    }
    await _keep();
  }

  static const String _name = 'daily.says';
  static const int _most = 200;

  /// What the reader said that has not gone yet, and what the server has
  /// counted, by key.
  static Map<String, int>? _unsent;
  static Map<String, int>? _counted;

  static Future<void> _load() async {
    if (_unsent != null) return;
    Object? raw;
    try {
      final SharedPreferences kept = await SharedPreferences.getInstance();
      raw = jsonDecode(kept.getString(_name) ?? '{}');
    } catch (_) {
      // Nothing kept, or nothing readable.
    }
    Map<String, int> read(String name) {
      final Object? all = raw is Map ? raw[name] : null;
      return {
        if (all is Map)
          for (final MapEntry(:key, :value) in all.entries)
            if (key is String && value is int) key: value,
      };
    }

    _unsent ??= read('unsent');
    _counted ??= read('counted');
  }

  static Future<void> _keep() async {
    for (final Map<String, int> all in [_unsent!, _counted!]) {
      while (all.length > _most) {
        all.remove(all.keys.first);
      }
    }
    try {
      final SharedPreferences kept = await SharedPreferences.getInstance();
      await kept.setString(
        _name,
        jsonEncode({'unsent': _unsent, 'counted': _counted}),
      );
    } catch (_) {
      // Kept for this run alone.
    }
  }
}

class _Told extends ChangeNotifier {
  void tell() => notifyListeners();
}
