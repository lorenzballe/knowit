/// Courses with a goal, from the server (`goals`, remote/goals.json): what
/// the reader will be able to do, and the few things to do that make it up,
/// one a step.
///
/// Each step is one rule to use in real life. It opens on the question the
/// reader answered before starting, shows why through a few cards of the
/// bank, says the rule, and has it tried at once. The same rule is asked
/// again at the end and a week later, each time in a case not seen, so what
/// was learnt is known rule by rule, not guessed from a score.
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

/// How many days after a course is proven it asks once more.
const RemoteNumber kGoalsLater = RemoteNumber(
  'goals.later',
  fallback: 7,
  min: 1,
  max: 60,
);

/// A question written for a course: a case, and one right option.
class GoalAsk {
  const GoalAsk({
    required this.question,
    required this.options,
    required this.answer,
    required this.why,
  });

  final Object? question;
  final List<Object?> options;
  final int answer;
  final Object? why;
}

class GoalStep {
  const GoalStep({
    required this.title,
    required this.line,
    required this.rule,
    required this.use,
    required this.open,
    required this.cards,
    required this.practice,
    required this.prove,
    required this.later,
    this.art,
  });

  final Object? title;
  final Object? line;

  /// What to take away, in one sentence, and when to use it.
  final Object? rule;
  final Object? use;

  /// Asked before the course, and answered as its step opens.
  final GoalAsk open;
  final List<Pill> cards;

  /// Tried straight after the rule.
  final GoalAsk practice;

  /// Asked at the end: another one each time the reader tries again.
  final List<GoalAsk> prove;

  /// Asked some days later.
  final GoalAsk later;
  final GoalArt? art;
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
    required this.steps,
    required this.json,
    this.art,
  });

  final String id;
  final String topicKey;
  final Color color;
  final List<GoalStep> steps;
  final GoalArt? art;
  final Map<Object?, Object?> json;

  Color get ink =>
      color.computeLuminance() > 0.34 ? const Color(0xFF10100C) : Colors.white;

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

/// The themes in ten cards that hold up best as courses, best first: the
/// ones Explore's shelf offers, and the head of the page of all of them.
/// The server's (`themes` in remote/goals.json), else these.
List<String> get kBestThemes {
  final Object? part = Remote.config['goals'];
  final Object? list = part is Map ? part['themes'] : null;
  return list is List ? list.whereType<String>().toList() : _kBestThemes;
}

const List<String> _kBestThemes = [
  'psychology.other_people',
  'science.physics',
  'history.decisions_that_changed_history',
  'medicine.public_health',
  'nature.systems_thinking',
  'technology.where_things_come_from',
  'maths.shapes',
  'space.think_at_scale',
  'life.decisions',
  'nature.oceans',
  'science.materials',
  'history.everyday_life',
  'human_body.your_body_your_choices',
  'space.stars_and_light',
  'technology.old_machines',
  'science.cold_and_heat',
  'nature.weather',
  'history.learn_from_the_past',
];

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
    final List<GoalStep> steps = [
      for (final Object? s in g['steps']! as List)
        GoalStep(
          title: (s! as Map)['title'],
          line: (s as Map)['line'],
          rule: s['rule'],
          use: s['use'],
          open: _ask(s['open']),
          cards: cards(s['cards']),
          practice: _ask(s['try']),
          prove: [for (final Object? a in s['prove']! as List) _ask(a)],
          later: _ask(s['later']),
          art: _art(s['art']),
        ),
    ];
    if (steps.isEmpty) return null;
    if (steps.any((s) => s.cards.isEmpty || s.prove.isEmpty)) return null;
    return GoalPath(
      id: id,
      topicKey: topic,
      color: _color(g['color']) ?? style.color,
      steps: steps,
      art: _art(g['art']),
      json: g,
    );
  } catch (_) {
    return null;
  }
}

/// Throws where it cannot be asked: the course is then left out.
GoalAsk _ask(Object? raw) {
  final Map<Object?, Object?> a = raw! as Map<Object?, Object?>;
  final List<Object?> options = a['options']! as List;
  final int answer = a['answer']! as int;
  if (options.length < 2 || answer < 0 || answer >= options.length) {
    throw const FormatException('a question with no right option');
  }
  if ([a['q'], a['why'], ...options].any((w) => remoteText(w, 'en') == null)) {
    throw const FormatException('a question with no words');
  }
  return GoalAsk(
    question: a['q'],
    options: options,
    answer: answer,
    why: a['why'],
  );
}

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
    final DateTime? later = laterOn(g);
    if (later != null && !DateTime.now().isBefore(later)) return 0;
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

/// The day [goal] asks once more; null while it is not proven, or once it
/// has asked.
DateTime? laterOn(GoalPath goal) {
  final GoalStand s = GoalProgress.instance.of(goal.id);
  final DateTime? on = s.provedOn;
  if (on == null || s.kept != null) return null;
  return DateTime(on.year, on.month, on.day + kGoalsLater.value);
}
