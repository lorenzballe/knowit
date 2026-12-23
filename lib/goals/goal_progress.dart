/// How far the reader is in each path with a goal, kept on the phone.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One path as this reader has gone through it.
@immutable
class GoalStand {
  const GoalStand({
    this.before,
    this.beforeOf = 0,
    this.after,
    this.afterOf = 0,
    this.steps = const {},
    this.met = const {},
  });

  /// Right answers before the steps, of how many asked; null, not asked yet.
  final int? before;
  final int beforeOf;

  /// The same after them, the last time the reader tried.
  final int? after;
  final int afterOf;

  /// The steps gone through, by index.
  final Set<int> steps;

  /// The questions this path has asked, so a second try asks new ones.
  final Set<String> met;

  bool get begun => before != null;

  /// Reached: every new question right, or more of them than before.
  bool get reached {
    final int? now = after;
    if (now == null || afterOf == 0) return false;
    return now == afterOf || now * beforeOf > (before ?? 0) * afterOf;
  }

  GoalStand copyWith({
    int? before,
    int? beforeOf,
    int? after,
    int? afterOf,
    Set<int>? steps,
    Set<String>? met,
  }) => GoalStand(
    before: before ?? this.before,
    beforeOf: beforeOf ?? this.beforeOf,
    after: after ?? this.after,
    afterOf: afterOf ?? this.afterOf,
    steps: steps ?? this.steps,
    met: met ?? this.met,
  );

  Map<String, Object?> toJson() => {
    'before': before,
    'beforeOf': beforeOf,
    'after': after,
    'afterOf': afterOf,
    'steps': steps.toList(),
    'met': met.toList(),
  };

  static GoalStand fromJson(Map<String, dynamic> j) => GoalStand(
    before: j['before'] as int?,
    beforeOf: j['beforeOf'] as int? ?? 0,
    after: j['after'] as int?,
    afterOf: j['afterOf'] as int? ?? 0,
    steps: {for (final Object? s in j['steps'] as List? ?? const []) s! as int},
    met: {for (final Object? s in j['met'] as List? ?? const []) s! as String},
  );
}

class GoalProgress extends ChangeNotifier {
  GoalProgress._();

  static final GoalProgress instance = GoalProgress._();

  static const String _key = 'knowit.goals';

  /// By goal, in the order they were begun.
  final Map<String, GoalStand> _stands = {};
  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString(_key);
      if (raw == null) return;
      final Map<String, dynamic> all = jsonDecode(raw) as Map<String, dynamic>;
      for (final MapEntry<String, dynamic> e in all.entries) {
        _stands[e.key] = GoalStand.fromJson(e.value as Map<String, dynamic>);
      }
      notifyListeners();
    } catch (_) {
      // Written by another version, or damaged: the paths start afresh.
    }
  }

  GoalStand of(String id) => _stands[id] ?? const GoalStand();

  /// The goals begun, the first begun first.
  List<String> get begun => [
    for (final e in _stands.entries)
      if (e.value.begun) e.key,
  ];

  Future<void> put(String id, GoalStand stand) async {
    _stands[id] = stand;
    notifyListeners();
    await _save();
  }

  Future<void> forget() async {
    if (_stands.isEmpty) return;
    _stands.clear();
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode({for (final e in _stands.entries) e.key: e.value.toJson()}),
      );
    } catch (_) {}
  }

  @visibleForTesting
  void resetForTests([Map<String, GoalStand> stands = const {}]) {
    _loaded = true;
    _stands
      ..clear()
      ..addAll(stands);
    notifyListeners();
  }
}
