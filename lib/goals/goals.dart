/// Paths with a goal, from the server (`goals`, remote/goals.json): what the
/// reader will be able to do, questions before, a few steps, and new
/// questions after, so the change can be seen.
///
/// They are not the mini-courses (lib/explore/blocks/core/paths_block.dart):
/// those are ten cards of one theme, to browse a subject. A goal is put
/// together by hand, across subjects, and ends with a before and after.
library;

import 'package:flutter/material.dart';

import '../courses/cover.dart' show svgPath;
import '../data/pill_bank.dart';
import '../data/topics.dart';
import '../models/pill.dart';
import '../remote/knobs.dart';
import '../remote/remote.dart';
import '../remote/remote_screens.dart' show remoteText;
import '../state/app_state.dart';
import 'goal_progress.dart';

/// How many paths a reader on the free plan goes through whole, the first
/// ones they begin. Of any other they answer the questions before.
const RemoteNumber kGoalsFree = RemoteNumber(
  'goals.free',
  fallback: 1,
  min: 0,
  max: 20,
);

/// How many questions are asked before and after.
const RemoteNumber kGoalsAsks = RemoteNumber(
  'goals.asks',
  fallback: 3,
  min: 2,
  max: 5,
);

/// How tall a path's tile is on Explore, in points.
const RemoteNumber kGoalsTall = RemoteNumber(
  'goals.tall',
  fallback: 216,
  min: 150,
  max: 320,
);

class GoalStep {
  const GoalStep({required this.title, required this.line, required this.cards});

  final Object? title;
  final Object? line;
  final List<Pill> cards;
}

/// A goal's drawing: shapes on a grid of their own.
class GoalArt {
  const GoalArt(this.size, this.tilt, this.shapes);

  final Size size;

  /// Degrees.
  final double tilt;

  /// Each with its fill; null, the ink; transparent, the goal's own ground.
  final List<(Path, Color?)> shapes;
}

class GoalPath {
  const GoalPath({
    required this.id,
    required this.topicKey,
    required this.color,
    required this.before,
    required this.steps,
    required this.after,
    required this.json,
    this.art,
  });

  final String id;
  final String topicKey;
  final Color color;
  final List<Pill> before;
  final List<GoalStep> steps;
  final List<Pill> after;
  final GoalArt? art;
  final Map<Object?, Object?> json;

  Color get ink => color.computeLuminance() > 0.34
      ? const Color(0xFF10100C)
      : Colors.white;

  String title(String language) => remoteText(json['title'], language) ?? '';
  String can(String language) => remoteText(json['can'], language) ?? '';
  String done(String language) => remoteText(json['done'], language) ?? '';
  String doneLine(String language) =>
      remoteText(json['doneLine'], language) ?? '';
}

Object? _from;
List<Pill>? _bank;
List<GoalPath> _goals = const [];

/// The goals in force, in the server's order. One this build cannot show
/// whole (a card it does not have, a step with none) is left out.
List<GoalPath> get kGoals {
  final Object? part = Remote.config['goals'];
  if (identical(part, _from) && identical(_bank, PillBank.live)) return _goals;
  _from = part;
  _bank = PillBank.live;
  final Object? list = part is Map ? part['goals'] : null;
  return _goals = [
    if (list is List)
      for (final Object? g in list)
        if (g is Map) ?_read(g),
  ];
}

GoalPath? _read(Map<Object?, Object?> g) {
  try {
    if (g['off'] == true) return null;
    final String id = g['id']! as String;
    final String topic = g['topic']! as String;
    final TopicStyle? style = kTopics[topic];
    if (style == null || remoteText(g['title'], 'en') == null) return null;
    List<Pill> cards(Object? ids) => [
      if (ids is List)
        for (final Object? i in ids)
          if (i is String) ?PillBank.byId(i),
    ];
    final List<Pill> before = _graded(cards(g['before']));
    final List<Pill> after = _graded(cards(g['after']));
    final List<GoalStep> steps = [
      for (final Object? s in g['steps']! as List)
        if (s is Map)
          GoalStep(
            title: s['title'],
            line: s['line'],
            cards: cards(s['cards']),
          ),
    ];
    if (before.length < 2 || after.length < 2 || steps.isEmpty) return null;
    if (steps.any((s) => s.cards.isEmpty)) return null;
    return GoalPath(
      id: id,
      topicKey: topic,
      color: _color(g['color']) ?? style.color,
      before: before,
      steps: steps,
      after: after,
      art: _art(g['art']),
      json: g,
    );
  } catch (_) {
    return null;
  }
}

List<Pill> _graded(List<Pill> cards) => [
  for (final Pill p in cards)
    if (p.isGraded) p,
];

Color? _color(Object? raw) {
  if (raw is! String || raw.length != 7 || !raw.startsWith('#')) return null;
  final int? v = int.tryParse(raw.substring(1), radix: 16);
  return v == null ? null : Color(0xFF000000 | v);
}

GoalArt? _art(Object? raw) {
  if (raw is! Map) return null;
  try {
    return GoalArt(
      Size((raw['w']! as num).toDouble(), (raw['h']! as num).toDouble()),
      (raw['tilt'] as num? ?? 0).toDouble(),
      [
        for (final Object? p in raw['paths']! as List)
          if (p is Map)
            (
              svgPath(p['d']! as String),
              p['fill'] == 'ground' ? Colors.transparent : _color(p['fill']),
            ),
      ],
    );
  } catch (_) {
    // A drawing this build cannot read: the goal goes without.
    return null;
  }
}

/// The goals to show, of subject [topicKey] when there is one: the ones
/// under way first, then the ones not begun, the ones reached last.
List<GoalPath> goalsFor({String? topicKey}) {
  int rank(GoalPath g) {
    final GoalStand s = GoalProgress.instance.of(g.id);
    return s.reached
        ? 2
        : s.begun
        ? 0
        : 1;
  }

  final List<GoalPath> out = [
    for (final GoalPath g in kGoals)
      if (topicKey == null || g.topicKey == topicKey) g,
  ];
  return [
    for (int r = 0; r < 3; r++)
      for (final GoalPath g in out)
        if (rank(g) == r) g,
  ];
}

/// Whether [goal]'s steps are open to this reader: every one on Astute+;
/// on the free plan the first [kGoalsFree] begun.
bool goalOpen(AppState app, GoalPath goal) {
  if (app.isPlus) return true;
  final List<String> begun = GoalProgress.instance.begun;
  final int at = begun.indexOf(goal.id);
  return (at < 0 ? begun.length : at) < kGoalsFree.value;
}

/// The questions to ask from [pool]: the ones neither this path nor the
/// reader's days have shown first, so an answer remembered is not taken for
/// something learnt.
List<Pill> asksFrom(List<Pill> pool, GoalStand stand, AppState app) {
  final List<Pill> met = [], seen = [], fresh = [];
  for (final Pill p in pool) {
    (stand.met.contains(p.id)
            ? met
            : app.seenIds.contains(p.id) || app.answerFor(p.id) != null
            ? seen
            : fresh)
        .add(p);
  }
  return [...fresh, ...seen, ...met].take(kGoalsAsks.value).toList();
}
