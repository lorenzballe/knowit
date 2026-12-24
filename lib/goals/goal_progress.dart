/// How far the reader is in each path with a goal, kept on the phone.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One course as this reader has gone through it. Its steps each teach one
/// thing to do, and the same thing is asked before, after and a week later,
/// each time in a case not seen: what changed is known step by step.
@immutable
class GoalStand {
  const GoalStand({
    this.first = const [],
    this.steps = const {},
    this.proven = const {},
    this.tries = 0,
    this.provedOn,
    this.kept,
  });

  /// The option chosen in each opening question, by step; empty, not asked.
  final List<int> first;

  /// The steps gone through, by index.
  final Set<int> steps;

  /// The steps whose new question was answered right.
  final Set<int> proven;

  /// How many times the reader has tried to prove it.
  final int tries;

  /// The day every step was proven: the check a week later counts from it.
  final DateTime? provedOn;

  /// The steps still known at that check; null, not asked yet.
  final Set<int>? kept;

  bool get begun => first.isNotEmpty;
  bool get reached => provedOn != null;

  GoalStand copyWith({
    List<int>? first,
    Set<int>? steps,
    Set<int>? proven,
    int? tries,
    DateTime? provedOn,
    Set<int>? kept,
  }) => GoalStand(
    first: first ?? this.first,
    steps: steps ?? this.steps,
    proven: proven ?? this.proven,
    tries: tries ?? this.tries,
    provedOn: provedOn ?? this.provedOn,
    kept: kept ?? this.kept,
  );

  Map<String, Object?> toJson() => {
    'first': first,
    'steps': steps.toList(),
    'proven': proven.toList(),
    'tries': tries,
    'on': provedOn?.toIso8601String(),
    'kept': kept?.toList(),
  };

  static GoalStand fromJson(Map<String, dynamic> j) {
    List<int> ints(Object? v) => [
      for (final Object? i in v as List? ?? const []) i! as int,
    ];
    return GoalStand(
      first: ints(j['first']),
      steps: ints(j['steps']).toSet(),
      proven: ints(j['proven']).toSet(),
      tries: j['tries'] as int? ?? 0,
      provedOn: DateTime.tryParse(j['on'] as String? ?? ''),
      kept: j['kept'] == null ? null : ints(j['kept']).toSet(),
    );
  }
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
