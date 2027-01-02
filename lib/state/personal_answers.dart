import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../analytics.dart';
import '../data/goals.dart';
import '../screens/mix_screen.dart' show kMixSubjects;
import 'app_state.dart';
import 'reminder_times.dart';

/// Why the reader wants to learn: the first run's first question. Instead of
/// scrolling ([social]) is asked by the new start only (lib/start/).
enum LearnWhy { work, curiosity, impress, social }

/// What usually stops the reader: asked by the new start, which answers each
/// on the spot (lib/start/start_rhythm.dart), and kept for what is offered
/// to them after it: the order of what Astute+ opens, and which of the first
/// days' windows comes when.
enum Brake { time, where, stop, forget }

/// When the reader usually reads: the reminder's default time.
enum ReadWhen { morning, lunch, evening }

/// How the reader found the app: asked by the new start, for the owner to
/// know where readers come from. Nothing in the app changes with it.
enum FoundBy { friend, video, store, search, press, elsewhere }

/// The streak goals offered, seven picked to begin with.
const List<int> kStreakGoals = [3, 7, 14, 30];
const int kDefaultStreakGoal = 7;

/// The minutes a day offered.
const List<int> kDailyMinutes = [2, 5, 10];

/// The first run's few questions that change the app, kept on the phone:
/// why (the subjects leaned to, and the paywall's headline), how long a day
/// (said back in the copy: the deck stays five), when (the reminder's
/// default time) and the days-in-a-row goal (the streak's moment).
class PersonalAnswers {
  const PersonalAnswers({
    this.why,
    this.minutes,
    this.when,
    this.goal,
    this.brake,
    this.found,
  });

  final LearnWhy? why;
  final int? minutes;
  final ReadWhen? when;
  final int? goal;
  final Brake? brake;
  final FoundBy? found;

  static const _kWhy = 'knowit.personal.why';
  static const _kMinutes = 'knowit.personal.minutes';
  static const _kWhen = 'knowit.personal.when';
  static const _kGoal = 'knowit.personal.goal';
  static const _kBrake = 'knowit.personal.brake';
  static const _kFound = 'knowit.personal.found';

  /// The answers as last read or kept: what the paywall and the streak
  /// read, synchronously.
  static PersonalAnswers current = const PersonalAnswers();

  /// Whether the questions have been answered on this phone.
  bool get answered => goal != null;

  /// The reminder time [when] stands for.
  static String timeOf(ReadWhen when) =>
      reminderTimes()[switch (when) {
        ReadWhen.morning => 0,
        ReadWhen.lunch => 1,
        ReadWhen.evening => 2,
      }];

  /// The areas of life (lib/data/goals.dart) each reason stands for, while
  /// the reader has picked none of their own (AppState.aims): learning for
  /// work is business, and the day's decisions; to have something to say,
  /// people, and the news. Curiosity takes no area: every one in turn.
  static List<Goal> goalsOf(LearnWhy? why) => switch (why) {
    LearnWhy.work => const [Goal.business, Goal.decide],
    LearnWhy.impress => const [Goal.people, Goal.news],
    // Instead of scrolling: the five as they are, nothing more in particular.
    LearnWhy.curiosity || LearnWhy.social || null => const [],
  };

  /// The subjects each reason leans to, and by how much.
  static const Map<LearnWhy, Map<String, double>> leanOf = {
    LearnWhy.work: {
      'economics': 1.6,
      'psychology': 1.5,
      'technology': 1.5,
      'language': 1.3,
      'maths': 1.3,
      'philosophy': 1.2,
    },
    LearnWhy.curiosity: {
      'science': 1.4,
      'space': 1.4,
      'nature': 1.4,
      'human_body': 1.3,
      'history': 1.3,
      'weird_facts': 1.2,
    },
    LearnWhy.impress: {
      'weird_facts': 1.6,
      'history': 1.4,
      'pop_culture': 1.4,
      'art': 1.3,
      'cinema': 1.3,
      'food': 1.2,
    },
    LearnWhy.social: {},
  };

  static Future<PersonalAnswers> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? why = prefs.getString(_kWhy);
      final String? when = prefs.getString(_kWhen);
      final String? brake = prefs.getString(_kBrake);
      final String? found = prefs.getString(_kFound);
      current = PersonalAnswers(
        why: LearnWhy.values.where((w) => w.name == why).firstOrNull,
        minutes: prefs.getInt(_kMinutes),
        when: ReadWhen.values.where((w) => w.name == when).firstOrNull,
        goal: prefs.getInt(_kGoal),
        brake: Brake.values.where((b) => b.name == brake).firstOrNull,
        found: FoundBy.values.where((f) => f.name == found).firstOrNull,
      );
    } catch (_) {}
    return current;
  }

  /// Keeps one answer at a time, as the new start asks them, and does at once
  /// what it says: the mix is leaned to [why] before the first cards are
  /// dealt, and the reminder's hour and the goal come later. What is not said
  /// stays as it was.
  ///
  /// A reason picked in another's place, going back, takes the first one's
  /// lean away before it puts its own.
  static Future<void> say(
    AppState app, {
    LearnWhy? why,
    ReadWhen? when,
    int? goal,
    Brake? brake,
    int? minutes,
    FoundBy? found,
  }) async {
    final LearnWhy? before = current.why;
    current = PersonalAnswers(
      why: why ?? current.why,
      minutes: minutes ?? current.minutes,
      when: when ?? current.when,
      goal: goal ?? current.goal,
      brake: brake ?? current.brake,
      found: found ?? current.found,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      if (why != null) await prefs.setString(_kWhy, why.name);
      if (when != null) await prefs.setString(_kWhen, when.name);
      if (goal != null) await prefs.setInt(_kGoal, goal);
      if (brake != null) await prefs.setString(_kBrake, brake.name);
      if (minutes != null) await prefs.setInt(_kMinutes, minutes);
      if (found != null) await prefs.setString(_kFound, found.name);
    } catch (_) {}
    Analytics.capture('onboarding answered', {
      'why': ?why?.name,
      'when': ?when?.name,
      'goal': ?goal,
      'brake': ?brake?.name,
      'minutes': ?minutes,
      'found': ?found?.name,
    });
    if (why != null && why != before) {
      final Map<String, double> weights = _base(app);
      void lean(LearnWhy to, double Function(double w, double by) by) {
        for (final MapEntry(:key, :value) in leanOf[to]!.entries) {
          final double? w = weights[key];
          if (w != null) weights[key] = by(w, value).clamp(0.05, 3.0);
        }
      }

      if (before != null) lean(before, (w, by) => w / by);
      lean(why, (w, by) => w * by);
      await app.setTopicMix(weights);
    }
    if (when != null && !app.notifyTimeChosen) {
      await app.setNotifyTime(timeOf(when), quietly: true);
    }
  }

  /// Keeps the answers and does what each says: the mix leaned for [why],
  /// the reminder's default set for [when] unless the reader has picked a
  /// time already.
  static Future<void> keep(
    AppState app, {
    required LearnWhy? why,
    required int? minutes,
    required ReadWhen? when,
    required int goal,
  }) async {
    current = PersonalAnswers(
      why: why,
      minutes: minutes,
      when: when,
      goal: goal,
      brake: current.brake,
      found: current.found,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      if (why != null) await prefs.setString(_kWhy, why.name);
      if (minutes != null) await prefs.setInt(_kMinutes, minutes);
      if (when != null) await prefs.setString(_kWhen, when.name);
      await prefs.setInt(_kGoal, goal);
    } catch (_) {}
    Analytics.capture('onboarding personalized', {
      'why': why?.name,
      'minutes': minutes,
      'when': when?.name,
      'goal': goal,
    });
    if (why != null) {
      final Map<String, double> lean = leanOf[why]!;
      final Map<String, double> weights = _base(app);
      for (final e in lean.entries) {
        if (weights.containsKey(e.key)) {
          weights[e.key] = (weights[e.key]! * e.value).clamp(0.05, 3.0);
        }
      }
      await app.setTopicMix(weights);
    }
    if (when != null && !app.notifyTimeChosen) {
      await app.setNotifyTime(timeOf(when), quietly: true);
    }
  }

  /// The reader's mix as weights: what they asked for, or every subject
  /// picked evenly.
  static Map<String, double> _base(AppState app) {
    if (app.topicWeights.isNotEmpty) return {...app.topicWeights};
    return {
      for (final s in kMixSubjects)
        if (app.pickedTopics.contains(s.key)) s.key: 1.0,
    };
  }

  /// More or less of [subject], from the back of a card: the weight Tune
  /// your mix shows, a step up or down.
  static Future<void> moreLess(
    AppState app,
    String subject, {
    required bool more,
    String? card,
  }) async {
    final Map<String, double> weights = _base(app);
    if (!weights.containsKey(subject)) {
      if (!more) return;
      weights[subject] = 1.0;
    }
    weights[subject] = (weights[subject]! * (more ? 1.25 : 0.8)).clamp(
      0.05,
      3.0,
    );
    Analytics.capture(more ? 'more like this' : 'less like this', {
      'subject': subject,
      'card': card,
    });
    await app.setTopicMix(weights);
  }

  /// Whether the back of [cardId] offers More / Less: about one card in
  /// five, the same cards every time.
  static bool asksOn(String cardId) {
    int h = 0;
    for (final int c in cardId.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    return h % 5 == 0;
  }

  @visibleForTesting
  static void reset() => current = const PersonalAnswers();
}
